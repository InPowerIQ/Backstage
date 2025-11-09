'================================================================================================================================
' Purpose : Copy Billing Rate

'   Who             When           What
'' --------        -------        -------
''  
''
''Manimaran        14-Dec-15       To fix Restrict Enter Key
''
'' Santhi          24-Oct-16       Revisit
''
'' Santhi          11-Jul-2017     Close the BatchEdit for rgCopyRates in rbCopy_OnClientClicking Event.
''
'' Jusmitha.K      19-Feb-18       Set the default value as 1.00 for rtbFactorCode.
'' ================================================================================================================================

Imports Telerik.Web.UI

Partial Class ucCopyBillingRate
    Inherits System.Web.UI.UserControl
  
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        rcbSourceGroup.Focus()
        rgCopyRates.DataSource = String.Empty
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBill.asmx"))
    End Sub
End Class
