'=====================================================================================
'' Purpose : To Setup Fund Allocation.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              12-Oct-2015          Initial
'' 
''  Santhi               03-Nov-2015          Added Page_Unload event
''
''  Karthik              23-Nov-2015          Restricted backspace, enterkey. Restricted add/edit templates without selecting plans.
''
''  Karthik              20-Jun-2016          Fixed access issue in Treaties grid (Enabled add option for non 'ECS_SUPER_USER' role).
''
''  Karthik              29-Jun-2016          Revist.
''
''  Karthik              27-Mar-2017          Fixed issue with percentage format mask in rgFeeAllocation.
''  
''  Priyanka C.S.        07-Aug-2017          Added  edsFeeAllocation_Updating for rgFeeAllocation
''
'' Rajaganapathy P      28-Feb-2017           Changed the rgPlans Page Size to 50.
'=====================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web
Imports System.Web.Services

Partial Class Account_SetupFundAllocation
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim try_id, fnd_all_id As Int32
    Dim pty_id As Int32 = 0
    Dim gl_id As Int32 = 0

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.AutoPostBack = True
        AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbGroup_OnClientSelectedIndexChanged
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPlans.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsFeeTypes.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AccFundAllocModel")
        edsFeeAllocation.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AccFundAllocModel")
        edsTreaties.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AccFundAllocModel")
        edsPercentages.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AccFundAllocModel")
        If Not Page.IsPostBack Then
            TryCast(ucGroupForGrid.FindControl("hfCorporate"), HiddenField).Value = "N"
            TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"
            CheckSuperUser()
            rtsSetupFundAlloc_TabClick(rtsSetupFundAlloc, New Telerik.Web.UI.RadTabStripEventArgs(rtsSetupFundAlloc.SelectedTab))
        End If
        If Request("Context") = "View" Then
            TryCast(tblFundAllocation.FindControl("trCopyFrom"), HtmlTableRow).Style.Add("display", "none")
        End If
        fnd_all_id = 0
    End Sub

    Protected Sub rcbGroup_OnClientSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        rgPlans.Rebind()
    End Sub

    Protected Sub CheckSuperUser()
        Dim query As String = ""
        Dim cmd As New OracleCommand
        Dim count As Int32

        Try
            query = " SELECT " & _
                        " count(*) " & _
                    " FROM " & _
                        " user_role_privs urp " & _
                    " WHERE " & _
                        " urp.username='" & Session("username") & "'" & _
                        " AND urp.granted_role = 'ECS_SUPER_USER' "

            con.Open()
            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar
            If count > 0 Then
                hfSuperUserFlag.Value = "Y"
            Else
                hfSuperUserFlag.Value = "N"
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Function CheckFundAllocTxns() As Boolean
        Dim query As String = ""
        Dim cmd As New OracleCommand
        Dim count As Int32 = 0

        Try
            query = " SELECT " & _
                        " count(*) " & _
                    " FROM " & _
                        " bill_details bd " & _
                        " JOIN fund_allocation_trns fat ON(fat.bil_dtl_id=bd.bil_dtl_id) " & _
                    " WHERE " & _
                        " bd.pln_id= " & rgPlans.SelectedValue

            con.Open()
            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        If count > 0 Then
            Return True
        Else
            Return False
        End If
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CheckFundAllocTxns(ByVal pln_id As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim cmd As New OracleCommand
        Dim count As Int32 = 0

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            query = " SELECT " & _
                        " count(*) " & _
                    " FROM " & _
                        " bill_details bd " & _
                        " JOIN fund_allocation_trns fat ON(fat.bil_dtl_id=bd.bil_dtl_id) " & _
                    " WHERE " & _
                        " bd.pln_id= " & pln_id

            con.Open()
            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar
        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        If count > 0 Then
            Return "SUCCESS"
        Else
            Return "FAILURE"
        End If
    End Function

    Protected Sub rbHidden_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHidden.Click
        Dim query As String = ""
        Dim ErrMsg As OracleParameter
        Dim cmd As New OracleCommand

        Try
            query = " BEGIN " & _
                        " copy_pkg.copy_fund_allocation(:P_SOURCE_PLN_ID,:P_DEST_PLN_ID) ; " & _
                        " COMMIT ; " & _
                        " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := SQLERRM ; " & _
                                " ROLLBACK ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_SOURCE_PLN_ID", OracleType.Number).Value = hfSourcePlnId.Value
            cmd.Parameters.Add("P_DEST_PLN_ID", OracleType.Number).Value = rgPlans.SelectedValue
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else
                If rtsSetupFundAlloc.SelectedTab.Value = "T" Then
                    rgTreaties.Rebind()
                Else
                    rgFeeTypes.Rebind()
                End If
                RadAjaxManager.GetCurrent(Me).Alert("Copying completed...")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rgPlans_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlans.DataBound
        If rgPlans.MasterTableView.GetSelectedItems.Length = 0 And rgPlans.Items.Count > 0 Then
            rgPlans.MasterTableView.Items(0).Selected = True
        End If
        If rtsSetupFundAlloc.SelectedTab.Value = "T" Then
            rgTreaties.Rebind()
        Else
            rgFeeTypes.Rebind()
        End If
    End Sub

    Protected Sub rgPlans_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlans.ItemCommand
        If e.CommandName = "ClearFilter" Then
            rgPlansClearFilter(rgPlans)
        ElseIf e.CommandName = "ShowFilter" Then
            rgPlans.AllowFilteringByColumn = True
            rgPlans.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlans.AllowFilteringByColumn = False
            rgPlansClearFilter(rgPlans)
            rgPlans.Rebind()
        End If
    End Sub


    Protected Sub rgPlans_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlans.PreRender
        If rgPlans.AllowFilteringByColumn Then
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlans.AllowFilteringByColumn Then
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanClearFilter"), LinkButton).Visible = False
        End If

        If rgPlans.MasterTableView.GetColumn("PLN_NUM").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLN_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPlans.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPlans.MasterTableView.GetColumn("PLN_FND_TYP_CODE").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLN_FND_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPlans.MasterTableView.GetColumn("PLN_TYP_CODE").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLN_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgPlansClearFilter(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf ProviderCol Is GridBoundColumn Then
                Dim ProviderClmn As GridBoundColumn = TryCast(ProviderCol, GridBoundColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsFeeTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFeeTypes.Selecting
        e.DataSource.Where = " EXISTS " & _
                                " ( " & _
                                " SELECT " & _
                                    " 1 " & _
                                " FROM " & _
                                    " plan_fee_types " & _
                                " WHERE " & _
                                    " plan_fee_types.pln_id= " & IIf(rgPlans.SelectedValue Is Nothing, 0, rgPlans.SelectedValue) & _
                                    " AND plan_fee_types.fee_typ_id = it.fee_typ_id " & _
                                " ) "
    End Sub

    Protected Sub edsFeeAllocation_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFeeAllocation.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).PLN_ID = rgPlans.SelectedValue
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).FEE_TYP_ID = rgFeeTypes.SelectedValue
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).DISBURSE_FLAG = "Y"
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).ALLOC_ADJ_FLAG = "N"
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).FND_ALL_TYPE = "LOC"
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).PTY_ID = pty_id
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).INT_ACC_ID = gl_id
        Else
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsFeeAllocation_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFeeAllocation.Selecting
        If rgFeeAllocation.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgFeeAllocation, e.DataSource.Where).ToUpper
        End If
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += "AND it.fee_typ_id = " & (IIf(rgFeeTypes.SelectedValue Is Nothing, 0, rgFeeTypes.SelectedValue)) & _
                                    " AND it.pln_id = " & (IIf(rgPlans.SelectedValue Is Nothing, 0, rgPlans.SelectedValue)) & _
                                    " AND it.fnd_all_type='LOC' "
        Else
            e.DataSource.Where = "it.fee_typ_id = " & (IIf(rgFeeTypes.SelectedValue Is Nothing, 0, rgFeeTypes.SelectedValue)) & _
                                    " AND it.pln_id = " & (IIf(rgPlans.SelectedValue Is Nothing, 0, rgPlans.SelectedValue)) & _
                                    " AND it.fnd_all_type='LOC' "
        End If
    End Sub

    Protected Sub rgPlans_SelectedIndexChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlans.SelectedIndexChanged
        If rtsSetupFundAlloc.SelectedTab.Value = "T" Then
            rgTreaties.Rebind()
        Else
            rgFeeTypes.Rebind()
        End If
    End Sub

    Protected Sub rgFeeTypes_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFeeTypes.DataBound
        If rgFeeTypes.SelectedValue Is Nothing And rgFeeTypes.Items.Count > 0 Then
            rgFeeTypes.MasterTableView.Items(0).Selected = True
        End If
        rgFeeAllocation.Rebind()
    End Sub

    Protected Sub rgFeeTypes_SelectedIndexChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFeeTypes.SelectedIndexChanged
        rgFeeAllocation.Rebind()
    End Sub

    Protected Sub edsTreaties_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTreaties.Inserted
        If e.Exception Is Nothing Then
            fnd_all_id = TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).FND_ALL_ID
        End If
    End Sub

    Protected Sub edsTreaties_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTreaties.Inserting
        If e.Exception Is Nothing Then
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).PLN_ID = rgPlans.SelectedValue
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).DISBURSE_FLAG = "Y"
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).ALLOC_ADJ_FLAG = "N"
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).FND_ALL_TYPE = "TRY ALL"
            TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).TRY_ID = try_id
        Else
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsTreaties_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTreaties.Updating
        If e.Exception Is Nothing Then
            If try_id <> 0 Then
                TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).TRY_ID = try_id
            End If
        Else
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    
    Protected Sub edsTreaties_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTreaties.Selecting
        e.DataSource.Where = " it.pln_id= " & IIf(rgPlans.SelectedValue Is Nothing, 0, rgPlans.SelectedValue) & _
                                " AND it.fnd_all_type='TRY ALL' "
    End Sub

    Protected Sub edsPercentages_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPercentages.Selecting
        Dim try_id As Int32
        If rgTreaties.MasterTableView.GetSelectedItems.Length = 0 Then
            try_id = 0
        Else
            try_id = rgTreaties.MasterTableView.GetSelectedItems(0).GetDataKeyValue("TRY_ID")
        End If
        If rgPercentages.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPercentages, e.DataSource.Where).ToUpper
        End If
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND EXISTS (SELECT 1 FROM treaty_tiers WHERE treaty_tiers.try_tir_id= it.try_tir_id AND treaty_tiers.try_id=" & try_id & ")"
        Else
            e.DataSource.Where = " EXISTS (SELECT 1 FROM treaty_tiers WHERE treaty_tiers.try_tir_id= it.try_tir_id AND treaty_tiers.try_id=" & try_id & ")"
        End If
    End Sub

    Protected Sub rgTreaties_DataBound(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreaties.DataBound
        If fnd_all_id <> 0 Then
            rgTreaties.MasterTableView.FindItemByKeyValue("FND_ALL_ID", fnd_all_id).Selected = True
        ElseIf rgTreaties.SelectedValue Is Nothing And rgTreaties.Items.Count > 0 Then
            rgTreaties.MasterTableView.Items(0).Selected = True
        End If
        rgPercentages.Rebind()
    End Sub

    Protected Sub rgTreaties_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTreaties.ItemCommand
        hfComboNameTreaty.Value = ""
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            If TryCast(e.Item.FindControl("rcbTreaties"), RadComboBox).SelectedValue <> "" Then
                try_id = TryCast(e.Item.FindControl("rcbTreaties"), RadComboBox).SelectedValue
            End If
        Else
            If e.CommandName = "Edit" Then
                If hfSuperUserFlag.Value = "N" Then
                    e.Canceled = True
                    RadAjaxManager.GetCurrent(Me).Alert("Edit not allowed")
                End If
                hfComboNameTreaty.Value = TryCast(e.Item.FindControl("lblTreaties"), Label).Text
            End If
            End If
    End Sub

    Protected Sub rgFeeAllocation_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFeeAllocation.ItemCommand
        hfComboBoxName.Value = ""
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            If TryCast(e.Item.FindControl("rcbParties"), RadComboBox).SelectedValue <> "" Then
                pty_id = TryCast(e.Item.FindControl("rcbParties"), RadComboBox).SelectedValue
            End If
            If TryCast(e.Item.FindControl("rcbGlAcc"), RadComboBox).SelectedValue <> "" Then
                gl_id = TryCast(e.Item.FindControl("rcbGlAcc"), RadComboBox).SelectedValue
            End If
        ElseIf e.CommandName = "Edit" Then
            hfComboBoxName.Value = TryCast(e.Item.FindControl("lblParties"), Label).Text + "|" + TryCast(e.Item.FindControl("lblGLAccount"), Label).Text
            If CheckFundAllocTxns() Then
                If hfSuperUserFlag.Value = "N" Then
                    RadAjaxManager.GetCurrent(Me).Alert("Transactions exists. Edit not allowed")
                    e.Canceled = True
                Else
                    RadAjaxManager.GetCurrent(Me).Alert("There are transactions on this record. Please verify before OVERRIDE")
                End If
            End If
        ElseIf e.CommandName = "Delete" Then
            If hfSuperUserFlag.Value = "N" Then
                If CheckFundAllocTxns() Then
                    RadAjaxManager.GetCurrent(Me).Alert("Transactions exists. Delete not allowed")
                    e.Canceled = True
                End If
            End If
        ElseIf e.CommandName = "InitInsert" Then
            If CheckFundAllocTxns() Then
                If hfSuperUserFlag.Value = "Y" Then
                    RadAjaxManager.GetCurrent(Me).Alert("There are transactions on this record. Please verify before OVERRIDE")
                End If
            End If
        End If
        If e.CommandName = "ClearFilter" Then
            rgPlansClearFilter(rgFeeAllocation)
        ElseIf e.CommandName = "ShowFilter" Then
            rgFeeAllocation.AllowFilteringByColumn = True
            rgFeeAllocation.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFeeAllocation.AllowFilteringByColumn = False
            rgPlansClearFilter(rgFeeAllocation)
            rgFeeAllocation.Rebind()
        End If
    End Sub

    Protected Sub rgTreaties_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTreaties.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("TreatiesCommandColumn").Controls(0), ImageButton)
            If Not e.Item.IsInEditMode Then
                imgEdit.Visible = False
            End If

            ''To hide edit and delete button  while editing
            If rgTreaties.EditIndexes.Count > 0 Or rgTreaties.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lbAddTreaty"), LinkButton).Text = "Edit Treaty : " + DataBinder.Eval(e.Item.DataItem, "TREATIES.DESCRIPTION").ToString
                DirectCast(cmdItem.FindControl("lbAddTreaty"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lbAddTreaty"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("ibAddTreaty"), ImageButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("ibAddTreaty"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbAddTreaty"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lbAddTreaty"), LinkButton).Style.Add("Cursor", "default")
            End If

            'For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTreaties.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rcbTreaties"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 62
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 63
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTreaties.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rcbTreaties"), RadComboBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 62
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 63
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgTreaties_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTreaties.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgTreaties_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTreaties.ItemInserted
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

    Protected Sub rgTreaties_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTreaties.ItemUpdated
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

    Protected Sub rgTreaties_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreaties.PreRender
        If hfSuperUserFlag.Value = "N" Or Request("Context") = "View" Then
            rgTreaties.MasterTableView.GetColumn("Delete").Visible = False
            rgTreaties.Width = 320
            If rgTreaties.MasterTableView.IsItemInserted Then
                rgTreaties.MasterTableView.GetColumn("TreatiesCommandColumn").Visible = True
            End If
            If Request("Context") = "View" Then
                TryCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("tdAddTreaty"), HtmlTableCell).Style.Add("display", "none")
                TryCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddTreaty"), LinkButton).Text = "Treaties"
                TryCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddTreaty"), LinkButton).Enabled = False
                TryCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddTreaty"), LinkButton).OnClientClick = "return false;"
                rgTreaties.MasterTableView.GetColumn("TreatiesCommandColumn").Visible = False
                rgTreaties.Width = 270
            End If
        End If
    End Sub

    Protected Sub rtsSetupFundAlloc_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsSetupFundAlloc.TabClick
        If e.Tab.Value = "T" Then
            rgTreaties.DataSourceID = "edsTreaties"
            rgPercentages.DataSourceID = "edsPercentages"
            rgFeeTypes.DataSourceID = ""
            rgFeeAllocation.DataSourceID = ""
        Else
            rgFeeTypes.DataSourceID = "edsFeeTypes"
            rgFeeAllocation.DataSourceID = "edsFeeAllocation"
            rgTreaties.DataSourceID = ""
            rgPercentages.DataSourceID = ""
        End If
    End Sub

    Protected Sub rgTreaties_SelectedIndexChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreaties.SelectedIndexChanged
        rgPercentages.Rebind()
    End Sub

    Protected Sub rgFeeAllocation_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFeeAllocation.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False And e.Item.IsInEditMode = False Then
                TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return OnDeleteClick(this,'{0}');", TryCast(e.Item.FindControl("lblParties"), Label).Text)
            End If

            Dim cmdItem As GridCommandItem = DirectCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgFeeAllocation.EditIndexes.Count > 0 Or rgFeeAllocation.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("FeeAllocCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lbAddFeeAlloc"), LinkButton).Text = "Edit Allocation : " + DataBinder.Eval(e.Item.DataItem, "PARTIES.PTY_NUM").ToString
                DirectCast(cmdItem.FindControl("lbAddFeeAlloc"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lbAddFeeAlloc"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("ibAddFeeAlloc"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lbPlanFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lbPlanClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("ibAddFeeAlloc"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbPlanFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lbPlanClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lbAddFeeAlloc"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lbAddFeeAlloc"), LinkButton).Style.Add("Cursor", "default")
            End If

            'For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFeeAllocation.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rcbParties"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 74
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 75
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFeeAllocation.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rcbParties"), RadComboBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 74
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 75
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgFeeAllocation_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFeeAllocation.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFeeAllocation_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFeeAllocation.ItemInserted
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

    Protected Sub rgFeeAllocation_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFeeAllocation.ItemUpdated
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

    Protected Sub rgFeeAllocation_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFeeAllocation.PreRender
        If Request("Context") = "View" Then
            rgFeeAllocation.MasterTableView.GetColumn("FeeAllocCommandColumn").Visible = False
            rgFeeAllocation.MasterTableView.GetColumn("Delete").Visible = False
            rgFeeAllocation.Width = 625
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("tdAdd"), HtmlTableCell).Style.Add("display", "none")
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddFeeAlloc"), LinkButton).Text = "Fee Allocations"
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbAddFeeAlloc"), LinkButton).Enabled = False
        End If
        If rgFeeAllocation.AllowFilteringByColumn Then
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFeeAllocation.AllowFilteringByColumn Then
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanClearFilter"), LinkButton).Visible = False
        End If
        If rgFeeAllocation.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterValue = "" Then
            rgFeeAllocation.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgFeeAllocation.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgFeeAllocation.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgFeeAllocation.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterValue = "" Then
            rgFeeAllocation.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgFeeAllocation.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgFeeAllocation.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgPercentages_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPercentages.ItemCommand
        If e.CommandName = "ClearFilter" Then
            rgPlansClearFilter(rgPercentages)
        ElseIf e.CommandName = "ShowFilter" Then
            rgPercentages.AllowFilteringByColumn = True
            rgPercentages.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPercentages.AllowFilteringByColumn = False
            rgPlansClearFilter(rgPercentages)
            rgPercentages.Rebind()
        End If
    End Sub

    Protected Sub rgPercentages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPercentages.PreRender
        If rgPercentages.AllowFilteringByColumn Then
            TryCast(rgPercentages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPercentages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPercentages.AllowFilteringByColumn Then
            TryCast(rgPercentages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPercentages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPercentages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbPlanClearFilter"), LinkButton).Visible = False
        End If

        If rgPercentages.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterValue = "" Then
            rgPercentages.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPercentages.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterValue = "" Then
            rgPercentages.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPercentages.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgPercentages.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPercentages.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgPercentages.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPercentages.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgPercentages.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub edsFeeAllocation_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFeeAllocation.Updating
        If e.Exception Is Nothing Then
            If gl_id <> 0 Then
                TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).INT_ACC_ID = gl_id
            End If
            If pty_id <> 0 Then
                TryCast(e.Entity, AccFundAllocModel.PLAN_FUND_ALLOCATIONS).PTY_ID = pty_id
            End If
        Else
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
End Class
