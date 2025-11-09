'================================================================================================================================
' Purpose : To ForfeitureLetter Flex
' Following UserControl are used in this page
' ucGroupforGrid.ascx
' ucCbPleanSearch.ascx

'   Who              When           What
'' --------         -------        -------
''  Sethu. A       07-Dec-2015      Intial
''  Sethu. A       25-Jan-2016      ChangeTabIndex
''  Sethu. A       10-Feb-2016      Revisit
''  Poorna.K       13-Sep-2016      Add StyleSheeet
''  Ushanandhini.M  11-Nov-2016     To add Ajax Loading Panel
''  Monica.V.K     17-Jan-2019      To change the report calling method via ReportsWS webservice

'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Flex_ForfeitureLetter
    Inherits System.Web.UI.Page
    Dim rcbGroup As RadComboBox
    Dim rcbPlans As RadComboBox
    Dim Report As New wsBackStage
    Dim GetReportPath As New ReportsWS.wsTelerikReport

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsFlex.asmx"))

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        rcbPlans = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientTextChange = "rcbPlans_OnClientTextChange"
        rcbPlans.TabIndex = "2"
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Monica V.K on 05-Dec-2018 for changing report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexRecapRepReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "FlexRecapRep", ParamList, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
