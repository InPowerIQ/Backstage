'================================================================================================================================
' Purpose : To clear payroll checks.

'   Who             When           What
'' --------        -------        -------
''  Karthik        20-Oct-15       Intial
''
''  Karthik        03-Aug-16       Implemented progress panel for report.
''
'' Santhi          27-Feb-17     Changed Report DestFormat as 'DELIMITEDDATA_ONLY' and added parameter as +DELIMITED_HDR=YES
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Account_PayrollCheckRecon
    Inherits System.Web.UI.Page
    Dim strFilePath As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connStr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim whereCond As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        strFilePath = Session("blob_dir")
        TryCast(ucBankAccForGrid.FindControl("hfReconFlag"), HiddenField).Value = "Y"
        con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayChkRegister.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.TabIndex = 1
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientBlur = "rcbBankAcc_OnClientBlur"
    End Sub

    Protected Sub rbImport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbImport.Click
        Dim fileName As String = ""
        If ruDownload.UploadedFiles.Count > 0 Then
            Dim fName As String = ruDownload.UploadedFiles.Item(0).FileName
            Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
            For splchrindex = 0 To SplChr.Length - 1
                fName = fName.Replace(SplChr(splchrindex), "_")
            Next
            Dim uploadAttachFile As UploadedFile = ruDownload.UploadedFiles.Item(0)
            fileName = fName
            fName = strFilePath & fName
            uploadAttachFile.SaveAs(fName, True)
            getCityData(TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox).SelectedValue, fileName)
        End If
    End Sub

    Protected Sub getCityData(ByVal bank_acc_id As String, ByVal fileName As String)
        Dim CityQuery As String = ""
        Dim ErrChk, ErrMsg As OracleParameter

        CityQuery = " DECLARE " & _
                                     " l_file_name             	VARCHAR2(128) := :P_FILE_NAME ; " & _
                                     " l_file_path              VARCHAR2(20) ; " & _
                                     " in_file                 	UTL_FILE.FILE_TYPE; " & _
                                     " l_line                  	VARCHAR2(512) ; " & _
                                     " l_account               	VARCHAR2(40) ; " & _
                                     " l_chk_date              	DATE ; " & _
                                     " l_chk_type              	VARCHAR2(40) ; " & _
                                     " l_chk_num_str           	VARCHAR2(40) ; " & _
                                     " l_chk_number            	NUMBER ; " & _
                                     " l_chk_amount            	NUMBER ; " & _
                                     " l_chk_count             	NUMBER := 0; " & _
                                     " l_reconciled            	NUMBER := 0; " & _
                                     " l_reconcile_failed      	NUMBER := 0; " & _
                                     " l_pay_chk_reg_id		    NUMBER ; " & _
                                     " l_status                	VARCHAR2(512) ; " & _
                                     " l_already_reconciled	    NUMBER := 0; " & _
                                     " l_reconciliation_date	DATE ; " & _
                                     " l_Error_chks            	VARCHAR2(4000) := ''; " & _
                                     " l_bnk_acc_num 		    VARCHAR2(20); /* --Added on 04/11/06 */ " & _
                     " FUNCTION get_err_line(i_err_msg in varchar2) " & _
                            " RETURN varchar2 IS " & _
                     " BEGIN " & _
                                     " RETURN 'Error occured when importing record ' || chr(10) || " & _
                                     " 'Check#: ' || l_chk_number || chr(10) || " & _
                                     " 'Check amount: ' || l_chk_amount || chr(10) || " & _
                                     " 'Check Date: ' || TO_CHAR(l_chk_date, 'MM-DD-RRRR') || chr(10) || " & _
                                     "	i_err_msg ; " & _
                     " 	END ; " & _
                        " 	FUNCTION  get_string( " & _
                        " 			i_line in varchar2, " & _
                        " 			i_pos  in number " & _
                        " 			) " & _
                        " 	RETURN varchar2 is " & _
                        " 		l_str  	varchar2(128) ; " & _
                        " 		l_delim  	varchar2(1) := ',' ; " & _
                        " 		l_size 	number ; " & _
                        " 		l_st_pos 	number ; " & _
                        " 		l_pos 	number ; " & _
                        " 	BEGIN " & _
                        " 		l_pos := instr(i_line, l_delim, 1, i_pos) ; " & _
                        " 		/*-- determine first char offset*/ " & _
                        " 		IF i_pos > 1 THEN " & _
                        " 			l_st_pos := instr(i_line, l_delim, 1, i_pos-1) + 1 ; " & _
                        " 			IF nvl(l_pos, 0) = 0 and l_st_pos > 1 THEN " & _
                        " 				l_pos := LENGTH(i_line) + 1 ; " & _
                        " 			END IF ; " & _
                        " 		ELSE " & _
                        " 			l_st_pos := 1 ; " & _
                        " 		END IF ; " & _
                        " 		/*-- get size*/ " & _
                        "  		l_size := l_pos - l_st_pos ; " & _
                        " 	 " & _
                        " 		RETURN LTRIM(RTRIM(translate(substr(i_line, l_st_pos, l_size), 'A""' || chr(10) || chr(13), 'A'))) ; " & _
                        " 	END ; " & _
                    " BEGIN " & _
                        " /* --Get Bank acc_num because acc_number has multiple bank set up */ " & _
                        " SELECT bnk_acc_num  " & _
                            " INTO l_bnk_acc_num " & _
                        " FROM bank_accounts  " & _
                            " WHERE bnk_acc_id = :P_BNK_ACC_ID ; " & _
                        " 	/* -- Process and create records */ " & _
                        " BEGIN " & _
                        " 	/* -- qms$forms_errors.push('l_file_name'||l_file_name); */ " & _
                        " SELECT ecs_pkg.get_blob_dir('DB') INTO l_file_path FROM dual ; " & _
                        " in_file  := utl_file.fopen(l_file_path, l_file_name, 'r'); " & _
                        " LOOP " & _
                        " UTL_FILE.Get_Line(in_file, l_line); " & _
                        " IF  ltrim(rtrim(l_line)) IS NOT NULL and get_string(l_line, 1) != 'Account' THEN " & _
                        " 				/*-- Parse values*/ " & _
                        " 				l_account := get_string(l_line, 1) ; " & _
                        " 				l_chk_date   := to_date(get_string(l_line, 2), 'MM-DD-RRRR') ; " & _
                        " 				l_chk_num_str := get_string(l_line, 3) ; " & _
                        " 				l_chk_amount := to_number(get_string(l_line, 4)) ; " & _
                        "  " & _
                        " 				IF UPPER(l_chk_num_str) LIKE 'CHECK%' THEN " & _
                        " 					l_chk_number := TO_NUMBER(SUBSTR(l_chk_num_str, INSTR(l_chk_num_str, '#', 1)+1)) ; " & _
                        " 				ELSE " & _
                        " 					l_chk_number := 0 ; " & _
                        " 				END IF ; " & _
                        " 				IF l_account != l_bnk_acc_num THEN " & _
                        " 					:P_MESSAGE := 'Please select the correct Bank Account ' || l_account ; " & _
                        "                   :P_ERR_CHKS := get_err_line(sqlerrm) ; " & _
                        " 					ROLLBACK ; " & _
                        " 					RETURN ; " & _
                        " 				END IF ; " & _
                        " 				/* -- Validate record - if entire record blank, do not process */ " & _
                        " 				IF NVL(l_chk_number,0) = 0 THEN " & _
                        " 					NULL ; " & _
                        " 				ELSE " & _
                        " 					l_chk_count :=  l_chk_count + 1; " & _
                        "					BEGIN " & _
                        " 						SELECT  " & _
                        " 							pay_chk_reg_id " & _
                        " 							, reconciliation_date " & _
                        " 						INTO  " & _
                        " 							l_pay_chk_reg_id " & _
                        " 							, l_reconciliation_date " & _
                        "						FROM  " & _
                        " 							payroll_check_register " & _
                        " 						WHERE  " & _
                        " 							bnk_acc_id  in ( SELECT bnk_acc_id FROM bank_accounts WHERE bnk_acc_num = l_bnk_acc_num) " & _
                        " 							AND check_number     = l_chk_number " & _
                        " 							AND check_amount     = l_chk_amount " & _
                        " 							AND void_date is null                 		/* -- Should not be voided */ " & _
                        " 							AND status = 'PRINTED' ;             	    /* -- Should be Printed status * /  " & _
                        "                       /* --qms$forms_errors.push('l_chk_reg_id'||l_chk_reg_id); */  " & _
                        " 						IF l_reconciliation_date IS NULL THEN " & _
                        " 							UPDATE payroll_check_register " & _
                        " 							SET RECONCILIATION_DATE = trunc(l_chk_date) " & _
                        " 							WHERE pay_chk_reg_id = l_pay_chk_reg_id ; " & _
                        "                           /* --count No. of reconciled. */ " & _
                        " 					        l_reconciled := l_reconciled + 1; " & _
                        " 						ELSE " & _
                        " 							l_already_reconciled := l_already_reconciled + 1; " & _
                        " 						END IF; " & _
                        "  " & _
                        " 					EXCEPTION WHEN OTHERS THEN " & _
                        " 						NULL; " & _
                        "                       /* --qms$forms_errors.push('l_reconcile_failed'||l_reconcile_failed); */" & _
                        " 						l_Error_chks       :=  l_Error_chks || l_chk_number || ', '; " & _
                        " 						l_reconcile_failed :=  l_reconcile_failed + 1; " & _
                        " 					END; " & _
                        " 				END IF ; " & _
                        " 			END IF ; " & _
                        " 		END LOOP ; " & _
                        " 	EXCEPTION " & _
                        " 		WHEN NO_DATA_FOUND THEN " & _
                        " 			utl_file.fclose(in_file) ; " & _
                        " 		WHEN OTHERS THEN " & _
                        "           :P_MESSAGE := get_err_line(sqlerrm) ; " & _
                        "           :P_ERR_CHKS := '' ; " & _
                        " 			ROLLBACK ; " & _
                        " 			RETURN ; " & _
                        " 	END ; " & _
                        " 	/*-- Save new records*/ " & _
                        " 	COMMIT ; " & _
                        " 	/* -- Display Status info to users */ " & _
                        " 	:P_MESSAGE := 'RECONCILED STATUS ' || chr(10) || '================= ' || chr(10) || 'RECONCILED : ' || l_reconciled || chr(10) || 'ALREADY RECONCILED :' || l_already_reconciled || chr(10) || 'FAILED : ' || l_reconcile_failed ; " & _
                        " 	:P_ERR_CHKS := 'ERRORED CHECKS:' || l_Error_chks ; " & _
                        " EXCEPTION " & _
                        " 	WHEN OTHERS then " & _
                        " 		UTL_FILE.fclose(in_file) ; " & _
                        "       :P_MESSAGE := SQLERRM ; " & _
                        " 		ROLLBACK ; " & _
                        " END ; "

        Try
            con.Open()
            cmd = New OracleCommand(CityQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = hfBnkAccId.Value
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = ParameterDirection.Output
            ErrChk = New OracleParameter("P_ERR_CHKS", OracleType.VarChar, 4000)
            ErrChk.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrChk)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            If ErrChk.Value.ToString <> "" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrChk.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub


    Protected Sub rbClearCheck_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbClearCheck.Click
        Dim ChkQuery As String = ""
        Dim ErrMsg As OracleParameter
        Dim P_WHERE As OracleParameter
        ChkQuery = " DECLARE " & _
                                    " l_start_date	    DATE ; " & _
                                    " l_end_date	    DATE ; " & _
                                    " l_count           number := 0 ; " & _
                                    " l_where 		    VARCHAR2(1024) ; " & _
                    " BEGIN " & _
                                    " /* -- Check to see whether if the check has been already been cleared for the range or not */ " & _
                                    " /* -- if cleared, popup message */ " & _
                        " BEGIN " & _
                                " SELECT  " & _
                                                "  MIN(RECONCILIATION_DATE) " & _
                                                "  , MAX(RECONCILIATION_DATE) " & _
                                " INTO  " & _
                                                " l_start_date " & _
                                                " , l_end_date " & _
                                " FROM  " & _
                                                " payroll_check_register " & _
                                " WHERE  " & _
                                            " bnk_acc_id  = :P_BNK_ACC_ID " & _
                                            " AND check_number BETWEEN :P_START_CHECK AND :P_END_CHECK " & _
                                            " AND reconciliation_date IS NOT NULL     /*-- Should be reconciliation date is not null*/ " & _
                                            " AND void_date IS NULL              /*-- Should not be voided*/ " & _
                                            " AND status  = 'PRINTED' ;           /*-- Should be Printed status*/ " & _
                            " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                        "  l_start_date := NULL ; " & _
                                        "  l_end_date  := NULL ; " & _
                        "	END ; " & _
                            " IF l_start_date IS NOT NULL THEN  " & _
                                    " :P_MESSAGE := 'Some of the checks has already been Reconciled during the period '|| to_char(l_start_date, 'mm/dd/yy') || ' - '|| to_char(l_end_date, 'mm/dd/yy')|| '. Please run the report and see the check number. ' ;  " & _
                                    " 	RETURN ;  " & _
                            " END IF ;  " & _
                            "/* --Update payroll check register */ " & _
                            " UPDATE  " & _
                                     " payroll_check_register  " & _
                            " SET  " & _
                                    " reconciliation_date = TRUNC(:P_STATEMENT_DATE)  " & _
                            " WHERE  " & _
                                    " bnk_acc_id = :P_BNK_ACC_ID  " & _
                                    " AND check_number BETWEEN :P_START_CHECK AND :P_END_CHECK  " & _
                                    " AND reconciliation_date IS NULL					/*-- Should be reconciliation date is null*/  " & _
                                    " AND void_date IS NULL						/*-- Should not be voided*/  " & _
                                    " AND status = 'PRINTED' ;					/*-- Should be Printed status*/  " & _
                    "/* Construct a WHERE clause based on user selection and display Check Register info */" & _
                    " 	l_where := ' bnk_acc_id  = '|| :P_BNK_ACC_ID  " & _
                                    " || ' AND check_number BETWEEN '|| :P_START_CHECK || ' AND '|| :P_END_CHECK  " & _
                                    " || ' AND trunc(reconciliation_date) =' ||  ''''|| trunc(:P_STATEMENT_DATE) || ''''  " & _
                                    " || ' AND void_date is null '     					                /*  -- Should not be voided*/  " & _
                                    " || ' AND status  = ' || '''' ||  'PRINTED' || '''' ;      			/* -- Should be Printed status */  " & _
                    " 	:P_WHERE := l_where ;  " & _
                    " 	:P_MESSAGE := 'SUCCESS' ;  " & _
                    " EXCEPTION  " & _
                                " WHEN OTHERS THEN  " & _
                                " :P_MESSAGE := 'ERR=== ' || SQLERRM ;  " & _
                    " END ;  "
        Try
            con.Open()
            cmd = New OracleCommand(ChkQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = hfBnkAccId.Value
            cmd.Parameters.Add("P_START_CHECK", OracleType.Number).Value = rntbStrtChkNo.Value
            cmd.Parameters.Add("P_END_CHECK", OracleType.Number).Value = rntbEndChkNo.Value
            cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime).Value = rdpStatementDate.SelectedDate
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            P_WHERE = New OracleParameter("P_WHERE", OracleType.VarChar, 4000)
            ErrMsg.Direction = ParameterDirection.Output
            P_WHERE.Direction = ParameterDirection.Output
            cmd.Parameters.Add(P_WHERE)
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            If ErrMsg.Value = "SUCCESS" Then
                If P_WHERE.Value <> "" Then
                    whereCond = P_WHERE.Value
                End If
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbUnClearCheck_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUnClearCheck.Click
        Dim query As String = ""

        query = " BEGIN " & _
                        " /*--Update only reconciliation date is null based on bank id and check number*/ " & _
                    " UPDATE " & _
                        "  payroll_check_register " & _
                    " SET  " & _
                        " RECONCILIATION_DATE = NULL " & _
                    " WHERE  " & _
                        " bnk_acc_id  = :P_BNK_ACC_ID  " & _
                        " AND check_number BETWEEN :P_START_CHECK AND :P_END_CHECK " & _
                        " AND RECONCILIATION_DATE = TRUNC(:P_STATEMENT_DATE) " & _
                        " /* --AND RECONCILIATION_DATE IS NOT NULL  		-- Should be reconciliation date is not null */ " & _
                        " AND void_date IS NULL         			    /* -- Should not be voided*/ " & _
                        " AND status  = 'PRINTED' ;      			    /* -- Should be Printed status*/ " & _
                        " :P_MESSAGE := 'SUCCESS' ; " & _
                " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'ERR===== ' || SQLERRM ; " & _
                            " ROLLBACK ; " & _
                " END ; "


        Try
            con.Open()
            Dim ErrMsg As OracleParameter
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = hfBnkAccId.Value
            cmd.Parameters.Add("P_START_CHECK", OracleType.Number, 10).Value = rntbStrtChkNo.Value
            cmd.Parameters.Add("P_END_CHECK", OracleType.Number, 10).Value = rntbEndChkNo.Value
            cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime, 10).Value = rdpStatementDate.SelectedDate
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgPayChkRegister_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayChkRegister.ItemCommand
        If e.CommandName = "ClearFilter" Then
            ClearFilter()
        ElseIf e.CommandName = "ShowFilter" Then
            rgPayChkRegister.AllowFilteringByColumn = True
            ClearFilter()
            rgPayChkRegister.Rebind()
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayChkRegister.AllowFilteringByColumn = False
            rgPayChkRegister.Rebind()
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        End If
    End Sub

    Protected Sub ClearFilter()
        rgPayChkRegister.MasterTableView.GetColumn("CHECK_DATE").CurrentFilterValue = ""
        rgPayChkRegister.MasterTableView.GetColumn("CHECK_NUMBER").CurrentFilterValue = ""
        rgPayChkRegister.MasterTableView.GetColumn("CHECK_AMOUNT").CurrentFilterValue = ""
        rgPayChkRegister.MasterTableView.GetColumn("RECONCILIATION_DATE").CurrentFilterValue = ""
        rgPayChkRegister.MasterTableView.GetColumn("NAME").CurrentFilterValue = ""
        rgPayChkRegister.MasterTableView.GetColumn("SSN").CurrentFilterValue = ""
    End Sub

    Protected Sub rgPayChkRegister_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPayChkRegister.PreRender
        Dim orderBy As String = " ORDER BY pcr.check_number"
        If whereCond <> "" Then
            sdsPayChkRegister.SelectCommand = sdsPayChkRegister.SelectCommand + " WHERE " + whereCond & orderBy
            whereCond = ""
        Else
            If hfBnkAccId.Value <> "" And rdpQryCheckDate.SelectedDate.ToString <> "" And rntbQryStrtChkNo.Value.ToString <> "" And rntbQryEndChkNo.Value.ToString <> "" Then
                sdsPayChkRegister.SelectCommand = sdsPayChkRegister.SelectCommand + " WHERE pcr.check_date = '" & Format(rdpQryCheckDate.SelectedDate, "dd-MMM-yyyy") & "'" & _
                                                                                    " AND pcr.check_number BETWEEN " & rntbQryStrtChkNo.Value & " AND " & rntbQryEndChkNo.Value & _
                                                                                    " AND pcr.bnk_acc_id = " & hfBnkAccId.Value & orderBy
            Else
                sdsPayChkRegister.SelectCommand = sdsPayChkRegister.SelectCommand + " WHERE pcr.pay_chk_reg_id = 0 "
            End If
        End If
        rgPayChkRegister.Rebind()

        If rgPayChkRegister.MasterTableView.GetColumn("CHECK_DATE").CurrentFilterValue = "" Then
            rgPayChkRegister.MasterTableView.GetColumn("CHECK_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPayChkRegister.MasterTableView.GetColumn("CHECK_NUMBER").CurrentFilterValue = "" Then
            rgPayChkRegister.MasterTableView.GetColumn("CHECK_NUMBER").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPayChkRegister.MasterTableView.GetColumn("CHECK_AMOUNT").CurrentFilterValue = "" Then
            rgPayChkRegister.MasterTableView.GetColumn("CHECK_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPayChkRegister.MasterTableView.GetColumn("RECONCILIATION_DATE").CurrentFilterValue = "" Then
            rgPayChkRegister.MasterTableView.GetColumn("RECONCILIATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgPayChkRegister.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgPayChkRegister.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgPayChkRegister.MasterTableView.GetColumn("SSN").CurrentFilterValue = "" Then
            rgPayChkRegister.MasterTableView.GetColumn("SSN").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgPayChkRegister.AllowFilteringByColumn Then
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPayChkRegister.AllowFilteringByColumn Then
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbClearFilter"), LinkButton).Visible = False
        End If
    End Sub
   
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
