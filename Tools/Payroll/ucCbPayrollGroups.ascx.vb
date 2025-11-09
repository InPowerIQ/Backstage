'=====================================================================================
'' Purpose : To select Payroll group from ComboBox
''
''       Who              When                What  
''     ----------       -----------           -------
''      Uma           26-Sep-2014           Initial
''      Siddharth.R   01-Sep-2015           Added the new HiddenField (hfAddRes) for PayrollAuditReports screen.
''      Uma           16-11-2015            Changes Made for User Restriction Payroll Client Info
''      Saranya. A    11-02-2016            Use GetServerCurrentDate function for Retriving CurrentDate in rcbPayrollGroups_OnClientItemsRequesting
''============================================================================================================================================
''  Hidden Fiels Used:
''
''  hfPayCliInfo - HiddenField used in ParollClientInfo Page for User Restriction, Default Value is "N", Not needed to be used in other pages
''  hfAddRes     - HiddenField used in PayrollAuditReports page for addtional restriction. Default Value is "N", if u need this restriction
''                 Mean need pass the context value hfAddRes="Y"
''============================================================================================================================================

Imports Telerik.Web.UI

Partial Class Tools_Payroll_ucPayrollGroupsCb
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
    End Sub
End Class
