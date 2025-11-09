'================================================================================================================================
' Purpose : To Bind the Card Batches.

' Who             When           What
''--------        -------        -------
''Revathi.G        14-Oct-15      Intial
''Ramsekar.K       18-May-16      Remove EmptyGrid() in script.
''Poorna K         04-21-2017     To clear selected Items,sort expression and filter expression.

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Partial Class Tools_ucCardPrint
    Inherits System.Web.UI.UserControl
    Dim l_oracleConnStr As New ConnString
    Dim cmd As New OracleCommand
    Dim editItem As GridEditableItem

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsCards.asmx"))
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgCardBatches.MasterTableView.GetColumn("CRD_BAT_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgCardBatches.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCardBatches.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCardBatches.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith


    End Sub
End Class
