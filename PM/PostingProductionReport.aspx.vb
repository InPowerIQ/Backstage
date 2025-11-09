'=====================================================================================
'' Purpose : Posting Production Report

''   Who                    When                    What  
'' ----------              -----------             -------
'' K.K.PremKumar,            07-Feb-2017            Initial
'' Balkis A
''
'' Balkis                    28-Feb-2017            Increase the width of date time picker.
''
'' Naveen Kumar K            12-Nov-2018            Calling Trdx to ReportsDev WebService Call
''
'' Naveen Kumar K            17-JAN-2019            Changed Destination format as XlSX Instead of XLS

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI.GridExcelBuilder
Imports System.Web.Services
Imports System.IO
Imports ReportsWS

Partial Class PM_PostingProductionReport
    Inherits System.Web.UI.Page
    Dim wsBackstage As New wsBackStage
    Dim l_ClientTimeZone As String
    Dim l_OracleTimeZone, l_queryFromDateStr, l_queryUptoDateStr As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim ReportDate As DateTime = New DateTime(Now.Year, Now.Month, Now.Day, Now.Hour, 0, 0)
        If Not Page.IsPostBack Then
            l_ClientTimeZone = TimeZoneInfo.Local.StandardName.ToUpper
            If l_ClientTimeZone = "INDIA STANDARD TIME" Then
                rblTimeZoneSelect.SelectedValue = "ASIA/CALCUTTA"
                l_OracleTimeZone = "ASIA/CALCUTTA"
            Else
                rblTimeZoneSelect.SelectedValue = "US/CENTRAL"
                l_OracleTimeZone = "US/CENTRAL"
            End If

            rdtpResolvedUpto.SelectedDate = ReportDate
            rdtpResolvedFrom.SelectedDate = ReportDate.AddDays(-1)
        End If

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPostingProductionReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PostingProduction", paramList, "XLSX")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfFileName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
