Imports Telerik.Web.UI

Partial Class Tools_UcHistroy
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        rwCustHist.VisibleOnPageLoad =False 
    End Sub

    Protected Sub rgCustHistroy_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCustHistroy.ItemCommand
        rwCustHist.VisibleOnPageLoad = True
    End Sub
End Class
