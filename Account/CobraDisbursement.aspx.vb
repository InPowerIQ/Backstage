'==========================================================================
'' Purpose: To do the Cobra Disbursement
'' Who                             When                         What
''-----                         ---------                    ----------
'' Santhi                        19-Oct-15                   Initial
''
'' Santhi                        28-Jun-16                   Revisit
''
'' Vignesh Babu.S.S              02-Nov-2016                 Added GetServerCurrentDate function to get Current Date. 
''
'' Balkis                        03-Jan-2018                 Change the date format in script while comparing the process through date with today date.
''                                                           Clear hfStmtDate hidden field in rdpProcessDate_OnValueChanged. 
''
'' Uma Maheswari K              05-Dec-2019                 Added Member ID column in rgChecks ,rgReconciliation Grid.
''
'' K. Jusmitha                  01-Apr-2020                 Cloud Migration - Changed Varchar as char (doubled the size) in UPD_CBR_RECD_ALLOC
''
'' Madan S                      04-May-2020                 Telerik report conversion
''=========================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class Account_CobraDisbursement
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        sdsChecks.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsCbrReconciliation.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rtsCbrDisbursement_TabClick(rtsCbrDisbursement, New Telerik.Web.UI.RadTabStripEventArgs(rtsCbrDisbursement.SelectedTab))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraDisbursementReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CobraReimbDetail", param, "pdf")
        Return OutFileName
    End Function

    Protected Sub rtsCbrDisbursement_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsCbrDisbursement.TabClick
        If rtsCbrDisbursement.SelectedTab.Value = "Checks" Then
            If hfStmtDate.Value <> "" Then
                BindChecks()
            Else
                rgChecks.DataSource = String.Empty
            End If
        ElseIf rtsCbrDisbursement.SelectedTab.Value = "Reconciliation" Then
            If hfGrpID.Value <> "" Then
                BindReconciliation()
            Else
                rgReconciliation.DataSource = String.Empty
                rgReconciliation.DataBind()
            End If

            TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"

            Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
            rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
            rcbGroup.OnClientDropDownOpened = "rcbGroup_OnClientDropDownOpened"
            rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
            rcbGroup.AutoPostBack = False
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStmtDate(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of StmtDate)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRec As New OracleDataAdapter
        Dim dsRec As New DataSet()
        Dim StmtDate As New System.Collections.Generic.List(Of StmtDate)
        Dim l_Rec As New StmtDate
        Dim query As String = String.Empty
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "statement_date desc", sortExpression)
        filterExpression = " WHERE status='CHECK' " & filterExpression

        Try
            query = " SELECT " & _
                         " DISTINCT " & _
                         " statement_date  StmtDate " & _
                    " FROM " & _
                         " cobra_receipt_alloc " & _
                         filterExpression.ToUpper() & _
                            sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daRec.SelectCommand = cmd
            daRec.Fill(dsRec)

            For Each drRec As DataRow In dsRec.Tables(0).Rows
                l_Rec = New StmtDate
                If drRec("StmtDate").ToString <> "" Then
                    l_Rec.StmtDate = Format(drRec("StmtDate"), "dd-MMM-yy").ToUpper
                End If

                If drRec("StmtDate").ToString <> "" Then
                    l_Rec.StatementDate = Format(drRec("StmtDate"), "MM-dd-yyyy").ToUpper
                End If
                l_Rec.ErrMsg = "SUCCESS"
                StmtDate.Add(l_Rec)
            Next
        Catch ex As Exception
            l_Rec = New StmtDate
            l_Rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            StmtDate.Add(l_Rec)
        Finally
            dsRec.Clear()
            daRec.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return StmtDate
    End Function

    Protected Sub rbGetPayments_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetPayments.Click
        If hfStmtDate.Value <> "" Then
            BindChecks()
        ElseIf rdpProcessDate.SelectedDate IsNot Nothing Then
            Dim proc_thr_date As Date = rdpProcessDate.SelectedDate
            UPD_CBR_RECD_ALLOC(proc_thr_date)
            BindChecks()
        End If
    End Sub

    Protected Sub UPD_CBR_RECD_ALLOC(ByVal proc_thr_date As Date)
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim l_statement_date As New OracleParameter
        Dim message As New OracleParameter

        Try
            Dim query As String = " DECLARE " & _
                                     " l_statement_date      DATE ; " & _
                                    " BEGIN " & _
                                        " COBRA_PKG.UPD_CBR_RECD_ALLOC( :P_PROC_THR_DATE ); " & _
                                        " l_statement_date    :=  ADD_MONTHS(   :P_PROC_THR_DATE+1 ,1 ); " & _
                                        " :P_STATEMENT_DATE := l_statement_date; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                     " Exception " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Problem in getting statement Date' || sqlerrm ; " & _
                                    " END ;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PROC_THR_DATE", OracleType.DateTime).Value = proc_thr_date
            l_statement_date = New OracleParameter("P_STATEMENT_DATE", OracleType.Char, 50)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_statement_date.Direction = Data.ParameterDirection.Output
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_statement_date)
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            l_statement_date.Value = l_statement_date.Value.ToString().Trim()
            message.Value = message.Value.ToString().Trim()
            If message.Value = "SUCCESS" Then
                hfStmtDate.Value = l_statement_date.Value
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Public Sub BindChecks()
        Try

            sdsChecks.SelectCommand = "SELECT" & _
                                            " crav.grp_num                  GrpNum " & _
                                             " ,crav.pty_ssn		        SSN " & _
                                             " ,crav.pty_last_name	        LastName " & _
                                             " ,crav.pty_first_name	        FirstName " & _
                                             " ,NVL(crav.disbursed_amt,0)   ReimbAmt " & _
                                             " ,crav.rep_loc_code		    Location " & _
                                             " ,crav.bill_period		    BillDate " & _
                                             " ,crav.status		            status " & _
                                             " ,crav.grp_name		        Grpname " & _
                                             " ,crav.member_id              MemberID " & _
                                        " FROM " & _
                                             " cobra_receipt_alloc_view     crav " & _
                                        " WHERE " & _
                                              " crav.status='CHECK' " & _
                                              " AND crav.statement_date='" & hfStmtDate.Value & "'" & _
                                        " ORDER BY " & _
                                              " crav.bill_period "

            rgChecks.DataSourceID = sdsChecks.ID
            rgChecks.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub rgReconciliation_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReconciliation.ItemCommand
        If e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues

            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Try
                con.Open()
                Dim query As String = " UPDATE " & _
                                            " cobra_receipt_alloc " & _
                                      " SET " & _
                                            " status='" & newValues("Status").ToString & "'" & _
                                      " WHERE " & _
                                            " cbr_rct_all_id = " & newValues("CbrRctAllID").ToString

                cmd = New OracleCommand(query, con)
                cmd.ExecuteNonQuery()

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            BindReconciliation()
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "Sort" Or e.CommandName = "Filter" Then
            If hfGrpID.Value <> "" Then
                BindReconciliation()
            Else
                rgReconciliation.DataSourceID = ""
                rgReconciliation.DataSource = String.Empty
                rgReconciliation.Rebind()
            End If
        End If

        If e.CommandName = "ShowFilter" Then

            rgReconciliation.AllowFilteringByColumn = True
            TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            If hfGrpID.Value <> "" Then
                BindReconciliation()
            Else
                rgReconciliation.DataSourceID = ""
                rgReconciliation.DataSource = String.Empty
                rgReconciliation.Rebind()
            End If

        ElseIf e.CommandName = "RemoveFilter" Then
            rgReconciliation.AllowFilteringByColumn = False
            ClearFilterExpression(rgChecks)
            TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "ShowFilter"
            If hfGrpID.Value <> "" Then
                BindReconciliation()
            Else
                rgReconciliation.DataSourceID = ""
                rgReconciliation.DataSource = String.Empty
                rgReconciliation.Rebind()
            End If

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgChecks)
            rgReconciliation.AllowFilteringByColumn = True
            If hfGrpID.Value <> "" Then
                BindReconciliation()
            Else
                rgReconciliation.DataSourceID = ""
                rgReconciliation.DataSource = String.Empty
                rgReconciliation.Rebind()
            End If
        End If
    End Sub

    Protected Sub rgReconciliation_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReconciliation.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgReconciliation.AllowFilteringByColumn Then
                If rgReconciliation.MasterTableView.CommandItemDisplay <> GridCommandItemDisplay.None Then
                    TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Hide Filter"
                    TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "RemoveFilter"
                End If
            ElseIf Not rgReconciliation.AllowFilteringByColumn Then
                If rgReconciliation.MasterTableView.CommandItemDisplay <> GridCommandItemDisplay.None Then
                    TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).CommandName = "ShowFilter"
                    TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsShowFilter"), LinkButton).Text = "Show Filter"
                    TryCast(rgReconciliation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCBRcptsClrFilter"), LinkButton).Visible = False
                End If
            End If
        End If
    End Sub

    Protected Sub btnClick_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClick.Click
        If hfGrpID.Value <> "" Then
            BindReconciliation()
        Else
            rgReconciliation.DataSource = String.Empty
        End If
    End Sub

    Public Sub BindReconciliation()
        sdsCbrReconciliation.SelectCommand = " SELECT " & _
                                                     " cra.cbr_rct_all_id                        		CbrRctAllID " & _
                                                     " , cra.statement_date			                    StatementDate " & _
                                                     " , cra.status				                        Status " & _
                                                     " , NVL(cra.group_disbursement_amount,0)	        DisbursedAmt " & _
                                                     " , NVL(cra.edh_admin_fee_amount,0)		        AdminAmt " & _
                                                     " , cr.bill_period				                    BilledFor   " & _
                                                     " , bd.bil_hdr_id				                    BillNum " & _
                                                     " , cr.amount				                        Amount " & _
                                                     " , cr.adjustment_flag			                    AdjFlag " & _
                                                     " , cr.document_num			                    DocNum " & _
                                                     " , g.grp_num				                        GrpNum " & _
                                                     " , g.name				                            GrpName " & _
                                                     " , p.fid_ssn				                        SSN " & _
                                                     " , p.first_name				                    FirstName " & _
                                                     " , p.name				                            Name " & _
                                                     " , rl.rep_loc_code				                Location " & _
                                                     " , p.member_id                                    MemberID " & _
                                                "  FROM " & _
                                                     "  cobra_receipt_alloc	cra " & _
                                                     " LEFT JOIN bill_details	bd	ON ( bd.bil_dtl_id = cra.bil_dtl_id ) " & _
                                                     " LEFT JOIN " & _
                                                     " ( " & _
                                                          " cobra_receipts  cr " & _
                                                          " JOIN groups	g  	ON ( g.grp_id = cr.grp_id ) " & _
                                                          " JOIN parties	p  	ON ( p.pty_id = cr.pty_id) " & _
                                                          " JOIN reporting_locations rl 	ON ( rl.rep_loc_id = cr.rep_loc_id ) " & _
                                                     " ) ON ( cr.cbr_rec_id = cra.cbr_rec_id ) " & _
                                                " WHERE " & _
                                                     " cra.status IN ( 'CHECK', 'CREDITED','REFUND') " & _
                                                     " AND  cr.grp_id =" & hfGrpID.Value
        rgReconciliation.DataSourceID = sdsCbrReconciliation.ID
        rgReconciliation.Rebind()

    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillCount(ByVal bill_hdr_id As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retval As String = "SUCCESS"
        Dim count As Int32

        Try
            query = " SELECT " & _
                            " count(*) " & _
                    " FROM " & _
                            " bill_hdrs bh " & _
                            " ,bill_status_types bs " & _
                    " WHERE " & _
                            " bh.bil_hdr_id =" & bill_hdr_id & _
                            " AND bh.bil_sta_id =  bs.bil_sta_id " & _
                            " AND bs.bill_status_code ='APPROVED' "
            con.Open()
            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar
            If count = 0 Then
                retval = "There is no Bill. User can not change to VOID Transaction"
            End If

        Catch ex As Exception
            retval = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retval
    End Function

    Protected Sub rgChecks_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChecks.ItemCommand
        If e.CommandName = "ShowFilter" Then

            rgChecks.AllowFilteringByColumn = True
            TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "RemoveFilter"
            If hfStmtDate.Value <> "" Then
                BindChecks()
            Else
                rgChecks.DataSourceID = ""
                rgChecks.DataSource = String.Empty
                rgChecks.Rebind()
            End If

        ElseIf e.CommandName = "RemoveFilter" Then
            rgChecks.AllowFilteringByColumn = False
            ClearFilterExpression(rgChecks)
            TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "ShowFilter"
            If hfStmtDate.Value <> "" Then
                BindChecks()
            Else
                rgChecks.DataSourceID = ""
                rgChecks.DataSource = String.Empty
                rgChecks.Rebind()
            End If

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgChecks)
            rgChecks.AllowFilteringByColumn = True
            If hfStmtDate.Value <> "" Then
                BindChecks()
            Else
                rgChecks.DataSourceID = ""
                rgChecks.DataSource = String.Empty
                rgChecks.Rebind()
            End If

        ElseIf e.CommandName = RadGrid.FilterCommandName Or e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "Sort" Or e.CommandName = "RebindGrid" Then
            BindChecks()
            rgChecks.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridBoundColumn Then
                Dim RoutingTemp As GridBoundColumn = TryCast(RoutingCol, GridBoundColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgChecks.MasterTableView.GetColumn("GrpNum").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("GrpNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChecks.MasterTableView.GetColumn("SSN").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChecks.MasterTableView.GetColumn("MemberID").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("MemberID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChecks.MasterTableView.GetColumn("LastName").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("LastName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChecks.MasterTableView.GetColumn("FirstName").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("FirstName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChecks.MasterTableView.GetColumn("ReimbAmt").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("ReimbAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgChecks.MasterTableView.GetColumn("Location").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("Location").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChecks.MasterTableView.GetColumn("BillDate").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("BillDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgChecks.MasterTableView.GetColumn("Status").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("Status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgChecks.MasterTableView.GetColumn("GrpName").CurrentFilterValue = "" Then
            rgChecks.MasterTableView.GetColumn("GrpName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReconciliation.MasterTableView.GetColumn("SSN").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("MemberID").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("MemberID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("FirstName").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("FirstName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("Name").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("Name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("StatementDate").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("StatementDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReconciliation.MasterTableView.GetColumn("BilledFor").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("BilledFor").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReconciliation.MasterTableView.GetColumn("DisbursedAmt").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("DisbursedAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReconciliation.MasterTableView.GetColumn("AdminAmt").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("AdminAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReconciliation.MasterTableView.GetColumn("Amount").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("Amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReconciliation.MasterTableView.GetColumn("BillNum").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("BillNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("DocNum").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("DocNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("GrpNum").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("GrpNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("Location").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("Location").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReconciliation.MasterTableView.GetColumn("GrpName").CurrentFilterValue = "" Then
            rgReconciliation.MasterTableView.GetColumn("GrpName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgChecks_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgChecks.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgChecks.AllowFilteringByColumn Then
                TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgChecks.AllowFilteringByColumn Then
                TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgChecks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class

Public Class StmtDate
    Private _StmtDate As String
    Private _StatementDate As String
    Private _errMsg As String

    Public Property StmtDate() As String
        Get
            Return Me._StmtDate
        End Get
        Set(ByVal value As String)
            If Me._StmtDate <> value Then
                Me._StmtDate = value
            End If
        End Set
    End Property

    Public Property StatementDate() As String
        Get
            Return Me._StatementDate
        End Get
        Set(ByVal value As String)
            If Me._StatementDate <> value Then
                Me._StatementDate = value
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