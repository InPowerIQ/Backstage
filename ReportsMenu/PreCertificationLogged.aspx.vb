'================================================================================================================================
' Purpose : To Print Pre-Certification Logged Report.
''  User Controls used:
'' ======================================
''  ucGroupForGrid.ascx
'' ======================================
''   Who             When           What
'' --------        -------        -------
''  RamSekar.K       07-Jul-16       Initial
''  Vignesh          20-Sep-16       To Add Ajax Loading Panel.
''  Nandhini A       08-Jan-20       Rdf to Telerik Report Conversion. Changed report calling path via new web service.
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class ReportsMenu_PreCertificationLogged
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsFundType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 4
        rdpPreCertLogFrom.Focus()

        If Not IsPostBack Then
            rdpPreCertLogFrom.DbSelectedDate = Today.Date
            rdpPreCertLogTo.DbSelectedDate = Today.Date
        End If

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPreCertsRep(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "UWPreCerts", ParamList, "pdf")
        Return OutFileName
    End Function
End Class
