'================================================================================================================================
' Purpose : To Create Address Change for Consolidated Groups Report.

'   Who             When           What
'' --------        ---------        -------
'' Saranya.A      06/03/2016      Intial
''
'' Sridevi K R    06-23-2016      Changed Calling rdf to Telerik Report. removed Groups combo since it is not used.
''
'' Ushanandhini M  09-09-2016     To add Ajax Loading Panel
''
'' K.K.PremKumar    11-07-2016  To changed new date to retdate
''
'' Shankari         01-12-2017      To change the CVDate - Operator to "GreaterThanEqual"
''
'' Karthika R       12-12-2018      Changed Report calling Path via New web Service
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class ReportsMenu_AddressChange
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdpFromdate.Focus()
        rbPDFFormat.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAddressChangeReport(ByVal paramlist As String, ByVal Reportname As String, ByVal Destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWsObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWsObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", Reportname, paramlist, Destformat)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
