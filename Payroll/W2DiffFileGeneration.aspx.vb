
'========================================================================
' Purpose : Payroll in the W2DiffFileGeneration
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         27-Aug_15    Initial 
''   
'' A.Bala               05-Nov-2015    Changed Parameter type 
'' k.k. PremKumar       14-Dec_15      Access Control Query adding
'' Yogesh R             24-Mar-2016    Rework
'' Saranya.A            30-Aug-2016    Change the Group validation
'' M.Ushanandhini       13-Sep-2016    To add Stylesheet

'R.Reshma               4-Oct-2016      To add ajax loading panel
''K.Nagalakshmi,        16-Mar-2020    TrdxReport calling via New webservice call And Remove sender.focus() in rntbReportYear_OnBlur() event.
'' Sridevi  
'' Karthick R M         06-Jul-2020    Added timeout Property for Increase time while downloading trdx report
''=======================================================================
Imports System.Data
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class Payroll_W2DiffFileGeneration
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim rcbPayrollGroups As RadComboBox = TryCast(FromGroups.FindControl("rcbPayrollGroups"), RadComboBox)
        Dim rcbPayrollToGroups As RadComboBox = TryCast(ToGroups.FindControl("rcbPayrollGroups"), RadComboBox)

        rcbPayrollGroups.OnClientSelectedIndexChanged = "FromGroup_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "FromGroup_DropDownClosed"
        rcbPayrollToGroups.OnClientSelectedIndexChanged = "ToGroup_SelectedIndexChanged"
        rcbPayrollToGroups.OnClientDropDownClosed = "ToGroup_DropDownClosed"
        rcbPayrollGroups.TabIndex = "2"
        rcbPayrollToGroups.TabIndex = "4"

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        hfusername.Value = Session("UserName")

        If Not Page.IsPostBack Then
            rntbReportYear.Text = DateAndTime.Now.ToString("yyyy")
            rntbReportYear.Focus()
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCount(ByVal FromGrpId As String, ByVal ToGrpId As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim whereCondition As String = ""


        If HttpContext.Current.Session("UserName") Is Nothing Then
            result = "ERROR" + "|" + "Session Expired"
            Return result
        End If

        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If ToGrpId <> "" Then
            whereCondition = " OR vr.grp_id = " & ToGrpId
        End If
        Try
            Dim Count As String = " SELECT " &
                                               " count(*) " &
                                      " FROM " &
                                               " view_rules vr " &
                                      " WHERE " &
                                               " vr.grp_id = " & FromGrpId & whereCondition

            Con.Open()
            cmd = New OracleCommand(Count, Con)
            result = "SUCCESS" + "|" + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try

        Return result
    End Function

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    '' Added By Nagalakshmi K On 03-16-2020 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunW2DiffFileGenerationReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        ReportsWSObj.Timeout = "600000"
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "W2PrepCalcDiff", param, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
