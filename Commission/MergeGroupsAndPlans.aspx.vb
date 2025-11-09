'================================================================================================================================
' Purpose : To Merge Commission Groups and Plans.

'       Who             When           What
''     --------        -------        -------
''     Jaiyanthi       09-Oct-15        Intial

''     Jaiyanthi       23-Oct-2015      Added Page_Unload Event  
''
''     Jaiyanthi       02-Nov-2015      Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed
''
''     Jaiyanthi       23-Dec-2015      Added Order By in RadGrid:rgFundAllocationFrom and rgFundAllocationTo.
''
''     Jaiyanthi       17-Mar-2016      Revist,All Functionality Changed,Alignments Changed.Display False Columns removed.
''
''     Divya Priya     13-Sep-2016      To add style sheet
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Data.OracleClient

Partial Class Commission_MergeGroupsAndPlans
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsMergePlansFrom.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "CommissionModel")
        edsFundAllocationFrom.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "CommissionModel")
        edsMergePlansTo.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "CommissionModel")
        edsFundAllocationTo.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "CommissionModel")

        Dim rcbMergePlan As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbMergePlan.OnClientSelectedIndexChanged = "rcbCommPlan_SelectedIndexChanged"
        rcbMergePlan.OnClientTextChange = "rcbCommPlan_OnClientTextChange"
        AddHandler rcbMergePlan.SelectedIndexChanged, AddressOf rcbMergePlan_SelectedIndexChanged
        rcbMergePlan.Width = 420
        rcbMergePlan.AutoPostBack = True


        Dim rcbMergeGroupFrom As RadComboBox = TryCast(ucCommGroupForGridMergeFrom.FindControl("rcbCommGroups"), RadComboBox)
        rcbMergeGroupFrom.Width = 420

        Dim rcbMergeGroupTo As RadComboBox = TryCast(ucCommGroupForGridMergeTo.FindControl("rcbCommGroups"), RadComboBox)
        rcbMergeGroupTo.Width = 420

    End Sub

    Protected Sub rcbMergePlan_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        If hfCommGroupID.Value = "" Then
            hfConfirm.Value = ""
            hfMergeGroupConfirm.Value = ""
        End If

        rgMergeThisPlan.Rebind()
        rgMergeTo.Rebind()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each InvCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf InvCol Is GridTemplateColumn Then
                Dim InvClmn As GridTemplateColumn = TryCast(InvCol, GridTemplateColumn)
                InvClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgMergeThisPlan_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMergeThisPlan.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgMergeThisPlan.AllowFilteringByColumn = True
            ClearFilterExpression(rgMergeThisPlan)
            rgMergeThisPlan.Rebind()
            TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMergeThisPlan.AllowFilteringByColumn = False
            rgMergeThisPlan.Rebind()
            TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMergeThisPlan)
        ElseIf e.CommandName = "RowClick" Then
            rgFundAllocationFrom.Rebind()
        End If

    End Sub



    Protected Sub rgMergeThisPlan_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMergeThisPlan.PreRender

        If rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgMergeThisPlan.AllowFilteringByColumn Then
                TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgMergeThisPlan.AllowFilteringByColumn Then
                TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgMergeThisPlan.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If rgMergeThisPlan.MasterTableView.Items.Count <> 0 And rgMergeThisPlan.SelectedItems.Count = 0 And Not rgMergeThisPlan.MasterTableView.IsItemInserted Then
            rgMergeThisPlan.SelectedIndexes.Add(0)
            rgMergeThisPlan.Items(0).Selected = True
            rgMergeThisPlan.Items(0).FireCommandEvent("RowClick", "")
            rgFundAllocationFrom.Rebind()
        ElseIf rgMergeThisPlan.SelectedIndexes.Count = 0 Then
            rgFundAllocationFrom.Rebind()
        End If

    End Sub

    Protected Sub edsFundAllocationFrom_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFundAllocationFrom.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgFundAllocationFrom.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgFundAllocationFrom, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.COMM_PLN_ID=" & If(rgMergeThisPlan.SelectedValue Is Nothing, "0", rgMergeThisPlan.SelectedValue)
    End Sub

    Protected Sub edsFundAllocationTo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFundAllocationTo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgFundAllocationTo.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgFundAllocationTo, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.COMM_PLN_ID=" & If(rgMergeTo.SelectedValue Is Nothing, "0", rgMergeTo.SelectedValue)
    End Sub

    Protected Sub rgMergeTo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMergeTo.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgMergeTo.AllowFilteringByColumn = True
            ClearFilterExpression(rgMergeTo)
            rgMergeTo.Rebind()
            TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgMergeTo.AllowFilteringByColumn = False
            rgMergeTo.Rebind()
            TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMergeTo)

        ElseIf e.CommandName = "RowClick" Then
            rgFundAllocationTo.Rebind()
        End If

    End Sub


    Protected Sub rgMergeTo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMergeTo.PreRender
        If rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgMergeTo.AllowFilteringByColumn Then
                TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgMergeTo.AllowFilteringByColumn Then
                TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgMergeTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If rgMergeTo.MasterTableView.Items.Count <> 0 And rgMergeTo.EditIndexes.Count = 0 And rgMergeTo.SelectedItems.Count = 0 And Not rgMergeTo.MasterTableView.IsItemInserted Then
            rgMergeTo.Items(0).Selected = True
            rgMergeTo.SelectedIndexes.Add(0)
            rgMergeTo.Items(0).FireCommandEvent("RowClick", "")
            rgFundAllocationTo.Rebind()
        ElseIf rgMergeTo.EditIndexes.Count = 0 Then
            rgFundAllocationTo.Rebind()
        End If

    End Sub

    Protected Sub rgFundAllocationFrom_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFundAllocationFrom.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgFundAllocationFrom.AllowFilteringByColumn = True
            ClearFilterExpression(rgFundAllocationFrom)
            rgFundAllocationFrom.Rebind()
            TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgFundAllocationFrom.AllowFilteringByColumn = False
            rgFundAllocationFrom.Rebind()
            TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFundAllocationFrom)
        End If

    End Sub


    Protected Sub rgFundAllocationTo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFundAllocationTo.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgFundAllocationTo.AllowFilteringByColumn = True
            ClearFilterExpression(rgFundAllocationTo)
            rgFundAllocationTo.Rebind()
            TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgFundAllocationTo.AllowFilteringByColumn = False
            rgFundAllocationTo.Rebind()
            TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFundAllocationTo)
        End If

    End Sub


    Protected Sub rgFundAllocationTo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFundAllocationTo.PreRender
        If rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFundAllocationTo.AllowFilteringByColumn Then
                TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFundAllocationTo.AllowFilteringByColumn Then
                TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFundAllocationTo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If rgFundAllocationTo.MasterTableView.Items.Count <> 0 And rgFundAllocationTo.EditIndexes.Count = 0 And rgFundAllocationTo.SelectedItems.Count = 0 And Not rgFundAllocationTo.MasterTableView.IsItemInserted Then
                rgFundAllocationTo.Items(0).Selected = True
                rgFundAllocationTo.SelectedIndexes.Add(0)
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgMergeThisPlan.MasterTableView.GetColumn("POLICY_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeThisPlan.MasterTableView.GetColumn("COMM_PLN_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMergeThisPlan.MasterTableView.GetColumn("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeThisPlan.MasterTableView.GetColumn("PARTIES2.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeThisPlan.MasterTableView.GetColumn("PARTIES1.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeThisPlan.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMergeThisPlan.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith



        rgFundAllocationFrom.MasterTableView.GetColumn("AGENT_REP_RECD_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationFrom.MasterTableView.GetColumn("AGENT_REP_COMM_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationFrom.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFundAllocationFrom.MasterTableView.GetColumn("COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFundAllocationFrom.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationFrom.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationFrom.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

        rgMergeTo.MasterTableView.GetColumn("POLICY_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeTo.MasterTableView.GetColumn("COMM_PLN_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMergeTo.MasterTableView.GetColumn("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeTo.MasterTableView.GetColumn("PARTIES2.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeTo.MasterTableView.GetColumn("PARTIES1.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMergeTo.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMergeTo.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgFundAllocationTo.MasterTableView.GetColumn("AGENT_REP_RECD_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationTo.MasterTableView.GetColumn("AGENT_REP_COMM_PERCENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationTo.MasterTableView.GetColumn("PARTIES.PTY_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFundAllocationTo.MasterTableView.GetColumn("COMM_INTERFACE_ACCOUNTS.COMM_GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFundAllocationTo.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationTo.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgFundAllocationTo.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

    End Sub

    Protected Sub rbMergePlans_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMergePlans.Click
        If hfConfirm.Value = "Yes" Then
            Dim ErrMsg As OracleParameter

            con = New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Try
                Dim SQuery As String = "DECLARE " & _
                                                      "   l_fund_alloc_count NUMBER ; " & _
                                       "BEGIN " & _
                                       "    /*  -- Check if there are any fund alloc trns */  " & _
                                       " SELECT " & _
                                                      "   count(*) " & _
                                       "  INTO " & _
                                                      "   l_fund_alloc_count " & _
                                       " FROM " & _
                                                      "   comm_fund_alloc_trns fat " & _
                                                      "   , comm_receivables cr " & _
                                       " WHERE " & _
                                                      "    fat.comm_rcv_id = cr.comm_rcv_id " & _
                                                      "     AND cr.comm_pln_id = :P_COMM_PLANS_FROM_COMM_PLN_ID ; " & _
                                       "    /* -- There should not be any fund alloc trns   */  " & _
                                       "  IF l_fund_alloc_count <> 0 THEN " & _
                                                      "       :P_MESSAGE := 'There are some fund allocation txns exist for this plan.  Can not continue!!' ; " & _
                                                      "     RETURN ; " & _
                                       "  END IF ; " & _
                                       "    /*            -- Move receivables  */  " & _
                                       "  UPDATE  " & _
                                                       "  comm_receivables " & _
                                       "  SET " & _
                                                       "  comm_pln_id = :P_COMM_PLANS_TO_COMM_PLN_ID " & _
                                       "  WHERE  " & _
                                                      "    comm_pln_id =  :P_COMM_PLANS_FROM_COMM_PLN_ID ;" & _
                                       "    /*  -- Remove fund allocation  */  " & _
                                       "  DELETE  " & _
                                                      " comm_fund_allocations " & _
                                       "  WHERE  " & _
                                                       "   comm_pln_id =  :P_COMM_PLANS_FROM_COMM_PLN_ID ; " & _
                                       "    /*    -- Remove the plans */  " & _
                                       "  DELETE  " & _
                                                       " comm_plans " & _
                                       "  WHERE  " & _
                                                       "   comm_pln_id =  :P_COMM_PLANS_FROM_COMM_PLN_ID ; " & _
                                       "  COMMIT ; " & _
                                                       "  :P_MESSAGE :='Plans Merged' ; " & _
                                                       "   EXCEPTION " & _
                                                       " WHEN OTHERS THEN " & _
                                                       " :P_MESSAGE := SQLERRM ; " & _
                                       " END;    "

                con.Open()
                cmd = New OracleCommand(SQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_COMM_PLANS_FROM_COMM_PLN_ID", OracleType.Double).Value = rgMergeThisPlan.SelectedValue
                cmd.Parameters.Add("P_COMM_PLANS_TO_COMM_PLN_ID", OracleType.Double).Value = rgMergeTo.SelectedValue
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()

                ramMergeGroupsandPlans.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Catch ex As Exception
                ramMergeGroupsandPlans.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            rgMergeThisPlan.Rebind()
            rgMergeTo.Rebind()
        End If

    End Sub

    Protected Sub rbMergeGroup_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMergeGroup.Click
        If hfMergeGroupConfirm.Value = "Yes" Then
            Dim MergeGrpFrom As String = TryCast(ucCommGroupForGridMergeFrom.FindControl("rcbCommGroups"), RadComboBox).SelectedValue
            Dim MergeGRpTo As String = TryCast(ucCommGroupForGridMergeTo.FindControl("rcbCommGroups"), RadComboBox).SelectedValue
            Dim ErrMsg As OracleParameter
            con = New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Try
                Dim SQuery As String = "DECLARE " & _
                                          "BEGIN " & _
                                            "    /*       -- Move Plans */  " & _
                                         "UPDATE  " & _
                                                  "  comm_plans " & _
                                         "SET   " & _
                                                  "    comm_grp_id = :P_MERGE_TO_GRP_ID " & _
                                         " WHERE  " & _
                                                  "     comm_grp_id = :P_MERGE_THIS_GRP_ID ; " & _
                                          "    /*    -- Remove the group  */  " & _
                                          "    DELETE  " & _
                                                   " comm_groups " & _
                                          " WHERE " & _
                                                  "    comm_grp_id = :P_MERGE_THIS_GRP_ID ; " & _
                                           "  COMMIT ; " & _
                                                       "  :P_MESSAGE :='Groups Merged' ; " & _
                                                       "   EXCEPTION " & _
                                                       " WHEN OTHERS THEN " & _
                                                       " :P_MESSAGE := SQLERRM ; " & _
                                          "END;  "

                con.Open()
                cmd = New OracleCommand(SQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MERGE_THIS_GRP_ID", OracleType.Double).Value = MergeGrpFrom
                cmd.Parameters.Add("P_MERGE_TO_GRP_ID", OracleType.Double).Value = MergeGRpTo
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()

                ramMergeGroupsandPlans.Alert(ErrMsg.Value.ToString.Replace("""", "'"))

            Catch ex As Exception
                ramMergeGroupsandPlans.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

    End Sub

    Protected Sub edsMergePlansFrom_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMergePlansFrom.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
            If rgMergeThisPlan.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgMergeThisPlan, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.COMM_GRP_ID= " & IIf(hfCommGroupID.Value = "", "0", hfCommGroupID.Value)
    End Sub

    Protected Sub edsMergePlansTo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMergePlansTo.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
            If rgMergeTo.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgMergeTo, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.COMM_GRP_ID= " & IIf(hfCommGroupID.Value = "", "0", hfCommGroupID.Value)
    End Sub

    Protected Sub rtsMergeGroupsAndPlans_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsMergeGroupsAndPlans.TabClick
        If rtsMergeGroupsAndPlans.SelectedTab.Value = "MergeGroup" Then
            Dim rcbMergeGrpFrom As RadComboBox = TryCast(ucCommGroupForGridMergeFrom.FindControl("rcbCommGroups"), RadComboBox)
            Dim rcbMergeGrpTo As RadComboBox = TryCast(ucCommGroupForGridMergeTo.FindControl("rcbCommGroups"), RadComboBox)
            rcbMergeGrpFrom.ClearSelection()
            rcbMergeGrpFrom.Text = ""
            hfCommGroupID.Value = ""
            rcbMergeGrpTo.ClearSelection()
            rcbMergeGrpTo.Text = ""
            hfConfirm.Value = ""

        ElseIf rtsMergeGroupsAndPlans.SelectedTab.Value = "MergePlan" Then
            Dim rcbMerge As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
            rcbMerge.ClearSelection()
            rcbMerge.Text = ""
        End If
    End Sub

    Protected Sub rgFundAllocationFrom_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFundAllocationFrom.PreRender
        If rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFundAllocationFrom.AllowFilteringByColumn Then
                TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFundAllocationFrom.AllowFilteringByColumn Then
                TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFundAllocationFrom.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
            If rgFundAllocationFrom.MasterTableView.Items.Count <> 0 And rgFundAllocationFrom.EditIndexes.Count = 0 And rgFundAllocationFrom.SelectedItems.Count = 0 And Not rgFundAllocationFrom.MasterTableView.IsItemInserted Then
                rgFundAllocationFrom.Items(0).Selected = True
                rgFundAllocationFrom.SelectedIndexes.Add(0)
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
