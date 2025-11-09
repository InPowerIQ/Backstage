''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdEarnSet)
''
''================================================================================================================================
''
''Modification History:
''
''
'' Who              When           What
'' --------        ---------        -------
''
'' Uma             20-Aug-15        Fixed issues alignments
''
'' Palani          05-Oct-15        Added new model PayBillEarnSetModel and removed PayrollModel for performance issue.
''
'' Ramsekar        16-Mar-15        Dropdown Alignment Issue fixed. Remove unwanted codes.
''
'' Yogesh R       11-May-16         Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
''
'' Shabitha S     08-Nov-16         Fixed issue for Grid Height according to browser window height.  
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucPayrollEarningSet
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim EDkey, ESkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsCliEarningSet.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")
        edsCliEarnSetDetails.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayBillEarnSetModel")
        sdsClientsEarnings.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayTimeCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        hfESSaveChanges.Value = ""
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        rgEarningSets.MasterTableView.Columns.FindByUniqueName("EditEarningSets").Visible = False
        rgEarningSets.MasterTableView.Columns.FindByUniqueName("DeleteEarningSets").Visible = False

        rgEarningSetDetails.MasterTableView.Columns.FindByUniqueName("EditEarningSetDetails").Visible = False
        rgEarningSetDetails.MasterTableView.Columns.FindByUniqueName("DeleteEarningSetDetails").Visible = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEarningSets.MasterTableView.GetColumn("CLI_EAR_SET_CODE").CurrentFilterValue = "" Then
            rgEarningSets.MasterTableView.GetColumn("CLI_EAR_SET_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarningSets.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEarningSets.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgEarningSetDetails.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterValue = "" Then
            rgEarningSetDetails.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEarningSetDetails.MasterTableView.GetColumn("CLIENT_EARNINGS.CLIENT_EARNING_DESC").CurrentFilterValue = "" Then
            rgEarningSetDetails.MasterTableView.GetColumn("CLIENT_EARNINGS.CLIENT_EARNING_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub ClearFilterFunction(ByVal filtergrid As RadGrid)
        For Each GridCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf GridCol Is GridTemplateColumn Then
                Dim TemplaClmn As GridTemplateColumn = TryCast(GridCol, GridTemplateColumn)
                TemplaClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEarningSets_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEarningSets.PreRender

        If ESkey = "" Then
            If rgEarningSets.MasterTableView.Items.Count <> 0 And rgEarningSets.SelectedItems.Count = 0 And Not rgEarningSets.MasterTableView.IsItemInserted And rgEarningSets.EditIndexes.Count = 0 Then
                rgEarningSets.Items(0).Selected = True
                rgEarningSets.SelectedIndexes.Add(0)
                rgEarningSets.Items(0).FireCommandEvent("RowClick", "")
                rgEarningSetDetails.Rebind()
            End If
        Else
            If rgEarningSets.MasterTableView.FindItemByKeyValue("CLI_EARN_SET_ID", Convert.ToInt32(ESkey)) IsNot Nothing Then
                rgEarningSets.MasterTableView.FindItemByKeyValue("CLI_EARN_SET_ID", Convert.ToInt32(ESkey)).Selected = True
                rgEarningSets.MasterTableView.FindItemByKeyValue("CLI_EARN_SET_ID", Convert.ToInt32(ESkey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgEarningSets.EditIndexes.Count = 1 Or rgEarningSets.MasterTableView.IsItemInserted Then
            rgEarningSets.ClientSettings.Selecting.AllowRowSelect = False
            rgEarningSets.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgEarningSets.ClientSettings.Selecting.AllowRowSelect = True
            rgEarningSets.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgEarningSets.MasterTableView.IsItemInserted Or rgEarningSets.MasterTableView.Items.Count = 0 Then
            rgEarningSetDetails.Rebind()
        End If

        If rgEarningSets.AllowFilteringByColumn Then
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEarningSets.AllowFilteringByColumn Then
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgEarningSets, "Earning Sets")
        End If

    End Sub

    Protected Sub rgEarningSets_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEarningSets.ItemCommand

        If e.CommandName = "RowClick" Then
            ESkey = ""
            rgEarningSetDetails.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfESSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfESSaveChanges.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgEarningSets.AllowFilteringByColumn = False
            ClearFilterFunction(rgEarningSets)
            rgEarningSets.MasterTableView.ClearSelectedItems()
            rgEarningSets.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                ESkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_EARN_SET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ESkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgEarningSets.AllowFilteringByColumn = True
            ClearFilterFunction(rgEarningSets)
            rgEarningSets.Rebind()
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEarningSets.AllowFilteringByColumn = False
            rgEarningSets.Rebind()
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgEarningSets)
        End If

    End Sub

    Protected Sub rgEarningSets_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEarningSets.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEarningSets.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgEarningSets.EditIndexes.Count > 0 Or rgEarningSets.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditEarningSets").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteEarningSets").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Earning Set: " + DataBinder.Eval(e.Item.DataItem, "CLI_EAR_SET_CODE").ToString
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEarningSets.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CLI_EAR_SET_CODE").FindControl("rtbCliEarSetCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEarningSets.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CLI_EAR_SET_CODE").FindControl("rtbCliEarSetCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub edsCliEarningSet_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCliEarningSet.Inserted
        If e.Exception Is Nothing Then
            ESkey = DirectCast(e.Entity, PayBillEarnModel.CLI_EARN_SET).CLI_EARN_SET_ID
        End If
    End Sub

    Protected Sub edsCliEarningSet_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCliEarningSet.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEarningSets.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgEarningSets, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdEarnSet.Value = "", "0", hfPayInfoIdEarnSet.Value)
    End Sub

    Protected Sub rgEarningSets_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEarningSets.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarningSets_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEarningSets.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfESSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgEarningSets_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEarningSets.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfESSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgEarningSetDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEarningSetDetails.PreRender
        If Request("Context") = "View" Then
            BindViewPage(rgEarningSetDetails, "Earning Set Details")
        End If

        If EDkey = "" Then
            If rgEarningSetDetails.Items.Count > 0 And rgEarningSetDetails.EditIndexes.Count = 0 And Not rgEarningSetDetails.MasterTableView.IsItemInserted And rgEarningSetDetails.SelectedIndexes.Count = 0 Then
                rgEarningSetDetails.Items(0).Selected = True
                rgEarningSetDetails.SelectedIndexes.Add(0)
            End If
        Else
            If rgEarningSetDetails.MasterTableView.FindItemByKeyValue("CLI_EARN_SET_DET_ID", Convert.ToInt32(EDkey)) IsNot Nothing Then
                rgEarningSetDetails.MasterTableView.FindItemByKeyValue("CLI_EARN_SET_DET_ID", Convert.ToInt32(EDkey)).Selected = True
            End If
        End If

        If rgEarningSetDetails.MasterTableView.IsItemInserted Or rgEarningSetDetails.EditIndexes.Count = 1 Then
            rgEarningSetDetails.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEarningSetDetails.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgEarningSetDetails.AllowFilteringByColumn Then
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEarningSetDetails.AllowFilteringByColumn Then
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgEarningSetDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEarningSetDetails.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EDkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_EARN_SET_DET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EDkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgEarningSetDetails.AllowFilteringByColumn = True
            ClearFilterFunction(rgEarningSetDetails)
            rgEarningSetDetails.Rebind()
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEarningSetDetails.AllowFilteringByColumn = False
            rgEarningSetDetails.Rebind()
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgEarningSetDetails)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfESSaveChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfESSaveChanges.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgEarningSetDetails.AllowFilteringByColumn = False
            ClearFilterFunction(rgEarningSetDetails)
            rgEarningSetDetails.MasterTableView.ClearSelectedItems()
        End If

    End Sub

    Protected Sub rgEarningSetDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEarningSetDetails.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEarningSetDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgEarningSetDetails.EditIndexes.Count > 0 Or rgEarningSetDetails.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditEarningSetDetails").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteEarningSetDetails").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Earning Set Detail "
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEarningSetDetails.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbEarningDesc As RadComboBox = TryCast(edititem("CLIENT_EARNINGS.CLIENT_EARNING_DESC").FindControl("rcbEarningDesc"), RadComboBox)
                rcbEarningDesc.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                TryCast(edititem("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").FindControl("rcbPayTimeCodes"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEarningSetDetails.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbEarningDesc As RadComboBox = TryCast(edititem("CLIENT_EARNINGS.CLIENT_EARNING_DESC").FindControl("rcbEarningDesc"), RadComboBox)
                rcbEarningDesc.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                TryCast(edititem("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").FindControl("rcbPayTimeCodes"), RadComboBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgEarningSetDetails_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEarningSetDetails.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEarningSetDetails_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEarningSetDetails.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfESSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub rgEarningSetDetails_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEarningSetDetails.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfESSaveChanges.Value = ""
        End If
    End Sub

    Protected Sub edsCliEarnSetDetails_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCliEarnSetDetails.Inserted
        If e.Exception Is Nothing Then
            EDkey = DirectCast(e.Entity, PayBillEarnModel.CLI_EARN_SET_DETAILS).CLI_EARN_SET_DET_ID
        End If
    End Sub

    Protected Sub edsCliEarnSetDetails_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsCliEarnSetDetails.Selected
        edsCliEarnSetDetails.Where = ""
    End Sub

    Protected Sub edsCliEarnSetDetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCliEarnSetDetails.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgEarningSetDetails.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgEarningSetDetails, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLI_EARN_SET_ID=" & If(rgEarningSets.SelectedValue Is Nothing, "0", rgEarningSets.SelectedValue)
    End Sub

    Protected Sub edsCliEarningSet_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCliEarningSet.Updated
        If e.Exception Is Nothing Then
            ESkey = DirectCast(e.Entity, PayBillEarnModel.CLI_EARN_SET).CLI_EARN_SET_ID
        End If
    End Sub

    Protected Sub edsCliEarnSetDetails_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCliEarnSetDetails.Updated
        If e.Exception Is Nothing Then
            EDkey = DirectCast(e.Entity, PayBillEarnModel.CLI_EARN_SET_DETAILS).CLI_EARN_SET_DET_ID
        End If
    End Sub
End Class
