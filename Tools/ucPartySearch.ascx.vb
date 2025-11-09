'=======================================================================================================================================
'' Purpose : To search employee
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Prasanna              01-Sep-2014           Initial
'' Siddharth             02-Dec-2015           Added hidden field (hfGrpInsuredPty) for Addtional restrictions Employee Payroll Info screens.
'' Siddharth             09-Feb-2016           Addtionally implement the DOB and StudentID as a serach column.
'' Siddharth             10-May-2016           Changed the caption 'Name' to 'Last Name'
'' Siddharth             24-Jun-2016           In result, added Group num, name column.
'' Balkis                22-Dec-2016           Replace "'" into "''" in first and last name textbox.
'' Karthik               13-Jan-2017           Fixed Enter key issue while search for Enrollment.
'' Balkis                23-Jan-2017           Added trim() in BindPartyGrid function.
'' Balkis                04-Nov-2019           Made changes for Member ID.
'' Balkis                10-Jan-2020           Added member id column in rgParties grid.
'' Sahimeenal K          13-Jan-2020           Implemented member id
'=======================================================================================================================================
Partial Class ucPartySearch
    Inherits System.Web.UI.UserControl

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        TryCast(ucGroupForGrid.FindControl("rcbGroup"), Telerik.Web.UI.RadComboBox).TabIndex = "4"
        TryCast(ucGroupForGrid.FindControl("rcbGroup"), Telerik.Web.UI.RadComboBox).OnClientKeyPressing = "rcbGroupSearch_OnClientKeyPressing"
        rgParties.DataSource = String.Empty
        rgParties.Rebind()
    End Sub
End Class
