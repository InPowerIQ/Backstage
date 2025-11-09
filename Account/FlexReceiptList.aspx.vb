'================================================================================================================================
' Purpose : Report for Flex Receipts.

'   Who             When           What
'' --------        -------        -------
''  Karthik        14-Dec-15       Intial
''
''  Karthik        06-Sep-16       Revisit, loading panel changes.
''
''  Abinaya B      18-Dec-2019     Calling FlexReceiptListReport from ReportsWS & Ctrl + K + D.  

'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Account_FlexReceiptList
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 2
        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientBlur = "rcbBankAcc_OnClientBlur"
        rcbBankAcc.TabIndex = 1
        rcbBankAcc.Width = 150
        TryCast(ucBankAccForGrid.FindControl("hfReconFlag"), HiddenField).Value = "N"
        If Not Page.IsPostBack Then
            rcbBankAcc.Focus()
            rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
   
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    'Added - Calling TelerikReport (FlexReceiptList) form From ReportsWS  18-Dec-2019   Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexReceiptListReport(ByVal trdxparam As String, ByVal trdxFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlexReceiptList", trdxparam, trdxFormat)
        Return OutFileName
    End Function
End Class
