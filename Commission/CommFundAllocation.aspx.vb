'' Purpose:For Fund Allocation
''
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi            12-Oct-2015           Initial
''
'' Jaiyanthi            23-Oct-2015           Added Page_Unload Event ,Clear RadTextBox when group not selected 
''
'' Jaiyanthi            02-Nov-2015           Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed
''
'' Jaiyanthi            31-Dec-2015           Validation added for Ecs Percentage Calculation.
''
'' Jaiyanthi            17-Mar-2016           Revisit -Display NO Columns are deleted,Selecting Commission Groups Validation Added.Alignment Changes.
''
'' Divya Priya           13-Sep-2016          To add style sheet
''
'' Balkis                04-Oct-2016          Modified query in GetRecipientParties function to add additional restriction.
''
'' Sowndarya AN          17-Oct-2017          Implemented F4 Option.
''  , Karthik
''
'' Karthik               19-Oct-2017          Fixed issue with date parameter in SaveF4Record pagemethod.
''
'' Karthik               20-Oct-2017          Changed F4 caption and order by in rgPlan.
''
'' Poorna K              24-Oct-2017          Alignment changes in Save and Cancel button.
''================================================================================================================================

Imports Telerik.Web.UI
'Imports System.IO
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Commission_CommFundAllocation
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim msg As OracleParameter
    Dim FundAllocKey As String
    Dim PlanKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPlans.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "CommissionModel")
        edsFundAllocation.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "CommissionModel")
        sdsGLAccount.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        hfSaveChanges.Value = ""

        Dim rcbGroupSel As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbGroupSel.OnClientSelectedIndexChanged = "rcbGroupSel_SelectedIndexChanged"
        rcbGroupSel.OnClientTextChange = "rcbGroupSel_OnClientTextChange"
        rcbGroupSel.Width = Unit.Pixel(320)

    End Sub


    Protected Sub btnSelectgroup_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelectgroup.Click
        Try
            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con
            cmd.CommandText = "SELECT " & _
                                        " g.name gname  " & _
                                        " , cg.receivable_type " & _
                                        " , cg.name cgname" & _
                                        " , cg.grp_id " & _
                                        " , g.grp_id " & _
                                        " , g.grp_num " & _
                             " FROM " & _
                                         " comm_groups    cg  " & _
                                         " LEFT JOIN groups         g  ON ( g.grp_id = cg.grp_id ) " & _
                             " WHERE " & _
                                         " cg.comm_grp_id=" & hfCommGroupID.Value
            con.Open()
            sdr = cmd.ExecuteReader()
            sdr.Read()


            Dim rcbComName As RadComboBox = DirectCast(FindControl("ucCommGroupForGrid").FindControl("rcbCommGroups"), RadComboBox)

            If sdr.HasRows Then

                rtbGrpNum.Text = sdr("grp_num").ToString
                rtbGrpName.Text = sdr("gname").ToString
                rtbReceivableType.Text = sdr("receivable_type").ToString
                rcbComName.Text = sdr("cgname").ToString
            Else
                rtbReceivableType.Text = sdr("receivable_type").ToString
                rcbComName.Text = sdr("cgname").ToString
            End If

            rgPlan.Rebind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub edsPlans_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlans.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
            If rgPlan.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgPlan, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.COMM_GRP_ID= " & IIf(hfCommGroupID.Value = "", "0", hfCommGroupID.Value)
    End Sub

    Protected Sub edsFundAllocation_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFundAllocation.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            FundAllocKey = DirectCast(e.Entity, CommissionModel.COMM_FUND_ALLOCATIONS).COMM_FND_ID
        End If
    End Sub

    Protected Sub edsFundAllocation_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFundAllocation.Inserting
        TryCast(e.Entity, CommissionModel.COMM_FUND_ALLOCATIONS).RECIPIENT_PTY_ID = hfRecepPtyID.Value

    End Sub

    Protected Sub edsFundAllocation_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFundAllocation.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgFundAllocation.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgFundAllocation, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.COMM_PLN_ID=" & If(rgPlan.SelectedValue Is Nothing, "0", rgPlan.SelectedValue)
    End Sub

    Protected Sub rgFundAllocation_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFundAllocation.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                FundAllocKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COMM_FND_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            FundAllocKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgFundAllocation.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgFundAllocation.ClientSettings.Selecting.AllowRowSelect = True
        End If


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbAdj As CheckBox = DirectCast(e.Item.FindControl("cbInAdjFLAG"), CheckBox)
            edsFundAllocation.InsertParameters("ALLOC_ADJUST_FLAG").DefaultValue = IIf(cbAdj.Checked, "Y", "N")
            edsFundAllocation.UpdateParameters("ALLOC_ADJUST_FLAG").DefaultValue = IIf(cbAdj.Checked, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            rgFundAllocation.AllowFilteringByColumn = False
            ClearFilterExpression(rgFundAllocation)
            rgFundAllocation.MasterTableView.ClearSelectedItems()

        End If

        If e.CommandName = "ShowFilter" Then
            rgFundAllocation.AllowFilteringByColumn = True
            ClearFilterExpression(rgFundAllocation)
            rgFundAllocation.Rebind()
            TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFundAllocation.AllowFilteringByColumn = False
            rgFundAllocation.Rebind()
            TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFundAllocation)
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each FundCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf FundCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(FundCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgFundAllocation_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFundAllocation.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgFundAllocation.EditIndexes.Count > 0 Or rgFundAllocation.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("FundAllocEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("FundaDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkFundAllocation"), LinkButton).Text = "Edit Fund Allocation : " + DataBinder.Eval(e.Item.DataItem, "PARTIES.PTY_NUM").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkFundAllocation"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkFundAllocation"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkFundAllocation"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkFundAllocation"), LinkButton).Style.Add("Cursor", "default")

            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFundAllocation.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbAgentPercent As RadNumericTextBox = TryCast(edititem("AGENT_REP_RECD_PERCENT").FindControl("rntbAgenRecd"), RadNumericTextBox)
                    rtbAgentPercent.Focus()
                    rtbAgentPercent.Value = 0
                    Dim rntbAgentComm As RadNumericTextBox = TryCast(edititem("AGENT_REP_COMM_PERCENT").FindControl("rntbAgentComm"), RadNumericTextBox)
                    rntbAgentComm.Value = 0
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 10
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFundAllocation.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbTermDate As RadDatePicker = TryCast(edititem("TERMINATION_DATE").FindControl("rdpTermEDate"), RadDatePicker)
                    rtbTermDate.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If

    End Sub

    Protected Sub edsFundAllocation_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFundAllocation.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            FundAllocKey = DirectCast(e.Entity, CommissionModel.COMM_FUND_ALLOCATIONS).COMM_FND_ID
        End If
    End Sub

    Protected Sub rgPlan_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlan.ItemCommand
        '  Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)


        If rgPlan.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            'Dim cmdItem As GridCommandItem = DirectCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgPlan.AllowFilteringByColumn = True
                ClearFilterExpression(rgPlan)
                rgPlan.Rebind()
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf e.CommandName = "RemoveFilter" Then
                rgPlan.AllowFilteringByColumn = False
                rgPlan.Rebind()
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"

            ElseIf e.CommandName = "ClearFilter" Then
                ClearFilterExpression(rgPlan)
            End If
        End If

        If e.CommandName = "RowClick" Then
            FundAllocKey = ""
            rgFundAllocation.Rebind()
        End If

        If e.CommandName = "Edit" Then
            hfSaveChanges.Value = "yes"
            rgPlan.ClientSettings.Selecting.AllowRowSelect = False
            rgPlan.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgPlan.ClientSettings.Selecting.AllowRowSelect = True
            rgPlan.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Or e.CommandName = "RowClick" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                PlanKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COMM_PLN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PlanKey = ""
        End If

    End Sub

    Protected Sub rgPlan_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlan.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing

            If rgPlan.EditIndexes.Count > 0 Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CommPlansEdtCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False

                End If
            End If
            If e.Item.IsInEditMode Then '' Edit
                DirectCast(cmdItem.FindControl("lnkPlan"), LinkButton).Text = "Edit Plans: " + DataBinder.Eval(e.Item.DataItem, "COMM_PLAN_TYPES.COMM_PLN_TYP_CODE").ToString
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                Dim LblName As Label = DirectCast(cmdItem.FindControl("lblPlansFund"), Label)
                LblName.Visible = False
                DirectCast(cmdItem.FindControl("lnkPlan"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkPlan"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlan.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim Plan As RadNumericTextBox = TryCast(edititem("PROJ_COMM_PERCENT").FindControl("rntbProjCommPercent"), RadNumericTextBox)
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

    End Sub

    Protected Sub rgPlan_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlan.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlan_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlan.PreRender

        If rgPlan.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPlan.AllowFilteringByColumn Then
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPlan.AllowFilteringByColumn Then
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If


        If rgPlan.EditItems.Count <> 0 Then
            rgPlan.SelectedIndexes.Add(rgPlan.EditItems.Item(0).ItemIndex)
            rgPlan.EditItems(0).FireCommandEvent("RowClick", "")
            rgFundAllocation.Rebind()
        End If

        If PlanKey = "" Then
            If rgPlan.Items.Count > 0 And rgPlan.EditIndexes.Count = 0 And Not rgPlan.MasterTableView.IsItemInserted And rgPlan.SelectedIndexes.Count = 0 Then
                rgPlan.Items(0).Selected = True
                rgPlan.SelectedIndexes.Add(0)
                rgPlan.Items(0).FireCommandEvent("RowClick", "")
                rgFundAllocation.Rebind()
            End If
        Else
            If rgPlan.MasterTableView.FindItemByKeyValue("COMM_PLN_ID", Convert.ToInt32(PlanKey)) IsNot Nothing Then
                rgPlan.MasterTableView.FindItemByKeyValue("COMM_PLN_ID", Convert.ToInt32(PlanKey)).Selected = True
                rgFundAllocation.Rebind()

            End If

        End If
    End Sub

    Protected Sub rgFundAllocation_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFundAllocation.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFundAllocation_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFundAllocation.PreRender
        If FundAllocKey = "" Then
            If rgFundAllocation.Items.Count > 0 And rgFundAllocation.EditIndexes.Count = 0 And Not rgFundAllocation.MasterTableView.IsItemInserted And rgFundAllocation.SelectedIndexes.Count = 0 Then
                rgFundAllocation.Items(0).Selected = True
                rgFundAllocation.SelectedIndexes.Add(0)
                rgFundAllocation.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgFundAllocation.MasterTableView.FindItemByKeyValue("COMM_FND_ID", Convert.ToInt32(FundAllocKey)) IsNot Nothing Then
                rgFundAllocation.MasterTableView.FindItemByKeyValue("COMM_FND_ID", Convert.ToInt32(FundAllocKey)).Selected = True

            End If
        End If

        If rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFundAllocation.AllowFilteringByColumn Then
                TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFundAllocation.AllowFilteringByColumn Then
                TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFundAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsPlans_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlans.Updated
        PlanKey = DirectCast(e.Entity, CommissionModel.COMM_PLANS).COMM_PLN_ID
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgPlan.MasterTableView.GetColumn("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlan.MasterTableView.GetColumn("POLICY_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlan.MasterTableView.GetColumn("PARTIES2.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlan.MasterTableView.GetColumn("PROJ_COMM_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlan.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlan.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlan.MasterTableView.GetColumn("PARTIES1.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlan.MasterTableView.GetColumn("RENEWAL_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlan.MasterTableView.GetColumn("PRODUCT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlan.MasterTableView.GetColumn("GROUP_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlan.MasterTableView.GetColumn("PARTIES2.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPlan.MasterTableView.GetColumn("PARTIES1.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgFundAllocation.MasterTableView.GetColumn("AGENT_REP_RECD_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocation.MasterTableView.GetColumn("AGENT_REP_COMM_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocation.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFundAllocation.MasterTableView.GetColumn("COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocation.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocation.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocation.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub btnClear_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClear.Click
        rtbGrpName.Text = ""
        rtbGrpNum.Text = ""
        rtbReceivableType.Text = ""
        hfCommGroupID.Value = ""
        rgPlan.Rebind()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecipientParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim ComboParty As New RadComboBoxData
        Dim itemdata As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(Context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString
        Dim conParty As New OracleConnection

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboParty.Items = result.ToArray
            Return ComboParty
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        If context("matchStr").ToString <> "" Then

            query = String.Format("SELECT  " & _
                                        " p.pty_id   " & _
                                        " ,p.pty_num   " & _
                                        " ,p.name  " & _
                                 " FROM   " & _
                                        " parties  p  " & _
                                 " WHERE " & _
                                        " EXISTS ( select 1 from party_usages pu, party_types pt where pu.pty_id = p.pty_id and pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code IN ('AGN', 'AGY', 'BRO')) " & _
                                        " AND p.pty_num Like '{0}' ", matchStr)

            conParty.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmdParty As New OracleCommand(query, conParty)
            Dim daParty As New OracleDataAdapter(cmdParty)
            Dim dtParty As New DataTable()

            Try
                conParty.Open()
                daParty.Fill(dtParty)
                For Each dtRow As DataRow In dtParty.Rows
                    itemdata = New RadComboBoxItemData()
                    itemdata.Text = dtRow("pty_num").ToString()
                    itemdata.Value = dtRow("pty_id").ToString()
                    itemdata.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemdata)
                Next
                ComboParty.Items = result.ToArray()
            Catch ex As Exception
                itemdata = New RadComboBoxItemData()
                itemdata.Text = "Error"
                itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemdata.Value = "0"
                result.Add(itemdata)
                ComboParty.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If

        Return ComboParty

    End Function

    '' Added for f4 option
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGLAccount(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ComboGL As New RadComboBoxData()
        Dim itemdata As New RadComboBoxItemData
        Dim dtGLAccount As New DataTable
        Dim daGLAccount As New OracleDataAdapter
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboGL.Items = result.ToArray()
            Return ComboGL
        End If

        If context("match") <> "" Then
            matchStr = " AND comm_gl_number LIKE '" + context("match").ToString.ToUpper & "%'"
        End If
        query = " SELECT  " & _
                                    " comm_gl_number " & _
                                    " ,description  " & _
                                    " ,comm_acc_id  " & _
                             " FROM   " & _
                                    " comm_interface_accounts  " & _
                             "  WHERE " & _
                                        "   1=1 " & matchStr &
                             " ORDER BY " & _
                                    " comm_gl_number "

        Try
            cmd = New OracleCommand(query, con)
            daGLAccount.SelectCommand = cmd
            daGLAccount.Fill(dtGLAccount)
            For Each dtRow As DataRow In dtGLAccount.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Text = dtRow("comm_gl_number").ToString()
                itemdata.Value = dtRow("comm_acc_id").ToString()
                itemdata.Attributes("description") = dtRow("description").ToString()
                result.Add(itemdata)
            Next
            ComboGL.Items = result.ToArray()
        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboGL.Items = result.ToArray()
        Finally
            dtGLAccount.Dispose()
            daGLAccount.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return ComboGL
    End Function

    '' Added for f4 option
    <WebMethod(EnableSession:=True)> _
    Public Shared Function SaveF4Record(ByVal comm_pln_id As String, ByVal rntbAgenreprec As String, ByVal rntbAgenrepcomm As String, ByVal rntECSAmount As String, ByVal rdpEfDate As String, ByVal rdptermdate As String, ByVal rcbrecipient As String, ByVal rcbGLAcc As String, ByVal cbadjflg As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim ErrorMsg As New OracleParameter
        Dim CommFndID As OracleParameter

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            Dim DetSaveQuery As String = " BEGIN " & _
                                            " INSERT INTO " & _
                                                " comm_fund_allocations ( " & _
                                                    " comm_pln_id " & _
                                                    " , agent_rep_recd_percent " & _
                                                    " , agent_rep_comm_percent " & _
                                                    " , percentage " & _
                                                    " , effective_date " & _
                                                    " , termination_date " & _
                                                    " , recipient_pty_id " & _
                                                    " , comm_acc_id " & _
                                                    " , alloc_adjust_flag " & _
                                                    " ) " & _
                                                " VALUES ( " & _
                                                    " :P_COMM_PLN_ID " & _
                                                    " , :P_AGENT_REP_RECD_PERCENT " & _
                                                    " , :P_AGENT_REP_COMM_PERCENT " & _
                                                    " , :P_PERCENTAGE " & _
                                                    " , :P_EFFECTIVE_DATE " & _
                                                    " , :P_TERMINATION_DATE " & _
                                                    " , :P_RECIPIENT_PTY_ID " & _
                                                    " , :P_COMM_ACC_ID " & _
                                                    " , :P_ALLOC_ADJUST_FLAG " & _
                                                    " ) " & _
                                                " RETURNING " & _
                                                    " comm_fnd_id " & _
                                                " INTO " & _
                                                    " :P_COMM_FND_ID ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            "WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                        " END; "

            cmd = New OracleCommand(DetSaveQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_COMM_PLN_ID", OracleType.Number, 10).Value = comm_pln_id
            cmd.Parameters.Add("P_AGENT_REP_RECD_PERCENT", OracleType.Number, 6).Value = rntbAgenreprec
            cmd.Parameters.Add("P_AGENT_REP_COMM_PERCENT", OracleType.Number, 6).Value = rntbAgenrepcomm
            cmd.Parameters.Add("P_PERCENTAGE", OracleType.Number, 6).Value = rntECSAmount
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = rdpEfDate
            If rdptermdate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = rdptermdate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_RECIPIENT_PTY_ID", OracleType.Number, 10).Value = rcbrecipient
            cmd.Parameters.Add("P_COMM_ACC_ID", OracleType.Number, 10).Value = rcbGLAcc
            cmd.Parameters.Add("P_ALLOC_ADJUST_FLAG", OracleType.VarChar, 1).Value = cbadjflg
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            CommFndID = New OracleParameter("P_COMM_FND_ID", OracleType.Number)
            CommFndID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(CommFndID)
            cmd.ExecuteNonQuery()

            If ErrorMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + CommFndID.Value.ToString
            End If
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    Protected Sub rbCommFund_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCommFund.Click
        FundAllocKey = rbCommFund.Value
        rgFundAllocation.Rebind()
    End Sub
End Class
