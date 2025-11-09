'========================================================================================
' Purpose : for Networks Dropdown

'   Who              When            What
'' --------         -------         -------
'' Kavikumar        17-Jun-2016     Initial           
''
'' ======================================================================================

Imports Telerik.Web.UI
Partial Class Tools_ucCBNetworks
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))
    End Sub
End Class
