'================================================================================================================================
' Purpose : Cash Distribution Report.

'   Who             When           What
'' --------        -------        -------
''  Karthik        26-Dec-15       Intial
'' 
''  Karthik        19-Sep-16       Revisit, Loading panel changes.
''
''  Saranya A      13-Jul-18       cash_distribution(Without treaty) report changed into telerik report 
''
''  Nandhinidevi   23-Jul-18       Added Earned_from and to date as a Parameter for CashDistributionReport Telerik Report
''
''  Anuranjana A   12-Dec-18       Rdf to Telerik Report Conversion. Changed report calling path via new web service.
''
''  Anuranjana A   21-Feb-19       Changed Destination format as xlsx instead of xls.    
''
''  Anuranjana A   19-Dec-19       Changed the parameter name P_P_FOR_EXCEL to P_FOR_EXCEL.
''
''  Jyothi V S     15-Jun-22       Added the Treaty Combobox to generate CashDistributionReport.
''
''  Uma Maheswari K 22-Jun-22      Made changes in rbGenExcel_OnClientClicking() for RptCashDistReport Excel report calling through procedure.
''
''  KKSri           06-Sep-22      Added the Broker(Agent) Name for the group
''
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class Account_CashDistReport
    Inherits System.Web.UI.Page
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbFromGroup As RadComboBox = TryCast(ucFromGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbFromGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbFromGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbFromGroup.TabIndex = 2
        Dim rcbToGroup As RadComboBox = TryCast(ucToGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbToGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbToGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbToGroup.TabIndex = 3
        Dim rcbTreaty As RadComboBox = TryCast(ucTreaties.FindControl("rcbTreaties"), RadComboBox)
        rcbTreaty.OnClientSelectedIndexChanged = "rcbTreaty_OnClientSelectedIndexChanged"
        rcbTreaty.OnClientBlur = "rcbTreaty_OnClientBlur"
        rcbTreaty.TabIndex = 9

        If Not Page.IsPostBack Then
            cbWithTreaty.Checked = True
            rcbFeeTypes.Focus()
            rbGenExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFeeTypesList(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of FeeCodes)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim FeeCodesList As New System.Collections.Generic.List(Of FeeCodes)
        Dim daFeeCodes As New OracleDataAdapter
        Dim dtFeeCodes As New DataTable
        Dim l_fee_codes As New FeeCodes

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_fee_codes = New FeeCodes
            l_fee_codes.ErrMsg = "Session Expired"
            FeeCodesList.Add(l_fee_codes)
            Return FeeCodesList
        End If

        If sortExpression = "" Then
            sortExpression = " f.fee_code "
        End If
        Try
            query = " SELECT " &
                             " f.fee_typ_id " &
                             " , f.fee_code " &
                             " , f.description " &
                    " FROM " &
                             " fee_types f " &
                    " WHERE " &
                             filterCond.ToUpper &
                    " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daFeeCodes.SelectCommand = cmd
            daFeeCodes.Fill(dtFeeCodes)
            For Each drFeeCodes As DataRow In dtFeeCodes.Rows
                l_fee_codes = New FeeCodes
                l_fee_codes.fee_typ_id = drFeeCodes("fee_typ_id").ToString
                l_fee_codes.fee_code = drFeeCodes("fee_code").ToString
                l_fee_codes.desc = drFeeCodes("description").ToString
                l_fee_codes.ErrMsg = "SUCCESS"
                FeeCodesList.Add(l_fee_codes)
            Next
        Catch ex As Exception
            l_fee_codes = New FeeCodes
            l_fee_codes.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FeeCodesList.Add(l_fee_codes)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return FeeCodesList
    End Function

    Public Class FeeCodes
        Private _fee_typ_id As String
        Private _fee_code As String
        Private _desc As String
        Private _ErrMsg As String

        Public Property fee_typ_id As String
            Get
                Return Me._fee_typ_id
            End Get
            Set(ByVal value As String)
                If Me._fee_typ_id <> value Then
                    Me._fee_typ_id = value
                End If
            End Set
        End Property

        Public Property fee_code As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property

        Public Property desc As String
            Get
                Return _desc
            End Get
            Set(ByVal value As String)
                If Me._desc <> value Then
                    Me._desc = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfReportName.Value)
    End Sub

    ''Added by Anuranjana A on 13-Dec-2018 for Report calling path via New web service 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCashDistReport(ByVal reportName As String, ByVal ParamList As String, ByVal DesType As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, ParamList, DesType)
        Return OutFileName
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal FeeCode As String, ByVal FromGroup As String, ByVal ToGroup As String,
                                                 ByVal RecFromDate As String, ByVal RecToDate As String, ByVal ErndFromDate As String,
                                                 ByVal ErndToDate As String, ByVal Treaty As String) As String
        Dim l_where As String = ""
        Dim l_try_where As String = ""
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter
        If HttpContext.Current.Session("Username") Is Nothing Then
            Return "Session Expired"
        End If
        If FeeCode <> "" Then
            l_where = " AND ft.fee_code = '" & FeeCode & "'"
        End If
        If FromGroup <> "" Then
            l_where = l_where + " AND g.grp_num >= '" & FromGroup & "'"
        End If
        If ToGroup <> "" Then
            l_where = l_where + " AND g.grp_num <= '" & ToGroup & "'"
        End If
        If RecFromDate <> "" Then
            l_where = l_where + " AND rb.rec_bch_date >= '" & RecFromDate & "'"
        End If
        If RecToDate <> "" Then
            l_where = l_where + " AND rb.rec_bch_date <= '" & RecToDate & "'"
        End If
        If ErndFromDate <> "" Then
            l_where = l_where + " AND NVL(bh_orig.bill_date, bh.bill_date) >= '" & ErndFromDate & "'"
        End If
        If ErndToDate <> "" Then
            l_where = l_where + " AND NVL(bh_orig.bill_date, bh.bill_date) <= '" & ErndToDate & "'"
        End If
        If Treaty <> "" Then
            l_try_where = " AND t.try_id = " & Treaty
        End If
        Try
            p_sql_query = " SELECT " &
                                "   try_desc                                    ""TREATY""          " &
                                " , grp_num                                     ""GROUP""           " &
                                " , rep_loc_code                                ""LOCATION""        " &
                                " , bill_type                                   ""BILL TYPE""       " &
                                " , plan_num                                    ""PLAN NUM""        " &
                                " , plan_type                                   ""PLAN TYPE""       " &
                                " , fee_code                                    ""FEE CODE""        " &
                                " , TO_CHAR(earned_date, 'MM-dd-yyyy')          ""BILL DATE""       " &
                                " , TO_CHAR(received_date, 'MM-dd-yyyy')        ""RECEIVED DATE""   " &
                                " , total_amount                                ""RECEIVED AMOUNT"" " &
                                " , ee_count * multiplier                       ""EE COUNT""        " &
                                " , REPLACE(Agent, CHR(10), '|')                ""AGENT""           " &
                            " FROM " &
                                    " ( " &
                                " SELECT     " &
                                    " t.description                                   try_desc          " &
                                    " , g.grp_num                                     grp_num           " &
                                    " , rl.rep_loc_code                               rep_loc_code      " &
                                    " , ft.fee_code                           	      fee_code          " &
                                    " , NVL(bh_orig.bill_date, bh.bill_date)  	      earned_date       " &
                                    " , rb.rec_bch_date                               received_date     " &
                                    " , SUM(ba.amount)                                total_amount      " &
                                    " , COUNT(DISTINCT bd.prt_cvg_id)			      ee_count          " &
                                    " , bt.bil_typ_code				                  bill_type         " &
                                    " , pln.pln_num					                  plan_num          " &
                                    " , pt.pln_typ_code				                  plan_type         " &
                                    " , DECODE(bt.bil_typ_code, 'CREDIT', -1, 1) 	  multiplier        " &
                                    " , telerik_rep_pkg.get_broker_name(g.grp_id, TRUNC(SYSDATE), NULL) Agent " &
                             " FROM " &
                                " receipt_batches			      rb " &
                                " JOIN receipt_hdrs               rh      ON ( rb.rec_bch_id = rh.rec_bch_id ) " &
                                " JOIN bill_applications          ba      ON ( rh.rec_hdr_id = ba.rec_hdr_id ) " &
                                " JOIN bill_details               bd      ON ( ba.bil_dtl_id = bd.bil_dtl_id ) " &
                                " JOIN plans                      pln     ON ( bd.pln_id = pln.pln_id ) " &
                                " JOIN plan_types			      pt	  ON ( pt.pln_typ_id = pln.pln_typ_id ) " &
                                " JOIN plan_funding_types         pft     ON ( pln.pln_fnd_id = pft.pln_fnd_id ) " &
                                " JOIN fee_types                  ft      ON ( bd.fee_typ_id = ft.fee_typ_id ) " &
                                " JOIN bill_hdrs                  bh      ON ( bd.bil_hdr_id = bh.bil_hdr_id ) " &
                                " JOIN bill_types			      bt	  ON ( bt.bil_typ_id = bh.bil_typ_id ) " &
                                " JOIN reporting_locations        rl      ON ( bh.rep_loc_id = rl.rep_loc_id ) " &
                                " JOIN groups                     g       ON ( rl.grp_id = g.grp_id ) " &
                                " JOIN plan_fund_allocations	pfa   	  ON (bd.pln_id = pfa.pln_id) " &
                                " JOIN treaties			        t	      ON (pfa.try_id = t.try_id)   " &
                                " LEFT JOIN bill_hdrs           bh_orig	  ON ( bh.cr_for_bil_hdr_id = bh_orig.bil_hdr_id ) " &
                             " WHERE " &
                                " bd.bil_receivable_flag = 'Y' " &
                                " AND bh.bil_sta_id IN (SELECT bil_pkg.get_bil_sta_appr_id FROM DUAL)      " &
                                " AND DECODE(pft.pln_fnd_typ_code, 'FULL-INS', DECODE(bh_orig.bill_date, NULL, DECODE(bh.bil_typ_id, bil_pkg.get_bil_typ_id('DEBIT'), bh.bil_period_start_date, bh.bill_date),bh_orig.bill_date), pln.effective_date) BETWEEN t.effective_date AND t.termination_date   " &
                                l_try_where &
                                l_where &
                            " GROUP BY " &
                                " t.description                                 " &
                                " , g.grp_num			                        " &
                                " , rl.rep_loc_code                             " &
                                " , bt.bil_typ_code                             " &
                                " , pln.pln_num			                        " &
                                " , pt.pln_typ_code		                        " &
                                " , ft.fee_code			                        " &
                                " , NVL(bh_orig.bill_date, bh.bill_date)        " &
                                " , rb.rec_bch_date	                            " &
                                " , DECODE(bt.bil_typ_code, 'CREDIT', -1, 1)    " &
                                " , telerik_rep_pkg.get_broker_name(g.grp_id, TRUNC(SYSDATE), NULL) " &
                        " UNION ALL " &
                            " SELECT      " &
                                "  NULL					                        try_desc            " &
                                " , g.grp_num				                    grp_num             " &
                                " , rl.rep_loc_code			                    rep_loc_code        " &
                                " , ft.fee_code				                    fee_code            " &
                                " , NVL(bh_orig.bill_date, bh.bill_date)	    earned_date         " &
                                " , rb.rec_bch_date			                    received_date       " &
                                " , SUM(ba.amount)			                    total_amount        " &
                                " , COUNT(DISTINCT bd.prt_cvg_id)		        ee_count            " &
                                " , bt.bil_typ_code			                    bill_type           " &
                                " , pln.pln_num			                        plan_num            " &
                                " , pt.pln_typ_code			                    plan_type           " &
                                " , DECODE(bt.bil_typ_code, 'CREDIT', -1, 1) 	multiplier          " &
                                " , telerik_rep_pkg.get_broker_name(g.grp_id, TRUNC(SYSDATE), NULL) Agent " &
                            " FROM " &
                                " receipt_batches				rb " &
                                " JOIN receipt_hdrs			    rh	ON (rb.rec_bch_id = rh.rec_bch_id) " &
                                " JOIN bill_applications		ba	ON (rh.rec_hdr_id = ba.rec_hdr_id) " &
                                " JOIN bill_details			    bd	ON (ba.bil_dtl_id = bd.bil_dtl_id) " &
                                " JOIN plans 				    pln	ON (bd.pln_id = pln.pln_id) " &
                                " JOIN plan_types				pt	ON ( pt.pln_typ_id = pln.pln_typ_id ) " &
                                " JOIN plan_funding_types 		pft	ON (pln.pln_fnd_id = pft.pln_fnd_id) " &
                                " JOIN fee_types				ft	ON (bd.fee_typ_id = ft.fee_typ_id) " &
                                " JOIN bill_hdrs				bh	ON (bd.bil_hdr_id = bh.bil_hdr_id) " &
                                " JOIN bill_types				bt	ON ( bt.bil_typ_id = bh.bil_typ_id ) " &
                                " JOIN reporting_locations		rl	ON (bh.rep_loc_id = rl.rep_loc_id) " &
                                " JOIN groups				    g	ON (rl.grp_id = g.grp_id) " &
                                " LEFT JOIN bill_hdrs		bh_orig	ON (bh.cr_for_bil_hdr_id = bh_orig.bil_hdr_id) " &
                            " WHERE " &
                                " bd.bil_receivable_flag = 'Y' " &
                                " AND bh.bil_sta_id IN (SELECT bil_pkg.get_bil_sta_appr_id FROM DUAL)      " &
                                " AND NOT EXISTS  ( SELECT 1 FROM Plan_fund_allocations WHERE pln_id = bd.pln_id and try_id is not null) " &
                                l_where &
                            " GROUP BY " &
                                "  NULL " &
                                " , g.grp_num		 " &
                                " , rl.rep_loc_code " &
                                " , bt.bil_typ_code " &
                                " , pln.pln_num	 " &
                                " , pt.pln_typ_code		 " &
                                " , ft.fee_code				 " &
                                " , NVL(bh_orig.bill_date, bh.bill_date)	 " &
                                " , rb.rec_bch_date	         " &
                                " , DECODE(bt.bil_typ_code, 'CREDIT', -1, 1)     " &
                                " , telerik_rep_pkg.get_broker_name(g.grp_id, TRUNC(SYSDATE), NULL) " &
                                " ) " &
                        " ORDER BY " &
                            " earned_date " &
                            " , grp_num " &
                            " , rep_loc_code " &
                            " , plan_num " &
                            " , plan_type " &
                            " , fee_code " &
                            " , DECODE(bill_type, 'CREDIT', 1, 0) " &
                            " , bill_type " &
                            " , received_date "

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 100).Value = "RptCashDistReport"
            cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = p_sql_query
            cmd.Parameters.Add("P_FILE_FORMAT", OracleType.VarChar, 10).Value = "XLS"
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
