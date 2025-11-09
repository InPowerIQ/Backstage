''========================================================================
' Purpose : To Select the Groups
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            09-Jul-15        Initial 
''   
'' Nandhinidevi         23-May-17        Added checkDate and Status as one of parameter for ucEditAccumulatorsReturn function. 
''
'' Nandhinidevi         06-Sep-17        Reverted back the ucEditAccumulatorsReturn changes.
''=======================================================================


Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Partial Class Tools_Payroll_ucEditAccumulators
    Inherits System.Web.UI.UserControl
    Dim l_oracleConnStr As New ConnString
    Dim cmd As New OracleCommand
    Dim editItem As GridEditableItem

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPayroll.asmx"))
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgFindGroups.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFindGroups.MasterTableView.GetColumn("PAYROLL_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFindGroups.MasterTableView.GetColumn("PAYROLL_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFindGroups.MasterTableView.GetColumn("CHECK_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFindGroups.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFindGroups.MasterTableView.GetColumn("GROUP_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
End Class
