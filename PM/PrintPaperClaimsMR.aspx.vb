'==========================================================================
'' Purpose: To Print the Paper Claims with Medical Records
'' Who                            When                         What
''-----                         ---------                    ----------
''Santhi                       23-Oct-17                      Initial
''
''Santhi                       30-Oct-17                      Called Oracle Report for  Medical Records in lnkMRFile_OnClientClick Event
''                                                            Added Batch ID in Search Window.
''Sridevi K R                  10-Nov-17                      Sri Changed Query sort Expression and Added BatchID in Grid column  
''
''Sridevi K R,                 15-Nov-17                     Added  BatID and Timestamp in fileName, added NumberFormat-GroupSeparator
'' Santhi                                                       property in rntbrwBatchID control.
''
'' Pavithra D                  14-Dec-18                    Changed Report calling path via New web service 
''
'' Miranda, K. Jusmitha       08-Apr-2020                   Changed 'Varchar' to 'Char' - Oracle migration
'' 
'' Priyanka A                  22-Oct-2020                  Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
'==========================================================================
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

Partial Class PM_PrintPaperClaimsMR
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_oracleConnStr As New ConnString
    Dim ReportsWSObj As New Reportsws.wsTelerikReport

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

    <WebMethod(EnableSession:=True)> _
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


        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "EdiClmBatID", sortExpression)

        Try
            query = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                            " q.* " & _
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                                    " SELECT " & _
                                                                            " ebcb.edi_clm_bat_id       EdiClmBatID " & _
                                                                            " , ebcb.date_submitted     SubmittedDate " & _
                                                                            " , ebcb.creation_date      BatchDate " & _
                                                                            " , ebcb.batch_type         BatchType " & _
                                                                            " , ebcb.status             Status " & _
                                                                    " FROM " & _
                                                                            " edi_billing_claim_batches  ebcb " & _
                                                                    " WHERE " & _
                                                                            " ebcb.batch_type = 'PAPER_MR' " & _
                                                                             filterExpressions & _
                                                                    " ORDER BY " & _
                                                                            " ebcb.edi_clm_bat_id " & _
                                                         " ) q " & _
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

                sdsClaims.SelectCommand = " SELECT " & _
                                                    " ach.grp_id " & _
                                                    " , ebch.payer_name                                                 PayerName " & _
                                                    " , ( SELECT g.name FROM groups g WHERE g.grp_id = ach.grp_id )     GrpName " & _
                                                    " , ach.dos                                                         DOS " & _
                                                    " , to_number(ebch.clm_total_amt)                                   ChargeAmount " & _
                                                    " , pm_pkg.get_student_name( ach.stu_id )		                    StudName " & _
                                                    " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	                ProvName " & _
                                                    " , NVL(pic.vivature_payer_desc, ic.carrier_name)                   CarrierName " & _
                                                    " , NVL(pic.address_1, ic.address_1)					            Address_1 " & _
                                                    " , NVL(pic.address_2, ic.address_2)					            Address_2 " & _
                                                    " , NVL(pic.city, ic.city)							                City " & _
                                                    " , NVL(pic.addr_state, ic.state)						            State " & _
                                                    " , NVL(pic.zip, ic.zip)								            Zip " & _
                                         " FROM " & _
                                                    " edi_billing_claim_hdrs            ebch " & _
                                                    " JOIN amd_claim_hdrs  ach	ON ( ach.amd_clm_hdr_id = ebch.amd_clm_hdr_id ) " & _
                                                    " JOIN group_amd_billing_info		gabi ON ( gabi.grp_id = ach.grp_id ) " & _
                                                    " LEFT JOIN insurance_carriers	ic	 ON ( ic.ins_car_id = ach.last_sent_ins_car_id  ) " & _
                                                    " LEFT JOIN pm_insurance_carriers	pic	 ON ( pic.pm_ins_car_id = ach.last_sent_pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' ) " & _
                                        " WHERE " & _
                                                    " ebch.edi_clm_bat_id = " & hfClmBatID.Value & _
                                        " ORDER BY " & _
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function PrintClaim(ByVal clmBatID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        If clmBatID <> "" Then
            Try
                con.Open()
                Dim message As New OracleParameter
                Dim query As String = " BEGIN " & _
                                           " UPDATE  " & _
                                                   " edi_billing_claim_batches  " & _
                                           " SET " & _
                                                   " status = 'SUBMITTED'  " & _
                                                   " , date_submitted = TO_CHAR(SYSDATE,'DD-MON-YY') " & _
                                           " WHERE " & _
                                                   " edi_clm_bat_id = :P_CLM_BAT_ID " & _
                                                   " AND status = 'NEW' ; " & _
                                           " IF SQL%ROWCOUNT > 0 THEN " & _
                                                 " /*-- Marking edi claims as PRINTED */ " & _
                                                    " INSERT INTO " & _
                                                               " edi_billing_claim_histories ( " & _
                                                                                  " source " & _
                                                                                  " , doc_type " & _
                                                                                  " , status " & _
                                                                                  " , status_datetime " & _
                                                                                  " , amd_clm_hdr_id " & _
                                                                                  " , edi_clm_hdr_id " & _
                                                                                  " , clm_pat_acct_num " & _
                                                                                             " ) " & _
                                                                " SELECT " & _
                                                                                 " 'INTERNAL' " & _
                                                                                 " , 'HCFA' " & _
                                                                                 " , DECODE(ebch.clm_orig_ref_num,NULL,'PRINTED-NEW','PRINTED-CORRECTED') " & _
                                                                                 " , SYSDATE " & _
                                                                                 " , ebch.amd_clm_hdr_id " & _
                                                                                 " , ebch.edi_clm_hdr_id " & _
                                                                                 " , ebch.clm_pat_acct_num " & _
                                                               " FROM " & _
                                                                                 " edi_billing_claim_hdrs ebch " & _
                                                               " WHERE " & _
                                                                                 " ebch.edi_clm_bat_id = :P_CLM_BAT_ID ; " & _
                                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                             " ELSE " & _
                                                     " :P_MESSAGE := 'NO_RECORDS_UPDATED' ; " & _
                                                     " RETURN ; " & _
                                             " END IF ; " & _
                                    " Exception  " & _
                                             " WHEN OTHERS THEN " & _
                                                   " :P_MESSAGE := 'ERROR IN UPDATING : ' || SQLERRM ; " & _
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintPaperClaimsMR(ByVal paramlist As String, ByVal destFileName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", destFileName, paramlist, "PDF")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintPaperClaimsMRReport(ByVal hfClmBatID As String, ByVal param As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim l_selectedclmhdrid As String = ""
        Dim result As String = ""
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdclmhdr As New OracleCommand
        Dim OutFileName As String = ""
        Dim paramlist As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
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

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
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
