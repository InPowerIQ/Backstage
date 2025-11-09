Imports Telerik.Web.UI

Partial Class Tools_ucSearchInvoiceReceipts
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsSearchInvoicereceipt.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        rwInvoiceReceipts.VisibleOnPageLoad = False

    End Sub
    

    Protected Sub btnInvoiceReceipt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnInvoiceReceipt.Click
        rgInvoice.Rebind()
        rwInvoiceReceipts.VisibleOnPageLoad = True
    End Sub

    Protected Sub rbInvFind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbInvFind.Click
        rgInvoice.Rebind()
    End Sub
End Class
