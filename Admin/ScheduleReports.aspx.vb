'=====================================================================================
'' Purpose : To Create Scheduled Reports with Allowed Frequencies.

''   Who                    When                What  
'' ----------            -----------           -------
''  Yogesh               20-Nov-2014           Initial
''  Ramsekar             16-Sep-2015           Added OnClientKeyPressing for ComboBox 
''  Sethupathi           08-oct-2015           AdminScheduleModel
''  Freeda               14-sep-2016           To add StyleSheet   
''  Haris                28-Jan-2020           Added two columns (Trdx Name and Calling Type) and rename (Name) into (RDF Name)
''  Monica V K           06-Aug-2020           Added two columns (Allow PDF? and Allow EXCEL?)
'======================================================================================
'' Grid Used 
'' 1.rgScheduleReports  - EntityDataSource  - edsScheduleReports , edsReportServers
'' 2.rgAlloeFrq       - EntityDataSource  - edsFrequency , edsSchRepAllowFreq
''
'=======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Admin_ScheduleReports
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim repid As String = ""
    Dim repallfrqid As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsScheduleReports.ConnectionString = l_connstr.GetConnString(Session("userName"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
        edsFrequency.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
        edsReportServers.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
        edsSchRepAllowFreq.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminScheduleModel")
        hfRowSelect.Value = ""
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgScheduleReports.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(7).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(8).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(9).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgScheduleReports.Columns(10).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAlloeFrq.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAlloeFrq.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each HCCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf HCCol Is GridTemplateColumn Then
                Dim HCClumn As GridTemplateColumn = TryCast(HCCol, GridTemplateColumn)
                HCClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub rgScheduleReports_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgScheduleReports.PreRender
        If repid = "" Then
            If rgScheduleReports.Items.Count > 0 And rgScheduleReports.EditIndexes.Count = 0 And rgScheduleReports.SelectedIndexes.Count = 0 And Not rgScheduleReports.MasterTableView.IsItemInserted Then
                rgScheduleReports.SelectedIndexes.Add(0)
                rgScheduleReports.MasterTableView.Items(0).Selected = True
                rgScheduleReports.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgScheduleReports.MasterTableView.FindItemByKeyValue("REPORT_ID", Convert.ToInt32(repid)) IsNot Nothing Then
                rgScheduleReports.MasterTableView.FindItemByKeyValue("REPORT_ID", Convert.ToInt32(repid)).Selected = True
            End If
        End If

        If rgScheduleReports.EditItems.Count <> 0 Then
            rgScheduleReports.SelectedIndexes.Add(rgScheduleReports.EditItems.Item(0).ItemIndex)
            rgScheduleReports.MasterTableView.Items(rgScheduleReports.EditItems.Item(0).ItemIndex).Selected = True
            rgScheduleReports.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgScheduleReports.AllowFilteringByColumn Then
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgScheduleReports.AllowFilteringByColumn Then
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsClearFilter"), LinkButton).Visible = False
        End If

        If rgScheduleReports.MasterTableView.Items.Count = 0 Then
            rgAlloeFrq.Rebind()
        End If
    End Sub

    Protected Sub rgScheduleReports_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgScheduleReports.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim rgScheduleReports As RadGrid = TryCast(sender, RadGrid)
        Dim cbSecureEmail As CheckBox = DirectCast(e.Item.FindControl("cbSecureEmail"), CheckBox)
        Dim cbPdf As CheckBox = DirectCast(e.Item.FindControl("cbPdf"), CheckBox)
        Dim cbExcel As CheckBox = DirectCast(e.Item.FindControl("cbExcel"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsScheduleReports.InsertParameters("SECURE_EMAIL_FLAG").DefaultValue = IIf(cbSecureEmail.Checked = True, "Y", "N")
            edsScheduleReports.InsertParameters("ALLOW_PDF_FLAG").DefaultValue = IIf(cbPdf.Checked = True, "Y", "N")
            edsScheduleReports.InsertParameters("ALLOW_EXCEL_FLAG").DefaultValue = IIf(cbExcel.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsScheduleReports.UpdateParameters("SECURE_EMAIL_FLAG").DefaultValue = IIf(cbSecureEmail.Checked = True, "Y", "N")
            edsScheduleReports.UpdateParameters("ALLOW_PDF_FLAG").DefaultValue = IIf(cbPdf.Checked = True, "Y", "N")
            edsScheduleReports.UpdateParameters("ALLOW_EXCEL_FLAG").DefaultValue = IIf(cbExcel.Checked = True, "Y", "N")
        ElseIf e.CommandName = "ShowFilter" Then
            rgScheduleReports.AllowFilteringByColumn = True
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgScheduleReports.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgScheduleReports.AllowFilteringByColumn = False
            ClearFilter(rgScheduleReports)
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkScheduleReportsShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgScheduleReports.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgScheduleReports)
            rgScheduleReports.Rebind()
            rgScheduleReports.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgScheduleReports.ClientSettings.Selecting.AllowRowSelect = False
            rgScheduleReports.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgScheduleReports.ClientSettings.Selecting.AllowRowSelect = True
            rgScheduleReports.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "InitInsert" Then
            rgScheduleReports.AllowFilteringByColumn = False
            rgScheduleReports.MasterTableView.ClearSelectedItems()
            ClearFilter(rgScheduleReports)
            rgAlloeFrq.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            repid = ""
            rgAlloeFrq.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                repid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REPORT_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            repid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "Yes"
        End If

    End Sub

    Protected Sub rgScheduleReports_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgScheduleReports.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgScheduleReports.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgScheduleReports.EditIndexes.Count > 0 Or rgScheduleReports.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("SchReptEditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("SchReptDelCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkScheduleReportsCmdItmTxt"), LinkButton).Text = "Edit Schedule Report : " + DataBinder.Eval(e.Item.DataItem, "REPORT_CODE").ToString
                DirectCast(cmditem.FindControl("lnkScheduleReportsShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkScheduleReportsClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkScheduleReportsShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkScheduleReportsClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgScheduleReports.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbType As RadTextBox = TryCast(item("REPORT_CODE").FindControl("rtbType"), RadTextBox)
                rtbType.Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 11
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgScheduleReports.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbType As RadTextBox = TryCast(item("REPORT_CODE").FindControl("rtbType"), RadTextBox)
            rtbType.Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 11
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 12
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub
    Protected Sub rgScheduleReports_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgScheduleReports.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgScheduleReports_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgScheduleReports.ItemInserted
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

    Protected Sub rgScheduleReports_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgScheduleReports.ItemUpdated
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
    Protected Sub edsScheduleReports_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsScheduleReports.Inserted, edsScheduleReports.Updated
        If e.Exception Is Nothing Then
            repid = DirectCast(e.Entity, AdminScheduleModel.SCHEDULED_REPORTS).REPORT_ID
        End If
    End Sub
    Protected Sub rgAlloeFrq_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAlloeFrq.PreRender

        If repallfrqid = "" Then
            If rgAlloeFrq.Items.Count > 0 And rgAlloeFrq.EditIndexes.Count = 0 And Not rgAlloeFrq.MasterTableView.IsItemInserted And rgAlloeFrq.SelectedIndexes.Count = 0 Then
                rgAlloeFrq.Items(0).Selected = True
                rgAlloeFrq.SelectedIndexes.Add(0)
                rgAlloeFrq.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAlloeFrq.MasterTableView.FindItemByKeyValue("REP_ALL_FRQ_ID", Convert.ToInt32(repallfrqid)) IsNot Nothing Then
                rgAlloeFrq.MasterTableView.FindItemByKeyValue("REP_ALL_FRQ_ID", Convert.ToInt32(repallfrqid)).Selected = True
            End If

        End If


        If rgAlloeFrq.AllowFilteringByColumn Then
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAlloeFrq.AllowFilteringByColumn Then
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAlloeFrq_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAlloeFrq.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgAlloeFrq.AllowFilteringByColumn = True
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAlloeFrq.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAlloeFrq.AllowFilteringByColumn = False
            ClearFilter(rgAlloeFrq)
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAlloeFrqShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAlloeFrq.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgAlloeFrq)
            rgAlloeFrq.Rebind()
            rgAlloeFrq.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRowSelect.Value = "Yes"
        End If

        If e.CommandName = "InitInsert" Then
            rgAlloeFrq.AllowFilteringByColumn = False
            ClearFilter(rgAlloeFrq)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                repallfrqid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REP_ALL_FRQ_ID").ToString()
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            repallfrqid = ""
        End If
    End Sub

    Protected Sub rgAlloeFrq_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAlloeFrq.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAlloeFrq.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgAlloeFrq.EditIndexes.Count > 0 Or rgAlloeFrq.MasterTableView.IsItemInserted Then
                Dim ImgEdit As ImageButton = TryCast(dataitem("AllowFrqEditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    ImgEdit.Visible = False
                    TryCast(dataitem("AllowFrqDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAlloeFrqCmdItmTxt"), LinkButton).Text = "Edit Allowed Frequency : " + DataBinder.Eval(e.Item.DataItem, "SCH_RPT_FREQUENCIES.FREQUENCY").ToString
                DirectCast(cmditem.FindControl("lnkAlloeFrqShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAlloeFrqClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAlloeFrqShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAlloeFrqClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAlloeFrq.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbFrequency As RadComboBox = TryCast(item("SCH_RPT_FREQUENCIES.FREQUENCY").FindControl("rcbFrequency"), RadComboBox)
                rcbFrequency.Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAlloeFrq.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbFrequency As RadComboBox = TryCast(item("SCH_RPT_FREQUENCIES.FREQUENCY").FindControl("rcbFrequency"), RadComboBox)
                rcbFrequency.Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If

    End Sub
    Protected Sub rgAlloeFrq_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAlloeFrq.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAlloeFrq_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAlloeFrq.ItemInserted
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

    Protected Sub rgAlloeFrq_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAlloeFrq.ItemUpdated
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
    Protected Sub edsSchRepAllowFreq_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSchRepAllowFreq.Inserted, edsSchRepAllowFreq.Updated
        If e.Exception Is Nothing Then
            repallfrqid = DirectCast(e.Entity, AdminScheduleModel.SCH_REP_ALLOWED_FREQUENCIES).REP_ALL_FRQ_ID
        End If
    End Sub

    Protected Sub edsSchRepAllowFreq_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSchRepAllowFreq.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAlloeFrq.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAlloeFrq, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " it.REPORT_ID= " & If(rgScheduleReports.SelectedValue Is Nothing, "0", rgScheduleReports.SelectedValue)
    End Sub
    Protected Sub edsScheduleReports_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsScheduleReports.Selecting
        If rgScheduleReports.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgScheduleReports, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
