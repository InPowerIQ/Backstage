'' Purpose : To Create Manual Card Transactions 

''      Who                   When                What  
''   ----------             -----------           -------
''     Bala                  14-10-2015           Initial
''
''     Bala                  02-Nov-2015          Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment.
''
''     Saranya A             07-Jan-2015          Revisit the page
''
''     Vignesh               12-Sep-2016          Added Stylesheet Link.
''     
''     M.Ushanandhini        12-Jan-2017          Converting EntityDataSource to SqlDataSource for Performance Enhancement 
''
''     Anisha A              02-Jan-2020          Added new column Member Id and removed No of Cards columns in rgManualCardTxns grid for Member ID changes.
''
''     Divya V               31-Mar-2020          Cloud Migration - Changed Varchar as char with size 2000
''
''     Priyadharshini P      15-Jan-2021          Changed char size as 500 for Cloud Migration

Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services

Partial Class Cards_ManualCardTxns
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString
    Dim ManuCard As String
    Dim con As New OracleConnection

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfSaveChang.Value = ""
        sdsManualCard.ConnectionString = l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_constr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

    End Sub

    Protected Sub rgManualCardTxns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgManualCardTxns.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim crd_txn_id As String = ""
            Dim p_cob_flag As String = ""
            Dim p_plan_types As String = ""
            Dim p_pln_id As String = ""
            Dim p_grp_emp_addr As String = ""
            Dim PlanTypes As String = ""
            Dim p_no_of_cards As String = ""
            Dim p_card_eff_date As String = ""
            Dim p_net_pty_id As String = ""

            If e.CommandName = "PerformInsert" Then
                PlanTypes = DirectCast(e.Item.FindControl("rtbPlanTypes"), RadTextBox).Text
                If PlanTypes = "Medical" Then
                    p_plan_types = "M"
                ElseIf PlanTypes = "Dental" Then
                    p_plan_types = "D"
                Else
                    p_plan_types = "Both"
                End If

                p_grp_emp_addr = DirectCast(e.Item.FindControl("rcbGrpEmpAddrees"), RadComboBox).SelectedValue.ToString
                p_card_eff_date = Format(DirectCast(e.Item.FindControl("rdpCardEffDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy")
                p_net_pty_id = DirectCast(e.Item.FindControl("rcbNetwork"), RadComboBox).SelectedValue.ToString
                p_cob_flag = DirectCast(e.Item.FindControl("cbCobra"), CheckBox).Checked
                ManualCardTxns_Insert_Update_Delete("INSERT", "", hfPlanID.Value, IIf(p_cob_flag = True, "Y", "N"), p_plan_types, hfPtyID.Value, hfGroupPtyId.Value, p_card_eff_date, p_grp_emp_addr, hfGroupId.Value, p_net_pty_id)

            End If

            If e.CommandName = "Delete" Then
                ManualCardTxns_Insert_Update_Delete("DELETE", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("crd_txn_id").ToString, "", "", "", "", "", "", "", "", "")
            End If

            If e.CommandName = "Update" Then
                PlanTypes = DirectCast(e.Item.FindControl("rtbPlanTypes"), RadTextBox).Text
                If PlanTypes = "Medical" Then
                    p_plan_types = "M"
                ElseIf PlanTypes = "Dental" Then
                    p_plan_types = "D"
                Else
                    p_plan_types = "Both"
                End If
                crd_txn_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("crd_txn_id").ToString()
                p_cob_flag = DirectCast(e.Item.FindControl("cbCobra"), CheckBox).Checked
                ManualCardTxns_Insert_Update_Delete("UPDATE", crd_txn_id, hfPlanID.Value, IIf(p_cob_flag = True, "Y", "N"), p_plan_types, hfPtyID.Value, hfGroupPtyId.Value, Format(DirectCast(e.Item.FindControl("rdpCardEffDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy"), DirectCast(e.Item.FindControl("rcbGrpEmpAddrees"), RadComboBox).SelectedValue.ToString, hfGroupId.Value, DirectCast(e.Item.FindControl("rcbNetwork"), RadComboBox).SelectedValue.ToString)
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ManuCard = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("crd_txn_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ManuCard = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgManualCardTxns.AllowFilteringByColumn = False
            ManualCardTxnsClearFilter(rgManualCardTxns)
            rgManualCardTxns.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveChang.Value = "YES"
            rgManualCardTxns.ClientSettings.Selecting.AllowRowSelect = False
            rgManualCardTxns.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgManualCardTxns.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgManualCardTxns.AllowFilteringByColumn = True
            ManualCardTxnsClearFilter(rgManualCardTxns)
            TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgManualCardTxns.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgManualCardTxns.AllowFilteringByColumn = False
            rgManualCardTxns.Rebind()
            TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ManualCardTxnsClearFilter(rgManualCardTxns)
        End If

    End Sub

    Private Sub ManualCardTxns_Insert_Update_Delete(ByVal CommandName As String, ByVal P_CRD_TXN_ID As String, ByVal P_PLN_ID As String, ByVal P_COB_FLAG As String, ByVal P_PLAN_TYPES As String, ByVal P_REL_PTY_ID As String, ByVal P_PRINCIPAL_PTY_ID As String, ByVal P_CARD_EFF_DATE As String, ByVal P_GRP_EMP_ADDR As String, ByVal P_GRP_ID As String, ByVal P_NET_PTY_ID As String)
        Dim cmd As New OracleCommand
        Dim Query As String = ""
        Dim CardTxnId As OracleParameter
        Dim errMsg As New OracleParameter
        Try
            con.Open()
            Query = " BEGIN " &
                              " IF :P_MODE = 'INSERT' THEN " &
                              " /* -- Insert the records*/" &
                                  " INSERT INTO" &
                                        " card_txns " &
                                         " ( " &
                                         " pln_id " &
                                         "	, cobra_flag " &
                                         "	, plan_types" &
                                         " , no_of_cards " &
                                         "	, related_pty_id " &
                                         " , principal_pty_id " &
                                         " , card_eff_date " &
                                         " , grp_emp_address " &
                                         " , grp_id " &
                                         " , network_pty_id " &
                                         " , txn_source_type " &
                                         " ) " &
                                         " VALUES " &
                                         " ( " &
                                         " :P_PLN_ID " &
                                         " , :P_COB_FLAG " &
                                         " , :P_PLAN_TYPES " &
                                         " , :P_NO_OF_CARDS " &
                                         " , :P_REL_PTY_ID " &
                                         " , :P_PRINCIPAL_PTY_ID " &
                                         " , :P_CARD_EFF_DATE " &
                                         " , :P_GRP_EMP_ADDR " &
                                         " , :P_GRP_ID " &
                                         " , :P_NET_PTY_ID " &
                                         " , 'M' " &
                                         " ) " &
                                         " RETURNING CRD_TXN_ID INTO :P_CRD_TXN_ID ; " &
                      " ELSIF :P_MODE = 'UPDATE' THEN " &
                      " /* -- Update the records */ " &
                                      " UPDATE " &
                                      " card_txns " &
                                      " SET " &
                                      " pln_id		= :P_PLN_ID " &
                                     " , cobra_flag	= :P_COB_FLAG " &
                                     " , plan_types = :P_PLAN_TYPES " &
                                     " , principal_pty_id	= :P_PRINCIPAL_PTY_ID " &
                                     " , network_pty_id	= :P_NET_PTY_ID " &
                                     " , related_pty_id	= :P_REL_PTY_ID " &
                                     " , card_eff_date	= :P_CARD_EFF_DATE " &
                                     " , no_of_cards	= :P_NO_OF_CARDS " &
                                     " , grp_emp_address = :P_GRP_EMP_ADDR " &
                                     " , grp_id		= :P_GRP_ID " &
                                     " WHERE " &
                                     " crd_txn_id = :P_CRD_TXN_ID; " &
                                " ELSE " &
                                " /* -- Delete the records */" &
                                      " DELETE FROM card_txns WHERE crd_txn_id = :P_CRD_TXN_ID ; " &
                                " END IF ; " &
                         " :P_MESSAGE := 'SUCCESS' ; " &
                         "  EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'Error in Saving Manual Card Txns  - ' || SQLERRM ; " &
                                " ROLLBACK ; " &
                  " END ; "
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            CardTxnId = New OracleParameter("P_CRD_TXN_ID", OracleType.Number, 10)
            CardTxnId.Direction = ParameterDirection.InputOutput
            If P_CRD_TXN_ID = "" Then
                CardTxnId.Value = DBNull.Value
            Else
                CardTxnId.Value = P_CRD_TXN_ID
            End If
            If CommandName = "DELETE" Then
                cmd.Parameters.Add("P_CRD_TXN_ID", OracleType.Number, 10).Value = P_CRD_TXN_ID
            End If
            cmd.Parameters.Add(CardTxnId)
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(P_PLN_ID = "", DBNull.Value, P_PLN_ID)
            cmd.Parameters.Add("P_COB_FLAG", OracleType.VarChar, 1).Value = IIf(P_COB_FLAG = "", DBNull.Value, P_COB_FLAG)
            cmd.Parameters.Add("P_PLAN_TYPES", OracleType.VarChar, 1).Value = IIf(P_PLAN_TYPES = "", DBNull.Value, P_PLAN_TYPES)
            cmd.Parameters.Add("P_NO_OF_CARDS", OracleType.Number, 38).Value = 1
            cmd.Parameters.Add("P_REL_PTY_ID", OracleType.Number, 10).Value = IIf(P_REL_PTY_ID = "", DBNull.Value, P_REL_PTY_ID)
            cmd.Parameters.Add("P_PRINCIPAL_PTY_ID", OracleType.Number, 10).Value = IIf(P_PRINCIPAL_PTY_ID = "", DBNull.Value, P_PRINCIPAL_PTY_ID)
            cmd.Parameters.Add("P_CARD_EFF_DATE", OracleType.DateTime).Value = IIf(P_CARD_EFF_DATE = "", DBNull.Value, P_CARD_EFF_DATE)
            cmd.Parameters.Add("P_GRP_EMP_ADDR", OracleType.VarChar).Value = IIf(P_GRP_EMP_ADDR = "", DBNull.Value, P_GRP_EMP_ADDR)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(P_GRP_ID = "", DBNull.Value, P_GRP_ID)
            cmd.Parameters.Add("P_NET_PTY_ID", OracleType.Number, 10).Value = IIf(P_NET_PTY_ID = "", DBNull.Value, P_NET_PTY_ID)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = CommandName
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If CommandName = "INSERT" Or CommandName = "UPDATE" Then
                    ManuCard = CardTxnId.Value
                End If
                If CommandName = "DELETE" Then
                    ManuCard = ""
                End If
            Else
                ramManualCardTxns.Alert(errMsg.Value.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramManualCardTxns.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub ManualCardTxnsClearFilter(ByVal filtergrid As RadGrid)
        For Each ManualCardTxnsCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf ManualCardTxnsCol Is GridTemplateColumn Then
                Dim ManualCardTxnsClumn As GridTemplateColumn = TryCast(ManualCardTxnsCol, GridTemplateColumn)
                ManualCardTxnsClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgManualCardTxns_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgManualCardTxns.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            TryCast(e.Item.FindControl("rtbPlanTypes"), RadTextBox).Text = "Medical"
        End If
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("ManualCardEditCmdClmn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("ManualCardDelcmdClmn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkManualCard"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkManualCardShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkManualCardClearFilter"), LinkButton).Visible = False
                lnkinsBtn.OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If


            'Hide edit and delete and add buttons
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkManualCard"), LinkButton).Text = "Edit Manual Card Txns : " + DataBinder.Eval(e.Item.DataItem, "GroupNum".ToString)
                DirectCast(cmdItem.FindControl("lnkManualCardClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkManualCardShowFilter"), LinkButton).Visible = False

                Dim GrpcomboItem As New RadComboBoxItem
                GrpcomboItem.Text = DataBinder.Eval(e.Item.DataItem, "GroupNum".ToString)
                GrpcomboItem.Value = DataBinder.Eval(e.Item.DataItem, "grp_id".ToString)
                TryCast(DirectCast(e.Item, GridEditableItem)("GroupNum").FindControl("rcbGroupNum"), RadComboBox).Items.Clear()
                TryCast(DirectCast(e.Item, GridEditableItem)("GroupNum").FindControl("rcbGroupNum"), RadComboBox).Items.Add(GrpcomboItem)
                TryCast(DirectCast(e.Item, GridEditableItem)("GroupNum").FindControl("rcbGroupNum"), RadComboBox).Items(0).Selected = True

                Dim SSNcomboItem As New RadComboBoxItem
                SSNcomboItem.Text = DataBinder.Eval(e.Item.DataItem, "FidSSN".ToString)
                SSNcomboItem.Value = DataBinder.Eval(e.Item.DataItem, "PtyId".ToString)
                TryCast(DirectCast(e.Item, GridEditableItem)("FidSSN").FindControl("rcbSSN"), RadComboBox).Items.Clear()
                TryCast(DirectCast(e.Item, GridEditableItem)("FidSSN").FindControl("rcbSSN"), RadComboBox).Items.Add(SSNcomboItem)
                TryCast(DirectCast(e.Item, GridEditableItem)("FidSSN").FindControl("rcbSSN"), RadComboBox).Items(0).Selected = True


                Dim rtbplnTyp As New RadTextBox
                rtbplnTyp.Text = DataBinder.Eval(e.Item.DataItem, "PlnTyp".ToString)
                If rtbplnTyp.Text = "M" Then
                    rtbplnTyp.Text = "Medical"
                ElseIf rtbplnTyp.Text = "D" Then
                    rtbplnTyp.Text = "Dental"
                Else
                    rtbplnTyp.Text = "Both"
                End If
                TryCast(DirectCast(e.Item, GridEditableItem)("PlnTyp").FindControl("rtbPlanTypes"), RadTextBox).Text.ToString()
                TryCast(DirectCast(e.Item, GridEditableItem)("PlnTyp").FindControl("rtbPlanTypes"), RadTextBox).Text = rtbplnTyp.Text

                Dim NetworkcomboItem As New RadComboBoxItem
                If TryCast(DirectCast(e.Item, GridEditableItem)("PtyNum").FindControl("rcbNetwork"), RadComboBox).Text <> "" Then
                    NetworkcomboItem.Text = DataBinder.Eval(e.Item.DataItem, "PtyNum".ToString)
                    NetworkcomboItem.Value = DataBinder.Eval(e.Item.DataItem, "PtyId".ToString)
                Else
                    NetworkcomboItem.Text = ""
                    NetworkcomboItem.Value = ""
                End If
                TryCast(DirectCast(e.Item, GridEditableItem)("PtyNum").FindControl("rcbNetwork"), RadComboBox).Items.Clear()
                TryCast(DirectCast(e.Item, GridEditableItem)("PtyNum").FindControl("rcbNetwork"), RadComboBox).Items.Add(NetworkcomboItem)
                TryCast(DirectCast(e.Item, GridEditableItem)("PtyNum").FindControl("rcbNetwork"), RadComboBox).Items(0).Selected = True

                DirectCast(cmdItem.FindControl("lnkManualCard"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkManualCard"), LinkButton).Style.Add("Cursor", "default")
            End If

            If rgManualCardTxns.EditIndexes.Count > 0 Or rgManualCardTxns.MasterTableView.IsItemInserted Then
                If e.Item.IsInEditMode = False Then
                    btnDelete.Visible = False
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgManualCardTxns.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbGroupNum As RadComboBox = TryCast(edititem("GroupNum").FindControl("rcbGroupNum"), RadComboBox)
                    rcbGroupNum.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgManualCardTxns.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbGroupNum As RadComboBox = TryCast(edititem("GroupNum").FindControl("rcbGroupNum"), RadComboBox)
                    rcbGroupNum.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If
        End If
    End Sub

    Protected Sub rgManualCardTxns_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgManualCardTxns.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgManualCardTxns_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgManualCardTxns.ItemInserted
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

    Protected Sub rgManualCardTxns_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgManualCardTxns.ItemUpdated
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

    Protected Sub rgManualCardTxns_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgManualCardTxns.PreRender
        If ManuCard = "" Then
            If rgManualCardTxns.Items.Count > 0 And rgManualCardTxns.EditIndexes.Count = 0 And Not rgManualCardTxns.MasterTableView.IsItemInserted And rgManualCardTxns.SelectedIndexes.Count = 0 Then
                rgManualCardTxns.Items(0).Selected = True
                rgManualCardTxns.SelectedIndexes.Add(0)
            End If
        Else
            If rgManualCardTxns.MasterTableView.FindItemByKeyValue("crd_txn_id", Convert.ToDecimal(ManuCard)) IsNot Nothing Then
                rgManualCardTxns.MasterTableView.FindItemByKeyValue("crd_txn_id", Convert.ToDecimal(ManuCard)).Selected = True
            End If
        End If

        If rgManualCardTxns.EditIndexes.Count > 0 Then
            rgManualCardTxns.EditItems(0).Selected = True
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgManualCardTxns.AllowFilteringByColumn Then
                TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgManualCardTxns.AllowFilteringByColumn Then
                TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgManualCardTxns.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkManualCardClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgManualCardTxns.MasterTableView.GetColumn("GroupNum").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("GroupNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgManualCardTxns.MasterTableView.GetColumn("PlanNum").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("PlanNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgManualCardTxns.MasterTableView.GetColumn("Effdate").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("Effdate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgManualCardTxns.MasterTableView.GetColumn("FidSSN").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("FidSSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgManualCardTxns.MasterTableView.GetColumn("CardEffDate").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("CardEffDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgManualCardTxns.MasterTableView.GetColumn("PtyNum").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("PtyNum").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgManualCardTxns.MasterTableView.GetColumn("Lastname").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("Lastname").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgManualCardTxns.MasterTableView.GetColumn("Firstname").CurrentFilterValue = "" Then
            rgManualCardTxns.MasterTableView.GetColumn("Firstname").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanType(ByVal ptyID As String, ByVal selPlanID As String) As String
        Dim retMsg As String = "SUCCESS"
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim msg As OracleParameter
        Dim PlanType As OracleParameter
        Dim Planid As OracleParameter
        Dim l_connStr As New ConnString

        Try
            Dim PlanTypeQuery As String = " DECLARE " & _
                                                    "	l_pln_typ_id    	plan_types.pln_typ_id%TYPE; " & _
                                                    "	l_pln_typ_code  	plan_types.pln_typ_code%TYPE; " & _
                                                    "	l_no_of_plans   	number(3); " & _
                                                    "	l_pln_id        	plans.pln_id%TYPE := :P_PLN_ID ; " & _
                                                    " BEGIN " & _
                                                    "	SELECT pt.pln_typ_id,pt.pln_typ_code " & _
                                                    "	INTO   l_pln_typ_id,l_pln_typ_code " & _
                                                    "	FROM   plans pln " & _
                                                    "		,plan_types pt " & _
                                                    "	WHERE  pln.pln_id = :P_PLN_ID  " & _
                                                    "		AND    pln.pln_typ_id = pt.pln_typ_id; " & _
                                                    "	IF l_pln_typ_code = 'DENTAL' THEN " & _
                                                    "		:P_PLAN_TYPES := 'Dental'; " & _
                                                    "	END IF; " & _
                                                    "	IF l_pln_typ_code = 'MEDICAL' THEN " & _
                                                    "		:P_PLAN_TYPES := 'Medical'; " & _
                                                    "	END IF; " & _
                                                    "	SELECT " & _
                                                    "		COUNT(*) " & _
                                                    "	INTO    " & _
                                                    "		l_no_of_plans " & _
                                                    "	FROM " & _
                                                    "		plan_participants pp " & _
                                                    "		, plans p " & _
                                                    "		, plan_types pt " & _
                                                    "		, txn_plan_types tpt " & _
                                                    "	WHERE   " & _
                                                    "		pp.pty_id = :P_RELATED_PTY_ID " & _
                                                    "		AND NVL(pp.effective_date, pp.termination_date) >= pp.effective_date " & _
                                                    "		AND SYSDATE BETWEEN pp.effective_date AND NVL(pp.termination_date, p.termination_date) " & _
                                                    "		AND pp.pln_id = p.pln_id " & _
                                                    "		AND p.pln_typ_id <> l_pln_typ_id   " & _
                                                    "		AND p.id_card_flag = 'Y' " & _
                                                    "		AND p.pln_typ_id = pt.pln_typ_id " & _
                                                    "		AND pt.pln_typ_id = tpt.pln_typ_id        " & _
                                                    "		AND tpt.txn_type = 'C';   /* -- 'Card Txns' */ " & _
                                                    "	IF l_no_of_plans > 0 THEN " & _
                                                    "		IF l_pln_typ_code = 'DENTAL' THEN " & _
                                                    "			SELECT  " & _
                                                    "				p.pln_id " & _
                                                    "			INTO    " & _
                                                    "				l_pln_id " & _
                                                    "			FROM " & _
                                                    "				plan_participants pp " & _
                                                    "				, plans p " & _
                                                    "				, plan_types pt               " & _
                                                    "				, txn_plan_types tpt " & _
                                                    "			WHERE   " & _
                                                    "				pp.pty_id = :P_RELATED_PTY_ID " & _
                                                    "				AND NVL(pp.termination_date, pp.effective_date) >= pp.effective_date " & _
                                                    "				AND SYSDATE BETWEEN pp.effective_date AND NVL(pp.termination_date, p.termination_date) " & _
                                                    "				AND pp.pln_id = p.pln_id " & _
                                                    "				AND p.pln_typ_id <> l_pln_typ_id " & _
                                                    "				AND p.pln_typ_id = pt.pln_typ_id " & _
                                                    "				AND p.id_card_flag = 'Y' " & _
                                                    "				AND pt.pln_typ_code = 'MEDICAL'  " & _
                                                    "				AND pt.pln_typ_id = tpt.pln_typ_id " & _
                                                    "				AND tpt.txn_type = 'C';   /* -- 'Card Txns' */ " & _
                                                    "			:P_PLN_ID := l_pln_id; " & _
                                                    "		END IF ; " & _
                                                    " 	:P_PLAN_TYPES := 'Both'; " & _
                                                    "	END IF; " & _
                                                    "   :P_MESSAGE := 'SUCCESS' ; " & _
                                                    " EXCEPTION " & _
                                                    "   WHEN OTHERS THEN " & _
                                               "       :P_MESSAGE := 'ERROR : ' || SQLERRM ; " & _
                                                    " END; "
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(PlanTypeQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_RELATED_PTY_ID", OracleType.Number, 10).Value = ptyID
            Planid = New OracleParameter("P_PLN_ID", OracleType.Char, 20)
            Planid.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(Planid)
            Planid.Value = selPlanID
            PlanType = New OracleParameter("P_PLAN_TYPES", OracleType.Char, 500)
            PlanType.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PlanType)
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()
            Planid.Value = Planid.Value.ToString().Trim()
            PlanType.Value = PlanType.Value.ToString().Trim()
            msg.Value = msg.Value.ToString().Trim()
            If msg.Value <> "SUCCESS" Then
                retMsg = "ERROR|" & msg.Value.ToString.Replace("""", "'")
            Else
                retMsg = "SUCCESS|" & PlanType.Value
            End If

        Catch ex As Exception
            retMsg = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNetwork(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim PlanID As String = ""
        Dim PtyID As String = ""
        Dim EffDate As String = ""
        matchStr = context("matchStr").ToString.ToUpper & "%"
        Dim l_constr As New ConnString

        PlanID = context("PlanID").ToString
        PtyID = context("PtyID").ToString
        EffDate = context("EffDate").ToString

        EnterKeyCond = String.Format(" AND ( pty_num LIKE '{0}' OR name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                                             " pty_num " & _
                                                " , name  " & _
                                                " , pty_id" & _
                                                " , fid_ssn " & _
                                            " FROM " & _
                                                " network_view " & _
                                            " WHERE " & _
                                            "       pty_id IN ( " & _
                                            "                SELECT   " & _
                                            "                   pln_pn.pty_id " & _
                                            "                FROM " & _
                                            "                    plans			p  " & _
                                            "                    , plan_participants		pp  " & _
                                            "                    , part_provider_networks	ppn " & _
                                            "                     , plan_provider_networks	pln_pn   " & _
                                            "               WHERE " & _
                                            "                     p.pln_id = " & PlanID & _
                                            "                     AND pp.pln_id = p.pln_id  " & _
                                            "                     AND pp.pty_id = " & PtyID & _
                                            "                     AND '" & EffDate & "' BETWEEN trunc(pp.effective_date) AND trunc(NVL(pp.termination_date, p.termination_date)) " & _
                                            "                     AND pp.pln_prt_id = ppn.pln_prt_id " & _
                                            "                     AND '" & EffDate & "' BETWEEN trunc(ppn.effective_date) AND trunc(NVL(ppn.termination_date,(NVL(pp.termination_date, p.termination_date)))) " & _
                                            "                     AND ppn.pln_net_id = pln_pn.pln_net_id " & _
                                            "                 ) " & _
                                                       EnterKeyCond &
                                            "    ORDER BY  " & _
                                            " pty_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()
            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
