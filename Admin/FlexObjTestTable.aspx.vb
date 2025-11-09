''================================================================================================================================
' Purpose : To add Flex Objective Test Table

' Who             When           What
''--------        -------        -------
''Siddharth       17-Nov-14      Intial
''Sethupathi       07-Oct-15      AdminFlexModel
''Vijayalakshmi    02-Nov-2015    FilterCase sensitive added in eds selecting and showfilter width changes  
''Sabintaj J       08-JUL-2019    Added Style Sheet
''================================================================================================================================
' Grid used
' 1. rgFlxObjHdrs - EntityDataSource - edsFlxObjHdrs
' 2. rgFlexObjDetail - EntityDataSource - edsFlexOblDetails

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_FlexObjTestTable
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim FlexCode As String = ""
    Dim l_FlexHdrs As String
    Dim l_FlexObj As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsFlexOblDetails.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
        edsFlxObjHdrs.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
        hfAllowEdit.Value = ""
    End Sub

    Protected Sub rgFlxObjHdrs_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFlxObjHdrs.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgFlxObjHdrs.ClientSettings.Selecting.AllowRowSelect = False
            rgFlxObjHdrs.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgFlxObjHdrs.ClientSettings.Selecting.AllowRowSelect = True
            rgFlxObjHdrs.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgFlxObjHdrs.AllowFilteringByColumn = True
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFlxObjHdrs.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFlxObjHdrs.AllowFilteringByColumn = False
            FlxClearFilter(rgFlxObjHdrs)
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).CommandName = "ShowFilter"
            rgFlxObjHdrs.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            FlxClearFilter(rgFlxObjHdrs)
            rgFlxObjHdrs.Rebind()
            rgFlxObjHdrs.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgFlxObjHdrs.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            rgFlexObjDetail.MasterTableView.IsItemInserted = False
            If rgFlexObjDetail.EditItems.Count > 0 Then
                rgFlexObjDetail.EditItems(0).Edit = False
            End If
            rgFlexObjDetail.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgFlxObjHdrs.MasterTableView.ClearSelectedItems()
            rgFlexObjDetail.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_FlexHdrs = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FLX_OBJ_HDR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_FlexHdrs = ""
        End If
    End Sub

    Protected Sub rgFlxObjHdrs_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgFlxObjHdrs.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgFlxObjHdrs.EditIndexes.Count > 0 Or rgFlxObjHdrs.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("FlxObjEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("FlxObjDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkFlxCmdItmTxt"), LinkButton).Text = "Edit Flex Objective Test Object : " + DataBinder.Eval(e.Item.DataItem, "FLX_OBJ_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkFlxCmdItmTxt"), LinkButton)
                DirectCast(cmditem.FindControl("lnkFlxFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If




        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFlxObjHdrs.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("FLX_OBJ_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFlxObjHdrs.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("FLX_OBJ_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsFlxObjHdrs_CUDFuntion(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_FlexCode = TryCast(e.Entity, AdminFlexModel.FLEX_IRS_OBJ_TBL_HDRS)
        If l_FlexCode IsNot Nothing Then
            l_FlexCode.FLX_OBJ_CODE = l_FlexCode.FLX_OBJ_CODE.Trim
        End If
    End Sub

    Protected Sub rgFlxObjHdrs_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFlxObjHdrs.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFlxObjHdrs_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFlxObjHdrs.ItemInserted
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

    Protected Sub rgFlxObjHdrs_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFlxObjHdrs.ItemUpdated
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

    Protected Sub rgFlexObjDetail_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFlexObjDetail.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgFlexObjDetail.AllowFilteringByColumn = True
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFlexObjDetail.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFlexObjDetail.AllowFilteringByColumn = False
            ClearFilter(rgFlexObjDetail)
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).CommandName = "ShowFilter"
            rgFlexObjDetail.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgFlexObjDetail)
            rgFlexObjDetail.Rebind()
            rgFlexObjDetail.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgFlexObjDetail.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfAllowEdit.Value = "Yes"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_FlexObj = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FLX_OBJ_DET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_FlexObj = ""
        End If
    End Sub

    Protected Sub rgFlxObjHdrs_PreRender(sender As Object, e As System.EventArgs) Handles rgFlxObjHdrs.PreRender
        If rgFlxObjHdrs.AllowFilteringByColumn Then
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFlxObjHdrs.AllowFilteringByColumn Then
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlxObjHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxClearFilter"), LinkButton).Visible = False
        End If

        If l_FlexHdrs = "" Then
            If rgFlxObjHdrs.MasterTableView.Items.Count <> 0 And rgFlxObjHdrs.SelectedIndexes.Count = 0 And rgFlxObjHdrs.EditIndexes.Count = 0 And Not rgFlxObjHdrs.MasterTableView.IsItemInserted Then
                rgFlxObjHdrs.SelectedIndexes.Add(0)
                rgFlxObjHdrs.MasterTableView.Items(0).Selected = True
                rgFlxObjHdrs.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgFlxObjHdrs.MasterTableView.FindItemByKeyValue("FLX_OBJ_HDR_ID", Convert.ToInt32(l_FlexHdrs)) IsNot Nothing Then
                rgFlxObjHdrs.MasterTableView.FindItemByKeyValue("FLX_OBJ_HDR_ID", Convert.ToInt32(l_FlexHdrs)).Selected = True
            End If
        End If
    End Sub

    Protected Sub FlxClearFilter(filtergrid As RadGrid)
        For Each FlxCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FlxCol Is GridTemplateColumn Then
                Dim FlxClumn As GridTemplateColumn = TryCast(FlxCol, GridTemplateColumn)
                FlxClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgFlexObjDetail_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgFlexObjDetail.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgFlexObjDetail.EditIndexes.Count > 0 Or rgFlexObjDetail.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("FlexObjHdrEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("FlexObjHdrDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkFlxHdrCmdItmTxt"), LinkButton).Text = "Edit Flex Objective Test Header : " + DataBinder.Eval(e.Item.DataItem, "RANGE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxHdrFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxHdrClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkFlxHdrCmdItmTxt"), LinkButton)
                DirectCast(cmditem.FindControl("lnkFlxHdrFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkFlxHdrClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFlexObjDetail.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("RANGE").FindControl("rntbRange"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFlexObjDetail.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("RANGE").FindControl("rntbRange"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgFlexObjDetail_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFlexObjDetail.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFlexObjDetail_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFlexObjDetail.ItemInserted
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

    Protected Sub rgFlexObjDetail_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFlexObjDetail.ItemUpdated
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

    Protected Sub ClearFilter(filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsFlexOblDetails_Inserted1(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexOblDetails.Inserted
        If e.Exception Is Nothing Then
            l_FlexObj = TryCast(e.Entity, AdminFlexModel.FLEX_IRS_OBJ_TBL_DETAILS).FLX_OBJ_DET_ID
        End If
    End Sub

    Protected Sub edsFlexOblDetails_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexOblDetails.Updated
        If e.Exception Is Nothing Then
            l_FlexObj = TryCast(e.Entity, AdminFlexModel.FLEX_IRS_OBJ_TBL_DETAILS).FLX_OBJ_DET_ID
        End If
    End Sub

    Protected Sub edsFlexOblDetails_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFlexOblDetails.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        '' Filter Case sensitive changes
        If rgFlexObjDetail.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFlexObjDetail, e.DataSource.Where).ToUpper
        End If

        e.DataSource.Where += " it.FLX_OBJ_HDR_ID= " & If(rgFlxObjHdrs.SelectedValue Is Nothing, "0", rgFlxObjHdrs.SelectedValue)
    End Sub

    Protected Sub rgFlexObjDetail_PreRender(sender As Object, e As System.EventArgs) Handles rgFlexObjDetail.PreRender
        If rgFlexObjDetail.AllowFilteringByColumn Then
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFlexObjDetail.AllowFilteringByColumn Then
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlexObjDetail.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxHdrClearFilter"), LinkButton).Visible = False
        End If

        If l_FlexObj = "" Then
            If rgFlexObjDetail.MasterTableView.Items.Count <> 0 And rgFlexObjDetail.MasterTableView.IsItemInserted <> True Then
                If rgFlexObjDetail.SelectedIndexes.Count = 0 And rgFlexObjDetail.EditIndexes.Count = 0 Then
                    rgFlexObjDetail.SelectedIndexes.Add(0)
                    rgFlexObjDetail.MasterTableView.Items(0).Selected = True
                    rgFlexObjDetail.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgFlexObjDetail.MasterTableView.FindItemByKeyValue("FLX_OBJ_DET_ID", Convert.ToInt32(l_FlexObj)) IsNot Nothing Then
                rgFlexObjDetail.MasterTableView.FindItemByKeyValue("FLX_OBJ_DET_ID", Convert.ToInt32(l_FlexObj)).Selected = True
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgFlxObjHdrs.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgFlxObjHdrs.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgFlexObjDetail.Columns(1).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgFlexObjDetail.Columns(2).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgFlexObjDetail.Columns(3).CurrentFilterFunction = GridKnownFunction.EqualTo
    End Sub

    Protected Sub edsFlxObjHdrs_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlxObjHdrs.Inserted
        If e.Exception Is Nothing Then
            l_FlexHdrs = TryCast(e.Entity, AdminFlexModel.FLEX_IRS_OBJ_TBL_HDRS).FLX_OBJ_HDR_ID
        End If
    End Sub

    Protected Sub edsFlxObjHdrs_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFlxObjHdrs.Selecting
        '' Filter Case sensitive changes
        If rgFlxObjHdrs.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFlxObjHdrs, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsFlxObjHdrs_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlxObjHdrs.Updated
        If e.Exception Is Nothing Then
            l_FlexHdrs = TryCast(e.Entity, AdminFlexModel.FLEX_IRS_OBJ_TBL_HDRS).FLX_OBJ_HDR_ID
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
