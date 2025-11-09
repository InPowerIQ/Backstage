'==========================================================================
'' Purpose: To Print the Paper Claims
'' Who                             When                         What
''-----                         ---------                    ----------
''Santhi                       05-Oct-15                   Initial
''
'' Prasanna                    29-Oct-15                   Bind Query Modified
''
'' Santhi                      05-Nov-15                   Change the Run report functionality in local.
''
'' Balkis                      09-Nov-15                   Add grp_id as additional parameter in get_carrier_name() function.   
''
'' Santhi                      02-Dec-15                   Exposed Address Columns in rgViewClaims grid, removed commented codes
''                                                         , give autosize property for RadWindow(rwClaimBatch)
''
'' Santhi                      07-Dec-15                    Used 'clm_total_amt' from edi_billing_claim_hdrs in BindClaims
''
'' Jaiyanthi                   16-Feb-16                   Changed Query BindClaims() for getting Carrier Name
''
'' Santhi                      09-May-16                   Changed the Print Query for add records into edi_billing_claim_histories table while printing.
''
''Vijaya Vaishnavi.J.M         13-Sep-16                   Add StyleSheet
''
''Freeda.S.N                   12-Oct-16                   To add AjaxLoading Panel
''
''Miranda, K. Jusmitha         08-Apr-20                   Changed 'Varchar' to 'Char' with size 2000 - Oracle migration
'' 
'' Karthika R                  21-Nov-2020                 Rdf to Trdx Conversion and TrdxReport calling via New Webservice call for HCFAClaimPaper. 	
''=========================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms
Imports System.IO
Imports System.Collections.Generic
Imports System.Linq
Imports ReportsWS


