''========================================================================
' Purpose : To enter the Tax Authorities
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            19-Jun-15        Initial 
''
'' Anandhi             06-Oct-2015     Changed Model Name to increase Performance
''   
'' Malathy              03-Jun-2016    Revisit 
''=======================================================================
''Grid Used
'' 1. rgTaxAuthorities  - EntityDataSource - edsTaxAuthorities
''  AdminPayrollModel   - EntityModel Name
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_TaxAuthorities
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim TAkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsTaxAuthorities.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
    End Sub

    Protected Sub rgTaxAuthorities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTaxAuthorities.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TAkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TAX_AUTH_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TAkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgTaxAuthorities.AllowFilteringByColumn = False
            ClearFilterExpression(rgTaxAuthorities)
            rgTaxAuthorities.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTaxAuthorities.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTaxAuthorities.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgTaxAuthorities.AllowFilteringByColumn = True
            ClearFilterExpression(rgTaxAuthorities)
            rgTaxAuthorities.Rebind()
            TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgTaxAuthorities.AllowFilteringByColumn = False
            rgTaxAuthorities.Rebind()
            TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTaxAuthorities)
        End If

    End Sub

    Protected Sub rgTaxAuthorities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTaxAuthorities.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
           
            'Hide edit and delete button while insert/edit
            If rgTaxAuthorities.EditIndexes.Count > 0 Or rgTaxAuthorities.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditTaxAuthorities").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteTaxAuthorities").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit Tax Authority : " + DataBinder.Eval(e.Item.DataItem, "TAX_AUTH_CODE").ToString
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
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTaxAuthorities.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("TAX_AUTH_CODE").FindControl("rtbTaxAuthority"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTaxAuthorities.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("TAX_AUTH_CODE").FindControl("rtbTaxAuthority"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgTaxAuthorities.MasterTableView.GetColumn("TAX_AUTH_CODE").CurrentFilterValue = "" Then
            rgTaxAuthorities.MasterTableView.GetColumn("TAX_AUTH_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTaxAuthorities.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgTaxAuthorities.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsTaxAuthorities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTaxAuthorities.Inserted
        If e.Exception Is Nothing Then
            TAkey = DirectCast(e.Entity, AdminPayrollModel.TAX_AUTHORITIES).TAX_AUTH_ID
        End If
    End Sub

    Protected Sub edsTaxAuthorities_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTaxAuthorities.Inserting
        Dim l_TaxAuthority = TryCast(e.Entity, AdminPayrollModel.TAX_AUTHORITIES)
        If l_TaxAuthority IsNot Nothing Then
            l_TaxAuthority.DESCRIPTION = l_TaxAuthority.DESCRIPTION.Trim.ToUpper
            l_TaxAuthority.TAX_AUTH_CODE = l_TaxAuthority.TAX_AUTH_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsTaxAuthorities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTaxAuthorities.Selecting
        If rgTaxAuthorities.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgTaxAuthorities, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTaxAuthorities_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTaxAuthorities.Updated
        If e.Exception Is Nothing Then
            TAkey = DirectCast(e.Entity, AdminPayrollModel.TAX_AUTHORITIES).TAX_AUTH_ID
        End If
    End Sub

    Protected Sub edsTaxAuthorities_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTaxAuthorities.Updating
        Dim l_TaxAuthority = TryCast(e.Entity, AdminPayrollModel.TAX_AUTHORITIES)
        If l_TaxAuthority IsNot Nothing Then
            l_TaxAuthority.DESCRIPTION = l_TaxAuthority.DESCRIPTION.Trim.ToUpper
            l_TaxAuthority.TAX_AUTH_CODE = l_TaxAuthority.TAX_AUTH_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgTaxAuthorities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTaxAuthorities.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTaxAuthorities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTaxAuthorities.ItemInserted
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

    Protected Sub rgTaxAuthorities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTaxAuthorities.ItemUpdated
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

    Protected Sub rgTaxAuthorities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTaxAuthorities.PreRender
        If TAkey = "" Then
            If rgTaxAuthorities.Items.Count > 0 And rgTaxAuthorities.EditIndexes.Count = 0 And Not rgTaxAuthorities.MasterTableView.IsItemInserted And rgTaxAuthorities.SelectedIndexes.Count = 0 Then
                rgTaxAuthorities.Items(0).Selected = True
                rgTaxAuthorities.SelectedIndexes.Add(0)
                rgTaxAuthorities.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTaxAuthorities.MasterTableView.FindItemByKeyValue("TAX_AUTH_ID", Convert.ToInt32(TAkey)) IsNot Nothing Then
                rgTaxAuthorities.MasterTableView.FindItemByKeyValue("TAX_AUTH_ID", Convert.ToInt32(TAkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTaxAuthorities.AllowFilteringByColumn Then
                TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTaxAuthorities.AllowFilteringByColumn Then
                TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTaxAuthorities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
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
