'=====================================================================================
'' Purpose :To Print Customer Service Resolution.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   29-Jun-2016          Initial
''  Vignesh               27-Sep-2016          To Add Ajax Loading Panel.
''  Vignesh               16-Nov-2016          To Change Call type Input Parameter in Report using "~" when Occuring " " in parameter call type
''  Eileen S              12-Sep-2019          Trdx Report Calling Via New Webservice Call
''  Suganya R             30-Apr-2020          Added time in trdxparamList for report
'=======================================================================================
Imports System.Data.OracleClient
Imports ReportsWS
Imports Telerik.Web.UI
Imports System.Web.Services
Partial Class ReportsMenu_CustomerServiceResolution
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim report As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        sdsOrgUsers.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsCallType.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rcbOrgUsers.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub


    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (CustServList) From ReportsWS 12-Sep-2019 Eileen S'
    <WebMethod(Enablesession:=True)>
    Public Shared Function RunCustServListReport(ByVal trdxparamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CustServList", trdxparamlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
