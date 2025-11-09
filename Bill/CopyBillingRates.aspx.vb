'================================================================================================================================
' Purpose : To Setup ADS GroupLists.

'   Who             When           What
'' --------        -------        -------
''  Revathy          02-Nov-15        Intial
''
''  Santhi          10-Oct-16       Revisit
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Billing_CopyBillingRates
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
