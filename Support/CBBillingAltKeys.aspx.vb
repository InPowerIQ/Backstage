'========================================================================
' Purpose : CB Billing Alt Keys
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya          13-Oct-14        Initial 
''
''   Prem             05-May-16        Revisit
''
''   Divya Priya      12-Sep-16        To Add Style Sheet
''
''   Nandhinidevi     17-Aug-16        Made Changes on Button by adding Ajax Loading panel  
''
''   Poorna.K         09-Nov-16        Use GetServerCurrentDate function for Retriving CurrentDate in rbtnPrint_OnClientClicked function.
''
''   Kiruthiga S      13-Nov-18        Changed Report Calling Path via New Web Service  
''
''   Kiruthiga S      17-Jan-19        To Change the Excel Format to xlsx
''======================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Support_CBBillingAltKeys
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbtnPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    '' Added By Kiruthiga S On 11-16-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCBBillingAltKeysReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "alt_key_cb_bill_method", ParamList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

