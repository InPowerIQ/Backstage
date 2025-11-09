'' Purpose : To add Payroll/MasterTaxLiabilities
''      Who                   When               What  
''   ----------             -----------         -------
''  Umamaheshwari           04-06-2015          Initial
''  Saranya. A              03-23-2016          Revist with new documentation
''  M.Ushanandhini          09-13-2016          To add Stylesheet
''  Poorna.K                10-03-2016          Add Ajax Panel
''  Saranya A               25-Mar-2020         Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration
''  Suresh Kannan.R,        03-Jun-2020         To Change the report calling method from ReportsWS.
''  Nandhini Devi           

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.IO
Imports System.Configuration
Imports ReportsWS

Partial Class Payroll_MasterTaxLiabilityDataAnalysis
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim fName As String
    Dim sessid As String
  
    Dim strFilePath As String
    Dim l_FileName As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        hfUserName.Value = Session("username")

        strFilePath = Session("blob_dir")
        rcbReconcilationType.Focus()
        rbExcelFormat.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Public Sub Import_Data(ByVal p_file_name As String)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim msg As OracleParameter

        Dim l_ConnStr As New ConnString
        Try
            Dim SQuery As String = " DECLARE " & _
                                                " l_file_name             VARCHAR2(128) := ecs_pkg.get_blob_dir('DB') || '/'  || :P_FILE_NAME ; " & _
                                                " in_file                 UTL_FILE.FILE_TYPE;  " & _
                                                " l_line                  VARCHAR2(512) ;  " & _
                                                " l_Error_chks            VARCHAR2(4000) :='';  " & _
                                                " l_tax_rec               master_tax_import_data%ROWTYPE; " & _
                                                " l_user                  VARCHAR2(20) := :P_DB_USERNAME ;  " & _
                                            " FUNCTION  get_string(i_line in VARCHAR2,  i_pos  in NUMBER) RETURN VARCHAR2 is   " & _
                                                " l_str       VARCHAR2(128) ; " & _
                                                " l_delim     VARCHAR2(1) := chr(9) ; /*-- TAB Delimited*/  " & _
                                                " l_size      NUMBER ; " & _
                                                " l_st_pos    NUMBER ; " & _
                                                " l_pos       NUMBER ; " & _
                                            " BEGIN " & _
                                                " l_pos := instr(i_line, l_delim, 1, i_pos) ; " & _
                                                "/* -- determine first char offset */ " & _
                                                " If i_pos > 1 Then " & _
                                                    " l_st_pos := instr(i_line, l_delim, 1, i_pos-1) + 1 ; " & _
                                                    " If nvl(l_pos, 0) = 0 And l_st_pos > 1 Then " & _
                                                        " l_pos := length(i_line) + 1 ; " & _
                                                    " END IF ; " & _
                                                " Else " & _
                                                    " l_st_pos := 1 ; " & _
                                                " END IF ; " & _
                                                " l_size := l_pos - l_st_pos ; " & _
                                                " RETURN LTRIM(RTRIM(translate(substr(i_line, l_st_pos, l_size), 'A""'|| chr(10) || chr(13), 'A'))) ; " & _
                                            " END ; " & _
                                            "/*-- Main Begin*/ " & _
                                            " BEGIN " & _
                                            "/* -- Process and create records*/ " & _
                                                " BEGIN " & _
                                                    " in_file  := utl_file.Fopen(ecs_pkg.get_blob_dir('DB'),:P_FILE_NAME, 'r');  " & _
                                            "/*-- --Remove  imported data for the user.*/ " & _
                                                    " DELETE FROM master_tax_import_data WHERE created_by =  l_user ; " & _
                                            "/*-- --Save the record.*/ " & _
                                                    " COMMIT; " & _
                                            "/*--  Import all the data*/ " & _
                                                    " LOOP " & _
                                                        " utl_file.Get_Line(in_file, l_line);   " & _
                                            "/* --qms$forms_errors.push( ' line  '|| ltrim(rtrim(l_line)) ); */ " & _
                                            "/* -- If there is no data, exit from loop*/ " & _
                                                        " If LTrim(RTrim(l_line)) Is NULL Then " & _
                                                            " EXIT ; " & _
                                                        " END IF; " & _
                                            "/* -- qms$forms_errors.push( ' get_string(l_line, 1) '|| get_string(l_line, 1) );  */ " & _
                                            "/* -- Skip Header and Trailer Record*/ " & _
                                                        " IF  ltrim(rtrim(l_line)) IS NOT NULL AND get_string(l_line, 1) IN ('COMPANY' ,'CP_REQUESTED_BY')  OR  " & _
                                                            " ltrim(rtrim(l_line)) IS NOT NULL AND get_string(l_line, 2) IN ('Status: All') " & _
                                                            " THEN " & _
                                                                " NULL; " & _
                                                            " Else " & _
                                            "/* -- qms$forms_errors.push( ' line 1  '|| ltrim(rtrim(l_line)) ); */ " & _
                                            "/* -- Parse values*/" & _
                                                        " l_tax_rec.grp_legal_name              :=  get_string(l_line, 1) ; " & _
                                                        " l_tax_rec.grp_num                     :=  get_string(l_line, 2) ; " & _
                                                        " l_tax_rec.grp_tot_tax_amt             :=  TO_NUMBER(get_string(l_line, 3) ); " & _
                                                        " l_tax_rec.grp_tot_subject_wage_amt    :=  TO_NUMBER(get_string(l_line, 4) ); " & _
                                                        " l_tax_rec.sorting_the_data            :=  get_string(l_line, 5) ;  " & _
                                                        " l_tax_rec.category_id                 :=  TO_NUMBER(get_string(l_line, 6)) ; " & _
                                                        " l_tax_rec.payment_id                  :=  TO_NUMBER(get_string(l_line, 7) ); " & _
                                                        " l_tax_rec.account_id                  :=  TO_NUMBER(get_string(l_line, 8)) ; " & _
                                                        " l_tax_rec.entity_id                   :=  TO_NUMBER(get_string(l_line, 9)) ; " & _
                                                        " l_tax_rec.tax_code                    :=  get_string(l_line, 10) ; " & _
                                                        " l_tax_rec.tax_description             :=  get_string(l_line, 11) ; " & _
                                                        " l_tax_rec.tax_amount                  :=  TO_NUMBER(get_string(l_line, 12)) ; " & _
                                                        " l_tax_rec.subject_wages               :=  TO_NUMBER(get_string(l_line, 13)) ; " & _
                                                        " l_tax_rec.master_tax_id               :=  TO_NUMBER(get_string(l_line, 14) ); " & _
                                                        " l_tax_rec.tax_authority_id            :=  get_string(l_line, 15) ; " & _
                                                            " INSERT INTO master_tax_import_data ( " & _
                                                            " GRP_LEGAL_NAME " & _
                                                            " ,GRP_NUM " & _
                                                            " ,GRP_TOT_TAX_AMT " & _
                                                            " ,GRP_TOT_SUBJECT_WAGE_AMT " & _
                                                            " ,SORTING_THE_DATA " & _
                                                            " ,CATEGORY_ID " & _
                                                            " ,PAYMENT_ID " & _
                                                            " ,ACCOUNT_ID " & _
                                                            " ,TAX_CODE " & _
                                                            " ,TAX_DESCRIPTION " & _
                                                            " ,TAX_AMOUNT " & _
                                                            " ,SUBJECT_WAGES " & _
                                                            " ,MASTER_TAX_ID " & _
                                                            " ,TAX_AUTHORITY_ID " & _
                                                            " ,ENTITY_ID " & _
                                                     " ) VALUES ( " & _
                                                        " l_tax_rec.grp_legal_name " & _
                                                        " ,l_tax_rec.grp_num" & _
                                                        " ,l_tax_rec.grp_tot_tax_amt " & _
                                                        " ,l_tax_rec.grp_tot_subject_wage_amt " & _
                                                        " ,l_tax_rec.sorting_the_data " & _
                                                        " ,l_tax_rec.category_id " & _
                                                        " ,l_tax_rec.payment_id " & _
                                                        " ,l_tax_rec.account_id " & _
                                                        " ,l_tax_rec.tax_code " & _
                                                        " ,l_tax_rec.tax_description" & _
                                                        " ,l_tax_rec.tax_amount " & _
                                                        " ,l_tax_rec.subject_wages " & _
                                                        " ,l_tax_rec.master_tax_id " & _
                                                        " ,l_tax_rec.tax_authority_id " & _
                                                        " ,l_tax_rec.entity_id " & _
                                                    " ); " & _
                                                " END IF; " & _
                                            " END LOOP ; " & _
                                        " Exception" & _
                                            " WHEN NO_DATA_FOUND THEN " & _
                                                " utl_file.fclose(in_file) ; " & _
                                            " WHEN OTHERS THEN" & _
                                        "/*  --qms$forms_errors.push(get_err_line(sqlerrm)) ;*/ " & _
                                            ":P_MESSAGE:=SQLERRM; " & _
                                            " ROLLBACK ; " & _
                                            " RETURN ; " & _
                                            " END ;" & _
                                        "/*  -- Save new records*/ " & _
                                            " COMMIT ;" & _
                                        "/*  -- Display Status info to users*/ " & _
                                            ":P_MESSAGE:=' UPLOADED !' ; " & _
                                        " Exception" & _
                                            " WHEN OTHERS then " & _
                                                " utl_file.fclose(in_file) ; " & _
                                            " ROLLBACK ; " & _
                                            ":P_MESSAGE:=SQLERRM; " & _
                                       " END; "
            con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()

            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DB_USERNAME", OracleType.VarChar, 60).Value = Session("UserName")
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 250).Value = p_file_name
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()

            ramMasterTaxLiabilityDataAnalysis.Alert(msg.Value.Replace("""", "'"))

        Catch ex As Exception
            ramMasterTaxLiabilityDataAnalysis.Alert(msg.Value.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rauImport_FileUploaded(ByVal sender As Object, ByVal e As Telerik.Web.UI.FileUploadedEventArgs) Handles rauImport.FileUploaded
        If rauImport.UploadedFiles.Count > 0 Then
            fName = rauImport.UploadedFiles.Item(0).FileName
            Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
            For splchrindex = 0 To SplChr.Length - 1
                fName = fName.Replace(SplChr(splchrindex), "_")
            Next

            Dim uploadAttachFile As UploadedFile = rauImport.UploadedFiles.Item(0)
            l_FileName = strFilePath & fName
            uploadAttachFile.SaveAs(l_FileName, True)
        End If
        Import_Data(fName)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub btnImport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnImport.Click

    End Sub

    ''Added by Poorna.K (10-03-2016)
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    '' Added by Suresh Kannan.R & Nandhinidevi  on 03-Jun-2020 - To Change the report calling method
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunMtInvoiceAnalysisReport(ByVal trdxReportName As String, ByVal trdxFormat As String, ByVal trdxParamlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                   HttpContext.Current.Session("login_pwd"), "BS", trdxReportName, trdxParamlist, trdxFormat)
        Return OutFileName
    End Function
End Class
