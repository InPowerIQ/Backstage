''================================================================================================================================
' Purpose : To add Destination Types.

'  Who             When           What
'' --------        -------        -------
'' Yogesh         19-Nov-14        Intial
'' Sethupathi     08-oct-15        AdminScheduleModel
'' Sridevi        02-Nov-15        Added Show/Hide Filters and filtering columns
'' Freeda         14-sep-16        To add StyleSheet
''================================================================================================================================
' Grid used
' 1. rgDestinationTypes - EntityDataSource - edsDestinationTypes

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_DestinationTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim desid As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsDestinationTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
    End Sub
    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgDestinationTypes.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDestinationTypes.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgDestinationTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDestinationTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                desid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DES_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            desid = ""
        End If

        '' To show & hide filter
        If e.CommandName = "ShowFilter" Then
            rgDestinationTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgDestinationTypes)
            rgDestinationTypes.Rebind()
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDestinationTypes.AllowFilteringByColumn = False
            rgDestinationTypes.Rebind()
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDestinationTypes)
        End If
    End Sub

    Protected Sub rgDestinationTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgDestinationTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgDestinationTypes.EditIndexes.Count > 0 Or rgDestinationTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("DestTypeEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DestTypeDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Destination Type: " + DataBinder.Eval(e.Item.DataItem, "DES_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDestinationTypes.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCode As RadTextBox = TryCast(item("DES_CODE").FindControl("rtbCode"), RadTextBox)
                    rtbCode.Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDestinationTypes.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCode As RadTextBox = TryCast(item("DES_CODE").FindControl("rtbCode"), RadTextBox)
                    rtbCode.Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgDestinationTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDestinationTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDestinationTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDestinationTypes.ItemInserted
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

    Protected Sub rgDestinationTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDestinationTypes.ItemUpdated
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

    Protected Sub rgDestinationTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgDestinationTypes.PreRender
        If desid = "" Then
            If rgDestinationTypes.Items.Count > 0 And rgDestinationTypes.EditIndexes.Count = 0 And Not rgDestinationTypes.MasterTableView.IsItemInserted And rgDestinationTypes.SelectedIndexes.Count = 0 Then
                rgDestinationTypes.Items(0).Selected = True
                rgDestinationTypes.SelectedIndexes.Add(0)
                rgDestinationTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgDestinationTypes.MasterTableView.FindItemByKeyValue("DES_ID", Convert.ToInt32(desid)) IsNot Nothing Then
                rgDestinationTypes.MasterTableView.FindItemByKeyValue("DES_ID", Convert.ToInt32(desid)).Selected = True
            End If
        End If
        '' To show & hide filter
        If rgDestinationTypes.AllowFilteringByColumn Then
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDestinationTypes.AllowFilteringByColumn Then
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDestinationTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsDestinationTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDestinationTypes.Selecting
        If rgDestinationTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgDestinationTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsDestinationTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDestinationTypes.Inserted, edsDestinationTypes.Updated
        If e.Exception Is Nothing Then
            desid = DirectCast(e.Entity, AdminScheduleModel.REPORT_DESTINATION_TYPES).DES_ID
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Admin_DestinationTypes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
