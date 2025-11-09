''=====================================================================================
' Purpose : Commission/Exception Report

''   Who                    When                What  
'' ----------            -----------           -------
'' Yogesh               08-Sep-2015            Initial
''
'' Jaiyanthi            23-Oct-2015           Added Page_Unload Event  
''
'' Vigneshwari          29-Feb-2016           Restrict Tab Index after View button click,Tooltip for View
''
'' Divya Priya          13-Sep-2016           To add style sheet
''
'' Poorna.k             19-oCT-2016           Add Ajax Panel
''
''Sri Sruthi Lakshmi V  18-Dec-2018     Removed main If condition in rbView_OnClientClicking
''
''Sathish kumar S,     
''Uma Maheswari K       26-Jul-2019          Change report calling path via new webservice, Removed Parameter (p_report_type)
''
'' Sruthi V             17-Dec-2019          Changed the report calling via new webservice.
''
'' Sruthi V             06-Mar-2020          Removed the alert for dates.
''
'' GnanaJothi S         05-Mar-2021          Changed report format PDF to XLSX
'============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Commission_ExceptionReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rdpPerStartDate.Focus()
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        rbView.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunExceptionReport(ByVal reportNameTrdx As String, ByVal paramlistTrdx As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportNameTrdx, paramlistTrdx, "xlsx")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
