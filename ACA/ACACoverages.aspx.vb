Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class ACA_ACACoverages
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim ACACovkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsACACoverage.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminACAModel")
    End Sub

    Protected Sub rgACACoverage_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACACoverage.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ACACovkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_COV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            ACACovkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgACACoverage.AllowFilteringByColumn = False
            ClearFilterExpression(rgACACoverage)
            rgACACoverage.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgACACoverage.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgACACoverage.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Then
            edsACACoverage.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbDisplayFlag"), CheckBox).Checked, "Y", "N")
            edsACACoverage.InsertParameters("EXCLUDE_REPORT_FLAG").DefaultValue = "N"
        ElseIf e.CommandName = "Update" Then
            edsACACoverage.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbDisplayFlag"), CheckBox).Checked, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgACACoverage.AllowFilteringByColumn = True
            ClearFilterExpression(rgACACoverage)
            rgACACoverage.Rebind()
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACACoverage.AllowFilteringByColumn = False
            rgACACoverage.Rebind()
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACACoverage)
        End If
    End Sub

    Protected Sub rgACACoverage_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACACoverage.ItemDataBound
        Dim cmdItem As GridCommandItem = DirectCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            'Hide edit and delete button while insert/edit
            If rgACACoverage.EditIndexes.Count > 0 Or rgACACoverage.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditACACoverage").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit ACA Coverage Code : " + DataBinder.Eval(e.Item.DataItem, "ACA_CVG_TYP_CODE").ToString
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
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACACoverage.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("ACA_CVG_TYP_CODE").FindControl("rtbACACoverageCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACACoverage.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("ACA_CVG_TYP_CODE").FindControl("rtbACACoverageCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgACACoverage_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACACoverage.PreRender
        If ACACovkey = "" Then
            If rgACACoverage.Items.Count > 0 And rgACACoverage.EditIndexes.Count = 0 And Not rgACACoverage.MasterTableView.IsItemInserted And rgACACoverage.SelectedIndexes.Count = 0 Then
                rgACACoverage.Items(0).Selected = True
                rgACACoverage.SelectedIndexes.Add(0)
            End If
        Else
            If rgACACoverage.MasterTableView.FindItemByKeyValue("ACA_COV_ID", Convert.ToInt32(ACACovkey)) IsNot Nothing Then
                rgACACoverage.MasterTableView.FindItemByKeyValue("ACA_COV_ID", Convert.ToInt32(ACACovkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgACACoverage.AllowFilteringByColumn Then
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgACACoverage.AllowFilteringByColumn Then
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgACACoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgACACoverage_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACACoverage.ItemInserted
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

    Protected Sub rgACACoverage_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACACoverage.ItemUpdated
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

    Protected Sub edsACACoverage_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACACoverage.Selecting
        If rgACACoverage.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgACACoverage, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsACACoverage_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACACoverage.Inserted
        If e.Exception Is Nothing Then
            ACACovkey = DirectCast(e.Entity, AdminACAModel.ACA_COVERAGES).ACA_COV_ID
        End If
    End Sub

    Protected Sub edsACACoverage_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACACoverage.Updated
        If e.Exception Is Nothing Then
            ACACovkey = DirectCast(e.Entity, AdminACAModel.ACA_COVERAGES).ACA_COV_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgACACoverage.MasterTableView.GetColumn("ACA_CVG_TYP_CODE").CurrentFilterValue = "" Then
            rgACACoverage.MasterTableView.GetColumn("ACA_CVG_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgACACoverage.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgACACoverage.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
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
