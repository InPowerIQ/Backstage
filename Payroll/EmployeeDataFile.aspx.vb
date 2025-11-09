'========================================================================
' Purpose : Report for Employee Data File
''=======================================================================
''=======================================================================
'    Who                     When           What
''--------                  -------        ----------------------
'' Kasi Priyanka V         25-Feb-2020       Initial 

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS
Partial Class Payroll_EmployeeDataFile
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupDropDownClosed"
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEmployeeDataFileReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "EmployeeDataFile", param, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbfile.Click
        wsBackStage.ShowBlobDirFile(hfparam.Value)
    End Sub
    Protected Sub page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
