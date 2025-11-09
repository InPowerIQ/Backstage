'' Purpose : To add Admin/Holiday List

''      Who                 When               What  
''   ----------         -----------          -------
''  Umamaheshwari       07-05-2015           Initial
''  Sethupathi          07-oct-2015          AdminFlexModel
''
''  Jaiyanthi           03-Jun-2016          Revisit
''
''====================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Payroll_HolidayList
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim HLkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsHolidayList.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
    End Sub

    Protected Sub rgHolidayList_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHolidayList.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then ' While add and cancel datakeyvalue not find. To avoid it.
                HLkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HOL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            HLkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgHolidayList.ClientSettings.Selecting.AllowRowSelect = False
            rgHolidayList.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgHolidayList.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgHolidayList.AllowFilteringByColumn = False
            ClearFilterExpression(rgHolidayList)
            rgHolidayList.MasterTableView.ClearSelectedItems()
        End If


        If e.CommandName = "ShowFilter" Then
            rgHolidayList.AllowFilteringByColumn = True
            ClearFilterExpression(rgHolidayList)
            rgHolidayList.Rebind()
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgHolidayList.AllowFilteringByColumn = False
            rgHolidayList.Rebind()
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgHolidayList)
        End If

    End Sub

    Protected Sub rgHolidayList_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgHolidayList.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgHolidayList.EditIndexes.Count > 0 Or rgHolidayList.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditHolidayList").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteHolidayList").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Holiday: " + DataBinder.Eval(e.Item.DataItem, "HOL_DATE", "{0:MM-dd-yyyy}").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgHolidayList.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rdpHolDate As RadDatePicker = TryCast(edititem("HOL_DATE").FindControl("rdpHolDate"), RadDatePicker)
                    rdpHolDate.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgHolidayList.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rdpHolDate As RadDatePicker = TryCast(edititem("HOL_DATE").FindControl("rdpHolDate"), RadDatePicker)
                    rdpHolDate.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgHolidayList.MasterTableView.GetColumn("HOL_DATE").CurrentFilterValue = "" Then
            rgHolidayList.MasterTableView.GetColumn("HOL_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgHolidayList.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgHolidayList.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsHolidayList_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHolidayList.Inserted
        If e.Exception Is Nothing Then
            HLkey = DirectCast(e.Entity, AdminFlexModel.HOLIDAYS).HOL_ID
        End If
    End Sub

    Protected Sub edsHolidayList_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsHolidayList.Inserting

        If e.Exception Is Nothing Then
            TryCast(e.Entity, AdminFlexModel.HOLIDAYS).DESCRIPTION = TryCast(e.Entity, AdminFlexModel.HOLIDAYS).DESCRIPTION.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsHolidayList_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsHolidayList.Selecting
        If rgHolidayList.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgHolidayList, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsHolidayList_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsHolidayList.Updated
        If e.Exception Is Nothing Then
            HLkey = DirectCast(e.Entity, AdminFlexModel.HOLIDAYS).HOL_ID
        End If
    End Sub

    Protected Sub edsHolidayList_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsHolidayList.Updating
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AdminFlexModel.HOLIDAYS).DESCRIPTION = TryCast(e.Entity, AdminFlexModel.HOLIDAYS).DESCRIPTION.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgHolidayList_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgHolidayList.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgHolidayList_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgHolidayList.ItemInserted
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

    Protected Sub rgHolidayList_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgHolidayList.ItemUpdated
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


    Protected Sub rgHolidayList_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHolidayList.PreRender
        If HLkey = "" Then
            If rgHolidayList.Items.Count > 0 And rgHolidayList.EditIndexes.Count = 0 And Not rgHolidayList.MasterTableView.IsItemInserted And rgHolidayList.SelectedIndexes.Count = 0 Then
                rgHolidayList.Items(0).Selected = True
                rgHolidayList.SelectedIndexes.Add(0)
                rgHolidayList.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgHolidayList.MasterTableView.FindItemByKeyValue("HOL_ID", Convert.ToInt32(HLkey)) IsNot Nothing Then
                rgHolidayList.MasterTableView.FindItemByKeyValue("HOL_ID", Convert.ToInt32(HLkey)).Selected = True
            End If
        End If
        If rgHolidayList.AllowFilteringByColumn Then
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgHolidayList.AllowFilteringByColumn Then
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgHolidayList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
