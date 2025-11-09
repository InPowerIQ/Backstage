''========================================================================
' Purpose : To enter the Time Zones
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Saranya.R                            Initial 
'' UmaMaheswari
'' Anandhi               06-Oct-2015     Changed Model Name to increase Performance
''   
'' Jaiyanthi             03-Jun-2016     Revisit
''
''=======================================================================
''Entity Used
'' AdminPayrollModel   - EntityModel Name
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Admin_Time_Zones
    Inherits System.Web.UI.Page
    Dim TZkey As String
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsTimeZones.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollModel")
        TZkey = ""
    End Sub
    Protected Sub rgTimeZones_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTimeZones.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                TZkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("WRK_TIME_ZONE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            TZkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTimeZones.ClientSettings.Selecting.AllowRowSelect = False
            rgTimeZones.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTimeZones.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgTimeZones.AllowFilteringByColumn = False
            ClearFilterExpression(rgTimeZones)
            rgTimeZones.MasterTableView.ClearSelectedItems()
        End If


        If e.CommandName = "ShowFilter" Then
            rgTimeZones.AllowFilteringByColumn = True
            ClearFilterExpression(rgTimeZones)
            rgTimeZones.Rebind()
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgTimeZones.AllowFilteringByColumn = False
            rgTimeZones.Rebind()
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTimeZones)
        End If
    End Sub



    Protected Sub rgTimeZones_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTimeZones.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgTimeZones.EditIndexes.Count > 0 Or rgTimeZones.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("TimeZonesEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("TimeZonesDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then '' Edit
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit - Wrk Time Zone Code : " + DataBinder.Eval(e.Item.DataItem, "WRK_TIME_ZONE_CODE").ToString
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
            If e.Item.OwnerTableView.IsItemInserted Then '' Insert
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
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTimeZones.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTitle As RadTextBox = TryCast(edititem("WRK_TIME_ZONE_CODE").FindControl("rtbWrkTimeZone"), RadTextBox)
                    rtbTitle.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If


            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTimeZones.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbCode As RadTextBox = TryCast(edititem("WRK_TIME_ZONE_CODE").FindControl("rtbWrkTimeZone"), RadTextBox)
                    rtbCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If

    End Sub

    Protected Sub rgTimeZones_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTimeZones.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub



    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgTimeZones.MasterTableView.GetColumn("WRK_TIME_ZONE_CODE").CurrentFilterValue = "" Then
            rgTimeZones.MasterTableView.GetColumn("WRK_TIME_ZONE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeZones.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgTimeZones.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTimeZones.MasterTableView.GetColumn("DB_RELATIVE_HOURS").CurrentFilterValue = "" Then
            rgTimeZones.MasterTableView.GetColumn("DB_RELATIVE_HOURS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub edsTimeZones_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTimeZones.Inserted
        If e.Exception Is Nothing Then
            TZkey = DirectCast(e.Entity, AdminPayrollModel.WORKSITE_TIMEZONES).WRK_TIME_ZONE_ID
        End If
    End Sub


    Protected Sub EdsTimeZones_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EdsTimeZones.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AdminPayrollModel.WORKSITE_TIMEZONES).WRK_TIME_ZONE_CODE = TryCast(e.Entity, AdminPayrollModel.WORKSITE_TIMEZONES).WRK_TIME_ZONE_CODE.ToUpper
        End If
    End Sub

    Protected Sub edsTimeZones_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTimeZones.Selecting
        If rgTimeZones.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgTimeZones, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTimeZones_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTimeZones.Updated
        If e.Exception Is Nothing Then
            TZkey = DirectCast(e.Entity, AdminPayrollModel.WORKSITE_TIMEZONES).WRK_TIME_ZONE_ID
        End If
    End Sub


    Protected Sub EdsTimeZones_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EdsTimeZones.Updating
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AdminPayrollModel.WORKSITE_TIMEZONES).WRK_TIME_ZONE_CODE = TryCast(e.Entity, AdminPayrollModel.WORKSITE_TIMEZONES).WRK_TIME_ZONE_CODE.ToUpper
        End If
    End Sub

    Protected Sub rgTimeZones_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTimeZones.ItemInserted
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

    Protected Sub rgTimeZones_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTimeZones.ItemUpdated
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

    Protected Sub rgTimeZones_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTimeZones.PreRender
        If TZkey = "" Then
            If rgTimeZones.Items.Count > 0 And rgTimeZones.EditIndexes.Count = 0 And Not rgTimeZones.MasterTableView.IsItemInserted And rgTimeZones.SelectedIndexes.Count = 0 Then
                rgTimeZones.Items(0).Selected = True
                rgTimeZones.SelectedIndexes.Add(0)
                rgTimeZones.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTimeZones.MasterTableView.FindItemByKeyValue("WRK_TIME_ZONE_ID", Convert.ToInt32(TZkey)) IsNot Nothing Then
                rgTimeZones.MasterTableView.FindItemByKeyValue("WRK_TIME_ZONE_ID", Convert.ToInt32(TZkey)).Selected = True
            End If
        End If
        If rgTimeZones.AllowFilteringByColumn Then
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTimeZones.AllowFilteringByColumn Then
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTimeZones.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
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











