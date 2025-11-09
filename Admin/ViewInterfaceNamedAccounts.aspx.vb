''========================================================================
' Purpose : To View the Interface Named Accounts
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            22-Jun-15        Initial 
''   
'' Bala.A               24-Aug-2015      Remove Connection string (MyConnStr)
''=======================================================================
''Grid Used
'' 1. rgViewInterfaceNamedAccounts  - EntityDataSource - edsViewInterfaceNamedAccounts
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_ViewInterfaceNamedAccounts
    Inherits System.Web.UI.Page
    Dim conViewInterfaceNamedAccounts As New OracleConnection
    Dim cmdViewInterfaceNamedAccounts As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim dataItem As GridDataItem
    Dim editItem As GridEditableItem

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsViewInterfaceNamedAccounts.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
        edsPayrollInterfaceGL.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgViewInterfaceNamedAccounts.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewInterfaceNamedAccounts.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgViewInterfaceNamedAccounts.MasterTableView.GetColumn("PAYROLL_INTERFACE_GL.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Protected Sub edsViewInterfaceNamedAccounts_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsViewInterfaceNamedAccounts.Inserting
        Dim l_Name = TryCast(e.Entity, AdminModel.PAY_INT_NAMED_ACCOUNTS)
        l_Name.NAME = l_Name.NAME.Trim.ToUpper
    End Sub

    Protected Sub edsViewInterfaceNamedAccounts_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsViewInterfaceNamedAccounts.Updating
        Dim l_Name = TryCast(e.Entity, AdminModel.PAY_INT_NAMED_ACCOUNTS)
        l_Name.NAME = l_Name.NAME.Trim.ToUpper
    End Sub

End Class
