'================================================================================================================================
' Purpose : To get a Payroll Audit Reports

' Who               When           What
''--------         -------        -------
''Siddharth.R      28-Aug-15       Intial
''Siddharth.R      18-Nov-15       Group DropdownClosed,set focus and RestrictEnterkey.
''Saranya. A       21-Mar-15       Revisit with new documentation
''M.Ushanandhini   13-Sep-2016     To add Stylesheet
''Vignesh Babu.S.S 03-Oct-16       To Add Ajax Loading Panel.
''Shabitha S       10-Aug-17       Added Report Generation Button  for PA/OH Municipality and school districts.
''krishnamoorthy S 14-feb-18       Added Report Generation Button  for Manual and voided checks.
''Madan S          11-Apr-18       Changed the Report format to trdx for  Manual and voided checks.
''Rathika          10-Dec-2018     Changed Report calling path via ReportsWS webservice.
''Anuranjana       24-Jul-2019     Added Report Generation Button  for stateTaxParameter report.
''Keerthana A      30-Jul-2019     Added group alert message for stateTaxParameter report.
''Saranya A        30-Mar-2020     Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''Naveen Kumar S   05-May-2020     Report calling path via ReportsWS webservice in the pages (PayAuditClientMatchYtd)
''GnanaJothi S     08-May-2020     Report calling path via ReportWS webservice for PayAuditClientLastSchPay and PayAuditIncompleteManualChecks report
''Rekha M ,        11-May-2020     Report calling path via ReportsWS webservice in the pages(PayAuditPendingVoidChecks) 
'' Kavitha S
'' Haris          13-May-2020      Report calling path via ReportsWS webservice in the pages (PayAuditCliTaxInfo)
''YogeshKumar KG   13-May-2020     RDF to TRDX Conversion - To change the report calling Method (PayAuditCliCodesWoGl)
''Saranya A        14-May-2020     Rdf to Trdx report conversion for rbDeduction(PayAuditClientDeductionCodes)
''Naveen Kumar S , 26-May-2020     Report calling path via ReportsWS webservice in the pages (PayAuditEmpStatusWithTermDate,PayAuditClientEarningCodes)
''Sruthi G  
'' Eileen S        27-May-2020    Report calling path via ReportsWS webservice in the pages(PayAuditInvolDed)
''Naveen Kumar S , 18-Jun-2020     Report calling path via ReportsWS webservice in the pages(PayAuditClientPayTimeCodes,PayAuditFutaExemptForMastertax,PayAuditEftChildSupport)
''SivaParvathy S ,
''Abishek S
''Meena B          01-July-2020    Report calling path via ReportsWS webservice in the pages (PayAuditStComp) 
''Naveen Kumar S ,  02-Jul-2020    Report calling path via ReportsWS webservice in the pages(PayAuditFutaReductionWages,PayAuditEmpWithMulGrp)
''Nivetha P 
''Ramya V          02-Jul-2020    Report calling path via ReportsWS webservice in the pages (PayAuditCliWsWoTaxId) 
''=====================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.IO
Imports System.Web
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports ReportsWS


