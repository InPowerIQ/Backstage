'=====================================================================================
'' Purpose :To Print Customer Service Calls Summary.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   08-Jul-2016          Initial

'' prem k.k.             23-sep-16          Revisit change ajax setting client side
''
'' B.Renuka              22-Aug-2019       Trdx Report Calling Via New Webservice. 
'======================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient

Partial Class ReportsMenu_CustomerServiceCallsSummary
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        rdtpCallDateTimeFROM.Focus()
        If Not IsPostBack Then
            rdtpCallDateTimeFROM.SelectedDate = Format(Date.Now, "MM-dd-yyyy 00:00:00")
            rdtpUpto.SelectedDate = Format(Date.Now, "MM-dd-yyyy 23:59:59")
        End If
        rbReportInExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCustServSummary(ByVal format As String, ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CustServSummary", paramlist, format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
