'================================================================================================================================
' Purpose : To clear payroll checks.
'' 
''   Who             When           What
'' --------        -------        -------
'' Shabitha S       07-Sep-2017    Initial(Client Side Conversion) 
''
'' Rajaganapathy    26-Sep-2017    Client Side Conversion
''
'' Suganya R        12-Feb-2020    Changed Report calling path via ReportsWS web service.
''
'' Vinith C         13-Mar-2020     Report Conversion - Changed Report calling path via ReportsWS web service for Excel.
''
'' K. Jusmitha      02-Apr-2020    Cloud Migration - Changed Varchar as char with size 2000
''=================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.IO
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS

Partial Class Account_PayrollCheckReconNew
    Inherits System.Web.UI.Page
    Dim strFilePath As String
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        strFilePath = Session("blob_dir")
        TryCast(ucBankAccForGrid.FindControl("hfReconFlag"), HiddenField).Value = "Y"
        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.TabIndex = 1
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientBlur = "rcbBankAcc_OnClientBlur"
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Suganya R on 12-Feb-2020 for Changed Report calling path via ReportsWS web service
    ''Added by Vinith C on 13-Mar-2020 for Changed Report calling path via ReportsWS web service
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayrollCheckReconReport(ByVal trdxParam As String, ByVal trdxName As String, ByVal trdxFormat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", trdxName, trdxParam, trdxFormat)
        Return OutFileName
    End Function

    '' For  rbImport to import file
    Protected Sub rbImport_Click(sender As Object, e As System.EventArgs) Handles rbImport.Click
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
            hfFileName.Value = fName
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "GetCityData Script", "GetCityData();", True)
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getCityData(ByVal bank_acc_id As String, ByVal fileName As String) As String
        Dim CityQuery As String = ""
        Dim ErrChk, ErrMsg As OracleParameter
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim result As String = "SUCCESS"

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        CityQuery = " DECLARE " & _
                                     " l_file_name             	VARCHAR2(128) := :P_FILE_NAME ; " & _
                                     " l_file_path              VARCHAR2(20) ;                  " & _
                                     " in_file                 	UTL_FILE.FILE_TYPE;             " & _
                                     " l_line                  	VARCHAR2(512) ;                 " & _
                                     " l_account               	VARCHAR2(40) ;                  " & _
                                     " l_chk_date              	DATE ;                          " & _
                                     " l_chk_type              	VARCHAR2(40) ;                  " & _
                                     " l_chk_num_str           	VARCHAR2(40) ;                  " & _
                                     " l_chk_number            	NUMBER ;                        " & _
                                     " l_chk_amount            	NUMBER ;                        " & _
                                     " l_chk_count             	NUMBER := 0;                    " & _
                                     " l_reconciled            	NUMBER := 0;                    " & _
                                     " l_reconcile_failed      	NUMBER := 0;                    " & _
                                     " l_pay_chk_reg_id		    NUMBER ;                        " & _
                                     " l_status                	VARCHAR2(512) ;                 " & _
                                     " l_already_reconciled	    NUMBER := 0;                    " & _
                                     " l_reconciliation_date	DATE ;                          " & _
                                     " l_Error_chks            	VARCHAR2(4000) := '';           " & _
                                     " l_bnk_acc_num 		    VARCHAR2(20); /* --Added on 04/11/06 */ " & _
                     " FUNCTION get_err_line(i_err_msg in varchar2) " & _
                            " RETURN varchar2 IS                    " & _
                     " BEGIN                                        " & _
                                     " RETURN 'Error occured when importing record ' || chr(10) ||       " & _
                                     " 'Check#: ' || l_chk_number || chr(10) ||                          " & _
                                     " 'Check amount: ' || l_chk_amount || chr(10) ||                    " & _
                                     " 'Check Date: ' || TO_CHAR(l_chk_date, 'MM-DD-RRRR') || chr(10) || " & _
                                     "	i_err_msg ;     " & _
                     " 	END ;                           " & _
                        " 	FUNCTION  get_string(       " & _
                        " 			i_line in varchar2, " & _
                        " 			i_pos  in number    " & _
                        " 			)                   " & _
                        " 	RETURN varchar2 is          " & _
                        " 		l_str  	varchar2(128) ; " & _
                        " 		l_delim  	varchar2(1) := ',' ; " & _
                        " 		l_size 	number ;                 " & _
                        " 		l_st_pos 	number ;             " & _
                        " 		l_pos 	number ;                 " & _
                        " 	BEGIN                                " & _
                        " 		l_pos := instr(i_line, l_delim, 1, i_pos) ; " & _
                        " 		/*-- determine first char offset*/          " & _
                        " 		IF i_pos > 1 THEN " & _
                        " 			l_st_pos := instr(i_line, l_delim, 1, i_pos-1) + 1 ; " & _
                        " 			IF nvl(l_pos, 0) = 0 and l_st_pos > 1 THEN           " & _
                        " 				l_pos := LENGTH(i_line) + 1 ; " & _
                        " 			END IF ;        " & _
                        " 		ELSE                " & _
                        " 			l_st_pos := 1 ; " & _
                        " 		END IF ;            " & _
                        " 		/*-- get size*/     " & _
                        "  		l_size := l_pos - l_st_pos ; " & _
                        " 	                                 " & _
                        " 		RETURN LTRIM(RTRIM(translate(substr(i_line, l_st_pos, l_size), 'A""' || chr(10) || chr(13), 'A'))) ; " & _
                        " 	END ; " & _
                    " BEGIN       " & _
                        " /* --Get Bank acc_num because acc_number has multiple bank set up */ " & _
                        " SELECT bnk_acc_num     " & _
                            " INTO l_bnk_acc_num " & _
                        " FROM bank_accounts     " & _
                            " WHERE bnk_acc_id = :P_BNK_ACC_ID ; " & _
                        " 	/* -- Process and create records */  " & _
                        " BEGIN                                  " & _
                        " 	/* -- qms$forms_errors.push('l_file_name'||l_file_name); */  " & _
                        " SELECT ecs_pkg.get_blob_dir('DB') INTO l_file_path FROM dual ; " & _
                        " in_file  := utl_file.fopen(l_file_path, l_file_name, 'r');     " & _
                        " LOOP " & _
                        " UTL_FILE.Get_Line(in_file, l_line); " & _
                        " IF  ltrim(rtrim(l_line)) IS NOT NULL and get_string(l_line, 1) != 'Account' THEN " & _
                        " 				/*-- Parse values*/                  " & _
                        " 				l_account := get_string(l_line, 1) ; " & _
                        " 				l_chk_date   := to_date(get_string(l_line, 2), 'MM-DD-RRRR') ; " & _
                        " 				l_chk_num_str := get_string(l_line, 3) ;           " & _
                        " 				l_chk_amount := to_number(get_string(l_line, 4)) ; " & _
                        "                                                                  " & _
                        " 				IF UPPER(l_chk_num_str) LIKE 'CHECK%' THEN " & _
                        " 					l_chk_number := TO_NUMBER(SUBSTR(l_chk_num_str, INSTR(l_chk_num_str, '#', 1)+1)) ; " & _
                        " 				ELSE                               " & _
                        " 					l_chk_number := 0 ;            " & _
                        " 				END IF ;                           " & _
                        " 				IF l_account != l_bnk_acc_num THEN " & _
                        " 					:P_MESSAGE := 'Please select the correct Bank Account ' || l_account ; " & _
                        "                   :P_ERR_CHKS := get_err_line(sqlerrm) ; " & _
                        " 					ROLLBACK ; " & _
                        " 					RETURN ;   " & _
                        " 				END IF ;       " & _
                        " 				/* -- Validate record - if entire record blank, do not process */ " & _
                        " 				IF NVL(l_chk_number,0) = 0 THEN     " & _
                        " 					NULL ;                          " & _
                        " 				ELSE                                " & _
                        " 					l_chk_count :=  l_chk_count + 1;" & _
                        "					BEGIN                           " & _
                        " 						SELECT                      " & _
                        " 							pay_chk_reg_id          " & _
                        " 							, reconciliation_date   " & _
                        " 						INTO                        " & _
                        " 							l_pay_chk_reg_id        " & _
                        " 							, l_reconciliation_date " & _
                        "						FROM                        " & _
                        " 							payroll_check_register  " & _
                        " 						WHERE                       " & _
                        " 							bnk_acc_id  in ( SELECT bnk_acc_id FROM bank_accounts WHERE bnk_acc_num = l_bnk_acc_num) " & _
                        " 							AND check_number     = l_chk_number " & _
                        " 							AND check_amount     = l_chk_amount " & _
                        " 							AND void_date is null                 		/* -- Should not be voided */       " & _
                        " 							AND status = 'PRINTED' ;             	    /* -- Should be Printed status * /  " & _
                        "                       /* --qms$forms_errors.push('l_chk_reg_id'||l_chk_reg_id); */  " & _
                        " 						IF l_reconciliation_date IS NULL THEN           " & _
                        " 							UPDATE payroll_check_register               " & _
                        " 							SET RECONCILIATION_DATE = trunc(l_chk_date) " & _
                        " 							WHERE pay_chk_reg_id = l_pay_chk_reg_id ;   " & _
                        "                           /* --count No. of reconciled. */            " & _
                        " 					        l_reconciled := l_reconciled + 1;           " & _
                        " 						ELSE                                            " & _
                        " 							l_already_reconciled := l_already_reconciled + 1; " & _
                        " 						END IF;                " & _
                        "                                              " & _
                        " 					EXCEPTION WHEN OTHERS THEN " & _
                        " 						NULL;                  " & _
                        "                       /* --qms$forms_errors.push('l_reconcile_failed'||l_reconcile_failed); */" & _
                        " 						l_Error_chks       :=  l_Error_chks || l_chk_number || ', ';            " & _
                        " 						l_reconcile_failed :=  l_reconcile_failed + 1;                          " & _
                        " 					END; " & _
                        " 				END IF ; " & _
                        " 			END IF ;     " & _
                        " 		END LOOP ;       " & _
                        " 	EXCEPTION            " & _
                        " 		WHEN NO_DATA_FOUND THEN        " & _
                        " 			utl_file.fclose(in_file) ; " & _
                        " 		WHEN OTHERS THEN               " & _
                        "           :P_MESSAGE := get_err_line(sqlerrm) ; " & _
                        "           :P_ERR_CHKS := '' ; " & _
                        " 			ROLLBACK ;          " & _
                        " 			RETURN ;            " & _
                        " 	END ;                       " & _
                        " 	/*-- Save new records*/     " & _
                        " 	COMMIT ;                    " & _
                        " 	/* -- Display Status info to users */ " & _
                        " 	:P_MESSAGE := 'RECONCILED STATUS ' || chr(10) || '================= ' || chr(10) || 'RECONCILED : ' || l_reconciled || chr(10) || 'ALREADY RECONCILED :' || l_already_reconciled || chr(10) || 'FAILED : ' || l_reconcile_failed ; " & _
                        " 	:P_ERR_CHKS := 'ERRORED CHECKS:' || l_Error_chks ; " & _
                        " EXCEPTION          " & _
                        " 	WHEN OTHERS then " & _
                        " 		UTL_FILE.fclose(in_file) ; " & _
                        "       :P_MESSAGE := SQLERRM ;    " & _
                        " 		ROLLBACK ; " & _
                        " END ; "

        Try
            con.Open()
            cmd = New OracleCommand(CityQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = bank_acc_id
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = fileName
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            ErrChk = New OracleParameter("P_ERR_CHKS", OracleType.Char, 2000)
            ErrChk.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrChk)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            ErrChk.Value = ErrChk.Value.ToString().Trim()

            result = ErrMsg.Value.ToString + "|" + ErrChk.Value.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function


    '' ==================To bind rgPayChkRegister ========================================= ''
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayChkRegister(ByVal BNK_ACC_ID As String, ByVal CheckDate As String, ByVal StartChkNo As String, ByVal EndChkNo As String, ByVal ClearCheckWhereCondition As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal FilterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PayrollChkRegstr)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dsChkReg As New DataSet
        Dim daChkReg As New OracleDataAdapter
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim PayrollChkRegList As New System.Collections.Generic.List(Of PayrollChkRegstr)
        Dim l_PayrollChkRegstr As New PayrollChkRegstr
        Dim sortexpression As String = ""
        Dim whereCond As String = ""
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String = ""
        Dim fromRecNo, toRecNo As Integer

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PayrollChkRegstr.ErrMsg = "Session Expired"
            PayrollChkRegList.Add(l_PayrollChkRegstr)
            Return PayrollChkRegList
        End If

        If ClearCheckWhereCondition <> "" Then
            ClearCheckWhereCondition = ClearCheckWhereCondition + " AND "
        End If

        If whereCond = "" Then
            If BNK_ACC_ID <> "" And CheckDate <> "" And StartChkNo <> "" And EndChkNo <> "" Then
                whereCond = ClearCheckWhereCondition + " pcr.check_date = '" & CheckDate & "'" & _
                            " AND pcr.check_number BETWEEN " & StartChkNo & " AND " & EndChkNo & _
                            " AND pcr.bnk_acc_id = " & BNK_ACC_ID
            Else
                whereCond = " WHERE pcr.pay_chk_reg_id = 0 "
            End If
        Else
            whereCond = "WHERE " & whereCond
        End If

        For Each expression As GridFilterExpression In FilterExplist
            If expression.FieldName = "ChkDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = " Name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Replace(expression.FieldValue, "Name", "UPPER(Name)")
                End If
            End If


            If expression.FieldName = "RecDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "ChkNumber, PayChkRegID", sortExp)

        Try
            query = " SELECT * FROM ( " & _
                                        " SELECT " & _
                                " q.* " & _
                                        " , Count(*) OVER() ChkReconCnt" & _
                                        " , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " & _
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count     " & _
                    " FROM  ( " & _
                                    " SELECT " & _
                                            " pcr.pay_chk_reg_id                                                                                            PayChkRegID " & _
                                            " , pcr.check_date                                                                                              ChkDate     " & _
                                            " , pcr.check_number                                                                                            ChkNumber   " & _
                                            " , NVL(pcr.check_amount, 0)                                                                                    ChkAmt      " & _
                                            " , pcr.reconciliation_date                                                                                     RecDate     " & _
                                            " , NVL2(pcr.pay_chk_txn_id,(SELECT " & _
                                                                            " pd.last_name || ', ' || pd.first_name " & _
                                                                        " FROM " & _
                                                                                " payroll_check_txns pct   " & _
                                                                                " ,payroll_details pd      " & _
                                                                        " WHERE  " & _
                                                                                " pct.pay_chk_txn_id = pcr.pay_chk_txn_id " & _
                                                                                " AND pd.pay_det_id = pct.pay_det_id)     " & _
                                                                                " ,NVL2(pcr.pay_gar_txn_id,               " & _
                                                                                                            "(SELECT      " & _
                                                                                                                " pgt.payee_full_name " & _
                                                                                                            " FROM " & _
                                                                                                                " payroll_garnish_txns pgt " & _
                                                                                                            " WHERE " & _
                                                                                                                " pgt.pay_gar_txn_id = pcr.pay_gar_txn_id) " & _
                                                                                                                " ,NULL) " & _
                                                                                                            " )     Name " & _
                                        " , NVL2(pcr.pay_chk_txn_id,(SELECT " & _
                                                                        " pd.fid_ssn " & _
                                                                    " FROM " & _
                                                                        " payroll_check_txns pct  " & _
                                                                        ",payroll_details pd      " & _
                                                                    " WHERE " & _
                                                                            " pct.pay_chk_txn_id = pcr.pay_chk_txn_id " & _
                                                                            " AND pd.pay_det_id = pct.pay_det_id)     " & _
                                                                            " ,NULL " & _
                                                                    " )         SSN " & _
                                " FROM " & _
                                        " payroll_check_register pcr " & _
                                          " WHERE " & whereCond & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daChkReg.SelectCommand = cmd
            daChkReg.Fill(dsChkReg)

            For Each drChkReg As DataRow In dsChkReg.Tables(0).Rows
                l_PayrollChkRegstr = New PayrollChkRegstr
                l_PayrollChkRegstr.PayChkRegID = drChkReg("PayChkRegID").ToString
                If drChkReg("ChkDate").ToString <> "" Then
                    l_PayrollChkRegstr.ChkDate = Format(drChkReg("ChkDate"), "MM-dd-yyyy")
                End If
                l_PayrollChkRegstr.ChkNumber = drChkReg("ChkNumber").ToString
                l_PayrollChkRegstr.ChkAmt = String.Format("{0:n}", drChkReg("ChkAmt")).ToString

                If drChkReg("RecDate").ToString <> "" Then
                    l_PayrollChkRegstr.RecDate = Format(drChkReg("RecDate"), "MM-dd-yyyy")
                End If
                l_PayrollChkRegstr.ChkReconCnt = drChkReg("ChkReconCnt").ToString
                l_PayrollChkRegstr.Name = drChkReg("Name").ToString
                l_PayrollChkRegstr.SSN = drChkReg("SSN").ToString
                l_PayrollChkRegstr.ErrMsg = "SUCCESS"
                PayrollChkRegList.Add(l_PayrollChkRegstr)
            Next

        Catch ex As Exception
            l_PayrollChkRegstr = New PayrollChkRegstr
            l_PayrollChkRegstr.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PayrollChkRegList.Add(l_PayrollChkRegstr)
        Finally
            dsChkReg.Clear()
            daChkReg.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayrollChkRegList
    End Function

    Public Class PayrollChkRegstr
        Private _PayChkRegID As String
        Private _ChkDate As String
        Private _ChkNumber As String
        Private _ChkAmt As String
        Private _RecDate As String
        Private _Name As String
        Private _SSN As String
        Private _ErrMsg As String
        Private _ChkReconCnt As String
        Public Property ChkReconCnt As String
            Get
                Return Me._ChkReconCnt
            End Get
            Set(ByVal value As String)
                If Me._ChkReconCnt <> value Then
                    Me._ChkReconCnt = value
                End If
            End Set
        End Property
        Public Property PayChkRegID As String
            Get
                Return _PayChkRegID
            End Get
            Set(ByVal value As String)
                If Me._PayChkRegID <> value Then
                    Me._PayChkRegID = value
                End If
            End Set
        End Property
        Public Property ChkDate As String
            Get
                Return _ChkDate
            End Get
            Set(ByVal value As String)
                If Me._ChkDate <> value Then
                    Me._ChkDate = value
                End If
            End Set
        End Property
        Public Property ChkNumber As String
            Get
                Return _ChkNumber
            End Get
            Set(ByVal value As String)
                If Me._ChkNumber <> value Then
                    Me._ChkNumber = value
                End If
            End Set
        End Property
        Public Property ChkAmt As String
            Get
                Return _ChkAmt
            End Get
            Set(ByVal value As String)
                If Me._ChkAmt <> value Then
                    Me._ChkAmt = value
                End If
            End Set
        End Property
        Public Property RecDate As String
            Get
                Return _RecDate
            End Get
            Set(ByVal value As String)
                If Me._RecDate <> value Then
                    Me._RecDate = value
                End If
            End Set
        End Property
        Public Property Name As String
            Get
                Return _Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property SSN As String
            Get
                Return _SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function rbClearCheck_Click(ByVal BNK_ACC_ID As String, ByVal rdpStatementDate As String, ByVal StartChkNo As String, ByVal EndChkNo As String) As String
        Dim ChkQuery As String = ""
        Dim con As New OracleConnection
        Dim l_OracleConnStr As New ConnString
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim whereCond As String = ""
        Dim P_WHERE As OracleParameter
        Dim result As String = "SUCCESS"

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If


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
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = BNK_ACC_ID
            cmd.Parameters.Add("P_START_CHECK", OracleType.Number).Value = StartChkNo
            cmd.Parameters.Add("P_END_CHECK", OracleType.Number).Value = EndChkNo
            If rdpStatementDate <> "" Then
                cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpStatementDate), "MM-dd-yyyy")
            Else
                cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            P_WHERE = New OracleParameter("P_WHERE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            P_WHERE.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(P_WHERE)
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            P_WHERE.Value = P_WHERE.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                If P_WHERE.Value <> "" Then
                    whereCond = P_WHERE.Value
                    result = result + "|" + whereCond
                End If
            Else
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function


    <WebMethod(EnableSession:=True)> _
    Public Shared Function rbUnClearCheck_Click(ByVal BNK_ACC_ID As String, ByVal rdpStatementDate As String, ByVal StartChkNo As String, ByVal EndChkNo As String) As String
        Dim query As String = ""
        Dim con As New OracleConnection
        Dim l_OracleConnStr As New ConnString
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS"

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        query = " BEGIN " & _
                          " /*--Update only reconciliation date is null based on bank id and check number*/ " & _
                      " UPDATE " & _
                          "  payroll_check_register " & _
                      " SET  " & _
                          " RECONCILIATION_DATE = NULL " & _
                      " WHERE  " & _
                          " bnk_acc_id  = :P_BNK_ACC_ID " & _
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
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = BNK_ACC_ID
            cmd.Parameters.Add("P_START_CHECK", OracleType.Number).Value = StartChkNo
            cmd.Parameters.Add("P_END_CHECK", OracleType.Number).Value = EndChkNo
            If rdpStatementDate <> "" Then
                cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(rdpStatementDate), "MM-dd-yyyy")
            Else
                cmd.Parameters.Add("P_STATEMENT_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class

