''================================================================================================================================
' Purpose : To add Portal Dynamic Query 

' Who             When           What
''--------        -------        -------
''Siddharth      13-Aug-14      Intial
'' Sethu         03-Nov-2015    FilterFunction 
'' Sethu         17-Nov-2015      To Clear the filter while inserting the record. & Change the Model
'' Sethu         17-Nov-2015      Portal Header implement On_Comment
'' Palani        05-Jul-2016    Revisit
''================================================================================================================================
' Grid used
' 1. rgPortHdrs - EntityDataSource - edsPortHdrs
' 2. rgPortDetails - EntityDataSource - edsPortDetails
' 

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_PortalDynamicQuery
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Port_Hdr As String
    Dim l_Port_Det As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPortHdrs.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        edsPortDetails.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")

    End Sub

    Protected Sub rgPortHdrs_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortHdrs.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgPortHdrs.AllowFilteringByColumn = True
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPortHdrs.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortHdrs.AllowFilteringByColumn = False
            PortalClearFilter(rgPortHdrs)
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).CommandName = "ShowFilter"
            rgPortHdrs.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PortalClearFilter(rgPortHdrs)
            rgPortHdrs.Rebind()
            rgPortHdrs.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgPortHdrs.AllowFilteringByColumn = False
            PortalClearFilter(rgPortHdrs)
            rgPortHdrs.MasterTableView.ClearSelectedItems()
            rgPortHdrs.Rebind()

        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Port_Hdr = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_QRY_HDR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Port_Hdr = ""
        End If

        If e.CommandName = "RowClick" Then
            rgPortDetails.MasterTableView.IsItemInserted = False
            If rgPortDetails.EditItems.Count > 0 Then
                rgPortDetails.EditItems(0).Edit = False
            End If
            rgPortDetails.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgPortHdrs.MasterTableView.ClearSelectedItems()
            rgPortDetails.Rebind()
        End If
        ''For row click while inserting  
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPortHdrs.ClientSettings.Selecting.AllowRowSelect = False
            rgPortHdrs.ClientSettings.EnablePostBackOnRowClick = False
          
        Else
            rgPortHdrs.ClientSettings.Selecting.AllowRowSelect = True
            rgPortHdrs.ClientSettings.EnablePostBackOnRowClick = True
        End If

    End Sub

    Protected Sub rgPortHdrs_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPortHdrs.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPortHdrs.EditIndexes.Count > 0 Or rgPortHdrs.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PortHdrEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeletePortHdrcolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkPortCmdItmTxt As LinkButton = DirectCast(cmditem.FindControl("lnkPortCmdItmTxt"), LinkButton)
                lnkPortCmdItmTxt.Text = "Edit Portal Header : " + DataBinder.Eval(e.Item.DataItem, "QRY_SECTION_TITLE").ToString
                lnkPortCmdItmTxt.OnClientClick = "return false"
                lnkPortCmdItmTxt.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPortFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPortClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkPortCmdItmTxt As LinkButton = DirectCast(cmditem.FindControl("lnkPortCmdItmTxt"), LinkButton)
                lnkPortCmdItmTxt.OnClientClick = "return false"
                lnkPortCmdItmTxt.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkPortFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPortClearFilter"), LinkButton).Visible = False
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPortHdrs.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("QRY_SECTION_TITLE").FindControl("rtbTitle"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPortHdrs.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("QRY_SECTION_TITLE").FindControl("rtbTitle"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPortHdrs_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPortHdrs.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortHdrs_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPortHdrs.ItemInserted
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

    Protected Sub rgPortHdrs_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPortHdrs.ItemUpdated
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

    Protected Sub edsPortHdrs_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortHdrs.Inserted
        If e.Exception Is Nothing Then
            l_Port_Hdr = TryCast(e.Entity, AdminPortalModel.PORTAL_QRY_HDRS).PORT_QRY_HDR_ID
        End If
    End Sub

    Protected Sub edsPortHdrs_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortHdrs.Selecting
        If rgPortHdrs.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortHdrs, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPortHdrs_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortHdrs.Updated
        If e.Exception Is Nothing Then
            l_Port_Hdr = TryCast(e.Entity, AdminPortalModel.PORTAL_QRY_HDRS).PORT_QRY_HDR_ID
        End If
    End Sub

    Protected Sub rgPortHdrs_PreRender(sender As Object, e As System.EventArgs) Handles rgPortHdrs.PreRender
        If rgPortHdrs.AllowFilteringByColumn Then
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPortHdrs.AllowFilteringByColumn Then
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPortHdrs.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortClearFilter"), LinkButton).Visible = False
        End If

        If l_Port_Hdr = "" Then
            If rgPortHdrs.MasterTableView.Items.Count <> 0 And rgPortHdrs.SelectedIndexes.Count = 0 And rgPortHdrs.EditIndexes.Count = 0 And Not rgPortHdrs.MasterTableView.IsItemInserted Then
                rgPortHdrs.SelectedIndexes.Add(0)
                rgPortHdrs.MasterTableView.Items(0).Selected = True
                rgPortHdrs.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPortHdrs.MasterTableView.FindItemByKeyValue("PORT_QRY_HDR_ID", Convert.ToInt32(l_Port_Hdr)) IsNot Nothing Then
                rgPortHdrs.MasterTableView.FindItemByKeyValue("PORT_QRY_HDR_ID", Convert.ToInt32(l_Port_Hdr)).Selected = True
                rgPortHdrs.MasterTableView.FindItemByKeyValue("PORT_QRY_HDR_ID", Convert.ToInt32(l_Port_Hdr)).FireCommandEvent("RowClick", "")
            End If
        End If

       

        If rgPortHdrs.EditItems.Count <> 0 Then
            rgPortHdrs.SelectedIndexes.Add(rgPortHdrs.EditItems.Item(0).ItemIndex)
            rgPortHdrs.MasterTableView.Items(rgPortHdrs.EditItems.Item(0).ItemIndex).Selected = True
            rgPortHdrs.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgPortHdrs.MasterTableView.IsItemInserted Or rgPortHdrs.EditIndexes.Count = 1 Then
            rgPortHdrs.ClientSettings.Selecting.AllowRowSelect = False
            rgPortHdrs.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPortHdrs.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub PortalClearFilter(filtergrid As RadGrid)
        For Each PortalCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortalCol Is GridTemplateColumn Then
                Dim PortalClumn As GridTemplateColumn = TryCast(PortalCol, GridTemplateColumn)
                PortalClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPortDetails_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortDetails.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgPortDetails.AllowFilteringByColumn = True
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPortDetails.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortDetails.AllowFilteringByColumn = False
            PortalClearFilter(rgPortDetails)
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).CommandName = "ShowFilter"
            rgPortDetails.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PortalClearFilter(rgPortDetails)
            rgPortDetails.Rebind()
            rgPortDetails.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPortDetails.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPortDetails.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Delete" Then
            If e.Item.ItemIndex <> -1 Then
                l_Port_Det = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_QRY_DET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Port_Det = ""
        End If
    End Sub

    Protected Sub rgPortDetails_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPortDetails.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPortDetails.EditIndexes.Count > 0 Or rgPortDetails.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PortDetEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("PortDetDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkPortDetCmdItmTxt As LinkButton = DirectCast(cmditem.FindControl("lnkPortDetCmdItmTxt"), LinkButton)
                lnkPortDetCmdItmTxt.Text = "Edit Portal Detail : " + DataBinder.Eval(e.Item.DataItem, "COLUMN_NAME").ToString
                lnkPortDetCmdItmTxt.OnClientClick = "return false"
                lnkPortDetCmdItmTxt.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPortDetFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPortDetClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkPortDetCmdItmTxt As LinkButton = DirectCast(cmditem.FindControl("lnkPortDetCmdItmTxt"), LinkButton)
                lnkPortDetCmdItmTxt.OnClientClick = "return false"
                lnkPortDetCmdItmTxt.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkPortDetFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkPortDetClearFilter"), LinkButton).Visible = False
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPortDetails.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("COLUMN_NAME").FindControl("rtbColName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPortDetails.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("COLUMN_NAME").FindControl("rtbColName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPortDetails_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPortDetails.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortDetails_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPortDetails.ItemInserted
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

    Protected Sub rgPortDetails_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPortDetails.ItemUpdated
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

    Protected Sub rgPortDetails_PreRender(sender As Object, e As System.EventArgs) Handles rgPortDetails.PreRender
        If rgPortDetails.AllowFilteringByColumn Then
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPortDetails.AllowFilteringByColumn Then
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPortDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortDetClearFilter"), LinkButton).Visible = False
        End If

        If l_Port_Det = "" Then
            If rgPortDetails.MasterTableView.Items.Count <> 0 And rgPortDetails.MasterTableView.IsItemInserted <> True Then
                If rgPortDetails.SelectedIndexes.Count = 0 And rgPortDetails.EditIndexes.Count = 0 Then
                    rgPortDetails.SelectedIndexes.Add(0)
                    rgPortDetails.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgPortDetails.MasterTableView.FindItemByKeyValue("PORT_QRY_DET_ID", Convert.ToInt32(l_Port_Det)) IsNot Nothing Then
                rgPortDetails.MasterTableView.FindItemByKeyValue("PORT_QRY_DET_ID", Convert.ToInt32(l_Port_Det)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsPortDetails_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortDetails.Inserted
        If e.Exception Is Nothing Then
            l_Port_Det = TryCast(e.Entity, AdminPortalModel.PORTAL_QRY_DETAILS).PORT_QRY_DET_ID
        End If
    End Sub

    Protected Sub edsPortDetails_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortDetails.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPortDetails.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortDetails, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.PORT_QRY_HDR_ID= " & If(rgPortHdrs.SelectedValue Is Nothing, "0", rgPortHdrs.SelectedValue)

    End Sub

    Protected Sub edsPortDetails_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortDetails.Updated
        If e.Exception Is Nothing Then
            l_Port_Det = TryCast(e.Entity, AdminPortalModel.PORTAL_QRY_DETAILS).PORT_QRY_DET_ID
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgPortHdrs.MasterTableView.GetColumn("QRY_SECTION_TITLE").CurrentFilterValue = "" Then
            rgPortHdrs.MasterTableView.GetColumn("QRY_SECTION_TITLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPortHdrs.MasterTableView.GetColumn("SOURCE_NAME").CurrentFilterValue = "" Then
            rgPortHdrs.MasterTableView.GetColumn("SOURCE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPortDetails.MasterTableView.GetColumn("COLUMN_NAME").CurrentFilterValue = "" Then
            rgPortDetails.MasterTableView.GetColumn("COLUMN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPortDetails.MasterTableView.GetColumn("DISPLAY_NAME").CurrentFilterValue = "" Then
            rgPortDetails.MasterTableView.GetColumn("DISPLAY_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPortDetails.MasterTableView.GetColumn("DATA_TYPE").CurrentFilterValue = "" Then
            rgPortDetails.MasterTableView.GetColumn("DATA_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPortDetails.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgPortDetails.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
