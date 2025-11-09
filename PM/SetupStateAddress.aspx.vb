'' ==========================================================================
'' Purpose : Adding AR State Address for State appeal.

'' Who               When           What
''--------          ---------      ------------------------------------------
''Vaishnavi         05-Aug-16      Initial

'' ==========================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class PM_SetupStateAddress

    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim AR_COMP_ADD_ID As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsSetupStateAddress.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ARQueueModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgSetUpStateAddress.MasterTableView.GetColumn("STATE_CODE").CurrentFilterValue = "" Then
            rgSetUpStateAddress.MasterTableView.GetColumn("STATE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSetUpStateAddress.MasterTableView.GetColumn("RECIPIENT_NAME").CurrentFilterValue = "" Then
            rgSetUpStateAddress.MasterTableView.GetColumn("RECIPIENT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSetUpStateAddress.MasterTableView.GetColumn("ADDRESS1").CurrentFilterValue = "" Then
            rgSetUpStateAddress.MasterTableView.GetColumn("ADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSetUpStateAddress.MasterTableView.GetColumn("ADDRESS2").CurrentFilterValue = "" Then
            rgSetUpStateAddress.MasterTableView.GetColumn("ADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSetUpStateAddress.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgSetUpStateAddress.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSetUpStateAddress.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgSetUpStateAddress.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgSetUpStateAddress.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgSetUpStateAddress.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgSetUpStateAddress_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSetUpStateAddress.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AR_COMP_ADD_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AR_COMP_ADD_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            AR_COMP_ADD_ID = ""
        End If

        If e.CommandName = "PerformInsert" Then
            edsSetupStateAddress.InsertParameters("STATE_CODE").DefaultValue = TryCast(e.Item.FindControl("hfStateCode"), HiddenField).Value
        End If

        If e.CommandName = "ShowFilter" Then
            rgSetUpStateAddress.AllowFilteringByColumn = True
            ClearFilterExpression(rgSetUpStateAddress)
            rgSetUpStateAddress.Rebind()
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSetUpStateAddress.AllowFilteringByColumn = False
            rgSetUpStateAddress.Rebind()
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSetUpStateAddress)
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgSetUpStateAddress.AllowFilteringByColumn = False
            ClearFilterExpression(rgSetUpStateAddress)
            rgSetUpStateAddress.MasterTableView.ClearSelectedItems()

        End If
        If e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "Sort" Then
            rgSetUpStateAddress.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SetUpStateAddressCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SetUpStateAddressCol Is GridTemplateColumn Then
                Dim SetUpStateAddressColmn As GridTemplateColumn = TryCast(SetUpStateAddressCol, GridTemplateColumn)
                SetUpStateAddressColmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgSetUpStateAddress_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSetUpStateAddress.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            '' To hide edit and delete button while editing
            If rgSetUpStateAddress.EditIndexes.Count > 0 Or rgSetUpStateAddress.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("SetupStateAddressEditCmdClmn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("SetupStateAddressDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''To hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkSetupStateAddress As LinkButton = DirectCast(cmditem.FindControl("lnkSetupStateAddress"), LinkButton)
                lnkSetupStateAddress.Text = "Edit State Address: " + DataBinder.Eval(e.Item.DataItem, "STATE_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSetupStateAddressShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSetupStateAddressClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkSetupStateAddress"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkSetupStateAddress"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''To hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkSetupStateAddress"), LinkButton)
                lnkinsBtn.Text = "Add State Address "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkSetupStateAddressShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            ''For Tab Key purpose while inserting
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSetUpStateAddress.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("STATE_CODE").FindControl("rcbStateCode"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            ''For Tab Key Purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSetUpStateAddress.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("RECIPIENT_NAME").FindControl("rtbRecipientName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgSetUpStateAddress_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSetUpStateAddress.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSetUpStateAddress_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSetUpStateAddress.ItemInserted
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

    Protected Sub rgSetUpStateAddress_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSetUpStateAddress.ItemUpdated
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

    Protected Sub rgSetUpStateAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSetUpStateAddress.PreRender
        If AR_COMP_ADD_ID = "" Then
            If rgSetUpStateAddress.MasterTableView.Items.Count > 0 And rgSetUpStateAddress.SelectedIndexes.Count = 0 And rgSetUpStateAddress.EditIndexes.Count = 0 And Not rgSetUpStateAddress.MasterTableView.IsItemInserted Then
                rgSetUpStateAddress.MasterTableView.Items(0).Selected = True
                rgSetUpStateAddress.SelectedIndexes.Add(0)
            End If
        Else
            If rgSetUpStateAddress.MasterTableView.FindItemByKeyValue("AR_COMP_ADD_ID", Convert.ToInt32(AR_COMP_ADD_ID)) IsNot Nothing Then
                rgSetUpStateAddress.MasterTableView.FindItemByKeyValue("AR_COMP_ADD_ID", Convert.ToInt32(AR_COMP_ADD_ID)).Selected = True
            End If
        End If

        If rgSetUpStateAddress.AllowFilteringByColumn Then
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSetUpStateAddress.AllowFilteringByColumn Then
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSetupStateAddressClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsSetupStateAddress_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSetupStateAddress.Inserted
        If e.Exception Is Nothing Then
            AR_COMP_ADD_ID = DirectCast(e.Entity, ARQueueModel.AR_COMPLAINT_ADDRESSES).AR_COMP_ADD_ID
        End If
    End Sub

    Protected Sub edsSetupStateAddress_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSetupStateAddress.Selecting
        If rgSetUpStateAddress.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSetUpStateAddress, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSetupStateAddress_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSetupStateAddress.Updated
        If e.Exception Is Nothing Then
            AR_COMP_ADD_ID = DirectCast(e.Entity, ARQueueModel.AR_COMPLAINT_ADDRESSES).AR_COMP_ADD_ID
        End If
    End Sub

    Protected Sub imgRefresh_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        For Each item As GridFilteringItem In rgSetUpStateAddress.MasterTableView.GetItems(GridItemType.FilteringItem)
            item.FireCommandEvent("Filter", New Pair("", ""))
        Next
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetrcbStateCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            EnterKeyCond = String.Format("AND ps.state_code LIKE '{0}%'", context("matchStr").ToString.ToUpper)
        End If

        query = " SELECT " & _
                        " ps.state_code " & _
                        " , ps.state_name " & _
                "  FROM " & _
                        " payroll_states ps " & _
                " WHERE " & _
                        " NOT EXISTS ( " & _
                        " SELECT 1 " & _
                        " FROM    ar_complaint_addresses aca " & _
                        " WHERE   aca.state_code = ps.state_code ) " & _
                        EnterKeyCond &
                " ORDER BY ps.state_code "
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daStateCode As New OracleDataAdapter(cmd)
        Dim dtStateCode As New DataTable()

        Try
            con.Open()
            daStateCode.Fill(dtStateCode)
            For Each dtRow As DataRow In dtStateCode.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("state_code").ToString()
                itemData.Value = dtRow("state_code").ToString()
                itemData.Attributes("state_name") = dtRow("state_name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStateCode.Dispose()
            daStateCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetrcbStateCodeAlert(ByVal matchStr As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result(2) As String

        If matchStr <> "" Then
            matchStr = matchStr.ToString.ToUpper
        End If

        Try
            con.Open()
            query = " SELECT " & _
                             " CASE " & _
                                " WHEN (SELECT COUNT(*) FROM payroll_states WHERE state_code LIKE '" & matchStr & "%') = 0 THEN " & _
                                        " 'NE_PAY_STATES'  " & _
                                " WHEN ( SELECT COUNT(*) FROM ar_complaint_addresses aca WHERE state_code = '" & matchStr & "' ) > 0 THEN " & _
                                        " 'EXISTS_AR' " & _
                                " ELSE 'SUCCESS' " & _
                            " END                       State_code " & _
                " FROM DUAL "

            cmd = con.CreateCommand
            cmd.CommandText = query
            result(0) = cmd.ExecuteScalar.ToString()
            result(1) = matchStr
        Catch ex As Exception
            result(0) = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
End Class
