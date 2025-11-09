'========================================================================================================================
''Purpose : To Print ERA's and EOB's

''  Who                       When             What
''---------------            ------------     ----------------------
'' Nandini R ,                04-Nov-2022      Initial
'' Priyadharshini P
'========================================================================================================================
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports ReportsWS
Partial Class MailRoom_PrintERAAndEOBs
    Inherits System.Web.UI.Page
    Dim l_connString As New ConnString
    Dim Report As New wsBackStage
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsFindBatch.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            If Request("Formvalue") IsNot Nothing And Request("Formvalue") <> "" Then
                hfERABatID.Value = Request("Formvalue")
                RebindBatchID()
                RebindERAPayments()
                RebindEOBPayments()
            End If
        End If

        If hfERABatID.Value = 0 Then
            rgERAPayments.DataSourceID = ""
            rgERAPayments.DataSource = String.Empty
            rgEOBPayments.DataSourceID = ""
            rgEOBPayments.DataSource = String.Empty
        End If
    End Sub
    Protected Sub RebindBatchID()
        Dim con As New OracleConnection
        Dim cmd As OracleCommand
        Dim query As String
        Dim dtBatch As New DataTable
        Dim daBatch As New OracleDataAdapter
        Try
            con.ConnectionString = l_connString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " SELECT                                " &
                    "           era_bat_id                  " &
                    "           ,  description              " &
                    "           ,  era_status               " &
                    "           ,  era_print_status         " &
                    "           ,  era_bat_date             " &
                    " FROM                                  " &
                    "           era_batches                 " &
                    " WHERE era_bat_id = :P_BAT_ID          "
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_BAT_ID", OracleType.Number, 10).Value = IIf(hfERABatID.Value = "", DBNull.Value, hfERABatID.Value)
            cmd.ExecuteReader()
            daBatch.SelectCommand = cmd
            daBatch.Fill(dtBatch)
            If dtBatch.Rows.Count > 0 Then
                rntbEditBatch.Text = dtBatch.Rows(0)("era_bat_id")
                rtbEditBatName.Text = dtBatch.Rows(0)("description").ToString()
                rtbACHFileStatus.Text = dtBatch.Rows(0)("era_status").ToString()
                rtbPrintStatus.Text = dtBatch.Rows(0)("era_print_status").ToString()
                rtbBatDate.Text = Format(dtBatch.Rows(0)("era_bat_date"), "MM-dd-yyyy")
            End If
        Catch ex As Exception
            ramERABatch.Alert(ex.Message.ToString.Replace("""", " '"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub rgFndERABatch_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFndERABatch.ItemCommand
        If e.CommandName = "Filter" Or e.CommandName = "Sort" Or e.CommandName = "ChangePageSize" Or e.CommandName = "RowClick" Then
            rgFndERABatch.Rebind()
            rwFndERABatch.VisibleOnPageLoad = True
        End If
    End Sub
    Protected Sub rbBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbBatch.Click
        RebindERAPayments()
        RebindEOBPayments()
        rwFndERABatch.VisibleOnPageLoad = False
    End Sub
    Protected Sub RebindERAPayments()
        Dim ERAPymntQury As String = " SELECT                                                                           " &
                                     "             et.era_txn_id                                                        " &
                                     "             , et.cli_bank_name                                                   " &
                                     "             , et.cli_acc_num                                                     " &
                                     "             , et.prov_tin                                                        " &
                                     "             , et.prov_name                                                       " &
                                     "             , et.prov_bank_name                                                  " &
                                     "             , et.prov_acc_num                                                    " &
                                     "             , et.era_amount                                                      " &
                                     "             , et.era_status                                                      " &
                                     "             , et.era_ref_no                                                      " &
                                     "             , et.era_date        paid_date                                       " &
                                     "             , eb.era_bat_date                                                    " &
                                     " FROM                                                                             " &
                                     "             era_batches            eb                                            " &
                                     "             JOIN era_transactions  et     ON ( eb.era_bat_id = et.era_bat_id )   " &
                                     " WHERE                                                                            " &
                                     "             et.era_bat_id = :P_ERA_BAT_ID                                        "
        sdsERAPayments.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsERAPayments.SelectParameters.Add("P_ERA_BAT_ID", hfERABatID.Value)
        sdsERAPayments.SelectCommand = ERAPymntQury
        rgERAPayments.DataSourceID = sdsERAPayments.ID
        rgERAPayments.DataBind()
    End Sub
    Protected Sub rgERAPayments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgERAPayments.ItemCommand
        If e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "Sort" Then
            RebindERAPayments()
        End If
        rwFndERABatch.VisibleOnPageLoad = False
    End Sub
    Protected Sub RebindEOBPayments()
        Dim EOBPymntQury As String = " SELECT                                 " &
                                     "        eelv.era_bat_id                 " &
                                     "        , eelv.insured_pty_id           " &
                                     "        , eelv.name                     " &
                                     "        , eelv.first_name               " &
                                     "        , eelv.fid_ssn                  " &
                                     "        , eelv.member_id                " &
                                     " FROM                                   " &
                                     "        era_eob_list_view         eelv  " &
                                     " WHERE                                  " &
                                     "        eelv.era_bat_id = :P_ERA_BAT_ID " &
                                     " ORDER BY                               " &
                                     "        eelv.name                       " &
                                     "        , eelv.first_name               " &
                                     "        , eelv.fid_ssn                  "
        sdsEOBPayments.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsEOBPayments.SelectParameters.Add("P_ERA_BAT_ID", hfERABatID.Value)
        sdsEOBPayments.SelectCommand = EOBPymntQury
        rgEOBPayments.DataSourceID = sdsEOBPayments.ID
        rgEOBPayments.DataBind()
    End Sub
    Protected Sub rgEOBPayments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEOBPayments.ItemCommand
        If e.CommandName = "ChangePageSize" Or e.CommandName = "Sort" Or e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Then
            RebindEOBPayments()

        ElseIf e.CommandName = "ShowFilter" Then
            rgEOBPayments.AllowFilteringByColumn = True
            ClearFilterExpression(rgEOBPayments)
            RebindEOBPayments()
            TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgEOBPayments.AllowFilteringByColumn = False
            RebindEOBPayments()
            TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgEOBPayments.AllowFilteringByColumn = False

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEOBPayments)
            RebindEOBPayments()
        End If
        rwFndERABatch.VisibleOnPageLoad = False
    End Sub
    Protected Sub rgEOBPayments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEOBPayments.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgEOBPayments.AllowFilteringByColumn Then
                TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgEOBPayments.AllowFilteringByColumn Then
                TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgEOBPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        If rgEOBPayments.MasterTableView.GetColumn("fid_ssn").CurrentFilterValue = "" Then
            rgEOBPayments.MasterTableView.GetColumn("fid_ssn").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEOBPayments.MasterTableView.GetColumn("member_id").CurrentFilterValue = "" Then
            rgEOBPayments.MasterTableView.GetColumn("member_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEOBPayments.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgEOBPayments.MasterTableView.GetColumn("name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEOBPayments.MasterTableView.GetColumn("first_name").CurrentFilterValue = "" Then
            rgEOBPayments.MasterTableView.GetColumn("first_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub
    Protected Sub rgFndERABatch_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFndERABatch.PreRender
        If rgFndERABatch.MasterTableView.GetColumn("era_bat_id").CurrentFilterValue = "" Then
            rgFndERABatch.MasterTableView.GetColumn("era_bat_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgFndERABatch.MasterTableView.GetColumn("description").CurrentFilterValue = "" Then
            rgFndERABatch.MasterTableView.GetColumn("description").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgFndERABatch.MasterTableView.GetColumn("batch_date").CurrentFilterValue = "" Then
            rgFndERABatch.MasterTableView.GetColumn("batch_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgFndERABatch.MasterTableView.GetColumn("era_status").CurrentFilterValue = "" Then
            rgFndERABatch.MasterTableView.GetColumn("era_status").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub
    Protected Sub imgEFTBatFnd_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        rgFndERABatch.MasterTableView.GetColumn("era_bat_id").CurrentFilterValue = ""
        rgFndERABatch.MasterTableView.GetColumn("description").CurrentFilterValue = ""
        rgFndERABatch.MasterTableView.GetColumn("batch_date").CurrentFilterValue = ""
        rgFndERABatch.MasterTableView.GetColumn("era_status").CurrentFilterValue = "READY"
        rgFndERABatch.MasterTableView.FilterExpression = "([era_status] LIKE 'READY%')"
        rgFndERABatch.Rebind()
        rwFndERABatch.VisibleOnPageLoad = True
    End Sub
    Protected Sub rtsPrintTabs_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsPrintTabs.TabClick
        rwFndERABatch.VisibleOnPageLoad = False
        If hfERABatID.Value <> 0 Then
            If rtsPrintTabs.SelectedTab.Value = "PrintERA" Then
                RebindERAPayments()
            ElseIf rtsPrintTabs.SelectedTab.Value = "PrintEOB" Then
                RebindEOBPayments()
            End If
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
            If TypeOf RoutingCol Is GridBoundColumn Then
                Dim RoutingTemp As GridBoundColumn = TryCast(RoutingCol, GridBoundColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPrintERAsAndEOBs(ByVal paramlist As String, ByVal trdxReportName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", trdxReportName, paramlist, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertBatchPrint(ByVal InsuredPtyId As String) As String
        Dim ErrMsg As OracleParameter
        Dim PrntBatId As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim PrintBatchId As String = ""
        Dim query As String = ""

        Try
            query = " DECLARE                                                                                                                   " &
                    "        l_prt_bat_id  	    NUMBER(10);                                                                                     " &
                    "          BEGIN                                                                                                            " &
                    "                  SELECT cla_prt_bat_seq.nextval into l_prt_bat_id FROM dual ;                                             " &
                    "                  FOR rec IN (                                                                                             " &
                    "                         SELECT insured_pty_id                                                                             " &
                    "                  FROM era_eob_list_view                                                                                   " &
                    "                  WHERE                                                                                                    " &
                    "                         INSTR ( ',' || TRIM(:P_INS_PTY_ID) || ',' , ',' || insured_pty_id || ',' ) > 0                    " &
                    "       )                                                                                                                   " &
                    "                  LOOP                                                                                                     " &
                    "                         INSERT into check_batch_print(prt_bat_id, chk_reg_id) values (l_prt_bat_id ,rec.insured_pty_id);  " &
                    "                  END LOOP;                                                                                                " &
                    "                  :P_MESSAGE :='SUCCESS';                                                                                  " &
                    "                  :P_PRNT_BAT_ID := l_prt_bat_id;                                                                          " &
                    "          EXCEPTION                                                                                                        " &
                    "                  WHEN OTHERS THEN                                                                                         " &
                    "                  :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ;                                                    " &
                    "                  :P_PRNT_BAT_ID := '';                                                                                    " &
                    "          END;         "
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(query, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(query, con)

            End If
            cmd.Parameters.Add("P_INS_PTY_ID", OracleType.VarChar, 4000).Value = IIf(InsuredPtyId = "", DBNull.Value, InsuredPtyId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            PrntBatId = New OracleParameter("P_PRNT_BAT_ID", OracleType.Number, 10)
            PrntBatId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrntBatId)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                PrintBatchId = ErrMsg.Value
            Else
                If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                            HttpContext.Current.Session("TransCreatePaymentBatch").commit()
                            HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                        End If
                    End If
                End If
                PrintBatchId = PrntBatId.Value
            End If
        Catch ex As Exception
            PrintBatchId = ex.Message.ToString.Replace("""", "'")
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                    End If
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try
        Return PrintBatchId
    End Function
    Protected Sub rbPrntERA_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrntERA.Click
        Dim trdxparam As String = ""
        Dim repName As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim retVal As String

        Dim outputresult = PrintERA()
        If outputresult.Split("|")(0) = "SUCCESS" Then
            repName = "ACH"
            trdxparam = "+P_ERA_BAT_ID=" + hfERABatID.Value + "+P_PRINT_CHECK_STUBS=Y" + "+P_VIEW_ONLY=Y" + "+P_PRINT_ZERO_DOLLAR_FLEX_CHECK=N" + "|" + outputresult.Split("|")(1)
            ReportsWSObj.Timeout = "600000"
            retVal = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", repName, trdxparam, "pdf")
            If retVal.Split("|")(0) = "SUCCESS" Then
                hfParam.Value = retVal.Split("|")(1)
                Dim PrintQry As String = " BEGIN                                                            " &
                                         "     UPDATE                                                       " &
                                         "        era_batches                                               " &
                                         "     SET                                                          " &
                                         "        era_print_status = 'PRINTED'                              " &
                                         "     WHERE                                                        " &
                                         "         era_bat_id = :P_ERA_BAT_ID ;                             " &
                                         "         :P_MESSAGE := 'SUCCESS' ;                                " &
                                         " EXCEPTION                                                        " &
                                         " WHEN OTHERS THEN                                                 " &
                                         "         :P_MESSAGE := 'Error in Print All ERA - ' || SQLERRM ;   " &
                                         " END ; "
                Try
                    con.Open()
                    cmd = New OracleCommand(PrintQry, con)
                    cmd.CommandType = Data.CommandType.Text
                    cmd.Parameters.Add("P_ERA_BAT_ID", OracleType.Number, 10).Value = IIf(hfERABatID.Value = "", DBNull.Value, hfERABatID.Value)
                    ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    ErrMsg.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(ErrMsg)
                    cmd.ExecuteNonQuery()
                    ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                    If ErrMsg.Value <> "SUCCESS" Then
                        ramERABatch.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                    Else
                        rtbPrintStatus.Text = "PRINTED"
                    End If
                Catch ex As Exception
                    ramERABatch.Alert(ex.Message.ToString.Replace("""", " '"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
                ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ShowGeneratedReport();", True)
            Else
                RadAjaxManager.GetCurrent(Me).Alert(retVal.Split("|")(1))
            End If
        End If
        rwFndERABatch.VisibleOnPageLoad = False
    End Sub
    Public Function PrintERA() As String
        Dim l_sqlconnstr As New ConnString
        Dim l_PrtBatId, ErrMsg As New OracleParameter
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd, cmdPrntERA As New OracleCommand
        Dim selERAId As String = ""
        Dim l_selectederatxnid As String = ""
        Dim result As String = ""

        If hfERATxn.Value <> "" Then
            Try
                Dim query As String = " DECLARE                                                                                                        " &
                                      "       l_prt_bat_id      NUMBER(10);                                                                            " &
                                      " BEGIN                                                                                                          " &
                                      "       SELECT cla_prt_bat_seq.nextval INTO l_prt_bat_id FROM dual ;                                             " &
                                      "       FOR rec IN (                                                                                             " &
                                      "                       SELECT era_txn_id  FROM era_transactions                                                 " &
                                      "                       WHERE                                                                                    " &
                                      "                             INSTR ( ',' || TRIM(:P_ERA_TXN_ID) || ',' , ',' || era_txn_id || ',' ) > 0         " &
                                      "                  )                                                                                             " &
                                      "       LOOP                                                                                                     " &
                                      "           INSERT INTO check_batch_print(prt_bat_id, chk_reg_id) VALUES (l_prt_bat_id ,rec.era_txn_id);         " &
                                      "       END LOOP;                                                                                                " &
                                      "       :P_MESSAGE :='SUCCESS';                                                                                  " &
                                      "       :P_PRNT_BAT_ID := l_prt_bat_id;                                                                          " &
                                      " EXCEPTION                                                                                                      " &
                                      "       WHEN OTHERS THEN                                                                                         " &
                                      "       :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ;                                                    " &
                                      "       :P_PRNT_BAT_ID := '';                                                                                    " &
                                      " END ;   "
                If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                    If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                            cmd = New OracleCommand(query, Session("ConnCreatePaymentBatch"))
                            cmd.Transaction = Session("TransCreatePaymentBatch")
                        Else
                            con.Open()
                            cmd = New OracleCommand(query, con)
                        End If
                    End If
                Else
                    con.Open()
                    cmd = New OracleCommand(query, con)
                End If
                cmd.Parameters.Add("P_ERA_TXN_ID", OracleType.VarChar, 4000).Value = IIf(hfERATxn.Value = "", DBNull.Value, hfERATxn.Value)
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                l_PrtBatId = New OracleParameter("P_PRNT_BAT_ID", OracleType.Number, 10)
                l_PrtBatId.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(l_PrtBatId)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    selERAId = ErrMsg.Value
                Else
                    If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                        If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                            If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                                HttpContext.Current.Session("TransCreatePaymentBatch").commit()
                                HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                            End If
                        End If
                    End If
                    selERAId = l_PrtBatId.Value
                End If
            Catch ex As Exception
                selERAId = ex.Message.ToString.Replace("""", "'")
                If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                        If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                            HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                        End If
                        HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                    End If
                End If
            Finally
                If con.State = ConnectionState.Open Then
                    con.Close()
                End If
                cmd.Dispose()
            End Try
        End If

        Try
            Dim qry As String = "select eft_pkg.ach_rep_era_txn(:P_ERA_BAT_ID, :P_SEL_ERA) from dual"

            If con.State = ConnectionState.Closed Then
                con.Open()
            End If
            cmdPrntERA = New OracleCommand(qry, con)
            cmdPrntERA.Parameters.Add("P_ERA_BAT_ID", OracleType.Int32).Value = IIf(hfERABatID.Value = "", DBNull.Value, hfERABatID.Value)
            cmdPrntERA.Parameters.Add("P_SEL_ERA", OracleType.Int32).Value = IIf(selERAId = "", DBNull.Value, selERAId)
            l_selectederatxnid = cmdPrntERA.ExecuteScalar
            ErrMsg.Value = "SUCCESS"
        Catch ex As Exception
            ramERABatch.Alert(ex.Message.ToString.Replace("""", " '"))
            If Not Session("ConnCreatePaymentBatch") Is Nothing Then
                If Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        Session("TransCreatePaymentBatch").RollBack()
                    End If
                    Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
            cmd.Dispose()
        End Try
        result = ErrMsg.Value + "|" + l_selectederatxnid
        Return result
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class