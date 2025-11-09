'========================================================================
' Purpose : To PM  View Contract Provicsion
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar        03-Jun-2016    Initial 
'' 
'' Reshma.R              10-11-2016     To add Ajax Loading Panel
''
'' Naveen Kumar K        12-Nov-2018    Calling Trdx to ReportsDev WebService Call
''
'' Naveen Kumar K        17-JAN-2019    Changed Destination format as XlSX Instead of XLS
''
'' Vignesh B             17-JAN-2022    Added CallTRDXStoredProcedure function to run the excel report from procedure(Report Conversion) And removed RunViewOpenReceiptsReport
''=========================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class PM_ViewOpenReceipts
    Inherits System.Web.UI.Page
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure() As String
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If
        Try

            p_sql_query = " SELECT " &
                                    "   g.grp_num                                    Group_Num                          " &
                                    " , g.name                                       School_Name                        " &
                                    " , NVL(pi.payer_name, ic.carrier_name)          Payer                              " &
                                    " , TO_CHAR(pm_rec_bch_date,'MM-DD-RRRR')        Receipt_Date                       " &
                                    " , payment_type                                 Type                               " &
                                    " , document_num                                 Document_Number                    " &
                                    " , pr.status                                    Status                             " &
                                    " , amount                                       Receipt_Amount                     " &
                                    " , pm_inv_pkg.get_rcpt_posted_amt(pr.pm_rec_id) Posted_amount                      " &
                                    " , pm_inv_pkg.get_rcpt_open_amt(pr.pm_rec_id)   Open_Amount                        " &
                                    " , pr.accounting_memo                           Accounting_Memo                    " &
                                    " , pr.billing_memo                              Billing_Memo                       " &
                                    " , (SELECT COUNT(*) FROM attachments a JOIN attachment_types att ON ( att.att_typ_id = a.att_typ_id AND att.att_typ_code = 'VIV-RECPTS' ) WHERE pm_rec_id = pr.pm_rec_id ) EOB_Cnt      " &
                                    " , (SELECT COUNT(*) FROM attachments a JOIN attachment_types att ON ( att.att_typ_id = a.att_typ_id AND att.att_typ_code = 'VIV-CHKIMG' ) WHERE pm_rec_id = pr.pm_rec_id ) EOB_Chk_Cnt  " &
                                    " , (SELECT COUNT(*) FROM edi_eras ee WHERE ee.pm_rec_id= pr.pm_rec_id) ERA_Cnt     " &
                          " FROM " &
                                    " pm_receipts pr                                                                    " &
                                    " Join pm_receipt_batches pc ON ( pc.pm_rec_bch_id = pr.pm_rec_bch_id )             " &
                                    " LEFT Join pm_insurance_carriers pi ON ( pi.pm_ins_car_id = pr.pm_ins_car_id )     " &
                                    " LEFT Join insurance_carriers ic ON ( ic.ins_car_id = pr.ins_car_id )              " &
                                    " JOIN groups g ON ( g.grp_id = pr.grp_id )                                         " &
                          " WHERE " &
                                    " pm_inv_pkg.get_rcpt_open_amt(pr.pm_rec_id) <> 0                                   " &
                                    " AND exists ( SELECT 1 FROM attachments a WHERE a.pm_rec_id = pr.pm_rec_id )       " &
                          " ORDER BY " &
                                    " pc.pm_rec_bch_date "

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "ViewOpenReceipts"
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
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
