''  Purpose : usercontrol to get memo details in find button in Credit & Debit Memo pages

''   Who                    When                What  
'' ----------            -----------           -------
''  Manimaran                                 Set functinalities for Debit memo
''  Uma                 12-Oct-2015           Added functinalities to get credit memo
'' Saravanan Thangaraj  28-Oct-2016           Telerik 2016 has changed the column visbility property, for that changed visiblity Property.
'' Surendar             14-Nov-2016           Modified Grid Created event, tabindex fixed and Changed Cr_bill_num, db_bill_num column to grid template Column
'' Santhi               22-Mar-2017           Changed the filter search functionality
'' Santhi               20-Apr-2017           Clear the filter value while clicking the Clear Button.  
'' Santhi               24-Apr-2017           Changed the description column Unique Name as 'BillDescription' and Bind the grid while clicking Page.
'' Jusmitha K           17-Aug-2017           Removed clearing the selected items in rwFindDebitMemo for Debit Memo only.
'' Jusmitha K           19-Sep-2017           Removed clearing the selected items in rwFindDebitMemo for Status Combobox.
'' Sushmitha S.R        30-Mar-2018           Make 'New' as default in status combobox(rcbStatusTypes).

Partial Class Bill_ucDebitMemo
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsStatusTypes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBill.asmx"))
        rgDebitMemo.DataSource = String.Empty
        rgDebitMemo.Rebind()
    End Sub
End Class

   

