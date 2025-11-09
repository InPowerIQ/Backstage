'================================================================================================================================
' Purpose : To view Check Reconciliation Report 
''Following UserControl are used in this page
' ucGroupforGrid.ascx
' ucReportingLocation.ascx
'ucBankAccForGrid.ascx

'   Who             When                 What
'' --------        -------              -------
''  Sethu. A         10-Oct-2015        Intial
''  Sethu. A         03-March-2016      Revisit Added Welcome Redirect Script ,ToolTip and removed unused variable implemented
''  Freeda           16-sep-2016        To add StyleSheet
''  Vignesh Babu.S.S 13-Oct-2016        To Add Ajax Loading Panel.
''  Vijaya Vaishnavi 13-Mar-2017        Added Print(Excel) button to get Excel Report
''  Deepika G        21-Jul-2020        Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class MailRoom_CheckReconciliationReport
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientDropDownClosed = "rcbBankAcc_OnClientDropDownClosed"
        rcbBankAcc.TabIndex = "1"
        rcbBankAcc.Width = "150"
        rcbBankAcc.Focus()

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = "4"

        Dim rcbReportingLocation As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_OnClientSelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_OnClientDropDownClosed"
        rcbReportingLocation.TabIndex = "5"

        rbPrintXL.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    '' Deepika G (07-21-2020)- RDF to Trdx Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCheckReconciliationReport(ByVal param As String, ByVal Format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ChkRecon", param, Format)
        Return OutFileName
    End Function
    '' Added by Vignesh Babu.S.S on 10-13-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    
End Class
