''========================================================================
' Purpose : To get the Check Batches
''=======================================================================
''    Who                           When             What
'' -----------                   -----------       -----------
'' Vijaya Vaishnavi.J.M           23-Nov-16        Changed the CreationDate column to GridDateTimeColumn for DateFilter changes
''
'' Karthik                        01-Mar-17        Default focus to Batch ID filter control.

Partial Class Tools_ucSearchCheckBatch
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgFndChkBatch.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFndChkBatch.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFndChkBatch.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFndChkBatch.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFndChkBatch.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFndChkBatch.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFndChkBatch.Columns(7).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFndChkBatch.Columns(8).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
End Class
