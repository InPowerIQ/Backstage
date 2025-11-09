'========================================================================
' Purpose : To view Active Flex Plans
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' 
'' Reshma.R             21-10-2016      Initial & Add ajax Loading Panel
''
'' Priyanka A           15-Nov-2018     Changed Report calling path via new webservice
'' 
'' Priyanka A           17-Jan-2019     To change Excel format into Xlsx
''======================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Support_ActiveFlexPlans
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    '' Added By Priyanka A On 11-15-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunActiveFlexPlansReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "FlexActivePlans", ParamList, "XLSX")
        Return OutFileName
    End Function

End Class
