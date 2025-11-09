'=====================================================================================
'' Purpose : To manage Bank Accounts for Groups.

''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              14-Jul-2016           Initial
''
'======================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class PM_ManageBankAccounts
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim cbShowAllIsChecked As Boolean = False
    Dim pmGrpBnkAccId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPMGrpBankAcc.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMSoftcareClaimHoldsModel")

        If Page.IsPostBack Then
            Dim cmdItem As GridCommandItem = DirectCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            cbShowAllIsChecked = DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox).Checked
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroupAmdBillInfo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " g.grp_num " & _
                             " , g.name " & _
                             " , gabi.grp_amd_bil_info_id " & _
                        " FROM " & _
                             " group_amd_billing_info gabi " & _
                             " JOIN groups g ON (g.grp_id = gabi.grp_id) " & _
                        " WHERE " & _
                            EnterKeyCond &
                        " ORDER BY " & _
                             " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrpBimInfo As New OracleDataAdapter(cmd)
            Dim dtGrpBimInfo As New DataTable()

            Try
                con.Open()
                daGrpBimInfo.Fill(dtGrpBimInfo)
                For Each dtRow As DataRow In dtGrpBimInfo.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_amd_bil_info_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                result = New Generic.List(Of RadComboBoxItemData)
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes.Add("ErrMsg", ex.Message.ToString.Replace("""", "'"))
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                daGrpBimInfo.Dispose()
                dtGrpBimInfo.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub edsPMGrpBankAcc_Deleted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPMGrpBankAcc.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsPMGrpBankAcc_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPMGrpBankAcc.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            pmGrpBnkAccId = DirectCast(e.Entity, PMSoftcareClaimHoldsModel.PM_GROUP_BANK_ACCOUNTS).PM_GRP_BNK_ACC_ID
        End If
    End Sub

    Protected Sub edsPMGrpBankAcc_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPMGrpBankAcc.Inserting
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            TryCast(e.Entity, PMSoftcareClaimHoldsModel.PM_GROUP_BANK_ACCOUNTS).GRP_AMD_BIL_INFO_ID = hfGrpAmdBilInfoID.Value
        End If
    End Sub

    Protected Sub edsPMGrpBankAcc_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPMGrpBankAcc.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            pmGrpBnkAccId = DirectCast(e.Entity, PMSoftcareClaimHoldsModel.PM_GROUP_BANK_ACCOUNTS).PM_GRP_BNK_ACC_ID
        End If
    End Sub

    Public Sub cbShowAll_OnCheckedChanged()
        rgPMGrpBankAccounts.Rebind()
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsPMGrpBankAcc_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPMGrpBankAcc.Selecting
        If rgPMGrpBankAccounts.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPMGrpBankAccounts, e.DataSource.Where).ToUpper
        End If
        If rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If cbShowAllIsChecked = False Then
                If e.DataSource.Where <> "" Then
                    e.DataSource.Where += " AND "
                End If
                e.DataSource.Where += " ((it.TO_DATE IS NOT NULL AND TRUNCATETIME(CurrentDateTime()) BETWEEN it.FROM_DATE AND it.TO_DATE) OR (it.TO_DATE IS NULL AND TRUNCATETIME(CurrentDateTime()) BETWEEN it.FROM_DATE AND TRUNCATETIME(CurrentDateTime()))) "
            End If
        End If
        If Not Page.IsPostBack Then
            e.DataSource.Where = " ((it.TO_DATE IS NOT NULL AND TRUNCATETIME(CurrentDateTime()) BETWEEN it.FROM_DATE AND it.TO_DATE) OR (it.TO_DATE IS NULL AND TRUNCATETIME(CurrentDateTime()) BETWEEN it.FROM_DATE AND TRUNCATETIME(CurrentDateTime()))) "
        End If
    End Sub

    Protected Sub rgPMGrpBankAccounts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPMGrpBankAccounts.ItemCommand
        If e.CommandName = "ClearFilter" Then
            ClearFilter(rgPMGrpBankAccounts)
        ElseIf e.CommandName = "ShowFilter" Then
            rgPMGrpBankAccounts.AllowFilteringByColumn = True
            rgPMGrpBankAccounts.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Or e.CommandName = "InitInsert" Then
            rgPMGrpBankAccounts.AllowFilteringByColumn = False
            ClearFilter(rgPMGrpBankAccounts)
            rgPMGrpBankAccounts.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                pmGrpBnkAccId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_GRP_BNK_ACC_ID").ToString
            End If
        End If
    End Sub

    Protected Sub ClearFilter(ByVal filterGrid As RadGrid)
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

    Protected Sub rgPMGrpBankAccounts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPMGrpBankAccounts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPMGrpBankAccounts.EditIndexes.Count > 0 Or rgPMGrpBankAccounts.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Bank Account for : " + DataBinder.Eval(e.Item.DataItem, "GROUP_AMD_BILLING_INFO.GROUPS.GRP_NUM").ToString
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lbShowFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim tdClearFilter As HtmlTableCell = DirectCast(cmdItem.FindControl("tdClearFilter"), HtmlTableCell)
                tdClearFilter.Style.Add("display", "none")
                Dim cbShowAll As CheckBox = DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox)
                cbShowAll.Enabled = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("tdClearFilter"), HtmlTableCell).Style.Add("display", "none")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                Dim cbShowAll As CheckBox = DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox)
                cbShowAll.Enabled = False
            End If

            'For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPMGrpBankAccounts.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rcbGroupAmdBillngInfo"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPMGrpBankAccounts.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("rcbAccHolder"), RadComboBox).Focus()
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgPMGrpBankAccounts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPMGrpBankAccounts.PreRender
        If rgPMGrpBankAccounts.AllowFilteringByColumn Then
            TryCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPMGrpBankAccounts.AllowFilteringByColumn Then
            TryCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("tdClearFilter"), HtmlTableCell).Style.Add("display", "none")
        End If

        If rgPMGrpBankAccounts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgPMGrpBankAccounts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPMGrpBankAccounts.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgPMGrpBankAccounts.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPMGrpBankAccounts.MasterTableView.GetColumn("ACCOUNT_HOLDER").CurrentFilterValue = "" Then
            rgPMGrpBankAccounts.MasterTableView.GetColumn("ACCOUNT_HOLDER").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPMGrpBankAccounts.MasterTableView.GetColumn("BANK_ACC_NUM").CurrentFilterValue = "" Then
            rgPMGrpBankAccounts.MasterTableView.GetColumn("BANK_ACC_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPMGrpBankAccounts.MasterTableView.GetColumn("BANK_NAME").CurrentFilterValue = "" Then
            rgPMGrpBankAccounts.MasterTableView.GetColumn("BANK_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPMGrpBankAccounts.MasterTableView.GetColumn("FROM_DATE").CurrentFilterValue = "" Then
            rgPMGrpBankAccounts.MasterTableView.GetColumn("FROM_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPMGrpBankAccounts.MasterTableView.GetColumn("TO_DATE").CurrentFilterValue = "" Then
            rgPMGrpBankAccounts.MasterTableView.GetColumn("TO_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        TryCast(rgPMGrpBankAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllIsChecked

        If pmGrpBnkAccId = "" Then
            If rgPMGrpBankAccounts.MasterTableView.Items.Count <> 0 And rgPMGrpBankAccounts.SelectedIndexes.Count = 0 And rgPMGrpBankAccounts.EditIndexes.Count = 0 And Not rgPMGrpBankAccounts.MasterTableView.IsItemInserted Then
                rgPMGrpBankAccounts.SelectedIndexes.Add(0)
                rgPMGrpBankAccounts.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgPMGrpBankAccounts.MasterTableView.FindItemByKeyValue("PM_GRP_BNK_ACC_ID", Convert.ToInt32(pmGrpBnkAccId)) IsNot Nothing Then
                rgPMGrpBankAccounts.MasterTableView.FindItemByKeyValue("PM_GRP_BNK_ACC_ID", Convert.ToInt32(pmGrpBnkAccId)).Selected = True
            Else
                rgPMGrpBankAccounts.SelectedIndexes.Add(0)
                rgPMGrpBankAccounts.MasterTableView.Items(0).Selected = True
            End If
        End If
        If rgPMGrpBankAccounts.EditItems.Count <> 0 Then
            rgPMGrpBankAccounts.SelectedIndexes.Add(rgPMGrpBankAccounts.EditItems.Item(0).ItemIndex)
            rgPMGrpBankAccounts.MasterTableView.Items(rgPMGrpBankAccounts.EditItems.Item(0).ItemIndex).Selected = True
        End If
    End Sub
End Class
