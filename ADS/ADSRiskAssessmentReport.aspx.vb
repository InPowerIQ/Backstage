'' ADS Risk Analysis Report
'' --------------------------------------
''  Modification history
'' --------------------------------------
''  Who         When            What
'' --------------------------------------
''  Sridevi     03-30-2016      Initial
''
''  KKSri       08-09-2016      Added - KIOSK Usage by Location
''
'' Surendar.R   09-13-2016      To add style sheet
''
'' Sridevi      10-04-2016      To fix the data set not clearing issue
''
'' Sridevi      12-02-2016      To fix Production issue
''
'' Sridevi      02-10-2017      To remove variable inside Loop
''
'' KKSri        04-16-2019      Fix for New Report Format ( Removed the Report book concept )
''                   
'' Karthika.K.K 08-19-2019      Removed Calltelerikreport(), Getlogo(), rbViewRpt_Click() and DeserializeReport() which is not called from any function.
''
'' Sruthi G     25-MAr-2020     cloud migration
'' --------------------------------------
Imports System.Data.OracleClient
Imports Telerik.Reporting
Imports System.IO
Imports Telerik.Web.UI
Imports System.Data
Partial Class ADS_ADSRiskAssessmentReport
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Protected Sub ADS_ADSRiskAssessmentReport_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsGroups.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        lblErrmsg.Text = ""

        If Not Page.IsPostBack Then
            rtbEmailAddr.Text = ""
            Dim lastmth As DateTime = Today.AddMonths(-1)
            rdpFromDate.SelectedDate = New DateTime(lastmth.Year, lastmth.Month, 1)
            rdpToDate.SelectedDate = New DateTime(lastmth.Year, lastmth.Month, DateTime.DaysInMonth(lastmth.Year, lastmth.Month))
        End If
    End Sub

    Protected Sub rbEmailRpt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbEmailRpt.Click

        Dim Grpcnt As String = rgGroups.SelectedItems.Count
        Dim GrpID As String = ""
        For Each item As GridDataItem In rgGroups.SelectedItems
            If GrpID = "" Then
                GrpID = item.GetDataKeyValue("grp_id").ToString
            Else
                GrpID = GrpID + "," + item.GetDataKeyValue("grp_id").ToString
            End If
        Next

        For row = 0 To Grpcnt - 1

            hfGrpid.Value = GrpID.Split(",")(row)
            '' run the report

            Try
                con.Open()

                cmd = New OracleCommand("ADS_REP_PKG.GENERATE_ADS_REPORT", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_REPORT_START_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpFromDate.SelectedDate), "dd-MMM-yyyy")
                cmd.Parameters.Add("P_REPORT_END_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpToDate.SelectedDate), "dd-MMM-yyyy")
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = hfGrpid.Value
                cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number).Value = DBNull.Value
                cmd.Parameters.Add("P_USERNAME", OracleType.VarChar, 50).Value = Session("username")
                cmd.Parameters.Add("P_EMAIL_LIST", OracleType.VarChar, 100).Value = rtbEmailAddr.Text

                Dim Msg As OracleParameter = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                Msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(Msg)

                cmd.ExecuteNonQuery()
                Msg.Value = Msg.Value.ToString().Trim()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        Next

        RadAjaxManager.GetCurrent(Me.Page).Alert("Report sent to the Email ID(s) : " + rtbEmailAddr.Text + " Successfully")
        rtbEmailAddr.Text = ""
        rgGroups.MasterTableView.ClearSelectedItems()

    End Sub

    Protected Sub rgGroups_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGroups.PreRender
        rgGroups.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgGroups.MasterTableView.GetColumn("GroupName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
End Class
