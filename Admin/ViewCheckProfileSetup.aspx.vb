'' Purpose : To add Admin/ViewCheckProfileSetup

''      Who                 When           What  
''   ----------          -----------      -------
''  Umamaheshwari         18-06-2015      Initial

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_ViewCheckProfileSetup
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsViewCheckProfileSetup.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgViewCheckProfileSetup.MasterTableView.GetColumn("PAYROLL_SERVICE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS1.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS2.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS3.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewCheckProfileSetup.MasterTableView.GetColumn("BANK_ACCOUNTS.BNK_ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub

    Protected Sub edsViewCheckProfileSetup_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsViewCheckProfileSetup.Selecting
        If rgViewCheckProfileSetup.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgViewCheckProfileSetup, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
