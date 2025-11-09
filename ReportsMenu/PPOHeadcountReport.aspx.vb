'================================================================================================================================
' Purpose : To Print Participant Report.

'   Who             When           What
'' --------        ---------        -------
'' Saranya.A       06/03/2016      Intial

'' Ushanandhini.M  09/08/2016      To add Ajax Loading Panel

'' Vinoth S        02/20/2020      Rdf to trdx conversion and TRDX Report calling via new Webservice call -  RptPpoByGrp Report.

'' Rekha M         06/20/2020      Rdf to trdx conversion and TRDX Report calling via new Webservice call -  RptPpoByRepLoc Report.
'================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services
Imports ReportsWS
Partial Class ReportsMenu_PPOHeadcountReport
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 2
        rcbGroup.Width = 160
        rcbPlanType.Focus()

        sdsNetwork.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsPlanType.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    ' Added by Vinoth S on 20-Feb-20 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function PPOHeadCountReport(ByVal trdxName As String, ByVal trdxParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", trdxName, trdxParamList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
