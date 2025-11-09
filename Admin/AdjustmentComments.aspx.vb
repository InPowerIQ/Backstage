'' Purpose : To add Admin/AdjustmentComments
''
''      Who                 When               What  
''   ----------         -----------          -------
''  Umamaheshwari       16-07-2015           Initial
''  Siddharth           08-10-2015           Create a new model for forformance issues
''  Revathy             02-Nov-2015          Changes for show filter / hide filter
''  Sridevi K R         15-Jun-2016          Revisit   
''===============================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_AdjustmentComments
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ACkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsAdjustmentComments.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
    End Sub

    Protected Sub rgAdjustmentComments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdjustmentComments.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ACkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADJ_COM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ACkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAdjustmentComments.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAdjustmentComments.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgAdjustmentComments.AllowFilteringByColumn = False
            AdjCommClearFilter(rgAdjustmentComments)
            rgAdjustmentComments.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAdjustmentComments.AllowFilteringByColumn = True
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "RemoveFilter"
            rgAdjustmentComments.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAdjustmentComments.AllowFilteringByColumn = False
            AdjCommClearFilter(rgAdjustmentComments)
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            rgAdjustmentComments.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AdjCommClearFilter(rgAdjustmentComments)
            rgAdjustmentComments.Rebind()
            rgAdjustmentComments.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub AdjCommClearFilter(ByVal filtergrid As RadGrid)
        For Each AdjcommCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AdjcommCoulmn Is GridBoundColumn Then
                Dim AdjustCoulmn As GridBoundColumn = TryCast(AdjcommCoulmn, GridBoundColumn)
                AdjustCoulmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgAdjustmentComments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAdjustmentComments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAdjustmentComments.EditIndexes.Count > 0 Or rgAdjustmentComments.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditAdjustmentComments").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteAdjustmentComments").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAdjustment"), LinkButton).Text = "Edit Adjustment : " + DataBinder.Eval(e.Item.DataItem, "ADJ_COM_CD").ToString
                DirectCast(cmdItem.FindControl("lnkAdjustment"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAdjustment"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAdjustment"), LinkButton).Text = "Add Adjustment Comments "
                DirectCast(cmdItem.FindControl("lnkAdjustment"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAdjustment"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAdjustmentComments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("ADJ_COM_CD").FindControl("rtbAdjComCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAdjustmentComments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbAdjComCode As RadTextBox = TryCast(edititem("ADJ_COM_CD").FindControl("rtbAdjComCode"), RadTextBox)
                rtbAdjComCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgAdjustmentComments.MasterTableView.GetColumn("ADJ_COM_CD").CurrentFilterValue = "" Then
            rgAdjustmentComments.MasterTableView.GetColumn("ADJ_COM_CD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdjustmentComments.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAdjustmentComments.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsAdjustmentComments_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdjustmentComments.Inserted
        If e.Exception Is Nothing Then
            ACkey = DirectCast(e.Entity, ClaimCodeModel.ADJUSTMENT_COMMENTS).ADJ_COM_ID
        End If
    End Sub

    Protected Sub edsAdjustmentComments_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAdjustmentComments.Selecting
        If rgAdjustmentComments.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAdjustmentComments, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAdjustmentComments_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdjustmentComments.Updated
        If e.Exception Is Nothing Then
            ACkey = DirectCast(e.Entity, ClaimCodeModel.ADJUSTMENT_COMMENTS).ADJ_COM_ID
        End If
    End Sub

    Protected Sub rgAdjustmentComments_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAdjustmentComments.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAdjustmentComments_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAdjustmentComments.ItemInserted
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

    Protected Sub rgAdjustmentComments_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAdjustmentComments.ItemUpdated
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

    Protected Sub rgAdjustmentComments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAdjustmentComments.PreRender
        If ACkey = "" Then
            If rgAdjustmentComments.Items.Count > 0 And rgAdjustmentComments.EditIndexes.Count = 0 And Not rgAdjustmentComments.MasterTableView.IsItemInserted And rgAdjustmentComments.SelectedIndexes.Count = 0 Then
                rgAdjustmentComments.Items(0).Selected = True
                rgAdjustmentComments.SelectedIndexes.Add(0)
            End If
        Else
            If rgAdjustmentComments.MasterTableView.FindItemByKeyValue("ADJ_COM_ID", Convert.ToInt32(ACkey)) IsNot Nothing Then
                rgAdjustmentComments.MasterTableView.FindItemByKeyValue("ADJ_COM_ID", Convert.ToInt32(ACkey)).Selected = True
            End If
        End If

        If rgAdjustmentComments.AllowFilteringByColumn Then
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAdjustmentComments.AllowFilteringByColumn Then
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdjustmentComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
