'========================================================================
' Purpose : To Print Reconciliation Action Audit
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Ramsekar.K       22-Dec-15       Initial 
''
'' Ramsekar.K       08-Sep-16       Revisit Page.   
''
'' Siva Parvathy S  10-Aug-2020     Added CallTRDXStoredProcedure function to run the excel report from Procedure(Report Conversion) and removed rcbStatus.
''======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Reconciliation_ReconciliationActionAudit
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = DirectCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnClientDropDownClosed"
        rcbGroup.TabIndex = 3

        Dim rcbCarrier As RadComboBox = DirectCast(ucReconciliationCarrier.FindControl("rcbCarrier"), RadComboBox)
        rcbCarrier.OnClientSelectedIndexChanged = "rcbCarrier_OnClientSelectedIndexChanged"
        rcbCarrier.OnClientDropDownClosed = "rcbCarrier_OnClientDropDownClosed"
        rcbCarrier.TabIndex = 4
        rdpStartDate.Focus()
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    '' Added by Siva Parvathy S on 10-Aug-2020 - To run the excel report via procedure
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal GroupId As String, ByVal CarrierPtyId As String, ByVal BillStartDate As String, ByVal BillEndDate As String, ByVal SSN As String) As String
        Dim l_whereQuery As String = ""
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        If GroupId <> "" Then
            l_whereQuery = " AND g.grp_id = " & GroupId
        End If

        If CarrierPtyId <> "" Then
            l_whereQuery = l_whereQuery + " AND brh.carrier_pty_id = " & CarrierPtyId
        End If

        If SSN <> "" Then
            l_whereQuery = l_whereQuery + " AND brd.ssn = " + "'" & SSN + "'"
        End If

        If BillStartDate <> "" Then
            l_whereQuery = l_whereQuery + " AND brh.ecs_bill_date BETWEEN " + "'" & BillStartDate + "'" + " AND " + "'" & BillEndDate + "'"
        End If

        Try
            p_sql_query = " SELECT                                                                                                                          " &
                                " q.group_name                                                  GroupName                                                   " &
                                " , q.carrier_name                                              CarrierName                                                 " &
                                " , q.emp_name                                                  Employee                                                    " &
                                " , TO_CHAR(q.ecs_bill_date, 'MM-dd-yyyy')                      EcsBillDate                                                 " &
                                " , TO_CHAR(q.carrier_bill_date, 'MM-dd-yyyy')                  CarrierBillDate                                             " &
                                " , TO_CHAR(brdn.jn_datetime, 'MM-dd-yyyy hh:mi:ss AM')         UpdatedOnTime                                               " &
                                " , brdn.jn_oracle_user                                         OracleUser                                                  " &
                                " , brdn.user_action_status                                     UserActionStatus                                            " &
                                " , brdn.ecs_coverage                                           EcsCvg                                                      " &
                                " , TO_CHAR(brdn.ecs_bill_amt, '$999,999,990.00')               EcsBillAmt                                                  " &
                                " , TO_CHAR(brdn.ecs_received_amt, '$999,999,990.00')		    EcsRecdAmt                                                  " &
                                " , TO_CHAR(brdn.carrier_payable_amt, '$999,999,990.00')        CarrPayAmt                                                  " &
                                " , brdn.user_record_action                                     UserRecordAction                                            " &
                                " , brdn.recon_comment                                          ReconComment                                                " &
                                " , brdn.action_resolver_comment                                ActionResolverComment                                       " &
                        " FROM                                                                                                                              " &
                                " (                                                                                                                         " &
                                    " SELECT	                                                                                                            " &
                                        " carr_pty.name                                                              carrier_name                           " &
                                        " , carr_pty.pty_num								                         carrier_num                            " &
                                        " , g.name || '(' || grp_num || ')' 						                 group_name                             " &
                                        " , g.grp_num									                             group_num                              " &
                                        " , brd.last_name || ', '  ||  brd.first_name || ' (' || brd.ssn || ')' 	 emp_name                               " &
                                        " , brh.ecs_bill_date                                                                                               " &
                                        " , brh.carrier_bill_date                                                                                           " &
                                        " , brd.bil_rec_dtl_id                                                                                              " &
                                    " FROM                                                                                                                  " &
                                        " groups                            g                                                                               " &
                                        " JOIN bill_reconciliation_hdrs		brh		    ON	( g.grp_id = brh.grp_id AND brh.status <> 'CANCEL')             " &
                                        " JOIN bill_reconciliation_details	brd		    ON	( brd.bil_rec_hdr_id = brh.bil_rec_hdr_id )                     " &
                                        " JOIN parties				        carr_pty	ON	( brh.carrier_pty_id = carr_pty.pty_id )                        " &
                                    " WHERE                                                                                                                 " &
                                        " brd.user_action_status <> 'NONE'                                                                                  " &
                                        l_whereQuery &
                                " ) q                                                                                                                       " &
                                " JOIN bill_reconciliation_details_jn	brdn	ON	( q.bil_rec_dtl_id = brdn.bil_rec_dtl_id )                              " &
                        " ORDER BY                                                                                                                          " &
                                " GroupName                                                                                                                 " &
                                " , CarrierName                                                                                                             " &
                                " , Employee                                                                                                                " &
                                " , EcsBillDate                                                                                                             " &
                                " , CarrierBillDate                                                                                                         " &
                                " , UpdatedOnTime                                                                                                           " &
                                " , OracleUser                                                                                                              " &
                                " , EcsBillAmt                                                                                                              "
            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "CarrierBillReconActionAudit"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 20).Value = "XLS"
            cmd.Parameters.Add("P_RPT_SOURCE", OracleType.VarChar, 20).Value = "BS"
            destination_file_name = New OracleParameter("P_DES_FILE_NAME", OracleType.Char, 200)
            destination_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(destination_file_name)
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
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
            retVal = ex.Message.ToString.Replace("""", " '")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return retVal
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    
End Class
