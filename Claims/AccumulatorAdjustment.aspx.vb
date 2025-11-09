''====================================================================================
'' Purpose :Entry the new Accumulator buckets and transaction  and Manipulating both table.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   06-Nov-2015          Initial
''
''  Malathy               23-May-2016          Initial
''
'' Nandhinidevi           13-sep-2016          Added Stylesheet
''
'' Vijayalakshmi          10-Oct-2016          Find RadButton changed to imageButton
''
''  B.Renuka              02-Jan-2020          Implemented member id
''
'' K.Sahimeenal           25-Mar-2020          To change the datatype of oracleParameter VarChar to Char
'======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Claims_AccumulatorAdjustment
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_acc_buc_id, l_acc_trn_id As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsAccumBucket.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAccCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAccrTypCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAccTranscations.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfRowSelect.Value = ""
    End Sub

    Protected Sub rgAccumBucket_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccumBucket.ItemCommand
        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_acc_buc_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("acc_buc_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_acc_buc_id = ""
        End If

        If e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "YES"
            rgAccumBucket.AllowFilteringByColumn = False
            rgClearFilter(rgAccumBucket)
            rgAccumBucket.MasterTableView.ClearSelectedItems()
            rgAccTranscations.Rebind()
            rgAccumBucket.ClientSettings.Selecting.AllowRowSelect = False
            rgAccumBucket.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAccumBucket.ClientSettings.Selecting.AllowRowSelect = True
            rgAccumBucket.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Then
            rgAccumBucket.ClientSettings.Selecting.AllowRowSelect = True
            rgAccumBucket.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "PerformInsert" Then
            Dim EffDate As String = Format(DirectCast(e.Item.FindControl("rdpEffectiveDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy").ToUpper
            Dim TermDate As String = Format(DirectCast(e.Item.FindControl("rdpTerminationDate"), RadDatePicker).SelectedDate, "dd-MMM-yyyy").ToUpper
            Dim AccID As Integer = DirectCast(e.Item.FindControl("rcbAccCode"), RadComboBox).SelectedValue.ToString
            Dim AccrTypID As Integer = DirectCast(e.Item.FindControl("rcbAccrTypCode"), RadComboBox).SelectedValue.ToString
            Dim rntbIndAccrUnit As String = DirectCast(e.Item.FindControl("rntbIndAccrUnit"), RadNumericTextBox).Text
            Dim rntbFamAccrUnit As String = DirectCast(e.Item.FindControl("rntbFamAccrUnit"), RadNumericTextBox).Text
            SaveAccumAdjust("INSERT", Nothing, EffDate, TermDate, hfAccumPtyID.Value, AccID, AccrTypID, rntbIndAccrUnit, rntbFamAccrUnit)

        ElseIf e.CommandName = "Delete" Then
            SaveAccumAdjust("DELETE", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("acc_buc_id").ToString, Nothing, Nothing, Nothing, Nothing, Nothing, Nothing, Nothing)

        ElseIf e.CommandName = "RowClick" Then
            l_acc_buc_id = ""
            rgAccTranscations.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgAccumBucket.AllowFilteringByColumn = True
            TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAccumBucket.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAccumBucket.AllowFilteringByColumn = False
            rgClearFilter(rgAccumBucket)
            TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAccumBucket.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgClearFilter(rgAccumBucket)
            rgAccumBucket.Rebind()
            rgAccumBucket.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgAccumBucket_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccumBucket.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem Then
                Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
                If rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                    Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                    If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                        TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    End If

                    'hide edit and delete imagebutton while editing
                    If rgAccumBucket.EditIndexes.Count > 0 Or rgAccumBucket.MasterTableView.IsItemInserted Then
                        If Not e.Item.IsInEditMode Then
                            TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                            TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                        End If
                    End If

                    ' hide add new record button and show add  imagebutton.
                    If e.Item.OwnerTableView.IsItemInserted Then
                        DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                        DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                        DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                        Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                        lnkinsBtn.OnClientClick = "return false"
                        lnkinsBtn.Style.Add("Cursor", "default")
                    End If
                End If
            End If

            'For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAccumBucket.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("acc_code").FindControl("rcbAccCode"), RadComboBox).Focus()
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 17
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 18
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

        End If
    End Sub

    Protected Sub rgAccumBucket_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAccumBucket.PreRender
        If l_acc_buc_id = "" Then
            If rgAccumBucket.Items.Count > 0 And rgAccumBucket.EditIndexes.Count = 0 And Not rgAccumBucket.MasterTableView.IsItemInserted And rgAccumBucket.SelectedIndexes.Count = 0 Then
                rgAccumBucket.Items(0).Selected = True
                rgAccumBucket.SelectedIndexes.Add(0)
                rgAccumBucket.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAccumBucket.MasterTableView.FindItemByKeyValue("acc_buc_id", Convert.ToDecimal(l_acc_buc_id)) IsNot Nothing Then
                rgAccumBucket.MasterTableView.FindItemByKeyValue("acc_buc_id", Convert.ToDecimal(l_acc_buc_id)).Selected = True
                rgAccumBucket.MasterTableView.FindItemByKeyValue("acc_buc_id", Convert.ToDecimal(l_acc_buc_id)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgAccumBucket.MasterTableView.Items.Count = 0 Then
            rgAccTranscations.Rebind()
        End If

        If rgAccumBucket.MasterTableView.IsItemInserted Then
            rgAccumBucket.ClientSettings.Selecting.AllowRowSelect = False
            rgAccumBucket.ClientSettings.EnablePostBackOnRowClick = False
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAccumBucket.AllowFilteringByColumn Then
                TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAccumBucket.AllowFilteringByColumn Then
                TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAccumBucket.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    Protected Sub rgAccTranscations_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccTranscations.ItemCommand
        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_acc_trn_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("acc_trn_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            l_acc_trn_id = ""
        End If

        If e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "YES"
            rgAccTranscations.AllowFilteringByColumn = False
            rgClearFilter(rgAccTranscations)
            rgAccTranscations.MasterTableView.ClearSelectedItems()
            rgAccTranscations.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAccTranscations.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Then
            rgAccTranscations.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Then
            Dim errMsg, AccTrnID As New OracleParameter
            Dim Query As String = ""
            Dim AccBucID As String = rgAccumBucket.MasterTableView.Items.Item(rgAccumBucket.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("acc_buc_id").ToString
            Try
                con.Open()
                'get_update_open_balance Procedure Implemented Here

                Query = " DECLARE " & _
                                " l_ind_accr_amt		NUMBER ; " & _
                                " l_fam_accr_amt		NUMBER ; " & _
                                " l_ind_accr_unit     NUMBER ; " & _
                                " l_fam_accr_unit     NUMBER ; " & _
                                " l_open_balance_indiv NUMBER  :=0; " & _
                                " l_open_balance_family NUMBER :=0 ; " & _
                        " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " & _
                                    " SELECT " & _
                                        "  ab.ind_accr_amt " & _
                                        " , ab.fam_accr_amt " & _
                                        " , ab.ind_accr_unit " & _
                                        " , ab.fam_accr_unit " & _
                                    " INTO " & _
                                        "  l_ind_accr_amt " & _
                                        ", l_fam_accr_amt " & _
                                        ", l_ind_accr_unit " & _
                                        ", l_fam_accr_unit " & _
                        " FROM " & _
                                    " accum_buckets ab " & _
                        "WHERE " & _
                                    " ab.acc_buc_id = :P_ACC_BUC_ID; " & _
                "	/* Check whether the Txn Unit Is entered */" & _
                            " IF :P_TRANSACTION_UNIT <> 0 Then " & _
                                "	l_open_balance_indiv	        :=  l_ind_accr_unit; " & _
                                "	l_open_balance_family          :=  l_fam_accr_unit; " & _
                            " ELSE " & _
                                "	l_open_balance_indiv            :=  l_ind_accr_amt; " & _
                                "	l_open_balance_family           :=  l_fam_accr_amt; " & _
                            " END IF; " & _
                            " INSERT INTO " & _
                                    " accrual_transactions " & _
                                    " ( " & _
                                    "  transaction_type " & _
                                    " , transaction_amount " & _
                                    " , transaction_unit " & _
                                    " , reason " & _
                                    " , open_balance_indiv " & _
                                    " , open_balance_family " & _
                                    " , active " & _
                                    " , time_stamp " & _
                                    " , process_flag " & _
                                    " , acc_buc_id " & _
                                    " ) " & _
                        " VALUES " & _
                                " ( " & _
                                    " :P_TRANSACTION_TYPE " & _
                                    " ,:P_TRANSACTION_AMOUNT " & _
                                    " ,:P_TRANSACTION_UNIT " & _
                                    " ,:P_REASON " & _
                                    " ,l_open_balance_indiv " & _
                                    " ,l_open_balance_family " & _
                                    " ,'Y' " & _
                                    " ,SYSDATE " & _
                                    " ,'A' " & _
                                    " ,:P_ACC_BUC_ID " & _
                                    ") " & _
                                    " RETURNING acc_trn_id INTO :P_ACC_TRN_ID ; " & _
                                "	/* After inserting into Accrual Transactions," & _
                            "  Update the Accumulator Buckets with the Adjusted One */" & _
                        " UPDATE " & _
                             " accum_buckets " & _
                        " SET " & _
                            "     ind_accr_amt = ind_accr_amt + :P_TRANSACTION_AMOUNT " & _
                            "	, fam_accr_amt = fam_accr_amt + :P_TRANSACTION_AMOUNT " & _
                            "	, ind_accr_unit = ind_accr_unit +  :P_TRANSACTION_UNIT " & _
                            "   , fam_accr_unit = fam_accr_unit +  :P_TRANSACTION_UNIT " & _
                        " WHERE " & _
                            "		acc_buc_id = :P_ACC_BUC_ID; " & _
                    " END IF ; " & _
                    " :P_MESSAGE := 'SUCCESS'; " & _
                " EXCEPTION " & _
                         " WHEN OTHERS THEN " & _
                        " :P_MESSAGE := 'Error in inserting in accrual_transactions==' || SQLERRM ; " & _
                        " ROLLBACK ; " & _
                "END ; "
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = Data.CommandType.Text
                If AccBucID <> "" Then
                    cmd.Parameters.Add("P_ACC_BUC_ID", OracleType.Number).Value = AccBucID
                Else
                    cmd.Parameters.Add("P_ACC_BUC_ID", OracleType.Number).Value = DBNull.Value
                End If
                cmd.Parameters.Add("P_TRANSACTION_TYPE", OracleType.VarChar).Value = DirectCast(e.Item.FindControl("rcbTransType"), RadComboBox).SelectedValue
                cmd.Parameters.Add("P_TRANSACTION_UNIT", OracleType.Number).Value = DirectCast(e.Item.FindControl("rntbTransUnit"), RadNumericTextBox).Value
                cmd.Parameters.Add("P_TRANSACTION_AMOUNT", OracleType.Number).Value = DirectCast(e.Item.FindControl("rntbTransAmt"), RadNumericTextBox).Value
                cmd.Parameters.Add("P_REASON", OracleType.VarChar).Value = DirectCast(e.Item.FindControl("rtbReason"), RadTextBox).Text
                cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = "INSERT"
                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(errMsg)
                AccTrnID = New OracleParameter("P_ACC_TRN_ID", OracleType.Char, 20)
                AccTrnID.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(AccTrnID)
                cmd.ExecuteNonQuery()
                errMsg.Value = errMsg.Value.ToString().Trim()
                AccTrnID.Value = AccTrnID.Value.ToString().Trim()
                If errMsg.Value <> "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value)
                Else
                    l_acc_trn_id = AccTrnID.Value
                End If

            Catch ex As Exception
                ramAccumulatorAudjust.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If e.CommandName = "ShowFilter" Then
            rgAccTranscations.AllowFilteringByColumn = True
            TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAccTranscations.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAccTranscations.AllowFilteringByColumn = False
            rgClearFilter(rgAccTranscations)
            TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAccTranscations.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            rgClearFilter(rgAccTranscations)
            rgAccTranscations.Rebind()
            rgAccTranscations.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgAccTranscations_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccTranscations.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem Then
                Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
                If rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                    Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                    If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                        TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    End If

                    'hide edit and delete imagebutton while editing
                    If rgAccTranscations.EditIndexes.Count > 0 Or rgAccTranscations.MasterTableView.IsItemInserted Then
                        If Not e.Item.IsInEditMode Then
                            TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                        End If
                    End If

                    ' hide add new record button and show add  imagebutton.
                    If e.Item.OwnerTableView.IsItemInserted Then
                        DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                        DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                        DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                        Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                        lnkinsBtn.OnClientClick = "return false"
                        lnkinsBtn.Style.Add("Cursor", "default")
                    End If
                End If
            End If

            'For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAccTranscations.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item("TransType").FindControl("rcbTransType"), RadComboBox).Focus()
                    TryCast(item("TimeStamp").FindControl("lblTimeStamp"), Label).Text = Format(Date.Now, "MM-dd-yyyy hh:mm:ss tt").ToString
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 25
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 26
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgAccTranscations_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAccTranscations.PreRender
        If l_acc_trn_id = "" Then
            If rgAccTranscations.Items.Count > 0 And rgAccTranscations.EditIndexes.Count = 0 And Not rgAccTranscations.MasterTableView.IsItemInserted And rgAccTranscations.SelectedIndexes.Count = 0 Then
                rgAccTranscations.Items(0).Selected = True
                rgAccTranscations.SelectedIndexes.Add(0)
                rgAccTranscations.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAccTranscations.MasterTableView.FindItemByKeyValue("acc_trn_id", Convert.ToDecimal(l_acc_trn_id)) IsNot Nothing Then
                rgAccTranscations.MasterTableView.FindItemByKeyValue("acc_trn_id", Convert.ToDecimal(l_acc_trn_id)).Selected = True
                rgAccTranscations.MasterTableView.FindItemByKeyValue("acc_trn_id", Convert.ToDecimal(l_acc_trn_id)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgAccTranscations.MasterTableView.IsItemInserted Then
            rgAccTranscations.ClientSettings.Selecting.AllowRowSelect = False
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAccTranscations.AllowFilteringByColumn Then
                TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAccTranscations.AllowFilteringByColumn Then
                TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAccTranscations.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    Private Sub SaveAccumAdjust(ByVal CommandName As String, ByVal P_ACC_BUC_ID As String, ByVal P_EFFECTIVE_DATE As String, ByVal P_TERMINATION_DATE As String, ByVal P_PTY_ID As Integer, ByVal P_ACC_ID As Integer, ByVal P_ACCR_TYP_ID As Integer, ByVal P_IND_ACCR_UNIT As String, ByVal P_FAM_ACCR_UNIT As String)
        Dim errMsg, AccBucID As New OracleParameter
        Dim Query As String = ""
        Try
            con.Open()
            Query = " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                                    "  INSERT INTO " & _
                                            " ACCUM_BUCKETS" & _
                                                        "  ( " & _
                                                            " ind_accr_amt " & _
                                                            "   ,fam_accr_amt" & _
                                                            " , effective_date" & _
                                                            " , termination_date" & _
                                                            " , pty_id" & _
                                                            "  , acc_id" & _
                                                            " , accr_typ_id  " & _
                                                            " , ind_accr_unit" & _
                                                            " , fam_accr_unit     " & _
                                                        " ) " & _
                                            " VALUES " & _
                                                    " ( " & _
                                                        " 0 " & _
                                                        " , 0 " & _
                                                        " , :P_EFFECTIVE_DATE" & _
                                                        " , :P_TERMINATION_DATE " & _
                                                        " , :P_PTY_ID " & _
                                                        " , :P_ACC_ID" & _
                                                        " , :P_ACCR_TYP_ID" & _
                                                        "  , :P_IND_ACCR_UNIT" & _
                                                        "    , :P_FAM_ACCR_UNIT" & _
                                                    " ) " & _
                                " RETURNING acc_buc_id INTO :P_ACC_BUC_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                                " DELETE FROM accum_buckets WHERE  ACC_BUC_ID = :P_ACC_BUC_ID ;" & _
                        "  END IF ; " & _
                " :P_MESSAGE := 'SUCCESS' ;  " & _
            "EXCEPTION " & _
            " WHEN OTHERS THEN" & _
                " :P_MESSAGE := 'ERROR IN INSERTING ACCUMULATOR BUCKETS' || SQLERRM ;   " & _
            " END;"
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            If CommandName = "INSERT" Then
                AccBucID = New OracleParameter("P_ACC_BUC_ID", OracleType.Number, 10)
                AccBucID.Direction = ParameterDirection.InputOutput
                If P_ACC_BUC_ID = "" Then
                    AccBucID.Value = DBNull.Value
                Else
                    AccBucID.Value = P_ACC_BUC_ID
                End If
                cmd.Parameters.Add(AccBucID)
            End If
            If CommandName = "DELETE" Then
                cmd.Parameters.Add("P_ACC_BUC_ID", OracleType.VarChar).Value = IIf(P_ACC_BUC_ID = 0, DBNull.Value, P_ACC_BUC_ID)
            End If
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.VarChar).Value = IIf(P_EFFECTIVE_DATE = "", DBNull.Value, P_EFFECTIVE_DATE)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.VarChar).Value = IIf(P_TERMINATION_DATE = "", DBNull.Value, P_TERMINATION_DATE)
            cmd.Parameters.Add("P_PTY_ID", OracleType.VarChar).Value = IIf(P_PTY_ID = 0, DBNull.Value, P_PTY_ID)
            cmd.Parameters.Add("P_ACC_ID", OracleType.VarChar).Value = IIf(P_ACC_ID = 0, DBNull.Value, P_ACC_ID)
            cmd.Parameters.Add("P_ACCR_TYP_ID", OracleType.VarChar).Value = IIf(P_ACCR_TYP_ID = 0, DBNull.Value, P_ACCR_TYP_ID)
            cmd.Parameters.Add("P_IND_ACCR_UNIT", OracleType.VarChar).Value = IIf(P_IND_ACCR_UNIT = "", DBNull.Value, P_IND_ACCR_UNIT)
            cmd.Parameters.Add("P_FAM_ACCR_UNIT", OracleType.VarChar).Value = IIf(P_FAM_ACCR_UNIT = "", DBNull.Value, P_FAM_ACCR_UNIT)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = CommandName
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                ramAccumulatorAudjust.Alert(errMsg.Value.Replace("""", "'"))
            Else
                If CommandName <> "DELETE" Then
                    l_acc_buc_id = AccBucID.Value.ToString
                Else
                    l_acc_buc_id = ""
                End If
            End If
        Catch ex As Exception
            ramAccumulatorAudjust.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        ''Accum Buckets
        If rgAccumBucket.MasterTableView.GetColumn("acc_typ_desc").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("acc_typ_desc").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccumBucket.MasterTableView.GetColumn("acc_code").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("acc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccumBucket.MasterTableView.GetColumn("accr_typ_code").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("accr_typ_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccumBucket.MasterTableView.GetColumn("effective_date").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("effective_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccumBucket.MasterTableView.GetColumn("termination_date").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("termination_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccumBucket.MasterTableView.GetColumn("ind_accr_amt").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("ind_accr_amt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccumBucket.MasterTableView.GetColumn("ind_accr_unit").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("ind_accr_unit").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccumBucket.MasterTableView.GetColumn("fam_accr_amt").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("fam_accr_amt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccumBucket.MasterTableView.GetColumn("fam_accr_unit").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("fam_accr_unit").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccumBucket.MasterTableView.GetColumn("description").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccumBucket.MasterTableView.GetColumn("BucketFor").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("BucketFor").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccumBucket.MasterTableView.GetColumn("lastUpdatedBy").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("lastUpdatedBy").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccumBucket.MasterTableView.GetColumn("lastUpdateDate").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("lastUpdateDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccumBucket.MasterTableView.GetColumn("createdBy").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("createdBy").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccumBucket.MasterTableView.GetColumn("createdDate").CurrentFilterValue = "" Then
            rgAccumBucket.MasterTableView.GetColumn("createdDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        '' Accrual Transaction
        If rgAccTranscations.MasterTableView.GetColumn("TransAmt").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("TransAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("TransUnit").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("TransUnit").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("reason").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("reason").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("OpenBalanceIndiv").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("OpenBalanceIndiv").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("OpenBalanceFamily").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("OpenBalanceFamily").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("grp").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("grp").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("plan").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("plan").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("benefitCode").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("benefitCode").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("claimRef").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("claimRef").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("DosFrom").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("DosFrom").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("DosTo").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("DosTo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("ProcCode").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("ProcCode").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("ProviderName").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("ProviderName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("InsuredSSN").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("InsuredSSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("Member_Id").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("Member_Id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("InsuredName").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("InsuredName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("NoOfMembers").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("NoOfMembers").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("IndivMaxAmt").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("IndivMaxAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("FamilyMaxAmt").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("FamilyMaxAmt").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("IndivMaxUnit").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("IndivMaxUnit").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("FamilyMaxUnit").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("FamilyMaxUnit").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("lastUpdatedBy").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("lastUpdatedBy").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("lastUpdateDate").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("lastUpdateDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgAccTranscations.MasterTableView.GetColumn("createdBy").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("createdBy").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgAccTranscations.MasterTableView.GetColumn("createdDate").CurrentFilterValue = "" Then
            rgAccTranscations.MasterTableView.GetColumn("createdDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rgClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridBoundColumn Then
                Dim Column As GridBoundColumn = TryCast(Col, GridBoundColumn)
                Column.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub btnFind_Click(sender As Object, e As System.EventArgs) Handles btnFind.Click
        rgAccumBucket.Rebind()
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
