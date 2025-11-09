
''========================================================================
' Purpose : To Generate the payroll accumulator CheckDate report
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Prem K K         26-Aug-15           Initial 
'' prem k k         23-oct-15           asp side change rbReport
'' prem k k         20-Nov-15           dateinput id given,
'' Ramsekar.K       29-Mar-16           Set Default value for Check date, implemented welcome screen rebind.
''                                      Remove unwanted codes.
''M.Ushanandhini    13-Sep-2016         To add Stylesheet
'' Poorna.K         04-Oct-16           To add Ajax Panel
'' Santhi           27-Feb-2017         Changed Report DestFormat as 'DELIMITEDDATA_ONLY' and added parameter as +DELIMITED_HDR=YES
''Uma Maheswari K   04-Jun-2020         Change report calling path via new webservice.
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Payroll_PayrollAccumulatorbycheckdate
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            rdpCheckDate.SelectedDate = Date.Today
        End If

        hfusername.Value = Session("UserName")

        Dim rcbPayrollGroups As RadComboBox = TryCast(ucGroupsPayroll.FindControl("rcbPayrollGroups"), RadComboBox)
        rcbPayrollGroups.TabIndex = "2"
        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        rdpCheckDate.Focus()
        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCount(ByVal hfGroupId As String) As Array
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_conStr As New ConnString
        Dim validationCount(2) As String

        If hfGroupId <> "" Then
            con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Try
                con.Open()
                Dim query As String = " SELECT " & _
                                               " count(*) " & _
                                      " FROM " & _
                                               " view_rules vr " & _
                                      " WHERE " & _
                                               " vr.grp_id = " & hfGroupId

                cmd = New OracleCommand(query, con)
                validationCount(1) = cmd.ExecuteScalar()
                validationCount(0) = "SUCCESS"

            Catch ex As Exception
                validationCount(0) = ex.Message.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return validationCount
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayrollAccumulatorByCheckDateReport(ByVal paramListTrdx As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PayrollAccumulatorReport", paramListTrdx, "xlsx")
        Return OutFileName
    End Function
End Class
