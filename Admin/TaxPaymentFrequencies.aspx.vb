''========================================================================
' Purpose : To enter the Tax Payment Frequencies
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            19-Jun-15        Initial 
''
'' Anandhi               06-Oct-2015     Changed Model Name to increase Performance
''   
'' Malathy              03-Jun-2016     Revisit
''=======================================================================
''Grid Used
'' 1. rgTaxPaymentFrequencies  - EntityDataSource - edsTaxPaymentFrequencies
'' AdminPayrollModel   - EntityModel Name
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_TaxPaymentFrequencies
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim TPkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsTaxPaymentFrequencies.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")

    End Sub

    Protected Sub rgTaxPaymentFrequencies_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTaxPaymentFrequencies.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TPkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TAX_PAY_FREQ_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TPkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgTaxPaymentFrequencies.AllowFilteringByColumn = False
            ClearFilterExpression(rgTaxPaymentFrequencies)
            rgTaxPaymentFrequencies.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTaxPaymentFrequencies.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTaxPaymentFrequencies.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgTaxPaymentFrequencies.AllowFilteringByColumn = True
            ClearFilterExpression(rgTaxPaymentFrequencies)
            rgTaxPaymentFrequencies.Rebind()
            TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgTaxPaymentFrequencies.AllowFilteringByColumn = False
            rgTaxPaymentFrequencies.Rebind()
            TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTaxPaymentFrequencies)
        End If
    End Sub

    Protected Sub rgTaxPaymentFrequencies_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTaxPaymentFrequencies.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            'Hide edit and delete button while insert/edit
            If rgTaxPaymentFrequencies.EditIndexes.Count > 0 Or rgTaxPaymentFrequencies.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditTaxPaymentFrequencies").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteTaxPaymentFrequencies").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit Tax Payment Frequencies : " + DataBinder.Eval(e.Item.DataItem, "TAX_PAY_FREQ_CODE").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            End If
        End If

        'Hide add new record button while insert
        If e.Item.OwnerTableView.IsItemInserted Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTaxPaymentFrequencies.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("TAX_PAY_FREQ_CODE").FindControl("rtbFrequency"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTaxPaymentFrequencies.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("TAX_PAY_FREQ_CODE").FindControl("rtbFrequency"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgTaxPaymentFrequencies.MasterTableView.GetColumn("TAX_PAY_FREQ_CODE").CurrentFilterValue = "" Then
            rgTaxPaymentFrequencies.MasterTableView.GetColumn("TAX_PAY_FREQ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTaxPaymentFrequencies.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgTaxPaymentFrequencies.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsTaxPaymentFrequencies_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTaxPaymentFrequencies.Inserted
        If e.Exception Is Nothing Then
            TPkey = DirectCast(e.Entity, AdminPayrollModel.TAX_PAYMENT_FREQUENCIES).TAX_PAY_FREQ_ID
        End If
    End Sub

    Protected Sub edsTaxPaymentFrequencies_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTaxPaymentFrequencies.Inserting
        Dim l_Frequency = TryCast(e.Entity, AdminPayrollModel.TAX_PAYMENT_FREQUENCIES)
        If l_Frequency IsNot Nothing Then
            l_Frequency.TAX_PAY_FREQ_CODE = l_Frequency.TAX_PAY_FREQ_CODE.Trim.ToUpper
            l_Frequency.DESCRIPTION = l_Frequency.DESCRIPTION.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsTaxPaymentFrequencies_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTaxPaymentFrequencies.Selecting
        If rgTaxPaymentFrequencies.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgTaxPaymentFrequencies, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTaxPaymentFrequencies_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTaxPaymentFrequencies.Updated
        If e.Exception Is Nothing Then
            TPkey = DirectCast(e.Entity, AdminPayrollModel.TAX_PAYMENT_FREQUENCIES).TAX_PAY_FREQ_ID
        End If
    End Sub

    Protected Sub edsTaxPaymentFrequencies_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTaxPaymentFrequencies.Updating
        Dim l_Frequency = TryCast(e.Entity, AdminPayrollModel.TAX_PAYMENT_FREQUENCIES)
        If l_Frequency IsNot Nothing Then
            l_Frequency.TAX_PAY_FREQ_CODE = l_Frequency.TAX_PAY_FREQ_CODE.Trim.ToUpper
            l_Frequency.DESCRIPTION = l_Frequency.DESCRIPTION.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgTaxPaymentFrequencies_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTaxPaymentFrequencies.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTaxPaymentFrequencies_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTaxPaymentFrequencies.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTaxPaymentFrequencies_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTaxPaymentFrequencies.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTaxPaymentFrequencies_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTaxPaymentFrequencies.PreRender
        If TPkey = "" Then
            If rgTaxPaymentFrequencies.Items.Count > 0 And rgTaxPaymentFrequencies.EditIndexes.Count = 0 And Not rgTaxPaymentFrequencies.MasterTableView.IsItemInserted And rgTaxPaymentFrequencies.SelectedIndexes.Count = 0 Then
                rgTaxPaymentFrequencies.Items(0).Selected = True
                rgTaxPaymentFrequencies.SelectedIndexes.Add(0)
                rgTaxPaymentFrequencies.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTaxPaymentFrequencies.MasterTableView.FindItemByKeyValue("TAX_PAY_FREQ_ID", Convert.ToInt32(TPkey)) IsNot Nothing Then
                rgTaxPaymentFrequencies.MasterTableView.FindItemByKeyValue("TAX_PAY_FREQ_ID", Convert.ToInt32(TPkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTaxPaymentFrequencies.AllowFilteringByColumn Then
                TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTaxPaymentFrequencies.AllowFilteringByColumn Then
                TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTaxPaymentFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
