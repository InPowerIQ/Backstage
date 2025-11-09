'=======================================================================================================
'' Purpose : CheckReconciliation 
''
''   Who              When             What
'' --------          ---------        --------           
''  Sethu             12-Oct-15        Intial
''  Siddharth.R       10-Mar-16        Revisit.
''  Anandhi.S	      07-Jul-2016	   Modified Excel Report Parameter passing in
''						               rbExcelFormat_click event to get correct  format
''  Freeda            16-sep-2016      To add StyleSheet
''  Ushanandhini M    10-Nov-2016      To add Ajax Loading Panel
''  Ushanandhini M    09-Dec-2016      To change the Parameter in report Generation
''  Sathish kumar S R 10-Oct-2019      RDF to Trdx conversion and Report calling path via ReportsWS webservice
''  Saranya. A        02-Jan-2019      MemberID Changes in CheckRegister(), rgChkRegister Grid.
''  Vijaya Vaishnavi J M 31-Mar-2020   Change the datatype of oracleparameter from 'varchar' into 'char'
''                                     To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                     Function Name - getCityData, getFidelityData, rbClrChk_Click, rbUnClrChk_Click, rbGetChk_Click
''  Divyaeswari R     21-Apr-2020      Rdf to Trdx conversion and Report Calling path via ReportsWS webservice for CheckReconciliation Pdf report.
''=======================================================================================================
' Grid Used
' 1. rgChkRegister -  SQLDataSource - sdsChkRegister
' 
''=======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Imports System.IO

