''=================================================================================
'' Purpose :  To add SetupCarriers 

'' Who               When           What
''--------           ---------      -----------------------------------------------
''Santhi             30-Sep-14      Initial
''
''Santhi             02-Nov-15      Changed RowSelect while add/edit and changed Filter functionalities
''
''vijaya vaishnavi  20-Jul-16       Revisit
''
''Freeda.S.N        05-Jan-17       Added F8 option. 
''=================================================================================
' Grid Used
' 1. rgCarriers  - EntityDataSource - edsCarriers
''=================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_SetUpCarriers
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim PtyId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsCarriers.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PartyModel")
    End Sub

    Protected Sub rgCarriers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCarriers.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PtyId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            PtyId = ""
        End If


        If e.CommandName = "ShowFilter" Then
            rgCarriers.AllowFilteringByColumn = True
            ClearFilterExpression(rgCarriers)
            rgCarriers.Rebind()
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCarriers.AllowFilteringByColumn = False
            rgCarriers.Rebind()
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCarriers)
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgCarriers.AllowFilteringByColumn = False
            ClearFilterExpression(rgCarriers)
            rgCarriers.MasterTableView.ClearSelectedItems()
        End If
    End Sub

    Protected Sub rgCarriers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCarriers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgCarriers.EditIndexes.Count > 0 Or rgCarriers.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("CarrierEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("CarrierDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkCarrier As LinkButton = DirectCast(cmdItem.FindControl("lnkCarrier"), LinkButton)
                lnkCarrier.Text = "Edit Carrier : " + DataBinder.Eval(e.Item.DataItem, "PTY_NUM").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkCarrier"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkCarrier"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkCarrier"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCarriers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_NUM").FindControl("rtbPtyNum"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCarriers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_NUM").FindControl("rtbPtyNum"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgCarriers_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCarriers.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsCarriers_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCarriers.Inserting
        Dim l_PtyNum = TryCast(e.Entity, Model.PARTIES)
        If l_PtyNum IsNot Nothing Then
            l_PtyNum.PTY_NUM = l_PtyNum.PTY_NUM.Trim
        End If
    End Sub

    Protected Sub edsCarriers_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarriers.Inserted
        Dim l_PtyNum = TryCast(e.Entity, Model.PARTIES)
        If l_PtyNum IsNot Nothing Then
            l_PtyNum.PTY_ID = l_PtyNum.PTY_ID
            insert_pty_usage(l_PtyNum.PTY_ID)
        End If

        If e.Exception Is Nothing Then
            PtyId = DirectCast(e.Entity, Model.PARTIES).PTY_ID
        End If
    End Sub

    Protected Sub insert_pty_usage(ByVal p_pty_id As Int32)
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Try

            Dim query As String = " BEGIN " & _
                                   "pty_pkg.insert_pty_usage ( :P_PTY_ID, 'CAR' );" & _
                                    " END ;"

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = p_pty_id
            cmd.ExecuteNonQuery()
            con.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))

        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgCarriers_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCarriers.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsCarriers_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCarriers.Updating
        Dim l_PtyNum = TryCast(e.Entity, Model.PARTIES)
        If l_PtyNum IsNot Nothing Then
            l_PtyNum.PTY_NUM = l_PtyNum.PTY_NUM.Trim
        End If
    End Sub

    Protected Sub edsCarriers_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarriers.Updated
        If e.Exception Is Nothing Then
            PtyId = DirectCast(e.Entity, Model.PARTIES).PTY_ID
        End If
    End Sub

    Protected Sub rgCarriers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCarriers.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsCarriers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarriers.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCarriers, e.DataSource.Where).ToUpper
        End If
        e.DataSource.Where += " EXISTS ( " & _
                                " SELECT " & _
                                    " pu.pty_id " & _
                                " FROM " & _
                                    " party_usages AS pu " & _
                                    " JOIN  party_types AS pt  ON ( pu.pty_typ_id = pt.pty_typ_id ) " & _
                                " WHERE " & _
                                    " pu.pty_id = it.pty_id " & _
                                    " AND pt.pty_typ_code = 'CAR' " & _
                          "  ) "

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgCarriers.MasterTableView.GetColumn("PTY_NUM").CurrentFilterValue = "" Then
            rgCarriers.MasterTableView.GetColumn("PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarriers.MasterTableView.GetColumn("FID_SSN").CurrentFilterValue = "" Then
            rgCarriers.MasterTableView.GetColumn("FID_SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarriers.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgCarriers.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCarriers.MasterTableView.GetColumn("INTERFACE_PTY_NUM").CurrentFilterValue = "" Then
            rgCarriers.MasterTableView.GetColumn("INTERFACE_PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SetUpCarrierCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SetUpCarrierCol Is GridTemplateColumn Then
                Dim SetUpCarrierColmn As GridTemplateColumn = TryCast(SetUpCarrierCol, GridTemplateColumn)
                SetUpCarrierColmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgCarriers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCarriers.PreRender
        If PtyId = "" Then
            If rgCarriers.MasterTableView.Items.Count > 0 And rgCarriers.SelectedIndexes.Count = 0 And rgCarriers.EditIndexes.Count = 0 And Not rgCarriers.MasterTableView.IsItemInserted Then
                rgCarriers.MasterTableView.Items(0).Selected = True
                rgCarriers.SelectedIndexes.Add(0)
                rgCarriers.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            rgCarriers.AllowPaging = False
            rgCarriers.Rebind()
            If rgCarriers.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(PtyId)) IsNot Nothing Then
                rgCarriers.MasterTableView.CurrentPageIndex = Convert.ToInt32(rgCarriers.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(PtyId)).ItemIndex \ rgCarriers.PageSize)

                rgCarriers.AllowPaging = True
                rgCarriers.Rebind()
                rgCarriers.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(PtyId)).Selected = True
                rgCarriers.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(PtyId)).FireCommandEvent("RowClick", "")
            Else
                rgCarriers.AllowPaging = True
                rgCarriers.Rebind()
            End If
        End If

        If rgCarriers.AllowFilteringByColumn Then
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCarriers.AllowFilteringByColumn Then
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rbSetUpCarriers_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSetUpCarriers.Click
        If rgCarriers.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgCarriers.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub
End Class