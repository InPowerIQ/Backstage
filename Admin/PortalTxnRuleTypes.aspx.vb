'========================================================================
' Purpose : To manage Portal Transaction Type Rules and its values
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
''  Kalaiselvi         30-Dec-2014     Initial 

''  Sethupathi          10-08-15       To Create Model
''  Sethu               03-Nov-2015    To implement the Filter function
''  Sridevi K R         28-Jun-2016    Revisit
''=======================================================================
''Grid Used
'' 1. rgPortalTxnsTypes      - EntityDataSource - edsPortalTxnTypes
'' 2. rgPortalTxnRuleTypes   - EntityDataSource - edsPortalTxnRuleTypes
'' 3. rgPortalTxnRuleValues  - EntityDataSource - edsPortalTxnRuleValues
''
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_PortalTxnRuleTypes
    Inherits System.Web.UI.Page
    Dim dataItem As GridDataItem
    Dim editItem As GridEditableItem
    Dim cmdItem As GridCommandItem
    Dim l_connstr As New ConnString
    Dim l_portTxnRulTyp As String
    Dim l_portTxnRulval As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPortalTxnRuleTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        edsPortalTxnRuleValues.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
        edsPortalTxnTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")

    End Sub

    Protected Sub rgPortalTxnsTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortalTxnsTypes.ItemCommand
        If e.CommandName = "RowClick" Then
            rgPortalTxnRuleTypes.Rebind()
            rgPortalTxnRuleValues.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPortalTxnsTypes.AllowFilteringByColumn = True
            TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgPortalTxnsTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortalTxnsTypes.AllowFilteringByColumn = False
            PortalTxnRulTyp(rgPortalTxnsTypes)
            TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgPortalTxnsTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PortalTxnRulTyp(rgPortalTxnsTypes)
            rgPortalTxnsTypes.Rebind()
            rgPortalTxnsTypes.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgPortalTxnsTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgPortalTxnsTypes.PreRender
        If rgPortalTxnsTypes.MasterTableView.Items.Count <> 0 And rgPortalTxnsTypes.SelectedIndexes.Count = 0 And rgPortalTxnsTypes.EditIndexes.Count = 0 And Not rgPortalTxnsTypes.MasterTableView.IsItemInserted Then
            rgPortalTxnsTypes.SelectedIndexes.Add(0)
            rgPortalTxnsTypes.MasterTableView.Items(0).Selected = True
            rgPortalTxnsTypes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            rgPortalTxnRuleTypes.Rebind()
            rgPortalTxnRuleValues.Rebind()
        End If

        If rgPortalTxnsTypes.EditItems.Count <> 0 Then
            rgPortalTxnsTypes.SelectedIndexes.Add(rgPortalTxnsTypes.EditItems.Item(0).ItemIndex)
            rgPortalTxnsTypes.MasterTableView.Items(rgPortalTxnsTypes.EditItems.Item(0).ItemIndex).Selected = True
            rgPortalTxnRuleTypes.Rebind()
            rgPortalTxnRuleValues.Rebind()
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPortalTxnsTypes.AllowFilteringByColumn Then
                TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).Text = "Hide Filter"
                TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPortalTxnsTypes.AllowFilteringByColumn Then
                TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnTypesShwFiltr"), LinkButton).Text = "Show Filter"
                TryCast(rgPortalTxnsTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPrtTxnTypesClrFiltr"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub edsPortalTxnTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortalTxnTypes.Selecting
        If rgPortalTxnsTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortalTxnsTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPortalTxnRuleTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalTxnRuleTypes.Inserted
        If e.Exception Is Nothing Then
            l_portTxnRulTyp = DirectCast(e.Entity, AdminPortalModel.PORTAL_TXN_RULE_TYPES).PORT_TXN_RUL_TYP_ID
        End If
    End Sub

    Protected Sub edsPortalTxnRuleTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalTxnRuleTypes.Updated
        If e.Exception Is Nothing Then
            l_portTxnRulTyp = DirectCast(e.Entity, AdminPortalModel.PORTAL_TXN_RULE_TYPES).PORT_TXN_RUL_TYP_ID
        End If
    End Sub

    Protected Sub edsPortalTxnRuleTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortalTxnRuleTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPortalTxnRuleTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortalTxnRuleTypes, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.PORT_TXN_TYPE_ID=" & If(rgPortalTxnsTypes.SelectedValue Is Nothing, "0", rgPortalTxnsTypes.SelectedValue)
    End Sub

    'To checking the trim funtion for inserting and updating
    Protected Sub edsPortalTxnRuleTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_PortalTxnRuleTypes = TryCast(e.Entity, AdminPortalModel.PORTAL_TXN_RULE_TYPES)
        If l_PortalTxnRuleTypes IsNot Nothing Then
            l_PortalTxnRuleTypes.DESCRIPTION = l_PortalTxnRuleTypes.DESCRIPTION.Trim
            l_PortalTxnRuleTypes.PORT_TXN_RUL_TYP_CODE = l_PortalTxnRuleTypes.PORT_TXN_RUL_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgPortalTxnRuleTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortalTxnRuleTypes.ItemCommand
        Dim chkValueReqFlag As CheckBox = DirectCast(e.Item.FindControl("chkValueReqFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsPortalTxnRuleTypes.InsertParameters("VALUE_REQUIRED_FLAG").DefaultValue = IIf(chkValueReqFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsPortalTxnRuleTypes.UpdateParameters("VALUE_REQUIRED_FLAG").DefaultValue = IIf(chkValueReqFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "RowClick" Then
            l_portTxnRulval = ""
            rgPortalTxnRuleValues.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPortalTxnRuleTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgPortalTxnRuleTypes.ClientSettings.EnablePostBackOnRowClick = False
            rgPortalTxnRuleValues.Rebind()
        Else
            rgPortalTxnRuleTypes.ClientSettings.Selecting.AllowRowSelect = True
            rgPortalTxnRuleTypes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_portTxnRulTyp = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_TXN_RUL_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            l_portTxnRulTyp = ""
        End If

        If e.CommandName = "RebindGrid" Then
            rgPortalTxnRuleTypes.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgPortalTxnRuleTypes.AllowFilteringByColumn = False
            PortalTxnRulTyp(rgPortalTxnRuleTypes)
            rgPortalTxnRuleTypes.MasterTableView.ClearSelectedItems()
            rgPortalTxnRuleValues.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPortalTxnRuleTypes.AllowFilteringByColumn = True
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgPortalTxnRuleTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortalTxnRuleTypes.AllowFilteringByColumn = False
            PortalTxnRulTyp(rgPortalTxnRuleTypes)
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgPortalTxnRuleTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PortalTxnRulTyp(rgPortalTxnRuleTypes)
            rgPortalTxnRuleTypes.Rebind()
            rgPortalTxnRuleTypes.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub PortalTxnRulTyp(ByVal filtergrid As RadGrid)
        For Each PortTxnRulCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortTxnRulCol Is GridColumn Then
                PortTxnRulCol.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPortalTxnRuleTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPortalTxnRuleTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            dataItem = TryCast(e.Item, GridDataItem)
            cmdItem = TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If rgPortalTxnRuleTypes.EditIndexes.Count > 0 Or rgPortalTxnRuleTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditEligibilityRules").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteEligibilityRule").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add new record button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPrtTxnRulTypClrFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Rule : " + DataBinder.Eval(e.Item.DataItem, "PORT_TXN_RUL_TYP_CODE".ToString)
                DirectCast(cmdItem.FindControl("lnkPrtTxnRulTypClrFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPortalTxnRuleTypes.MasterTableView.IsItemInserted Then
            editItem = DirectCast(e.Item, GridEditableItem)
            TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPortalTxnRuleTypes.MasterTableView.IsItemInserted Then
            editItem = DirectCast(e.Item, GridEditableItem)
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgPortalTxnRuleTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPortalTxnRuleTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortalTxnRuleTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPortalTxnRuleTypes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.KeepInInsertMode = True
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortalTxnRuleTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPortalTxnRuleTypes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.KeepInEditMode = True
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortalTxnRuleTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgPortalTxnRuleTypes.PreRender
        If l_portTxnRulTyp = "" Then
            If rgPortalTxnRuleTypes.MasterTableView.Items.Count > 0 And rgPortalTxnRuleTypes.SelectedIndexes.Count = 0 And rgPortalTxnRuleTypes.EditIndexes.Count = 0 And Not rgPortalTxnRuleTypes.MasterTableView.IsItemInserted Then
                rgPortalTxnRuleTypes.SelectedIndexes.Add(0)
                rgPortalTxnRuleTypes.MasterTableView.Items(0).Selected = True
                rgPortalTxnRuleTypes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPortalTxnRuleTypes.MasterTableView.FindItemByKeyValue("PORT_TXN_RUL_TYP_ID", Convert.ToInt32(l_portTxnRulTyp)) IsNot Nothing Then
                rgPortalTxnRuleTypes.MasterTableView.FindItemByKeyValue("PORT_TXN_RUL_TYP_ID", Convert.ToInt32(l_portTxnRulTyp)).Selected = True
            End If
        End If

        If rgPortalTxnRuleTypes.EditItems.Count <> 0 Then
            rgPortalTxnRuleTypes.SelectedIndexes.Add(rgPortalTxnRuleTypes.EditItems.Item(0).ItemIndex)
            rgPortalTxnRuleTypes.MasterTableView.Items(rgPortalTxnRuleTypes.EditItems.Item(0).ItemIndex).Selected = True
        End If

        If rgPortalTxnRuleTypes.MasterTableView.Items.Count = 0 Or rgPortalTxnRuleTypes.MasterTableView.IsItemInserted Then
            rgPortalTxnRuleValues.Rebind()
        End If

        If rgPortalTxnRuleTypes.AllowFilteringByColumn Then
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPortalTxnRuleTypes.AllowFilteringByColumn Then
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalTxnRuleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPrtTxnRulTypClrFiltr"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPortalTxnRuleValues_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalTxnRuleValues.Inserted
        If e.Exception Is Nothing Then
            l_portTxnRulval = DirectCast(e.Entity, AdminPortalModel.PORTAL_TXN_RULE_VALUES).PORT_RUL_VAL_ID
        End If
    End Sub

    Protected Sub edsPortalTxnRuleValues_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalTxnRuleValues.Updated
        If e.Exception Is Nothing Then
            l_portTxnRulval = DirectCast(e.Entity, AdminPortalModel.PORTAL_TXN_RULE_VALUES).PORT_RUL_VAL_ID
        End If
    End Sub

    Protected Sub edsPortalTxnRuleValues_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsPortalTxnRuleValues.Selected
        edsPortalTxnRuleValues.Where = ""
    End Sub

    Protected Sub edsPortalTxnRuleValues_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortalTxnRuleValues.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPortalTxnRuleValues.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortalTxnRuleValues, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.PORT_TXN_RUL_TYP_ID=" & If(rgPortalTxnRuleTypes.SelectedValue Is Nothing, "0", rgPortalTxnRuleTypes.SelectedValue)
    End Sub

    'To checking the trim funtion for inserting and updating
    Protected Sub edsPortalTxnRuleValues_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_PortalTxnRuleValues = TryCast(e.Entity, AdminPortalModel.PORTAL_TXN_RULE_VALUES)
        If l_PortalTxnRuleValues IsNot Nothing Then
            l_PortalTxnRuleValues.ALLOWED_RUL_VALUE = l_PortalTxnRuleValues.ALLOWED_RUL_VALUE.Trim
        End If
    End Sub

    Protected Sub rgPortalTxnRuleValues_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortalTxnRuleValues.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_portTxnRulval = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_RUL_VAL_ID").ToString
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "RebindGrid" Or e.CommandName = "Delete" Then
            l_portTxnRulval = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgPortalTxnRuleValues.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPortalTxnRuleTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPortalTxnRuleValues.AllowFilteringByColumn = False
            PortalTxnRulTyp(rgPortalTxnRuleValues)
            rgPortalTxnRuleValues.MasterTableView.ClearSelectedItems()
            rgPortalTxnRuleValues.Rebind()
        End If

        'If e.CommandName = "PerformInsert" Then
        '    edsPortalTxnRuleValues.InsertParameters("PORT_RUL_VAL_SEQ").DefaultValue = TryCast(e.Item.FindControl("rntbPortalTxnRuleValueSeq"), RadNumericTextBox).Text
        'End If

        If e.CommandName = "ShowFilter" Then
            rgPortalTxnRuleValues.AllowFilteringByColumn = True
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgPortalTxnRuleTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortalTxnRuleValues.AllowFilteringByColumn = False
            PortalTxnRulTyp(rgPortalTxnRuleValues)
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgPortalTxnRuleTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PortalTxnRulTyp(rgPortalTxnRuleTypes)
            rgPortalTxnRuleValues.Rebind()
            rgPortalTxnRuleValues.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgPortalTxnRuleValues_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPortalTxnRuleValues.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            dataItem = TryCast(e.Item, GridDataItem)
            cmdItem = TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If e.Item.IsInEditMode Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkInsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkInsBtn.Text = "Edit Value: " & DataBinder.Eval(e.Item.DataItem, "ALLOWED_RUL_VALUE").ToString
                lnkInsBtn.Style.Add("Cursor", "default")
                lnkInsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAdmPrtTxnValuesClrFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).Visible = False
            End If

            If rgPortalTxnRuleValues.EditIndexes.Count > 0 Or rgPortalTxnRuleValues.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditAllowedValues").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteAllowedValues").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkInsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkInsBtn.Text = "Add Allowed Value"
                lnkInsBtn.Style.Add("Cursor", "default")
                lnkInsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAdmPrtTxnValuesClrFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).Visible = False
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPortalTxnRuleValues.MasterTableView.IsItemInserted Then
            editItem = DirectCast(e.Item, GridEditableItem)
            TryCast(editItem.FindControl("rntbPortalTxnRuleValueSeq"), RadNumericTextBox).Text = 0
            TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPortalTxnRuleValues.MasterTableView.IsItemInserted Then
            editItem = DirectCast(e.Item, GridEditableItem)
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Protected Sub rgPortalTxnRuleValues_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPortalTxnRuleValues.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortalTxnRuleValues_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPortalTxnRuleValues.ItemInserted
        If e.Exception IsNot Nothing Then
            e.KeepInInsertMode = True
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPortalTxnRuleValues_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPortalTxnRuleValues.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.KeepInEditMode = True
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgPortalTxnsTypes.MasterTableView.GetColumn("PORT_TXN_TYPE_CODE").CurrentFilterValue = "" Then
            rgPortalTxnsTypes.MasterTableView.GetColumn("PORT_TXN_TYPE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPortalTxnsTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPortalTxnsTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPortalTxnRuleTypes.MasterTableView.GetColumn("PORT_TXN_RUL_TYP_SEQ").CurrentFilterValue = "" Then
            rgPortalTxnRuleTypes.MasterTableView.GetColumn("PORT_TXN_RUL_TYP_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPortalTxnRuleTypes.MasterTableView.GetColumn("PORT_TXN_RUL_TYP_CODE").CurrentFilterValue = "" Then
            rgPortalTxnRuleTypes.MasterTableView.GetColumn("PORT_TXN_RUL_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPortalTxnRuleTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPortalTxnRuleTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPortalTxnRuleValues.MasterTableView.GetColumn("PORT_RUL_VAL_SEQ").CurrentFilterValue = "" Then
            rgPortalTxnRuleValues.MasterTableView.GetColumn("PORT_RUL_VAL_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPortalTxnRuleValues.MasterTableView.GetColumn("ALLOWED_RUL_VALUE").CurrentFilterValue = "" Then
            rgPortalTxnRuleValues.MasterTableView.GetColumn("ALLOWED_RUL_VALUE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgPortalTxnRuleValues_PreRender(sender As Object, e As System.EventArgs) Handles rgPortalTxnRuleValues.PreRender
        If l_portTxnRulval = "" Then
            If rgPortalTxnRuleValues.MasterTableView.Items.Count > 0 And rgPortalTxnRuleValues.EditItems.Count = 0 And rgPortalTxnRuleValues.SelectedIndexes.Count = 0 And rgPortalTxnRuleValues.MasterTableView.IsItemInserted <> True Then
                rgPortalTxnRuleValues.SelectedIndexes.Add(0)
                rgPortalTxnRuleValues.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgPortalTxnRuleValues.MasterTableView.FindItemByKeyValue("PORT_RUL_VAL_ID", Convert.ToInt32(l_portTxnRulval)) IsNot Nothing Then
                rgPortalTxnRuleValues.MasterTableView.FindItemByKeyValue("PORT_RUL_VAL_ID", Convert.ToInt32(l_portTxnRulval)).Selected = True
            End If
        End If

        If rgPortalTxnRuleValues.AllowFilteringByColumn Then
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPortalTxnRuleValues.AllowFilteringByColumn Then
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortTxnValueShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalTxnRuleValues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPrtTxnValuesClrFiltr"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
