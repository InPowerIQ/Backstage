'=====================================================================================
'' Purpose : To get Admin/Bank Signatures
''
''  Modification History

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            08-Oct-2014           Initial
''  Siddharth            06-oct-2015           Create a separate model for Performance issue.
''  Karthik              02-Nov-2015           Done changes for case sensitivity while filtering in entity grid, implemented show/hide filter.
''  Malathy             16-Jun-2016            Revisit
'====================================================================================
'' Grid Used
'' 1.rgBankSignatures  -  EntityDatasource -   edsBankSignatures
''
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class BankSignatures
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim BankSigId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsBankSignatures.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
    End Sub

    Protected Sub rgBankSignatures_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBankSignatures.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BankSigId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SIG_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            BankSigId = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgBankSignatures.AllowFilteringByColumn = False
            ClearFilterExpression(rgBankSignatures)
            rgBankSignatures.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgBankSignatures.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBankSignatures.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgBankSignatures.AllowFilteringByColumn = True
            ClearFilterExpression(rgBankSignatures)
            rgBankSignatures.Rebind()
            TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBankSignatures.AllowFilteringByColumn = False
            rgBankSignatures.Rebind()
            TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBankSignatures)
        End If
    End Sub

    Protected Sub rgBankSignatures_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgBankSignatures.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgBankSignatures.EditIndexes.Count > 0 Or rgBankSignatures.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("ibAddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBnkSign"), LinkButton)
                linkinsbtn.Text = "Edit Bank Signature : " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("ibAddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBnkSign"), LinkButton)
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBankSignatures.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBankSignatures.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgBankSignatures_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBankSignatures.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgBankSignatures_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBankSignatures.ItemInserted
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

    Protected Sub rgBankSignatures_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBankSignatures.ItemUpdated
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

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgBankSignatures.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgBankSignatures.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBankSignatures.MasterTableView.GetColumn("FILE_NAME").CurrentFilterValue = "" Then
            rgBankSignatures.MasterTableView.GetColumn("FILE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgBankSignatures_PreRender(sender As Object, e As System.EventArgs) Handles rgBankSignatures.PreRender
        If BankSigId = "" Then
            If rgBankSignatures.MasterTableView.Items.Count <> 0 And rgBankSignatures.SelectedIndexes.Count = 0 And rgBankSignatures.EditIndexes.Count = 0 And Not rgBankSignatures.MasterTableView.IsItemInserted Then
                rgBankSignatures.SelectedIndexes.Add(0)
                rgBankSignatures.MasterTableView.Items(0).Selected = True
                rgBankSignatures.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgBankSignatures.MasterTableView.FindItemByKeyValue("SIG_ID", Convert.ToInt32(BankSigId)) IsNot Nothing Then
                rgBankSignatures.MasterTableView.FindItemByKeyValue("SIG_ID", Convert.ToInt32(BankSigId)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBankSignatures.AllowFilteringByColumn Then
                TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgBankSignatures.AllowFilteringByColumn Then
                TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBankSignatures.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsBankSignatures_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBankSignatures.Inserted
        If e.Exception Is Nothing Then
            BankSigId = DirectCast(e.Entity, AdmClaimsModel.SIGNATURES).SIG_ID
        End If
    End Sub

    Protected Sub edsBankSignatures_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBankSignatures.Selecting
        If rgBankSignatures.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBankSignatures, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsBankSignatures_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBankSignatures.Updated
        If e.Exception Is Nothing Then
            BankSigId = DirectCast(e.Entity, AdmClaimsModel.SIGNATURES).SIG_ID
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

