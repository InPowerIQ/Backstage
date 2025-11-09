Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Groups_ACASafeHarborCodes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim safeHarborKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsACASafeHarbor.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminACAModel")
    End Sub

    Protected Sub rgACASafeHarborCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACASafeHarborCode.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                safeHarborKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_SAFE_HAR_COD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            safeHarborKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgACASafeHarborCode.AllowFilteringByColumn = False
            ClearFilterExpression(rgACASafeHarborCode)
            rgACASafeHarborCode.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgACASafeHarborCode.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgACASafeHarborCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Then
            edsACASafeHarbor.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbDisplayFlag"), CheckBox).Checked, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsACASafeHarbor.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbDisplayFlag"), CheckBox).Checked, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgACASafeHarborCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgACASafeHarborCode)
            rgACASafeHarborCode.Rebind()
            TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACASafeHarborCode.AllowFilteringByColumn = False
            rgACASafeHarborCode.Rebind()
            TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACASafeHarborCode)
        End If

    End Sub

    Protected Sub rgACASafeHarborCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACASafeHarborCode.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgACASafeHarborCode.EditIndexes.Count > 0 Or rgACASafeHarborCode.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditACASafeHarborCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit ACA Safe Harbor Code : " + DataBinder.Eval(e.Item.DataItem, "SAFE_HARBOR_CODE").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
            End If
        End If

        'Hide add new record button while insert
        If e.Item.OwnerTableView.IsItemInserted Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACASafeHarborCode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("SAFE_HARBOR_CODE").FindControl("rtbACASafeHarborCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACASafeHarborCode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("SAFE_HARBOR_CODE").FindControl("rtbACASafeHarborCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgACASafeHarborCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACASafeHarborCode.ItemInserted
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

    Protected Sub rgACASafeHarborCode_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACASafeHarborCode.ItemUpdated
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

    Protected Sub rgACASafeHarborCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACASafeHarborCode.PreRender
        If safeHarborKey = "" Then
            If rgACASafeHarborCode.Items.Count > 0 And rgACASafeHarborCode.EditIndexes.Count = 0 And Not rgACASafeHarborCode.MasterTableView.IsItemInserted And rgACASafeHarborCode.SelectedIndexes.Count = 0 Then
                rgACASafeHarborCode.Items(0).Selected = True
                rgACASafeHarborCode.SelectedIndexes.Add(0)
            End If
        Else
            If rgACASafeHarborCode.MasterTableView.FindItemByKeyValue("ACA_SAFE_HAR_COD_ID", Convert.ToInt32(safeHarborKey)) IsNot Nothing Then
                rgACASafeHarborCode.MasterTableView.FindItemByKeyValue("ACA_SAFE_HAR_COD_ID", Convert.ToInt32(safeHarborKey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACASafeHarborCode.AllowFilteringByColumn Then
                TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACASafeHarborCode.AllowFilteringByColumn Then
                TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACASafeHarborCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsACASafeHarbor_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACASafeHarbor.Inserted
        If e.Exception Is Nothing Then
            safeHarborKey = DirectCast(e.Entity, AdminACAModel.ACA_SAFE_HARBOR_CODES).ACA_SAFE_HAR_COD_ID
        End If
    End Sub

    Protected Sub edsACASafeHarbor_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACASafeHarbor.Selecting
        If rgACASafeHarborCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgACASafeHarborCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsACASafeHarbor_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACASafeHarbor.Updated
        If e.Exception Is Nothing Then
            safeHarborKey = DirectCast(e.Entity, AdminACAModel.ACA_SAFE_HARBOR_CODES).ACA_SAFE_HAR_COD_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgACASafeHarborCode.MasterTableView.GetColumn("SAFE_HARBOR_CODE").CurrentFilterValue = "" Then
            rgACASafeHarborCode.MasterTableView.GetColumn("SAFE_HARBOR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACASafeHarborCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgACASafeHarborCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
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
