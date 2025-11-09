'========================================================================
' Purpose : To manage Schedule Report Frequencies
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
'' 1. rgReportFrequencies  - EntityDataSource - edsReportFrequencies
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ReportFrequencies
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim RepFreqInsertCnt As String = ""
    Dim RepFreqUpdateCnt As String = ""
    Dim FrequencyValue As String
    Dim l_Report_Frq As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsReportFrequencies.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
    End Sub

    Protected Sub lblDupErrMsg_PreRender(sender As Object, e As System.EventArgs)
        Dim lblDupErrMsg As Label = TryCast(sender, Label)
        If FrequencyValue <> "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(FrequencyValue.ToUpper + " - Frequency already exists")
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgReportFrequencies.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgReportFrequencies.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgReportFrequencies_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReportFrequencies.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Report_Frq = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SCH_RPT_FRQ_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Report_Frq = ""
        End If
        '' To show & hide filter
        If e.CommandName = "ShowFilter" Then
            rgReportFrequencies.AllowFilteringByColumn = True
            ClearFilterExpression(rgReportFrequencies)
            rgReportFrequencies.Rebind()
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReportFrequencies.AllowFilteringByColumn = False
            rgReportFrequencies.Rebind()
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgReportFrequencies)
        End If

    End Sub

    Protected Sub rgReportFrequencies_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgReportFrequencies.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgReportFrequencies.EditIndexes.Count > 0 Or rgReportFrequencies.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditRepFrequencies").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteRepFrequencies").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Report Frequency : " + DataBinder.Eval(e.Item.DataItem, "FREQUENCY").ToString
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReportFrequencies.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("FREQUENCY").FindControl("rtbFrequency"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReportFrequencies.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("FREQUENCY").FindControl("rtbFrequency"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


    End Sub

    Protected Sub edsReportFrequencies_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReportFrequencies.Inserted
        If e.Exception Is Nothing Then
            l_Report_Frq = TryCast(e.Entity, AdminScheduleModel.SCH_RPT_FREQUENCIES).SCH_RPT_FRQ_ID
        End If
    End Sub

    Protected Sub edsReportFrequencies_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportFrequencies.Inserting
        Dim ReportFrequenciesIns = TryCast(e.Entity, AdminScheduleModel.SCH_RPT_FREQUENCIES)

        If ReportFrequenciesIns IsNot Nothing Then

            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim RFInsertQuery As String = " SELECT " & _
                                                       " count(*) " & _
                                                " FROM " & _
                                                       " sch_rpt_frequencies " & _
                                               " WHERE " & _
                                                       " frequency = '" & ReportFrequenciesIns.FREQUENCY.Trim.ToUpper & "'"

                cmd = New OracleCommand(RFInsertQuery, con)
                RepFreqInsertCnt = cmd.ExecuteScalar()
                If RepFreqInsertCnt <> 0 Then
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

    Protected Sub edsReportFrequencies_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReportFrequencies.Selecting
        If rgReportFrequencies.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgReportFrequencies, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsReportFrequencies_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReportFrequencies.Updated
        If e.Exception Is Nothing Then
            l_Report_Frq = TryCast(e.Entity, AdminScheduleModel.SCH_RPT_FREQUENCIES).SCH_RPT_FRQ_ID
        End If
    End Sub

    Protected Sub edsReportFrequencies_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReportFrequencies.Updating
        Dim ReportFrequenciesUpd = TryCast(e.Entity, AdminScheduleModel.SCH_RPT_FREQUENCIES)

        If ReportFrequenciesUpd IsNot Nothing Then

            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim RFUpdateQuery As String = " SELECT " & _
                                                       " COUNT(*) " & _
                                                " FROM " & _
                                                       " sch_rpt_frequencies " & _
                                               " WHERE " & _
                                                       " frequency = '" & ReportFrequenciesUpd.FREQUENCY.Trim.ToUpper & "'" & _
                                                       " AND sch_rpt_frq_id <> " & ReportFrequenciesUpd.SCH_RPT_FRQ_ID

                cmd = New OracleCommand(RFUpdateQuery, con)

                RepFreqUpdateCnt = cmd.ExecuteScalar()
                If RepFreqUpdateCnt <> 0 Then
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

    Protected Sub rgReportFrequencies_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReportFrequencies.ItemDeleted
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        FrequencyValue = TryCast(dataItem.FindControl("lblFrequency"), Label).Text.ToUpper
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot delete the record - '" + FrequencyValue + "', since the record is having Dependency.")
            End If
        End If
    End Sub

    Protected Sub rgReportFrequencies_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReportFrequencies.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        FrequencyValue = TryCast(editItem.FindControl("rtbFrequency"), RadTextBox).Text.ToUpper
        If RepFreqInsertCnt <> 0 Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
        End If
    End Sub

    Protected Sub rgReportFrequencies_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReportFrequencies.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        FrequencyValue = TryCast(editItem.FindControl("rtbFrequency"), RadTextBox).Text.ToUpper
        If RepFreqUpdateCnt <> 0 Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
        End If
    End Sub

    Protected Sub rgReportFrequencies_PreRender(sender As Object, e As System.EventArgs) Handles rgReportFrequencies.PreRender
        If l_Report_Frq = "" Then
            If rgReportFrequencies.MasterTableView.Items.Count <> 0 And rgReportFrequencies.MasterTableView.IsItemInserted <> True Then
                If rgReportFrequencies.SelectedIndexes.Count = 0 And rgReportFrequencies.EditIndexes.Count = 0 Then
                    rgReportFrequencies.SelectedIndexes.Add(0)
                    rgReportFrequencies.MasterTableView.Items(0).Selected = True
                    rgReportFrequencies.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgReportFrequencies.MasterTableView.FindItemByKeyValue("SCH_RPT_FRQ_ID", Convert.ToInt32(l_Report_Frq)) IsNot Nothing Then
                rgReportFrequencies.MasterTableView.FindItemByKeyValue("SCH_RPT_FRQ_ID", Convert.ToInt32(l_Report_Frq)).Selected = True
            End If
        End If
        '' To show & hide filter
        If rgReportFrequencies.AllowFilteringByColumn Then
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReportFrequencies.AllowFilteringByColumn Then
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReportFrequencies.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Admin_ReportFrequencies_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
