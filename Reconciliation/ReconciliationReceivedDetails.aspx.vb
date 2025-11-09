'========================================================================
' Purpose : To Print Reconciliation Received Details 
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' K.Ramsekar          08-Sep-2016      Initial 

''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Reconciliation_ReconciliationReceivedDetails
    Inherits System.Web.UI.Page
    Dim wsBackstage As New wsBackStage

    Protected Sub Reconciliation_ReconciliationReceivedDetails_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rdpECSBillDate.Focus()
        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Reconciliation_ReconciliationReceivedDetails_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    
End Class
