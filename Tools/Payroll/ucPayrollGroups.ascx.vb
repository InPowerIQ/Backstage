'' Purpose : To  Payroll/BillingInfo

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  14-09-2015           To get the group name in ucPayGroupResult
''  Uma                     16-11-2015           Changes Made for User Restriction Payroll Client Info
''  Saranya                 27-09-2016           Added Hold Resean coloumn
''  Poorna K                02-03-2017           Adjust Height to expose records and Reset Hold column value to default
''==========================================================================================================
'' Note: 
''========
'' Changed arguments passing to the function ucPaySearchGroup(PayCli) for User Restriction
'' For PayrollClientInfo PayCliIn has to be passed as "Y"
'' For Other Pages PayCliIn has to be passed as "N"

Imports Telerik.Web.UI

Partial Class Tools_PayrollGroups
    Inherits System.Web.UI.UserControl
    Dim l_connStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPayroll.asmx"))
    End Sub
End Class
