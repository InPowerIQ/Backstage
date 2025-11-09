'========================================================================
' Purpose : To Set up Portal System Availability
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           ------------        ----------------------
'' Anupriya           16-Dec-14              Initial 
''
'' Anupriya           21-Sep-15             Added Client Events On Key Press
''
''Malathy             07-Oct-2015           Changed AdminModel to AdminPortalModel
'' Sethu              11-Nov-2015           Implement Filter Function
'' Ramsekar.K         28-Jun-2016           Revisit Page  

'' Ushanandhini M     08-Nov-2016           Changed Date Filter Options   
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PortalSystemAvailability
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim PortSysKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPortalSystemAvailability.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
    End Sub

    Protected Sub rgPortalSysAvailability_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortalSysAvailability.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PortSysKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_SYS_AVL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PortSysKey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPortalSysAvailability.AllowFilteringByColumn = True
            ClearFilterExpression(rgPortalSysAvailability)
            rgPortalSysAvailability.Rebind()
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortalSysAvailability.AllowFilteringByColumn = False
            rgPortalSysAvailability.Rebind()
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPortalSysAvailability)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgPortalSysAvailability)
            rgPortalSysAvailability.AllowFilteringByColumn = False
            rgPortalSysAvailability.Rebind()
        End If
    End Sub

    Protected Sub ClearFilterExpression(ByVal filtergrid As RadGrid)
        For Each PortSysCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortSysCol Is GridTemplateColumn Then
                Dim PortSysClmn As GridTemplateColumn = TryCast(PortSysCol, GridTemplateColumn)
                PortSysClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPortalSysAvailability_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPortalSysAvailability.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPortalSysAvailability.EditIndexes.Count > 0 Or rgPortalSysAvailability.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("PortalSysEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("columnDeleteSys").Controls(0), ImageButton).Visible = False
                End If
            End If

            If Not e.Item.IsInEditMode Then
                TryCast(dataItem("columnDeleteSys").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Portal System Availability - {0}?');", TryCast(dataItem.FindControl("lblDatefrom"), Label).Text)
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Portal System Availability : " + Format(Convert.ToDateTime(DataBinder.Eval(e.Item.DataItem, "DISPLAY_TIME_FROM").ToString), "MM-dd-yyyy HH:mm:ss")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPortSysAvailShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPortSysAvailClrFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPortSysAvailShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPortSysAvailClrFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPortalSysAvailability.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rdtpdateFrom"), RadDatePicker).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPortalSysAvailability.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rdtpdateFrom"), RadDatePicker).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If Not e.Item.IsInEditMode Then
                Dim lblMessage As Label = TryCast(e.Item.FindControl("lblMessage"), Label)
                Dim lnkMessage As LinkButton = TryCast(e.Item.FindControl("lnkMessage"), LinkButton)

                lnkMessage.Attributes.Add("Message", DataBinder.Eval(e.Item.DataItem, "DISPLAY_MESSAGE"))
                Dim Message As String = DataBinder.Eval(e.Item.DataItem, "DISPLAY_MESSAGE")
                If Message IsNot Nothing Then
                    If Message.Length > 100 Then
                        lblMessage.Text = Message.Substring(0, 100)
                        lnkMessage.Visible = True
                    Else
                        lblMessage.Text = Message
                        lnkMessage.Visible = False
                    End If
                End If
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgPortalSysAvailability.MasterTableView.GetColumn("DISPLAY_TIME_FROM").CurrentFilterValue = "" Then
            rgPortalSysAvailability.MasterTableView.GetColumn("DISPLAY_TIME_FROM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPortalSysAvailability.MasterTableView.GetColumn("DISPLAY_TIME_UPTO").CurrentFilterValue = "" Then
            rgPortalSysAvailability.MasterTableView.GetColumn("DISPLAY_TIME_UPTO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPortalSysAvailability.MasterTableView.GetColumn("DISPLAY_MESSAGE").CurrentFilterValue = "" Then
            rgPortalSysAvailability.MasterTableView.GetColumn("DISPLAY_MESSAGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgPortalSysAvailability_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPortalSysAvailability.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortalSysAvailability_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPortalSysAvailability.ItemInserted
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

    Protected Sub rgPortalSysAvailability_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPortalSysAvailability.ItemUpdated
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

    Protected Sub rgPortalSysAvailability_PreRender(sender As Object, e As System.EventArgs) Handles rgPortalSysAvailability.PreRender
        If PortSysKey = "" Then
            If rgPortalSysAvailability.Items.Count > 0 And rgPortalSysAvailability.EditIndexes.Count = 0 And Not rgPortalSysAvailability.MasterTableView.IsItemInserted And rgPortalSysAvailability.SelectedIndexes.Count = 0 Then
                rgPortalSysAvailability.Items(0).Selected = True
                rgPortalSysAvailability.SelectedIndexes.Add(0)
            End If
        Else
            If rgPortalSysAvailability.MasterTableView.FindItemByKeyValue("PORT_SYS_AVL_ID", Convert.ToInt32(PortSysKey)) IsNot Nothing Then
                rgPortalSysAvailability.MasterTableView.FindItemByKeyValue("PORT_SYS_AVL_ID", Convert.ToInt32(PortSysKey)).Selected = True
            End If
        End If

        If rgPortalSysAvailability.EditIndexes.Count = 1 Or rgPortalSysAvailability.MasterTableView.IsItemInserted Then
            rgPortalSysAvailability.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPortalSysAvailability.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgPortalSysAvailability.AllowFilteringByColumn Then
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPortalSysAvailability.AllowFilteringByColumn Then
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalSysAvailability.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPortSysAvailClrFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPortalSystemAvailability_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalSystemAvailability.Inserted
        If e.Exception Is Nothing Then
            PortSysKey = DirectCast(e.Entity, AdminPortalModel.PORTAL_SYSTEM_AVAILABILITY).PORT_SYS_AVL_ID
        End If
    End Sub

    Protected Sub edsPortalSystemAvailability_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortalSystemAvailability.Selecting
        If rgPortalSysAvailability.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortalSysAvailability, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPortalSystemAvailability_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalSystemAvailability.Updated
        If e.Exception Is Nothing Then
            PortSysKey = DirectCast(e.Entity, AdminPortalModel.PORTAL_SYSTEM_AVAILABILITY).PORT_SYS_AVL_ID
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
