
'========================================================================================
' Purpose : To Group Custormer Service Calls Summary Report.

'   Who              When            What
'' --------         -------         -------
'' prem             05-July-2016     Initial           
''
'' prem             23-Sep-2016     Revisit Ajax Loading Panel Changed
'' ======================================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class ReportsMenu_GroupCustormerServiceCallsSummary
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub ReportsMenu_GroupCustormerServiceCallsSummary_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rdtpFROM.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        If Not IsPostBack Then
            rdtpFROM.SelectedDate = Format(Date.Now, "MM-dd-yyyy 00:00:00")
            rdtpCallsDateTimeUpto.SelectedDate = Format(Date.Now, "MM-dd-yyyy 23:59:59")
        End If

        rbReportinExcel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
