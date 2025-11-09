'=====================================================================================
'' Purpose : Reports-Predecessor Wages Report
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Rajaganapathy           14-aug-2017         Initial
'' 
''  Saranya A               25-Mar-2020         Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration


Imports Telerik.Web.UI
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.IO
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data


Partial Class Payroll_PredecessorWagesReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbPayrollGroups As RadComboBox = TryCast(ucCbPayrollLegalGroups.FindControl("rcbPayrollGroups"), RadComboBox)

        rcbPayrollGroups.OnClientSelectedIndexChanged = "rcbPayrollGroups_OnSelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "rcbPayrollGroups_OnDropDownClosed"
        rcbPayrollGroups.TabIndex = "2"
        TryCast(ucCbPayrollLegalGroups.FindControl("hfAddRes"), HiddenField).Value = "Y"
        TryCast(ucCbPayrollLegalGroups.FindControl("hfTaxYear"), HiddenField).Value = "Y"
        If Not Page.IsPostBack Then
            rtbYear.Text = DateAndTime.Now.ToString("yyyy")
            rtbYear.Focus()
        End If

        rbGetReports.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

    End Sub


    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReportFileName(ByVal TaxYear As String, ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim report_filname, ErrMsg As New OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " & _
                                            " l_hdr_text 		VARCHAR2(1000) ; " & _
                                            " l_file_name	    VARCHAR2(100) 		:=  'PREDECESSOR_WAGES_REPORT_' || TO_CHAR(SYSDATE, 'MMDDYYYYHHMISS') || '.xls'; " & _
                                            " l_file_path		VARCHAR2(100) 		:= ECS_PKG.GET_BLOB_DIR('DB'); " & _
                                            " l_in_file		    UTL_FILE.FILE_TYPE; " & _
                                            " l_hdr_exists	    VARCHAR2(1)		:= 'N' ; " & _
                                            " l_dtl_text		VARCHAR2(100); " & _
                                            " l_err_point		NUMBER			:= 0 ; " & _
                                 " BEGIN  " & _
                                           " l_hdr_text := 'Group' || CHR(9) || 'Employee Name' || CHR(9) || 'SSN' || CHR(9) || 'Tax Year' || CHR(9) || 'Wages' || CHR(9) || " & _
                                           " 'EE Soc Sec Tax' || CHR(9) || 'ER Soc Sec Tax' || CHR(9) || 'EE Medicare Tax' || CHR(9) || 'EE Medicare2 Tax' ;" & _
                                           " l_err_point	 := 1 ; " & _
                                           " l_in_file := UTL_FILE.FOPEN(l_file_path, l_file_name, 'w'); " & _
                                           " l_err_point	 := 2 ; " & _
                                           " FOR rec IN (" & _
                                             " SELECT " & _
                                                      " g.grp_num" & _
                                                      " , p.first_name || ' ' || p.name	pty_name " & _
                                                      " , p.fid_ssn " & _
                                                      " , epw.tax_year " & _
                                                      " , epw.wages " & _
                                                      " , epw.ee_fica_tax " & _
                                                      " , epw.er_fica_tax " & _
                                                      " , epw.ee_medicare_tax " & _
                                                      " , epw.ee_medicare2_tax " & _
                                         " FROM " & _
                                                      " emp_predecessor_wages	epw " & _
                                                      " JOIN emp_payroll_info	epi ON (epi.emp_pay_info_id = epw.emp_pay_info_id)" & _
                                                      " JOIN group_insured		gi  ON (gi.grp_ins_id = epi.grp_ins_id) " & _
                                                      " JOIN groups		        g   ON (g.grp_id = gi.grp_id) " & _
                                                      " JOIN parties		    p   ON (p.pty_id = gi.pty_id) " & _
                                        " WHERE " & _
                                                      " epw.tax_year = :P_TAX_YEAR " & _
                                                      " AND g.grp_id = NVL(:P_GRP_ID, g.grp_id) " & _
                                        " ORDER BY " & _
                                                      " p.name,  p.first_name " & _
                                        " )LOOP " & _
                                                      " /* Write the Hdr Text */ " & _
                                                      " l_err_point	 := 3 ;" & _
                                                      " IF l_hdr_exists = 'N'  THEN " & _
                                                      " UTL_FILE.PUT_LINE(l_in_file, l_hdr_text);" & _
                                                      " l_hdr_exists := 'Y' ; " & _
                                       " END IF;" & _
                                                      " l_err_point	 := 4 ; " & _
                                                      " l_dtl_text := rec.grp_num || CHR(9) || rec.pty_name || CHR(9) || rec.fid_ssn || CHR(9) || rec.tax_year ||CHR(9) || " & _
                                                                    " rec.wages || CHR(9) || rec.ee_fica_tax || CHR(9) || rec.er_fica_tax  ||CHR(9) || " & _
                                                                    " rec.ee_medicare_tax || CHR(9) || rec.ee_medicare2_tax ; " & _
                                                      " l_err_point	 := 5 ; " & _
                                                      " UTL_FILE.PUT_LINE(l_in_file, l_dtl_text); " & _
                                       " END LOOP ; " & _
                                                     " l_err_point	 := 6 ; " & _
                                                     " UTL_FILE.FCLOSE(l_in_file) ;" & _
                                                     " :P_FILE_NAME := l_file_name ; " & _
                                                     " :P_MESSAGE := 'SUCCESS' ; " & _
                                       " EXCEPTION" & _
                                                     " WHEN OTHERS THEN " & _
                                                     " IF UTL_FILE.IS_OPEN(l_in_file) Then " & _
                                                        " UTL_FILE.FCLOSE(l_in_file) ; " & _
                                                     " END IF; " & _
                                                     " :P_FILE_NAME := NULL ; " & _
                                                     " :P_MESSAGE := 'ERROR ' || l_err_point ||  ' IN GENERATING PREDECESSOR_WAGES_REPORT - ' || SQLERRM ;" & _
                                       " END;"



            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TAX_YEAR", OracleType.Number, 4).Value = TaxYear
            If GrpID <> "" Then
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpID
            Else
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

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
                result = "ERROR|" + ErrMsg.Value.ToString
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

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
