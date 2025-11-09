''========================================================================
' Purpose : To Generate a Report for CoverageCountByLocation.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R            03-Jun-16        Initial 
'' Freeda.S.N           07-sep-16        To add AjaxLoadingPanel
''
'' K.K.PremKumar        11-11-2016      To changed new date to retDate
'' Sathish Kumar S R    02-Dec-2019     Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice
'' , Divyaeswari R
''-----------------------------------------------------------------------------

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports ReportsWS
Imports System.Web.Services
Imports System.IO
Partial Class ReportsMenu_CoverageCountByLocReport
    Inherits System.Web.UI.Page
    Dim l_sqlConnString As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        sdsCovTreaty.ConnectionString = l_sqlConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsCovPlanType.ConnectionString = l_sqlConnString.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbCovGroup As RadComboBox = TryCast(ucGrpForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbCovGroup.OnClientSelectedIndexChanged = "rcbCovGroup_SelectedIndexChanged"
        rcbCovGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"

        rcbCovGroup.Width = 155
        rcbCovTreaty.Focus()
        rcbCovGroup.TabIndex = 2
        rbGenExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Sathish kumar S R on 02-Dec-19 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCoverageCountByLocRptReport(ByVal Param As String, ByVal format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CoverageCountByLocRpt", Param, format)
        Return OutFileName
    End Function
End Class