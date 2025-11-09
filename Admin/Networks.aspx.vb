''================================================================================================================================
' Purpose : To add Networks.

' Who             When           What
''--------        -------        -------
''Siddharth       09-oct-14      Intial
''
''Saranya A      02-Nov-2015     Made Changes for filter

''Maha Lakshmi T 20-Jul-2016     Revisit
''
''Freeda.S.N    05-Jan-2017      Added F8 options.
''================================================================================================================================
' Grid used
' 1. rgNetworks - EntityDataSource - edsNetworks

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Admin_Networks
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_Networks As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsNetworks.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PartyModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each NetworksCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf NetworksCol Is GridTemplateColumn Then
                Dim NetworksClmn As GridTemplateColumn = TryCast(NetworksCol, GridTemplateColumn)
                NetworksClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgNetworks.MasterTableView.GetColumn("PTY_NUM").CurrentFilterValue = "" Then
            rgNetworks.MasterTableView.GetColumn("PTY_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNetworks.MasterTableView.GetColumn("FID_SSN").CurrentFilterValue = "" Then
            rgNetworks.MasterTableView.GetColumn("FID_SSN").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNetworks.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgNetworks.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgNetworks.MasterTableView.GetColumn("INTERFACE_PTY_NUM").CurrentFilterValue = "" Then
            rgNetworks.MasterTableView.GetColumn("INTERFACE_PTY_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgNetworks_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNetworks.ItemCommand
        Dim cbWebSearch As CheckBox = DirectCast(e.Item.FindControl("cbWebSearch"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsNetworks.InsertParameters("WEB_NETWORK_SEARCH").DefaultValue = IIf(cbWebSearch.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsNetworks.UpdateParameters("WEB_NETWORK_SEARCH").DefaultValue = IIf(cbWebSearch.Checked = True, "Y", "N")
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Networks = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Networks = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgNetworks.AllowFilteringByColumn = True
            ClearFilterExpression(rgNetworks)
            rgNetworks.Rebind()
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgNetworks.AllowFilteringByColumn = False
            rgNetworks.Rebind()
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgNetworks)
        ElseIf e.CommandName = "InitInsert" Then
            rgNetworks.AllowFilteringByColumn = False
            ClearFilterExpression(rgNetworks)
            rgNetworks.MasterTableView.ClearChildSelectedItems()
        End If
    End Sub

    Protected Sub rgNetworks_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgNetworks.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgNetworks.EditIndexes.Count > 0 Or rgNetworks.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("NetworkEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("NetworkDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit Networks:" + DataBinder.Eval(e.Item.DataItem, "PTY_NUM").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        ''Tab key purpose while inserting

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgNetworks.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_NUM").FindControl("rtbPartyNum"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''Tab key purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgNetworks.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_NUM").FindControl("rtbPartyNum"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    'To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsNetworks_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_Network = TryCast(e.Entity, Model.PARTIES)
        If l_Network IsNot Nothing Then
            l_Network.PTY_NUM = l_Network.PTY_NUM.Trim
        End If
    End Sub

    Protected Sub rgNetworks_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgNetworks.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgNetworks.ItemInserted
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

    Protected Sub rgContactTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNetworks.ItemUpdated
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

    Protected Sub edsNetworks_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsNetworks.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgNetworks.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgNetworks, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " EXISTS (" & _
                        " SELECT " & _
                            " pu.pty_id " & _
                        " FROM " & _
                            " party_usages AS pu " & _
                            " JOIN  party_types AS pt  ON ( pu.pty_typ_id = pt.pty_typ_id ) " & _
                        " WHERE " & _
                            " pu.pty_id = it.pty_id " & _
                            " AND pt.pty_typ_code = 'NET' " & _
                  "  )"
    End Sub

    Protected Sub edsNetworks_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNetworks.Inserted
        Dim p_pty_id As Int32 = TryCast(e.Entity, Model.PARTIES).PTY_ID
        If e.Exception Is Nothing Then
            insert_net_pty_usage(p_pty_id)
        End If
        If e.Exception Is Nothing Then
            l_Networks = TryCast(e.Entity, Model.PARTIES).PTY_ID
        End If
    End Sub

    Private Sub insert_net_pty_usage(ByVal pty_id As Int32)

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd = New OracleCommand("pty_pkg.insert_net_pty_usage", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32, 10).Value = pty_id
            con.Open()
            cmd.ExecuteNonQuery()
            con.Close()
        Catch ex As Exception
            ramNetworks.Alert("Problem in insert_net_pty_usage.Please contact Administartor")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub edsNetworks_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsNetworks.Inserting
        Dim l_ProvPty = TryCast(e.Entity, Model.PARTIES)
        If l_ProvPty IsNot Nothing Then
            l_ProvPty.PTY_TYPE = "PTY"
        End If
    End Sub

    Protected Sub edsNetworks_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsNetworks.Updated
        If e.Exception Is Nothing Then
            l_Networks = TryCast(e.Entity, Model.PARTIES).PTY_ID
        End If
    End Sub

    Protected Sub rgNetworks_PreRender(sender As Object, e As System.EventArgs) Handles rgNetworks.PreRender
        If l_Networks = "" Then
            If rgNetworks.MasterTableView.Items.Count <> 0 And rgNetworks.MasterTableView.IsItemInserted <> True Then
                If rgNetworks.SelectedIndexes.Count = 0 And rgNetworks.EditIndexes.Count = 0 Then
                    rgNetworks.SelectedIndexes.Add(0)
                    rgNetworks.MasterTableView.Items(0).Selected = True
                    rgNetworks.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgNetworks.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(l_Networks)) IsNot Nothing Then
                rgNetworks.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(l_Networks)).Selected = True
            End If
        End If
        If rgNetworks.AllowFilteringByColumn Then
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgNetworks.AllowFilteringByColumn Then
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgNetworks.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rbNetworks_Click(ByVal Sender As Object, ByVal e As System.EventArgs) Handles rbNetworks.Click
        If rgNetworks.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            Dim rcbWebSearch = DirectCast(rgNetworks.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbWebSearch"), RadComboBox).SelectedValue
            If rcbWebSearch = "All" Then
                rgNetworks.MasterTableView.GetColumn("WEB_NETWORK_SEARCH").CurrentFilterFunction = GridKnownFunction.NoFilter
            Else
                rgNetworks.MasterTableView.GetColumn("WEB_NETWORK_SEARCH").CurrentFilterValue = rcbWebSearch
                rgNetworks.MasterTableView.GetColumn("WEB_NETWORK_SEARCH").CurrentFilterFunction = GridKnownFunction.StartsWith
            End If
            For Each item As GridFilteringItem In rgNetworks.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
