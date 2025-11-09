'=====================================================================================
'' Purpose : To get PM/ReceiptBatch

''   Who                    When                What  
'' ----------            -----------           -------
'' Vijayalakshmi         20-Apr-2015            Initial
''
'' Prasanna              05-Oct-2015            Batch Date Column Changed to Bound Column.
''
'' Balkis                12-Jul-2016            In ucSearchReceiptsReturn script function, pass batch date and desc as additional parameters.
''
'' Vignesh Babu.S.S      07-Dec-2016            To Add Paging Feature in "rgReceiptBatch" Grid
''
'' Karthik               26-Sep-2017            Fixed minor issues.
'====================================================================================

Imports Telerik.Web.UI

Partial Class Tools_ucSearchReceiptBatch
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsPMSystem.asmx"))
        rwReceipts.VisibleOnPageLoad = False
    End Sub

   
    Protected Sub rbFind_Click(sender As Object, e As System.EventArgs) Handles rbFind.Click
        rgReceiptBatch.Rebind()
    End Sub
End Class
