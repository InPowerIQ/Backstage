'=====================================================================================
'' Purpose : To Search, Adhoc ReceiptBatch.
''
''   Who                    When                What  
'' ----------            -----------           -------
''
''  Rajaganapathy P       26-Mar-2019          Initial
'' 
''  Sruthi V              03-Oct-2019          Added Pagesize in GetAdhocReceiptBatches
'' ==========================================================================================
Imports Telerik.Web.UI
Partial Class Tools_ucAdhocReceipts
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsAdhocInvoice.asmx"))
    End Sub
End Class
