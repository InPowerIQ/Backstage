''=============================================================================
'' Purpose: Query the Accumulator Buckets and Accrual Transations

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   11-Apr-2016          Initial
''
'' Malathy                02-JUN-2016          Initial
'' Palani R               11-Jul-2016          Added RadAjaxManager (ramAccumQuery), without RadAjaxManager Attachment EmptyFile not open. 
''=============================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Claims_AccumulatorQuery
    Inherits System.Web.UI.Page


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
