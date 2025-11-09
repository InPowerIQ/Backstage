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
'=====================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' Receipts.aspx                    Account                Karthik
''
'' ViewFundAllocationTrns.aspx      Account                Karthik
''================================================================================================

Partial Class Tools_ucBillHdrsView
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsQryBills.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))
    End Sub
End Class
