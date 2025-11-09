''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdReports)
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
''--------        ---------        -------
''
''Uma             20-Aug-15        Fixed issues alignments
''
''Palani          05-Oct-15        Added new model PayBillEarnSetModel and removed PayrollModel.
''
''Ramsekar        07-Oct-15        Added edsCustomPayFieldSelList_selected.
''
''Palani          12-Nov-15        to fixed alignment problem in box type monitor and selection list grid run based on optional reporting.
''
''Yogesh R        18-Mar-16        Rework
''
''Shabitha        07-Nov-16        Fixed the issue in Grid Height for browser window Height.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Tools_Payroll_ucPayrollOptionalReporting
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim ORkey, SLkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientCustomPayFields.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")
        edsCustomPayFieldSelList.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")
        hfOpReprtSaveChanges.Value = ""
      
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")

        rgOptionalReporting.MasterTableView.Columns.FindByUniqueName("EditOptionalReporting").Visible = False
        rgOptionalReporting.MasterTableView.Columns.FindByUniqueName("DeleteOptionalReporting").Visible = False

        rgSelectionList.MasterTableView.Columns.FindByUniqueName("EditSelectionList").Visible = False
        rgSelectionList.MasterTableView.Columns.FindByUniqueName("DeleteSelectionList").Visible = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgOptionalReporting.MasterTableView.GetColumn("CUST_PAY_FLD_COLUMN_NAME").CurrentFilterValue = "" Then
            rgOptionalReporting.MasterTableView.GetColumn("CUST_PAY_FLD_COLUMN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgOptionalReporting.MasterTableView.GetColumn("CUST_PAY_FLD_NAME").CurrentFilterValue = "" Then
            rgOptionalReporting.MasterTableView.GetColumn("CUST_PAY_FLD_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgOptionalReporting.MasterTableView.GetColumn("CUST_PAY_FLD_TYPE").CurrentFilterValue = "" Then
            rgOptionalReporting.MasterTableView.GetColumn("CUST_PAY_FLD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgOptionalReporting.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgOptionalReporting.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgOptionalReporting.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue = "" Then
            rgOptionalReporting.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgSelectionList.MasterTableView.GetColumn("SEL_LIST_VALUE").CurrentFilterValue = "" Then
            rgSelectionList.MasterTableView.GetColumn("SEL_LIST_VALUE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub PayOptionReportClearFilterFunction(ByVal filtergrid As RadGrid)
        For Each GridCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf GridCol Is GridTemplateColumn Then
                Dim TemplaClmn As GridTemplateColumn = TryCast(GridCol, GridTemplateColumn)
                TemplaClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgOptionalReporting_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOptionalReporting.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgOptionalReporting, "Optional Reporting")
        End If

        If rgOptionalReporting.AllowFilteringByColumn Then
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgOptionalReporting.AllowFilteringByColumn Then
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If ORkey = "" Then
            If rgOptionalReporting.MasterTableView.Items.Count <> 0 And rgOptionalReporting.SelectedItems.Count = 0 And Not rgOptionalReporting.MasterTableView.IsItemInserted Then
                rgOptionalReporting.SelectedIndexes.Add(0)
                rgOptionalReporting.Items(0).Selected = True
                rgOptionalReporting.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgOptionalReporting.MasterTableView.FindItemByKeyValue("CUST_PAY_FLD_ID", Convert.ToInt32(ORkey)) IsNot Nothing Then
                rgOptionalReporting.MasterTableView.FindItemByKeyValue("CUST_PAY_FLD_ID", Convert.ToInt32(ORkey)).Selected = True
            End If
        End If

        If rgOptionalReporting.MasterTableView.Items.Count = 0 Then
            rgSelectionList.Rebind()
        End If

    End Sub

    Protected Sub rgOptionalReporting_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOptionalReporting.ItemCommand

        If e.CommandName = "InitInsert" Then
            rgOptionalReporting.AllowFilteringByColumn = False
            PayOptionReportClearFilterFunction(rgOptionalReporting)
            rgOptionalReporting.MasterTableView.ClearSelectedItems()
            rgSelectionList.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            SLkey = ""
            rgSelectionList.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ORkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CUST_PAY_FLD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ORkey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfOpReprtSaveChanges.Value = "yes"
            rgOptionalReporting.ClientSettings.Selecting.AllowRowSelect = False
            rgOptionalReporting.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Then
            hfOpReprtSaveChanges.Value = ""
        Else
            rgOptionalReporting.ClientSettings.Selecting.AllowRowSelect = True
            rgOptionalReporting.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgOptionalReporting.AllowFilteringByColumn = True
            PayOptionReportClearFilterFunction(rgOptionalReporting)
            rgOptionalReporting.Rebind()
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgOptionalReporting.AllowFilteringByColumn = False
            rgOptionalReporting.Rebind()
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            PayOptionReportClearFilterFunction(rgOptionalReporting)
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkOptionalActiveDraft As CheckBox = DirectCast(e.Item.FindControl("chkOptionalActiveDraft"), CheckBox)
            edsClientCustomPayFields.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(chkOptionalActiveDraft.Checked, "Y", "N")
            edsClientCustomPayFields.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(chkOptionalActiveDraft.Checked, "Y", "N")
        End If

    End Sub

    Protected Sub rgOptionalReporting_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOptionalReporting.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOptionalReporting.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgOptionalReporting.EditIndexes.Count > 0 Or rgOptionalReporting.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditOptionalReporting").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteOptionalReporting").Controls(0), ImageButton).Visible = False
                End If
            End If

           
            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Optional Reporting : " + DataBinder.Eval(e.Item.DataItem, "CUST_PAY_FLD_COLUMN_NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If


            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOptionalReporting.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CUST_PAY_FLD_COLUMN_NAME").FindControl("rtbCustPayFldColumnName"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOptionalReporting.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CUST_PAY_FLD_COLUMN_NAME").FindControl("rtbCustPayFldColumnName"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgOptionalReporting_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOptionalReporting.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOptionalReporting_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOptionalReporting.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfOpReprtSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgOptionalReporting_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOptionalReporting.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfOpReprtSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub edsClientCustomPayFields_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientCustomPayFields.Inserted
        If e.Exception Is Nothing Then
            ORkey = DirectCast(e.Entity, PayBillEarnModel.CLIENT_CUSTOM_PAY_FIELDS).CUST_PAY_FLD_ID
        End If
    End Sub

    Protected Sub edsClientCustomPayFields_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientCustomPayFields.Inserting
        Dim l_ColumnName = TryCast(e.Entity, PayBillEarnModel.CLIENT_CUSTOM_PAY_FIELDS)
        l_ColumnName.CUST_PAY_FLD_COLUMN_NAME = l_ColumnName.CUST_PAY_FLD_COLUMN_NAME.Trim.ToUpper
    End Sub

    Protected Sub edsClientCustomPayFields_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientCustomPayFields.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgOptionalReporting.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgOptionalReporting, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdOR.Value = "", "0", hfPayInfoIdOR.Value)
    End Sub

    Protected Sub edsCustomPayFieldSelList_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustomPayFieldSelList.Inserted
        If e.Exception Is Nothing Then
            SLkey = DirectCast(e.Entity, PayBillEarnModel.CUSTOM_PAY_FIELD_SEL_LIST).CUST_PAY_SEL_LIST_ID
        End If
    End Sub

    Protected Sub edsCustomPayFieldSelList_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsCustomPayFieldSelList.Selected
        edsCustomPayFieldSelList.Where = ""
    End Sub

    Protected Sub edsCustomPayFieldSelList_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCustomPayFieldSelList.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgSelectionList.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgSelectionList, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CUST_PAY_FLD_ID=" & If(rgOptionalReporting.SelectedValue Is Nothing, "0", rgOptionalReporting.SelectedValue)
    End Sub

    Protected Sub rgSelectionList_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSelectionList.PreRender
        If SLkey = "" Then
            If rgSelectionList.Items.Count > 0 And rgSelectionList.EditIndexes.Count = 0 And Not rgSelectionList.MasterTableView.IsItemInserted And rgSelectionList.SelectedIndexes.Count = 0 Then
                rgSelectionList.Items(0).Selected = True
                rgSelectionList.SelectedIndexes.Add(0)
            End If
        Else
            If rgSelectionList.MasterTableView.FindItemByKeyValue("CUST_PAY_SEL_LIST_ID", Convert.ToInt32(SLkey)) IsNot Nothing Then
                rgSelectionList.MasterTableView.FindItemByKeyValue("CUST_PAY_SEL_LIST_ID", Convert.ToInt32(SLkey)).Selected = True
            End If
        End If

        If rgSelectionList.AllowFilteringByColumn Then
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgSelectionList.AllowFilteringByColumn Then
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgSelectionList, "Selection List")
        End If

    End Sub

    Protected Sub rgSelectionList_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSelectionList.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                SLkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CUST_PAY_SEL_LIST_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            SLkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSelectionList.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSelectionList.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgSelectionList.AllowFilteringByColumn = True
            PayOptionReportClearFilterFunction(rgSelectionList)
            rgSelectionList.Rebind()
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSelectionList.AllowFilteringByColumn = False
            rgSelectionList.Rebind()
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            PayOptionReportClearFilterFunction(rgSelectionList)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfOpReprtSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfOpReprtSaveChanges.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgSelectionList.AllowFilteringByColumn = False
            PayOptionReportClearFilterFunction(rgSelectionList)
            rgSelectionList.MasterTableView.ClearSelectedItems()
            rgSelectionList.Rebind()
        End If

    End Sub

    Protected Sub rgSelectionList_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSelectionList.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSelectionList.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSelectionList.EditIndexes.Count > 0 Or rgSelectionList.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditSelectionList").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteSelectionList").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Selection List: " + DataBinder.Eval(e.Item.DataItem, "SEL_LIST_VALUE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If


            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSelectionList.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("SEL_LIST_VALUE").FindControl("rtbSetListValue"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSelectionList.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("SEL_LIST_VALUE").FindControl("rtbSetListValue"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgSelectionList_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSelectionList.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSelectionList_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSelectionList.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfOpReprtSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgSelectionList_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSelectionList.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfOpReprtSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub edsClientCustomPayFields_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientCustomPayFields.Updated
        If e.Exception Is Nothing Then
            ORkey = DirectCast(e.Entity, PayBillEarnModel.CLIENT_CUSTOM_PAY_FIELDS).CUST_PAY_FLD_ID
        End If
    End Sub

    Protected Sub edsCustomPayFieldSelList_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustomPayFieldSelList.Updated
        If e.Exception Is Nothing Then
            SLkey = DirectCast(e.Entity, PayBillEarnModel.CUSTOM_PAY_FIELD_SEL_LIST).CUST_PAY_SEL_LIST_ID
        End If
    End Sub
End Class
