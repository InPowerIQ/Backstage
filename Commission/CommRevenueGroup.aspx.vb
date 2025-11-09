''=====================================================================================
' Purpose : Commission/CommRevenue Group Report

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi         28-Aug-2015            Initial
'
'' Jaiyanthi             23-Oct-2015            Added Page_Unload Event  
''
'' Jaiyanthi             24-Mar-2016            Set * for Mandatory Fields
''
'' Divya Priya           13-Sep-2016            To add style sheet
''
'' Reshma.R               20-Oct-2016           To Add Ajax Loading Panel
'' 
'' Yohapriya S            06-May-2019           Changed Report path Calling Via New Webservice .
'=================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Commission_CommRevenueGroup
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        Dim rcbCommGroup As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbCommGroup.Width = 300
        rcbCommGroup.TabIndex = "1"

        rbExportToExcel.TabIndex = "4"
        rbExportToExcel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    '' Commented By Reshma.R on 20-Oct-2016

    'Protected Sub rbExportToExcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbExportToExcel.Click
    '    Dim GrpId As String = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox).SelectedValue
    '    Dim PeriodFrom As String = Format(rdpPeriodFrom.SelectedDate, "dd-MMM-yy")
    '    Dim PeriodTo As String = Format(rdpPeriodTo.SelectedDate, "dd-MMM-yy")
    '    Dim reportname As String = "comm_revenue_by_group"
    '    Dim paramList As String = "+P_FROM_DATE=" + PeriodFrom + "+P_TO_DATE=" + PeriodTo + "+P_COMM_GRP_ID=" + GrpId
    '    report.RunReport(reportname, "EXCEL", paramList)
    'End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommRevenueByGroupRpt(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CommRevenueByGroup", paramlist, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
