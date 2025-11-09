'=======================================================================
' Purpose : To  Report in the GeneralLedgerReport
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       27-Aug-2015    Initial 
'' k.k.prem kumar       23.Nov-2015    Change vb.side excel to delimedtedata_only (rbinvoice,rbledger= change reportformatside)
'' K.Ramsekar           24-Mar-2016    Valign ="top" to date column, Dropdown alignment fixed.
'' K.Ramsekar           07-Sep-2016    Fixed Date validation (GreaterThanEqual). Implement Loading panel for Report Generation.
'' M.Ushanandhini       13-Sep-2016    To add Stylesheet
'' S.Eileen             02-Mar-2020    Trdx Report Calling Via New Webservice Call
'' S.Subashree          21-May-2020    Rdf to Trdx conversion and Report Calling path via ReportsWs webservice for PayrollBillSummary report.
'' , Divyaeswari R
'' Roselin Monica J     22-Jun-2021    Added ReportsWSObj.Timeout = "600000" in RunGeneralLedgerReport for Operation Timeout issue.     
''=======================================================================
''
Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class PayrollGeneralLedgerReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        Dim rcbPayrollGroups As RadComboBox = TryCast(ucGroupsPayroll.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.TabIndex = "7"
        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        rcbPayrollGroups.Width = "140"
        rbpdf.Focus()
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayrollInterfacegl(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString

        matchStr = context("matchStr").ToString.ToUpper.Replace("'", "''")

        EnterKeyCond = String.Format(" (pia.gl_account like '{0}%' OR pia.description like '{0}%' )", matchStr)

        If context("matchStr").ToString <> "" Then
            query = "SELECT " &
                         " pia.pay_int_gl_id" &
                         " ,pia.gl_account " &
                         " ,pia.description " &
                  " FROM " &
                         " payroll_interface_gl  pia " &
                 " WHERE " &
                         EnterKeyCond & "" &
                " ORDER BY " &
                           " pia.gl_account "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGeneralLegerReport As New OracleDataAdapter(cmd)
            Dim dtGeneralLegerReport As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                daGeneralLegerReport.Fill(dtGeneralLegerReport)
                For Each dtRow As DataRow In dtGeneralLegerReport.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("pay_int_gl_id").ToString()
                    itemData.Text = dtRow("gl_account").ToString()
                    itemData.Attributes("gl_account") = dtRow("gl_account").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGeneralLegerReport.Dispose()
                daGeneralLegerReport.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGeneralLedgerReport(ByVal trdxreportName As String, ByVal paramlist As String, ByVal trdxreportFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        ReportsWSObj.Timeout = "600000"
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", trdxreportName, paramlist, trdxreportFormat)
        Return OutFileName

    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
