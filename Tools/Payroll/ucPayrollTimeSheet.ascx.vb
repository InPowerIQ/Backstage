''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdWorkComp)
'' TryCast(ucPayrollGL.FindControl("hfPayInfoIdGL"), HiddenField).Value = hfPayrollid.Value
''
''================================================================================================================================
''
''Modification History:
''
'' Who              When           What
''--------        ---------        -------
''
''Saranya.K       13-Mar-15        Intial
''Bala            07-Oct-15        Added edsCustomPayFieldSelList_selected. 
''Uma             02-Nov-15        Made changes for filtering 
''Siddharth.R      13-Nov-15        Rad data form update problem fixed.
''Ramsekar.K      03-Mar-16        Alignment issue fixed.In Edit mode cancel not working - fixed. Implemented required field for
''                                 Min Hours Worked Day Column. 
'' Yogesh R       11-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
'' 
'' Vignesh Babu.S.S 02-Dec-16      To Set Grid Min Height
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucPayrollTimeSheet
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim l_IpAddress As String
    Dim l_Time_Code As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientIPAddresses.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        edsTimesheet.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        edsOTCalcPayTimeCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayLeaveWorkCompModel")
        sdsClientsEarnings.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsTimecode.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        rdfTimeSheet.IsItemInserted = False
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgTimeCodestoConsider.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterValue = "" Then
            rgTimeCodestoConsider.MasterTableView.GetColumn("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTimeCodestoConsider.MasterTableView.GetColumn("PAY_TIME_OT_CALC_SEQ").CurrentFilterValue = "" Then
            rgTimeCodestoConsider.MasterTableView.GetColumn("PAY_TIME_OT_CALC_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgAllowedIPAddress.MasterTableView.GetColumn("ALLOWED_IP_ADDRESS").CurrentFilterValue = "" Then
            rgAllowedIPAddress.MasterTableView.GetColumn("ALLOWED_IP_ADDRESS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAllowedIPAddress.MasterTableView.GetColumn("IP_ADDRESS_CHECK_METHOD").CurrentFilterValue = "" Then
            rgAllowedIPAddress.MasterTableView.GetColumn("IP_ADDRESS_CHECK_METHOD").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAllowedIPAddress.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgAllowedIPAddress.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAllowedIPAddress.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgAllowedIPAddress.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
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

    Protected Sub edsTimesheet_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTimesheet.Inserted
        If e.Exception Is Nothing Then
            hfTimeInfoID.Value = TryCast(e.Entity, PayLeaveWorkCompModel.CLIENT_TIMESHEET_INFO).CLIENT_TIME_INFO_ID
        End If
    End Sub

    Protected Sub edsTimesheet_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTimesheet.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdTimeSheet.Value = "", "0", hfPayInfoIdTimeSheet.Value)
    End Sub

    Protected Sub rgTimeCodestoConsider_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTimeCodestoConsider.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgTimeCodestoConsider.EditIndexes.Count > 0 Or rgTimeCodestoConsider.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditTimeCodes").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteTimeCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).Text = "Edit Time Code to Consider : " + DataBinder.Eval(e.Item.DataItem, "CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTmeCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTmeCodeClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton)
                DirectCast(cmditem.FindControl("lnkTmeCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTmeCodeClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTimeCodestoConsider.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CLIENT_PAY_TIME_CODES.CLIENT_PAY_TIME_DESC").FindControl("rcbTimeCode"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 33
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 34
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTimeCodestoConsider.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PAY_TIME_OT_CALC_SEQ").FindControl("rntbSeq"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 33
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 34
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkTimeConsItmTxt As LinkButton = DirectCast(cmdItem.FindControl("lnkTimeConsItmTxt"), LinkButton)
        lnkTimeConsItmTxt.Text = heading
        lnkTimeConsItmTxt.OnClientClick = "return false"
        lnkTimeConsItmTxt.Style.Add("Cursor", "default")
        rgTimeCodestoConsider.MasterTableView.Columns.FindByUniqueName("EditTimeCodes").Visible = False
        rgTimeCodestoConsider.MasterTableView.Columns.FindByUniqueName("DeleteTimeCodes").Visible = False

        rgAllowedIPAddress.MasterTableView.Columns.FindByUniqueName("EditAllowedIP").Visible = False
        rgAllowedIPAddress.MasterTableView.Columns.FindByUniqueName("DeleteAllowedIP").Visible = False
    End Sub

    Protected Sub rgTimeCodestoConsider_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTimeCodestoConsider.PreRender
        If rgTimeCodestoConsider.AllowFilteringByColumn Then
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTimeCodestoConsider.AllowFilteringByColumn Then
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeClearFilter"), LinkButton).Visible = False
        End If

        If l_Time_Code = "" Then
            If rgTimeCodestoConsider.MasterTableView.Items.Count <> 0 And rgTimeCodestoConsider.MasterTableView.IsItemInserted <> True Then
                If rgTimeCodestoConsider.SelectedIndexes.Count = 0 And rgTimeCodestoConsider.EditIndexes.Count = 0 Then
                    rgTimeCodestoConsider.SelectedIndexes.Add(0)
                    rgTimeCodestoConsider.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgTimeCodestoConsider.MasterTableView.FindItemByKeyValue("OT_CLI_PAY_TIME_ID", Convert.ToInt32(l_Time_Code)) IsNot Nothing Then
                rgTimeCodestoConsider.MasterTableView.FindItemByKeyValue("OT_CLI_PAY_TIME_ID", Convert.ToInt32(l_Time_Code)).Selected = True
            End If
        End If

        If rgTimeCodestoConsider.EditIndexes.Count = 1 Or rgTimeCodestoConsider.MasterTableView.IsItemInserted Then
            rgTimeCodestoConsider.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTimeCodestoConsider.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgTimeCodestoConsider, "Time Code to Consider")
        End If
    End Sub

    Protected Sub rgTimeCodestoConsider_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTimeCodestoConsider.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgTimeCodestoConsider.AllowFilteringByColumn = True
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgTimeCodestoConsider.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTimeCodestoConsider.AllowFilteringByColumn = False
            ClearFilterFunction(rgTimeCodestoConsider)
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTimeCodestoConsider.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTmeCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgTimeCodestoConsider.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgTimeCodestoConsider)
            rgTimeCodestoConsider.Rebind()
            rgTimeCodestoConsider.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Time_Code = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OT_CLI_PAY_TIME_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Time_Code = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfAllowEdit.Value = "Yes"
        Else
            hfAllowEdit.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgTimeCodestoConsider.AllowFilteringByColumn = False
            ClearFilterFunction(rgTimeCodestoConsider)
            rgTimeCodestoConsider.MasterTableView.ClearSelectedItems()
            rgTimeCodestoConsider.Rebind()
        End If
    End Sub

    Protected Sub rgAllowedIPAddress_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAllowedIPAddress.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAllowedIPAddress.EditIndexes.Count > 0 Or rgAllowedIPAddress.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditAllowedIP").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteAllowedIP").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).Text = "Edit Allowed IP Address : " + DataBinder.Eval(e.Item.DataItem, "ALLOWED_IP_ADDRESS").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkTimeConsItmTxt"), LinkButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAllowedIPAddress.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ALLOWED_IP_ADDRESS").FindControl("rtbAllowedIPAddresses"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 55
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 56
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAllowedIPAddress.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ALLOWED_IP_ADDRESS").FindControl("rtbAllowedIPAddresses"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 55
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 56
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAllowedIPAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAllowedIPAddress.PreRender
        If rgAllowedIPAddress.AllowFilteringByColumn Then
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAllowedIPAddress.AllowFilteringByColumn Then
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If l_IpAddress = "" Then
            If rgAllowedIPAddress.MasterTableView.Items.Count <> 0 And rgAllowedIPAddress.SelectedIndexes.Count = 0 And rgAllowedIPAddress.EditIndexes.Count = 0 And Not rgAllowedIPAddress.MasterTableView.IsItemInserted Then
                rgAllowedIPAddress.SelectedIndexes.Add(0)
                rgAllowedIPAddress.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgAllowedIPAddress.MasterTableView.FindItemByKeyValue("CLIENT_IP_ADD_ID", Convert.ToInt32(l_IpAddress)) IsNot Nothing Then
                rgAllowedIPAddress.MasterTableView.FindItemByKeyValue("CLIENT_IP_ADD_ID", Convert.ToInt32(l_IpAddress)).Selected = True
            End If
        End If

        If rgAllowedIPAddress.EditIndexes.Count = 1 Or rgAllowedIPAddress.MasterTableView.IsItemInserted Then
            rgAllowedIPAddress.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAllowedIPAddress.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgAllowedIPAddress, "Allowed IP Address")
        End If
    End Sub

    Protected Sub edsClientIPAddresses_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientIPAddresses.Inserted
        If e.Exception Is Nothing Then
            l_IpAddress = TryCast(e.Entity, PayLeaveWorkCompModel.CLIENT_IP_ADDRESSES).CLIENT_IP_ADD_ID
        End If
    End Sub

    Protected Sub edsClientIPAddresses_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientIPAddresses.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAllowedIPAddress.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAllowedIPAddress, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfClientID.Value = "", "0", hfClientID.Value)
    End Sub

    Protected Sub rgTimeCodestoConsider_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTimeCodestoConsider.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTimeCodestoConsider_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTimeCodestoConsider.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfAllowEdit.Value = ""
        End If
    End Sub

    Protected Sub rgTimeCodestoConsider_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTimeCodestoConsider.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfAllowEdit.Value = ""
        End If
    End Sub

    Protected Sub rgAllowedIPAddress_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAllowedIPAddress.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgAllowedIPAddress.AllowFilteringByColumn = True
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAllowedIPAddress.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAllowedIPAddress.AllowFilteringByColumn = False
            ClearFilterFunction(rgAllowedIPAddress)
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAllowedIPAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAllowedIPAddress.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterFunction(rgAllowedIPAddress)
            rgAllowedIPAddress.Rebind()
            rgAllowedIPAddress.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_IpAddress = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLIENT_IP_ADD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_IpAddress = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfIPEdit.Value = "Yes"
        Else
            hfIPEdit.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgAllowedIPAddress.AllowFilteringByColumn = False
            ClearFilterFunction(rgAllowedIPAddress)
            rgAllowedIPAddress.MasterTableView.ClearSelectedItems()
            rgAllowedIPAddress.Rebind()
        End If
    End Sub

    Protected Sub edsOTCalcPayTimeCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOTCalcPayTimeCodes.Inserted
        If e.Exception Is Nothing Then
            l_Time_Code = TryCast(e.Entity, PayLeaveWorkCompModel.OT_CALC_PAY_TIME_CODES).OT_CLI_PAY_TIME_ID
        End If
    End Sub

    Protected Sub edsOTCalcPayTimeCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOTCalcPayTimeCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTimeCodestoConsider.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgTimeCodestoConsider, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_TIME_INFO_ID=" & If(hfTimeInfoID.Value = "", "0", hfTimeInfoID.Value)
    End Sub

    Protected Sub rgAllowedIPAddress_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAllowedIPAddress.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAllowedIPAddress_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAllowedIPAddress.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfIPEdit.Value = ""
        End If
    End Sub

    Protected Sub rgAllowedIPAddress_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAllowedIPAddress.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            hfIPEdit.Value = ""
        End If
    End Sub

    Protected Sub rdfTimeSheet_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfTimeSheet.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbDailyOT As CheckBox = DirectCast(e.DataFormItem.FindControl("cbDailyOt"), CheckBox)
            Dim cbWeekOTFlag As CheckBox = DirectCast(e.DataFormItem.FindControl("cbWeekOTFlag"), CheckBox)
            Dim cbLunchDeduct As CheckBox = DirectCast(e.DataFormItem.FindControl("cbLunchDeduct"), CheckBox)

            edsTimesheet.InsertParameters("DAILY_OT_CALC_FLAG").DefaultValue = IIf(cbDailyOT.Checked, "Y", "N")
            edsTimesheet.InsertParameters("WEEKLY_OT_CALC_FLAG").DefaultValue = IIf(cbWeekOTFlag.Checked, "Y", "N")
            edsTimesheet.InsertParameters("AUTO_LUNCH_DEDUCT_FLAG").DefaultValue = IIf(cbLunchDeduct.Checked, "Y", "N")

            edsTimesheet.UpdateParameters("DAILY_OT_CALC_FLAG").DefaultValue = IIf(cbDailyOT.Checked, "Y", "N")
            edsTimesheet.UpdateParameters("WEEKLY_OT_CALC_FLAG").DefaultValue = IIf(cbWeekOTFlag.Checked, "Y", "N")
            edsTimesheet.UpdateParameters("AUTO_LUNCH_DEDUCT_FLAG").DefaultValue = IIf(cbLunchDeduct.Checked, "Y", "N")
        End If

        If rdfTimeSheet.Items.Count > 0 Then
            rgTimeCodestoConsider.Rebind()
        End If
    End Sub

    Protected Sub rdfTimeSheet_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfTimeSheet.ItemCreated
        If Request("Context") = "View" Then
            If TypeOf e.Item Is RadDataFormEmptyDataItem Then
                Dim emptyitem As RadDataFormEmptyDataItem = DirectCast(e.Item, RadDataFormEmptyDataItem)
                TryCast(emptyitem.FindControl("imgAdd"), ImageButton).Visible = False
                TryCast(emptyitem.FindControl("rdpBeginTime"), RadTimePicker).DateInput.ReadOnly = True
                TryCast(emptyitem.FindControl("rdpBeginTime"), RadTimePicker).TimePopupButton.Visible = False
            End If

            If TypeOf e.Item Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
                TryCast(edititem.FindControl("rbUpdate"), RadButton).Visible = False
                TryCast(edititem.FindControl("rbCancel"), RadButton).Visible = False
                TryCast(edititem.FindControl("rbDelete"), RadButton).Visible = False
                TryCast(edititem.FindControl("rcbWorkBegin"), RadComboBox).Enabled = False
                TryCast(edititem.FindControl("rdpBeginTime"), RadTimePicker).DateInput.ReadOnly = True
                TryCast(edititem.FindControl("rdpBeginTime"), RadTimePicker).TimePopupButton.Visible = False
                TryCast(edititem.FindControl("cbDailyOt"), CheckBox).Enabled = False
                TryCast(edititem.FindControl("rntbDailyHours"), RadNumericTextBox).ReadOnly = True
                TryCast(edititem.FindControl("cbWeekOTFlag"), CheckBox).Enabled = False
                TryCast(edititem.FindControl("rntbWeeklyHours"), RadNumericTextBox).ReadOnly = True
                TryCast(edititem.FindControl("rntbRoundingToMinutes"), RadNumericTextBox).ReadOnly = True
                TryCast(edititem.FindControl("rcbOTTimeCode"), RadComboBox).Enabled = False
                TryCast(edititem.FindControl("cbLunchDeduct"), CheckBox).Enabled = False
                TryCast(edititem.FindControl("rntbLunchMinutesDeducted"), RadNumericTextBox).ReadOnly = True
                TryCast(edititem.FindControl("rtbMinHoursworkedDay"), RadNumericTextBox).ReadOnly = True
            End If
        End If

        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim edititem As RadDataFormInsertItem = DirectCast(e.Item, RadDataFormInsertItem)
            TryCast(edititem.FindControl("rntbDailyHours"), RadNumericTextBox).Text = 0
            TryCast(edititem.FindControl("rntbWeeklyHours"), RadNumericTextBox).Text = 0
            TryCast(edititem.FindControl("rntbRoundingToMinutes"), RadNumericTextBox).Text = 0
            TryCast(edititem.FindControl("rntbLunchMinutesDeducted"), RadNumericTextBox).Text = 0
            TryCast(edititem.FindControl("rbCancel"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is RadDataFormEmptyDataItem Then
            Dim emptyItem As RadDataFormEmptyDataItem = DirectCast(e.Item, RadDataFormEmptyDataItem)
            TryCast(emptyItem.FindControl("rntbDailyHours"), RadNumericTextBox).Text = 0
            TryCast(emptyItem.FindControl("rntbWeeklyHours"), RadNumericTextBox).Text = 0
            TryCast(emptyItem.FindControl("rntbRoundingToMinutes"), RadNumericTextBox).Text = 0
            TryCast(emptyItem.FindControl("rntbLunchMinutesDeducted"), RadNumericTextBox).Text = 0
        End If

        If TypeOf e.Item Is RadDataFormEditableItem Then
            Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
            If TryCast(edititem.FindControl("rbDelete"), RadButton) IsNot Nothing Then
                TryCast(edititem.FindControl("rbDelete"), RadButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rdfTimeSheet_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormDeletedEventArgs) Handles rdfTimeSheet.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfTimeSheet_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfTimeSheet.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfTimeSheet_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfTimeSheet.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException.Message Is Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                If e.Exception.InnerException IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
                End If
            End If
        End If
    End Sub

    Protected Sub rdfTimeSheet_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rdfTimeSheet.PreRender
        If rdfTimeSheet.Items.Count > 0 Then
            rdfTimeSheet.Items(0).FireCommandEvent("Edit", "")
            rgAllowedIPAddress.Rebind()
            hfTimeInfoID.Value = rdfTimeSheet.DataKeyValues(rdfTimeSheet.EditIndex)("CLIENT_TIME_INFO_ID")
            rgTimeCodestoConsider.Rebind()
            rdfTimeSheet.Rebind()
        Else
            hfTimeInfoID.Value = ""
            rgTimeCodestoConsider.Rebind()
        End If
    End Sub

    Protected Sub edsOTCalcPayTimeCodes_Selected(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsOTCalcPayTimeCodes.Selected
        edsOTCalcPayTimeCodes.Where = ""
    End Sub

    Protected Sub edsTimesheet_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTimesheet.Updated
        If e.Exception Is Nothing Then
            hfTimeInfoID.Value = TryCast(e.Entity, PayLeaveWorkCompModel.CLIENT_TIMESHEET_INFO).CLIENT_TIME_INFO_ID
        End If
    End Sub

    Protected Sub edsClientIPAddresses_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientIPAddresses.Updated
        If e.Exception Is Nothing Then
            l_IpAddress = TryCast(e.Entity, PayLeaveWorkCompModel.CLIENT_IP_ADDRESSES).CLIENT_IP_ADD_ID
        End If
    End Sub

    Protected Sub edsOTCalcPayTimeCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOTCalcPayTimeCodes.Updated
        If e.Exception Is Nothing Then
            l_Time_Code = TryCast(e.Entity, PayLeaveWorkCompModel.OT_CALC_PAY_TIME_CODES).OT_CLI_PAY_TIME_ID
        End If
    End Sub
End Class
