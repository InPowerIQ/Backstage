'========================================================================
'' Purpose : To generate Report For Commission Details Using Period Date

''   Who               When                What
''  --------           -------             ----------------------
''  Ragavi M           25-Jul-2022         Initial 
'' , Nandini R 
''
''  KKSri              09-01-2022          Included the Agent/Group State value ( 2nd Column )
''
'=======================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Partial Class Commission_CommDetailsbyPeriod
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function CommDetailsbyPeriodProcedure(ByVal FromDate As String, ByVal ToDate As String) As String
        Dim l_where As String = ""
        Dim l_ect_where As String = ""
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file, message As New OracleParameter

        If HttpContext.Current.Session("Username") Is Nothing Then
            Return "Session Expired"
        End If

        If FromDate <> "" And ToDate <> "" Then
            l_where = l_where + " TRUNC(cfat.stmt_period_start_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "'"
            l_where = l_where + " AND TRUNC(cfat.stmt_period_end_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "'"
        End If

        If FromDate <> "" And ToDate <> "" Then
            l_ect_where = l_ect_where + " TRUNC(ect.stmt_period_start_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "'"
            l_ect_where = l_ect_where + " AND TRUNC(ect.stmt_period_end_date) BETWEEN '" & FromDate & "' AND '" & ToDate & "'"
        End If

        Try
            sql_query = " SELECT " &
                                "   Agt_Group_Name          ""Agent Group Name""        " &
                                " , Agt_State               ""Client State""            " &
                                " , Agt_Plan_type           ""Agent Plan Type""         " &
                                " , Agt_policy_number       ""Agent Policy Number""     " &
                                " , Agt_Due_start_dt        ""Agent Due Start Date""    " &
                                " , Agt_Agents              ""Agent Agents""            " &
                                " , Agt_Carriers            ""Agent Carriers""          " &
                                " , Agt_premium_amt         ""Premium""                 " &
                                " , Agt_Actual_Comm_Amt     ""Total Commission""        " &
                                " , Agt_Percentage          ""Commission%""             " &
                                " , Agt_commpercentage      ""Agent Commission%""       " &
                                " , Agt_actual_allocated    ""Agent Commission$""       " &
                        " FROM " &
                                    " ( SELECT " &
                                            "   cg.name                                              Agt_Group_Name         " &
                                            " , UPPER(cg.state)                                      Agt_State              " &
                                            " , cpt.comm_pln_typ_code                                Agt_Plan_type          " &
                                            " , cpln.policy_number                                   Agt_policy_number      " &
                                            " , cr.start_date                                        Agt_Due_start_dt       " &
                                            " , pty_pkg.get_pty_name(cfa.recipient_pty_id)           Agt_Agents             " &
                                            " , pty_pkg.get_pty_name(cpln.carrier_pty_id)            Agt_Carriers           " &
                                            " , cr.actual_premium_amount                             Agt_premium_amt        " &
                                            " , cr.actual_comm_amount                                Agt_Actual_Comm_Amt    " &
                                            " , cfat.percentage                                      Agt_Percentage         " &
                                            " , ( CASE  " &
                                                        " WHEN   NVL ( cfat.amount,0 ) = 0 AND NVL( cr.actual_premium_amount, 0 ) = 0 THEN 0    " &
                                                        " WHEN   NVL ( cfat.amount,0 ) = 0 AND NVL( cr.actual_premium_amount, 0 ) <> 0 THEN 0   " &
                                                        " WHEN   NVL ( cfat.amount,0 ) <> 0 AND NVL( cr.actual_premium_amount, 0 ) = 0 THEN 0   " &
                                                        " WHEN   NVL ( cfat.amount,0 ) <> 0 AND NVL( cr.actual_premium_amount, 0 ) <> 0 THEN    " &
                                                        " ROUND(((NVL(cfat.amount, 0 ) / NVL(cr.actual_premium_amount, 0)) * 100), 2)           " &
                                                        "  End )                                      Agt_commpercentage     " &
                                                        " , cfat.amount                               Agt_actual_allocated   " &
                                        " FROM " &
                                                " comm_receivables                  cr                                                       " &
                                                " JOIN comm_fund_alloc_trns         cfat   ON ( cr.comm_rcv_id = cfat.comm_rcv_id )          " &
                                                " JOIN comm_plans                   cpln   ON ( cr.comm_pln_id = cpln.comm_pln_id )          " &
                                                " JOIN comm_plan_types              cpt    ON ( cpt.comm_pln_typ_id = cpln.comm_pln_typ_id ) " &
                                                " JOIN comm_groups                  cg     ON ( cg.comm_grp_id = cpln.comm_grp_id )          " &
                                                " JOIN comm_fund_allocations        cfa    ON ( cfa.comm_fnd_id = cfat.comm_fnd_id )         " &
                                        " WHERE " &
                                                    l_where &
                                        " UNION ALL " &
                                        " SELECT  " &
                                                    "   g.name                                          Agt_Group_Name       " &
                                                    " , cash_rep_pkg.get_grp_state ( g.grp_id )         Agt_State            " &
                                                    " , pt.pln_typ_code                                 Agt_Plan_type        " &
                                                    " , null                                            Agt_policy_number    " &
                                                    " , ect.bill_date                                   Agt_Due_start_dt     " &
                                                    " , pty_pkg.get_pty_name(ect.pty_id)                Agt_Agents           " &
                                                    " , 'EDH'                                           Agt_Carriers         " &
                                                    " , ect.received_amt                                Agt_premium_amt      " &
                                                    " , NULL                                            Agt_Actual_Comm_Amt  " &
                                                    " , NULL                                            Agt_Percentage       " &
                                                    " , ect.percentage                                  Agt_commpercentage   " &
                                                    " , ect.commission_amt                              Agt_actual_allocated " &
                                        " FROM " &
                                                    " edh_commission_trns          ect                                       " &
                                                    " JOIN parties                 pty ON ( pty.pty_id = ect.pty_id )        " &
                                                    " JOIN plans                   pl  ON ( ect.pln_id = pl.pln_id )         " &
                                                    " JOIN groups                  g   ON ( pl.grp_id = g.grp_id )           " &
                                                    " JOIN plan_types              pt  ON ( pl.pln_typ_id = pt.pln_typ_id )  " &
                                        " WHERE " &
                                                    l_ect_where &
                                                    ")" &
                           " ORDER BY " &
                                               "   agt_agents        " &
                                               " , agt_group_name    " &
                                               " , agt_plan_type     " &
                                               " , agt_due_start_dt  "

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "CommissionDetailsbyPeriod"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            destination_file.Value = destination_file.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            Else
                retVal = message.Value + "|" + destination_file.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function
    Protected Sub rbFileName_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFileName.Click
        TelerikReport.ShowBlobDirFile(hfReportName.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
