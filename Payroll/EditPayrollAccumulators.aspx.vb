''========================================================================
' Purpose : To Calculate the transaction amount,Accumulators.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            09-Jul-15        Initial 
'' Revathi.G            10-Oct-15        Change the Model
'' Revathi.G            02-Nov-2015      To change the Filter Condition for Upper and Lower Case  
'' Yogesh R             14-Apr-2016      Rework
'' M.Ushanandhini       13-Sep-2016      To add Stylesheet
'' K.Ramsekar           18-Oct-2016      To Fix Tab Key/Scrolling Issue in Transactions Grid.
'' Karthik              23-Jan-2017      Exposed Suffix, Middle Initial in rgEmployees.
'' Nandhinidevi         18-Mar-2017      Clientside Conversion.
'' Nandhinidevi         06-Sep-2017      Reverted back the client side conversion changes.
''
'' Malathy              29-Mar-2019      Changed Comment Column as mandatory if type is MANUAL in transactions grid
''
''=======================================================================


Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Partial Class Payroll_EditPayrollAccumulators
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim EPkey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsEmployees.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        sdsAccumulators.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsBuckets.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        edsTransactions.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        edsClosingBalance.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        rcbGroup.OnClientDropDownClosed = "rcbGroups_DropDownClosed"

        hfAccSaveChanges.Value = ""
    End Sub

    Protected Sub btnSelGroup_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelGroup.Click
        PayrollAccumulators()
        rgEmployees.Rebind()
    End Sub

    Private Sub PayrollAccumulators()
        Dim drPayAccum As OracleDataReader
        Dim wherecond As String = ""
        If hfPAYHDRID.Value <> "" Then
            wherecond = "cphv.status ='NEW' AND pay_hdr_id=" & hfPAYHDRID.Value

        Else
            wherecond = "cphv.status ='NEW' And pay_hdr_id = 0 "
        End If


        Try
            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Dim sQuery As String = " SELECT " & _
                                                 " cphv.grp_num Grp_Num " & _
                                                 " , cphv.grp_id GRP_ID " & _
                                                 " , cphv.payroll_type PAYROLL_TYPE " & _
                                                 " ,TO_CHAR(payroll_date, 'MM-DD-YYYY') PAYROLL_DATE " & _
                                                 " , cphv.status STATUS " & _
                                                 " , cphv.group_name GROUP_NAME " & _
                                   " FROM " & _
                                              " client_payroll_hdrs_view cphv " & _
                                   " WHERE " & _
                                                wherecond



            cmd = New OracleCommand(sQuery, con)
            drPayAccum = cmd.ExecuteReader()

            If drPayAccum.HasRows Then
                While drPayAccum.Read
                    rcbGroup.Text = Trim(drPayAccum("Grp_Num"))
                    rtbPayrollType.Text = Trim(drPayAccum("PAYROLL_TYPE"))
                    rtbPayrollDate.Text = Trim(drPayAccum("PAYROLL_DATE")).ToString
                    rtbStatus.Text = Trim(drPayAccum("STATUS"))
                    rtbGroupName.Text = Trim(drPayAccum("GROUP_NAME"))
                End While
                drPayAccum.Close()
            Else
                rcbGroup.Text = ""
                rtbPayrollType.Text = ""
                rtbPayrollDate.Text = ""
                rtbStatus.Text = ""
                rtbGroupName.Text = ""
            End If

        Catch ex As Exception
            ramEditPayrollAccumulators.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub edsEmployees_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEmployees.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PAY_HDR_ID=" & If(hfPAYHDRID.Value = "", "0", hfPAYHDRID.Value)
        If rgEmployees.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgEmployees, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgEmployees_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmployees.ItemCommand
        'To hide & show Filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgEmployees.AllowFilteringByColumn = True
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
                rgEmployees.Rebind()
            ElseIf e.CommandName = "RemoveFilter" Then
                rgEmployees.AllowFilteringByColumn = False
                ClearEditPayFilterExpression(rgEmployees)
                rgEmployees.Rebind()
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearEditPayFilterExpression(rgEmployees)
                rgEmployees.Rebind()
                rgEmployees.AllowFilteringByColumn = True
            End If

            If e.CommandName = "RebindGrid" Then
                rgEmployees.Rebind()
            End If

            If e.CommandName = "RowClick" Then
                sdsAccumulators.SelectParameters.Item("P_EMP_PAY_INFO_ID").DefaultValue = rgEmployees.MasterTableView.Items.Item(rgEmployees.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("EMP_PAY_INFO_ID").ToString
                rgAccumulators.Rebind()
            End If

        End If
    End Sub

    Protected Sub rgEmployees_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmployees.PreRender

        If rgEmployees.MasterTableView.Items.Count > 0 And rgEmployees.SelectedItems.Count = 0 And rgEmployees.EditIndexes.Count = 0 And Not rgEmployees.MasterTableView.IsItemInserted Then
            rgEmployees.SelectedIndexes.Add(0)
            rgEmployees.MasterTableView.Items(0).Selected = True
            rgEmployees.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

        End If

        If rgEmployees.MasterTableView.Items.Count = 0 Then
            sdsAccumulators.SelectParameters.Item("P_EMP_PAY_INFO_ID").DefaultValue = "0"
            rgAccumulators.Rebind()
        End If

        If rgEmployees.EditItems.Count <> 0 Then
            rgEmployees.SelectedIndexes.Add(rgEmployees.EditItems.Item(0).ItemIndex)
            rgEmployees.MasterTableView.Items(rgEmployees.EditItems.Item(0).ItemIndex).Selected = True
            rgEmployees.EditItems.Item(0).FireCommandEvent("RowClick", "")

        End If

        If rgEmployees.EditIndexes.Count = 1 Then
            rgEmployees.ClientSettings.Selecting.AllowRowSelect = False
            rgEmployees.ClientSettings.EnablePostBackOnRowClick = False
        End If

        'To Hide/Show filter
        If rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgEmployees.AllowFilteringByColumn Then
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgEmployees.AllowFilteringByColumn Then
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgAccumulators_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccumulators.ItemCommand
        If e.CommandName = "RowClick" Then
            rgBuckets.Rebind()
            rgTransactions.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgAccumulators.Rebind()
        End If

        'To hide & show Filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgAccumulators.AllowFilteringByColumn = True
                rgAccumulators.Rebind()
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf e.CommandName = "RemoveFilter" Then
                rgAccumulators.AllowFilteringByColumn = False
                ClearEditPayFilterExpression(rgAccumulators)
                rgAccumulators.Rebind()
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearEditPayFilterExpression(rgAccumulators)
                rgAccumulators.Rebind()
                rgAccumulators.AllowFilteringByColumn = True
            End If
        End If

    End Sub

    Protected Sub rgAccumulators_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAccumulators.PreRender
        If rgAccumulators.MasterTableView.Items.Count > 0 And rgAccumulators.SelectedItems.Count = 0 And rgAccumulators.EditIndexes.Count = 0 And Not rgAccumulators.MasterTableView.IsItemInserted Then
            rgAccumulators.SelectedIndexes.Add(0)
            rgAccumulators.MasterTableView.Items(0).Selected = True
            rgAccumulators.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgAccumulators.EditItems.Count <> 0 Then
            rgAccumulators.SelectedIndexes.Add(rgAccumulators.EditItems.Item(0).ItemIndex)
            rgAccumulators.MasterTableView.Items(rgAccumulators.EditItems.Item(0).ItemIndex).Selected = True
            rgAccumulators.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgAccumulators.MasterTableView.Items.Count = 0 Then
            rgBuckets.Rebind()
            rgTransactions.Rebind()
        End If

        If rgAccumulators.EditIndexes.Count = 1 Then
            rgAccumulators.ClientSettings.Selecting.AllowRowSelect = False
            rgAccumulators.ClientSettings.EnablePostBackOnRowClick = False
        End If

        'To Hide/Show filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAccumulators.AllowFilteringByColumn Then
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAccumulators.AllowFilteringByColumn Then
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsBuckets_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBuckets.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PAY_ACC_ID=" & If(rgAccumulators.SelectedValue Is Nothing, "0", rgAccumulators.SelectedValue)

        If rgBuckets.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgBuckets, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTransactions_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTransactions.Inserted
        If e.Exception Is Nothing Then
            EPkey = DirectCast(e.Entity, PayrollDetailModel.PAYROLL_ACCUM_TXNS).PAY_ACC_TXN_ID
        End If

    End Sub

    Protected Sub edsTransactions_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTransactions.Inserting
        TryCast(e.Entity, PayrollDetailModel.PAYROLL_ACCUM_TXNS).TXN_TYPE = ""
        Dim lblCheckDate As String = ""
        Dim ExpSelItems As String = ""
        If rgEmployees.SelectedValue <> Nothing And rgAccumulators.SelectedValue <> Nothing Then
            TryCast(e.Entity, PayrollDetailModel.PAYROLL_ACCUM_TXNS).TXN_TYPE = "MANUAL"
            Try
                con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                ExpSelItems = " SELECT " & _
                                       " TO_char(check_date, 'MM-DD-YYYY') check_date" & _
                                   " FROM " & _
                                       " payroll_txns " & _
                                   " WHERE " & _
                                           " pay_txn_id = " & hfPAYTXNID.Value

                cmd = New OracleCommand(ExpSelItems, con)
                lblCheckDate = cmd.ExecuteScalar()

            Catch ex As Exception
                ramEditPayrollAccumulators.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        TryCast(e.Entity, PayrollDetailModel.PAYROLL_ACCUM_TXNS).CHECK_DATE = lblCheckDate.ToString
        TryCast(e.Entity, PayrollDetailModel.PAYROLL_ACCUM_TXNS).PAY_ACC_ID = rgAccumulators.SelectedValue
        TryCast(e.Entity, PayrollDetailModel.PAYROLL_ACCUM_TXNS).PAY_DET_ID = rgEmployees.SelectedValue
    End Sub

    Protected Sub edsTransactions_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTransactions.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PAY_DET_ID=" & If(rgEmployees.SelectedValue Is Nothing, "0", rgEmployees.SelectedValue) & " AND it.PAY_ACC_ID=" & If(rgAccumulators.SelectedValue Is Nothing, "0", rgAccumulators.SelectedValue)

        If rgTransactions.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgTransactions, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub rgBuckets_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBuckets.ItemCommand

        If e.CommandName = "RowClick" Then
            rdfClosingBalance.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgBuckets.Rebind()
        End If

        'To hide & show Filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.CommandName = "ShowFilter" Then
                rgBuckets.AllowFilteringByColumn = True
                rgBuckets.Rebind()
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf e.CommandName = "RemoveFilter" Then
                rgBuckets.AllowFilteringByColumn = False
                ClearEditPayFilterExpression(rgBuckets)
                rgBuckets.Rebind()
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            ElseIf e.CommandName = "ClearFilter" Then
                ClearEditPayFilterExpression(rgBuckets)
                rgBuckets.Rebind()
                rgBuckets.AllowFilteringByColumn = True
            End If
        End If


    End Sub

    Protected Sub rgBuckets_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBuckets.PreRender
        If rgBuckets.MasterTableView.Items.Count > 0 And rgBuckets.SelectedItems.Count = 0 And Not rgBuckets.MasterTableView.IsItemInserted Then
            rgBuckets.SelectedIndexes.Add(0)
            rgBuckets.MasterTableView.Items(0).Selected = True
            rgBuckets.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgBuckets.MasterTableView.Items.Count = 0 Then
            rdfClosingBalance.Rebind()
        End If

        If rgBuckets.EditItems.Count <> 0 Then
            rgBuckets.SelectedIndexes.Add(rgBuckets.EditItems.Item(0).ItemIndex)
            rgBuckets.MasterTableView.Items(rgBuckets.EditItems.Item(0).ItemIndex).Selected = True
            rgBuckets.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgBuckets.EditIndexes.Count = 1 Then
            rgBuckets.ClientSettings.Selecting.AllowRowSelect = False
            rgBuckets.ClientSettings.EnablePostBackOnRowClick = False
        End If

        'To Hide/Show filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBuckets.AllowFilteringByColumn Then
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgBuckets.AllowFilteringByColumn Then
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBuckets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgTransactions_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTransactions.ItemCommand
        If e.CommandName = "RowClick" Then
            EPkey = ""
            rdfClosingBalance.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgTransactions.AllowFilteringByColumn = False
            ClearEditPayFilterExpression(rgTransactions)
            rgTransactions.MasterTableView.ClearSelectedItems()
            rgTransactions.Rebind()
            hfAccSaveChanges.Value = "yes"
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Then
            rgTransactions.ClientSettings.Scrolling.FrozenColumnsCount = 1
            rgTransactions.ClientSettings.Scrolling.ScrollLeft = True
        End If

        'To hide & show Filter
        Dim cmdTraItem As GridCommandItem = DirectCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgTransactions.AllowFilteringByColumn = True
            rgTransactions.Rebind()
            TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTransactions.AllowFilteringByColumn = False
            ClearEditPayFilterExpression(rgTransactions)
            rgTransactions.Rebind()
            TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearEditPayFilterExpression(rgTransactions)
            rgTransactions.Rebind()
            rgTransactions.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgTransactions.Rebind()
        End If


        Dim cbActiveFlag As CheckBox = DirectCast(e.Item.FindControl("cbActiveFlag"), CheckBox)
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            edsTransactions.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(cbActiveFlag.Checked, "Y", "N")
            edsTransactions.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(cbActiveFlag.Checked, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EPkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_ACC_TXN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            EPkey = ""
            rgTransactions.MasterTableView.ClearSelectedItems()
            rdfClosingBalance.Rebind()
        End If

    End Sub

    Protected Sub rgTransactions_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTransactions.PreRender

        If EPkey = "" Then
            If rgTransactions.MasterTableView.Items.Count > 0 And rgTransactions.SelectedItems.Count = 0 And Not rgTransactions.MasterTableView.IsItemInserted Then
                rgTransactions.SelectedIndexes.Add(0)
                rgTransactions.Items(0).Selected = True
                rgTransactions.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgTransactions.MasterTableView.FindItemByKeyValue("PAY_ACC_TXN_ID", Convert.ToInt32(EPkey)) IsNot Nothing Then
                rgTransactions.MasterTableView.FindItemByKeyValue("PAY_ACC_TXN_ID", Convert.ToInt32(EPkey)).Selected = True
            End If
        End If

        If rgTransactions.EditItems.Count <> 0 Then
            rgTransactions.SelectedIndexes.Add(rgTransactions.EditItems.Item(0).ItemIndex)
            rgTransactions.MasterTableView.Items(rgTransactions.EditItems.Item(0).ItemIndex).Selected = True
            rgTransactions.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgTransactions.MasterTableView.Items.Count = 0 Then
            rdfClosingBalance.Rebind()
        End If

        If rgTransactions.EditIndexes.Count = 1 Or rgTransactions.MasterTableView.IsItemInserted Then
            rgTransactions.ClientSettings.Selecting.AllowRowSelect = False
            rgTransactions.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgTransactions.ClientSettings.Selecting.AllowRowSelect = True
            rgTransactions.ClientSettings.EnablePostBackOnRowClick = True
        End If

        'To Hide/Show filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTransactions.AllowFilteringByColumn Then
                TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTransactions.AllowFilteringByColumn Then
                TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgTransactions_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTransactions.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdTraItem As GridCommandItem = DirectCast(rgTransactions.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgTransactions.EditIndexes.Count > 0 Or rgTransactions.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("TxntypeEditcmdcolumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted = False Then
                rgTransactions.MasterTableView.GetColumn("TxntypeEditcmdcolumn").Visible = False
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                rgTransactions.MasterTableView.GetColumn("TxntypeEditcmdcolumn").Visible = True
                DirectCast(cmdTraItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdTraItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdTraItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdTraItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdTraItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdTraItem.FindControl("lnkAddTransactions"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdTraItem.FindControl("lnkAddTransactions"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdTraItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTransactions.MasterTableView.IsItemInserted Then
                rgTransactions.ClientSettings.Scrolling.FrozenColumnsCount = 0
                rgTransactions.ClientSettings.Scrolling.ScrollLeft = True
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbAmount As RadNumericTextBox = TryCast(edititem("AMOUNT").FindControl("rntbAmount"), RadNumericTextBox)
                'rntbAmount.Focus()
                rntbAmount.Value = 0
                TryCast(edititem("UNITS").FindControl("rntbUnits"), RadNumericTextBox).Value = 0
                TryCast(edititem("SUBJECT_WAGES").FindControl("rntbSubjectWages"), RadNumericTextBox).Value = 0
                TryCast(edititem("GROSS_WAGES").FindControl("rntbGrossWages"), RadNumericTextBox).Value = 0
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
        If TypeOf e.Item Is GridEditableItem And e.Item.IsInEditMode Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim lblTxnType As Label = TryCast(edititem("TXN_TYPE").FindControl("lblITxnType"), Label)
            lblTxnType.Text = ""
            Dim lblCheckDate As Label = TryCast(edititem("CHECK_DATE").FindControl("lblCheckDate"), Label)
            Dim ExpSelItems As String = ""
            If rgEmployees.SelectedValue <> Nothing And rgAccumulators.SelectedValue <> Nothing Then
                lblTxnType.Text = "MANUAL"
                Try
                    con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                    con.Open()
                    ExpSelItems = " SELECT " & _
                                           " TO_char(check_date, 'MM-DD-YYYY') check_date" & _
                                       " FROM " & _
                                           " payroll_txns " & _
                                       " WHERE " & _
                                               " pay_txn_id = " & hfPAYTXNID.Value

                    cmd = New OracleCommand(ExpSelItems, con)
                    lblCheckDate.Text = cmd.ExecuteScalar()

                Catch ex As Exception
                    ramEditPayrollAccumulators.Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try

            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTransactions.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                If TryCast(edititem("TXN_TYPE").FindControl("lblITxnType"), Label).Text = "MANUAL" Then
                    TryCast(edititem("COMMENTS").FindControl("lblMandComment"), Label).Visible = True
                    TryCast(edititem("COMMENTS").FindControl("rfvComment"), RequiredFieldValidator).Enabled = True
                Else
                    TryCast(edititem("COMMENTS").FindControl("lblMandComment"), Label).Visible = False
                    TryCast(edititem("COMMENTS").FindControl("rfvComment"), RequiredFieldValidator).Enabled = False
                End If
            End If
        End If

    End Sub

    Protected Sub edsClosingBalance_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClosingBalance.Selecting

        If rgBuckets.SelectedValue IsNot Nothing And rgTransactions.SelectedValue IsNot Nothing Then
            e.DataSource.Where = "it.PAY_ACC_BUC_ID = " & rgBuckets.SelectedValue & " AND it.PAY_ACC_TXN_ID = " & rgTransactions.SelectedValue
        Else
            e.DataSource.Where = "it.PAY_ACC_TXN_HISTORY_ID = 0"
        End If
    End Sub

    Public Sub ClearEditPayFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            ElseIf TypeOf ProviderCol Is GridBoundColumn Then
                Dim ProviderClmn As GridBoundColumn = TryCast(ProviderCol, GridBoundColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgEmployees.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEmployees.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEmployees.MasterTableView.GetColumn("PAY_CHECK_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgEmployees.MasterTableView.GetColumn("FILING_STATUS_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEmployees.MasterTableView.GetColumn("PAY_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEmployees.MasterTableView.GetColumn("FID_SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgAccumulators.MasterTableView.GetColumn("L_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAccumulators.MasterTableView.GetColumn("ACCUM_FOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAccumulators.MasterTableView.GetColumn("L_CONTEXT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith


        rgBuckets.MasterTableView.GetColumn("BUCKET_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBuckets.MasterTableView.GetColumn("BUCKET_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgBuckets.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBuckets.MasterTableView.GetColumn("SUBJECT_WAGES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBuckets.MasterTableView.GetColumn("UNITS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBuckets.MasterTableView.GetColumn("GROSS_WAGES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgBuckets.MasterTableView.GetColumn("BUCKET_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo


        rgTransactions.MasterTableView.GetColumn("TXN_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgTransactions.MasterTableView.GetColumn("CHECK_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTransactions.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTransactions.MasterTableView.GetColumn("UNITS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTransactions.MasterTableView.GetColumn("SUBJECT_WAGES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTransactions.MasterTableView.GetColumn("GROSS_WAGES").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgTransactions.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connStr As New ConnString
        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " & _
                                " cphv.grp_num Grp_Num " & _
                                ", cphv.grp_id GRP_ID " & _
                                ", cphv.pay_hdr_id PAY_HDR_ID " & _
                                ", cphv.pay_txn_id PAY_TXN_ID " & _
                                ", cphv.payroll_type PAYROLL_TYPE " & _
                                " ,TO_CHAR(payroll_date, 'MM-DD-YYYY') PAYROLL_DATE " & _
                                " ,TO_CHAR(check_date, 'MM-DD-YYYY') CHECK_DATE " & _
                                ", cphv.status STATUS " & _
                                ", cphv.group_name GROUP_NAME " & _
                      " FROM " & _
                                 " client_payroll_hdrs_view cphv " & _
                      " WHERE status='NEW' "


            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPayroll As New OracleDataAdapter(cmd)
            Dim dtPayroll As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daPayroll.Fill(dtPayroll)
                For Each dtRow As DataRow In dtPayroll.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("Grp_Num").ToString()
                    itemData.Value = dtRow("PAY_HDR_ID").ToString()
                    itemData.Attributes("Grp_Num") = dtRow("Grp_Num").ToString()
                    itemData.Attributes("GRP_ID") = dtRow("GRP_ID").ToString()
                    itemData.Attributes("PAY_HDR_ID") = dtRow("PAY_HDR_ID").ToString()
                    itemData.Attributes("PAY_TXN_ID") = dtRow("PAY_TXN_ID").ToString()
                    itemData.Attributes("Payroll_Type") = dtRow("Payroll_Type").ToString()
                    itemData.Attributes("Payroll_Date") = dtRow("Payroll_Date").ToString()
                    itemData.Attributes("Check_Date") = dtRow("Check_Date").ToString()
                    itemData.Attributes("Status") = dtRow("Status").ToString()
                    itemData.Attributes("Group_Name") = dtRow("Group_Name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPayroll.Dispose()
                daPayroll.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgTransactions_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTransactions.ItemInserted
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
End Class
































