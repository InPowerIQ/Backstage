
'========================================================================
' Purpose : To Master tax interface in the Payroll Tax Summary
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         09-April-2015    Initial 
'' Bala                   30-Nov-2015      Default value set in Report Quarter column,Alignment issue fix,
''                                         Using function get Filename (ShowBlobDirFile),Remove unwanted codes
'' Yogesh R               11-Apr-2016      Rework
'' M.Ushanandhini         13-Sep-2016      To add Stylesheet
'' Vignesh Babu.S.S       28-Oct-2016      Modified "rbExport_Click" event to get the grid check box selected items and Added enhancement for Grid Selected Items Count,
''                                         Added Select All check box to count the Items    
'' Shabitha S             23-Feb-2017      Order by Pay_hdr_id DESC Added in get_client_lists().
''
'' Vignesh Babu.S.S       10-Apr-2017      To add Ajax Loading Panel for Reports
'' Saranya A              25-Mar-2020      Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''=======================================================================
''Grid Used
'' 1. rgPayrolls - SQLDataSources - sdsPayrollHdrs
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services



Partial Class Payroll_payroll_tax_summerry
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_report As New wsBackStage
    Dim msg As OracleParameter
    Dim report As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        hfMtExpBchID.Value = TryCast(ucExportBatch.FindControl("hfMtExPBchId"), HiddenField).Value
        get_client_lists()
        Dim rdf As RadDataForm = TryCast(ucExportBatch.FindControl("rdfReconciliationTaxSummaryRTS"), RadDataForm)
        AddHandler rdf.ItemCommand, AddressOf rdfReconciliationTaxSummaryRTS_ItemCommand

        sdsPayrollHdrs.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        '' Added By Vignesh Babu.S.S on 10-27-2016 To set the default value for label
        lblSeltItemCntValue.Text = "0"
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rbClientList_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbClientList.Click
        get_client_lists()
    End Sub

    Private Sub get_client_lists()

        Dim lQuery As String = " SELECT " & _
                                        "  ph.Pay_hdr_id         PAY_HDR_ID  " & _
                                        " ,ph.Payroll_type       PAYROLL_TYPE " & _
                                        " ,ph.Description        DESCRIPTION  " & _
                                        " ,ph.Payroll_date       PAYROLL_DATE " & _
                                        " ,ph.Port_user_id       PORT_USER_ID " & _
                                        " ,ph.Pay_start_date     PAY_START_DATE " & _
                                        " ,ph.Pay_end_date       PAY_END_DATE " & _
                                        " ,ph.exp_bch_id         Exp_BCH_ID " & _
                                        " ,ph.draft_date         DRAFT_DATE " & _
                                        " ,ph.pay_hdr_status     PAY_HDR_STATUS " & _
                                        " ,cpi.legal_name        LEGAL_NAME " & _
                        " FROM " & _
                                   " payroll_hdrs ph " & _
                                   " JOIN Payroll_txns          pt  ON( pt.pay_txn_id = ph.pay_txn_id) " & _
                                   " JOIN client_payroll_info   cpi ON ( cpi.client_pay_info_id = pt.client_pay_info_id ) "

        If hfMtExpBchID.Value = "" And cbConversionPayroll.Checked = False Then
            sdsPayrollHdrs.SelectCommand = lQuery + " WHERE  ph.pay_hdr_status =  'PROCESSED'  AND NOT EXISTS (SELECT 1 FROM master_tax_pts_txns WHERE pay_hdr_id = ph.pay_hdr_id) AND EXISTS (SELECT 1 FROM payroll_txns WHERE pay_txn_id= ph.pay_txn_id  AND payroll_type IN ( 'SCHEDULED','UNSCHEDULED'))  ORDER BY ph.Pay_hdr_id DESC "
            rbExport.Visible = True
            rbExport.Enabled = True
            rbPtsFile.Visible = False
        ElseIf hfMtExpBchID.Value = "" And cbConversionPayroll.Checked = True Then
            sdsPayrollHdrs.SelectCommand = lQuery + " WHERE ph.pay_hdr_status = 'PROCESSED' AND NOT EXISTS (SELECT 1 FROM master_tax_pts_txns WHERE pay_hdr_id = ph.pay_hdr_id)  ORDER BY ph.Pay_hdr_id DESC "
            rbExport.Visible = True
            rbExport.Enabled = True
            rbPtsFile.Visible = False
        Else
            sdsPayrollHdrs.SelectCommand = lQuery + " WHERE EXISTS (SELECT 1 FROM master_tax_pts_txns WHERE pay_hdr_id = ph.pay_hdr_id AND mt_exp_bch_id = " & hfMtExpBchID.Value & " )  ORDER BY ph.Pay_hdr_id DESC "
            rbExport.Visible = False
            rbPtsFile.Enabled = True
            rbPtsFile.Visible = True
        End If
        rgPayrolls.DataSourceID = sdsPayrollHdrs.ID

    End Sub

    '' Modified By Vignesh Babu.S.S on 04-10-2017 
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetExportFileReport(ByVal PayHdrId As String, ByVal ExpBchID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim parFileName As OracleParameter


        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If


        If ExpBchID <> "" And PayHdrId <> "" Then

            Try

                Dim ExpSelItems As String = " /* Purpose: To create export batch */ " & _
                                                " DECLARE " & _
                                                    " l_cursor		SYS_REFCURSOR ; " & _
                                                    " l_pay_hdr_id	NUMBER ; " & _
                                                  " BEGIN " & _
                                                    " OPEN l_cursor FOR " & _
                                                        " SELECT " & _
                                                            " pay_hdr_id " & _
                                                        " FROM " & _
                                                            " payroll_hdrs " & _
                                                        " WHERE " & _
                                                            " pay_hdr_id  IN ( " & PayHdrId & "  )  ; " & _
                                                    " LOOP " & _
                                                        " FETCH l_cursor INTO l_pay_hdr_id  ; " & _
                                                        " EXIT WHEN l_cursor% NOTFOUND ; " & _
                                                        " master_tax_pkg.pop_mt_pts_txns( l_pay_hdr_id " & _
                                                            " , :P_MT_EXP_BCH_ID ); " & _
                                                    " END LOOP; " & _
                                                    " /* Create Export _file */ " & _
                                                    " master_tax_pkg.create_mt_pts_file( " & _
                                                        " p_mt_exp_bch_id => :P_MT_EXP_BCH_ID " & _
                                                    " ); " & _
                                                    " SELECT " & _
                                                        " filename " & _
                                                    " INTO " & _
                                                        " :P_FILE_NAME " & _
                                                    " FROM " & _
                                                        " master_tax_export_batches " & _
                                                    " WHERE " & _
                                                        " mt_exp_bch_id = :P_MT_EXP_BCH_ID ;" & _
                                                    " CLOSE l_cursor ; " & _
                                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                                                " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        ":P_MESSAGE := 'ERROR : ' || SQLERRM ; " & _
                                                        " CLOSE l_cursor ; " & _
                                                        " ROLLBACK; " & _
                                                " END; "

                con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                con.Open()
                cmd = New OracleCommand(ExpSelItems, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_MT_EXP_BCH_ID", OracleType.Number, 10).Value = ExpBchID
                parFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 120)
                parFileName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(parFileName)
                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()

                parFileName.Value = parFileName.Value.ToString().Trim()
                msg.Value = msg.Value.ToString().Trim()

                If msg.Value <> "SUCCESS" Then
                    result = "ERROR|Create PTS Export Batch File"
                Else
                    result = "SUCCESS|" & parFileName.Value & ".PTS"
                End If
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return result
    End Function

    '' Modified By Vignesh Babu.S.S on 04-10-2017 
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPTSFileReport(ByVal MtExpBchID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim parFileName As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Dim ExpSelItems As String = " /* Purpose: To create export batch */ " & _
                                    " BEGIN " & _
                                        " /* Create Export _file */ " & _
                                        " master_tax_pkg.create_mt_pts_file( " & _
                                              " p_mt_exp_bch_id => :P_MT_EXP_BCH_ID " & _
                                        " ); " & _
                                        " SELECT " & _
                                            " filename " & _
                                        " INTO " & _
                                            " :P_FILE_NAME " & _
                                        " FROM " & _
                                            " master_tax_export_batches " & _
                                        " WHERE " & _
                                                " mt_exp_bch_id = :P_MT_EXP_BCH_ID ;" & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                                        " WHEN OTHERS THEN " & _
                                                            ":P_MESSAGE := 'ERROR : ' || SQLERRM ; " & _
                                                            " ROLLBACK ; " & _
                                                    " END; "
        'Dim ExpSelItems As String = "/* view PTS_file */  " & _
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand(ExpSelItems, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MT_EXP_BCH_ID", OracleType.Number, 10).Value = MtExpBchID
            parFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 120)
            parFileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(parFileName)
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            parFileName.Value = parFileName.Value.ToString().Trim()
            msg.Value = msg.Value.ToString().Trim()

            If msg.Value <> "SUCCESS" Then
                result = "ERROR|Print_Report"
            Else
                result = "SUCCESS|" & parFileName.Value & ".PTS"
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    Protected Sub rdfReconciliationTaxSummaryRTS_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormCommandEventArgs)
        If e.CommandName = "InitInsert" Then
            rbExport.Visible = True
            rbExport.Enabled = True
            rbPtsFile.Visible = False
            hfMtExpBchID.Value = ""
            get_client_lists()
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added By Vignesh Babu.S.S on 10-27-2016 To Get the Selected Check box Values 
    Protected Sub rgPayrolls_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPayrolls.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim cbSelect As CheckBox = TryCast(e.Item.FindControl("cbSelect"), CheckBox)
            cbSelect.Attributes.Add("onclick", String.Format("javascript: return cbSelect_onclick(this,'{0}');", e.Item.ItemIndex))
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 04-10-2017 
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

End Class
