'========================================================================
' Purpose : To manage Schedule Report servers
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
''  Kalaiselvi         19-Nov-2014     Initial 
''  Sethupathi         08-oct-2015     AdminScheduleModel
''  Sridevi            02-Nov-2015     Added Show/Hide Filters and filtering columns
''  Freeda             14-sep-2016     To add StyleSheet
''=======================================================================
''Grid Used
'' 1. rgReportServers  - EntityDataSource - edsReportServers
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Admin_ReportServers
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim Rep_Serv_Name As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_Report_severInsertedCount As String = ""
    Dim l_Report_serverUpdatedCount As String = ""
    Dim l_Report_serv As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsReportServers.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
    End Sub

    Protected Sub lblReportPre_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lblReportPre As Label = TryCast(sender, Label)
        If Rep_Serv_Name <> "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(Rep_Serv_Name + " - Report Server already exists")
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgReportServers.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgReportServers.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgReportServers.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgReportServers.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgReportServers.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgReportServers_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReportServers.ItemCommand
        Dim chkActiveFlag As CheckBox = DirectCast(e.Item.FindControl("chkActiveFlag"), CheckBox)
        Dim rtbHostName As RadTextBox = DirectCast(e.Item.FindControl("rtbHostName"), RadTextBox)
        Dim rtbLogin As RadTextBox = DirectCast(e.Item.FindControl("rtbLogin"), RadTextBox)

        If e.CommandName = "PerformInsert" Then
            edsReportServers.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActiveFlag.Checked = True, "Y", "N")
            edsReportServers.InsertParameters("REP_HOSTNAME").DefaultValue = rtbHostName.Text
            edsReportServers.InsertParameters("CONNECT_STRING").DefaultValue = rtbLogin.Text
        ElseIf e.CommandName = "Update" Then
            edsReportServers.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkActiveFlag.Checked = True, "Y", "N")
            edsReportServers.UpdateParameters("REP_HOSTNAME").DefaultValue = rtbHostName.Text
            edsReportServers.UpdateParameters("CONNECT_STRING").DefaultValue = rtbLogin.Text
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Report_serv = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REP_SVR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Report_serv = ""
        End If

        '' To show & hide filter
        If e.CommandName = "ShowFilter" Then
            rgReportServers.AllowFilteringByColumn = True
            ClearFilterExpression(rgReportServers)
            rgReportServers.Rebind()
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReportServers.AllowFilteringByColumn = False
            rgReportServers.Rebind()
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgReportServers)
        End If

    End Sub

    Protected Sub rgReportServers_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgReportServers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgReportServers.EditIndexes.Count > 0 Or rgReportServers.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditReportServers").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteReportServers").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Report Server: " + DataBinder.Eval(e.Item.DataItem, "REP_SERVER_NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReportServers.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("REP_SERVER_NAME").FindControl("rtbReportServer"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReportServers.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("REP_SERVER_NAME").FindControl("rtbReportServer"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsReportServers_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReportServers.Inserted
        If e.Exception Is Nothing Then
            l_Report_serv = TryCast(e.Entity, AdminScheduleModel.REPORT_SERVERS).REP_SVR_ID
        End If
    End Sub

    Protected Sub edsReportServers_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportServers.Inserting
        Dim l_Report_insert = TryCast(e.Entity, AdminScheduleModel.REPORT_SERVERS)

        If l_Report_insert IsNot Nothing Then
            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim ReportServerCount As String = " SELECT " & _
                                                           " COUNT(*) " & _
                                                   "  FROM " & _
                                                           " report_servers " & _
                                                   " WHERE " & _
                                                            " rep_server_name ='" & l_Report_insert.REP_SERVER_NAME.Trim.ToUpper & "'"
                cmd = New OracleCommand(ReportServerCount, con)
                l_Report_severInsertedCount = cmd.ExecuteScalar()
                If l_Report_severInsertedCount <> 0 Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsReportServers_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReportServers.Selecting
        If rgReportServers.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgReportServers, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsReportServers_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReportServers.Updated
        If e.Exception Is Nothing Then
            l_Report_serv = TryCast(e.Entity, AdminScheduleModel.REPORT_SERVERS).REP_SVR_ID
        End If
    End Sub

    Protected Sub edsReportServers_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportServers.Updating
        Dim l_Report_update = TryCast(e.Entity, AdminScheduleModel.REPORT_SERVERS)

        If l_Report_update IsNot Nothing Then
            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim l_ReportServerCount As String = " SELECT " & _
                                                           " COUNT(*) " & _
                                                   "  FROM " & _
                                                           " report_servers " & _
                                                   " WHERE " & _
                                                            " rep_server_name ='" & l_Report_update.REP_SERVER_NAME.Trim.ToUpper & "'" & _
                                                            " AND rep_svr_id <> " & l_Report_update.REP_SVR_ID
                cmd = New OracleCommand(l_ReportServerCount, con)
                l_Report_serverUpdatedCount = cmd.ExecuteScalar
                If l_Report_serverUpdatedCount <> 0 Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgReportServers_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReportServers.ItemDeleted
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Rep_Serv_Name = TryCast(dataItem.FindControl("lblReportServer"), Label).Text.ToUpper

        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot delete the record - '" + Rep_Serv_Name + "', since the record is having Dependency.")
            End If
        End If
    End Sub

    Protected Sub rgReportServers_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReportServers.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Rep_Serv_Name = TryCast(editItem.FindControl("rtbReportServer"), RadTextBox).Text.ToUpper
        If l_Report_severInsertedCount <> 0 Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
        End If
    End Sub

    Protected Sub rgReportServers_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReportServers.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Rep_Serv_Name = TryCast(editItem.FindControl("rtbReportServer"), RadTextBox).Text.ToUpper
        If l_Report_serverUpdatedCount <> 0 Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
        End If
    End Sub

    Protected Sub rgReportServers_PreRender(sender As Object, e As System.EventArgs) Handles rgReportServers.PreRender
        If l_Report_serv = "" Then
            If rgReportServers.MasterTableView.Items.Count <> 0 And rgReportServers.MasterTableView.IsItemInserted <> True Then
                If rgReportServers.SelectedIndexes.Count = 0 And rgReportServers.EditIndexes.Count = 0 Then
                    rgReportServers.SelectedIndexes.Add(0)
                    rgReportServers.MasterTableView.Items(0).Selected = True
                    rgReportServers.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgReportServers.MasterTableView.FindItemByKeyValue("REP_SVR_ID", Convert.ToInt32(l_Report_serv)) IsNot Nothing Then
                rgReportServers.MasterTableView.FindItemByKeyValue("REP_SVR_ID", Convert.ToInt32(l_Report_serv)).Selected = True
            End If
        End If

        '' To show & hide filter
        If rgReportServers.AllowFilteringByColumn Then
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReportServers.AllowFilteringByColumn Then
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReportServers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Admin_ReportServers_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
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
