''=====================================================================================
' Purpose : ASO/ ASOExceptionList 

''  Who                    When                What  
'' ----------            -----------           -------
'' Yogesh               16-Oct-2015            Initial

'' Prem                 06-Oct-2016            Loading panel and input parameter send report clientside changed
''                                             add rbfile and page unload
''
'' Yogeshkumar KG       09-Nov-2018            To change the report calling Method
'===============================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS

Partial Class ASO_ASOExceptionList
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            RadScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

        rdpAsOfDate.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub


    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    ''Added by Yogeshkumar KG on(14-Nov-18) to change the report calling path via ReportWS
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunASOExceptionListReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ASOExceptionList", paramList, "pdf")
        Return OutFileName
    End Function

    Protected Sub page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
