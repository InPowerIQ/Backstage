'' Purpose : To Search, Adhoc Invoices.
''
''   Who                    When                What  
'' ----------            -----------           -------
''
''  Rajaganapathy P       03-26-2019          Initial
''
''  Yohapriyadharshni S   08-01-2019          Added group filter and showcancelled option for displaying CANCELLED records.
''
''  Yohapriyadharshni S   08-27-2019          Added invoice amount in grid.
''  
''  Madhumitha M          09-18-2019          Added Account manager,Cancel Reason fields in grid.
''  
''  Amirtha A             06-08-2021          Added Adhoc type Code column in the grid and search option in the window.
'' ====================================================================================================================

Imports Telerik.Web.UI
Partial Class Tools_ucGenInvoice
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsAdhocInvoice.asmx"))

    End Sub
End Class