Partial Class PM_PrintPaperClaims
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_oracleConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsClaims.ConnectionString = l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rgViewClaims.DataSource = String.Empty
            rgViewClaims.Rebind()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClaimBatches(ByVal sortExpression As String, ByVal filterExpressions As String) As System.Collections.Generic.IList(Of ClaimBatchList)
        Dim l_oracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_oracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ClaimBatchList As New System.Collections.Generic.List(Of ClaimBatchList)
        Dim l_ClaimBatchList As New ClaimBatchList
        Dim daClmBatList As New OracleDataAdapter
        Dim dsClmBatList As New DataSet()


        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "SubmittedDate", sortExpression)

        Try
            query = " SELECT * FROM ( " &
                                                    " SELECT " &
                                                            " q.* " &
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                    " FROM ( " &
                                                                    " SELECT " &
                                                                            " ebcb.edi_clm_bat_id       EdiClmBatID " &
                                                                            " , ebcb.date_submitted     SubmittedDate " &
                                                                            " , ebcb.creation_date      BatchDate " &
                                                                            " , ebcb.batch_type         BatchType " &
                                                                            " , ebcb.status             Status " &
                                                                    " FROM " &
                                                                            " edi_billing_claim_batches  ebcb " &
                                                                    " WHERE " &
                                                                            " ebcb.batch_type = 'PAPER' " &
                                                                             filterExpressions &
                                                                    " ORDER BY " &
                                                                            " ebcb.date_submitted desc " &
                                                         " ) q " &
                              " ) "

            cmd = New OracleCommand(query, con)
            daClmBatList.SelectCommand = cmd
            daClmBatList.Fill(dsClmBatList)

            For Each row In dsClmBatList.Tables(0).Rows
                l_ClaimBatchList = New ClaimBatchList
                l_ClaimBatchList.EdiClmBatID = row("EdiClmBatID").ToString
                If row("SubmittedDate").ToString <> "" Then
                    l_ClaimBatchList.SubmittedDate = CDate(row("SubmittedDate").ToString).ToString("MM-dd-yyyy")
                End If
                If row("BatchDate").ToString <> "" Then
                    l_ClaimBatchList.BatchDate = Format(row("BatchDate"), "MM-dd-yyyy").ToUpper
                End If
                l_ClaimBatchList.BatchType = row("BatchType").ToString
                l_ClaimBatchList.Status = row("Status").ToString
                l_ClaimBatchList.ErrMsg = "SUCCESS"
                ClaimBatchList.Add(l_ClaimBatchList)
            Next
        Catch ex As Exception
            ClaimBatchList.Clear()
            l_ClaimBatchList = New ClaimBatchList
            l_ClaimBatchList.ErrMsg = "Problem in retrieving Batches. Please contact Administrator."
            ClaimBatchList.Add(l_ClaimBatchList)
        Finally
            con.Close()
            cmd.Dispose()
            daClmBatList.Dispose()
            dsClmBatList.Clear()
        End Try
        Return ClaimBatchList
    End Function

    Protected Sub btnClick_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClick.Click
        If hfClmBatID.Value <> "" Then
            rtbBatchID.Text = hfClmBatID.Value
            rtbBatchDate.Text = hfBatchDateValue.Value
            rtbStatus.Text = hfStatusValue.Value
            rtbPrintedDate.Text = hfPrintedDateValue.Value
            BindClaims()
        End If
    End Sub

    Public Sub BindClaims()
        Try
            con.ConnectionString = l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            If hfClmBatID.Value <> "" Then

                sdsClaims.SelectCommand = " SELECT " &
                                                    " ach.grp_id " &
                                                    " , ebch.payer_name                                                 PayerName " &
                                                    " , ( SELECT g.name FROM groups g WHERE g.grp_id = ach.grp_id )     GrpName " &
                                                    " , ach.dos                                                         DOS " &
                                                    " , to_number(ebch.clm_total_amt)                                   ChargeAmount " &
                                                    " , pm_pkg.get_student_name( ach.stu_id )		                    StudName " &
                                                    " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	                ProvName " &
                                                    " , NVL(pic.vivature_payer_desc, ic.carrier_name)                   CarrierName " &
                                                    " , NVL(pic.address_1, ic.address_1)					            Address_1 " &
                                                    " , NVL(pic.address_2, ic.address_2)					            Address_2 " &
                                                    " , NVL(pic.city, ic.city)							                City " &
                                                    " , NVL(pic.addr_state, ic.state)						            State " &
                                                    " , NVL(pic.zip, ic.zip)								            Zip " &
                                         " FROM " &
                                                    " edi_billing_claim_hdrs            ebch " &
                                                    " JOIN amd_claim_hdrs  ach	ON ( ach.amd_clm_hdr_id = ebch.amd_clm_hdr_id ) " &
                                                    " JOIN group_amd_billing_info		gabi ON ( gabi.grp_id = ach.grp_id ) " &
                                                    " LEFT JOIN insurance_carriers	ic	 ON ( ic.ins_car_id = ach.last_sent_ins_car_id  ) " &
                                                    " LEFT JOIN pm_insurance_carriers	pic	 ON ( pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' ) " &
                                        " WHERE " &
                                                    " ebch.edi_clm_bat_id = " & hfClmBatID.Value &
                                        " ORDER BY " &
                                                    " PayerName, GrpName "
                rgViewClaims.DataSourceID = sdsClaims.ID
                rgViewClaims.Rebind()
            Else
                rgViewClaims.DataSource = String.Empty
                rgViewClaims.DataBind()
            End If
            If hfClmBatID.Value <> "" Then
                con.Open()
                Dim query As String = "select count(*) from edi_billing_claim_hdrs where edi_clm_bat_id = " & hfClmBatID.Value
                cmd = New OracleCommand(query, con)
                rtbCount.Text = cmd.ExecuteScalar.ToString
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgViewClaims_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgViewClaims.ItemCommand
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgViewClaims.AllowFilteringByColumn = True
            ClearFilterExpression(rgViewClaims)
            If hfClmBatID.Value <> "" Then
                rgViewClaims.AllowFilteringByColumn = True
                BindClaims()
                rgViewClaims.Rebind()
            Else
                rgViewClaims.AllowFilteringByColumn = True
                rgViewClaims.DataSource = String.Empty
                rgViewClaims.Rebind()
            End If

            TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            If hfClmBatID.Value <> "" Then
                rgViewClaims.AllowFilteringByColumn = False
                BindClaims()
                rgViewClaims.Rebind()
            Else
                rgViewClaims.AllowFilteringByColumn = False
                rgViewClaims.DataSource = String.Empty
                rgViewClaims.Rebind()
            End If
            TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgViewClaims)
            rgViewClaims.AllowFilteringByColumn = True
            If hfClmBatID.Value <> "" Then
                BindClaims()
                rgViewClaims.Rebind()
            Else
                rgViewClaims.DataSource = String.Empty
                rgViewClaims.Rebind()
            End If
        ElseIf e.CommandName = "Filter" Or e.CommandName = "RebindGrid" Or e.CommandName = "Sort" Then
            If hfClmBatID.Value <> "" Then
                BindClaims()
                rgViewClaims.Rebind()
            Else
                rgViewClaims.DataSource = String.Empty
                rgViewClaims.Rebind()
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgViewClaims_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgViewClaims.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgViewClaims.AllowFilteringByColumn Then
                TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgViewClaims.AllowFilteringByColumn Then
                TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgViewClaims.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgViewClaims.MasterTableView.GetColumn("PayerName").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("PayerName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("GrpName").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("GrpName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("StudName").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("StudName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("DOS").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("DOS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgViewClaims.MasterTableView.GetColumn("ChargeAmount").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("ChargeAmount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgViewClaims.MasterTableView.GetColumn("ProvName").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("ProvName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("CarrierName").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("CarrierName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("Address_1").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("Address_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("Address_2").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("Address_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("City").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("City").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("State").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("State").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgViewClaims.MasterTableView.GetColumn("Zip").CurrentFilterValue = "" Then
            rgViewClaims.MasterTableView.GetColumn("Zip").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub
    'Commented by Freeda.S.N(13-Oct-16)
    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim param As String
    '    If hfClmBatID.Value <> "" And rtbStatus.Text = "NEW" Then
    '        Try
    '            con = New OracleConnection(l_oracleConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
    '            con.Open()
    '            Dim message As New OracleParameter

    '            Dim query As String = " BEGIN " & _
    '                                       " UPDATE  " & _
    '                                               " edi_billing_claim_batches  " & _
    '                                       " SET " & _
    '                                               " status = 'SUBMITTED'  " & _
    '                                               " , date_submitted = TO_CHAR(SYSDATE,'DD-MON-YY') " & _
    '                                       " WHERE " & _
    '                                               " edi_clm_bat_id = :P_CLM_BAT_ID " & _
    '                                               " AND status = 'NEW' ; " & _
    '                                       " IF SQL%ROWCOUNT > 0 THEN " & _
    '                                             " /*-- Marking edi claims as PRINTED */ " & _
    '                                                " INSERT INTO " & _
    '                                                           " edi_billing_claim_histories ( " & _
    '                                                                              " source " & _
    '                                                                              " , doc_type " & _
    '                                                                              " , status " & _
    '                                                                              " , status_datetime " & _
    '                                                                              " , amd_clm_hdr_id " & _
    '                                                                              " , edi_clm_hdr_id " & _
    '                                                                              " , clm_pat_acct_num " & _
    '                                                                                         " ) " & _
    '                                                            " SELECT " & _
    '                                                                             " 'INTERNAL' " & _
    '                                                                             " , 'HCFA' " & _
    '                                                                             " , DECODE(ebch.clm_orig_ref_num,NULL,'PRINTED-NEW','PRINTED-CORRECTED') " & _
    '                                                                             " , SYSDATE " & _
    '                                                                             " , ebch.amd_clm_hdr_id " & _
    '                                                                             " , ebch.edi_clm_hdr_id " & _
    '                                                                             " , ebch.clm_pat_acct_num " & _
    '                                                           " FROM " & _
    '                                                                             " edi_billing_claim_hdrs ebch " & _
    '                                                           " WHERE " & _
    '                                                                             " ebch.edi_clm_bat_id = :P_CLM_BAT_ID ; " & _
    '                                                    " :P_MESSAGE := 'SUCCESS' ; " & _
    '                                         " ELSE " & _
    '                                                 " :P_MESSAGE := 'NO_RECORDS_UPDATED' ; " & _
    '                                                 " RETURN ; " & _
    '                                         " END IF ; " & _
    '                                " Exception  " & _
    '                                         " WHEN OTHERS THEN " & _
    '                                               " :P_MESSAGE := 'ERROR IN UPDATING : ' || SQLERRM ; " & _
    '                                " END ; "

    '            cmd = New OracleCommand(query, con)
    '            cmd.Parameters.Add("P_CLM_BAT_ID", OracleType.Number, 10).Value = hfClmBatID.Value
    '            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
    '            message.Direction = Data.ParameterDirection.Output
    '            cmd.Parameters.Add(message)
    '            cmd.ExecuteNonQuery()
    '            message.Value = message.Value.ToString().Trim()
    '            If message.Value = "SUCCESS" Then
    '                rtbStatus.Text = "SUBMITTED"
    '            End If
    '        Catch ex As Exception
    '            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString)
    '        Finally
    '            cmd.Dispose()
    '            con.Close()
    '        End Try
    '    End If
    '    param = "+P_PREVIEW_ONLY=N+P_EDI_CLM_BAT_ID=" + hfClmBatID.Value + "+P_EDI_CLM_HDR_ID="
    '    hfParam.Value = param
    '    ScriptManager.RegisterStartupScript(Me, [GetType](), "displayalertmessage", "GenerateReport();", True)
    'End Sub

    'Commented by Freeda.S.N(13-Oct-16)
    'Protected Sub rbPreview_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPreview.Click
    '    Dim param As String
    '    param = "+P_PREVIEW_ONLY=Y+P_EDI_CLM_BAT_ID=" + hfClmBatID.Value + "+P_EDI_CLM_HDR_ID="
    '    hfParam.Value = param
    '    ScriptManager.RegisterStartupScript(Me, [GetType](), "displayalertmessage", "GeneratePreview();", True)
    'End Sub

    'Added by Freeda
    <WebMethod(EnableSession:=True)>
    Public Shared Function PrintClaim(ByVal clmBatID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        If clmBatID <> "" Then
            Try
                con.Open()
                Dim message As New OracleParameter
                Dim query As String = " BEGIN " &
                                           " UPDATE  " &
                                                   " edi_billing_claim_batches  " &
                                           " SET " &
                                                   " status = 'SUBMITTED'  " &
                                                   " , date_submitted = TO_CHAR(SYSDATE,'DD-MON-YY') " &
                                           " WHERE " &
                                                   " edi_clm_bat_id = :P_CLM_BAT_ID " &
                                                   " AND status = 'NEW' ; " &
                                           " IF SQL%ROWCOUNT > 0 THEN " &
                                                 " /*-- Marking edi claims as PRINTED */ " &
                                                    " INSERT INTO " &
                                                               " edi_billing_claim_histories ( " &
                                                                                  " source " &
                                                                                  " , doc_type " &
                                                                                  " , status " &
                                                                                  " , status_datetime " &
                                                                                  " , amd_clm_hdr_id " &
                                                                                  " , edi_clm_hdr_id " &
                                                                                  " , clm_pat_acct_num " &
                                                                                             " ) " &
                                                                " SELECT " &
                                                                                 " 'INTERNAL' " &
                                                                                 " , 'HCFA' " &
                                                                                 " , DECODE(ebch.clm_orig_ref_num,NULL,'PRINTED-NEW','PRINTED-CORRECTED') " &
                                                                                 " , SYSDATE " &
                                                                                 " , ebch.amd_clm_hdr_id " &
                                                                                 " , ebch.edi_clm_hdr_id " &
                                                                                 " , ebch.clm_pat_acct_num " &
                                                               " FROM " &
                                                                                 " edi_billing_claim_hdrs ebch " &
                                                               " WHERE " &
                                                                                 " ebch.edi_clm_bat_id = :P_CLM_BAT_ID ; " &
                                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                             " ELSE " &
                                                     " :P_MESSAGE := 'NO_RECORDS_UPDATED' ; " &
                                                     " RETURN ; " &
                                             " END IF ; " &
                                    " Exception  " &
                                             " WHEN OTHERS THEN " &
                                                   " :P_MESSAGE := 'ERROR IN UPDATING : ' || SQLERRM ; " &
                                    " END ; "

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_CLM_BAT_ID", OracleType.Number, 10).Value = clmBatID
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()
                message.Value = message.Value.ToString().Trim()
                If message.Value <> "SUCCESS" Then
                    result = "ERROR|" + message.Value.Replace("""", "'")
                End If
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result
    End Function


    ''<WebMethod(EnableSession:=True)>
    ''Public Shared Function RunReport(ByVal filename As String, ByVal destformat As String, ByVal paramlist As String) As String

    ''    HttpContext.Current.Server.ScriptTimeout = 3600
    ''    ' Connection Open string
    ''    Dim l_OracleConnStr As New ConnString
    ''    Dim constr As New OracleConnection
    ''    Dim cmdquery As New OracleCommand
    ''    Dim dr As OracleDataReader
    ''    Dim query As String = String.Empty
    ''    Dim _FileName As String
    ''    ' Local Variables for forming the URL
    ''    Dim rptservername As String
    ''    Dim rptserverip As String
    ''    Dim rptlocalservername As String = ""
    ''    Dim rptconnstring As String = ""
    ''    Dim rptdestformat As String = ""
    ''    Dim rptfileextension As String = ""
    ''    Dim l_att_dir As String = ""
    ''    Dim path As String
    ''    Dim retmsg As String = "Success"
    ''    Dim retval As String = ""
    ''    Dim desname As String
    ''    Dim fs As FileStream
    ''    constr.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
    ''    ' Get the Connection String
    ''    If HttpContext.Current.Session("UserName") Is Nothing And HttpContext.Current.Session("blob_dir") Is Nothing Then
    ''        HttpContext.Current.Server.Transfer("~/WelcomeScreen.aspx")
    ''    Else
    ''        rptconnstring = HttpContext.Current.Session("UserName") + "/" + HttpContext.Current.Session("login_pwd") + "@" + HttpContext.Current.Session("login_db")
    ''    End If

    ''    ' Get the Local Host Name
    ''    Try
    ''        constr.Open()
    ''        query = "SELECT lower(host_name)                host_name" &
    ''                        ", cla_port_rep_seq.nextval     random_num" &
    ''                        ", ecs_pkg.get_blob_dir('FILE') att_dir" &
    ''                " FROM v$instance"
    ''        cmdquery = New OracleCommand(query, constr)
    ''        dr = cmdquery.ExecuteReader
    ''        If dr.HasRows Then
    ''            dr.Read()
    ''            rptlocalservername = dr("host_name").ToString
    ''            desname = filename + dr("random_num").ToString
    ''            l_att_dir = dr("att_dir").ToString
    ''        End If

    ''    Catch ex As Exception
    ''        retmsg = "Problem in loading report. Please contact Administrator"
    ''    Finally
    ''        dr.Close()
    ''        cmdquery.Dispose()
    ''        constr.Close()
    ''    End Try

    '' Check the delimited format
    '    If destformat = "DELIMITEDDATA" Then
    '        rptdestformat = "DELIMITED+DELIMETED_HDR=YES"
    '        rptfileextension = ".xls"
    '    ElseIf destformat = "EXCEL" Then
    '        rptdestformat = "delimiteddata+mimetype=application/vnd.ms-excel"
    '        rptfileextension = ".xls"
    '    ElseIf destformat = "PDF" Then
    '        rptdestformat = "PDF"
    '        rptfileextension = ".pdf"
    '    ElseIf destformat = "DELIMITEDDATA+DELIMITED_HDR=NO" Then
    '        rptdestformat = "DELIMITEDDATA+DELIMITED_HDR=NO"
    '        rptfileextension = ".xls"
    '    End If

    ''Forming the URL
    '    path = "http://" + rptserverip + "/reports/rwservlet?report=" + filename + ".rdf+server=" + rptservername + "+userid=" + rptconnstring + "+destype=FILE" + "+desformat=" + rptdestformat + "+desname=" + l_att_dir + desname + rptfileextension + paramlist

    '' Run the Job
    'Dim mess As New OracleParameter
    '    Try
    '        constr.Open()
    '        query = " DECLARE " & _
    '                "   l_http_req  UTL_HTTP.REQ ; " & _
    '                "   l_http_resp UTL_HTTP.RESP ; " & _
    '                " BEGIN " & _
    '                "   UTL_HTTP.SET_TRANSFER_TIMEOUT(3600) ; " & _
    '                "   l_http_req := UTL_HTTP.BEGIN_REQUEST('" & path & "') ; " & _
    '                "   l_http_resp := UTL_HTTP.GET_RESPONSE(l_http_req) ; " & _
    '                "   IF l_http_resp.status_code <> '200' THEN " & _
    '                "       :P_MESSAGE := 'Status - ' || l_http_resp.status_code || ' Reason - ' || l_http_resp.reason_phrase ;" & _
    '                "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
    '                "       RETURN ; " & _
    '                "   END IF ;" & _
    '                "   UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
    '                "   :P_MESSAGE := 'SUCCESS' ;" & _
    '                " EXCEPTION " & _
    '                "   WHEN OTHERS THEN " & _
    '                "       UTL_HTTP.END_RESPONSE(l_http_resp) ;" & _
    '                "       :P_MESSAGE := SQLERRM ;" & _
    '                " END ; "

    '        cmdquery = New OracleCommand(query, constr)
    '        mess = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
    '        mess.Direction = ParameterDirection.Output
    '        cmdquery.Parameters.Add(mess)
    '        cmdquery.ExecuteNonQuery()
    '        mess.Value = mess.Value.ToString().Trim()
    '        If mess.Value <> "SUCCESS" Then
    '            retmsg = mess.Value.ToString.Replace("""", "'")
    ''Return retmsg
    '        End If
    '    Catch ex As Exception
    '        retmsg = "Problem in Server Request.Please contact Administrator."
    '    Finally
    '        cmdquery.Dispose()
    '        constr.Close()
    '    End Try
    '' Read from blob directory
    'Dim filepath As String = HttpContext.Current.Session("blob_dir") + desname + rptfileextension
    '    If File.Exists(filepath) Then
    '        _FileName = filepath
    '    Else
    '        _FileName = HttpContext.Current.Server.MapPath("EmptyFile.txt")
    '    End If
    '    retval = String.Format("{0}|{1}|{2}", _FileName, desname, rptfileextension)
    '    Return retval
    'End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        'GetFilePath(hffilename.Value, hfdesname.Value, hffileextension.Value)
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    'Protected Sub GetFilePath(ByVal filepath As String, ByVal desname As String, ByVal fileextension As String)
    '    Dim retval As String = "SUCCESS"
    '    HttpContext.Current.Response.Clear()
    '    HttpContext.Current.Response.AddHeader("Content-disposition", "attachment; filename=" & desname & fileextension)

    '    If UCase(HttpContext.Current.Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(desname, 4) = ".PDF") Then
    '        HttpContext.Current.Response.ContentType = "application/pdf"
    '    Else
    '        HttpContext.Current.Response.ContentType = "application/octet-stream"
    '    End If

    '    If File.Exists(filepath) Then
    '        HttpContext.Current.Response.TransmitFile(filepath)
    '    End If

    '    HttpContext.Current.Response.End()
    'End Sub

    ''Added By Priyanka A On 10-22-2020 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintPaperClaimsReport(ByVal hfClmBatID As String, ByVal param As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim l_selectedclmhdrid As String = ""
        Dim result As String = ""
        Dim OutFileName As String = ""
        Dim paramlist As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdclmhdr As New OracleCommand

        Try
            Dim query As String = "select telerik_rep_pkg.get_hcfa_clm_hdr(:P_EDI_CLM_BAT_ID) from dual"
            con.Open()
            cmdclmhdr = New OracleCommand(query, con)
            cmdclmhdr.Parameters.Add("P_EDI_CLM_BAT_ID", OracleType.Int32).Value = hfClmBatID
            l_selectedclmhdrid = cmdclmhdr.ExecuteScalar
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Return result
        Finally
            con.Close()
            cmdclmhdr.Dispose()
        End Try
        paramlist = param + "|" + l_selectedclmhdrid
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "HCFAClaimPaper", paramlist, "PDF")
        Return OutFileName
    End Function
End Class

Public Class ClaimBatchList
    Private _EdiClmBatID As Int32
    Private _SubmittedDate As String
    Private _BatchDate As String
    Private _BatchType As String
    Private _Status As String
    Private _errMsg As String

    Public Property SubmittedDate As String
        Get
            Return Me._SubmittedDate
        End Get
        Set(ByVal value As String)
            If Me._SubmittedDate <> value Then
                Me._SubmittedDate = value
            End If
        End Set
    End Property

    Public Property BatchDate As String
        Get
            Return Me._BatchDate
        End Get
        Set(ByVal value As String)
            If Me._BatchDate <> value Then
                Me._BatchDate = value
            End If
        End Set
    End Property

    Public Property BatchType As String
        Get
            Return Me._BatchType
        End Get
        Set(ByVal value As String)
            If Me._BatchType <> value Then
                Me._BatchType = value
            End If
        End Set
    End Property

    Public Property Status As String
        Get
            Return Me._Status
        End Get
        Set(ByVal value As String)
            If Me._Status <> value Then
                Me._Status = value
            End If
        End Set
    End Property

    Public Property EdiClmBatID As Int32
        Get
            Return Me._EdiClmBatID
        End Get
        Set(ByVal value As Int32)
            If Me._EdiClmBatID <> value Then
                Me._EdiClmBatID = value
            End If
        End Set
    End Property

    Public Property ErrMsg As String
        Get
            Return _errMsg
        End Get
        Set(ByVal value As String)
            If Me._errMsg <> value Then
                Me._errMsg = value
            End If
        End Set
    End Property
End Class
