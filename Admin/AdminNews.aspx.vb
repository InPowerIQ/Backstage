'========================================================================
' Purpose : To manage admin news records
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
''  Kalaiselvi         15-Dec-2014     Initial 
''  Sethupathi         18-Aug-2015     FilterFunction & RowClick Implemented
'' Sethu               07-oct-2015     AdminPortalModel
'' Saranya. A          29-Jun-2016     Revisit
'' Surendar.R          08-Nov-2016     Changed the Date Filter Options
'' Dhamu               23-Dec-2016     Changed radgrid id for checking selectedItem count while clicking Add Service
'' Vignesh B           19-May-2022     Changed the order by for DISPLAY_TIME_FROM ascending to descending order
''=======================================================================
''Grid Used
'' 1. rgAdminNews          - EntityDataSource - edsAdminNews
'' 2. rgAdminNewsServices  - EntityDataSource - edsAdminNewsServices
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_AdminNews
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_AdminNwsId As String
    Dim l_AdminSrvId As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsAdminNews.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        edsAdminNewsServices.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        sdsAdminServices.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgAdminNews_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdminNews.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_AdminNwsId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADM_NEWS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AdminNwsId = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgAdminNews.AllowFilteringByColumn = True
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAdminNews.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAdminNews.AllowFilteringByColumn = False
            AdmnNwsClrFiltr(rgAdminNews)
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgAdminNews.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AdmnNwsClrFiltr(rgAdminNews)
        End If

        If e.CommandName = "RowClick" Then
            rgAdminNewsServices.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            AdmnNwsClrFiltr(rgAdminNews)
            rgAdminNews.AllowFilteringByColumn = False
            rgAdminNews.Rebind()
        End If
    End Sub

    Protected Sub AdmnNwsClrFiltr(ByVal filtergrid As RadGrid)
        For Each AdmNwsCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AdmNwsCol Is GridBoundColumn Then
                Dim AdmNwsClumn As GridBoundColumn = TryCast(AdmNwsCol, GridBoundColumn)
                AdmNwsClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgAdminNews_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAdminNews.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editItem As GridEditableItem

            If rgAdminNews.EditIndexes.Count > 0 Or rgAdminNews.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditAdminNews").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteAdminNews").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Admin News"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If Not e.Item.IsInEditMode Then
                Dim lblDisplayMessage As Label = TryCast(e.Item.FindControl("lblDisplayMessage"), Label)
                Dim lnkViewMessage As LinkButton = TryCast(e.Item.FindControl("lnkViewMessage"), LinkButton)

                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkViewMessage.Attributes.Add("Message", DataBinder.Eval(e.Item.DataItem, "DISPLAY_MESSAGE").ToString)
                Dim Message As String = DataBinder.Eval(e.Item.DataItem, "DISPLAY_MESSAGE").ToString
                If Message.Length > 70 Then
                    lblDisplayMessage.Text = Message.Substring(0, 70)
                    lnkViewMessage.Visible = True
                Else
                    lblDisplayMessage.Text = Message
                    lnkViewMessage.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAdminNews.MasterTableView.IsItemInserted Then
                editItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem.FindControl("rdpFromTime"), RadDatePicker).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAdminNews.MasterTableView.IsItemInserted Then
                editItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem.FindControl("rdpFromTime"), RadDatePicker).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAdminNews_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAdminNews.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAdminNews_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAdminNews.ItemInserted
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

    Protected Sub rgAdminNews_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAdminNews.ItemUpdated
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

    Protected Sub rgAdminNews_PreRender(sender As Object, e As System.EventArgs) Handles rgAdminNews.PreRender
        If l_AdminNwsId = "" Then
            If rgAdminNews.MasterTableView.Items.Count <> 0 And rgAdminNews.MasterTableView.IsItemInserted <> True Then
                If rgAdminNews.SelectedIndexes.Count = 0 And rgAdminNews.EditIndexes.Count = 0 Then
                    rgAdminNews.SelectedIndexes.Add(0)
                    rgAdminNews.MasterTableView.Items(0).Selected = True
                    rgAdminNews.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgAdminNews.MasterTableView.FindItemByKeyValue("ADM_NEWS_ID", Convert.ToInt32(l_AdminNwsId)) IsNot Nothing Then
                rgAdminNews.MasterTableView.FindItemByKeyValue("ADM_NEWS_ID", Convert.ToInt32(l_AdminNwsId)).Selected = True
            End If
        End If

        If rgAdminNews.EditIndexes.Count = 1 Or rgAdminNews.MasterTableView.IsItemInserted Then
            rgAdminNews.ClientSettings.Selecting.AllowRowSelect = False
            rgAdminNews.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAdminNews.ClientSettings.Selecting.AllowRowSelect = True
            rgAdminNews.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgAdminNews.MasterTableView.IsItemInserted Or rgAdminNews.MasterTableView.Items.Count = 0 Then
            rgAdminNewsServices.Rebind()
        End If

        If rgAdminNews.AllowFilteringByColumn Then
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAdminNews.AllowFilteringByColumn Then
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdminNews.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgAdminNews.MasterTableView.GetColumn("DISPLAY_MESSAGE").CurrentFilterValue = "" Then
            rgAdminNews.MasterTableView.GetColumn("DISPLAY_MESSAGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdminNewsServices.MasterTableView.GetColumn("ADMIN_SERVICES.ADM_SERV_CODE").CurrentFilterValue = "" Then
            rgAdminNewsServices.MasterTableView.GetColumn("ADMIN_SERVICES.ADM_SERV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAdminNewsServices.MasterTableView.GetColumn("ADMIN_SERVICES.DESCRIPTION").CurrentFilterValue = "" Then
            rgAdminNewsServices.MasterTableView.GetColumn("ADMIN_SERVICES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsAdminNews_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdminNews.Inserted
        l_AdminNwsId = TryCast(e.Entity, AdminPortalModel.ADMIN_NEWS).ADM_NEWS_ID
    End Sub

    Protected Sub edsAdminNews_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAdminNews.Selecting
        If rgAdminNews.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAdminNews, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAdminNews_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdminNews.Updated
        l_AdminNwsId = TryCast(e.Entity, AdminPortalModel.ADMIN_NEWS).ADM_NEWS_ID
    End Sub

    Protected Sub rgAdminNewsServices_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdminNewsServices.ItemCommand
        If e.CommandName = "PerformInsert" Then
            edsAdminNewsServices.InsertParameters("ADM_SERV_ID").DefaultValue = TryCast(e.Item.FindControl("rcbAdminServiceCode"), RadComboBox).SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsAdminNewsServices.UpdateParameters("ADM_SERV_ID").DefaultValue = TryCast(e.Item.FindControl("rcbAdminServiceCode"), RadComboBox).SelectedValue
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_AdminSrvId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADM_NEWS_SERV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AdminSrvId = ""
        End If

        If e.CommandName = "RebindGrid" Then
            rgAdminNewsServices.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgAdminNewsServices.AllowFilteringByColumn = False
            AdmnNwsClrFiltr(rgAdminNewsServices)
            rgAdminNewsServices.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAdminNewsServices.AllowFilteringByColumn = True
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAdminNewsServices.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAdminNewsServices.AllowFilteringByColumn = False
            AdmnNwsClrFiltr(rgAdminNewsServices)
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgAdminNewsServices.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AdmnNwsClrFiltr(rgAdminNewsServices)
            rgAdminNewsServices.Rebind()
            rgAdminNewsServices.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rcbAdminServiceCode_OnItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs)
        e.Item.Attributes.Add("description", e.Item.DataItem("description").ToString)
    End Sub

    Protected Sub rcbAdminServiceCode_ItemsRequested(ByVal sender As Object, e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs)
        Dim rcbAdminServiceCode As RadComboBox = TryCast(sender, RadComboBox)
        rcbAdminServiceCode.DataSourceID = sdsAdminServices.ID
        rcbAdminServiceCode.DataBind()
    End Sub

    Protected Sub rgAdminNewsServices_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAdminNewsServices.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim editItem As GridEditableItem

            If rgAdminNewsServices.EditIndexes.Count > 0 Or rgAdminNewsServices.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditAdminNewsService").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteService").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Service : " + DataBinder.Eval(e.Item.DataItem, "ADMIN_SERVICES.ADM_SERV_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAdminNewsServices.MasterTableView.IsItemInserted Then
                editItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem.FindControl("rcbAdminServiceCode"), RadComboBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAdminNewsServices.MasterTableView.IsItemInserted Then
                editItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem.FindControl("rcbAdminServiceCode"), RadComboBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem Then
                editItem = TryCast(e.Item, GridEditableItem)
                If (editItem.IsInEditMode And editItem.OwnerTableView.IsItemInserted = False) Then
                    Dim rcbAdminServiceCode As RadComboBox = TryCast(e.Item.FindControl("rcbAdminServiceCode"), RadComboBox)
                    rcbAdminServiceCode.SelectedValue = DataBinder.Eval(e.Item.DataItem, "ADM_SERV_ID").ToString
                    rcbAdminServiceCode.Text = DataBinder.Eval(e.Item.DataItem, "ADMIN_SERVICES.ADM_SERV_CODE").ToString
                    TryCast(e.Item.FindControl("lblEditAdminServiceDesc"), Label).Text = DataBinder.Eval(e.Item.DataItem, "ADMIN_SERVICES.DESCRIPTION").ToString
                End If
            End If
        End If
    End Sub

    Protected Sub rgAdminNewsServices_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAdminNewsServices.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAdminNewsServices_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAdminNewsServices.ItemInserted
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

    Protected Sub rgAdminNewsServices_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAdminNewsServices.ItemUpdated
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

    Protected Sub edsAdminNewsServices_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAdminNewsServices.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAdminNewsServices.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAdminNewsServices, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.ADM_NEWS_ID=" & If(rgAdminNews.SelectedValue Is Nothing, "0", rgAdminNews.SelectedValue)
    End Sub

    Protected Sub rgAdminNewsServices_PreRender(sender As Object, e As System.EventArgs) Handles rgAdminNewsServices.PreRender
        If l_AdminSrvId = "" Then
            If rgAdminNewsServices.MasterTableView.Items.Count <> 0 And rgAdminNewsServices.MasterTableView.IsItemInserted <> True Then
                If rgAdminNewsServices.SelectedIndexes.Count = 0 And rgAdminNewsServices.EditIndexes.Count = 0 Then
                    rgAdminNewsServices.SelectedIndexes.Add(0)
                    rgAdminNewsServices.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgAdminNewsServices.MasterTableView.FindItemByKeyValue("ADM_NEWS_SERV_ID", Convert.ToInt32(l_AdminSrvId)) IsNot Nothing Then
                rgAdminNewsServices.MasterTableView.FindItemByKeyValue("ADM_NEWS_SERV_ID", Convert.ToInt32(l_AdminSrvId)).Selected = True
            End If
        End If

        If rgAdminNewsServices.EditIndexes.Count = 1 Or rgAdminNewsServices.MasterTableView.IsItemInserted Then
            rgAdminNewsServices.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAdminNewsServices.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgAdminNewsServices.AllowFilteringByColumn Then
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAdminNewsServices.AllowFilteringByColumn Then
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAdminNewsServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsAdminNewsServices_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdminNewsServices.Inserted
        If e.Exception Is Nothing Then
            l_AdminSrvId = TryCast(e.Entity, AdminPortalModel.ADMIN_NEWS_SERVICES).ADM_NEWS_SERV_ID
        End If
    End Sub

    Protected Sub edsAdminNewsServices_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAdminNewsServices.Updated
        If e.Exception Is Nothing Then
            l_AdminSrvId = TryCast(e.Entity, AdminPortalModel.ADMIN_NEWS_SERVICES).ADM_NEWS_SERV_ID
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
