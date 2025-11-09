'===============================================================================================
''Purpose : To run the report based on banks and groups.

''Who             When           What
''--------        -------        -----------------------
''  Shahithya     03-Nov-2015     Initial
''  Uma           25-Jan-16       Tab Index Changes
''  Poorna.K      13-Sep-2016     Add StyleSheeet  
''
'' K.K.premKumar  31-Oct-2016    Add Ajax Loading
''
'' Abinaya B      22-Nov-2018     Calling FlexReceiptListReport from ReportsWS,also vertical alignment changes to be done.  
''==============================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class Flex_FlexReceiptList
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_ClientSelectedIndexChanged"
        rcbBankAcc.OnClientDropDownClosed = "rcbBankAcc_OnClientDropDownClosed"
        rcbBankAcc.OnClientTextChange = "rcbBankAcc_OnClientTextChange"
        rcbBankAcc.TabIndex = "1"
        rcbBankAcc.Focus()

        Dim rcbFlxRepGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbFlxRepGroup.OnClientSelectedIndexChanged = "rcbFlxRepGroup_ClientSelectedIndexChanged"
        rcbFlxRepGroup.OnClientDropDownClosed = "rcbFlxRepGroup_OnClientDropDownClosed"
        rcbFlxRepGroup.Width = System.Web.UI.WebControls.Unit.Pixel(130)
        rcbFlxRepGroup.TabIndex = "2"

        rbExFormat.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    'Added - Calling TelerikReport (FlexReceiptList)pdf form From ReportsWS  22-Nov-2018   Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexReceiptListPdfReport(ByVal trdxparam As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlexReceiptList", trdxparam, "pdf")
        Return OutFileName
    End Function
    'Added - Calling TelerikReport (FlexReceiptList)Excel form From ReportsWS  22-Nov-2018   Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexReceiptListXlsReport(ByVal trdxparam As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlexReceiptList", trdxparam, "xlsx")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
