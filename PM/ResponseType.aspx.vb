'=====================================================================================
'' Purpose : Call Response type

''   Who                    When                What  
'' ----------            -----------           -------
'' ManiMaran                                   Initial
'' Saravanan Thangaraj   02-Oct-2015           Changed the Entity Model 'PMModel' as  'PMAdminModel'
''
'' Jeyashree             09-Oct-2015           Added Page_Unload Event  
''
''
'' Jaiyanthi             02-Nov-2015            Filter Set to Not Case Sensitive,set Show Filte-Hide Filter.
''
'' Jaiyanthi            13-Nov-2015             While filtering if we click add means, Hide the filter
''
'' Vijaya Vaishnavi.J.M  13-Sep-2016            Add StyleSheet
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class PM_ResponseType
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ResTypId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsResType.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
    End Sub

    Protected Sub rgResType_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgResType.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ResTypId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RES_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ResTypId = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgResType.ClientSettings.Selecting.AllowRowSelect = False
            rgResType.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgResType.ClientSettings.Selecting.AllowRowSelect = True
        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgResType.AllowFilteringByColumn = True
            ClearFilterExpression(rgResType)
            rgResType.Rebind()
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgResType.AllowFilteringByColumn = False
            rgResType.Rebind()
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgResType)
        End If
        If e.CommandName = "InitInsert" Then
            rgResType.AllowFilteringByColumn = False
            ClearFilterExpression(rgResType)
            rgResType.MasterTableView.ClearSelectedItems()

        End If


    End Sub

    Protected Sub rgResType_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgResType.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgResType.EditIndexes.Count > 0 Or rgResType.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommand").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteCommand").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkResponseType"), LinkButton).Text = "Edit Fee Caption:" + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkResponseType"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkResponseType"), LinkButton).Style.Add("Cursor", "default")
            End If
            If e.Item.OwnerTableView.IsItemInserted Then '' Insert
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkResponseType"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkResponseType"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgResType.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbResTypCode As RadTextBox = TryCast(edititem("RES_TYP_CODE").FindControl("rtbResTypCode"), RadTextBox)
                rtbResTypCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgResType.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbResTypCode As RadTextBox = TryCast(edititem("RES_TYP_CODE").FindControl("rtbResTypCode"), RadTextBox)
                rtbResTypCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgResType_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgResType.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
    End Sub

    Protected Sub rgResType_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgResType.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
    End Sub

    Protected Sub rgResType_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgResType.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
    End Sub

    Protected Sub rgResType_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgResType.PreRender
        If ResTypId = "" Then
            If rgResType.Items.Count > 0 And rgResType.EditIndexes.Count = 0 And Not rgResType.MasterTableView.IsItemInserted And rgResType.SelectedIndexes.Count = 0 Then
                rgResType.Items(0).Selected = True
                rgResType.SelectedIndexes.Add(0)
                rgResType.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgResType.MasterTableView.FindItemByKeyValue("RES_TYP_ID", Convert.ToInt32(ResTypId)) IsNot Nothing Then
                rgResType.MasterTableView.FindItemByKeyValue("RES_TYP_ID", Convert.ToInt32(ResTypId)).Selected = True
            End If
        End If

        If rgResType.AllowFilteringByColumn Then
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgResType.AllowFilteringByColumn Then
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgResType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgResType.MasterTableView.GetColumn("RES_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgResType.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsResType_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsResType.Selecting
        If rgResType.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgResType, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsResType_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsResType.Inserted, edsResType.Updated
        If e.Exception Is Nothing Then
            ResTypId = DirectCast(e.Entity, PMAdmin.RESPONSE_TYPES).RES_TYP_ID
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
