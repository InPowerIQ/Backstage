
'========================================================================
''Purpose : To Refund Request Receipt.

'' Who             When           What
''--------        -------        ----------------------
''Shahithya       03-Sep-15      Initial   
' Ramsekar.K      13-Jan-16      In Rad Data Form, While Insert a record, Rad Data Form Change to Update Mode. Alignment Issue fixed. 
' Siddharth.R     28-Mar-16      Revisit.
' Ramsekar.K      21-Jul-16      Implemented Add Button in Rad data form. Change the TIN/SSN Drop down to text Box. 
'                                Implemented Search option for select TIN/SSN.
' Ramsekar.K      01-Aug-16      Implemented Orig Claim Num and Adj Claim Num column in Lists of Refunds Grid and rgVwChkRegPym Grid.  
'                                Query Changes in BindRefundRequests function vb side.
' Ramsekar.K      18-Aug-16      Implemented Transation method.
' Ramsekar.K      22-Aug-16      Remove adj_claim_ref column.
' Ramsekar.K      26-Aug-16      Implemented cbWriteOffChk.checked condition in cbWriteOffChk_onclick event.
' Ramsekar.K      26-Sep-16      In rgVwChkRegPym_OnRowSelected, Changed rntApplyAmt.set_value(BalanceAmt). Rebind RadDataForm in rbRefundReceSave_Click.
' Ramsekar.K      20-Oct-16      Implemented Save and Update option in RadDataForm (rdfChkReg).
' Ramsekar.K      22-Nov-16      Date Filter Changes in chk_date and creation_date column (Grid bound column to Grid Date Time column). 
' Saranya. A      30-Jan-2020    Ctrl+K+D
' Saranya. A      03-Feb-2020    MemberID Changes
' Vijaya Vaishnavi J M 31-Mar-2020 Change the datatype of oracleparameter from 'varchar' into 'char'
'                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
'                                  Function Name - mng_refund, validate_deposit, rbRefundReceSave_Click, saveUpdate
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services

