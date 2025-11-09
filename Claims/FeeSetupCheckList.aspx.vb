'=====================================================================================
'' Purpose : View The Payment Details .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   07-May-2015           Initial
''
''  Vijayalakshmi.R.S     06-May-2016           Initial
''
''  Nandhinidevi          13-sep-2016           Added Stylesheet
''
''  Vignesh Babu.S.S      06-Oct-2016           To Add Ajax Loading Panel.
''
''  Anusha S             14-Nov-2018           Changed Report calling path via ReportsWS webservice.
'======================================================================================
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class Claims_FeeSetupCheckList
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If Not Page.IsPostBack Then
            rdpAsOfDate.SelectedDate = Date.Today
            rdpAsOfDate.Focus()
        End If
        rbtnPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Anusha S on 14-Nov-2018 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFeeSetupCheckListReport(ByVal trdxparamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "NetworkSetupChkList", trdxparamList, "pdf")
        Return OutFileName
    End Function

    '' Added by Vignesh Babu.S.S on 10-06-2016 to Retrieve The Report
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
