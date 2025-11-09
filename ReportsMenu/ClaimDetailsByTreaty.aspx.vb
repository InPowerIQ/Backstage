'================================================================================================================================
' Purpose : To Print Claim Details By Treaty Report.
''  User Controls used:
'' ======================================
''  ucGroupForGrid.ascx
'' ======================================
''   Who              When           What
'' --------         -------        -------
''  RamSekar.K      08-Jul-16       Initial
''
''  Poorna.K        22-Sep-16       To add Ajax Panel
''
''  Saranya R       09-Feb-17       Give ** Indication for DropDown and give note message.
''
''  PRIYANKA C.S.   31-Aug-17       Added Procedure Code ComboBox.
'' 
''  Priyanka A      31-Dec-2019     Rdf to Trdx Conversion and TrdxReport calling via New Webservice call. 	
''
''  Uma Maheswari K 24-Jul-2023     Added rbExcel button for ClmDetByTreaty Excel report using CallTRDXStoredProcedure().
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_ClaimDetailsByTreaty
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsPlanType.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsClaimType.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPOS.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAccrLevel.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))


        rdpPaidDateFrom.Focus()
        Dim rcbGroupFrom As RadComboBox = TryCast(ucGroupForGridFrom.FindControl("rcbGroup"), RadComboBox)
        rcbGroupFrom.OnClientSelectedIndexChanged = "rcbGroupFrom_OnClientSelectedIndexChanged"
        rcbGroupFrom.OnClientDropDownClosed = "rcbGroupFrom_DropDownClosed"
        rcbGroupFrom.TabIndex = 4

        Dim rcbGroupTo As RadComboBox = TryCast(ucGroupForGridTo.FindControl("rcbGroup"), RadComboBox)
        rcbGroupTo.OnClientSelectedIndexChanged = "rcbGroupTo_OnClientSelectedIndexChanged"
        rcbGroupTo.OnClientDropDownClosed = "rcbGroupTo_DropDownClosed"
        rcbGroupTo.TabIndex = 5

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added By Priyanka A On 12-31-2019 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimDetailsByTreaty(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClmDetByTreaty", paramlist, "PDF")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTreaties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" ( description LIKE '{0}' OR effective_date LIKE '{0}' OR termination_date LIKE '{0}' ) ", match)

            Query = " SELECT " &
                            " 	try_id " &
                            " 	, description " &
                            " 	, TO_CHAR(effective_date, 'MM-dd-RRRR') effDate " &
                            " 	, To_CHAR(termination_date, 'MM-dd-RRRR') termDate " &
                            " FROM " &
                            " 	treaties " &
                            " WHERE " &
                                whereCond &
                            " ORDER BY " &
                            " 	description "

            Dim conTreaty As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdTreaty As New OracleCommand(Query, conTreaty)
            Dim daTreaty As New OracleDataAdapter(cmdTreaty)
            Dim dtTreaty As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conTreaty.Open()
                daTreaty.Fill(dtTreaty)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtTreaty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("description").ToString()
                    itemData.Value = dtRow("try_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("effDate") = dtRow("effDate").ToString()
                    itemData.Attributes("termDate") = dtRow("termDate").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtTreaty.Dispose()
                daTreaty.Dispose()
                cmdTreaty.Dispose()
                conTreaty.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetNetwork(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" ( pty_num LIKE '{0}' OR name LIKE '{0}' ) ", match)

            Query = " SELECT " &
                            " 	pty_id " &
                            " 	, pty_num " &
                            " 	, name " &
                            " FROM " &
                            "   	network_view " &
                            " WHERE " &
                                whereCond &
                            " ORDER BY " &
                            "  	pty_num "

            Dim conNetwrk As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdNetwrk As New OracleCommand(Query, conNetwrk)
            Dim daNetwrk As New OracleDataAdapter(cmdNetwrk)
            Dim dtNetwrk As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conNetwrk.Open()
                daNetwrk.Fill(dtNetwrk)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtNetwrk.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("pty_num") = dtRow("pty_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtNetwrk.Dispose()
                daNetwrk.Dispose()
                cmdNetwrk.Dispose()
                conNetwrk.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEmpSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" AND ( fid_ssn LIKE '{0}' OR birth_date LIKE '{0}' OR gender LIKE '{0}' ) ", match)

            Query = " SELECT " &
                            " 	pty_id " &
                            " 	, fid_ssn " &
                            " 	, TO_CHAR(birth_date, 'MM-dd-RRRR') DOB " &
                            " 	, gender " &
                            "   , SUBSTR(pty_pkg.get_pty_name(pty_id), 1, 30) ptyName " &
                            " FROM " &
                            " 	parties " &
                            " WHERE " &
                            " 	EXISTS(SELECT 1 FROM group_insured WHERE pty_id = parties.pty_id) " &
                                whereCond &
                            " ORDER BY " &
                            " 	fid_ssn " &
                            " 	, birth_date "

            Dim conSSN As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdSSN As New OracleCommand(Query, conSSN)
            Dim daSSN As New OracleDataAdapter(cmdSSN)
            Dim dtSSN As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conSSN.Open()
                daSSN.Fill(dtSSN)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtSSN.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("DOB") = dtRow("DOB").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
                    itemData.Attributes("ptyName") = dtRow("ptyName").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtSSN.Dispose()
                daSSN.Dispose()
                cmdSSN.Dispose()
                conSSN.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBenefitCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" ( ben_code LIKE '{0}' OR description LIKE '{0}' ) ", match)

            Query = " SELECT " &
                            " 	ben_id " &
                            " 	, ben_code " &
                            " 	, description " &
                            " FROM " &
                            " 	benefit_codes " &
                            " WHERE " &
                                whereCond &
                            " ORDER BY " &
                            " 	ben_code "

            Dim conBenft As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdBenft As New OracleCommand(Query, conBenft)
            Dim daBenft As New OracleDataAdapter(cmdBenft)
            Dim dtBenft As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conBenft.Open()
                daBenft.Fill(dtBenft)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenft.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ben_code").ToString()
                    itemData.Value = dtRow("ben_id").ToString()
                    itemData.Attributes("ben_code") = dtRow("ben_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenft.Dispose()
                daBenft.Dispose()
                cmdBenft.Dispose()
                conBenft.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetInelCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" ( ine_code LIKE '{0}' OR ine_comment LIKE '{0}' ) ", match)

            Query = " SELECT " &
                            " 	ine_id " &
                            " 	, ine_code " &
                            " 	, ine_comment " &
                            " FROM " &
                            " 	ineligible_codes " &
                            " WHERE " &
                                whereCond &
                            " ORDER BY " &
                            " 	ine_code "

            Dim conBenft As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdBenft As New OracleCommand(Query, conBenft)
            Dim daBenft As New OracleDataAdapter(cmdBenft)
            Dim dtBenft As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conBenft.Open()
                daBenft.Fill(dtBenft)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenft.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ine_code").ToString()
                    itemData.Value = dtRow("ine_id").ToString()
                    itemData.Attributes("ine_code") = dtRow("ine_code").ToString()
                    itemData.Attributes("ine_comment") = dtRow("ine_comment").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenft.Dispose()
                daBenft.Dispose()
                cmdBenft.Dispose()
                conBenft.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProvTIN(ByVal provTIN As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim count As String

        Try
            Dim query As String = " SELECT " &
                                            " 	count(*) " &
                                            " FROM  " &
                                            " 	parties pty " &
                                            " WHERE  " &
                                            " 	fid_ssn = '" & provTIN & "'" &
                                            " 	AND EXISTS( " &
                                            " 			SELECT  " &
                                            " 				1  " &
                                            " 			FROM  " &
                                            " 				party_usages pu, party_types pt " &
                                            " 			WHERE  " &
                                            " 				pu.pty_id = pty.pty_id " &
                                            "                          	AND pt.pty_typ_id = pu.pty_typ_id " &
                                            "                            	AND pt.pty_typ_code = 'PRO') "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            count = cmd.ExecuteScalar

            If count = 0 Then
                Result = "The Provider TIN is invalid.  Please try again"
            End If

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPrcCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        If context("matchStr").ToString <> "" Then
            matchStr = " prc_code LIKE '" + context("matchStr").ToString.ToUpper & "%'"
            query = " SELECT " &
                                " prc_id " &
                                " , prc_code " &
                                " , description prc_desc " &
                    " FROM " &
                                " procedure_codes " &
                    " WHERE " &
                            " 1=1 AND " & matchStr

            Dim con As New OracleConnection
            Dim l_connStr As New ConnString
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daCPT As New OracleDataAdapter(cmd)
            Dim dtCPT As New DataTable()

            Try
                con.Open()
                daCPT.Fill(dtCPT)

                For Each dtRow As DataRow In dtCPT.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("prc_code").ToString()
                    itemData.Value = dtRow("prc_id").ToString()
                    itemData.Attributes("prc_desc") = dtRow("prc_desc").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtCPT.Dispose()
                daCPT.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal incurdatefrom As String, ByVal incurdateto As String, ByVal fortreaty As String,
                                                 ByVal fromgrpid As String, ByVal togrpid As String, ByVal paiddatefrom As String,
                                                 ByVal paiddateto As String, ByVal providertin As String, ByVal providerstate As String,
                                                 ByVal providerzip As String, ByVal empssn As String, ByVal plantype As String,
                                                 ByVal claimtype As String, ByVal benefit As String, ByVal inelcode As String,
                                                 ByVal pos As String, ByVal dxcoderange As String, ByVal accruallevel As String, ByVal procedurecode As String) As String
        Dim l_where As String = ""
        Dim Con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter

        If HttpContext.Current.Session("Username") Is Nothing Then
            Return "Session Expired"
        End If

        If paiddatefrom <> "" And paiddateto <> "" Then
            l_where = " AND( " &
                        " ( " &
                            " crpd.chk_date BETWEEN '" & paiddatefrom & "' AND '" & paiddateto & "'" &
                            " AND crpd.txn_factor = 1" &
                        " ) " &
                            " OR " &
                            " ( " &
                            " crpd.chk_void_date BETWEEN '" & paiddatefrom & "' AND '" & paiddateto & "'" &
                            " AND crpd.txn_factor = -1" &
                            " ) " &
                      " ) "
        End If

        If fromgrpid <> "" And togrpid <> "" Then
            l_where = l_where + " AND grp.grp_num BETWEEN rct_pkg.get_grp_num('" & fromgrpid & "') AND rct_pkg.get_grp_num('" & togrpid & "')"
        End If

        If incurdatefrom <> "" And incurdateto <> "" Then
            l_where = l_where + " AND cd.dos_from BETWEEN '" & incurdatefrom & "' AND '" & incurdateto & "'"
        End If

        If empssn <> "" Then
            l_where = l_where + " AND net.pty_id = '" & empssn & "'"
        End If

        If providertin <> "" Then
            l_where = l_where + " AND prov.fid_ssn = '" & providertin & "'"
        End If

        If providerstate <> "" Then
            l_where = l_where + " AND prov_adr.state = '" & providerstate & "'"
        End If

        If providerzip <> "" Then
            l_where = l_where + " AND SUBSTR(prov_adr.zip, 1, 5) = '" & providerzip & "'"
        End If

        If empssn <> "" Then
            l_where = l_where + " AND emp.pty_id = '" & empssn & "'"
        End If

        If plantype <> "" Then
            l_where = l_where + " AND pln.pln_typ_id = '" & plantype & "'"
        End If

        If claimtype <> "" Then
            l_where = l_where + " AND ch.frm_typ_id = '" & claimtype & "'"
        End If

        If benefit <> "" Then
            l_where = l_where + " AND cd.ben_id = '" & benefit & "'"
        End If

        If procedurecode <> "" Then
            l_where = l_where + " AND cd.prc_id = '" & procedurecode & "'"
        End If

        If inelcode <> "" Then
            l_where = l_where + " AND NVL(ch.ine_id, cd.ine_id) = '" & inelcode & "'"
        End If

        If pos <> "" Then
            l_where = l_where + " AND cd.pos_id = '" & pos & "'"
        End If

        If dxcoderange <> "" Then
            l_where = l_where + " AND EXISTS " &
              " ( " &
               " SELECT " &
                    " 1 " &
                " FROM " &
                     " claim_diagnosis_details 	cdd " &
                     " JOIN diagnosis_codes 	dc	ON ( dc.dx_id = cdd.dx_id ) " &
                 " WHERE " &
                     " cdd.clm_hdr_id = crpd.clm_hdr_id " &
                     " AND dc.dx_code LIKE '%'|| '" & dxcoderange & "' || '%' " &
                " ) "
        End If

        If accruallevel <> "" Then
            l_where = l_where + " AND ch.acc_lvl_id  = '" & accruallevel & "'"
        End If

        If fortreaty <> "" Then
            l_where = l_where + " AND EXISTS " &
                  " ( " &
                  " SELECT " &
                      " 1 " &
                  " FROM " &
                      " treaties t " &
                      " JOIN plan_fund_allocations 	pfa 	ON( t.try_id = pfa.try_id ) " &
                  " WHERE " &
                      " t.try_id = '" & fortreaty & "' " &
                      " AND pfa.pln_id = pln.pln_id " &
                      " AND " &
                      " ( " &
                      " ( pln.pln_fnd_id = 8 AND crpd.dos_from BETWEEN t.effective_date AND t.termination_date ) " &
                      " OR" &
                      " ( pln.pln_fnd_id = 7 AND pln.effective_date BETWEEN t.effective_date AND t.termination_date ) " &
                  " ) " &
                  " ) "
        End If


        Try
            p_sql_query = " SELECT " &
                            "   LTRIM(RTRIM(pat.name)) || ', ' || NVL2(pat.first_name,LTRIM(RTRIM(pat.first_name)),'')   ""PATIENT NAME"" " &
                            " , LTRIM(RTRIM(pat.fid_ssn))        									""SSN"" " &
                            " , DECODE(rt.rel_code, NULL, 'EMPLOYEE', rt.rel_code) 			        ""RELATIONSHIP"" " &
                            " , bil_pkg.get_age_pty(pat.pty_id, TRUNC(sysdate))        				""AGE"" " &
                            " , grp.grp_num                                            				""GROUP"" " &
                            " , rpt_pkg.get_rep_loc_cd(pym_pkg.get_rep_hdr_div_id(crpd.clm_hdr_id)) ""LOCATION"" " &
                            " , rpt_pkg.get_rep_loc_cd(cd.rep_loc_id)             					""DEPT"" " &
                            " , TO_CHAR(crpd.dos_from, 'MM-dd-yyyy')                                ""DATE OF SERVICE FROM"" " &
                            " , TO_CHAR(crpd.dos_to, 'MM-dd-yyyy')                                  ""DATE OF SERVICE TO""" &
                            " , ''''||crpd.display_claim_ref                                        ""CLAIM"" " &
                            " , ben.ben_code                                                        ""BENEFIT"" " &
                            " , DECODE(crpd.txn_factor, 1, TO_CHAR(crpd.chk_date, 'MM-dd-yyyy') , TO_CHAR(crpd.chk_void_date, 'MM-dd-yyyy')) 		""PAID"" " &
                            " , crpd.chk_number 								                    ""CHECK"" " &
                            " , prov.name 								                            ""PROVIDER"" " &
                            " , crpd.amount_charged                                                 ""CHARGE"" " &
                            " , crpd.provider_discount_amount                                       ""DISCOUNT"" " &
                            " , crpd.ineligible_amount                                              ""INEL"" " &
                            " , crpd.amount_paid                                                    ""PAID"" " &
                        " FROM " &
                            " groups 			                grp	" &
                            " JOIN check_reg_payment_details    crpd	    ON (grp.grp_id = crpd.grp_id)" &
                            " JOIN check_register 		        chk_reg	    ON (chk_reg.chk_reg_id = crpd.chk_reg_id)" &
                            " LEFT JOIN benefit_codes 	        ben	        ON (ben.ben_id = crpd.ben_id)" &
                            " JOIN claim_hdrs 		            ch	        ON (ch.clm_hdr_id = crpd.clm_hdr_id)" &
                            " JOIN claim_details 		        cd	        ON (cd.clm_det_id = crpd.clm_det_id)" &
                            " JOIN parties 			            emp	        ON (emp.pty_id = crpd.insured_pty_id)" &
                            " JOIN parties 			            prov	    ON (prov.pty_id = ch.provider_pty_id)	" &
                            " JOIN parties 			            pat	        ON (pat.pty_id = crpd.patient_pty_id)" &
                            " LEFT JOIN parties 		        net	        ON (net.pty_id = ch.reprice_net_pty_id)" &
                            " JOIN addresses 			        prov_adr    ON (prov_adr.add_id = ch.billing_add_id)" &
                            " JOIN plan_participants 		    pln_prt	    ON (pln_prt.pln_prt_id = crpd.pln_prt_id)	" &
                            " JOIN plans 			            pln	        ON (pln.pln_id = pln_prt.pln_id)" &
                            " JOIN plan_funding_types 	        pft	        ON (pln.pln_fnd_id = pft.pln_fnd_id)" &
                            " LEFT JOIN party_relationships 	pr	        ON (pr.related_pty_id = pln_prt.pty_id)" &
                            " LEFT JOIN relationship_types 	    rt	        ON (rt.rel_typ_id = pr.rel_typ_id)" &
                            " JOIN claim_form_types 		    cft	        ON (cft.frm_typ_id = ch.frm_typ_id)" &
                            " JOIN accrual_levels 		        lvl	        ON (lvl.acc_lvl_id = ch.acc_lvl_id)" &
                            " LEFT JOIN ineligible_codes 	    ic	        ON (ic.ine_id    =  crpd.ine_id )" &
                        " WHERE" &
                            " cft.frm_typ_code <> 'FLEX'" &
                            " AND crpd.chk_date IS NOT NULL" &
                            " AND chk_reg.chk_reg_type = 'PAYMENT'" &
                             l_where &
                         " ORDER BY " &
                            " pat.name"

            Con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", Con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 100).Value = "ClmDetByTreaty"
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
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

End Class
