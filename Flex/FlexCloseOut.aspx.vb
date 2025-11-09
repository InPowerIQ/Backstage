'==============================================================================================
''Purpose : To run the report based on groups and plans
''Following UserControl are used in this page
' ucGroupforGrid.ascx
' ucCbPleanSearch.ascx

''Who             When           What
''--------        -------        -----------------------
'' Shahithya       06-Nov-2015      Initial
'' Sethu. A        12-Feb-2016      Focus & ToolTip Implemented
'' poorna.K        13-Sep-2016      Add StyleSheeet
'' Surendar.R      14-Nov-2016      To Add Ajax Loading Panel 
'' Monica V K      05-Dec-2018      To change the report calling method via ReportsWS webservice
'' Monica V K      18-Mar-2019      To add Excel button and P_FOR_EXCEL parameter for report
''=============================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS
Imports System.Web.Services

Partial Class Flex_FlexCloseOut
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnClientDropDownClosed"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.Width = 130
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        Dim rcbPlans As RadComboBox = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlansOnClientSelectedIndexChanged"
        rcbPlans.OnClientTextChange = "rcbPlans_OnClientTextChange"
        rcbPlans.Width = 130
        rcbPlans.TabIndex = "2"
        rbFlxClsPrtExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Monica V.K on 05-Dec-2018 for changing report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexCloseoutReport(ByVal ParamList As String, ByVal format As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "FlexCloseout", ParamList, format)
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

