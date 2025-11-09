'========================================================================
' Purpose : To Print Bill Reconciliation Ready to Approve List
''=======================================================================
''=======================================================================
'    Who                        When           What
''--------                     -------        ----------------------
'' Ramsekar.K                   17-Dec-15       Initial 
''
'' Vijaya Vaishnavi.J.M         14-Sep-16       Adding Ajax Loading Panel
''
'' Ramsekar.K                   24-Oct-16       Implement Carrier dropdown Clear code in Group_OnClientSelectedIndexChanged.
''
'' Ramya V                      14-Oct-19       Changed Report Calling Path via ReportsWS Web Sevices
''======================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data
Partial Class Reconciliation_ListofBills
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        Dim rcbGroup As RadComboBox = TryCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()

        Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "Carrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientDropDownClosed = "Carrier_OnClientDropDownClosed"
        rcbCarrier.TabIndex = 2

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    ''Added by Ramya V on 14-Oct-2019 for Changed Report Calling path via ReportWS Web Service
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReconApprList(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "BillReconApprList", param, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