Partial Class MailRoom_RefundReceipts
    Inherits System.Web.UI.Page
    Dim con, conRefund As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim ErrMsg As New OracleParameter

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsMailRoom.asmx"))

        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        conRefund.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsChkRegister.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBnkAcc.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsVwChkRegPym.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("ConnRefundReceipt") Is Nothing Then
            Session("ConnRefundReceipt") = conRefund
        End If

        If hfChkRegId.Value = "" Then
            rgVwChkRegPym.DataSource = String.Empty
        End If
    End Sub

    Protected Sub rdfChkReg_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfChkReg.ItemCommand
        Dim ChkReg = ""

        'If e.CommandName = "PerformInsert" Then
        '    If TypeOf e.DataFormItem Is RadDataFormInsertItem Then
        '        Dim InsertItem As RadDataFormInsertItem = DirectCast(e.DataFormItem, RadDataFormInsertItem)
        '        ChkReg = ""
        '        Dim rcbBnkAcc As RadComboBox = TryCast(InsertItem.FindControl("rcbBnkAcc"), RadComboBox)
        '        Dim rntbChkNumber As RadNumericTextBox = TryCast(InsertItem.FindControl("rntbChkNumber"), RadNumericTextBox)
        '        Dim rdpProDate As RadDatePicker = TryCast(InsertItem.FindControl("rdpProDate"), RadDatePicker)
        '        Dim rntbAmtDep As RadNumericTextBox = TryCast(InsertItem.FindControl("rntbAmtDep"), RadNumericTextBox)
        '        Dim rtbMemo As RadTextBox = TryCast(InsertItem.FindControl("rtbMemo"), RadTextBox)
        '        saveUpdate(ChkReg, hfPtyID.Value, rcbBnkAcc.SelectedValue, rntbChkNumber.Text, Format(rdpProDate.SelectedDate, "MM-dd-yyyy"), rntbAmtDep.Text, rtbMemo.Text)
        '    End If
        'End If

        If e.CommandName = "Update" Then
            If TypeOf e.DataFormItem Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.DataFormItem, RadDataFormEditableItem)
                ChkReg = edititem.GetDataKeyValue("chk_reg_id")
                Dim rcbBnkAcc As RadComboBox = TryCast(edititem.FindControl("rcbBnkAcc"), RadComboBox)
                Dim rntbChkNumber As RadNumericTextBox = TryCast(edititem.FindControl("rntbChkNumber"), RadNumericTextBox)
                Dim rdpProDate As RadDatePicker = TryCast(edititem.FindControl("rdpProDate"), RadDatePicker)
                Dim rntbAmtDep As RadNumericTextBox = TryCast(edititem.FindControl("rntbAmtDep"), RadNumericTextBox)
                Dim rtbMemo As RadTextBox = TryCast(edititem.FindControl("rtbMemo"), RadTextBox)
                saveUpdate(ChkReg, hfPtyID.Value, rcbBnkAcc.SelectedValue, rntbChkNumber.Text, Format(rdpProDate.SelectedDate, "MM-dd-yyyy"), rntbAmtDep.Text, rtbMemo.Text)
            End If
        End If

        If e.CommandName = "Refund Requests" Then
            If hfChkRegId.Value <> "" Then
                If TypeOf e.DataFormItem Is RadDataFormEditableItem Then
                    Dim edititem As RadDataFormEditableItem = DirectCast(e.DataFormItem, RadDataFormEditableItem)
                    ChkReg = edititem.GetDataKeyValue("chk_reg_id")
                    Dim rcbBnkAcc As RadComboBox = TryCast(edititem.FindControl("rcbBnkAcc"), RadComboBox)
                    Dim rntbChkNumber As RadNumericTextBox = TryCast(edititem.FindControl("rntbChkNumber"), RadNumericTextBox)
                    Dim rdpProDate As RadDatePicker = TryCast(edititem.FindControl("rdpProDate"), RadDatePicker)
                    Dim rntbAmtDep As RadNumericTextBox = TryCast(edititem.FindControl("rntbAmtDep"), RadNumericTextBox)
                    Dim rtbMemo As RadTextBox = TryCast(edititem.FindControl("rtbMemo"), RadTextBox)
                    mng_refund(ChkReg, hfPtyID.Value, rcbBnkAcc.SelectedValue, rntbChkNumber.Text, Format(rdpProDate.SelectedDate, "MM-dd-yyyy"), rntbAmtDep.Text, rtbMemo.Text)
                End If
            End If

            If TypeOf e.DataFormItem Is RadDataFormInsertItem Then
                Dim InsertItem As RadDataFormInsertItem = DirectCast(e.DataFormItem, RadDataFormInsertItem)
                ChkReg = ""
                Dim rcbBnkAcc As RadComboBox = TryCast(InsertItem.FindControl("rcbBnkAcc"), RadComboBox)
                Dim rntbChkNumber As RadNumericTextBox = TryCast(InsertItem.FindControl("rntbChkNumber"), RadNumericTextBox)
                Dim rdpProDate As RadDatePicker = TryCast(InsertItem.FindControl("rdpProDate"), RadDatePicker)
                Dim rntbAmtDep As RadNumericTextBox = TryCast(InsertItem.FindControl("rntbAmtDep"), RadNumericTextBox)
                Dim rtbMemo As RadTextBox = TryCast(InsertItem.FindControl("rtbMemo"), RadTextBox)
                mng_refund(ChkReg, hfPtyID.Value, rcbBnkAcc.SelectedValue, rntbChkNumber.Text, Format(rdpProDate.SelectedDate, "MM-dd-yyyy"), rntbAmtDep.Text, rtbMemo.Text)
                BindReceipts()
            End If

            Dim DataformItem As RadDataFormDataItem = DirectCast(e.DataFormItem, RadDataFormDataItem)
            Dim rtbTINSSN As RadTextBox = TryCast(DataformItem.FindControl("rtbTINSSN"), RadTextBox)
            hfFidSsn.Value = rtbTINSSN.Text
            'hfFidSsn.Value = DataformItem.GetDataKeyValue("fid_ssn").ToString
            BindRefundRequests()
        End If
    End Sub

    Protected Sub rdfChkReg_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfChkReg.ItemCreated
        If TypeOf e.Item Is RadDataFormInsertItem Then
            Dim DataformItem As RadDataFormDataItem = DirectCast(e.Item, RadDataFormDataItem)
            TryCast(DataformItem.FindControl("rntbAmtDep"), RadNumericTextBox).Text = 0
            TryCast(DataformItem.FindControl("rntbBalance"), RadNumericTextBox).Text = 0
        End If
    End Sub

    Protected Sub rdfChkReg_ItemDataBound(sender As Object, e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfChkReg.ItemDataBound
        Dim DataformItem As RadDataFormDataItem = DirectCast(e.Item, RadDataFormDataItem)
        hfChkNumber.Value = DataformItem.GetDataKeyValue("chk_number").ToString
        hfAmtDep.Value = DataformItem.GetDataKeyValue("amount_dep").ToString
        'hfBalanceAmt.Value = DataformItem.GetDataKeyValue("balance_amt").ToString        
    End Sub

    Public Sub BindReceipts()
        Dim daReceipt As New OracleDataAdapter
        Dim dsReceipt As New System.Data.DataSet

        Try
            Dim query As String = " SELECT " &
                                        " 	cr.chk_reg_id " &
                                        " 	, cr.pty_id                                             pty_id " &
                                        " 	, cr.bnk_acc_id                                         bnk_acc_id " &
                                        " 	, pts.fid_ssn                                           fid_ssn  " &
                                        " 	, pts.member_id                                         member_id  " &
                                        " 	, pts.name                                              name " &
                                        " 	, ba.bnk_acc_code                                       bnk_acc_code " &
                                        " 	, TRIM(TO_CHAR(NVL(cr.amount_dep, 0), '9,999,999.99'))  amount_dep " &
                                        " 	, TO_CHAR(cr.chk_date, 'MM-DD-RRRR')                    chk_date " &
                                        " 	, cr.chk_reg_type                                       chk_reg_type " &
                                        " 	, cr.memo                                               memo " &
                                        " 	, cr.chk_number                                         chk_number " &
                                        " 	, (SELECT NVL(cr.amount_dep, 0) - (NVL(pym_pkg.get_chk_reg_applied(cr.chk_reg_id), 0)) FROM check_register WHERE chk_reg_id = cr.chk_reg_id) balance_amt " &
                                        " FROM " &
                                        " 	check_register     cr " &
                                        " 	LEFT JOIN parties       pts  ON  (pts.pty_id = cr.pty_id ) " &
                                        " 	LEFT JOIN bank_accounts ba   ON  (ba.bnk_acc_id = cr.bnk_acc_id) " &
                                        " WHERE " &
                                        " 	cr.chk_reg_id = :P_CHK_REG_ID " &
                                        " 	AND cr.chk_reg_type = 'DEPOSIT'  " &
                                        " ORDER BY " &
                                        " 	pts.fid_ssn " &
                                        " 	, pts.name "

            cmd = New OracleCommand(query, Session("ConnRefundReceipt"))
            cmd.Transaction = Session("TransRefundReceipt")
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.VarChar, 10).Value = hfChkRegId.Value
            daReceipt.SelectCommand = cmd
            rdfChkReg.DataSourceID = String.Empty
            daReceipt.Fill(dsReceipt)
            rdfChkReg.DataSource = dsReceipt
            If hfChkRegId.Value <> "" Then
                rdfChkReg.IsItemInserted = False
            End If
            rdfChkReg.Rebind()

        Catch ex As Exception
            ramRefundRecep.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dsReceipt.Dispose()
            daReceipt.Dispose()
            cmd.Dispose()
        End Try

    End Sub

    Public Sub BindRefundRequests()

        Try
            If hfChkRegId.Value <> "" Then
                sdsVwChkRegPym.SelectCommand = " SELECT  " &
                                                " 	vcrp.pym_id    " &
                                                " 	, vcrp.pay_bat_id    " &
                                                " 	, PYM_PKG.GET_PYM_REFUND_AMT(PYM_ID) *-1                                                                                           refund_amt    " &
                                                " 	, (NVL(PYM_PKG.GET_PYM_REFUND_AMT(PYM_ID) *-1 , 0) - NVL(applied_amt, 0) - NVL(PYM_PKG.GET_PYM_WRITEOFF_AMT(PYM_ID), 0))           open_amount    " &
                                                " 	, PYM_PKG.GET_PYM_WRITEOFF_AMT(PYM_ID)                                                                                             write_off_amt    " &
                                                " 	, SUM(applied_amt) OVER ()                                                                                                         total_applied_amount    " &
                                                " 	, (  " &
                                                " 		SELECT  " &
                                                " 			DISTINCT oh.claim_ref   " &
                                                " 		FROM   " &
                                                " 			claim_detail_payments cdp   " &
                                                " 			, claim_details cd  " &
                                                " 			, claim_hdrs ch  " &
                                                " 			, claim_hdrs oh  " &
                                                " 		WHERE   " &
                                                " 			pym_id = vcrp.pym_id  " &
                                                " 			AND cd.clm_det_id =  cdp.clm_det_id   " &
                                                " 			AND ch.clm_hdr_id = cd.clm_hdr_id  " &
                                                " 			AND oh.clm_hdr_id = ch.orig_clm_hdr_id  ) orig_claim_ref  " &
                                                " FROM    " &
                                                "	vw_chk_reg_pym  vcrp  " &
                                                " WHERE    " &
                                                "	pty_id  IN (SELECT pty_id FROM parties WHERE fid_ssn = '" & hfFidSsn.Value & "')    " &
                                                "	AND (  chk_reg_id = " & hfChkRegId.Value &
                                                "		OR    " &
                                                "	( chk_reg_id Is null  and  void_date Is null  )  )  " &
                                                " ORDER BY    " &
                                                "	pay_bat_id  "

                rgVwChkRegPym.DataSource = sdsVwChkRegPym
                'rgVwChkRegPym.DataSourceID = sdsVwChkRegPym.ID
                rgVwChkRegPym.Rebind()
            Else
                rgVwChkRegPym.DataSourceID = ""
                rgVwChkRegPym.DataSource = String.Empty
            End If

            If rgVwChkRegPym.Items.Count > 0 Then
                hfTotAppAmt.Value = rgVwChkRegPym.MasterTableView.Items(0).GetDataKeyValue("total_applied_amount").ToString
            End If

        Catch ex As Exception
            ramRefundRecep.Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Private Sub mng_refund(ByVal ChkReg As String, ByVal l_pty_id As String, ByVal l_bnk_acc_id As String, ByVal l_chk_number As String, ByVal l_chk_date As String, ByVal l_amount_dep As String, ByVal l_memo As String)
        Dim ChkRegID As New OracleParameter

        If Session("ConnRefundReceipt").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("ConnRefundReceipt").state = System.Data.ConnectionState.Closed Then
                Session("ConnRefundReceipt").Open()
                Session("TransRefundReceipt") = Session("ConnRefundReceipt").BeginTransaction()
            End If
        End If

        Try
            cmd = New OracleCommand("backst_mailroom_pkg.mng_refund_req_recpt", Session("ConnRefundReceipt"))
            cmd.Transaction = Session("TransRefundReceipt")
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = l_pty_id
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = l_bnk_acc_id

            If l_amount_dep = "" Then
                cmd.Parameters.Add("P_AMOUNT_DEP", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_AMOUNT_DEP", OracleType.Number).Value = l_amount_dep
            End If

            If l_chk_number = "" Then
                cmd.Parameters.Add("P_CHK_NUMBER", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CHK_NUMBER", OracleType.Number).Value = l_chk_number
            End If

            If l_memo = "" Then
                cmd.Parameters.Add("P_MEMO", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_MEMO", OracleType.VarChar).Value = l_memo
            End If

            If l_chk_date = "" Then
                cmd.Parameters.Add("P_CHK_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_chkdate As DateTime = Convert.ToDateTime(l_chk_date)
                cmd.Parameters.Add("P_CHK_DATE", OracleType.DateTime).Value = Format(l_chkdate, "dd-MMM-yyyy hh:mm:ss tt")
            End If

            ChkRegID = New OracleParameter("P_CHK_REG_ID", OracleType.Number, 10)
            ChkRegID.Direction = Data.ParameterDirection.InputOutput
            ChkRegID.Value = IIf(ChkReg = "", DBNull.Value, ChkReg)
            cmd.Parameters.Add(ChkRegID)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                hfChkRegId.Value = ChkRegID.Value
                hfCheckRegNewID.Value = ChkRegID.Value
            Else
                Session("TransRefundReceipt").RollBack()
                Session("ConnRefundReceipt").Close()
                ramRefundRecep.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            Session("TransRefundReceipt").RollBack()
            Session("ConnRefundReceipt").Close()
            ramRefundRecep.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
        End Try

    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function validate_deposit(ByVal l_ptyid As String, ByVal l_bnkaccid As String, ByVal l_chknumber As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim ErrMsg As New OracleParameter
        Dim l_ValidateDeposit As String
        Dim ValDeposit As String

        Try
            ValDeposit = " BEGIN " &
                                 " IF pym_pkg.is_deposit_dup(:P_PTY_ID, :P_BNK_ACC_ID, :P_CHK_NUMBER)= ecs_pkg.const_true THEN " &
                                        " :P_MESSAGE :=  'A deposit for this party already exists with the same check number.' ; " &
                                        " RETURN ; " &
                                 " END IF ; " &
                          " END; "

            con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ValDeposit, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = l_ptyid
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Int32).Value = l_bnkaccid
            cmd.Parameters.Add("P_CHK_NUMBER", OracleType.VarChar).Value = l_chknumber

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            l_ValidateDeposit = ErrMsg.Value.ToString().Trim()
        Catch ex As Exception
            l_ValidateDeposit = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_ValidateDeposit
    End Function


    Protected Sub rdfChkReg_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormInsertedEventArgs) Handles rdfChkReg.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfChkReg_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormUpdatedEventArgs) Handles rdfChkReg.ItemUpdated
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

    Protected Sub rdfChkReg_PreRender(sender As Object, e As System.EventArgs) Handles rdfChkReg.PreRender
        If rdfChkReg.Items.Count > 0 Then
            rdfChkReg.Items(0).FireCommandEvent("Edit", "")
            rdfChkReg.Rebind()
        End If
    End Sub

    Protected Sub imgAddRefund_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        If Session("ConnRefundReceipt").state = System.Data.ConnectionState.Open Then
            Session("TransRefundReceipt").RollBack()
            Session("ConnRefundReceipt").Close()
        End If
        If hfChkRegId.Value <> "" Then
            hfChkRegId.Value = ""
            hfCheckRegNewID.Value = ""
            rgVwChkRegPym.DataSourceID = ""
            rgVwChkRegPym.DataSource = String.Empty
            rdfChkReg.DataSourceID = String.Empty
            rdfChkReg.DataSource = ""
        End If
        rgVwChkRegPym.Rebind()
        hfPtyID.Value = ""
        hfFidSsn.Value = ""
        hfTotAppAmt.Value = ""
        hfChkNumber.Value = ""
        hfAmtDep.Value = ""
        hfBalanceAmt.Value = ""
    End Sub

    Protected Sub btnClick_Click(sender As Object, e As System.EventArgs) Handles btnClick.Click
        If Session("ConnRefundReceipt").state = System.Data.ConnectionState.Open Then
            If hfChkRegId.Value <> hfCheckRegNewID.Value Then
                Session("TransRefundReceipt").RollBack()
                Session("ConnRefundReceipt").Close()
            End If
        End If
        If Session("ConnRefundReceipt").state = System.Data.ConnectionState.Closed Then
            rdfChkReg.DataSource = sdsChkRegister
        End If
        rdfChkReg.DataSourceID = String.Empty
        rdfChkReg.Rebind()
        rgVwChkRegPym.DataSourceID = ""
        rgVwChkRegPym.DataSource = String.Empty
        rgVwChkRegPym.Rebind()
    End Sub

    Protected Sub sdsChkRegister_Selecting(sender As Object, e As System.Web.UI.WebControls.SqlDataSourceSelectingEventArgs) Handles sdsChkRegister.Selecting
        If hfChkRegId.Value <> "" Then
            rdfChkReg.IsItemInserted = False
        End If
    End Sub

    Protected Sub imgInsAddEmp_OnClick(sender As Object, e As System.EventArgs)
        hfChkRegId.Value = ""
        hfAmtDep.Value = ""
        hfTotAppAmt.Value = ""
        rgVwChkRegPym.DataSourceID = ""
        rgVwChkRegPym.DataSource = String.Empty
        rgVwChkRegPym.Rebind()
    End Sub

    Protected Sub rgVwChkRegPym_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVwChkRegPym.ItemCommand
        Dim rntApplyAmt As RadNumericTextBox = TryCast(e.Item.FindControl("rntApplyAmt"), RadNumericTextBox)
        rntApplyAmt.Focus()
    End Sub

    Protected Sub rgVwChkRegPym_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgVwChkRegPym.ItemDataBound
        If TypeOf e.Item Is GridHeaderItem Then
            Dim headerItem As GridHeaderItem = TryCast(e.Item, GridHeaderItem)
            headerItem("ClientSelectColumn").Controls(0).Visible = False
            headerItem("ClientSelectColumn").Text = "App?"
            'rgVwChkRegPym.AllowMultiRowSelection = True
        End If
    End Sub

    Protected Sub rbRefundReceSave_Click(sender As Object, e As System.EventArgs) Handles rbRefundReceSave.Click
        If rgVwChkRegPym.MasterTableView.GetSelectedItems.Length > 0 Then
            Dim xmlRefDet As String = ""
            Dim l_errmsg As String = ""
            Dim selType As String = ""
            Dim XmlDetail As String = "<REFUND_RECEIPTS>"
            Dim commitNeeded As New OracleParameter
            For Each item As GridDataItem In rgVwChkRegPym.SelectedItems
                Dim rntApplyAmt As RadNumericTextBox = TryCast(item.FindControl("rntApplyAmt"), RadNumericTextBox)
                Dim lblOpenAmt As Label = TryCast(item.FindControl("lblOpenAmt"), Label)
                Dim PymID As String = item.GetDataKeyValue("pym_id").ToString
                Dim chkregID As String = hfChkRegId.Value
                Dim cbWriteOffChk As CheckBox = TryCast(item.FindControl("cbWriteOffChk"), CheckBox)

                If cbWriteOffChk.Checked = True Then
                    selType = "WRITE_OFF"
                End If

                xmlRefDet = xmlRefDet + "<REFUND_RECEIPT>"
                xmlRefDet = xmlRefDet + "<SELTYP>" + selType + "</SELTYP>"
                xmlRefDet = xmlRefDet + "<APPLY_AMT>" + rntApplyAmt.Text.Replace(",", "") + "</APPLY_AMT>"
                xmlRefDet = xmlRefDet + "<CHK_REG_ID>" + chkregID + "</CHK_REG_ID>"
                xmlRefDet = xmlRefDet + "<PYM_ID>" + PymID + "</PYM_ID>"
                xmlRefDet = xmlRefDet + "<OPEN_AMT>" + lblOpenAmt.Text.Replace(",", "") + "</OPEN_AMT>"
                xmlRefDet = xmlRefDet + "</REFUND_RECEIPT>"
            Next

            XmlDetail = XmlDetail + xmlRefDet + "</REFUND_RECEIPTS>"
            If Session("ConnRefundReceipt").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("ConnRefundReceipt").state = System.Data.ConnectionState.Closed Then
                    Session("ConnRefundReceipt").Open()
                    Session("TransRefundReceipt") = Session("ConnRefundReceipt").BeginTransaction()
                End If
            End If
            Try
                Dim RefundQuery As String = " DECLARE " &
                                                " l_commit_needed   VARCHAR2(40) := ecs_pkg.const_false ; " &
                                        " BEGIN " &
                                               " FOR rec IN " &
                                               " ( " &
                                                   " SELECT " &
                                                   " TRIM(EXTRACTVALUE(VALUE(X) , '/REFUND_RECEIPT/SELTYP'))        seltyp " &
                                                   " , TRIM(EXTRACTVALUE(VALUE(X), '/REFUND_RECEIPT/APPLY_AMT'))	apply_amt " &
                                                   " , TRIM(EXTRACTVALUE(VALUE(X), '/REFUND_RECEIPT/CHK_REG_ID'))   chk_reg_id " &
                                                   " , TRIM(EXTRACTVALUE(VALUE(X), '/REFUND_RECEIPT/PYM_ID'))       pym_id " &
                                                   " , TRIM(EXTRACTVALUE(VALUE(X), '/REFUND_RECEIPT/OPEN_AMT'))     open_amt " &
                                            " FROM " &
                                                   " TABLE(XMLSEQUENCE(XMLTYPE(:P_APP_AMT_XML).extract('/REFUND_RECEIPTS/REFUND_RECEIPT'))) X " &
                                               " ) " &
                                            " LOOP " &
                                                   " IF nvl(rec.apply_amt, 0) > 0 THEN " &
                                                        " pym_pkg.apply_refund_rcpt " &
                                                            " ( " &
                                                                " P_CHK_REG_ID  => rec.chk_reg_id " &
                                                                " , P_PYM_ID    => rec.pym_id " &
                                                                " , P_OPEN_AMT  => rec.open_amt " &
                                                                " , P_APPLY_AMT => rec.apply_amt " &
                                                            " ) ; " &
                                                            " l_commit_needed := ecs_pkg.const_true; " &
                                                   " ELSIF rec.seltyp = 'WRITE_OFF' AND rec.open_amt <> 0 THEN " &
                                                        " pym_pkg.apply_write_off " &
                                                        " ( " &
                                                            " P_PYM_ID => rec.pym_id " &
                                                            " , P_OPEN_AMT => rec.open_amt " &
                                                            " ) ; " &
                                                            " l_commit_needed := ecs_pkg.const_true; " &
                                                    " END IF ; " &
                                                    " pym_pkg.set_pym_clm_complete(P_PYM_ID => rec.pym_id) ; " &
                                            " END LOOP ; " &
                                            "   :P_MESSAGE := 'SUCCESS' ; " &
                                            "   :P_COMMIT_NEEDED := l_commit_needed ; " &
                                            " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                            "   :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                            "   :P_COMMIT_NEEDED := l_commit_needed ; " &
                                            " ROLLBACK ; " &
                                    " END ; "

                cmd = New OracleCommand(RefundQuery, Session("ConnRefundReceipt"))
                cmd.Transaction = Session("TransRefundReceipt")
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_APP_AMT_XML", OracleType.VarChar).Value = XmlDetail.ToString

                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)

                commitNeeded = New OracleParameter("P_COMMIT_NEEDED", OracleType.Char, 80)
                commitNeeded.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(commitNeeded)

                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                commitNeeded.Value = commitNeeded.Value.ToString().Trim()
                l_errmsg = ErrMsg.Value

                If l_errmsg = "SUCCESS" Then
                    If commitNeeded.Value = "TRUE" Then
                        Session("TransRefundReceipt").Commit()
                        Session("ConnRefundReceipt").Close()
                    End If
                    BindRefundRequests()
                    BindReceipts()
                Else
                    Session("TransRefundReceipt").RollBack()
                    Session("ConnRefundReceipt").Close()
                    ramRefundRecep.Alert(l_errmsg.ToString.Replace("""", "'"))
                End If

            Catch ex As Exception
                Session("TransRefundReceipt").RollBack()
                Session("ConnRefundReceipt").Close()
                ramRefundRecep.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
            End Try
            xmlRefDet = ""
        End If
    End Sub

    Private Sub saveUpdate(ByVal ChkReg As String, ByVal l_pty_id As String, ByVal l_bnk_acc_id As String, ByVal l_chk_number As String, ByVal l_chk_date As String, ByVal l_amount_dep As String, ByVal l_memo As String)
        If Session("ConnRefundReceipt").state = System.Data.ConnectionState.Open Then
            Session("TransRefundReceipt").Commit()
            Session("ConnRefundReceipt").Close()
        End If
        Dim ChkRegID As New OracleParameter
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            con.Open()
            cmd = New OracleCommand("backst_mailroom_pkg.mng_refund_req_recpt", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = l_pty_id
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = l_bnk_acc_id

            If l_amount_dep = "" Then
                cmd.Parameters.Add("P_AMOUNT_DEP", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_AMOUNT_DEP", OracleType.Number).Value = l_amount_dep
            End If

            If l_chk_number = "" Then
                cmd.Parameters.Add("P_CHK_NUMBER", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CHK_NUMBER", OracleType.Number).Value = l_chk_number
            End If

            If l_memo = "" Then
                cmd.Parameters.Add("P_MEMO", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_MEMO", OracleType.VarChar).Value = l_memo
            End If

            If l_chk_date = "" Then
                cmd.Parameters.Add("P_CHK_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_chkdate As DateTime = Convert.ToDateTime(l_chk_date)
                cmd.Parameters.Add("P_CHK_DATE", OracleType.DateTime).Value = Format(l_chkdate, "dd-MMM-yyyy hh:mm:ss tt")
            End If

            ChkRegID = New OracleParameter("P_CHK_REG_ID", OracleType.Number, 10)
            ChkRegID.Direction = Data.ParameterDirection.InputOutput
            ChkRegID.Value = IIf(ChkReg = "", DBNull.Value, ChkReg)
            cmd.Parameters.Add(ChkRegID)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                hfChkRegId.Value = ChkRegID.Value
                hfCheckRegNewID.Value = ChkRegID.Value
            Else
                ramRefundRecep.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramRefundRecep.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
