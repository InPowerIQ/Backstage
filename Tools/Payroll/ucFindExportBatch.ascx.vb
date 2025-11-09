''========================================================================
' Purpose : To Select the batches
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            02-Apr-15        Initial 
''   
''=======================================================================
''Grid Used
'' 1. ucFindExportBatch  - SQLDataSource - GetExportBatch
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Partial Class Tools_Payroll_ucFindExportBatch
    Inherits System.Web.UI.UserControl
    Dim l_oracleConnStr As New ConnString
    Dim cmd As New OracleCommand
    Dim editItem As GridEditableItem

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPayroll.asmx"))
    End Sub

    Protected Sub btnFindExportBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnFindExportBatch.Click
        rgFindBatches.Rebind()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgFindBatches.MasterTableView.GetColumn("BATCH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFindBatches.MasterTableView.GetColumn("EXPORT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFindBatches.MasterTableView.GetColumn("BATCH_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub

End Class
