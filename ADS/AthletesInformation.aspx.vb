''==================================================================
'' Purpose : Athletes Information.
''
''  Who                       When                What
'' --------                 -------             ---------
'' Abinaya B                 09-Aug-2019         Initial

''==================================================================
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS
Partial Class ADS_AthletesInformation
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        ''Added by Abinaya B rcbGroup combo box showing schools only 
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.Focus()
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupNum_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupNum_OnClientDropDownClosed"
        rcbGroup.OnClientKeyPressing = "rcbGroupNum_OnClientKeyPressing"
        rcbGroup.TabIndex = "1"
        rbPrintExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Private Sub rbFile_Click(sender As Object, e As EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAthletesInformationReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "AthletesInformation", param, "xlsx")
        Return OutFileName
    End Function
End Class
