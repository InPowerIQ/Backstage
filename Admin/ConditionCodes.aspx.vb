'========================================================================
''Purpose : To add Condition Codes 

''Who                When           What
''--------          -------         ----------------------
'' Shahithya        15-Oct-2014     Initial   
''
'' Anupriya         06-Oct-2015     Model Name = AdmClaimCodeModel
''
'' Bala             02-Nov-2015     Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment.
''
'' Sridevi K R      08-Jun-2016     Revisit    
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ConditionCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_CondCde As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsConditionCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub rgCondCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCondCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_CondCde = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COND_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_CondCde = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCondCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCondCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgCondCodes.AllowFilteringByColumn = False
            CondcodesClearFilter(rgCondCodes)
            rgCondCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgCondCodes.AllowFilteringByColumn = True
            TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCondCodes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCondCodes.AllowFilteringByColumn = False
            rgCondCodes.Rebind()
            TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            CondcodesClearFilter(rgCondCodes)
        End If

    End Sub

    Protected Sub CondcodesClearFilter(ByVal filtergrid As RadGrid)
        For Each CondCodeCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf CondCodeCol Is GridTemplateColumn Then
                Dim CondCodeClumn As GridTemplateColumn = TryCast(CondCodeCol, GridTemplateColumn)
                CondCodeClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCondCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCondCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("ConditionCodesEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgCondCodes.EditIndexes.Count > 0 Or rgCondCodes.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("CondCodesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkConditionCode"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkConCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConCodeClearFilter"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkConditionCode"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkConditionCode"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConditionCode"), LinkButton).Text = "Edit Condition Code : " + DataBinder.Eval(e.Item.DataItem, "COND_CODE".ToString)
                DirectCast(cmdItem.FindControl("lnkConCodeClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkConditionCode"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkConditionCode"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCondCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCndCodes"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCondCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCndCodes"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgCondCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCondCodes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCondCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCondCodes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCondCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCondCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        If rgCondCodes.MasterTableView.GetColumn("COND_CODE").CurrentFilterValue = "" Then
            rgCondCodes.MasterTableView.GetColumn("COND_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCondCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCondCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsConditionCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsConditionCodes.Inserted
        If e.Exception Is Nothing Then
            l_CondCde = TryCast(e.Entity, AdmClaimCodeModel.CONDITION_CODES).COND_ID
        End If
    End Sub

    Protected Sub edsConditionCodes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsConditionCodes.Inserting
        Dim l_ConditionCodes = TryCast(e.Entity, AdmClaimCodeModel.CONDITION_CODES)
        If l_ConditionCodes IsNot Nothing Then
            l_ConditionCodes.COND_CODE = l_ConditionCodes.COND_CODE.Trim
        End If
    End Sub

    Protected Sub edsConditionCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsConditionCodes.Updating
        Dim l_ConditionCodes = TryCast(e.Entity, AdmClaimCodeModel.CONDITION_CODES)
        If l_ConditionCodes IsNot Nothing Then
            l_ConditionCodes.COND_CODE = l_ConditionCodes.COND_CODE.Trim
        End If
    End Sub

    Protected Sub edsConditionCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsConditionCodes.Selecting
        If rgCondCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCondCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsConditionCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsConditionCodes.Updated
        If e.Exception Is Nothing Then
            l_CondCde = TryCast(e.Entity, AdmClaimCodeModel.CONDITION_CODES).COND_ID
        End If
    End Sub

    Protected Sub rgCondCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgCondCodes.PreRender
        If l_CondCde = "" Then
            If rgCondCodes.MasterTableView.Items.Count <> 0 And rgCondCodes.MasterTableView.IsItemInserted <> True Then
                If rgCondCodes.SelectedIndexes.Count = 0 And rgCondCodes.EditIndexes.Count = 0 Then
                    rgCondCodes.SelectedIndexes.Add(0)
                    rgCondCodes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgCondCodes.MasterTableView.FindItemByKeyValue("COND_ID", Convert.ToInt32(l_CondCde)) IsNot Nothing Then
                rgCondCodes.MasterTableView.FindItemByKeyValue("COND_ID", Convert.ToInt32(l_CondCde)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgCondCodes.AllowFilteringByColumn Then
                TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgCondCodes.AllowFilteringByColumn Then
                TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgCondCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkConCodeClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    
End Class
