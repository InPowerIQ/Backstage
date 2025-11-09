' ========================================================================
' Purpose : Reconciliation CarrierExceptionReport
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       09-Dec-15    Initial 

'' Vijaya Vaishnavi.J.M 08-Sep-16    To add Ajax Loading Panel
''   
'' Kowsalya c          02-Mar-20     Rdf to Trdx conversion
''
''Govindaraj M,        11-Jul-2024   delimit_file creation in all group 
''TheepanRaj 
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.IO
Imports System.Web
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Reconciliation_CarrierExceptionReport
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rcbGroup As RadComboBox = TryCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.Focus()
        rcbGroup.TabIndex = "1"
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    'Commented by Vijaya Vaishnavi.J.M
    'Private Sub print_report(ByVal excel_flag As String)
    '    Dim group_id As String = hfCarGroupId.Value
    '    Dim p_threshold_amt As String = ""
    '    Dim p_threshold_percentage As String = ""
    '    Dim reportformat As String = ""

    '    If excel_flag = "N" Then
    '        reportformat = "PDF"
    '    Else
    '        reportformat = "DELIMITEDDATA+DELIMITED_HDR=NO"
    '    End If
    '    Dim reportname As String = "carrier_exception_summary"
    '    Dim paramlist As String = "+P_GRP_ID=" + group_id + "+P_CALLING_TYPE=SCREEN+P_threshold_amt=" + p_threshold_amt + "+P_threshold_percentage=" + p_threshold_percentage + "+P_Excel_flag=" + excel_flag
    '    report.RunReport(reportname, reportformat, paramlist)
    'End Sub

    'Protected Sub rbprintpdf_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbprintpdf.Click
    '    print_report("N")
    'End Sub

    'Protected Sub rbprintexcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbprintexcel.Click
    '    print_report("Y")
    'End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rbprintexcel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftkey))"))
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ' Added by Kowsalya c on  02-Mar-2019 for Rdf to Trdx conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function CarrierExceptionSummary(ByVal format As String, ByVal param As String) As String
        Dim OutFileName As String = ""
        If param.Split("+")(1) = "P_GRP_ID=" Then
            OutFileName = DownloadReport(param, format)
        Else
            Dim ReportsWSObj As New ReportsWS.wsTelerikReport
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CarrierExceptionSummary", param, format)
        End If

        Return OutFileName
    End Function

    Private Shared Function DownloadReport(ByVal param As String, ByVal format As String) As String
        Dim l_where As String = ""
        Dim l_try_where As String = ""
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter


        If param <> "" Then
            l_where = " "
        End If

        Try
            p_sql_query = "SELECT /*+ RULE */ " &
                                        " v.Grp_name														""Group""			 " &
                                        " , v.Carr_name														""Carrier ""         " &
                                        " , v.billed   														""Billed    ""         " &
                                        " , v.Received 														""Received   ""         " &
                                        " , v.Paid															""Paid        ""         " &
                                        " , v.under_Paid													""Less Paid""         " &
                                        " , v.Over_Paid 													""Over Paid ""         " &
                                        " , TO_CHAR( v.Variance, '999G999G999D99') 							""Var %      ""         " &
                                        " ,(  " &
                                        "	SELECT /*+ RULE */ TO_CHAR(MAX(cpp. termination_date), 'mm-dd-yyyy')		" &
                                        "	FROM                                                            " &
                                        "		carrier_premium_payments cpp                                " &
                                        "	WHERE                                                           " &
                                        "		cpp.carrier_pty_id  = v.Carrier_pty_id                      " &
                                        "		AND cpp.grp_id = v.grp_id                                   " &
                                        "		AND NVL( cpp.termination_date, TRUNC(SYSDATE))  = (         " &
                                        "			SELECT                                                  " &
                                        "				MAX(NVL(cpp1.termination_date, TRUNC(SYSDATE)))     " &
                                        "			FROM                                                    " &
                                        "				carrier_premium_payments cpp1                       " &
                                        "			WHERE                                                   " &
                                        "				cpp1.carrier_pty_id  =  v.Carrier_pty_id            " &
                                        "				AND cpp1.grp_id = v.grp_id                          " &
                                        "			)                                                       " &
                                        "		AND ROWNUM < 2                                              " &
                                        " )	"" Termination Date ""                                  " &
                                        ", (                                                                " &
                                        "	SELECT	/*+ RULE */ cpp.audit_completed_flag                                " &
                                        "	FROM                                                            " &
                                        "		carrier_premium_payments cpp                                " &
                                        "	WHERE                                                           " &
                                        "		cpp.carrier_pty_id  =  v.Carrier_pty_id                     " &
                                        "		AND cpp.grp_id = v.grp_id                                   " &
                                        "		AND NVL (cpp.termination_date, TRUNC(SYSDATE)) = (          " &
                                        "			SELECT                                                  " &
                                        "				MAX(NVL(cpp1.termination_date, TRUNC(SYSDATE)))     " &
                                        "			FROM                                                    " &
                                        "				carrier_premium_payments cpp1                       " &
                                        "			WHERE                                                   " &
                                        "				cpp1.carrier_pty_id = v. Carrier_pty_id             " &
                                        "				AND cpp1.grp_id = v.grp_id                          " &
                                        "			)                                                       " &
                                        "		AND ROWNUM < 2                                              " &
                                        " )	"" Verified	""                                      " &
                                        " FROM                                                              " &
                                        " carrier_payment_summ_view v                                       " &
                                        " WHERE	                                                            " &
                                        " 'SCREEN' = 'SCREEN'                                               " &
                                        " AND 0 = 0                                                         " &
                                        " And 0 = 0                                                         " &
                                        l_where &
                                        " ORDER BY                                                          " &
                                        " 7  DESC		                                            " &
                                        " , 6 DESC	                                                "

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 100).Value = "CarrierExceptionSummary"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 10).Value = "XLS"
            'cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 10).Value = "PDF"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 5).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            destination_file_name.Value = destination_file_name.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            Else
                retVal = message.Value + "|" + destination_file_name.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function
End Class
