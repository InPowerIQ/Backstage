

'========================================================================
' Purpose : To Report in the Claim Productivity Report
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       14-Jun-2016     Initial
''
'' Saravanan Thangaraj  05-Jul-2016     fixed Scripting Problem, alignment and Removed unwanted Code   
''
'' Poorna.K             20-Sep-2016     Add Ajax Panel
''
'' Karthick RM,         17-Dec-2019     RDF to Trdx conversion and Report calling path via ReportsWS webservice for ClaimsProductivityByClaim
'' Karthika KK  
''
'' Suresh Kannan.R      17-Aug-2020     Added CallTRDXStoredProcedure function to get Report OutfileName from Procedure for ClaimsProductivity
''
'' Suresh Kannan.R      21-Sep-2020     Added TRUNC for status_date in query (ClaimsProductivityXls)
''
'' Sabintaj J           23-Sep-2020     RDF to Trdx conversion and Report calling path via ReportsWS webservice for ClaimsProductivity
''
'' Eileen S             27-Dec-2021     To make RadDatePicker as mandatory
'' ===========================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_ClaimsProductivity
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim P_ORG_USR_ID As String = "rcbUser"
    Dim P_REP_TYPE As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        'No need to mention in vb side

        'rcbUser.OnClientSelectedIndexChanged = "rcbUser_SelectedIndexChanged"
        'rcbUser.OnClientTextChange = "rcbUser_DropDownClosed"
        ' rcbUser.Width = "160"
        ' rcbUser.TabIndex = "1"
        rcbUser.Focus()
        If Not IsPostBack Then
            rdpFromDate.SelectedDate = Date.Now
            rdptoDate.SelectedDate = Date.Now
        End If
        rdpFromDate.MaxDate = Date.Now
        rdptoDate.MaxDate = Date.Now

        rbReportOnClaim.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClaimProductivity(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper.Replace("'", "''")
            EnterKeyCond = String.Format(" (org.username LIKE '{0}%' OR org.first_Name LIKE '{0}%' OR org.Last_Name LIKE '{0}%' )", matchStr)

            query = "SELECT " &
                           " org.org_usr_id" &
                           " ,org.userName " &
                           " ,org.Last_Name " &
                           " ,org.First_Name" &
                           " , org.last_name || decode(org.first_name,null, '  ', ',  ') || org.first_name    FullName " &
                    " FROM " &
                           " organization_users org " &
                   " WHERE " &
                            " " & EnterKeyCond & " " &
                  " ORDER BY " &
                             " org.username "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGetClaimProductivity As New OracleDataAdapter(cmd)
            Dim dtGetClaimProductivity As New DataTable()

            Try

                con.Open()
                daGetClaimProductivity.Fill(dtGetClaimProductivity)

                For Each dtRow As DataRow In dtGetClaimProductivity.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("org_usr_id").ToString()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Attributes("username") = dtRow("username").ToString()
                    itemData.Attributes("First_Name") = dtRow("First_Name").ToString()
                    itemData.Attributes("Last_Name") = dtRow("Last_Name").ToString()
                    itemData.Attributes("FullName") = dtRow("FullName").ToString()

                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGetClaimProductivity.Dispose()
                daGetClaimProductivity.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData

    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    ''Added by Karthick R M on 17-DEC-19 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimsProductivityReport(ByVal ReportName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", ReportName, paramList, "pdf")
        Return OutFileName
    End Function
    ''Added by Suresh Kannan.R on 17-Aug-2020 to get Report Output fileName via procedure for ClaimsProductivity
    <WebMethod(EnableSession:=True)>
    Public Shared Function CallTRDXStoredProcedure(ByVal User As String, ByVal fromdate As String,
                                                   ByVal todate As String, ByVal reporttype As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim cmd As New OracleCommand
        Dim p_sql_query As String = ""
        Dim retVal As String = ""
        Dim destination_file_name, message As New OracleParameter
        Dim l_whereQuery As String = ""
        Dim l_where As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        If User <> "" Then
            l_whereQuery = "AND sh.org_usr_id = " & User
        End If

        If fromdate <> "" And todate <> "" Then
            l_where = l_where + "AND TRUNC(sh.status_date) BETWEEN '" & fromdate & "' AND '" & todate & "'"
        ElseIf fromdate <> "" And todate = "" Then
            l_where = l_where + "AND TRUNC(sh.status_date) >= '" & fromdate & "'"
        ElseIf fromdate = "" And todate <> "" Then
            l_where = l_where + "AND TRUNC(sh.status_date) <= '" & todate & "'"
        End If

        Try
            If reporttype = "2" Then
                p_sql_query = " SELECT " &
                                          " txn_type                            Status" &
                                          " , username                          User_Name" &
                                          " , txn_date                          Txn_Date " &
                                          " , claim_num                         Claim_Num " &
                                          " , grp_num                           Grp_Num " &
                           " FROM " &
                                " ( " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PRELOGGED' 		    txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'PRELOG' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'N' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            " AND sh.sta_his_id =  ( " &
                                                                    " SELECT  " &
                                                                            " MIN(nsh.sta_his_id)  " &
                                                                    " FROM " &
                                                                            " status_histories nsh " &
                                                                    " WHERE  " &
                                                                            " nsh.clm_hdr_id = sh.clm_hdr_id " &
                                                                    " ) " &
                                           l_whereQuery &
                                           l_where &
                                    " UNION ALL " &
                                    " SELECT  " &
                                            " trunc(sh.status_date) 	txn_date  " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PRELOGGED'		        txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'ADJUDICATE' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'N' " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            " AND sh.sta_his_id =  ( " &
                                                                    " SELECT " &
                                                                        " MIN(nsh.sta_his_id) " &
                                                                    " FROM " &
                                                                        " status_histories nsh " &
                                                                    " WHERE " &
                                                                        " nsh.clm_hdr_id = sh.clm_hdr_id " &
                                                                    " ) " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PROCESSED'		        txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'ADJUDICATE' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                     " SELECT UNIQUE " &
                                            " trunc(sh.status_date)	txn_date " &
                                            " , sh.org_usr_id		org_usr_id " &
                                            " , 'AUDITED'		    txn_type " &
                                            " , ou.username         username " &
                                            " , ch.claim_ref		claim_num " &
                                            " , g.grp_num           grp_num " &
                                     " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'AUDIT' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date)	txn_date " &
                                            " , sh.org_usr_id 		org_usr_id " &
                                            " , 'CANCELLED'		    txn_type " &
                                            " , ou.username		    username " &
                                            " , ch.claim_ref		claim_num " &
                                            " , g.grp_num		    grp_num " &
                                     " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'CANCEL' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'N' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'REPRICED'		        txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                   " WHERE " &
                                            " cs.clm_sta_code = 'REPRICE' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PAID'			        txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'PAID' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                               " ) " &
                               " ORDER BY " &
                                    " txn_type " &
                                    " , username " &
                                    " , txn_date "

            ElseIf reporttype = "1" Then
                p_sql_query = " SELECT " &
                                          "  username                       User_Name" &
                                          " , txn_date                      Txn_Date " &
                                          " , txn_type                      Status" &
                                          " , claim_num                     Claim_Num " &
                                          " , grp_num                       Grp_Num " &
                           " FROM " &
                                " ( " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PRELOGGED' 		    txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'PRELOG' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'N' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            " AND sh.sta_his_id =  ( " &
                                                                    " SELECT  " &
                                                                            " MIN(nsh.sta_his_id)  " &
                                                                    " FROM " &
                                                                            " status_histories nsh " &
                                                                    " WHERE  " &
                                                                            " nsh.clm_hdr_id = sh.clm_hdr_id " &
                                                                    " ) " &
                                           l_whereQuery &
                                           l_where &
                                    " UNION ALL " &
                                    " SELECT  " &
                                            " trunc(sh.status_date) 	txn_date  " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PRELOGGED' 		    txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'ADJUDICATE' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'N' " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            " AND sh.sta_his_id =  ( " &
                                                                    " SELECT " &
                                                                        " MIN(nsh.sta_his_id) " &
                                                                    " FROM " &
                                                                        " status_histories nsh " &
                                                                    " WHERE " &
                                                                        " nsh.clm_hdr_id = sh.clm_hdr_id " &
                                                                    " ) " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PROCESSED'		        txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'ADJUDICATE' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                     " SELECT UNIQUE " &
                                            " trunc(sh.status_date)	txn_date " &
                                            " , sh.org_usr_id		org_usr_id " &
                                            " , 'AUDITED'		    txn_type " &
                                            " , ou.username         username " &
                                            " , ch.claim_ref		claim_num " &
                                            " , g.grp_num           grp_num " &
                                     " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'AUDIT' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date)	txn_date " &
                                            " , sh.org_usr_id 		org_usr_id " &
                                            " , 'CANCELLED'		    txn_type " &
                                            " , ou.username		    username " &
                                            " , ch.claim_ref		claim_num " &
                                            " , g.grp_num		    grp_num " &
                                     " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'CANCEL' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'N' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'REPRICED'		        txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                   " WHERE " &
                                            " cs.clm_sta_code = 'REPRICE' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                                    " UNION ALL " &
                                    " SELECT UNIQUE " &
                                            " trunc(sh.status_date) 	txn_date " &
                                            " , sh.org_usr_id		    org_usr_id " &
                                            " , 'PAID'			        txn_type " &
                                            " , ou.username		        username " &
                                            " , ch.claim_ref		    claim_num " &
                                            " , g.grp_num		        grp_num " &
                                    " FROM " &
                                            " status_histories sh " &
                                            " , organization_users ou " &
                                            " , claim_status cs " &
                                            " , claim_hdrs ch " &
                                            " , groups g " &
                                    " WHERE " &
                                            " cs.clm_sta_code = 'PAID' " &
                                            " AND cs.clm_sta_id = sh.clm_sta_id " &
                                            " AND sh.complete_flag = 'Y' " &
                                            " AND sh.org_usr_id = ou.org_usr_id " &
                                            " AND sh.clm_hdr_id = ch.clm_hdr_id " &
                                            " AND ch.grp_id = g.grp_id (+) " &
                                            l_whereQuery &
                                            l_where &
                               " ) " &
                               " ORDER BY " &
                                    " username " &
                                    " , txn_date " &
                                    " , txn_type "

            End If
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("telerik_rep_pkg.create_delimit_file", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_REPORT_NAME", OracleType.VarChar, 200).Value = "ClaimsProductivityXls"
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
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

End Class


