'================================================================================================================================
' Purpose : To Print COBRA Subsidy Details.

'   Who             When           What
'' --------        -------        -------
''  RamSekar       30-Sep-15       Initial
''
''  Bala.A         19-Feb-16       To change Validation mge for red color,Alignment issue fix.
''
''  Nandhinidevi   08-Nov-16       Added a Ajax Loading Panel.
''
''  Abishek S      05-JUl-19       Added common stylesheet.
''
''  Ramya V        11-Jul-20      Changed Report Calling Path via ReportWS Web Services 
'' ================================================================================================================================

Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data

Partial Class Cobra_CobraSubsidyDetails
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpReceiptPeriod.Focus()
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 3
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
        rbView.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
    End Sub
    ''Added by Ramya V on 11-JUn-2020 for Changed Report Calling path via ReportWS Web Service
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraSubsidyDetail(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CobraSubsidyDetail", paramlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
