'=====================================================================================
'' Purpose : To Search, AdhocInvoice.
''
''   Who                    When                What  
'' ----------            -----------           -------
''
''  Rajaganapathy P       03-26-2019          Initial
'' 
''  Sruthi V              03-Oct-2019         Added Pagesize in GetAdhocInvoices.
'==========================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
''
'' AdhocInvoice.aspx                 Account                Naveen,Sruthi
''
''=========================================================================================
Imports Telerik.Web.UI
Partial Class Tools_ucAdhocReceipts
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsAdhocInvoice.asmx"))
    End Sub
End Class
