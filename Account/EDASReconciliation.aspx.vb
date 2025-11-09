'================================================================================================================================
' Purpose : EDAS Reconciliation Report for Account.

'   Who             When           What
'' --------        -------        -------
''  Saranya. A,    27-Nov-15       Intial
''  Karthik
''
''  Karthik        02-Sep-16       Revisit, loading panel changes.
''
''  Karthik        10-Oct-16       Fixed issue with passing parameter.
''
''  Krishnamoorthy,30-Nov-18       Changed EdasBankReconciliation report to telerik and Added a new method for calling the same.
''  Madan S
''
'' Eileen S		   22-Nov-21	   Changed EdasBankReconciliation report calling from telerik to create_delimit_file
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Account_EDASReconciliation
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not IsPostBack Then
            rdpFromDate.SelectedDate = Date.Today
            rdpToDate.SelectedDate = Date.Today
            rdpFromDate.Focus()
            rbGenerate.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~\wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
	<WebMethod(EnableSession:=True)>
	Public Shared Function runEdasReconciliationReport(ByVal p_from_date As String, ByVal p_to_date As String) As String
		Dim con As New OracleConnection
		Dim l_connStr As New ConnString
		Dim cmd As New OracleCommand
		Dim query As String = ""
		Dim retVal As String = ""
		Dim whereCondn As String = ""
		Dim l_where As String = ""
		Dim l_query_where As String = ""
		Dim destination_file_name, message As New OracleParameter

		If HttpContext.Current.Session("UserName") Is Nothing Then
			Return "ERROR|Session Expired"
		End If

		whereCondn = " AND ph.draft_date BETWEEN '" & p_from_date & "' AND '" & p_to_date & "' "
		l_where = " pcr.check_date  BETWEEN '" & p_from_date & "' AND '" & p_to_date & "' "
		l_query_where = " pt.check_date  BETWEEN '" & p_from_date & "' AND '" & p_to_date & "' "

		Try
			query = " SELECT " &
							" 'ACH_IN_DETAILS'				txn_type      " &
							" , g.grp_num							      " &
							" , g.name								      " &
							" , pig.gl_account							  " &
							" , ph.draft_date				disburse_date " &
							" , pt.client_debit_date					  " &
							" , ph.payroll_date				process_date  " &
							" , cpiv.description						  " &
							" , cpiv.amount								  " &
							" , cpiv.display_order						  " &
							" , ph.pay_hdr_id							  " &
						" FROM " &
							" payroll_txns						pt		  " &
							" Join payroll_hdrs					ph		ON	( pt.pay_txn_id = ph.pay_txn_id And ph.pay_hdr_status = 'PROCESSED' ) " &
							" Join client_payroll_invoice_view	cpiv	ON	( ph.pay_hdr_id = cpiv.pay_hdr_id ) " &
							" Join client_payroll_info			cpi		ON	( pt.client_pay_info_id = cpi.client_pay_info_id ) " &
							" Join groups						g		ON	( cpi.grp_id = g.grp_id ) " &
							" Join payroll_interface_gl			pig		ON	( cpiv.pay_int_gl_id = pig.pay_int_gl_id ) " &
						" WHERE " &
							" pt.status = 'PROCESSED' " &
							" And pt.payroll_type In ( 'SCHEDULED', 'UNSCHEDULED' ) " &
							whereCondn &
					" UNION ALL " &
						" Select  " &
							" 'CHECK'				txn_type " &
							" , g.grp_num " &
							" , g.name " &
							" ,	( " &
								" Select " &
									" gl_account				   " &
											" FROM				   " &
											" payroll_Interface_gl " &
											" WHERE				   " &
											" Description ='DUE TO PAYROLL SALARY' " &
								" )				gl_account	       " &
							" , pcr.check_date					disburse_date " &
							" , pt.client_debit_date				        " &
							" , ph.payroll_date					process_date	    " &
							" , 'CHECK # ' || pcr.check_number	description " &
							" , pcr.check_amount				amount " &
							" , '10'							display_order " &
							" , ph.pay_hdr_id " &
						" FROM " &
							" payroll_check_register    pcr " &
							" Join payroll_check_txns	pct	ON	( pcr.pay_chk_txn_id = pct.pay_chk_txn_id ) " &
							" Join payroll_hdrs			ph	ON	( pct.pay_hdr_id = ph.pay_hdr_id ) " &
							" Join payroll_txns			pt	ON	( ph.pay_txn_id = pt.pay_txn_id ) " &
							" Join client_payroll_info	cpi	ON	( pt.client_pay_info_id = cpi.client_pay_info_id ) " &
							" Join groups				g	ON	( cpi.grp_id = g.grp_id ) " &
						" WHERE " &
							l_where &
						" UNION ALL " &
						" Select " &
							" 'CHECK'	txn_type " &
							" , g.grp_num " &
							" , g.name " &
							" ,	(  " &
							" 	SELECT " &
								"	gl_account " &
												"	FROM " &
													"	payroll_Interface_gl " &
												" 	WHERE " &
													"	Description ='DUE TO PAYROLL SALARY' " &
							"	)	gl_account " &
						"	, pcr.check_date			disburse_date " &
						"   , pt.client_debit_date " &
						"	, ph.payroll_date					process_date " &
						"	, 'CHECK # ' || pcr.check_number	description " &
						"	, pcr.check_amount					amount " &
						"	, '10'								display_order " &
						"	, ph.pay_hdr_id " &
					"	FROM " &
						"	payroll_check_register      pcr  " &
						"	JOIN payroll_garnish_txns	pgt	ON	( pcr.pay_gar_txn_id = pgt.pay_gar_txn_id ) " &
						"	JOIN payroll_hdrs			ph	ON	( pgt.pay_hdr_id = ph.pay_hdr_id ) " &
						"	JOIN payroll_txns			pt	ON	( ph.pay_txn_id = pt.pay_txn_id ) " &
						"	JOIN client_payroll_info	cpi	ON	( pt.client_pay_info_id = cpi.client_pay_info_id ) " &
						"	JOIN groups					g	ON	( cpi.grp_id = g.grp_id ) " &
					"	WHERE " &
							l_where &
							" UNION ALL " &
						" SELECT " &
							" 'ACH_NET_OUT'		txn_type " &
							" , g.grp_num " &
							" , g.name " &
							" ,	( " &
								" SELECT  " &
								"	gl_account " &
													" FROM " &
														" payroll_Interface_gl " &
													" WHERE " &
														" Description ='DUE TO PAYROLL SALARY' " &
							"	)			gl_account " &
							" , pt.check_date			disburse_date " &
							" , pt.client_debit_date				  " &
							" , ph.payroll_date		process_date	  " &
							" , 'ACH NET OUT'			description   " &
							" , SUM(pat.amount)		amount            " &
							" , '10'				display_order     " &
							" , ph.pay_hdr_id                         " &
						" FROM " &
							" payroll_txns				pt   " &
							" JOIN payroll_hdrs			ph	ON	( pt.pay_txn_id = ph.pay_txn_id And ph.pay_hdr_status = 'PROCESSED' ) " &
							" JOIN client_payroll_info	cpi	ON	( pt.client_pay_info_id = cpi.client_pay_info_id ) " &
							" JOIN groups				g	ON	( cpi.grp_id = g.grp_id ) " &
							" JOIN payroll_ach_txns		pat	ON	( ph.pay_hdr_id = pat.pay_hdr_id And pat.amount > 0 ) " &
						" WHERE " &
							l_query_where &
							" AND pt.status = 'PROCESSED' " &
							" AND pt.payroll_type IN ( 'SCHEDULED', 'UNSCHEDULED' ) " &
						" GROUP BY " &
							" g.grp_num				 " &
							" , g.name				 " &
							" , pt.check_date		 " &
							" , pt.client_debit_date " &
							" , ph.payroll_date		 " &
							" , ph.pay_hdr_id		 " &
						" ORDER BY " &
							" txn_type	" &
							" , grp_num " &
							" , name	" &
							" , gl_account " &
							" , amount	"

			con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
			con.Open()
			cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", con)
			cmd.CommandType = Data.CommandType.StoredProcedure
			cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "EdasBankReconciliation"
			cmd.Parameters.Add("P_SQL_QUERY", OracleType.Clob).Value = query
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
				retVal = "ERROR|" + message.Value
			Else
				retVal = message.Value + "|" + destination_file_name.Value
			End If
		Catch ex As Exception
			retVal = "ERROR|" + ex.Message.ToString.Replace("""", "'")
		Finally
			cmd.Dispose()
			con.Close()
		End Try
		Return retVal
	End Function


	Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