Partial Class MailRoom_CheckReconciliation
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Report As New wsBackStage
    Dim strFilePath As String
    Dim rcbBank As RadComboBox
    Dim ErrMsg, err_chks, where As New OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsChkRegister.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsEmpty.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        TryCast(ucBankAccForGrid.FindControl("hfReconFlag"), HiddenField).Value = "Y"
        rcbBank = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBank.OnClientSelectedIndexChanged = "rcbBank_OnClientSelectedIndexChanged"
        rcbBank.OnClientTextChange = "rcbBank_OnClientTextChange"
        rcbBank.TabIndex = "1"
        rcbBank.Focus()

        strFilePath = Session("blob_dir")
        'Used for View CheckReconciliation Page
        If Request("Context") = "View" Then
            rbImport.Enabled = False
            rbClrChk.Enabled = False
            rbUnClrChk.Enabled = False
        End If

        If Not Page.IsPostBack Then
            rgChkRegister.DataSource = String.Empty
            rgChkRegister.DataBind()
        End If

        rbUnClrChk.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    '' Changed by Saranya. A on 02-Jan-2020 for Member ID changes
    Private Sub CheckRegister()
        sdsChkRegister.SelectCommand = " SELECT " &
                                                " cr.chk_reg_id  " &
                                                " , cr.bnk_acc_id " &
                                                " , cr.chk_date    check_date" &
                                                " , cr.chk_number  " &
                                                " , TRIM(TO_CHAR(NVL(cr.amount_chk, 0), '999,999,999.99'))  amount_chk  " &
                                                " , cr.reconciliation_date  " &
                                                " , p.fid_ssn  " &
                                                " , p.member_id  " &
                                                " , p.name || decode(p.first_name, null, '', ', ') || p.first_name     name  " &
                                         " FROM " &
                                                " check_register      cr   " &
                                                " JOIN parties       p             ON (p.pty_id = cr.pty_id)  " &
                                  " WHERE 1 = 1 "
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
            If rcbBankFidility.SelectedValue = "CITI" Then
                getCityData(rcbBank.SelectedValue, fileName)
            ElseIf rcbBankFidility.SelectedValue = "FIDELITY" Then
                getFidelityData(rcbBank.SelectedValue, fileName)
            End If
        End If
    End Sub

    Protected Sub getCityData(ByVal P_bank_acc_id As String, ByVal fileName As String)
        Dim CityQuery As String = ""

        CityQuery = " DECLARE " &
                                     " l_file_name             	VARCHAR2(128) := :P_FILE_NAME ; " &
                                     " in_file                 	UTL_FILE.File_Type; " &
                                     " l_line                  	VARCHAR2(512) ; " &
                                     " l_account               	VARCHAR2(40) ; " &
                                     " l_chk_date              	DATE ; " &
                                     " l_chk_type              	VARCHAR2(40) ; " &
                                     " l_chk_num_str           	VARCHAR2(40) ; " &
                                     " l_chk_number            	NUMBER ; " &
                                     " l_chk_amount            	NUMBER ; " &
                                     " l_chk_count             	NUMBER := 0; " &
                                     " l_reconciled            	NUMBER := 0; " &
                                     " l_reconcile_failed      	NUMBER := 0; " &
                                     " l_check_status_id      	NUMBER ; " &
                                     " l_chk_reg_id		        NUMBER ; " &
                                     " l_status                	VARCHAR2(512) ; " &
                                     " l_already_reconciled	    NUMBER := 0; " &
                                     " l_reconciliation_date	DATE ; " &
                                     " l_Error_chks            	VARCHAR2(4000) := ''; " &
                                     " l_bnk_acc_num 		    VARCHAR2(20);  " &
                                     " l_file_path              VARCHAR2(20); " &
                                     " 	FUNCTION get_err_line(i_err_msg in varchar2) " &
                                     " 	RETURN varchar2 IS " &
                      " BEGIN " &
                                     " RETURN 'Error occured when importing record ' || chr(10) || " &
                                     " 'Check# : ' || l_chk_number || chr(10) || " &
                                     " 'Check amount: ' || l_chk_amount || chr(10) || " &
                        " 			'Check Date: ' || TO_CHAR(l_chk_date, 'MM-DD-RRRR') || chr(10) || " &
                        "			i_err_msg ; " &
                     " 	END ; " &
                        " 	FUNCTION  get_string( " &
                        " 			i_line in varchar2, " &
                        " 			i_pos  in number " &
                        " 			) " &
                        " 	RETURN varchar2 is " &
                        " 		l_str  	varchar2(128) ; " &
                        " 		l_delim  	varchar2(1) := ',' ; " &
                        " 		l_size 	number ; " &
                        " 		l_st_pos 	number ; " &
                        " 		l_pos 	number ; " &
                        " 	BEGIN " &
                        " 		l_pos := instr(i_line, l_delim, 1, i_pos) ; " &
                        " 		/*-- determine first char offset*/ " &
                        " 		IF i_pos > 1 THEN " &
                        " 			l_st_pos := instr(i_line, l_delim, 1, i_pos-1) + 1 ; " &
                        " 			IF nvl(l_pos, 0) = 0 and l_st_pos > 1 THEN " &
                        " 				l_pos := LENGTH(i_line) + 1 ; " &
                        " 			END IF ; " &
                        " 		ELSE " &
                        " 			l_st_pos := 1 ; " &
                        " 		END IF ; " &
                        " 		/*-- get size*/ " &
                        "  		l_size := l_pos - l_st_pos ; " &
                        " 	 " &
                        " 		RETURN LTRIM(RTRIM(translate(substr(i_line, l_st_pos, l_size), 'A"" '|| chr(10) || chr(13), 'A'))) ; " &
                        " 	END ; " &
                        " BEGIN " &
                        " /* -Update only reconciliation date is null base on bank id */ " &
                        " /* --and check number; */ " &
                        " l_check_status_id := chk_pkg.get_chk_stat_id('PRINTED'); " &
                        "  " &
                        " /* --Get Bank acc_num because acc_number has multiple bank set up */ " &
                        " /* -- For example 1001262 has FLEX and FLEX-ISAS */ " &
                        " SELECT bnk_acc_num  " &
                        " INTO l_bnk_acc_num " &
                        " FROM bank_accounts  " &
                        " WHERE bnk_acc_id = :P_BNK_ACC_ID ; " &
                        " 	/* -- Process and create records */ " &
                 " 	BEGIN " &
                        " SELECT ecs_pkg.get_blob_dir('DB') INTO l_file_path FROM dual ; " &
                        " in_file  := utl_file.fopen(l_file_path, l_file_name, 'r'); " &
                        " LOOP " &
                        " UTL_FILE.Get_Line(in_file, l_line); " &
                        " IF  ltrim(rtrim(l_line)) IS NOT NULL and get_string(l_line, 1) != 'Account' THEN " &
                        " 				/*-- Parse values*/ " &
                        " 				l_account := get_string(l_line, 1) ; " &
                        " 				l_chk_date   := to_date(get_string(l_line, 2), 'MM-DD-RRRR') ; " &
                        " 				l_chk_num_str := get_string(l_line, 3) ; " &
                        " 				l_chk_amount := to_number(get_string(l_line, 4)) ; " &
                        "  " &
                        " 				IF UPPER(l_chk_num_str) LIKE 'CHECK%' THEN " &
                        " 					l_chk_number := TO_NUMBER(SUBSTR(l_chk_num_str, INSTR(l_chk_num_str, '#', 1)+1)) ; " &
                        " 				ELSE " &
                        " 					l_chk_number := 0 ; " &
                        " 				END IF ; " &
                        " 				IF l_account != l_bnk_acc_num THEN " &
                        " 					:P_MESSAGE := 'Please select the correct Bank Account ' || l_account ; " &
                        " 					ROLLBACK ; " &
                        " 					RETURN ; " &
                        " 				END IF ; " &
                        " 				/* -- Validate record - if entire record blank, do not process */ " &
                        " 				IF NVL(l_chk_number,0) = 0 THEN " &
                        " 					NULL ; " &
                        " 				ELSE " &
                        " 					l_chk_count :=  l_chk_count + 1; " &
                        "					BEGIN " &
                        " 						SELECT  " &
                        " 							chk_reg_id " &
                        " 							, reconciliation_date " &
                        " 						INTO  " &
                        " 							l_chk_reg_id " &
                        " 							, l_reconciliation_date " &
                        "						FROM  " &
                        " 							check_register " &
                        " 						WHERE  " &
                        " 							bnk_Acc_id  in ( SELECT bnk_acc_id FROM bank_accounts WHERE bnk_acc_num = l_bnk_acc_num) " &
                        " 							AND chk_number     = l_chk_number " &
                        " 							AND amount_chk     = l_chk_amount " &
                        " 							/*-- AND reconciliation_date is null            	-- Should be reconciliation date is null */ " &
                        " 							AND chk_void_date  is null                 		/* -- Should not be voided */ " &
                        " 							AND chk_reg_type  = 'PAYMENT'              	/* -- Should be PAYMENT only * / " &
                        " 							AND chk_status_id = l_check_status_id      	/* -- Should be PRinted status */ ; " &
                        "  " &
                        " 						IF l_reconciliation_date IS NULL THEN " &
                        " 							UPDATE check_register " &
                        " 							SET RECONCILIATION_DATE = trunc(l_chk_date) " &
                        " 							WHERE chk_reg_id = l_chk_reg_id ; " &
                        "  " &
                        " 					        l_reconciled       :=  l_reconciled + 1; " &
                        " 						ELSE " &
                        " 							l_already_reconciled       :=  l_already_reconciled + 1; " &
                        " 						END IF; " &
                        "  " &
                        " 					EXCEPTION WHEN OTHERS THEN " &
                        " 						NULL; " &
                        " 						l_Error_chks       :=  l_Error_chks || l_chk_number || ', '; " &
                        " 						l_reconcile_failed :=  l_reconcile_failed + 1; " &
                        " 					END; " &
                        " 				END IF ; " &
                        " 			END IF ; " &
                        " 		END LOOP ; " &
                        " 	EXCEPTION " &
                        " 		WHEN NO_DATA_FOUND THEN " &
                        " 			utl_file.fclose(in_file) ; " &
                        " 		WHEN OTHERS THEN " &
                        "           :P_MESSAGE := get_err_line(SQLERRM) ; " &
                        " 			ROLLBACK ; " &
                        " 			RETURN ; " &
                        " 	END ; " &
                        " 	/*-- Save new records*/ " &
                        " 	/* -- Display Status info to users */ " &
                        " 	:P_MESSAGE := 'RECONCILED STATUS ' || chr(10) || '================= ' || chr(10) || 'RECONCILED         : ' || l_reconciled || chr(10) || 'ALREADY RECONCILED : ' || l_already_reconciled || chr(10) || 'FAILED             : ' || l_reconcile_failed ; " &
                        " 	:P_ERR_CHKS := 'ERRORED CHECKS: ' || l_Error_chks ; " &
                        " EXCEPTION " &
                        " 	WHEN OTHERS then " &
                        " 		UTL_FILE.fclose(in_file) ; " &
                        " 		rollback ; " &
                        "       :P_MESSAGE := SQLERRM ; " &
                        " END ; "

        Try
            con.Open()
            cmd = New OracleCommand(CityQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = hfBnkAccId.Value
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            err_chks = New OracleParameter("P_ERR_CHKS", OracleType.Char, 2000)
            err_chks.Direction = ParameterDirection.Output
            cmd.Parameters.Add(err_chks)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "" Then
                ramChkRecon.Alert(ErrMsg.Value)
                rcbBank.Text = ""
                rtbDescription.Text = ""
            End If
            err_chks.Value = err_chks.Value.ToString().Trim()
            If err_chks.Value <> "" Then
                ramChkRecon.Alert(err_chks.Value)
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub getFidelityData(ByVal P_bank_acc_id As String, ByVal fileName As String)
        Dim FidelityData As String = ""

        FidelityData = " DECLARE " &
                                     " l_file_name             	VARCHAR2(128) := :P_FILE_NAME ; " &
                                     " in_file                  UTL_FILE.File_Type ; " &
                                     " l_line                  	VARCHAR2(512) ; " &
                                     " l_chk_date              	date ; " &
                                     " l_chk_type              	VARCHAR2(40) ; " &
                                     " l_chk_number            	NUMBER ; " &
                                     " l_chk_amount            	NUMBER := 0; " &
                                     " l_chk_count             	NUMBER := 0; " &
                                     " l_reconciled            	NUMBER := 0; " &
                                     " l_reconcile_failed      	NUMBER := 0; " &
                                     " l_check_status_id      	NUMBER ; " &
                                     " l_chk_reg_id		        NUMBER ; " &
                                     " l_status                	VARCHAR2(512) ; " &
                                     " l_already_reconciled	    NUMBER := 0; " &
                                     " l_reconciliation_date	date ; " &
                                     " l_Error_chks            	VARCHAR2(4000) := ''; " &
                                     " l_file_path              VARCHAR2(20); " &
                                     " l_bnk_acc_num 		    VARCHAR2(20);  " &
                                     "  " &
                                     " 	FUNCTION get_err_line(i_err_msg in varchar2) " &
                                     " 	RETURN varchar2 IS " &
                      " BEGIN " &
                                     " RETURN 'Error occured when importing record ' || chr(10) || " &
                                     " 'Check# : ' || l_chk_number || chr(10) || " &
                                     " 'Check amount: ' || l_chk_amount || chr(10) || " &
                                     " 'Check_type: ' || l_chk_type || chr(10) || " &
                        " 			'Check Date: ' || TO_CHAR(l_chk_date, 'MM-DD-RRRR') || chr(10) || " &
                        "			i_err_msg ; " &
                     " 	END ; " &
                        " 	FUNCTION  get_string( " &
                        " 			i_line in varchar2, " &
                        " 			i_pos  in number " &
                        " 			) " &
                        " 	RETURN varchar2 is " &
                        " 		l_str  	varchar2(128) ; " &
                        " 		l_delim  	varchar2(1) := ',' ; " &
                        " 		l_size 	number ; " &
                        " 		l_st_pos 	number ; " &
                        " 		l_pos 	number ; " &
                        " 	BEGIN " &
                        " 		l_pos := instr(i_line, l_delim, 1, i_pos) ; " &
                        " 		/*-- determine first char offset*/ " &
                        " 		IF i_pos > 1 THEN " &
                        " 			l_st_pos := instr(i_line, l_delim, 1, i_pos-1) + 1 ; " &
                        " 			IF nvl(l_pos, 0) = 0 and l_st_pos > 1 THEN " &
                        " 				l_pos := LENGTH(i_line) + 1 ; " &
                        " 			END IF ; " &
                        " 		ELSE " &
                        " 			l_st_pos := 1 ; " &
                        " 		END IF ; " &
                        " 		/*-- get size*/ " &
                        "  		l_size := l_pos - l_st_pos ; " &
                        " 	 " &
                        " 		RETURN LTRIM(RTRIM(translate(substr(i_line, l_st_pos, l_size), 'A"" '|| chr(10) || chr(13), 'A'))) ; " &
                        " 	END ; " &
                        " BEGIN " &
                        " /* -Update only reconciliation date is null base on bank id */ " &
                        " /* --and check number; */ " &
                        " l_check_status_id := chk_pkg.get_chk_stat_id('PRINTED'); " &
                        "  " &
                        " /* --Get Bank acc_num because acc_number has multiple bank set up */ " &
                        " /* -- For example 1001262 has FLEX and FLEX-ISAS */ " &
                        " SELECT bnk_acc_num  " &
                        " INTO l_bnk_acc_num " &
                        " FROM bank_accounts  " &
                        " WHERE bnk_acc_id = :P_BNK_ACC_ID ; " &
                        " 	/* -- Process and create records */ " &
                 " 	BEGIN " &
                 "          SELECT ecs_pkg.get_blob_dir('DB') INTO l_file_path FROM dual ; " &
                                " in_file  := utl_file.fopen(l_file_path, l_file_name, 'r'); " &
                        " LOOP " &
                        " UTL_FILE.Get_Line(in_file, l_line); " &
                        " IF  ltrim(rtrim(l_line)) IS NOT NULL and get_string(l_line, 1) != 'Date' THEN " &
                        " 				/*-- Parse values*/ " &
                        " 				l_chk_date   := to_date(get_string(l_line, 1), 'MM-DD-RRRR') ; " &
                        "               l_chk_number := to_number(get_string(l_line, 2)) ; " &
                        "    			l_chk_amount := to_number(get_string(l_line, 3))*-1 ; " &
                        "               l_chk_type   := get_string(l_line, 4) ; " &
                        "               /*-- Validate record - if entire record blank, do not process*/ " &
                        "               IF (l_chk_type ='Deposit' OR l_chk_type ='DEPOSIT' OR l_chk_type ='Deposit' OR NVL(l_chk_number,0) = 0) THEN " &
                        "                   NULL ; " &
                        " 				ELSE " &
                        " 					l_chk_count :=  l_chk_count + 1; " &
                        "					BEGIN " &
                        " 						SELECT  " &
                        " 							chk_reg_id " &
                        " 							, reconciliation_date " &
                        " 						INTO  " &
                        " 							l_chk_reg_id " &
                        " 							, l_reconciliation_date " &
                        "						FROM  " &
                        " 							check_register " &
                        " 						WHERE  " &
                        " 							bnk_Acc_id  in ( SELECT bnk_acc_id FROM bank_accounts WHERE bnk_acc_num = l_bnk_acc_num) " &
                        " 							AND chk_number     = l_chk_number " &
                        " 							AND amount_chk     = l_chk_amount " &
                        " 							/*-- AND reconciliation_date is null            	-- Should be reconciliation date is null */ " &
                        " 							AND chk_void_date  is null                 		/* -- Should not be voided */ " &
                        " 							AND chk_reg_type  = 'PAYMENT'              	/* -- Should be PAYMENT only * / " &
                        " 							AND chk_status_id = l_check_status_id      	/* -- Should be PRinted status */ ; " &
                        " 						IF l_reconciliation_date IS NULL THEN " &
                        " 							UPDATE check_register " &
                        " 							SET RECONCILIATION_DATE = trunc(l_chk_date) " &
                        " 							WHERE chk_reg_id = l_chk_reg_id ; " &
                        "                           	/*--count No. of reconciled.*/ " &
                        " 					                                 l_reconciled       :=  l_reconciled + 1; " &
                        " 						ELSE " &
                        "                              /*--count No. of reconciled.*/ " &
                        " 							l_already_reconciled       :=  l_already_reconciled + 1; " &
                        " 						END IF; " &
                        " 					EXCEPTION " &
                        "                        WHEN OTHERS THEN " &
                        " 						NULL; " &
                        " 						l_Error_chks       :=  l_Error_chks || l_chk_number || ', '; " &
                        " 						l_reconcile_failed :=  l_reconcile_failed + 1; " &
                        " 					END; " &
                        " 				END IF ; " &
                        " 			END IF ; " &
                        " 		END LOOP ; " &
                        " 	EXCEPTION " &
                        " 		WHEN NO_DATA_FOUND THEN " &
                        " 			utl_file.fclose(in_file) ; " &
                        " 		WHEN OTHERS THEN " &
                        "           :P_MESSAGE := get_err_line(SQLERRM) ; " &
                        " 			ROLLBACK ; " &
                        "           RETURN ; " &
                        " 	END ; " &
                        " 	/*-- Save new records*/ " &
                        " 	/* -- Display Status info to users */ " &
                        " 	:P_MESSAGE := 'RECONCILED STATUS ' || chr(10) || '================= ' || chr(10) || 'RECONCILED         : ' || l_reconciled || chr(10) || 'ALREADY RECONCILED : ' || l_already_reconciled || chr(10) || 'FAILED             : ' || l_reconcile_failed ; " &
                        " 	:P_ERR_CHKS := 'ERRORED CHECKS: ' || l_Error_chks ; " &
                        " EXCEPTION " &
                        " 	WHEN OTHERS then " &
                        " 		utl_file.fclose(in_file) ; " &
                        "       :P_MESSAGE := SQLERRM ; " &
                        " 		rollback ; " &
                        " END ; "

        Try
            con.Open()
            cmd = New OracleCommand(FidelityData, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = hfBnkAccId.Value
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            err_chks = New OracleParameter("P_ERR_CHKS", OracleType.Char, 2000)
            err_chks.Direction = ParameterDirection.Output
            cmd.Parameters.Add(err_chks)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            err_chks.Value = err_chks.Value.ToString().Trim()
            ramChkRecon.Alert(ErrMsg.Value)
            If err_chks.Value.ToString <> "" Then
                ramChkRecon.Alert(err_chks.Value.ToString)
            End If

        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbClrChk_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbClrChk.Click
        Dim ChkQuery As String = ""

        ChkQuery = " DECLARE " &
                                    " l_start_date	DATE ; " &
                                    " l_end_date	    DATE ; " &
                                    " l_check_status_id check_register.chk_status_id%TYPE ; " &
                                    " l_where 		VARCHAR2(4000) ; " &
                    " BEGIN " &
                                    " /* -- Get the Printed Status ID */ " &
                                    " l_check_status_id := chk_pkg.get_chk_stat_id('PRINTED'); " &
                                    " /*-- Check to see whether if the check has been already been cleared for the range or not */ " &
                    " BEGIN " &
                                " SELECT  " &
                                                "  MIN(RECONCILIATION_DATE) " &
                                                "  , max(RECONCILIATION_DATE) " &
                                " INTO  " &
                                                " l_start_date " &
                                                " , l_end_date " &
                                " FROM  " &
                                                " check_register " &
                                " WHERE  " &
                                            " bnk_Acc_id  = :P_BNK_ACC_ID " &
                                            " AND chk_number BETWEEN :P_START_CHECK AND :P_END_CHECK " &
                                            " AND reconciliation_date is not null     /*-- Should be reconciliation date is null*/ " &
                                            " AND chk_void_date  is null              /*-- Should not be voided*/ " &
                                            " AND chk_reg_type  = 'PAYMENT'           /*-- Should be PAYMENT only*/ " &
                                            " AND chk_status_id = l_check_status_id   /*-- Should be PRinted status*/ ; " &
                            " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                        "  l_start_date := NULL ; " &
                                        "  l_end_date  := NULL ; " &
                  "	END ; " &
                            " IF l_start_date IS NOT NULL THEN  " &
                                    " :P_MESSAGE := 'Some of the checks has already been Reconciled during the period '|| to_char(l_start_date, 'mm/dd/yy') || ' - '|| to_char(l_end_date, 'mm/dd/yy')|| '. Please run the report and see the check number. ' ;  " &
                                    " 	RETURN ;  " &
                            " END IF ;  " &
                            "/* Update the check register */ " &
                        " UPDATE  " &
                                     " check_register  " &
                        " SET  " &
                                    " reconciliation_date = TRUNC(:P_STATEMENT_DATE)  " &
                        " WHERE  " &
                                    " bnk_acc_id = :P_BNK_ACC_ID  " &
                                    " AND chk_number BETWEEN :P_START_CHECK AND :P_END_CHECK  " &
                                    " AND reconciliation_date IS NULL					/*-- Should be reconciliation date is null*/  " &
                                    " AND chk_void_date IS NULL						/*-- Should not be voided*/  " &
                                    " AND chk_reg_type = 'PAYMENT'					/*-- Should be PAYMENT only*/  " &
                                    " AND chk_status_id = l_check_status_id 		    /*-- Should be PRinted status*/ ; " &
                    " 	l_where := ' AND bnk_Acc_id  = '|| :P_BNK_ACC_ID  " &
                                    " || ' AND chk_number BETWEEN '|| :P_START_CHECK || ' AND '|| :P_END_CHECK  " &
                                    " || ' AND trunc(reconciliation_date) =' ||  ''''|| trunc(:P_STATEMENT_DATE) || ''''  " &
                                    " || ' AND chk_void_date  is null '     					                /*  -- Should not be voided*/  " &
                                    " || ' AND chk_reg_type  = ' || '''' ||  'PAYMENT' || ''''      			/* -- Should be PAYMENT only */  " &
                                    " || ' AND chk_status_id = '|| l_check_status_id 				            /* -- Should be PRinted status */ ;  " &
                    " 	:P_WHERE := l_where ;  " &
                    " 	:P_MESSAGE := 'SUCCESS' ;  " &
                    " EXCEPTION  " &
                                " WHEN OTHERS THEN  " &
                                " :P_MESSAGE := 'ERR=== ' || SQLERRM ;  " &
                    " END ;  "
        Try
            con.Open()
            cmd = New OracleCommand(ChkQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = hfBnkAccId.Value
            cmd.Parameters.Add("P_START_CHECK", OracleType.Number).Value = rntbStartChkNo.Text
            cmd.Parameters.Add("P_END_CHECK", OracleType.Number).Value = rntbEndChkNo.Text
            cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime).Value = rdpStatementDate.SelectedDate

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            where = New OracleParameter("P_WHERE", OracleType.Char, 2000)
            where.Direction = ParameterDirection.Output
            cmd.Parameters.Add(where)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            where.Value = where.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If where.Value <> "" Then
                    CheckRegister()
                    sdsChkRegister.SelectCommand = String.Format("{0} {1} ORDER BY cr.chk_number", sdsChkRegister.SelectCommand, where.Value)
                    rgChkRegister.DataSourceID = sdsChkRegister.ID
                    rgChkRegister.DataBind()
                End If
            Else
                ramChkRecon.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbUnClrChk_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUnClrChk.Click
        Dim UnClearQuery As String = ""

        UnClearQuery = " DECLARE " &
                        " 	l_check_status_id 	NUMBER ; " &
                        " BEGIN " &
                                 " /*--Update only reconciliation date is null based on bank id and check number*/ " &
                        " 	l_check_status_id := chk_pkg.get_chk_stat_id('PRINTED'); " &
                        "UPDATE  " &
                                "  check_register " &
                         " SET  " &
                                " RECONCILIATION_DATE = NULL " &
                        " WHERE  " &
                                " bnk_Acc_id  = :P_BNK_ACC_ID  " &
                                " AND chk_number BETWEEN :P_START_CHECK  AND :P_END_CHECK " &
                                " AND RECONCILIATION_DATE = trunc(:P_STATEMENT_DATE) " &
                                " /* AND RECONCILIATION_DATE IS NOT NULL  		/* -- Should be reconciliation date is not null*/ " &
                                " AND chk_void_date  is null         			/* -- Should not be voided*/ " &
                                " AND chk_reg_type  = 'PAYMENT'      			/* -- Should be PAYMENT only*/ " &
                                " AND chk_status_id = l_check_status_id 		/* -- Should be PRinted status */ ; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'ERR===== ' || SQLERRM ; " &
                                    " ROLLBACK; " &
                                    " RETURN; " &
                        " END ; "


        Try
            con.Open()
            Dim ErrMsg As OracleParameter
            cmd = New OracleCommand(UnClearQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = hfBnkAccId.Value
            cmd.Parameters.Add("P_START_CHECK", OracleType.Number, 10).Value = rntbStartChkNo.Text
            cmd.Parameters.Add("P_END_CHECK", OracleType.Number, 10).Value = rntbEndChkNo.Text
            cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime, 10).Value = rdpStatementDate.SelectedDate

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "" Then
                ramChkRecon.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rbGetChk_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetChk.Click
        Try
            Dim GetCheck As String = " DECLARE " &
                                      " l_where   VARCHAR2(4000) ; " &
                                         " BEGIN " &
                                                     " l_where := ' AND chk_number BETWEEN '|| :P_FROMCHECK_NUMBER   || ' AND '|| :P_TOCHECK_NUMBER " &
                                                     " || ' AND chk_date ='|| :P_CHK_DATE  ; " &
                                                                         " :P_WHERE := l_where ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE :='ERR===== ' || SQLERRM ; " &
                                        " END; "



            con.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(GetCheck, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_FROMCHECK_NUMBER", OracleType.Number).Value = rntbFrmChkNo.Text
            cmd.Parameters.Add("P_TOCHECK_NUMBER", OracleType.Number).Value = rntbToChkNo.Text
            cmd.Parameters.Add("P_CHK_DATE", OracleType.DateTime).Value = CDate(rdpChkDate.SelectedDate).ToString("dd-MMM-yyyy")

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            where = New OracleParameter("P_WHERE", OracleType.Char, 2000)
            where.Direction = ParameterDirection.Output
            cmd.Parameters.Add(where)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                CheckRegister()
                Dim dummy As String = "AND chk_date = '" & CDate(rdpChkDate.SelectedDate).ToString("dd-MMM-yyyy").ToUpper & "' AND " & "  chk_number BETWEEN " & rntbFrmChkNo.Text & " AND " & rntbToChkNo.Text & " AND bnk_acc_id =" & hfBnkAccId.Value & " "
                sdsChkRegister.SelectCommand = String.Format("{0}{1} ORDER BY chk_number", sdsChkRegister.SelectCommand, dummy)
                rgChkRegister.DataSourceID = sdsChkRegister.ID
                rgChkRegister.DataBind()
            End If

        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rgChkRegister_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChkRegister.ItemCommand
        If e.CommandName = "Filter" Then
            If rdpChkDate.DbSelectedDate IsNot Nothing And rntbFrmChkNo.Value IsNot Nothing And rntbToChkNo.Value IsNot Nothing Then
                CheckRegister()
                Dim where As String = "AND chk_date = '" & CDate(rdpChkDate.SelectedDate).ToString("dd-MMM-yyyy").ToUpper & "' AND " & "  chk_number BETWEEN " & rntbFrmChkNo.Text & " AND " & rntbToChkNo.Text & "AND bnk_acc_id =" & hfBnkAccId.Value & " "
                sdsChkRegister.SelectCommand = String.Format("{0}{1} ORDER BY chk_number", sdsChkRegister.SelectCommand, where)
                rgChkRegister.DataSourceID = sdsChkRegister.ID
                rgChkRegister.DataBind()
            End If
        End If

        If e.CommandName = "Page" Or e.CommandName = "ChangePageSize" Or e.CommandName = "sort" Then
            If rgChkRegister.Items.Count = 0 Then
                rgChkRegister.DataSourceID = sdsEmpty.ID
                rgChkRegister.Rebind()
            Else
                CheckRegister()
                Dim where As String = "AND chk_date = '" & CDate(rdpChkDate.SelectedDate).ToString("dd-MMM-yyyy").ToUpper & "' AND " & "  chk_number BETWEEN " & rntbFrmChkNo.Text & " AND " & rntbToChkNo.Text & "AND bnk_acc_id =" & hfBnkAccId.Value & " "
                sdsChkRegister.SelectCommand = String.Format("{0}{1} ORDER BY chk_number", sdsChkRegister.SelectCommand, where)
                rgChkRegister.DataSourceID = sdsChkRegister.ID
                rgChkRegister.DataBind()

            End If
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub btnEmptyGrid_Click(sender As Object, e As System.EventArgs) Handles btnEmptyGrid.Click
        rgChkRegister.DataSourceID = sdsEmpty.ID
        rgChkRegister.DataBind()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub rgChkRegister_PreRender(sender As Object, e As System.EventArgs) Handles rgChkRegister.PreRender
        If rgChkRegister.MasterTableView.Items.Count <> 0 And rgChkRegister.MasterTableView.IsItemInserted <> True Then
            If rgChkRegister.SelectedIndexes.Count = 0 And rgChkRegister.EditIndexes.Count = 0 Then
                rgChkRegister.SelectedIndexes.Add(0)
                rgChkRegister.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    ''Added by Sathish kumar S R on 10-Oct-19 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCheckReconciliationReport(ByVal paramlist As String, ByVal format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CheckReconciliation", paramlist, format)
        Return OutFileName
    End Function
End Class

