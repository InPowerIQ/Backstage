'========================================================================
' Purpose : ClaimsTurnAround
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
''Vijayalakshmi       27-May-2016           Initial
''
''Vijayalakshmi       05-Aug-2016           Variable name changed
''
''Vijayalakshmi       10-Aug-2016           Default date changed with in Not.Page.IsPostBack
''
''Vijayalakshmi       19-Sep-2016           Added LoadingPanel for PrintReport button.
''
''Freeda.S.N          2-Nov-16              Use GetServerCurrentDate function for Retriving CurrentDate in rbPrintReport_OnClientClicking function.
''
''Anusha              06-Dec-2018           Changed Report calling path via ReportsWS webservice.
''
''Sahimeenal K        25-Mar-2020           To change the datatype of oracleParameter VarChar to Char
''=======================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.IO
Imports System.Configuration
Imports System.Data
Imports ReportsWS

Partial Class Claims_ClaimsTurnAround
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim report As New wsBackStage
    Dim totalSlot1 As String = ""
    Dim totalSlot2 As String = ""
    Dim totalSlot3 As String = ""
    Dim totalSlot4 As String = ""
    Dim totalSlot5 As String = ""
    Dim totalSlot6 As String = ""
    Dim totalSlot7 As String = ""


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        sdsClaimTurnAround.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        ''assign all_users for Name field
        If rcbUser.SelectedValue = "" Then
            rtbClaimName.Text = "ALL USERS"
        End If

        If Not Page.IsPostBack Then
            ''Initially bind the today date in receivedDate Field
            Dim rdpReceivedBefore As RadDatePicker = TryCast(FindControl("rdpReceivedBefore"), RadDatePicker)
            rdpReceivedBefore.SelectedDate = Date.Today
            rgClaimTurnAround.DataSource = ""
            rgClaimTurnAround.Rebind()
        End If
    End Sub

    ''Added by Anusha on 06-Dec-2018 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimsTurnaroundReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimsTurnaround", ParamList, "pdf")
        Return OutFileName
    End Function

    ''Added Vijayalakshmi-05-05-2016-From Date Validation
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFromDate(ByVal fromDate As String) As String
        Dim con As New OracleConnection
        Dim l_SqlConnstr As New ConnString
        con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        Try
            query = "DECLARE " & _
                        "l_cnt   NUMBER; " & _
                  " BEGIN " & _
                        "/* -- If the Date entered is on Holiday or Weekend, let the user warn */  " & _
                        " IF :P_FROM_DATE IS NOT NULL THEN " & _
                            " SELECT  " & _
                                " count(*)  " & _
                            " INTO " & _
                                "l_cnt     " & _
                            " FROM " & _
                                "holidays " & _
                            " WHERE " & _
                                " hol_date = :P_FROM_DATE ;  " & _
                            " IF l_cnt <> 0 OR TO_CHAR(TO_DATE(:P_FROM_DATE), 'D') IN ( '7', '1' ) THEN " & _
                                 " :P_MESSAGE :='The Date entered is on WeekEnd or Holiday..'; " & _
                                 " RETURN ; " & _
                            " END IF; " & _
                        " END IF;  " & _
                             " :P_MESSAGE:='SUCCESS'; " & _
                         " EXCEPTION " & _
                            " 	WHEN OTHERS THEN " & _
                                    " 	:P_MESSAGE := SQLERRM ; " & _
                  " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_FROM_DATE", OracleType.DateTime, 10).Value = fromDate
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format(ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rbGetSummary_Click(sender As Object, e As System.EventArgs) Handles rbGetSummary.Click
        rtbAsOf.Text = Format(DateTime.Now.ToString("MM-dd-yyy hh:mm:ss tt"))
        getClaimStatus()
    End Sub

    Protected Sub getClaimStatus()
        Dim daClaimStatus As New OracleDataAdapter
        Dim dsClaimStatus As New System.Data.DataSet

        Try
            Dim query As String = " SELECT " & _
                                         "   clm_sta_code		clm_sta_code " & _
                                         " , clm_sta_id		    clm_sta_id " & _
                                         " , complete_flag		complete_flag " & _
                                         " , slot1			    slot1 " & _
                                         " , slot2			    slot2 " & _
                                         " , slot3			    slot3 " & _
                                         " , slot4	            slot4 " & _
                                         " , slot5	            slot5 " & _
                                         " , slot6			    slot6 " & _
                                         " , slot7			    TotalSlot " & _
                                  " FROM " & _
                                         " ( " & _
                                             " SELECT " & _
                                                   " clm_sta_code " & _
                                                   " , clm_sta_id " & _
                                                   " , complete_flag " & _
                                                   " , NVL(slot, 7)                              slot  " & _
                                                   " , COUNT(*)   cnt " & _
                                            " FROM " & _
                                                   " ( " & _
                                                    " SELECT   " & _
                                                             " cs.clm_sta_code                                  clm_sta_code " & _
                                                             " , cs.clm_sta_id                                   clm_sta_id " & _
                                                             " , ch.complete_flag                               complete_flag " & _
                                                             " , DECODE(SIGN(ecs_pkg.calc_work_days(ch.received_date, :P_AS_OF_DATE) - 11) " & _
                                                              " , -1, DECODE(SIGN(ecs_pkg.calc_work_days(ch.received_date, :P_AS_OF_DATE) - 8) " & _
                                                               " , -1, DECODE(SIGN(ecs_pkg.calc_work_days(ch.received_date, :P_AS_OF_DATE) -7) " & _
                                                                 " , -1, DECODE(SIGN(ecs_pkg.calc_work_days(ch.received_date, :P_AS_OF_DATE) -6) " & _
                                                                   " , -1, DECODE(SIGN(ecs_pkg.calc_work_days(ch.received_date, :P_AS_OF_DATE) -5) " & _
                                                                    " , -1, 6 " & _
                                                                    " , 5 " & _
                                                                    " ) " & _
                                                                   " , 4 " & _
                                                                   " ) " & _
                                                                 " , 3 " & _
                                                                 " ) " & _
                                                               " , 2 " & _
                                                               " ) " & _
                                                              " , 1 " & _
                                                              " )	                                            slot " & _
                                                   " FROM      " & _
                                                         "   claim_status cs   " & _
                                                         " , claim_hdrs ch    " & _
                                                   " WHERE " & _
                                                         " cs.clm_sta_code IN ( 'PRELOG', 'REPRICE', 'ADJUDICATE', 'AUDIT', 'PAY') " & _
                                                         " AND cs.clm_sta_id = ch.clm_sta_id " & _
                                                         " AND ch.received_date < :P_AS_OF_DATE " & _
                                                         " AND NOT EXISTS " & _
                                                         " ( " & _
                                                                     " SELECT  " & _
                                                                              " 1 " & _
                                                                     " FROM " & _
                                                                           "   claim_hdrs      orig_clm_hdr " & _
                                                                           " , claim_hdrs    this_clm_hdr " & _
                                                                    " WHERE " & _
                                                                           " this_clm_hdr.clm_hdr_id           = ch.clm_hdr_id " & _
                                                                           " AND this_clm_hdr.orig_clm_hdr_id      = orig_clm_hdr.clm_hdr_id " & _
                                                                           " AND orig_clm_hdr.reversal_clm_hdr_id  = ch.clm_hdr_id " & _
                                                        " ) " & _
                                                            " AND DECODE( :P_ORG_USR_ID , NULL, ch.org_usr_id, :P_ORG_USR_ID ) = ch.org_usr_id    " & _
                                                            " AND EXISTS     " & _
                                                         " (     " & _
                                                              " ( " & _
                                                                        " SELECT " & _
                                                                                " 1 " & _
                                                                        " FROM " & _
                                                                                " DUAL " & _
                                                                        " WHERE " & _
                                                                                 " :P_CLAIM_TYPE = 'A' " & _
                                                                         " UNION ALL " & _
                                                                         " SELECT " & _
                                                                                " 1 " & _
                                                                          " FROM " & _
                                                                                " claim_hdrs   ch2 " & _
                                                                          " WHERE " & _
                                                                                " :P_CLAIM_TYPE = 'P' " & _
                                                                                " AND ch2.clm_hdr_id = ch.clm_hdr_id " & _
                                                                                " AND not_pkg.claim_has_rmi_pend (ch2.clm_hdr_id) = ecs_pkg.const_true " & _
                                                                          " UNION ALL " & _
                                                                          " SELECT " & _
                                                                                " 1 " & _
                                                                          " FROM " & _
                                                                                " claim_hdrs   ch2 " & _
                                                                          " WHERE " & _
                                                                                " :P_CLAIM_TYPE= 'E' " & _
                                                                                " AND ch2.clm_hdr_id = ch.clm_hdr_id " & _
                                                                                " AND not_pkg.claim_has_rmi_pend (ch2.clm_hdr_id) = ecs_pkg.const_false " & _
                                                                " ) " & _
                                                        " ) " & _
                                                " ) " & _
                                          " GROUP BY " & _
                                                   "   clm_sta_code " & _
                                                   " , clm_sta_id " & _
                                                   " , complete_flag " & _
                                                   " , ROLLUP (slot) " & _
                                          " ) " & _
                                 " PIVOT " & _
                                         " ( " & _
                                              " max (cnt) " & _
                                              " FOR slot IN ('1' as slot1, '2' as slot2, '3' as slot3, '4' as slot4, '5' as slot5,'6' as slot6, '7' as slot7) " & _
                                         " ) " & _
                                 " ORDER BY " & _
                                            "   clm_sta_id " & _
                                            " , complete_flag  "


            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(query, con)

            If rcbUser.SelectedValue <> "" Then
                cmd.Parameters.Add(New OracleParameter("P_ORG_USR_ID", OracleType.Number, 10)).Value = rcbUser.SelectedValue
            Else
                cmd.Parameters.Add(New OracleParameter("P_ORG_USR_ID", OracleType.Number, 10)).Value = DBNull.Value
            End If
            cmd.Parameters.Add(New OracleParameter("P_CLAIM_TYPE", OracleType.VarChar, 10)).Value = rcbFor.SelectedValue

            cmd.Parameters.Add(New OracleParameter("P_AS_OF_DATE", OracleType.DateTime)).Value = rdpReceivedBefore.SelectedDate
            daClaimStatus.SelectCommand = cmd
            daClaimStatus.Fill(dsClaimStatus)

            rgClaimTurnAround.DataSource = dsClaimStatus
            rgClaimTurnAround.Rebind()

        Catch ex As Exception
            ramClaimStatus.Alert(ex.Message.Replace("""", "'"))
        Finally
            dsClaimStatus.Dispose()
            daClaimStatus.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rgClaimTurnAround_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimTurnAround.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            Dim rtbslot1 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot1"), RadTextBox)
            Dim rtbSlot2 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot2"), RadTextBox)
            Dim rtbSlot3 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot3"), RadTextBox)
            Dim rtbSlot4 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot4"), RadTextBox)
            Dim rtbSlot5 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot5"), RadTextBox)
            Dim rtbSlot6 As RadTextBox = DirectCast(e.Item.FindControl("rtbSlot6"), RadTextBox)
            Dim rtbTotal As RadTextBox = DirectCast(e.Item.FindControl("rtbTotal"), RadTextBox)


            If rtbslot1.Text <> "" Then
                If totalSlot1 = "" Then
                    totalSlot1 = Convert.ToInt32(rtbslot1.Text)
                Else
                    totalSlot1 = Convert.ToInt32(totalSlot1) + Convert.ToInt32(rtbslot1.Text)
                End If
            End If

            If rtbSlot2.Text <> "" Then
                If totalSlot2 = "" Then
                    totalSlot2 = Convert.ToInt32(rtbSlot2.Text)
                Else
                    totalSlot2 = Convert.ToInt32(totalSlot2) + Convert.ToInt32(rtbSlot2.Text)
                End If
            End If

            If rtbSlot3.Text <> "" Then
                If totalSlot3 = "" Then
                    totalSlot3 = Convert.ToInt32(rtbSlot3.Text)
                Else
                    totalSlot3 = Convert.ToInt32(totalSlot3) + Convert.ToInt32(rtbSlot3.Text)
                End If
            End If

            If rtbSlot4.Text <> "" Then
                If totalSlot4 = "" Then
                    totalSlot4 = Convert.ToInt32(rtbSlot4.Text)
                Else
                    totalSlot4 = Convert.ToInt32(totalSlot4) + Convert.ToInt32(rtbSlot4.Text)
                End If
            End If

            If rtbSlot5.Text <> "" Then
                If totalSlot5 = "" Then
                    totalSlot5 = Convert.ToInt32(rtbSlot5.Text)
                Else
                    totalSlot5 = Convert.ToInt32(totalSlot5) + Convert.ToInt32(rtbSlot5.Text)
                End If
            End If

            If rtbSlot6.Text <> "" Then
                If totalSlot6 = "" Then
                    totalSlot6 = Convert.ToInt32(rtbSlot6.Text)
                Else
                    totalSlot6 = Convert.ToInt32(totalSlot6) + Convert.ToInt32(rtbSlot6.Text)
                End If
            End If

            If rtbTotal.Text <> "" Then
                If totalSlot7 = "" Then
                    totalSlot7 = Convert.ToInt32(rtbTotal.Text)
                Else
                    totalSlot7 = Convert.ToInt32(totalSlot7) + Convert.ToInt32(rtbTotal.Text)
                End If
            End If

        ElseIf TypeOf e.Item Is GridFooterItem Then
            Dim rtbTotalSlot1 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot1"), RadTextBox)
            rtbTotalSlot1.Text = totalSlot1
            Dim rtbTotalSlot2 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot2"), RadTextBox)
            rtbTotalSlot2.Text = totalSlot2
            Dim rtbTotalSlot3 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot3"), RadTextBox)
            rtbTotalSlot3.Text = totalSlot3
            Dim rtbTotalSlot4 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot4"), RadTextBox)
            rtbTotalSlot4.Text = totalSlot4
            Dim rtbTotalSlot5 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot5"), RadTextBox)
            rtbTotalSlot5.Text = totalSlot5
            Dim rtbTotalSlot6 As RadTextBox = DirectCast(e.Item.FindControl("rtbTotalSlot6"), RadTextBox)
            rtbTotalSlot6.Text = totalSlot6
            Dim rtbFtrTotal As RadTextBox = DirectCast(e.Item.FindControl("rtbFtrTotal"), RadTextBox)
            rtbFtrTotal.Text = totalSlot7
        End If

    End Sub

    'Protected Sub rbPrintReport_Click(sender As Object, e As System.EventArgs) Handles rbPrintReport.Click

    '    Dim paramList As String
    '    paramList = "+P_RECEIVED_DATE=" & rdpReceivedBefore.SelectedDate + "+P_CLAIMS_TYPE=" & rcbFor.SelectedValue + "+P_ORG_USR_ID=" & rcbUser.SelectedValue + "+P_CLM_STA_ID= " & hfClmStaID.Value + "+P_SLOT_NUMBER=" & hfSlotNumber.Value + "+P_FROM_DATE=" & rdpReceivedBefore.SelectedDate + "+P_COMPLETE_FLAG=" & hfCompleteFlag.Value + "+P_PARAMETER=" & hfColumnName.Value

    '    If rcbReportOption.SelectedValue = "B" Then
    '        paramList = paramList + "+P_PRINT_DETAILS=Y" + "+P_PRINT_SUMMARY=Y"
    '    Else
    '        paramList = paramList + "+P_PRINT_DETAILS=N" + "+P_PRINT_SUMMARY=Y"
    '    End If

    '    report.RunTelerikReport("ClaimsTurnaround", paramList, "ClaimsTurnaround_" & Format(System.DateTime.Now, "MMddHmmss"), "pdf")
    'End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub btnClaimsTurnAround_Click(sender As Object, e As System.EventArgs) Handles btnClaimsTurnAround.Click
        rgClaimTurnAround.DataSource = ""
        rgClaimTurnAround.Rebind()
    End Sub
End Class
