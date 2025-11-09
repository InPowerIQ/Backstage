'=======================================================================================================================================
'' Purpose : To search employee
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Prasanna              01-Sep-2015           Initial
'' Siddharth             25-Apr-2016           Added hidden field (hfShowGrpIns) for Addtional restrictions Employee Payroll Info screens.
'=======================================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_Payroll_ucPayParties
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPayroll.asmx"))

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientKeyPressing = "Group_OnClientKeyPressing"
        rcbGroup.TabIndex = 4

        rgParty.DataSource = String.Empty
        rgParty.Rebind()
    End Sub
End Class
