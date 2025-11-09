' Purpose : To get SelfPayReport for University.

' Who                 When                  What
''--------           -------                -------
'' Rajaganapathy P     30-May-2018          Initial.
''
'' Pavithra D         12-Nov-2018           Changed Report calling path via New web service
''
'' Pavithra D         17-Jan-2019           Changed destination format as xlsx instead of xls
''================================================================================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class PM_selfpayreport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnDropDownClosed"
        rcbGroup.TabIndex = 1
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunSelfPayReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "selfpay_report_xls", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class