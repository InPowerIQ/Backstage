'=====================================================================================
'' Purpose : To enter, reverse, apply receipts.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              19-Oct-2015          Initial
''
''  Karthik              04-Nov-2015          Removed case-sensitivity in search option.
''
''  Karthik              02-Jun-2016          Added NVL in sdsQryBills datasource, Revisit.
''
''  Rajaganapathy        07-Sep-2017          Client Side Conversion
'==========================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' ViewFundAllocationTrns.aspx      Account                Sowndarya
''
'' ReceiptsNew.aspx                    Account                Nandhini, Rajaganapathy
''=========================================================================================
Partial Class Tools_ucBillHeadersView
    Inherits System.Web.UI.UserControl
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))
    End Sub
End Class
