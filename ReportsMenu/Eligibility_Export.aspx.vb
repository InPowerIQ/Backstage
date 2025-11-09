''------------------------------------------------
'' Purpose : To Generate Eligibility Export Report
'' -----------------------------------------------
'' Modification History
'' ------------------------
'' Who              When            What
''--------------------------------------------------------
'' Sridevi          13-May-2016    Initial
''
'' Vignesh          22-Sep-2016    Loading panel for Generate Button 
''
'' Shobana V        09-May-2018    While generating report the "&" symbol is replaced as "~" symbol for plannum in rbReport_OnClientClicked  

'' Karthika.K.K     18-SEP-2019    Report calling path via ReportsWS webservice

'' Karthika.K.K     26-May-2020    Changed timeout for downloading trdx report  

'' Karthika.K.K     02-Jun-2021    Added new button for the eligibility export report with pivot of all the plans
''-----------------------------------------------------------
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports ReportsWS
Imports System.Web.Services


Partial Class Eligibility_Export
    Inherits System.Web.UI.Page
    Dim l_sqlconnStr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Eligibility_Export_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        '' Assign connection String
        sdsTreaties.ConnectionString = l_sqlconnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsplnTypes.ConnectionString = l_sqlconnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPlans.ConnectionString = l_sqlconnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucGrpForGridGrp.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        TryCast(ucGrpForGridGrp.FindControl("hfGrpUniversity"), HiddenField).Value = "N"
        rcbGroup.TabIndex = "5"
        rcbGroup.Width = 160
        AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbGroup_SelectedIndexChanged
        rcbGroup.AutoPostBack = True
        rbPDF.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rcbGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If sender.SelectedValue = "" Then
            rtbGrpName.Text = ""
        End If
        rcbPlan.Text = ""
    End Sub

    Protected Sub rcbplan_OnItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs)
        sdsPlans.SelectParameters("P_GRP_ID").DefaultValue = e.Context("GrpID")
        TryCast(sender, RadComboBox).DataBind()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    ''Added by Karthika K.K on 18-SEP-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEligibilityExportReport(ByVal RptName As String, ByVal ParamList As String, ByVal RptFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        ReportWSObj.Timeout = "600000"
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", RptName, ParamList, RptFormat)
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
