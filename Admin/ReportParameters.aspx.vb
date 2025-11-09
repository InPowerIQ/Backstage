'=====================================================================================
'' Purpose : To get Admin/Report Parameters

''   Who                    When                What  
'' ----------               -----------         -------
''  Palani                  27-Nov-2014         Initial
''  Sethupathi              08-oct-2015         AdminScheduleModel
''  Shankari                02-Nov-2015         Filter Changes - Upper Case
''  Freeda                  15-sep-2016         To add StyleSheet
'=====================================================================================
'' Grid used
' 1. rgScheduledReports - EntityDataSource - edsScheduledReports
' 2. rgReportParameters - EntityDataSource - edsReportParameters

'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_ReportParameters
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim ReportCode As String = ""
    Dim ParamName As String = ""
    Dim ParameterInsertCount As String = ""
    Dim ParameterUpdateCount As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsSchduledReports.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
        edsReportParameters.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfSelectRow.Value = ""
    End Sub

    Protected Sub rgScheduledReports_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgScheduledReports.ItemCommand
        If e.CommandName = "RowClick" Then
            rgReportParameters.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgScheduledReports.AllowFilteringByColumn = True
            TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgScheduledReports.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgScheduledReports.AllowFilteringByColumn = False
            RepParaClearFilter(rgScheduledReports)
            TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgScheduledReports.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            RepParaClearFilter(rgScheduledReports)
            rgScheduledReports.Rebind()
            rgScheduledReports.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgScheduledReports.Rebind()
        End If
    End Sub

    Protected Sub rgScheduledReports_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgScheduledReports.PreRender
        If rgScheduledReports.MasterTableView.Items.Count <> 0 And rgScheduledReports.SelectedIndexes.Count = 0 Then
            rgScheduledReports.SelectedIndexes.Add(0)
            rgScheduledReports.MasterTableView.Items(0).Selected = True
            rgScheduledReports.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgScheduledReports.AllowFilteringByColumn Then
                TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgScheduledReports.AllowFilteringByColumn Then
                TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgScheduledReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSchRepClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgReportParameters_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReportParameters.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReportParameters_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReportParameters.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        ParamName = TryCast(editItem.FindControl("rtbParameterName"), RadTextBox).Text

        If ParameterInsertCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramReportManagers.Alert(ParamName.ToUpper + " - Parameter Name already exists.")
        Else
            If e.Exception IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If

    End Sub

    Protected Sub rgReportParameters_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReportParameters.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        ParamName = TryCast(editItem.FindControl("rtbParameterName"), RadTextBox).Text
        If ParameterUpdateCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            ramReportManagers.Alert(ParamName.ToUpper + " - Parameter Name already exists.")
        Else
            If e.Exception IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub edsReportParameters_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportParameters.Inserting
        Dim l_ParamNameInsert = TryCast(e.Entity, AdminScheduleModel.REPORT_PARAMETERS)
        If l_ParamNameInsert IsNot Nothing Then
            Try
                con.Open()
                Dim ParameterInsert As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " report_parameters " & _
                                                              " WHERE " & _
                                                                               " PARAM_NAME = '" & l_ParamNameInsert.PARAM_NAME.Trim.ToUpper & "' " & _
                                                                               " AND REPORT_ID = " & l_ParamNameInsert.REPORT_ID
                cmd = New OracleCommand(ParameterInsert, con)
                ParameterInsertCount = cmd.ExecuteScalar()
                If ParameterInsertCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramReportManagers.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsReportParameters_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReportParameters.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgReportParameters.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgReportParameters, e.DataSource.Where).ToUpper
            End If
        End If


        e.DataSource.Where += "it.REPORT_ID=" & If(rgScheduledReports.SelectedValue Is Nothing, "0", rgScheduledReports.SelectedValue)
    End Sub

    Protected Sub edsReportParameters_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportParameters.Updating
        Dim l_ParamNameUpdate = TryCast(e.Entity, AdminScheduleModel.REPORT_PARAMETERS)
        If l_ParamNameUpdate IsNot Nothing Then
            Try
                con.Open()
                Dim ParameterUpdate As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " report_parameters " & _
                                                              " WHERE " & _
                                                                               " PARAM_NAME = '" & l_ParamNameUpdate.PARAM_NAME.Trim.ToUpper & "' " & _
                                                                                " AND REPORT_ID =" & l_ParamNameUpdate.REPORT_ID &
                                                                                " AND PARAM_ID <>" & l_ParamNameUpdate.PARAM_ID
                cmd = New OracleCommand(ParameterUpdate, con)
                ParameterUpdateCount = cmd.ExecuteScalar()
                If ParameterUpdateCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramReportManagers.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgReportParameters_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReportParameters.PreRender
        If rgReportParameters.AllowFilteringByColumn Then
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReportParameters.AllowFilteringByColumn Then
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgReportParameters_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReportParameters.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgReportParameters.AllowFilteringByColumn = True
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgReportParameters.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReportParameters.AllowFilteringByColumn = False
            RepParaClearFilter(rgReportParameters)
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ParaShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgReportParameters.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            RepParaClearFilter(rgReportParameters)
            rgReportParameters.Rebind()
            rgReportParameters.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSelectRow.Value = "Parameter"
        End If

        If e.CommandName = "RebindGrid" Then
            rgReportParameters.Rebind()
        End If

    End Sub

    Protected Sub RepParaClearFilter(ByVal filtergrid As RadGrid)
        For Each RepParaCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf RepParaCol Is GridTemplateColumn Then
                Dim RepParaClumn As GridTemplateColumn = TryCast(RepParaCol, GridTemplateColumn)
                RepParaClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgReportParameters_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReportParameters.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReportParameters.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If rgReportParameters.EditIndexes.Count > 0 Or rgReportParameters.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditParameter").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteParameter").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkbutton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkbutton.Text = "Edit Parameter : " + DataBinder.Eval(e.Item.DataItem, "PARAM_NAME").ToString
                lnkbutton.OnClientClick = "return false"
                lnkbutton.Style.Add("cursor", "default")
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkbutton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkbutton.Text = "Add Parameter"
                lnkbutton.OnClientClick = "return false"
                lnkbutton.Style.Add("cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReportParameters.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PARAM_NAME").FindControl("rtbParameterName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReportParameters.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PARAM_NAME").FindControl("rtbParameterName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgScheduledReports.Columns(0).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduledReports.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduledReports.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduledReports.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReportParameters.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReportParameters.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsSchduledReports_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSchduledReports.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgScheduledReports.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgScheduledReports, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