Partial Class Payroll_PayrollAuditReports
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollLegalGroups.FindControl("rcbPayrollGroups"), RadComboBox)

        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_DropDownClosed"
        rcbPayrollGroups.TabIndex = "2"
        TryCast(ucCbPayrollLegalGroups.FindControl("hfAddRes"), HiddenField).Value = "Y"
        TryCast(ucCbPayrollLegalGroups.FindControl("hfTaxYear"), HiddenField).Value = "Y"

        If Not Page.IsPostBack Then
            rtbYear.Text = DateAndTime.Now.ToString("yyyy")
            rtbYear.Focus()
        End If


        rbStateTax.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    '' Added By Shabitha for PA?OH report Button on 09-Aug-2017
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReportFileName(ByVal TaxYear As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim report_filname, ErrMsg As New OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                                         " l_hdr_text 		VARCHAR2(1000) ; " &
                                         " l_file_name	    VARCHAR2(100) 		:= 'PAY_AUDIT_PA_OH_' || TO_CHAR(SYSDATE, 'MMDDYYYYHHMISS') || '.xls'; " &
                                         " l_file_path		VARCHAR2(100) 		:= ECS_PKG.GET_BLOB_DIR('DB'); " &
                                         " l_in_file		UTL_FILE.FILE_TYPE ; " &
                                         " l_hdr_exists	    VARCHAR2(1)		    := 'N' ; " &
                                         " l_dtl_text		VARCHAR2(4000) ; " &
                                         " l_err_point		NUMBER			    := 0 ; " &
                                  " BEGIN  " &
                                         " l_err_point	 := 1 ; " &
                                         " l_in_file := UTL_FILE.FOPEN(l_file_path, l_file_name, 'W'); " &
                                         " l_hdr_text := 'GROUP' || CHR(9) || 'NAME' || CHR(9) || 'FIRST_NAME' || CHR(9) || 'MIDDLE_INITIAL' || CHR(9) || 'SUFFIX' || CHR(9) || 'FID_SSN' || CHR(9) ||" &
                                                " 'HIRE_DATE' || CHR(9) || 'TERM_DATE' || CHR(9) || 'TAX_LOC_ID' || CHR(9) || 'MUNI_LOC_ID' || CHR(9) ||'MUNICIPALITY_NAME' || CHR(9) || " &
                                                " 'SCHOOL_LOC_ID' || CHR(9) || 'SCHOOL_DISTRICT_NAME' || CHR(9) || 'PA_PSD_CODE' || CHR(9) || 'WORKSITE_STATE' || CHR(9) || " &
                                                " 'RESIDENCE_STATE' || CHR(9) || 'HAS_ACCUMULATOR' ;" &
                                         " FOR rec IN ( " &
                                         " SELECT " &
                                            " g.grp_num " &
                                            " , pty.name " &
                                            " , pty.first_name " &
                                            " , pty.middle_initial " &
                                            " , pty.suffix " &
                                            " , pty.fid_ssn " &
                                            " , gi.hire_date " &
                                            " , gi.termination_date " &
                                            " , epi.tax_location_id " &
                                            " , epi.muni_location_id " &
                                            " , NVL2(epi.muni_location_id, epi.municipality_name, NULL )          municipality_name " &
                                            " , epi.school_location_id " &
                                            " , NVL2(epi.school_location_id, epi.school_district_name, NULL )     school_district_name " &
                                            " , epi.pa_psd_code " &
                                            " , cws.state                                                         worksite_state " &
                                            " , ( SELECT a.state FROM addresses a WHERE add_id =  portal_payroll_pkg.get_emp_curr_add_id (pty.pty_id) )                residence_state " &
                                            " , NVL(( " &
                                                        " Select DISTINCT " &
                                                                " 'Y' " &
                                                        " FROM " &
                                                                " payroll_accums              pa " &
                                                            " JOIN payroll_accum_buckets  pab ON ( pa.pay_acc_id = pab.pay_acc_id AND pab.bucket_year = :P_TAX_YEAR ) " &
                                                        " WHERE" &
                                                            " pa.emp_pay_info_id = epi.emp_pay_info_id " &
                                                            " ), 'N')                     has_accumulator  " &
                                             " , epi.emp_pay_info_id " &
                                         " FROM " &
                                            " emp_payroll_info        epi " &
                                            " JOIN group_insured      gi  ON ( epi.grp_ins_id = gi.grp_ins_id ) " &
                                            " JOIN groups             g   ON ( gi.grp_id = g.grp_id ) " &
                                            " JOIN parties            pty ON ( gi.pty_id = pty.pty_id ) " &
                                            " JOIN client_work_sites  cws ON ( epi.client_work_site_id = cws.client_work_site_id ) " &
                                         " WHERE " &
                                            " SUBSTR(epi.tax_location_id, 1, 2) IN ( '39', '42') " &
                                            " AND epi.filing_status_type = 'W2'  " &
                                            " AND NOT EXISTS " &
                                                " ( " &
                                                " SELECT " &
                                                    " 1 " &
                                                 " FROM " &
                                                    " object_class_instances      oci " &
                                                    " JOIN object_class_values    ocv ON ( oci.obj_val_id = ocv.obj_val_id ) " &
                                                    " JOIN object_classifications oc  ON ( ocv.obj_cls_id = oc.obj_cls_id AND oc.name = 'FINAL_TAX_RETURN_PROCESSING' ) " &
                                                 " WHERE " &
                                                    " oci.client_pay_info_id = epi.client_pay_info_id " &
                                                    " AND TRUNC(SYSDATE) BETWEEN oci.effective_date AND NVL(oci.termination_date, TRUNC(SYSDATE)) " &
                                                    " AND TO_DATE(ocv.obj_cls_value, 'MM/DD/RRRR') < TO_DATE('12/31/' || :P_TAX_YEAR, 'MM/DD/RRRR')) " &
                                                " ORDER BY " &
                                                    " pty.name,pty.first_name " &
                                         " )LOOP " &
                                                " /* Write the Hdr Text */ " &
                                                " l_err_point	 := 3 ; " &
                                                " IF l_hdr_exists = 'N'  THEN " &
                                                    " UTL_FILE.PUT_LINE(l_in_file, l_hdr_text); " &
                                                    " l_hdr_exists := 'Y' ; " &
                                                " END IF; " &
                                                " l_err_point	 := 4 ; " &
                                                " l_dtl_text := rec.grp_num || CHR(9) || rec.name || CHR(9) || rec.first_name || CHR(9) || rec.middle_initial || CHR(9) || rec.suffix || CHR(9) || " &
                                                            " rec.fid_ssn || CHR(9) || rec.hire_date || CHR(9) || rec.termination_date || CHR(9) || rec.tax_location_id || CHR(9) || " &
                                                            " rec.muni_location_id || CHR(9) || rec.municipality_name || CHR(9) || rec.school_location_id || CHR(9) || " &
                                                            " rec.school_district_name || CHR(9) || rec.pa_psd_code || CHR(9) || rec.worksite_state || CHR(9) || rec.residence_state || CHR(9) || rec.has_accumulator ; " &
                                                " l_err_point	 := 5 ; " &
                                                " UTL_FILE.PUT_LINE(l_in_file, l_dtl_text); " &
                                         " END LOOP ;" &
                                         " l_err_point	 := 6 ; " &
                                         " UTL_FILE.FCLOSE(l_in_file) ; " &
                                         " :P_FILE_NAME := l_file_name ; " &
                                         " :P_MESSAGE := 'SUCCESS' ; " &
                                " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'ERROR ' || l_err_point ||  ' IN GENERATING PAY AUDIT PA/OH REPORT - ' || SQLERRM ; " &
                                            " UTL_FILE.FCLOSE(l_in_file) ; " &
                                " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TAX_YEAR", OracleType.Number, 4).Value = TaxYear
            report_filname = New OracleParameter("P_FILE_NAME", OracleType.Char, 400)
            report_filname.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(report_filname)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            report_filname.Value = report_filname.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = result + "|" + report_filname.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Naveen Kumar S on 05-May-2020. 
    ''called PayAuditClientLastSchPay and PayAuditIncompleteManualChecks report in below method by GnanaJothi S on 05-May-2020
    ''called PayAuditPendingVoidChecks report in below method by Rekha M, Kavitha S on 11-May-2020
    ''called PayAuditCliTaxInfo report in below method by Haris on 13-May-2020
    ''called PayAuditCliCodesWoGl report in below method by YogeshKumar KG on 13-May-2020
    ''called PayAuditInvolDed report in below method by Eileen S on 27-May-2020
    ''called PayAuditStComp report in below method by Meena B on 01-July-2020

    <WebMethod(EnableSession:=True)>
    Public Shared Function PayrollAuditReport(ByVal reportname As String, ByVal paramList As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramList, destformat)
        Return OutFileName
    End Function
End Class
