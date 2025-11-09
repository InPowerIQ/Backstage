'==========================================================================
'' Purpose: To Create Interface records
'' Who                             When                         What
''-------                          ---------                    ----------
'' Santhi                        06-Nov-15                     Initial
''
'' Santhi                        01-Jul-16                     Revisit
''
'' Shabitha S                    07-Nov-16                     Added PM Invoice Check Box along with Name Routine
''
'' Shabitha S                    07-Dec-16                     Alert changes made for chec boxes.
''
'' Nathiya M                     19-Feb-18                     Set a focus on Raddatepicker
''
'' Abinaya B                     06-Feb-19                     To TurnOff ASO Export Option (Export ASO GL Transactions)
''
'' K. Jusmitha                   10-Apr-2020                  Cloud Migration - Changed Varchar as char with size 2000
''
'' Gowtham RK                    07-MAY-2020                    RDF to TRDX Coversion and changed Report calling path via ReportsWS webservice.
''=================================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web
Imports System.Web.Services.Protocols
Partial Class Account_CreateInterfaceRecords
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        rbExpBat.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        If Not Page.IsPostBack Then
            rdpFromdate.DateInput.Focus()
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function FUND_ALLOC_BILL(ByVal FromDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String
        Dim from_date As String

        from_date = Format(CDate(FromDate), "dd-MMM-yyyy")
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                        " l_cnt       number	:=0; " & _
                                            " BEGIN " & _
                                                    " /*  Mirror of Cursor C_FUND_ALLOC_BILL */ " & _
                                                    " select count(distinct bil_hdr_id) " & _
                                                    " into   l_cnt " & _
                                                    " from bill_hdrs hdr, " & _
                                                           " bill_status_types bst " & _
                                                    " where not exists(select 1 from bill_details det, fund_allocation_trns fat " & _
                                                                        " where det.bil_hdr_id = hdr.bil_hdr_id " & _
                                                                        " and fat.bil_dtl_id = det.bil_dtl_id) " & _
                                                    " and bill_date < :P_FORM_DATE  " & _
                                                    " and    hdr.bil_sta_id  = bst.bil_sta_id " & _
                                                    " and    bst.bill_status_code = 'APPROVED' ; " & _
                                                    " if l_cnt > 0 " & _
                                                    " then " & _
                                                        " :P_MESSAGE :='Warning: ' || l_cnt || ' Bills with pending Fund Allocations would remain unprocessed.' ; " & _
                                                    " else " & _
                                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                                    " end if; " & _
                                            " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = from_date
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = from_date
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = from_date
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BIL_HDR_EXP(ByVal FromDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                        " l_cnt       number	:=0; " & _
                                            " BEGIN " & _
                                                    " /*  Mirror of Cursor C_BIL_HDR_EXP */ " & _
                                                    " select count(distinct bil_hdr_id) " & _
                                                    " into   l_cnt " & _
                                                    " from   bill_hdrs bh, " & _
                                                            " bill_status_types bst, " & _
                                                            " reporting_locations rep_loc, " & _
                                                            " groups grp " & _
                                                    " where  1=1 /* ( ( grp.grp_id = p_grp_id and p_grp_id is not null) or (p_grp_id is null) ) */ " & _
                                                    " and    grp.grp_id     = rep_loc.grp_id " & _
                                                    " and    bh.rep_loc_id  = rep_loc.rep_loc_id " & _
                                                    " and    bh.bil_sta_id  = bst.bil_sta_id " & _
                                                    " and    bst.bill_status_code = 'APPROVED' " & _
                                                    " and    bh.exp_bch_id is null " & _
                                                    " and    bh.bill_date < :P_FORM_DATE " & _
                                                    " ; " & _
                                                    " if l_cnt > 0 " & _
                                                    " then " & _
                                                        " :P_MESSAGE :=  'Warning: ' || l_cnt || ' Bills would remain unprocessed.' ; " & _
                                                    " else " & _
                                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                                    " end if; " & _
                                            " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function REC_HDR_EXP(ByVal FromDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                        " l_cnt       number	:=0; " & _
                                            " BEGIN " & _
                                                    " select count(distinct REC_HDR_ID) " & _
                                                    " into   l_cnt " & _
                                                    " FROM   RECEIPT_HDRS REC_HDR,  " & _
                                                             " RECEIPT_BATCHES REC_BAT, " & _
                                                             " BANK_ACCOUNTS BNK_ACC, " & _
                                                             " REPORTING_LOCATIONS REP_LOC, " & _
                                                             " GROUPS GRP " & _
                                                    " WHERE  REC_HDR.REP_LOC_ID = REP_LOC.REP_LOC_ID " & _
                                                    " AND    REC_HDR.REC_BCH_ID = REC_BAT.REC_BCH_ID " & _
                                                    " AND    REC_BAT.BNK_ACC_ID = BNK_ACC.BNK_ACC_ID " & _
                                                    " AND    REP_LOC.GRP_ID     = GRP.GRP_ID " & _
                                                    " AND    1=1 /*( ( GRP.GRP_ID     = p_grp_id AND p_grp_id IS NOT NULL ) OR (p_grp_id IS NULL ) ) */ " & _
                                                    " AND    REC_HDR.EXP_BCH_ID IS NULL " & _
                                                    " and    rec_hdr.rec_bch_id in ( " & _
                                                                                   " select rec_bch_id " & _
                                                                                    " from   receipt_batches " & _
                                                                                    " where  rec_bch_date < :P_FORM_DATE  " & _
                                                                                   " ) " & _
                                                    " ; " & _
                                                    " if l_cnt > 0 " & _
                                                    " then " & _
                                                         " :P_MESSAGE :='Warning: ' || l_cnt || ' Receipts would remain unprocessed.' ; " & _
                                                    " else " & _
                                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                                    " end if; " & _
                                            " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BIL_APP_MEMO_EXP(ByVal FromDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                        " l_cnt       number	:=0; " & _
                                            " BEGIN " & _
                                                   " /*  Mirror of Cursor C_BIL_APP_MEMO_EXP */ " & _
                                                    " select count(distinct BIL_APP_ID) " & _
                                                    " into   l_cnt " & _
                                                    " FROM  BILL_APPLICATIONS   BIL_APP, " & _
                                                             " BILL_DETAILS        BIL_DTL_MEMO, " & _
                                                             " BILL_HDRS           BIL_HDR_MEMO, " & _
                                                             " BILL_DETAILS        BIL_DTL, " & _
                                                             " BILL_HDRS           BIL_HDR, " & _
                                                             " REPORTING_LOCATIONS REP_LOC, " & _
                                                             " GROUPS GRP " & _
                                                    " WHERE BIL_APP.PAID_FROM_BIL_DTL_ID = BIL_DTL_MEMO.BIL_DTL_ID " & _
                                                    " AND   BIL_DTL_MEMO.BIL_HDR_ID      = BIL_HDR_MEMO.BIL_HDR_ID " & _
                                                    " AND   BIL_APP.BIL_DTL_ID           = BIL_DTL.BIL_DTL_ID " & _
                                                    " AND   BIL_DTL.BIL_HDR_ID           = BIL_HDR.BIL_HDR_ID " & _
                                                    " AND   BIL_HDR.REP_LOC_ID           = REP_LOC.REP_LOC_ID " & _
                                                    " AND   REP_LOC.GRP_ID               = GRP.GRP_ID   " & _
                                                    " AND   1=1 /* ( ( GRP.GRP_ID               = P_GRP_ID AND P_GRP_ID IS NOT NULL ) OR ( P_GRP_ID IS NULL ) ) */ " & _
                                                    " AND   BIL_APP.EXP_BCH_ID IS NULL " & _
                                                    " and   bil_hdr_memo.bill_date < :P_FORM_DATE " & _
                                                    " ; " & _
                                                    " if l_cnt > 0 " & _
                                                    " then " & _
                                                         " :P_MESSAGE :='Warning: ' || l_cnt || ' Credit/Debit Memo Applications would remain unprocessed.' ; " & _
                                                    " else " & _
                                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                                    " end if; " & _
                                            " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BIL_APP_REC_EXP(ByVal FromDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                        " l_cnt       number	:=0; " & _
                                            " BEGIN " & _
                                                   " /*  Mirror of Cursor C_BIL_APP_REC_EXP */ " & _
                                                    " select count(distinct BIL_APP_ID) " & _
                                                    " into   l_cnt " & _
                                                    " FROM  BILL_APPLICATIONS   BIL_APP,  " & _
                                                            " RECEIPT_HDRS        REC_HDR, " & _
                                                            " BILL_DETAILS        BIL_DTL, " & _
                                                            " BILL_HDRS           BIL_HDR, " & _
                                                            " REPORTING_LOCATIONS REP_LOC, " & _
                                                            " GROUPS GRP " & _
                                                    " WHERE BIL_APP.REC_HDR_ID           = REC_HDR.REC_HDR_ID " & _
                                                    " AND   BIL_APP.BIL_DTL_ID           = BIL_DTL.BIL_DTL_ID " & _
                                                    " AND   BIL_DTL.BIL_HDR_ID           = BIL_HDR.BIL_HDR_ID " & _
                                                    " AND   BIL_HDR.REP_LOC_ID           = REP_LOC.REP_LOC_ID " & _
                                                    " AND   REP_LOC.GRP_ID               = GRP.GRP_ID   " & _
                                                    " AND   1=1 /* ( ( GRP.GRP_ID               = P_GRP_ID AND P_GRP_ID IS NOT NULL ) OR (P_GRP_ID IS NULL ) ) */ " & _
                                                    " AND   BIL_APP.EXP_BCH_ID IS NULL  " & _
                                                    " and   rec_hdr.rec_bch_id in ( " & _
                                                                                    " select rec_bch_id " & _
                                                                                    " from   receipt_batches " & _
                                                                                    " where  rec_bch_date <  :P_FORM_DATE " & _
                                                                                    " ) " & _
                                                    " ; " & _
                                                    " if l_cnt > 0 " & _
                                                    " then " & _
                                                        " :P_MESSAGE := 'Warning: ' || l_cnt || ' Receipt Applications would remain unprocessed.' ; " & _
                                                    " else " & _
                                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                                    " end if; " & _
                                            " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function AP_INV_PTY(ByVal FromDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                        " l_cnt       number	:=0; " & _
                                            " BEGIN " & _
                                                    " /*  Mirror of Cursor C_AP_INV_PTY */ " & _
                                                    " select count(distinct fa.pty_id) " & _
                                                    " into   l_cnt " & _
                                                    " from bill_applications ba,  " & _
                                                            " bill_details bd, " & _
                                                            " fund_allocation_trns fa " & _
                                                    " where bd.bil_dtl_id = ba.bil_dtl_id " & _
                                                    " and fa.bil_dtl_id = bd.bil_dtl_id " & _
                                                    " and fa.disburse_flag = 'Y' " & _
                                                    " and not exists(select 1 from ap_invoice_details " & _
                                                                    " where bil_app_id = ba.bil_app_id " & _
                                                                    " and fnd_trn_id = fa.fnd_trn_id) " & _
                                                                    " and ba.bil_app_id in ( /* Also see c_ap_inv_dtl cursor for exact same sub-query */ " & _
                                                                                            " SELECT BIL_APP.BIL_APP_ID " & _
                                                                                            " FROM  BILL_APPLICATIONS   BIL_APP, " & _
                                                                                                    " RECEIPT_HDRS        REC_HDR  " & _
                                                                                            " WHERE BIL_APP.REC_HDR_ID           = REC_HDR.REC_HDR_ID " & _
                                                                                            " and   rec_hdr.rec_bch_id in ( " & _
                                                                                                    " select rec_bch_id " & _
                                                                                                    " from   receipt_batches " & _
                                                                                                    " where  rec_bch_date < :P_FORM_DATE  " & _
                                                                                                    " ) " & _
                                                                                            " UNION " & _
                                                                                            " SELECT BIL_APP.BIL_APP_ID " & _
                                                                                            " FROM  BILL_APPLICATIONS   BIL_APP, " & _
                                                                                                    " BILL_DETAILS        BIL_DTL_MEMO, " & _
                                                                                                    " BILL_HDRS           BIL_HDR_MEMO " & _
                                                                                            " WHERE BIL_APP.PAID_FROM_BIL_DTL_ID = BIL_DTL_MEMO.BIL_DTL_ID " & _
                                                                                            " AND   BIL_DTL_MEMO.BIL_HDR_ID      = BIL_HDR_MEMO.BIL_HDR_ID " & _
                                                                                            " and   bil_hdr_memo.bill_date < :P_FORM_DATE " & _
                                                                                            " ) " & _
                                                    " ; " & _
                                                    " if l_cnt > 0 " & _
                                                    " then " & _
                                                        " :P_MESSAGE := 'Warning: ' || l_cnt || ' Payable Parties would remain unprocessed.' ; " & _
                                                    " else " & _
                                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                                    " end if; " & _
                                            " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BILL_RECON_HDRS(ByVal FromDate As String) As Array
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result(2) As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            Dim message As New OracleParameter

            Dim cmdStr As String = " DECLARE " & _
                                        " l_cnt       number	:=0; " & _
                                            " BEGIN " & _
                                                     " /* -- Bill reconciliation hdrs */ " & _
                                                    " SELECT " & _
                                                    " count(*) " & _
                                                    " INTO " & _
                                                    " l_cnt " & _
                                                    " FROM " & _
                                                        " bill_reconciliation_hdrs    brh " & _
                                                        " ,groups                     g  " & _
                                                        " , carrier_premium_payments  cpp " & _
                                                        " , interface_accounts        ia " & _
                                                        " , parties                   pty " & _
                                                    " WHERE " & _
                                                        " brh.status = 'PAID' " & _
                                                        " AND brh.exp_bch_id IS NULL " & _
                                                        " AND  brh.grp_id = g.grp_id  " & _
                                                        " AND brh.car_pay_id = cpp.car_pay_id  " & _
                                                        " AND cpp.int_acc_id = ia.int_acc_id  " & _
                                                        " AND brh.carrier_pty_id = pty.pty_id  " & _
                                               " AND brh.ecs_paid_date < :P_FORM_DATE  " & _
                                                 " ; " & _
                                                    " IF l_cnt > 0 " & _
                                                    " THEN " & _
                                                        " :P_MESSAGE :='Warning: ' || l_cnt || ' Bill Reconciliation would remain unprocessed.' ; " & _
                                                    " else " & _
                                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                                    " end if; " & _
                                            " END; "
            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            result(0) = message.Value
            result(1) = FromDate
        Catch ex As Exception
            result(0) = "ERROR|" & ex.Message.Replace("""", "'")
            result(1) = FromDate
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    'Abinaya B 06-Feb-2019 - To TurnOff the ASO Export Option  '
    '<WebMethod(EnableSession:=True)> _
    'Public Shared Function ASO_GL_TRANS(ByVal FromDate As String) As Array
    '    Dim l_connstr As New ConnString
    '    Dim con As New OracleConnection
    '    Dim cmd As New OracleCommand
    '    Dim result(2) As String

    '    con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

    '    Try
    '        con.Open()
    '        Dim message As New OracleParameter

    '        Dim cmdStr As String = " DECLARE " & _
    '                                    " l_cnt       number	:=0; " & _
    '                                        " BEGIN " & _
    '                                                 " /*  Mirror of ASO  GL transaction */ " & _
    '                                                " SELECT  " & _
    '                                                " count(*) " & _
    '                                                    " INTO " & _
    '                                                    " l_cnt " & _
    '                                                " FROM " & _
    '                                                    " aso_gl_txns " & _
    '                                                " WHERE " & _
    '                                                    " EXP_BCH_ID Is NULL " & _
    '                                                " AND gl_date < :P_FORM_DATE " & _
    '                                            " ; " & _
    '                                            " IF l_cnt > 0 " & _
    '                                            " THEN " & _
    '                                                " :P_MESSAGE :='Warning: ' || l_cnt || ' ASO GL Transaction would remain unprocessed.'; " & _
    '                                            " else " & _
    '                                                " :P_MESSAGE :='SUCCESS' ; " & _
    '                                            " end if; " & _
    '                                        " END; "
    '        cmd = New OracleCommand(cmdStr, con)
    '        cmd.CommandType = CommandType.Text
    '        cmd.Parameters.Add("P_FORM_DATE", OracleType.VarChar).Value = FromDate
    '        message = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
    '        message.Direction = Data.ParameterDirection.Output
    '        cmd.Parameters.Add(message)
    '        cmd.ExecuteNonQuery()
    '        result(0) = message.Value
    '        result(1) = FromDate
    '    Catch ex As Exception
    '        result(0) = "ERROR|" & ex.Message.Replace("""", "'")
    '        result(1) = FromDate
    '        cmd.Dispose()
    '        con.Close()
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    '    Return result
    'End Function

    Protected Sub rbExpBat_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbExpBat.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim fund_allocation As New OracleParameter
        Dim exp_bill_rec As New OracleParameter
        Dim exp_bill_app As New OracleParameter
        Dim exp_bill_recon As New OracleParameter
        Dim exp_flex_rec As New OracleParameter
        ''Dim aso_gl_txn As New OracleParameter
        Dim cobra_receipt As New OracleParameter
        Dim exp_invoice As New OracleParameter
        Dim message As New OracleParameter
        Dim result As String
        Dim from_date As String
        Dim to_date As String

        from_date = Format(rdpFromdate.SelectedDate, "dd-MMM-yyyy")
        to_date = Format(rdpToDate.SelectedDate, "dd-MMM-yyyy")

        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()

            Dim cmdStr As String = " DECLARE " &
                                    " BEGIN " &
                                        " IF :P_FUND_ALLOCATION = 'Y' THEN " &
                                            " /* -- First Fund Allocate All Approved Bills */ " &
                                            " BEGIN " &
                                                " FND_PKG.FND_ALLOC_APPR_BILLS ( :P_FROM_DATE, :P_TO_DATE, :P_SKIP_PERCENT_ERR ); " &
                                                " commit ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in FND_PKG.FND_ALLOC_APPR_BILLS: ' || sqlerrm ;" &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                            " END ; " &
                                            " :P_FUND_ALLOCATION := 'N' ; " &
                                        " END IF ; " &
                                        " IF :P_EXP_BIL_REC = 'Y' THEN " &
                                            " /* -- Export Approved & Fund Allocated Bills */ " &
                                            " BEGIN " &
                                                " ACC_PKG.BIL_HDR_EXP ( NULL, :P_FROM_DATE, :P_TO_DATE ); " &
                                                " commit ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in ACC_PKG.BIL_HDR_EXP: ' || sqlerrm ; " &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                            " END ; " &
                                            " /* -- Export Receipts */ " &
                                            " BEGIN " &
                                                " ACC_PKG.REC_HDR_EXP ( NULL, :P_FROM_DATE, :P_TO_DATE ); " &
                                                " commit ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in ACC_PKG.REC_HDR_EXP: ' || sqlerrm ; " &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                            " END ; " &
                                            " :P_EXP_BIL_REC := 'N' ; " &
                                        " END IF ; " &
                                        " IF :P_EXP_BIL_APP = 'Y' THEN " &
                                            " /* -- Export Bill Applications */ " &
                                            " BEGIN " &
                                                " /* --  2/5/2003  NOTE: Bil_App_Exp ignores FROM_DATE and always uses ecs_pkg.earliest_date */ " &
                                                " ACC_PKG.BIL_APP_EXP ( NULL, :P_FROM_DATE, :P_TO_DATE ); " &
                                                " /* --Changed on 02/25/05.Included commit and removed the commit in the procedure */ " &
                                                " COMMIT ; " &
                                                " /* -- The bill applications have been exported.  Now try to update the received amount in the bill recon details */ " &
                                                " BEGIN " &
                                                    " FOR rec IN ( " &
                                                                    " SELECT " &
                                                                            " bil_rec_hdr_id " &
                                                                    " FROM " &
                                                                            " bill_reconciliation_hdrs " &
                                                                    " WHERE " &
                                                                            " status = 'RECONCILED' " &
                                                            " ) LOOP " &
                                                                " BEGIN " &
                                                                    " /* -- The procedure has a pragma commit */ " &
                                                                    " bil_rec_pkg.upd_recd_amt_details( rec.bil_rec_hdr_id ); " &
                                                                " EXCEPTION " &
                                                           " WHEN OTHERS THEN " &
                                                           " NULL ; " &
                                                          " END ; " &
                                                 " END LOOP ; " &
                                                " END ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in ACC_PKG.BIL_APP_EXP: ' || sqlerrm ; " &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                            " END ; " &
                                            " :P_EXP_BIL_APP := 'N' ; " &
                                        " END IF ; " &
                                        " IF :P_EXP_BIL_RECON = 'Y' THEN " &
                                            " /* -- Export Bill Reconciliations */ " &
                                            " BEGIN " &
                                                " ACC_PKG.BIL_RECON_HDR_EXP ( NULL, :P_FROM_DATE, :P_TO_DATE ); " &
                                                " COMMIT ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in ACC_PKG.BIL_RECON_EXP: ' || sqlerrm ; " &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                            " END ; " &
                                            " :P_EXP_BIL_RECON := 'N' ; " &
                                        " END IF ; " &
                                        " /* --Avoid accidental selection .Maya 02/25/05 */ " &
                                        " /* IF checkbox_checked ( 'CREATE_AP_INVOICE' ) THEN */ " &
                                        " /* -- Create AP Invoices */ " &
                                        " /* if  :ap_invoice_date is null */ " &
                                        " /* then */ " &
                                        " /* qms$forms_errors.push('AP Invoice Date must be provided') ; */ " &
                                        " /* qms$forms_errors.raise_failure; */ " &
                                        " /* end if; */ " &
                                        " /* BEGIN  */ " &
                                        " /* --  2/5/2003  NOTE: Create_AP_Invoices ignores FROM_DATE and always uses ecs_pkg.earliest_date  */ " &
                                        " /* INV_PKG.CREATE_AP_INVOICES ( :FROM_DATE, :TO_DATE , :ap_invoice_date); */ " &
                                        " /* Exception */ " &
                                        " /* when others then */ " &
                                        " /* qms$forms_errors.push('Error in INV_PKG.CREATE_AP_INVOICES: ' || sqlerrm) ; */ " &
                                        " /* qms$forms_errors.raise_failure; */ " &
                                        " /* END; */ " &
                                        " /* :CREATE_AP_INVOICE := 'N' ; */ " &
                                        " /* :ap_invoice_date   := null; */ " &
                                        " /* END IF; */ " &
                                        " /* IF checkbox_checked ( 'EXPORT_AP_INVOICES' ) THEN  */ " &
                                        " /* -- Export AP Invoices */ " &
                                        " /* BEGIN */ " &
                                        " /* ACC_PKG.AP_INV_EXP ( :FROM_DATE, :TO_DATE ); */ " &
                                        " /* Exception */ " &
                                        " /* when others then */ " &
                                        " /* qms$forms_errors.push('Error in ACC_PKG.AP_INV_EXP: ' || sqlerrm) ; */ " &
                                        " /* qms$forms_errors.raise_failure; */ " &
                                        " /* END; */ " &
                                        " /* :EXPORT_AP_INVOICES := 'N'; */ " &
                                        " /* END IF; */ " &
                                        " /* -- Export the FLEX Receipts */ " &
                                        " IF :P_EXP_FLEX_REC = 'Y' THEN " &
                                            " /* -- Export Flex Receipts */ " &
                                            " BEGIN " &
                                                " acc_pkg.flex_rec_exp ( NULL, :P_FROM_DATE, :P_TO_DATE ); " &
                                                " COMMIT ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in acc_pkg.flex_rec_app: ' || sqlerrm ; " &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                            " END ; " &
                                            " :P_EXP_FLEX_REC := 'N'; " &
                                        " END IF ; " &
                                       " /* -- Export the ASO GL Transaction  */ " &
                                        " /* -- Added on 10/08/06 by Peru */ " &
                                         " /* -- Abinaya B 06-Feb-2019 - To TurnOff the ASO Export Option  */ " &
                                        "/* IF :P_ASO_GL_TXN = 'Y' THEN */ " &
                                       " /* -- Export Flex Receipts */ " &
                                       "/* BEGIN */ " &
                                      "/* aso_acc_pkg.aso_gl_txn_exp ( NULL, :P_FROM_DATE, :P_TO_DATE ); */ " &
                                      "/* COMMIT ; */ " &
                                      "/* EXCEPTION */ " &
                                     " /* WHEN OTHERS THEN */ " &
                                      "/* :P_MESSAGE := 'Error in aso_acc_pkg.aso_gl_txn_Exp: ' || sqlerrm ; */ " &
                                      "/* ROLLBACK ; */ " &
                                     "/* RETURN ; */ " &
                                      "/* END ; */ " &
                                     "/* :P_ASO_GL_TXN := 'N'; */ " &
                                     "/* END IF ; */ " &
                                        " /* -- Export the Cobra Receipt Transaction  */ " &
                                        " /* -- Added on 05/07/07 by Peru */ " &
                                        " IF :P_COBRA_RECEIPT = 'Y' THEN " &
                                            " /* -- Export Flex Receipts */ " &
                                            " BEGIN " &
                                                " /* --eod_pkg.cobra_receipt_exp (  :P_FROM_DATE, :P_TO_DATE ); */ " &
                                                " /* -- 03/01/2011 associate cobra_receipt_exp  with EOD_PKG */ " &
                                                " eod_pkg.cobra_receipt_exp (  :P_FROM_DATE, :P_TO_DATE ); " &
                                                " COMMIT ; " &
                                            " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error in eod_pkg.cobra_receipt_exp : ' || sqlerrm ; " &
                                                    " ROLLBACK ; " &
                                                    " RETURN ; " &
                                            " END ; " &
                                            " :P_COBRA_RECEIPT := 'N'; " &
                                        " END IF ; " &
                                        " IF :P_PM_INVOICE  = 'Y' THEN " &
                                        " 	/* -- Export PM Invoices */ " &
                                        " 	BEGIN " &
                                        " 		acc_inv_pkg.export_pm_invoice ; " &
                                        " 		COMMIT ; " &
                                        " 	EXCEPTION " &
                                        " 		WHEN OTHERS THEN " &
                                        " 			:P_MESSAGE := 'Error in acc_inv_pkg.export_pm_invoice - ' || SQLERRM ; " &
                                        " 			ROLLBACK ; " &
                                        " 			RETURN ; " &
                                        " 	END ; " &
                                        "  " &
                                        " 	/* -- Export PM Invoice Payments */ " &
                                        " 	BEGIN " &
                                        " 		acc_inv_pkg.export_pm_check_reg ; " &
                                        " 		COMMIT ; " &
                                        " 	EXCEPTION " &
                                        " 		WHEN OTHERS THEN " &
                                        " 			:P_MESSAGE := 'Error in acc_inv_pkg.export_pm_check_reg - ' || SQLERRM ; " &
                                        " 			ROLLBACK ; " &
                                        " 			RETURN ; " &
                                        " 	END ; " &
                                        "  " &
                                        " 	/* -- Export PM Invoice Applications */ " &
                                        " 	BEGIN " &
                                        " 		acc_inv_pkg.export_pm_inv_appl ; " &
                                        " 		COMMIT ; " &
                                        " 	EXCEPTION " &
                                        " 		WHEN OTHERS THEN " &
                                        " 			:P_MESSAGE := 'Error in acc_inv_pkg.export_pm_inv_appl - ' || SQLERRM ; " &
                                        " 			ROLLBACK ; " &
                                        " 			RETURN ; " &
                                        " 	END ; " &
                                        "  " &
                                        " 	:P_PM_INVOICE := 'N' ; " &
                                        " END IF ; " &
                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Problem in Exporting Batches. Please contact administrator. ' || sqlerrm ; " &
                                                " ROLLBACK ; " &
                                                " RETURN ; " &
                                        " END ; "

            cmd = New OracleCommand(cmdStr, con)
            cmd.CommandType = CommandType.Text
            fund_allocation = New OracleParameter("P_FUND_ALLOCATION", OracleType.Char, 2)
            fund_allocation.Direction = Data.ParameterDirection.InputOutput
            fund_allocation.Value = IIf(cbFundAlloc.Checked = True, "Y", "N")
            cmd.Parameters.Add(fund_allocation)

            exp_bill_rec = New OracleParameter("P_EXP_BIL_REC", OracleType.Char, 2)
            exp_bill_rec.Direction = Data.ParameterDirection.InputOutput
            exp_bill_rec.Value = IIf(cbBillReceipt.Checked = True, "Y", "N")
            cmd.Parameters.Add(exp_bill_rec)

            exp_bill_app = New OracleParameter("P_EXP_BIL_APP", OracleType.Char, 2)
            exp_bill_app.Direction = Data.ParameterDirection.InputOutput
            exp_bill_app.Value = IIf(cbBillApp.Checked = True, "Y", "N")
            cmd.Parameters.Add(exp_bill_app)

            exp_bill_recon = New OracleParameter("P_EXP_BIL_RECON", OracleType.Char, 2)
            exp_bill_recon.Direction = Data.ParameterDirection.InputOutput
            exp_bill_recon.Value = IIf(cbBillRecon.Checked = True, "Y", "N")
            cmd.Parameters.Add(exp_bill_recon)

            exp_flex_rec = New OracleParameter("P_EXP_FLEX_REC", OracleType.Char, 2)
            exp_flex_rec.Direction = Data.ParameterDirection.InputOutput
            exp_flex_rec.Value = IIf(cbFlexReceipts.Checked = True, "Y", "N")
            cmd.Parameters.Add(exp_flex_rec)

            'Abinaya B 06-Feb-2019 - To TurnOff the ASO Export Option  '
            'aso_gl_txn = New OracleParameter("P_ASO_GL_TXN", OracleType.VarChar, 1)
            'aso_gl_txn.Direction = Data.ParameterDirection.InputOutput
            'aso_gl_txn.Value = IIf(cbGLTrans.Checked = True, "Y", "N")
            'cmd.Parameters.Add(aso_gl_txn)

            cobra_receipt = New OracleParameter("P_COBRA_RECEIPT", OracleType.Char, 2)
            cobra_receipt.Direction = Data.ParameterDirection.InputOutput
            cobra_receipt.Value = IIf(cbCbrReceipts.Checked = True, "Y", "N")
            cmd.Parameters.Add(cobra_receipt)

            exp_invoice = New OracleParameter("P_PM_INVOICE", OracleType.Char, 2)
            exp_invoice.Direction = Data.ParameterDirection.InputOutput
            exp_invoice.Value = IIf(cbPMInvoices.Checked = True, "Y", "N")
            cmd.Parameters.Add(exp_invoice)

            cmd.Parameters.Add("P_FROM_DATE", OracleType.VarChar, 20).Value = from_date.ToString
            cmd.Parameters.Add("P_TO_DATE", OracleType.VarChar, 20).Value = to_date.ToString
            cmd.Parameters.Add("P_SKIP_PERCENT_ERR", OracleType.VarChar, 1).Value = IIf(cbSkipPercent.Checked = True, "Y", "N")
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()

            fund_allocation.Value = fund_allocation.Value.ToString().Trim()
            exp_bill_rec.Value = exp_bill_rec.Value.ToString().Trim()
            exp_bill_app.Value = exp_bill_app.Value.ToString().Trim()
            exp_bill_recon.Value = exp_bill_recon.Value.ToString().Trim()
            exp_flex_rec.Value = exp_flex_rec.Value.ToString().Trim()
            cobra_receipt.Value = cobra_receipt.Value.ToString().Trim()
            exp_invoice.Value = exp_invoice.Value.ToString().Trim()
            message.Value = message.Value.ToString().Trim()

            If message.Value <> "SUCCESS" Then
                result = message.Value
            Else
                result = "Completed..."
                If fund_allocation.Value = "Y" Then
                    cbFundAlloc.Checked = True
                Else
                    cbFundAlloc.Checked = False
                End If

                If exp_bill_rec.Value = "Y" Then
                    cbBillReceipt.Checked = True
                Else
                    cbBillReceipt.Checked = False
                End If

                If exp_bill_app.Value = "Y" Then
                    cbBillApp.Checked = True
                Else
                    cbBillApp.Checked = False
                End If

                If exp_bill_recon.Value = "Y" Then
                    cbBillRecon.Checked = True
                Else
                    cbBillRecon.Checked = False
                End If

                If exp_flex_rec.Value = "Y" Then
                    cbFlexReceipts.Checked = True
                Else
                    cbFlexReceipts.Checked = False
                End If
                'Abinaya B 06-Feb-2019 - To TurnOff the ASO Export Option  '
                'If aso_gl_txn.Value = "Y" Then
                '    cbGLTrans.Checked = True
                'Else
                '    cbGLTrans.Checked = False
                'End If

                If cobra_receipt.Value = "Y" Then
                    cbCbrReceipts.Checked = True
                Else
                    cbCbrReceipts.Checked = False
                End If

                If exp_invoice.Value = "Y" Then
                    cbPMInvoices.Checked = True
                Else
                    cbPMInvoices.Checked = False
                End If
            End If

            RadAjaxManager.GetCurrent(Me).Alert(result.ToString.Replace("""", "'"))
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    ''Added by Gowtham on 07-MAY-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCreateInterfaceRecordsReport(ByVal trdxparam As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "EcsExportErr", trdxparam, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
