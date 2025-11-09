''========================================================================
' Purpose : To get the Reconcile Group.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R            13-Dec-15        Initial
'' Palani. R            20-Oct-16        Get the all groups records when Find button clicked.
'' Palani R             07-Nov-16        Given a option for quering All status (rcbAllStatus).

Imports Telerik.Web.UI

Partial Class Tools_ucReconcileBill
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReconciliation.asmx"))
    End Sub
End Class
