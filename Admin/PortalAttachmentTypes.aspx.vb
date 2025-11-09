''===============================================================================================================================
''Purpose :  To add Portal Attachment Type

'    Who              When            What
''--------            -------         ------
'' Vigneshwari       17-Jul-2015       Initial
''
'' Malathy            07-Oct-2015       Changed AdminModel to AdminPortalModel

'' SETHU              11-nOV-2015       Initiated Filter Function
''
'' Malathy            05-Jul-2016       Revisit
''
'' Sabintaj J         28-Feb-2020       Added a new column (CALLING_TYPE) for payroll reports.
'' , Divyaeswari R
''===============================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PortalAttachmentTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim PortalKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPortalAttachTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
    End Sub

    Protected Sub rgPortalAttachTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortalAttachTypes.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            rgPortalAttachTypes.ClientSettings.Selecting.AllowRowSelect = True
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                PortalKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_ATT_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PortalKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgPortalAttachTypes.AllowFilteringByColumn = False
            AdmnNwsClrFiltr(rgPortalAttachTypes)
            rgPortalAttachTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPortalAttachTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPortalAttachTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkEditQueuedFlag As CheckBox = DirectCast(e.Item.FindControl("chkEditQueuedFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                edsPortalAttachTypes.InsertParameters("QUEUED_FLAG").DefaultValue = IIf(chkEditQueuedFlag.Checked, "Y", "N")
            ElseIf e.CommandName = "Update" Then
                edsPortalAttachTypes.UpdateParameters("QUEUED_FLAG").DefaultValue = IIf(chkEditQueuedFlag.Checked, "Y", "N")
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgPortalAttachTypes.AllowFilteringByColumn = True
            TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgPortalAttachTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortalAttachTypes.AllowFilteringByColumn = False
            AdmnNwsClrFiltr(rgPortalAttachTypes)
            TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgPortalAttachTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AdmnNwsClrFiltr(rgPortalAttachTypes)
            rgPortalAttachTypes.Rebind()
            rgPortalAttachTypes.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub AdmnNwsClrFiltr(ByVal filtergrid As RadGrid)
        For Each AdmNwsCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AdmNwsCol Is GridTemplateColumn Then
                Dim AdmNwsClumn As GridTemplateColumn = TryCast(AdmNwsCol, GridTemplateColumn)
                AdmNwsClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPortalAttachTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPortalAttachTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit Portal Attachment Type : " + DataBinder.Eval(e.Item.DataItem, "PORT_ATT_TYP_CODE").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPortalAttachShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPortalAttachClrFiltr"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkPortalAttachShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPortalAttachClrFiltr"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide Edit and Delete button while editing
            If rgPortalAttachTypes.EditIndexes.Count > 0 Or rgPortalAttachTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("PortalAttachmentEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("PortalAttachmentDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPortalAttachTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("DISPLAY_ORDER").FindControl("rntbDispOrder"), RadNumericTextBox).Text = "0"
                    TryCast(edititem("PORT_ATT_TYP_CODE").FindControl("rtbAttTypeCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPortalAttachTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("PORT_ATT_TYP_CODE").FindControl("rtbAttTypeCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgPortalAttachTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPortalAttachTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortalAttachTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPortalAttachTypes.ItemInserted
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

    Protected Sub rgPortalAttachTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPortalAttachTypes.ItemUpdated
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPortalAttachTypes.MasterTableView.GetColumn("PORT_ATT_TYP_CODE").CurrentFilterValue = "" Then
            rgPortalAttachTypes.MasterTableView.GetColumn("PORT_ATT_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPortalAttachTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPortalAttachTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPortalAttachTypes.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgPortalAttachTypes.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPortalAttachTypes.MasterTableView.GetColumn("MODULE_NAME").CurrentFilterValue = "" Then
            rgPortalAttachTypes.MasterTableView.GetColumn("MODULE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPortalAttachTypes.MasterTableView.GetColumn("CALLING_TYPE").CurrentFilterValue = "" Then
            rgPortalAttachTypes.MasterTableView.GetColumn("CALLING_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsPortalAttachTypes_Deleting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPortalAttachTypes.Deleting
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsPortalAttachTypes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPortalAttachTypes.Inserting, edsPortalAttachTypes.Updating
        Dim l_PortalAttachment As AdminPortalModel.PORTAL_ATTACHMENT_TYPES = TryCast(e.Entity, AdminPortalModel.PORTAL_ATTACHMENT_TYPES)
        If l_PortalAttachment IsNot Nothing Then
            If l_PortalAttachment.MODULE_NAME <> Nothing Then
                l_PortalAttachment.MODULE_NAME = l_PortalAttachment.MODULE_NAME.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsPortalAttachTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalAttachTypes.Inserted, edsPortalAttachTypes.Updated
        If e.Exception Is Nothing Then
            PortalKey = DirectCast(e.Entity, AdminPortalModel.PORTAL_ATTACHMENT_TYPES).PORT_ATT_TYP_ID
        End If
    End Sub

    Protected Sub rgPortalAttachTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgPortalAttachTypes.PreRender
        If PortalKey = "" Then
            If rgPortalAttachTypes.Items.Count > 0 And rgPortalAttachTypes.EditIndexes.Count = 0 And Not rgPortalAttachTypes.MasterTableView.IsItemInserted And rgPortalAttachTypes.SelectedIndexes.Count = 0 Then
                rgPortalAttachTypes.Items(0).Selected = True
                rgPortalAttachTypes.SelectedIndexes.Add(0)
            End If
        Else
            If rgPortalAttachTypes.MasterTableView.FindItemByKeyValue("PORT_ATT_TYP_ID", Convert.ToDecimal(PortalKey)) IsNot Nothing Then
                rgPortalAttachTypes.MasterTableView.FindItemByKeyValue("PORT_ATT_TYP_ID", Convert.ToDecimal(PortalKey)).Selected = True
            End If
        End If


        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPortalAttachTypes.AllowFilteringByColumn Then
                TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).Text = "Hide Filter"
                TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPortalAttachTypes.AllowFilteringByColumn Then
                TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachShwFiltr"), LinkButton).Text = "Show Filter"
                TryCast(rgPortalAttachTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortalAttachClrFiltr"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsPortalAttachTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortalAttachTypes.Selecting
        If rgPortalAttachTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortalAttachTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
