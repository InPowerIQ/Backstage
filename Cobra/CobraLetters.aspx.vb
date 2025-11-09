'' Purpose : To Print Cobra Letters
'' usercontorl used: 
''  ucManualCreateLetter.ascx 
'' ----------------------------------------------------------------
''      Who                   When                What  
''   ----------             -----------           -------
''  Palani / Bala           08-10-2015           Initial
''
''  Bala                    02-Nov-2015          Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment.

'' Yogesh                   28-Jan-2016          Fixed overall issues and also implemented the missed out named routines.
''
''Saranya. A                11-Apr-2016          Formatting the query for production issue
''
''Saranya. A                12-Apr-2016          Added additional SSN filter 
''
''Saranya. A                09-Jun-2016          Added Combobox filter for Event and Letter Column
''
''Saranya. A                27-Jul-2016          Change the SSN Column as a Text box to copy the SSN
''
''Karthik                   22-Sep-2016          Fixed frozen column scroll bar issue on chrome version 53.
''
''Karthik                   26-Sep-2016          Reverted back the changes as we have done it in common style sheet.
''
''Vignesh Babu.S.S          16-Dec-2016          To Add Ajax Loading Panel For Reports in View and Print Button
',Karthik                                        Implemented F3 and F4 option in rgCoupons.
'
'Balkis                     05-Jan-2017           Highlight the error out record and make all selected records as remain selected if we get any errors while clicking the process button.
'
'Balkis                     23-Jan-2017           Added F8 Option and Remove the filter option in table.
'
'Balkis                     25-Jan-2017           If Print status is 'All', add ssn and grp_id in where condition.
' 
'Balkis, Shabitha           06-Feb-2017           Show date picker in filter item template for date columns.
'
'Balkis                     13-Feb-2017           Add TRUNC() for date column while binding rgOutboundLetters grid.
'
'Balkis                     21-Feb-2017           Process all the records if select all checkbox is checked (ignore paging).
'
'Balkis                     24-Feb-2017           Print all the records if select all checkbox is checked (ignore paging).
'
'Vignesh Babu.S.S           09-Mar-2017           To change the entire page into Client Side.
'
'Nandhinidevi               15-May-2017           SSN,Name and group column make it as an Textbox for ItemTemplate.
'
'Balkis                     09-Jun-2017           Change Page size into 300 from 100.
'
'Balkis                     22-Jun-2017           Modified named routine (by Arantxa) in ProcessOutboundLetters pagemethod to show error message along with name.
'
'Karthik                    29-Jun-2017           Fixed issue with selected record persistence and cleared child grid if no records in letters grid.
'
'Balkis                     10-Jul-2017           Change page name from CobraLettersClientSide into CobraLetters (Client side page).
'
'Balkis                     11-Jul-2017           Modified named routine by remalin in ProcessOutboundLetters webmethod. 
'
'Rajaganapathy              09-feb-2017           changed query in ProcessOutboundLetters.
'
'Saranya A                  29-Jun-2018           For printed status remove 6 month validation in GetOutBoundLetters Pagemethod.
'
'Remalin                    05-Jul-2018           Changed the ProcessOutboundLetters named routine to fix the Cobra Letter process issue 
'
'Remalin                    06-Jul-2018           Changed subquery in ProcessOutboundLetters named routine to fix the Cobra Letter process issue 
'
'Saranya A                  09-Jul-2018           Mandate Prt Date or Group filter for Printed Status.
'
'Saranya A                  24-Jul-2018           Error and Warning changes.
' 
'Remalin, Santhi            28-Aug-2018           Added restriction in ProcessOutboundLetters function to process only incomplete status letters.
'
'Meenakshi                  07-Jun-2019           Changed page size as 100 (for IE) and 300 (for Non IE) in rgOutboundLetters Grid for reducing intial page rendering latency
'
'Eileen S                   12-Dec-2019           Added restriction in status based on count from offered plan - Cobra Letter Issue
'
'Eileen S                   20-Dec-2019           To fix Cobra Letter Issue 
'
'Eileen S                   23-Dec-2019           To enable status combo box if it is in printed status.
'
'Ramsekar K                 23-Jan-2020           For Member ID changes.
'
'Ramsekar K                 06-Mar-2020           Added Member ID filter option in GetRecord (F8) - GetOutBoundLetters Pagemethod.    
'
'Saranya A                  27-Mar-2020           Changes made for COBRA retired reports generated as attachments
'                                                 Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
'
'Monica V K                 17-Mar-2020           Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for cobra_coverage.
'
'Ramsekar K                 06-May-2020          Added member_id in ProcessOutboundLetters pagemethod query.
'
'Monica V K                 06-May-2020           Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for cobra_ccc.
'
'Monica V K                 06-May-2020           Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice for cobra_qualify.
'
'Abinaya B                  10-Jul-2020           Added two columns (calling_type and trdx_name) and to change the report calling method for COBRA Letters.
'
'Kavitha S                 04-Sep-2020           To fix the l_printed_date Issue.
''--------------------------------------------------------------------------------------------------------------------------------------------------------
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports Telerik.Reporting
Imports Telerik.ReportViewer
Imports Telerik.ReportViewer.WebForms
Imports System.Xml
Imports System.IO
Imports System.Web.Configuration
Imports System.Web.Services.Protocols
Imports ReportsWS

Partial Class Cobra_CobraLetters
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim TelerikReport As New wsBackStage
    Dim rvReport As New ReportViewer()

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim currentBrowser As String = Request.Browser.Browser
        If currentBrowser = "InternetExplorer" Then
            rgOutboundLetters.PageSize = 100
            rgOutboundLetters.PagerStyle.PageSizes = {5, 10, 25, 50, 100}
        Else
            rgOutboundLetters.PageSize = 300
            rgOutboundLetters.PagerStyle.PageSizes = {5, 10, 25, 50, 100, 300}
        End If

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.AutoPostBack = False
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_OnClientDropDownClosed"
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"

        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

        '' To do not allow other role users to edit the coupons.
        Dim UpdPrevilage As String = " SELECT COUNT(*) FROM user_role_privs WHERE username = '" & Session("username").ToString & "'" &
                                      " AND granted_role in ( 'ECS_COBRA_COUPON_EDIT', 'ECS_SUPER_USER') "

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(UpdPrevilage, con)
            hfCouponAccressCount.Value = cmd.ExecuteScalar()
        Catch ex As Exception
            ramCobraLetters.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraEvents(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_ConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = "   SELECT                      " &
                " 	        enr_trm_evt_id      " &
                " 	        , event_code        " &
                "    	    , description       " &
                "   FROM                        " &
                " 	        enroll_term_events  " &
                "   ORDER BY                    " &
                " 	        event_code          "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("event_code").ToString()
                itemData.Value = dtRow("enr_trm_evt_id").ToString()
                itemData.Attributes("Description") = dtRow("description").ToString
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraLetters(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_ConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = "       SELECT			        " &
                " 	        cbr_let_id          " &
                "           , cbr_let_code      " &
                "           , description       " &
                "       FROM                    " &
                "           cobra_letter_types  " &
                "       ORDER BY                " &
                "           cbr_let_code        "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("cbr_let_code").ToString()
                itemData.Value = dtRow("cbr_let_id").ToString()
                itemData.Attributes("Description") = dtRow("description").ToString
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraStates(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_ConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = "       SELECT                  " &
                "           STATE_CODE          " &
                "           ,PAYROLL_STATE_ID   " &
                "       FROM                    " &
                "           payroll_states      " &
                "       ORDER BY                " &
                "           STATE_CODE ASC      "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("STATE_CODE").ToString()
                itemData.Value = dtRow("STATE_CODE").ToString()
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOutBoundLetters(ByVal printStatus As String, ByVal fid_ssn As String, ByVal member_id As String, ByVal grp_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of OutboundLetters)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim outBoundLetters As New System.Collections.Generic.List(Of OutboundLetters)
        Dim l_outBoundLetters As New OutboundLetters
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_outBoundLetters.ErrMsg = "Session Expired"
            outBoundLetters.Add(l_outBoundLetters)
            Return outBoundLetters
        End If

        If printStatus <> "" Then
            If printStatus = "P" Then
                ''commented by Saranya. A
                ''l_filterExp = l_filterExp + " print_status = '" & printStatus & "' AND TRUNC(printed_date) BETWEEN TRUNC(ADD_MONTHS (SYSDATE, - 6)) AND TRUNC(SYSDATE) "
                l_filterExp = l_filterExp + " print_status = '" & printStatus & "' "
            ElseIf printStatus = "All" Then
                If fid_ssn <> "" Then
                    l_filterExp = l_filterExp + " fid_ssn LIKE '" & fid_ssn & "%' "
                End If
                If grp_id <> "" Then
                    l_filterExp = IIf(l_filterExp = "", "", l_filterExp + " AND ") + "grp_id = " & grp_id
                End If
                '' Added by Ramsekar K - 03-06-2020 - Include member id also in filter option.
                If member_id <> "" Then
                    l_filterExp = IIf(l_filterExp = "", "", l_filterExp + " AND ") + " member_id LIKE '" & member_id & "%' "
                End If
            Else
                l_filterExp = l_filterExp + " print_status = '" & printStatus & "' "
            End If
        End If

        If printStatus <> "All" And grp_id <> "" Then
            l_filterExp = IIf(l_filterExp = "", "", l_filterExp + " AND ") + "grp_id = " & grp_id
        End If

        If l_filterExp <> "" Then
            l_filterExp = " AND " & l_filterExp
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "event_date" Or expression.FieldName = "scheduled_date" Or expression.FieldName = "printed_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " scheduled_date desc , grp_num , empname, cbr_out_id", sortExpression & ",cbr_out_id")


        Try
            query = " SELECT * FROM (                                                               " &
                    "                   SELECT                                                      " &
                    "                           q.*                                                 " &
                    "                           , CASE WHEN (error_type = 'ERROR' OR (offer_plans <> 'N' AND offer_plan_count = 0 AND print_status <> 'P')) THEN 'N' ELSE 'Y' END allow_status_change " &
                    "                           , COUNT(*) OVER() outBoundLettersRowCount           " &
                    "                           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                    "                   FROM (                                                      " &
                    "                           SELECT                                              " &
                    "                               p.fid_ssn               fid_ssn                 " &
                    "                               , p.member_id           member_id               " &
                    "                               , col.cbr_out_id        cbr_out_id              " &
                    "                               , col.cbr_let_id        cbr_let_id              " &
                    "                               , col.enr_trm_evt_id    enr_trm_evt_id          " &
                    "                               , col.RECIPIENT_PTY_ID  receipient_pty_id       " &
                    "                               , col.GRP_INS_ID        grp_ins_id              " &
                    "                               , trim(p.name)                                  " &
                    "                               || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix) )                         " &
                    "                               || decode(p.first_name, null, '', ', ')                                         " &
                    "                               || trim(p.first_name )                                                          " &
                    "                               || DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial)) empname  " &
                    "                               , p.name                                                                        " &
                    "                               , p.gender                                                      gender          " &
                    "                               , col.print_status                                              print_status    " &
                    "                               , (SELECT g.grp_num FROM groups g WHERE g.grp_id = gi.grp_id)   grp_num         " &
                    "                               , ete.event_code                                                event_code      " &
                    "                               , gi.grp_id                                                     grp_id          " &
                    "                               , clt.cbr_let_code                                              cbr_let_code    " &
                    "                               , TRUNC(col.event_date)                                         event_date      " &
                    "                               , TRUNC(col.scheduled_date)                                     scheduled_date  " &
                    "                               , TRUNC(col.printed_date)                                       printed_date    " &
                    "                               , col.address_1                                                 address_1       " &
                    "                               , col.address_2                                                 address_2       " &
                    "                               , col.city                                                      city            " &
                    "                               , col.state                                                     state           " &
                    "                               , col.zip                                                       zip             " &
                    "                               , DECODE((SELECT                                                                " &
                    "                                               COUNT(*)                                                        " &
                    "                                       FROM                                                                    " &
                    "                                               plan_participants               pp                                              " &
                    "                                               JOIN plans                      pln     ON (pln.pln_id = pp.pln_id)             " &
                    "                                               JOIN cobra_allowed_plan_types   acp     ON (acp.pln_typ_id = pln.pln_typ_id)    " &
                    "                                       WHERE                                                                                   " &
                    "                                               pp.pty_id = col.recipient_pty_id)                                               " &
                    "                                               , 0, 'NO'                                                                       " &
                    "                                               , 'YES'                                                                         " &
                    "                                       ) cobra_plan                                                                            " &
                    "                               , DECODE(pty_pkg.pty_is_employee(col.RECIPIENT_PTY_ID)                                          " &
                    "                                   , ecs_pkg.const_true                                                                        " &
                    "                                       , 'EMPLOYEE'                                                                            " &
                    "                                   ,   (                                                                                       " &
                    "                                       SELECT                                                                                  " &
                    "                                           rt.rel_code                                                                         " &
                    "                                       FROM                                                                                    " &
                    "                                           group_insured gi                                                                    " &
                    "                                           JOIN party_relationships pr ON ( gi.pty_id = pr.principal_pty_id )                  " &
                    "                                           JOIN relationship_types rt ON ( pr.rel_typ_id = rt.rel_typ_id )                     " &
                    "                                       WHERE                                                                                   " &
                    "                                           gi.grp_ins_id = col.GRP_INS_ID                                                      " &
                    "                                           AND pr.related_pty_id = col.RECIPIENT_PTY_ID                                        " &
                    "                                       )                                                                                       " &
                    "                                   )	rel_code	                                                                            " &
                    "                               , CASE WHEN (SELECT COUNT(*) FROM cbr_outbound_letter_errors WHERE cbr_out_id = col.cbr_out_id AND error_type = 'ERROR') > 0 THEN 'ERROR' " &
                    "                                   ELSE CASE WHEN (SELECT COUNT(*) FROM cbr_outbound_letter_errors WHERE cbr_out_id = col.cbr_out_id AND error_type = 'WARN') > 0 THEN 'WARN' " &
                    "                                    ELSE NULL END END     error_type                                                                       " &
                    "                                   ,   (                                                                                       " &
                    "                                       SELECT                                                                                  " &
                    "                                           count(*)                                                                            " &
                    "                                       FROM                                                                                    " &
                    "                                           cobra_plan_offers               cpo                                                 " &
                    "                                       WHERE                                                                                   " &
                    "                                          cpo.cbr_out_id = col.cbr_out_id                                                      " &
                    "                                        )	offer_plan_count                                                                    " &
                    "                                   , offer_plans                                                                               " &
                    "                                   , NVL(col.printed_date, col.creation_date)                             printorcreation_date " &
                    "                           FROM                                                                                                " &
                    "                               cobra_outbound_letters                      col                                                 " &
                    "                               JOIN cobra_letter_types                     clt     ON (clt.cbr_let_id = col.cbr_let_id)        " &
                    "                               JOIN parties	                            p       ON (p.pty_id = col.recipient_pty_id)        " &
                    "                               JOIN enroll_term_events                     ete     ON (ete.enr_trm_evt_id = col.enr_trm_evt_id)" &
                    "                               JOIN group_insured                          gi      ON (gi.grp_ins_id = col.grp_ins_id)         " &
                    "                       ) q  WHERE 1=1  " & l_filterExp.ToUpper &
                    "               ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_outBoundLetters = New OutboundLetters
                l_outBoundLetters.cbr_out_id = dr("cbr_out_id").ToString
                l_outBoundLetters.cbr_let_id = dr("cbr_let_id").ToString
                l_outBoundLetters.enr_trm_evt_id = dr("enr_trm_evt_id").ToString
                l_outBoundLetters.grp_ins_id = dr("grp_ins_id").ToString
                l_outBoundLetters.receipient_pty_id = dr("receipient_pty_id").ToString
                l_outBoundLetters.gender = dr("gender").ToString
                l_outBoundLetters.fid_ssn = dr("fid_ssn").ToString
                l_outBoundLetters.member_id = dr("member_id").ToString
                l_outBoundLetters.empname = dr("empname").ToString
                l_outBoundLetters.offerPlanCount = dr("offer_plan_count").ToString
                l_outBoundLetters.allowStatusChange = dr("allow_status_change").ToString
                If dr("print_status").ToString = "I" Then
                    l_outBoundLetters.print_status = "INCOMPLETE"
                ElseIf dr("print_status").ToString = "P" Then
                    l_outBoundLetters.print_status = "PRINTED"
                ElseIf dr("print_status").ToString = "S" Then
                    l_outBoundLetters.print_status = "SCHEDULED"
                Else
                    l_outBoundLetters.print_status = ""
                End If
                l_outBoundLetters.grp_num = dr("grp_num").ToString
                l_outBoundLetters.event_code = dr("event_code").ToString
                l_outBoundLetters.rel_code = dr("rel_code").ToString
                l_outBoundLetters.cbr_let_code = dr("cbr_let_code").ToString
                l_outBoundLetters.event_date = Format(dr("event_date"), "MM-dd-yyyy")
                l_outBoundLetters.scheduled_date = Format(dr("scheduled_date"), "MM-dd-yyyy")
                If dr("printed_date").ToString <> "" Then
                    l_outBoundLetters.printed_date = Format(dr("printed_date"), "MM-dd-yyyy")
                Else
                    l_outBoundLetters.printed_date = ""
                End If

                l_outBoundLetters.address_1 = dr("address_1").ToString
                l_outBoundLetters.address_2 = dr("address_2").ToString
                l_outBoundLetters.city = dr("city").ToString
                l_outBoundLetters.state = dr("state").ToString
                l_outBoundLetters.zip = dr("zip").ToString
                l_outBoundLetters.cobra_plan = dr("cobra_plan").ToString
                l_outBoundLetters.error_type = dr("error_type").ToString
                l_outBoundLetters.printorcreation_date = Format(dr("printorcreation_date"), "MM-dd-yyyy")
                l_outBoundLetters.outBoundLettersRowCount = dr("outBoundLettersRowCount").ToString
                l_outBoundLetters.ErrMsg = "SUCCESS"
                outBoundLetters.Add(l_outBoundLetters)
            Next

        Catch ex As Exception
            l_outBoundLetters = New OutboundLetters
            l_outBoundLetters.ErrMsg = ex.Message.ToString.Replace("""", "'")
            outBoundLetters.Add(l_outBoundLetters)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return outBoundLetters
    End Function

    Public Class OutboundLetters
        Private _cbr_out_id As Int32
        Private _cbr_let_id As Int32
        Private _enr_trm_evt_id As Int32
        Private _grp_ins_id As Int32
        Private _receipient_pty_id As Int32
        Private _gender As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _empname As String
        Private _print_status As String
        Private _grp_num As String
        Private _event_code As String
        Private _rel_code As String
        Private _cbr_let_code As String
        Private _event_date As String
        Private _scheduled_date As String
        Private _printed_date As String
        Private _address_1 As String
        Private _address_2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _outBoundLettersRowCount As Integer
        Private _cobra_plan As String
        Private _error_type As String
        Private _printorcreation_date As String
        Private _ErrMsg As String
        Private _offerPlanCount As Integer
        Private _allowStatusChange As String

        Public Property cbr_out_id As Int32
            Get
                Return _cbr_out_id
            End Get
            Set(ByVal value As Int32)
                If Me._cbr_out_id <> value Then
                    Me._cbr_out_id = value
                End If
            End Set
        End Property

        Public Property cbr_let_id As Int32
            Get
                Return _cbr_let_id
            End Get
            Set(ByVal value As Int32)
                If Me._cbr_let_id <> value Then
                    Me._cbr_let_id = value
                End If
            End Set
        End Property

        Public Property enr_trm_evt_id As Int32
            Get
                Return _enr_trm_evt_id
            End Get
            Set(ByVal value As Int32)
                If Me._enr_trm_evt_id <> value Then
                    Me._enr_trm_evt_id = value
                End If
            End Set
        End Property

        Public Property grp_ins_id As Int32
            Get
                Return _grp_ins_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property

        Public Property receipient_pty_id As Int32
            Get
                Return _receipient_pty_id
            End Get
            Set(ByVal value As Int32)
                If Me._receipient_pty_id <> value Then
                    Me._receipient_pty_id = value
                End If
            End Set
        End Property

        Public Property gender As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property empname As String
            Get
                Return Me._empname
            End Get
            Set(ByVal value As String)
                If Me._empname <> value Then
                    Me._empname = value
                End If
            End Set
        End Property

        Public Property print_status As String
            Get
                Return Me._print_status
            End Get
            Set(ByVal value As String)
                If Me._print_status <> value Then
                    Me._print_status = value
                End If
            End Set
        End Property

        Public Property grp_num As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property rel_code As String
            Get
                Return Me._rel_code
            End Get
            Set(ByVal value As String)
                If Me._rel_code <> value Then
                    Me._rel_code = value
                End If
            End Set
        End Property

        Public Property event_code As String
            Get
                Return Me._event_code
            End Get
            Set(ByVal value As String)
                If Me._event_code <> value Then
                    Me._event_code = value
                End If
            End Set
        End Property

        Public Property cbr_let_code As String
            Get
                Return Me._cbr_let_code
            End Get
            Set(ByVal value As String)
                If Me._cbr_let_code <> value Then
                    Me._cbr_let_code = value
                End If
            End Set
        End Property

        Public Property event_date As String
            Get
                Return Me._event_date
            End Get
            Set(ByVal value As String)
                If Me._event_date <> value Then
                    Me._event_date = value
                End If
            End Set
        End Property

        Public Property scheduled_date As String
            Get
                Return Me._scheduled_date
            End Get
            Set(ByVal value As String)
                If Me._scheduled_date <> value Then
                    Me._scheduled_date = value
                End If
            End Set
        End Property

        Public Property printed_date As String
            Get
                Return Me._printed_date
            End Get
            Set(ByVal value As String)
                If Me._printed_date <> value Then
                    Me._printed_date = value
                End If
            End Set
        End Property

        Public Property address_1 As String
            Get
                Return Me._address_1
            End Get
            Set(ByVal value As String)
                If Me._address_1 <> value Then
                    Me._address_1 = value
                End If
            End Set
        End Property

        Public Property address_2 As String
            Get
                Return Me._address_2
            End Get
            Set(ByVal value As String)
                If Me._address_2 <> value Then
                    Me._address_2 = value
                End If
            End Set
        End Property

        Public Property city As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property

        Public Property state As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property

        Public Property zip As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property

        Public Property cobra_plan As String
            Get
                Return Me._cobra_plan
            End Get
            Set(ByVal value As String)
                If Me._cobra_plan <> value Then
                    Me._cobra_plan = value
                End If
            End Set
        End Property

        Public Property error_type As String
            Get
                Return Me._error_type
            End Get
            Set(ByVal value As String)
                If Me._error_type <> value Then
                    Me._error_type = value
                End If
            End Set
        End Property

        Public Property printorcreation_date As String
            Get
                Return Me._printorcreation_date
            End Get
            Set(ByVal value As String)
                If Me._printorcreation_date <> value Then
                    Me._printorcreation_date = value
                End If
            End Set
        End Property

        Public Property outBoundLettersRowCount As Integer
            Get
                Return Me._outBoundLettersRowCount
            End Get
            Set(ByVal value As Integer)
                If Me._outBoundLettersRowCount <> value Then
                    Me._outBoundLettersRowCount = value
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

        Public Property offerPlanCount As Integer
            Get
                Return Me._offerPlanCount
            End Get
            Set(ByVal value As Integer)
                If Me._offerPlanCount <> value Then
                    Me._offerPlanCount = value
                End If
            End Set
        End Property

        Public Property allowStatusChange As String
            Get
                Return Me._allowStatusChange
            End Get
            Set(ByVal value As String)
                If Me._allowStatusChange <> value Then
                    Me._allowStatusChange = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageOutBoundLetters(ByVal mode As String, ByVal cbr_out_id As String, ByVal print_status As String, ByVal enr_trm_evt_id As String, ByVal cbr_let_id As String, ByVal evtDate As String, ByVal prtDate As String, ByVal address1 As String, ByVal address2 As String, ByVal city As String, ByVal state As String, ByVal zip As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim CbrOutId As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " DECLARE                                                                       " &
                    "       l_cbr_out_id NUMBER := :P_CBR_OUT_ID ;                                  " &
                    " BEGIN                                                                         " &
                    "   IF :P_MODE = 'UPDATE' THEN                                                  " &
                    "       UPDATE                                                                  " &
                    "           cobra_outbound_letters                                              " &
                    "               SET                                                             " &
                    "                   print_status    = :P_STATUS                                 " &
                    "                   , printed_date  = :P_PRINTED_DATE                           " &
                    "                   , enr_trm_evt_id= :P_ENR_TRM_EVT_ID                         " &
                    "                   , cbr_let_id    = :P_CBR_LET_ID                             " &
                    "                   , event_date    = :P_EVENT_DATE                             " &
                    "                   , address_1     = :P_ADDRESS_1                              " &
                    "                   , address_2     = :P_ADDRESS_2                              " &
                    "                   , city          = :P_CITY                                   " &
                    "                   , state         = :P_STATE                                  " &
                    "                   , zip           = :P_ZIP                                    " &
                    "       WHERE                                                                   " &
                    "                   cbr_out_id       = l_cbr_out_id ;                           " &
                    "                   :P_CBR_OUT_ID   := l_cbr_out_id ;                           " &
                    "   ELSIF :P_MODE = 'DELETE' THEN                                               " &
                    "       DELETE FROM cbr_outbound_letter_errors WHERE cbr_out_id = l_cbr_out_id ;" &
                    "       DELETE FROM cobra_outbound_letters WHERE cbr_out_id = l_cbr_out_id ;    " &
                    "   END IF ;                                                                    " &
                    "                   :P_MESSAGE := 'SUCCESS' ;                                   " &
                    " EXCEPTION                                                                     " &
                    "       WHEN OTHERS THEN                                                        " &
                    "           :P_MESSAGE := 'Problem in Updating - ' || SQLERRM ;                 " &
                    "           ROLLBACK ;                                                          " &
                    " END ;                                                                         "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 1).Value = IIf(print_status <> "", print_status, DBNull.Value)
            cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Number, 10).Value = IIf(enr_trm_evt_id <> "", enr_trm_evt_id, DBNull.Value)
            cmd.Parameters.Add("P_CBR_LET_ID", OracleType.Number, 10).Value = IIf(cbr_let_id <> "", cbr_let_id, DBNull.Value)
            cmd.Parameters.Add("P_EVENT_DATE", OracleType.DateTime).Value = IIf(evtDate <> "", evtDate, DBNull.Value)
            If prtDate = "" Then
                cmd.Parameters.Add("P_PRINTED_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PRINTED_DATE", OracleType.DateTime).Value = prtDate
            End If
            cmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 60).Value = address1.ToUpper
            cmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 60).Value = address2.ToUpper
            cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = city
            cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = state
            cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = zip

            CbrOutId = New OracleParameter("P_CBR_OUT_ID", OracleType.Number, 10)
            CbrOutId.Direction = Data.ParameterDirection.InputOutput
            CbrOutId.Value = cbr_out_id
            cmd.Parameters.Add(CbrOutId)

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()

            If msg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + CbrOutId.Value.ToString
            Else
                result = "ERROR|" + msg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOutBoundLettersAll(ByVal printStatus As String, ByVal grp_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PrintOutboundLettersAllClassDefn)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PrintOutboundLettersAllClassDefn As New System.Collections.Generic.List(Of PrintOutboundLettersAllClassDefn)
        Dim l_PrintOutboundLettersAllClassDefn As New PrintOutboundLettersAllClassDefn
        Dim OutboundLettersAllQuery As String
        Dim l_filterExp As String = "", filterExpVal As String = ""
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PrintOutboundLettersAllClassDefn.ErrMsg = "Session Expired"
            PrintOutboundLettersAllClassDefn.Add(l_PrintOutboundLettersAllClassDefn)
            Return PrintOutboundLettersAllClassDefn
        End If

        If printStatus <> "" Then
            If printStatus = "P" Then
                ''commented by Saranya. A
                ''l_filterExp = l_filterExp + " print_status = '" & printStatus & "' AND TRUNC(printed_date) BETWEEN TRUNC(ADD_MONTHS (SYSDATE, - 6)) AND TRUNC(SYSDATE) "
                l_filterExp = l_filterExp + " print_status = '" & printStatus & "' "
            ElseIf printStatus = "All" Then
                If grp_id <> "" Then
                    l_filterExp = IIf(l_filterExp = "", "", l_filterExp + " AND ") + "grp_id = " & grp_id
                End If
            Else
                l_filterExp = l_filterExp + " print_status = '" & printStatus & "' "
            End If
        End If

        If printStatus <> "All" And grp_id <> "" Then
            l_filterExp = IIf(l_filterExp = "", "", l_filterExp + " AND ") + "grp_id = " & grp_id
        End If

        If l_filterExp <> "" Then
            l_filterExp = " AND " & l_filterExp
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "event_date" Or expression.FieldName = "scheduled_date" Or expression.FieldName = "printed_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " scheduled_date desc , grp_num , empname, cbr_out_id", sortExpression & ",cbr_out_id")

        Try
            OutboundLettersAllQuery = "                   SELECT                                                      " &
                                      "                           q.*                                                 " &
                                      "                           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                      "                   FROM (                                                      " &
                                      "                           SELECT                                              " &
                                      "                               p.fid_ssn               fid_ssn                 " &
                                      "                               , p.member_id           member_id               " &
                                      "                               , col.cbr_out_id        cbr_out_id              " &
                                      "                               , col.cbr_let_id        cbr_let_id              " &
                                      "                               , col.enr_trm_evt_id    enr_trm_evt_id          " &
                                      "                               , col.RECIPIENT_PTY_ID  receipient_pty_id       " &
                                      "                               , col.GRP_INS_ID        grp_ins_id              " &
                                      "                               , trim(p.name)                                  " &
                                      "                               || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix) )                         " &
                                      "                               || decode(p.first_name, null, '', ', ')                                         " &
                                      "                               || trim(p.first_name )                                                          " &
                                      "                               || DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial)) empname  " &
                                      "                               , p.name                                                                        " &
                                      "                               , p.gender                                                      gender          " &
                                      "                               , col.print_status                                              print_status    " &
                                      "                               , (SELECT g.grp_num FROM groups g WHERE g.grp_id = gi.grp_id)   grp_num         " &
                                      "                               , ete.event_code                                                event_code      " &
                                      "                               , gi.grp_id                                                     grp_id          " &
                                      "                               , clt.cbr_let_code                                              cbr_let_code    " &
                                      "                               , TRUNC(col.event_date)                                         event_date      " &
                                      "                               , TRUNC(col.scheduled_date)                                     scheduled_date  " &
                                      "                               , TRUNC(col.printed_date)                                       printed_date    " &
                                      "                               , col.address_1                                                 address_1       " &
                                      "                               , col.address_2                                                 address_2       " &
                                      "                               , col.city                                                      city            " &
                                      "                               , col.state                                                     state           " &
                                      "                               , col.zip                                                       zip             " &
                                      "                               , DECODE((SELECT                                                                " &
                                      "                                               COUNT(*)                                                        " &
                                      "                                       FROM                                                                    " &
                                      "                                               plan_participants               pp                                              " &
                                      "                                               JOIN plans                      pln     ON (pln.pln_id = pp.pln_id)             " &
                                      "                                               JOIN cobra_allowed_plan_types   acp     ON (acp.pln_typ_id = pln.pln_typ_id)    " &
                                      "                                       WHERE                                                                                   " &
                                      "                                               pp.pty_id = col.recipient_pty_id)                                               " &
                                      "                                               , 0, 'NO'                                                                       " &
                                      "                                               , 'YES'                                                                         " &
                                      "                                       ) cobra_plan                                                                            " &
                                      "                               , DECODE(pty_pkg.pty_is_employee(col.RECIPIENT_PTY_ID)                                          " &
                                      "                                   , ecs_pkg.const_true                                                                        " &
                                      "                                       , 'EMPLOYEE'                                                                            " &
                                      "                                   ,   (                                                                                       " &
                                      "                                       SELECT                                                                                  " &
                                      "                                           rt.rel_code                                                                         " &
                                      "                                       FROM                                                                                    " &
                                      "                                           group_insured gi                                                                    " &
                                      "                                           JOIN party_relationships pr ON ( gi.pty_id = pr.principal_pty_id )                  " &
                                      "                                           JOIN relationship_types rt ON ( pr.rel_typ_id = rt.rel_typ_id )                     " &
                                      "                                       WHERE                                                                                   " &
                                      "                                           gi.grp_ins_id = col.GRP_INS_ID                                                      " &
                                      "                                           AND pr.related_pty_id = col.RECIPIENT_PTY_ID                                        " &
                                      "                                       )                                                                                       " &
                                      "                                   )	rel_code	                                                                              " &
                                      "                           FROM                                                                                                " &
                                      "                               cobra_outbound_letters                      col                                                 " &
                                      "                               JOIN cobra_letter_types                     clt     ON (clt.cbr_let_id = col.cbr_let_id)        " &
                                      "                               JOIN parties	                              p       ON (p.pty_id = col.recipient_pty_id)        " &
                                      "                               JOIN enroll_term_events                     ete     ON (ete.enr_trm_evt_id = col.enr_trm_evt_id)" &
                                      "                               JOIN group_insured                          gi      ON (gi.grp_ins_id = col.grp_ins_id)         " &
                                      "                       ) q  WHERE 1=1  " & l_filterExp.ToUpper

            con.Open()
            cmd = New OracleCommand(OutboundLettersAllQuery, con)
            cmd.CommandType = Data.CommandType.Text
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_PrintOutboundLettersAllClassDefn = New PrintOutboundLettersAllClassDefn
                l_PrintOutboundLettersAllClassDefn.cbr_out_id = dr("cbr_out_id").ToString
                l_PrintOutboundLettersAllClassDefn.ErrMsg = "SUCCESS"
                PrintOutboundLettersAllClassDefn.Add(l_PrintOutboundLettersAllClassDefn)
            Next


        Catch ex As Exception
            l_PrintOutboundLettersAllClassDefn = New PrintOutboundLettersAllClassDefn
            l_PrintOutboundLettersAllClassDefn.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PrintOutboundLettersAllClassDefn.Add(l_PrintOutboundLettersAllClassDefn)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PrintOutboundLettersAllClassDefn
    End Function

    Public Class PrintOutboundLettersAllClassDefn
        Private _cbr_out_id As Int32
        Private _ErrMsg As String

        Public Property cbr_out_id As Int32
            Get
                Return _cbr_out_id
            End Get
            Set(ByVal value As Int32)
                If Me._cbr_out_id <> value Then
                    Me._cbr_out_id = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function PrintOutBoundLetters(ByVal cbr_out_id_list_print As String, ByVal printStatus As String, ByVal grp_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PrintOutboundLettersClassDefn)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PrintOutboundLetter As New System.Collections.Generic.List(Of PrintOutboundLettersClassDefn)
        Dim l_PrintOutboundLetter As New PrintOutboundLettersClassDefn
        Dim ErrMsg, l_seq As New OracleParameter
        Dim PrintQuery, PrintGridQuery As String
        Dim l_filterExp As String = "", filterExpVal As String = "", l_selEmployee As String = ""
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PrintOutboundLetter.ErrMsg = "Session Expired"
            PrintOutboundLetter.Add(l_PrintOutboundLetter)
            Return PrintOutboundLetter
        End If

        Try
            PrintQuery = " DECLARE                                                                  " &
                         "              l_cursor           SYS_REFCURSOR ;                          " &
                         "              l_cobra_plan	   VARCHAR2(3) := NULL ;                    " &
                         "              l_cbr_out_id       NUMBER ;                                 " &
                         "              l_cbr_let_code     VARCHAR2(10) ;                           " &
                         "              l_print_status     VARCHAR2(1) ;                            " &
                         "              l_printed_date     DATE ;                                   " &
                         "              l_seq              NUMBER ;                                 " &
                         "              l_recipient_pty_id NUMBER ;                                 " &
                         "              P_MESSAGE          VARCHAR2(4000);                          " &
                         "      BEGIN                                                               " &
                         "              SELECT cla_rep_bat_prn_seq.nextval INTO l_seq  FROM dual ;  " &
                         "              OPEN l_cursor FOR                                           " &
                         "              SELECT                                                      " &
                         "                      col.cbr_out_id                                      " &
                         "                      , clt.cbr_let_code                                  " &
                         "                      , col.print_status                                  " &
                         "                      , col.printed_date                                  " &
                         "                      , col.recipient_pty_id                              " &
                         "              FROM                                                        " &
                         "                      cobra_outbound_letters   col                        " &
                         "                      JOIN cobra_letter_types  clt ON (clt.cbr_let_id = col.cbr_let_id) " &
                         "              WHERE                                                       " &
                         "                      cbr_out_id IN (" & cbr_out_id_list_print & ") ;     " &
                         "                  LOOP                                                    " &
                         "                      FETCH l_cursor                                      " &
                         "                      INTO l_cbr_out_id, l_cbr_let_code, l_print_status, l_printed_date, l_recipient_pty_id ; " &
                         "                      EXIT WHEN l_cursor% NOTFOUND ;                      " &
                         "                      /*  Get the Cobra Plan */                           " &
                         "                  SELECT                                                  " &
                         "                      DECODE(                                             " &
                         "                              (SELECT                                     " &
                         "                                  COUNT(*)                                " &
                         "                              FROM                                        " &
                         "                                  plan_participants                pp     " &
                         "                                  JOIN plans                       pln      ON (pln.pln_id = pp.pln_id)           " &
                         "                                  JOIN cobra_allowed_plan_types    acp      ON (acp.pln_typ_id = pln.pln_typ_id)  " &
                         "                              WHERE                                       " &
                         "                                  pp.pty_id = l_recipient_pty_id)         " &
                         "                                  , 0, 'NO'                               " &
                         "                                  , 'YES'                                 " &
                         "                          )   cobra_plan                                  " &
                         "                      INTO                                                " &
                         "                          l_cobra_plan                                    " &
                         "                  FROM                                                    " &
                         "                      DUAL ;                                              " &
                         "          IF  l_print_status != 'I'  AND l_cobra_plan = 'YES' THEN        " &
                         "          /*  Create a Batch */                                           " &
                         "                  INSERT INTO report_batch_print (rep_bat_prn_id          " &
                         "                      , rep_bat_name                                      " &
                         "                      , key_id)                                           " &
                         "                      VALUES(l_seq                                        " &
                         "                      , l_cbr_let_code                                    " &
                         "                      , l_cbr_out_id) ;                                   " &
                         "          IF l_print_status = 'S' THEN                                    " &
                         "          /*  :cobra_outbound_letters.print_status := 'P' ;   */          " &
                         "                  UPDATE cobra_outbound_letters SET print_status = 'P' , printed_date = sysdate  " &
                         "                  WHERE cbr_out_id = l_cbr_out_id;                        " &
                         "          END IF ;                                                        " &
                         "      END IF ;                                                            " &
                         "  END LOOP ;                                                              " &
                         " /*  Save changes */                                                      " &
                         "  COMMIT ;                                                                " &
                         "   :P_MESSAGE := 'SUCCESS' ;                                              " &
                         "   :P_REP_BAT_ID := l_seq ;                                               " &
                         "  EXCEPTION                                                               " &
                         "      WHEN OTHERS THEN                                                    " &
                         "      :P_MESSAGE := 'Problem in printing letter - ' || SQLERRM ;          " &
                         " ROLLBACK ;                                                               " &
                         "  END ;                                                                   "
            con.Open()
            cmd = New OracleCommand(PrintQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_seq = New OracleParameter("P_REP_BAT_ID", OracleType.Char, 120)
            ErrMsg.Direction = Data.ParameterDirection.Output
            l_seq.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_seq)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_seq.Value = l_seq.Value.ToString().Trim()

            PrintGridQuery = "      SELECT                                      " &
                             "          DISTINCT clt.rdf_name   rdf_name        " &
                             "          , rbp.rep_bat_name      batchname       " &
                             "          , clt.description       description     " &
                             "          , rbp.rep_bat_prn_id    BatchID         " &
                             "          , clt.calling_type      CallingType     " &
                             "          , clt.trdx_name         TrdxName        " &
                             "      FROM                                        " &
                             "          report_batch_print rbp                  " &
                             "          JOIN  cobra_letter_types clt ON (clt.cbr_let_code = rbp.rep_bat_name) " &
                             "      WHERE                                       " &
                             "          rbp.rep_bat_prn_id = " & l_seq.Value

            cmd = New OracleCommand(PrintGridQuery, con)
            cmd.CommandType = Data.CommandType.Text
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_PrintOutboundLetter = New PrintOutboundLettersClassDefn
                l_PrintOutboundLetter.BatchID = dr("BatchID").ToString
                l_PrintOutboundLetter.batchname = dr("batchname").ToString
                l_PrintOutboundLetter.description = dr("description").ToString
                l_PrintOutboundLetter.rdf_name = dr("rdf_name").ToString
                l_PrintOutboundLetter.CallingType = dr("CallingType").ToString
                l_PrintOutboundLetter.TrdxName = dr("TrdxName").ToString
                l_PrintOutboundLetter.ErrMsg = "SUCCESS"
                PrintOutboundLetter.Add(l_PrintOutboundLetter)
            Next

        Catch ex As Exception
            l_PrintOutboundLetter = New PrintOutboundLettersClassDefn
            l_PrintOutboundLetter.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PrintOutboundLetter.Add(l_PrintOutboundLetter)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PrintOutboundLetter
    End Function

    Public Class PrintOutboundLettersClassDefn
        Private _BatchID As Int32
        Private _rdf_name As String
        Private _batchname As String
        Private _description As String
        Private _CallingType As String
        Private _TrdxName As String
        Private _ErrMsg As String

        Public Property BatchID As Int32
            Get
                Return _BatchID
            End Get
            Set(ByVal value As Int32)
                If Me._BatchID <> value Then
                    Me._BatchID = value
                End If
            End Set
        End Property

        Public Property rdf_name As String
            Get
                Return Me._rdf_name
            End Get
            Set(ByVal value As String)
                If Me._rdf_name <> value Then
                    Me._rdf_name = value
                End If
            End Set
        End Property

        Public Property batchname As String
            Get
                Return Me._batchname
            End Get
            Set(ByVal value As String)
                If Me._batchname <> value Then
                    Me._batchname = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property CallingType As String
            Get
                Return Me._CallingType
            End Get
            Set(ByVal value As String)
                If Me._CallingType <> value Then
                    Me._CallingType = value
                End If
            End Set
        End Property
        Public Property TrdxName As String
            Get
                Return Me._TrdxName
            End Get
            Set(ByVal value As String)
                If Me._TrdxName <> value Then
                    Me._TrdxName = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReportParam(ByVal cbr_out_ID As String, ByVal CobraPlan As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_constr As New ConnString
        Dim l_rdf_name As String = ""
        Dim rep_bat_name As String = ""
        Dim l_seq As String = ""
        Dim inCobraFlag As String = ""
        Dim return_list(3) As String
        Dim result As String = "SUCCESS"
        Dim RdfName As String = ""
        Dim CallingType, TrdxName As String
        Dim dr As OracleDataReader
        If cbr_out_ID <> "" And CobraPlan <> "" Then

            Try
                con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                con.Open()
                RdfName = " SELECT cobra_pkg.get_cobra_rdf_name ( " & cbr_out_ID & " ) FROM DUAL "
                cmd = New OracleCommand(RdfName, con)
                return_list(1) = cmd.ExecuteScalar()


                RdfName = "     SELECT                                      " &
                           "          clt.calling_type        CallingType   " &
                          "          , clt.trdx_name          TrdxName      " &
                          "      FROM                                       " &
                          "          cobra_letter_types	clt                 " &
                          "          JOIN	cobra_outbound_letters 	col	ON(clt.cbr_let_id = col.cbr_let_id)     " &
                          "      WHERE                                      " &
                          "            col.cbr_out_id = " & cbr_out_ID

                cmd = New OracleCommand(RdfName, con)
                dr = cmd.ExecuteReader
                dr.Read()
                CallingType = dr("CallingType").ToString
                TrdxName = dr("TrdxName").ToString
                result = String.Format("{0}|{1}|{2}|{3}|{4}", "SUCCESS", return_list(1), cbr_out_ID, CallingType, TrdxName)

            Catch ex As Exception
                return_list(0) = ex.Message.ToString.Replace("""", "'")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim report As New wsBackStage
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraCreateEmployees(ByVal grp_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CobraCreateEmployees)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CobraCreateEmployees As New System.Collections.Generic.List(Of CobraCreateEmployees)
        Dim l_CobraCreateEmployees As New CobraCreateEmployees
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CobraCreateEmployees.ErrMsg = "Session Expired"
            CobraCreateEmployees.Add(l_CobraCreateEmployees)
            Return CobraCreateEmployees
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "birth_date" Or expression.FieldName = "hire_date" Or expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "hire_date DESC,termination_date DESC", sortExpression)
        Try
            query = "    SELECT * FROM (                                                                            " &
                    "       SELECT                                                                                  " &
                    "           p.pty_id                    pty_id                                                  " &
                    "           , gi.grp_id                 grp_id                                                  " &
                    "           , gi.grp_ins_id             grp_ins_id                                              " &
                    "           , p.fid_ssn                 fid_ssn                                                 " &
                    "           , p.member_id               member_id                                               " &
                    "           , p.name                    name                                                    " &
                    "           , p.first_name              first_name                                              " &
                    "           , p.birth_date              birth_date                                              " &
                    "           , gi.cobra_flag             cobra_flag                                              " &
                    "           , gi.hire_date              hire_date                                               " &
                    "           , gi.termination_date       termination_date                                        " &
                    "           , ete.event_code            event_code                                              " &
                    "       FROM                                                                                    " &
                    "           group_insured                   gi                                                  " &
                    "           JOIN        parties             p   ON (p.pty_id = gi.pty_id)                       " &
                    "           LEFT JOIN   enroll_term_events  ete ON (ete.enr_trm_evt_id = gi.enr_trm_evt_id))    " &
                    "   WHERE  grp_id = " & grp_id & l_filterExp.ToUpper & sortExpression




            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CobraCreateEmployees = New CobraCreateEmployees
                l_CobraCreateEmployees.pty_id = dr("pty_id").ToString
                l_CobraCreateEmployees.grp_ins_id = dr("grp_ins_id").ToString
                l_CobraCreateEmployees.fid_ssn = dr("fid_ssn").ToString
                l_CobraCreateEmployees.member_id = dr("member_id").ToString
                l_CobraCreateEmployees.name = dr("name").ToString
                l_CobraCreateEmployees.cobra_flag = (dr("cobra_flag").ToString = "Y")
                l_CobraCreateEmployees.event_code = dr("event_code").ToString
                l_CobraCreateEmployees.first_name = dr("first_name").ToString
                l_CobraCreateEmployees.birth_date = Format(dr("birth_date"), "MM-dd-yyyy")
                l_CobraCreateEmployees.hire_date = Format(dr("hire_date"), "MM-dd-yyyy")
                If dr("termination_date").ToString <> "" Then
                    l_CobraCreateEmployees.termination_date = Format(dr("termination_date"), "MM-dd-yyyy")
                Else
                    l_CobraCreateEmployees.termination_date = ""
                End If
                l_CobraCreateEmployees.ErrMsg = "SUCCESS"
                CobraCreateEmployees.Add(l_CobraCreateEmployees)
            Next

        Catch ex As Exception
            l_CobraCreateEmployees = New CobraCreateEmployees
            l_CobraCreateEmployees.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CobraCreateEmployees.Add(l_CobraCreateEmployees)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CobraCreateEmployees
    End Function

    Public Class CobraCreateEmployees
        Private _pty_id As Int32
        Private _grp_ins_id As Int32
        Private _fid_ssn As String
        Private _member_id As String
        Private _name As String
        Private _first_name As String
        Private _birth_date As String
        Private _cobra_flag As Boolean
        Private _hire_date As String
        Private _termination_date As String
        Private _event_code As String
        Private _ErrMsg As String

        Public Property pty_id As Int32
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As Int32)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property grp_ins_id As Int32
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property first_name As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property birth_date As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property

        Public Property cobra_flag As Boolean
            Get
                Return Me._cobra_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property

        Public Property hire_date As String
            Get
                Return Me._hire_date
            End Get
            Set(ByVal value As String)
                If Me._hire_date <> value Then
                    Me._hire_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property event_code As String
            Get
                Return Me._event_code
            End Get
            Set(ByVal value As String)
                If Me._event_code <> value Then
                    Me._event_code = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraCreateDependants(ByVal pty_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CobraCreateDependants)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CobraCreateDependants As New System.Collections.Generic.List(Of CobraCreateDependants)
        Dim l_CobraCreateDependants As New CobraCreateDependants
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CobraCreateDependants.ErrMsg = "Session Expired"
            CobraCreateDependants.Add(l_CobraCreateDependants)
            Return CobraCreateDependants
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "birth_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " name , first_name ", sortExpression)
        Try
            query = "    SELECT * FROM (                                                                            " &
                    "           SELECT                                                                              " &
                    "               pr.pty_rel_id           pty_rel_id                                              " &
                    "               ,pr.principal_pty_id    principal_pty_id                                        " &
                    "               , p.fid_ssn             fid_ssn                                                 " &
                    "               , p.member_id           member_id                                               " &
                    "               , p.name                name                                                    " &
                    " 	            , p.first_name          first_name                                              " &
                    " 	            , p.birth_date          birth_date                                              " &
                    " 	            , rt.rel_code           rel_code                                                " &
                    "           FROM                                                                                " &
                    "               party_relationships         pr                                                  " &
                    "               JOIN    relationship_types  rt  ON ( rt.rel_typ_id = pr.rel_typ_id )            " &
                    "               JOIN    parties             p   ON ( p.pty_id = pr.related_pty_id ))            " &
                    "   WHERE  principal_pty_id = " & pty_id & l_filterExp.ToUpper & sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CobraCreateDependants = New CobraCreateDependants
                l_CobraCreateDependants.pty_rel_id = dr("pty_rel_id").ToString
                l_CobraCreateDependants.fid_ssn = dr("fid_ssn").ToString
                l_CobraCreateDependants.member_id = dr("member_id").ToString
                l_CobraCreateDependants.name = dr("name").ToString
                l_CobraCreateDependants.first_name = dr("first_name").ToString
                If dr("birth_date").ToString <> "" Then
                    l_CobraCreateDependants.birth_date = Format(dr("birth_date"), "MM-dd-yyyy")
                Else
                    l_CobraCreateDependants.birth_date = ""
                End If
                l_CobraCreateDependants.rel_code = dr("rel_code").ToString
                l_CobraCreateDependants.ErrMsg = "SUCCESS"
                CobraCreateDependants.Add(l_CobraCreateDependants)
            Next

        Catch ex As Exception
            l_CobraCreateDependants = New CobraCreateDependants
            l_CobraCreateDependants.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CobraCreateDependants.Add(l_CobraCreateDependants)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CobraCreateDependants
    End Function

    Public Class CobraCreateDependants
        Private _pty_rel_id As Int32
        Private _fid_ssn As String
        Private _member_id As String
        Private _name As String
        Private _first_name As String
        Private _birth_date As String
        Private _rel_code As String
        Private _ErrMsg As String

        Public Property pty_rel_id As Int32
            Get
                Return Me._pty_rel_id
            End Get
            Set(ByVal value As Int32)
                If Me._pty_rel_id <> value Then
                    Me._pty_rel_id = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property first_name As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property birth_date As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property

        Public Property rel_code As String
            Get
                Return Me._rel_code
            End Get
            Set(ByVal value As String)
                If Me._rel_code <> value Then
                    Me._rel_code = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOfferedPlans(ByVal cbr_out_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetOfferedPlansClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetOfferedPlansClass As New System.Collections.Generic.List(Of GetOfferedPlansClass)
        Dim l_GetOfferedPlansClass As New GetOfferedPlansClass
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetOfferedPlansClass.ErrMsg = "Session Expired"
            GetOfferedPlansClass.Add(l_GetOfferedPlansClass)
            Return GetOfferedPlansClass
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "eff_date" Or expression.FieldName = "term_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next


        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " eff_date DESC, plan_num ", sortExpression)

        Try
            query = " SELECT * FROM (                                                                           " &
                    "       SELECT                                                                              " &
                    "           cpo.cbr_ofr_id          cbr_ofr_id                                              " &
                    "           ,cpo.cbr_out_id         cbr_out_id                                              " &
                    "           , cpo.effective_date    eff_date                                                " &
                    "           , cpo.termination_date  term_date                                               " &
                    "           , cpo.rep_loc_id        rep_loc_id                                              " &
                    "           , rl.cobra_flag         cobra_flag                                              " &
                    "           , rl.rep_loc_code       rep_loc_code                                            " &
                    "           , ct.cvg_typ_code       cvg_typ_code                                            " &
                    "           , p.pln_num             plan_num                                                " &
                    "           , p.pln_id              pln_id                                                  " &
                    "       FROM                                                                                " &
                    "           cobra_plan_offers               cpo                                             " &
                    "           JOIN reporting_locations	    rl	ON ( cpo.rep_loc_id = rl.rep_loc_id )       " &
                    "           JOIN plan_participant_coverages	ppc	ON ( cpo.prt_cvg_id = ppc.prt_cvg_id )      " &
                    "           JOIN plan_coverage_types	    pct	ON ( ppc.pln_cvg_id = pct.pln_cvg_id )      " &
                    " 	        JOIN coverage_types		        ct	ON ( pct.cvg_typ_id = ct.cvg_typ_id )       " &
                    " 	        JOIN plans			            p	ON ( cpo.pln_id = p.pln_id )                " &
                    "  ) WHERE cbr_out_id = " & cbr_out_id & l_filterExp.ToUpper & sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetOfferedPlansClass = New GetOfferedPlansClass
                l_GetOfferedPlansClass.cbr_ofr_id = dr("cbr_ofr_id").ToString
                l_GetOfferedPlansClass.rep_loc_id = dr("rep_loc_id").ToString
                l_GetOfferedPlansClass.pln_id = dr("pln_id").ToString
                l_GetOfferedPlansClass.plan_num = dr("plan_num").ToString
                l_GetOfferedPlansClass.cvg_typ_code = dr("cvg_typ_code").ToString
                l_GetOfferedPlansClass.eff_date = Format(dr("eff_date"), "MM-dd-yyyy")
                l_GetOfferedPlansClass.term_date = Format(dr("term_date"), "MM-dd-yyyy")
                l_GetOfferedPlansClass.cobra_flag = (dr("cobra_flag").ToString = "Y")
                l_GetOfferedPlansClass.rep_loc_code = dr("rep_loc_code").ToString
                l_GetOfferedPlansClass.ErrMsg = "SUCCESS"
                GetOfferedPlansClass.Add(l_GetOfferedPlansClass)
            Next

        Catch ex As Exception
            l_GetOfferedPlansClass = New GetOfferedPlansClass
            l_GetOfferedPlansClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetOfferedPlansClass.Add(l_GetOfferedPlansClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetOfferedPlansClass
    End Function

    Public Class GetOfferedPlansClass
        Private _cbr_ofr_id As Int32
        Private _pln_id As Int32
        Private _rep_loc_id As Int32
        Private _plan_num As String
        Private _cvg_typ_code As String
        Private _eff_date As String
        Private _term_date As String
        Private _cobra_flag As Boolean
        Private _rep_loc_code As String
        Private _ErrMsg As String

        Public Property cbr_ofr_id As Int32
            Get
                Return _cbr_ofr_id
            End Get
            Set(ByVal value As Int32)
                If Me._cbr_ofr_id <> value Then
                    Me._cbr_ofr_id = value
                End If
            End Set
        End Property

        Public Property pln_id As Int32
            Get
                Return _pln_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_id <> value Then
                    Me._pln_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_id As Int32
            Get
                Return _rep_loc_id
            End Get
            Set(ByVal value As Int32)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property plan_num As String
            Get
                Return Me._plan_num
            End Get
            Set(ByVal value As String)
                If Me._plan_num <> value Then
                    Me._plan_num = value
                End If
            End Set
        End Property

        Public Property cvg_typ_code As String
            Get
                Return Me._cvg_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_code <> value Then
                    Me._cvg_typ_code = value
                End If
            End Set
        End Property

        Public Property eff_date As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property

        Public Property term_date As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property cobra_flag As Boolean
            Get
                Return Me._cobra_flag
            End Get
            Set(ByVal value As Boolean)
                If Me._cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property

        Public Property rep_loc_code As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRates(ByVal cbr_ofr_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetRatesClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetRatesClass As New System.Collections.Generic.List(Of GetRatesClass)
        Dim l_GetRatesClass As New GetRatesClass
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetRatesClass.ErrMsg = "Session Expired"
            GetRatesClass.Add(l_GetRatesClass)
            Return GetRatesClass
        End If

        For Each expression As GridFilterExpression In filterExpression

            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " disp_order ", sortExpression)

        Try
            query = " SELECT * FROM (                                                                           " &
                    "       SELECT                                                                              " &
                    "           cpr.cbr_rte_id      cbr_rte_id                                                  " &
                    "           ,cpr.cbr_ofr_id     cbr_ofr_id                                                  " &
                    "           , cpr.rate          rate                                                        " &
                    "           , cpr.disp_order    disp_order                                                  " &
                    "           , cpr.cvg_typ_id    cvg_typ_id                                                  " &
                    "           , ct.cvg_typ_code   cvg_typ_code                                                " &
                    "       FROM                                                                                " &
                    "           cobra_plan_rates    cpr                                                         " &
                    "           JOIN coverage_types	ct	ON ( cpr.cvg_typ_id = ct.cvg_typ_id )                   " &
                    "  ) WHERE cbr_ofr_id = " & cbr_ofr_id & l_filterExp.ToUpper & sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetRatesClass = New GetRatesClass
                l_GetRatesClass.cbr_rte_id = dr("cbr_rte_id").ToString
                l_GetRatesClass.cvg_typ_id = dr("cvg_typ_id").ToString
                l_GetRatesClass.rate = String.Format("{0:n2}", dr("rate"))
                l_GetRatesClass.disp_order = dr("disp_order").ToString
                l_GetRatesClass.cvg_typ_code = dr("cvg_typ_code").ToString
                l_GetRatesClass.ErrMsg = "SUCCESS"
                GetRatesClass.Add(l_GetRatesClass)
            Next

        Catch ex As Exception
            l_GetRatesClass = New GetRatesClass
            l_GetRatesClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetRatesClass.Add(l_GetRatesClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetRatesClass
    End Function

    Public Class GetRatesClass
        Private _cbr_rte_id As Int32
        Private _cvg_typ_id As Int32
        Private _rate As String
        Private _disp_order As String
        Private _cvg_typ_code As String
        Private _ErrMsg As String

        Public Property cbr_rte_id As Int32
            Get
                Return _cbr_rte_id
            End Get
            Set(ByVal value As Int32)
                If Me._cbr_rte_id <> value Then
                    Me._cbr_rte_id = value
                End If
            End Set
        End Property

        Public Property cvg_typ_id As Int32
            Get
                Return _cvg_typ_id
            End Get
            Set(ByVal value As Int32)
                If Me._cvg_typ_id <> value Then
                    Me._cvg_typ_id = value
                End If
            End Set
        End Property

        Public Property rate As String
            Get
                Return Me._rate
            End Get
            Set(ByVal value As String)
                If Me._rate <> value Then
                    Me._rate = value
                End If
            End Set
        End Property

        Public Property disp_order As String
            Get
                Return Me._disp_order
            End Get
            Set(ByVal value As String)
                If Me._disp_order <> value Then
                    Me._disp_order = value
                End If
            End Set
        End Property

        Public Property cvg_typ_code As String
            Get
                Return Me._cvg_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cvg_typ_code <> value Then
                    Me._cvg_typ_code = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function CreateCobraLetter(ByVal grp_ins_id_list As String, ByVal pty_rel_id_list As String, ByVal EMP_GRP_INS_ID As String, ByVal EMP_PTY_ID As String, ByVal eventDate As String, ByVal eventCode As String, ByVal LetterCreation As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " DECLARE                                                           " &
                    "       l_prev_rec      NUMBER ;                                    " &
                    "       l_prt_pty_id    NUMBER := 0  ;                              " &
                    "       l_pln_prt_id    plan_participants.pln_prt_id%type := Null;  " &
                    " BEGIN                                                             " &
                    "       FOR pty_rec IN (                                            " &
                    "           SELECT grp_ins_id, pty_id FROM group_insured WHERE grp_ins_id IN (" & grp_ins_id_list & ") " &
                    "       )                                                                       " &
                    "       LOOP                                                                    " &
                    "           BEGIN                                                               " &
                    "               cobra_pkg.sch_cobra_letter(p_grp_ins_id => pty_rec.grp_ins_id   " &
                    "               , p_pln_prt_id => NULL                                          " &
                    "               , p_event_code => :P_EVENT_CODE                                 " &
                    "               , p_event_date => :P_EVENT_DATE);                               " &
                    "           EXCEPTION                                                           " &
                    "           WHEN OTHERS THEN                                                    " &
                    "               :P_MESSAGE := SQLERRM ;                                         " &
                    "               ROLLBACK ;                                                      " &
                    "               RETURN ;                                                        " &
                    "           END ;                                                               " &
                    "       /* -- Generate dependent letters only when when options 'FAMILY'   */   " &
                    "       IF '" & LetterCreation & "' = 'EF'                                      " &
                    "           THEN                                                                " &
                    "           /* -- Create letters for SPOUSE only.  */                           " &
                    "           FOR rec IN (                                                        " &
                    "               SELECT                                                          " &
                    "                   pp.pty_id, max(pp.pln_prt_id) pp_pln_prt_id                 " &
                    "               FROM                                                            " &
                    "                   Plan_participants       pp                                  " &
                    "                   ,Party_relationships    pr                                  " &
                    "                   ,relationship_types     rt                                  " &
                    "               WHERE                                                           " &
                    "                   pr.principal_pty_id = pty_rec.pty_id                        " &
                    "                   AND pp.pty_id = pr.RELATED_PTY_ID                           " &
                    "                   AND rt.rel_typ_id = pr.rel_typ_id                           " &
                    "                   AND rt.rel_code ='SPOUSE'                                   " &
                    "                   AND cobra_pkg.cobra_allowed_plan(pp.pln_id) = ecs_pkg.const_true  " &
                    "               GROUP BY                                                        " &
                    "                   pp.pty_id                                                   " &
                    "           )                                                                   " &
                    "           LOOP                                                                " &
                    "           IF l_prt_pty_id <> rec.pty_id THEN                                  " &
                    "               /* -- qms$forms_errors.push(   'rec.pp_pln_prt_id' ||rec.pp_pln_prt_id ); */        " &
                    "               /*  --Check if the party has any cobra allowd plans, unless let user massage  */    " &
                    "               IF  rec.pp_pln_prt_id IS NOT NULL                               " &
                    "                   THEN                                                        " &
                    "                   BEGIN                                                       " &
                    "                       cobra_pkg.sch_cobra_letter(                             " &
                    "                       p_grp_ins_id => pty_rec.grp_ins_id                      " &
                    "                       , p_pln_prt_id => rec.pp_pln_prt_id                     " &
                    "                       , p_event_code => :P_EVENT_CODE                         " &
                    "                       , p_event_date => :P_EVENT_DATE);                       " &
                    "                   EXCEPTION                                                   " &
                    "                   WHEN OTHERS THEN                                            " &
                    "                       :P_MESSAGE := SQLERRM ;                                 " &
                    "                       ROLLBACK ;                                              " &
                    "                       RETURN ;                                                " &
                    "                   END ;                                                       " &
                    "               END IF;                                                         " &
                    "               ELSE                                                            " &
                    "                   l_prt_pty_id  :=  rec.pty_id   ;                            " &
                    "               END IF;                                                         " &
                    "           END LOOP ;                                                          " &
                    "       END IF;                                                                 " &
                    "       END LOOP ;                                                              " &
                    "       /* -- Check if event code is for dependent  */                          " &
                    "       IF '" & LetterCreation & "' = 'EE' THEN                                 " &
                    "           FOR pty_rel_rec IN (                                                " &
                    "               SELECT pr.principal_pty_id, pr.related_pty_id, p.fid_ssn FROM party_relationships pr JOIN parties p ON (p.pty_id = pr.related_pty_id) WHERE pr.pty_rel_id IN (" & pty_rel_id_list & ") " &
                    "           )                                                                   " &
                    "           LOOP                                                                " &
                    "               /* --Be sure the dependants are belong to the correct the insured  person  */   " &
                    "               IF ( :P_EMP_PTY_ID = pty_rel_rec.principal_pty_id)              " &
                    "                   THEN                                                        " &
                    "                   /* --Make sure if the dependent person is in correct group insured. */      " &
                    "                   /* COBRA_FLAG value is copied from Employee to Dependant, hence the values are same all the same */ " &
                    "                   /* Therefore, removing the following IF condition */        " &
                    "                   /*IF ((:P_COBRA_FLAG = 'Y' AND :P_COBRA_FLAG ='Y') OR (:P_COBRA_FLAG  = 'N' AND :P_COBRA_FLAG ='N') ) THEN*/ " &
                    "                   /* --Get the pln_prt_id for the given depedant and cobra allowed plans */   " &
                    "                   /* --Consider  the latest pln_prt id -- Peru --12/30/2008 */                " &
                    "                   FOR rec IN (                                                " &
                    "                       SELECT                                                  " &
                    "                           max(pln_prt_id)  pln_prt_id                         " &
                    "                       FROM                                                    " &
                    "                           Plan_participants                                   " &
                    "                       WHERE                                                   " &
                    "                           pty_id = pty_rel_rec.related_pty_id                 " &
                    "                           AND cobra_pkg.cobra_allowed_plan(pln_id) = ecs_pkg.const_true " &
                    "                           /* -- ORDER BY effective_date DESC */               " &
                    "                   )                                                           " &
                    "                   LOOP                                                        " &
                    "                       l_pln_prt_id  := rec.pln_prt_id ;                       " &
                    "           END LOOP ;                                                          " &
                    "           /* --Check if the party has any cobra allowd plans, unless let user massage */ " &
                    "           IF l_pln_prt_id IS NOT NULL                                         " &
                    "               THEN                                                            " &
                    "               BEGIN                                                           " &
                    "                   cobra_pkg.sch_cobra_letter(p_grp_ins_id => :P_EMP_GRP_INS_ID" &
                    "                   , p_pln_prt_id => l_pln_prt_id                              " &
                    "                   , p_event_code => :P_EVENT_CODE                             " &
                    "                   , p_event_date => :P_EVENT_DATE);                           " &
                    "               EXCEPTION                                                       " &
                    "               WHEN OTHERS THEN                                                " &
                    "                   :P_MESSAGE := SQLERRM ;                                     " &
                    "                   ROLLBACK ;                                                  " &
                    "                   RETURN ;                                                    " &
                    "           END ;                                                               " &
                    "           ELSE                                                                " &
                    "               :P_MESSAGE := 'No Cobra allowed plans for the ssn: ' || pty_rel_rec.fid_ssn ;               " &
                    "               ROLLBACK ;                                                      " &
                    "               RETURN ;                                                        " &
                    "           END IF;                                                             " &
                    "           /*ELSE*/                                                            " &
                    "           /*:P_MESSAGE := 'Wrong Dependant Selection for SSN: ' || pty_rel_rec.fid_ssn ;*/                " &
                    "           /*END IF;*/                                                         " &
                    "       ELSE                                                                    " &
                    "           :P_MESSAGE :='Wrong Dependant and Employee selection for the SSN: ' || pty_rel_rec.fid_ssn ;    " &
                    "           ROLLBACK ;                                                          " &
                    "           RETURN ;                                                            " &
                    "       END IF;                                                                 " &
                    "   END LOOP ;                                                                  " &
                    " END IF;                                                                       " &
                    " COMMIT ;                                                                      " &
                    "   /* --qms$forms_errors.push('Letters Scheduled for the selected members') ; */ " &
                    "   :P_MESSAGE :='SUCCESS';                                                     " &
                    " EXCEPTION                                                                     " &
                    " WHEN OTHERS THEN                                                              " &
                    "   :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ;                       " &
                    "   ROLLBACK ;                                                                  " &
                    " END;                                                                          "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_EMP_PTY_ID", OracleType.Number, 10).Value = EMP_PTY_ID
            cmd.Parameters.Add("P_EMP_GRP_INS_ID", OracleType.Number, 10).Value = EMP_GRP_INS_ID
            If eventDate <> "" Then
                cmd.Parameters.Add("P_EVENT_DATE", OracleType.DateTime).Value = CDate(eventDate)
            Else
                cmd.Parameters.Add("P_EVENT_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_EVENT_CODE", OracleType.VarChar, 10).Value = eventCode

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()

            If msg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + msg.Value.ToString
            Else
                result = "SUCCESS|Letters Scheduled for the selected members"
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageOfferedPlans(ByVal mode As String, ByVal cbr_ofr_id As String, ByVal effDate As String, ByVal termDate As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " BEGIN                                                                                     " &
                    "       IF :P_MODE = 'UPDATE' THEN                                                          " &
                    "           UPDATE                                                                          " &
                    "               cobra_plan_offers                                                           " &
                    "           SET                                                                             " &
                    "               effective_date = :P_EFFECTIVE_DATE                                          " &
                    "               , termination_date = :P_TERMINATION_DATE                                    " &
                    "           WHERE                                                                           " &
                    "               cbr_ofr_id = :P_CBR_OFR_ID ;                                                " &
                    " 	    ELSIF :P_MODE = 'DELETE' THEN                                                       " &
                    "           DELETE FROM cobra_plan_offers WHERE cbr_ofr_id = :P_CBR_OFR_ID ;                " &
                    "       END IF ;                                                                            " &
                    " :P_MESSAGE := 'SUCCESS' ;                                                                 " &
                    " Exception                                                                                 " &
                    "   WHEN OTHERS THEN                                                                        " &
                    " 		:P_MESSAGE := 'PROBLEM IN UPDATING/DELETING COBRA OFFERED PLANS - ' || SQLERRM ;    " &
                    "       ROLLBACK ;                                                                          " &
                    " END ;                                                                                     "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(effDate <> "", effDate, DBNull.Value)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(termDate <> "", termDate, DBNull.Value)
            cmd.Parameters.Add("P_CBR_OFR_ID", OracleType.Number, 10).Value = cbr_ofr_id
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()

            If msg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + cbr_ofr_id.ToString
            Else
                result = "ERROR|" + msg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ProcessOutboundLetters(ByVal l_select_all As String, ByVal l_selEmployee As String, ByVal printStatus As String, ByVal grp_id As String, ByVal filterExpression As List(Of GridFilterExpression)) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim l_filterExp As String = "", filterExpVal As String = ""
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        If l_selEmployee = "" Then
            l_selEmployee = "0"
        End If

        If printStatus <> "" Then
            If printStatus = "P" Then
                ''commented by Saranya. A
                ''l_filterExp = l_filterExp + " print_status = '" & printStatus & "' AND TRUNC(printed_date) BETWEEN TRUNC(ADD_MONTHS (SYSDATE, - 6)) AND TRUNC(SYSDATE) "
                l_filterExp = l_filterExp + " print_status = '" & printStatus & "' "
            ElseIf printStatus = "All" Then
                If grp_id <> "" Then
                    l_filterExp = IIf(l_filterExp = "", "", l_filterExp + " AND ") + "grp_id = " & grp_id
                End If
            Else
                l_filterExp = l_filterExp + " print_status = '" & printStatus & "' "
            End If
        End If

        If printStatus <> "All" And grp_id <> "" Then
            l_filterExp = IIf(l_filterExp = "", "", l_filterExp + " AND ") + "grp_id = " & grp_id
        End If

        If l_filterExp <> "" Then
            l_filterExp = " AND " & l_filterExp
        End If

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "event_date" Or expression.FieldName = "scheduled_date" Or expression.FieldName = "printed_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        Try
            Dim ProcessLetter As String = " DECLARE " &
                                          "         l_cursor		    SYS_REFCURSOR ;         " &
                                          "         l_cobra_plan	    VARCHAR2(3) := NULL ;   " &
                                          "         l_recipient_pty_id 	NUMBER ;                " &
                                          "         l_cbr_out_id	    NUMBER ;                " &
                                          "         l_cnt		        NUMBER := 0 ;           " &
                                          "         l_err_cnt	        NUMBER := 0 ;           " &
                                          "         l_err_point	        NUMBER := 0 ;           " &
                                          "         l_ssn               VARCHAR2(12) := NULL ;  " &
                                          "         l_emp_name          VARCHAR2(50) := NULL ;  " &
                                          "         l_msg	            VARCHAR2(4000) := NULL ;" &
                                          "         l_grp_ins_id        NUMBER;                 " &
                                          "         l_cbr_let_code      VARCHAR2(100) ;         " &
                                          "         l_warn_cnt	        NUMBER := 0 ;           " &
                                          "         l_event_date	    DATE ;                  " &
                                          " BEGIN                                               " &
                                          "         l_err_point := 1 ;                          " &
                                          "         OPEN l_cursor FOR                           " &
                                          "         SELECT                                      " &
                                          "             cbr_out_id                              " &
                                          "             , recipient_pty_id                      " &
                                          "             , grp_ins_id                            " &
                                          "             , (SELECT cty.cbr_let_code FROM cobra_letter_types cty WHERE cty.cbr_let_id = colr.cbr_let_id) cbr_let_code  " &
                                          "         FROM                                        " &
                                          "             cobra_outbound_letters colr             " &
                                          "         WHERE                                       " &
                                          "             cbr_out_id IN (" & l_selEmployee & ")   " &
                                          "             AND :P_SELECT_ALL = 'N'                 " &
                                          "             AND colr.print_status = 'I'             " &
                                          "         UNION ALL                                   " &
                                          "         SELECT                                      " &
                                          " 	        q.cbr_out_id                            " &
                                          "             , q.recipient_pty_id                    " &
                                          "             , q.grp_ins_id                          " &
                                          "             , q.cbr_let_code                        " &
                                          "         FROM                                        " &
                                          "             (                                       " &
                                          " 	        SELECT                                  " &
                                          " 		        col.cbr_out_id                      " &
                                          " 		        , col.recipient_pty_id              " &
                                          "                 , gi.grp_ins_id                     " &
                                          " 		        , p.fid_ssn                         " &
                                          " 		        , trim(p.name)                      " &
                                          " 			    || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix) )                         " &
                                          "                 || decode(p.first_name, null, '', ', ')                                         " &
                                          "                 || trim(p.first_name )                                                          " &
                                          "                 || DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial))	empname " &
                                          " 		        , col.print_status                                                              " &
                                          "                 , gi.grp_id                                                                     " &
                                          " 		        , (SELECT g.grp_num FROM groups g WHERE g.grp_id = gi.grp_id)   grp_num         " &
                                          " 		        , ete.event_code                                                                " &
                                          " 		        , clt.cbr_let_code                                                              " &
                                          " 		        , TRUNC(col.event_date)	            event_date                                  " &
                                          " 		        , TRUNC(col.scheduled_date)         scheduled_date                              " &
                                          " 		        , TRUNC(col.printed_date)         	printed_date                                " &
                                          " 		        , col.address_1                                                                 " &
                                          " 		        , col.address_2                                                                 " &
                                          " 		        , col.city                                                                      " &
                                          " 		        , col.state                                                                     " &
                                          " 		        , col.zip                                                                       " &
                                          "                 , p.member_id                                                                   " &
                                          " 	    FROM                                                                                    " &
                                          " 		cobra_outbound_letters	    col                                                         " &
                                          " 		JOIN cobra_letter_types     clt     ON (clt.cbr_let_id = col.cbr_let_id)                " &
                                          " 		JOIN parties	            p       ON (p.pty_id = col.recipient_pty_id)                " &
                                          " 		JOIN enroll_term_events     ete     ON (ete.enr_trm_evt_id = col.enr_trm_evt_id)        " &
                                          " 		JOIN group_insured          gi      ON (gi.grp_ins_id = col.grp_ins_id)                 " &
                                          "     ) q                                                                                         " &
                                          "     WHERE                                                                                       " &
                                          "         :P_SELECT_ALL = 'Y' " & l_filterExp & "                                                 " &
                                          "          AND q.print_status = 'I';                                                            " &
                                          "     LOOP                                                                                        " &
                                          "             l_err_point := 2 ;                                                                  " &
                                          "             FETCH l_cursor                                                                      " &
                                          "             INTO l_cbr_out_id, l_recipient_pty_id, l_grp_ins_id, l_cbr_let_code;                " &
                                          "             l_err_point := 3 ;                                                                  " &
                                          "             EXIT WHEN l_cursor% NOTFOUND ;                                                      " &
                                          "             l_err_point := 4 ;                                                                  " &
                                          "             /* delete the existing error */                                                     " &
                                          "             cobra_pkg.mng_cbr_out_let_err(P_CBR_OUT_ID => l_cbr_out_id) ;                       " &
                                          "             l_err_point := 5 ;                                                                  " &
                                          "             /* Get the Cobra Plan */                                                            " &
                                          "             SAVEPOINT process_record ;                                                          " &
                                          "             /* Process COBRA letter one by one */                                               " &
                                          "                 BEGIN                                                                           " &
                                          "                     IF l_cbr_let_code = 'COBRA_QUAL' THEN                                       " &
                                          "                         l_err_point := 6 ;                                                      " &
                                          "                         DELETE FROM cobra_plan_rates WHERE cbr_ofr_id IN                        " &
                                          "                             (SELECT cbr_ofr_id FROM cobra_plan_offers WHERE cbr_out_id = l_cbr_out_id) ;   " &
                                          "                         l_err_point := 7 ;                                                      " &
                                          "                         DELETE FROM cobra_plan_offers WHERE cbr_out_id = l_cbr_out_id ;         " &
                                          "                     END IF ;                                                                    " &
                                          "                     l_err_point := 8 ;                                                          " &
                                          "                     l_cnt := l_cnt + 1 ;                                                        " &
                                          "                     cobra_pkg.process_cbr_letters(p_cbr_out_id => l_cbr_out_id) ;               " &
                                          "                 EXCEPTION                                                                       " &
                                          "                     WHEN OTHERS THEN                                                            " &
                                          "                         ROLLBACK To process_record;                                             " &
                                          "                         l_err_point := 9 ;                                                      " &
                                          "                         cobra_pkg.mng_cbr_out_let_err                                           " &
                                          "                         (   					                                                " &
                                          "                             P_CBR_OUT_ID          => l_cbr_out_id                               " &
                                          "                             , P_ERROR_TYPE        => 'ERROR'                                    " &
                                          "                             , P_ERROR_DESCRIPTION => 'ERROR ' || l_err_point || ' IN PROCESS - ' || SQLERRM           " &
                                          "                         ) ;                                                                     " &
                                          "                 END ;                                                                           " &
                                          "         COMMIT ;                                                                                " &
                                          "     END LOOP ;                                                                                  " &
                                          "     l_err_point := 10 ;                                                                         " &
                                          "     SELECT COUNT(DISTINCT ecol.cbr_out_id) INTO l_err_cnt                                       " &
                                          "     FROM                                                                                        " &
                                          "         cbr_outbound_letter_errors  ecol                                                        " &
                                          " 		JOIN cobra_outbound_letters	col     ON (col.cbr_out_id = ecol.cbr_out_id)               " &
                                          " 		JOIN cobra_letter_types     clt     ON (clt.cbr_let_id = col.cbr_let_id)                " &
                                          " 		JOIN parties	            p       ON (p.pty_id = col.recipient_pty_id)                " &
                                          " 		JOIN enroll_term_events     ete     ON (ete.enr_trm_evt_id = col.enr_trm_evt_id)        " &
                                          " 		JOIN group_insured          gi      ON (gi.grp_ins_id = col.grp_ins_id)                 " &
                                          "     WHERE                                                                                       " &
                                          "         ((:P_SELECT_ALL = 'N' AND ecol.cbr_out_id IN (" & l_selEmployee & "))                   " &
                                          "         OR (:P_SELECT_ALL = 'Y' " & l_filterExp & "))                                           " &
                                          "         AND error_type = 'ERROR' ;                                                              " &
                                          "     SELECT COUNT(DISTINCT ecol.cbr_out_id) INTO l_warn_cnt                                      " &
                                          "     FROM                                                                                        " &
                                          "         cbr_outbound_letter_errors  ecol                                                        " &
                                          " 		JOIN cobra_outbound_letters	col     ON (col.cbr_out_id = ecol.cbr_out_id)               " &
                                          " 		JOIN cobra_letter_types     clt     ON (clt.cbr_let_id = col.cbr_let_id)                " &
                                          " 		JOIN parties	            p       ON (p.pty_id = col.recipient_pty_id)                " &
                                          " 		JOIN enroll_term_events     ete     ON (ete.enr_trm_evt_id = col.enr_trm_evt_id)        " &
                                          " 		JOIN group_insured          gi      ON (gi.grp_ins_id = col.grp_ins_id)                 " &
                                          "     WHERE                                                                                       " &
                                          "         ((:P_SELECT_ALL = 'N' AND ecol.cbr_out_id IN (" & l_selEmployee & "))                   " &
                                          "         OR (:P_SELECT_ALL = 'Y' " & l_filterExp & "))                                           " &
                                          "         AND error_type = 'WARN' ;                                                               " &
                                          "     l_cnt := l_cnt - l_err_cnt - l_warn_cnt ;                                                   " &
                                          "     :P_MESSAGE :=  'Successfully processed - ' || l_cnt || CHR(10) || 'Error Count - ' || l_err_cnt || CHR(10) || 'Warning Count- '|| l_warn_cnt ;     " &
                                          " EXCEPTION                                                                                       " &
                                          "     WHEN OTHERS THEN                                                                            " &
                                          "         :P_MESSAGE := 'Problem ' || l_err_point || ' in Processing - ' || SQLERRM ;             " &
                                          "         ROLLBACK ;                                                                              " &
                                          " END; "
            con.Open()
            cmd = New OracleCommand(ProcessLetter, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_SELECT_ALL", OracleType.VarChar, 1).Value = l_select_all
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()

            If msg.Value.ToString.Contains("Successfully processed") Then
                result = "SUCCESS|" + msg.Value.ToString
            Else
                result = "ERROR|" + msg.Value.ToString
            End If

        Catch ex As Exception
            Return "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCobraRatesCombo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_ConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = "   SELECT                                                                                                  " & _
                "       pln.pln_num pln_num                                                                                 " & _
                "       , pln.description  description                                                                      " & _
                "       , TO_CHAR (pln.effective_date, 'MM-DD-RRRR') effective_date                                         " & _
                "       , TO_CHAR(pln.termination_date, 'MM-DD-RRRR') termination_date                                      " & _
                "       , (select ct.cvg_typ_code from coverage_types ct where ct.cvg_typ_id = pct.cvg_typ_id )  coverage   " & _
                "       , cobra_pkg.get_cob_pln_cvg_rate (" & context("rec_pty_id") & "                                     " & _
                "       , '" & context("gender") & "'                                                                       " & _
                "       , pln.pln_id                                                                                        " & _
                "       , pln.effective_date                                                                                " & _
                "       , " & context("rep_loc_id") & "                                                                     " & _
                "       , pct.cvg_typ_id) rates                                                                             " & _
                "   FROM                                                                                                    " & _
                "       plan_coverage_types pct                                                                             " & _
                "       JOIN plans	        pln   ON ( pln.pln_id = pct.pln_id )                                            " & _
                "   WHERE                                                                                                   " & _
                "       EXISTS                                                                                              " & _
                "           (                                                                                               " & _
                "               SELECT                                                                                      " & _
                "                   1                                                                                       " & _
                "               FROM                                                                                        " & _
                "                   plans pl                                                                                " & _
                "                   , plan_types pt                                                                         " & _
                "                   ,  cobra_group_cvg_types cob                                                            " & _
                "                   ,  plan_funding_types pft                                                               " & _
                "                   , reporting_locations rep                                                               " & _
                "               WHERE                                                                                       " & _
                "                   pl.grp_id               =  " & context("grp_ins_id") & "                                " & _
                "                   and pl.pln_id           =  pct.pln_id                                                   " & _
                "                   and pl.pln_typ_id       = (select pln_typ_id from plans  where pln_id  = " & context("pln_id") & "  )    " & _
                "                   and pft.pln_fnd_id      =  pl.pln_fnd_id                                                " & _
                "                   and pct.cvg_typ_id      = " & context("cvg_typ_id") & "                                 " & _
                "                   and cob.cvg_typ_id      =  pct.cvg_typ_id                                               " & _
                "                   and rep.grp_id          =  pl.grp_id                                                    " & _
                "                   and rep.billable_flag  ='Y'                                                             " & _
                "                   and rep.BILL_REP_LOC_ID is not null                                                     " & _
                "           )                                                                                               " & _
                "   ORDER BY                                                                                                " & _
                "       pln.effective_date DESC                                                                             "

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = String.Format("{0:n2}", dtRow("rates"))
                itemData.Value = String.Format("{0:n2}", dtRow("rates"))
                itemData.Attributes("pln_num") = dtRow("pln_num").ToString
                itemData.Attributes("description") = dtRow("description").ToString
                itemData.Attributes("effective_date") = Format(dtRow("effective_date"), "MM-dd-yyyy")
                itemData.Attributes("termination_date") = Format(dtRow("termination_date"), "MM-dd-yyyy")
                itemData.Attributes("coverage") = dtRow("coverage").ToString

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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageRates(ByVal mode As String, ByVal cbr_rte_id As String, ByVal rate As String, ByVal disp_order As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " BEGIN                                                                                                 " & _
                    "       IF :P_MODE = 'UPDATE' THEN                                                                      " & _
                    "           UPDATE                                                                                      " & _
                    "               cobra_plan_rates                                                                        " & _
                    "           SET                                                                                         " & _
                    " 			    rate = :P_RATE                                                                          " & _
                    "               , disp_order = :P_DISP_ORDER                                                            " & _
                    "           WHERE                                                                                       " & _
                    "               cbr_rte_id = :P_CBR_RTE_ID ;                                                            " & _
                    " 	    ELSIF :P_MODE = 'DELETE' THEN                                                                   " & _
                    "           DELETE FROM cobra_plan_rates WHERE cbr_rte_id = :P_CBR_RTE_ID ;                             " & _
                    "       END IF ;                                                                                        " & _
                    " :P_MESSAGE := 'SUCCESS' ;                                                                             " & _
                    "   Exception                                                                                           " & _
                    "   WHEN OTHERS THEN                                                                                    " & _
                    " 		:P_MESSAGE := 'PROBLEM IN UPDATING/DELETING COBRA OFFERED COVERAGES AND RATES - ' || SQLERRM ;  " & _
                    " ROLLBACK ;                                                                                            " & _
                    " END ;                                                                                                 "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_RATE", OracleType.Number, 12, 2).Value = IIf(rate <> "", rate, DBNull.Value)
            cmd.Parameters.Add("P_DISP_ORDER", OracleType.Number, 10).Value = IIf(disp_order <> "", disp_order, DBNull.Value)
            cmd.Parameters.Add("P_CBR_RTE_ID", OracleType.Number, 10).Value = cbr_rte_id
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()

            If msg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + cbr_rte_id.ToString
            Else
                result = "ERROR|" + msg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCobraCoupons(ByVal cbr_ofr_id As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetCobraCouponsClassDefn)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetCobraCouponsClassDefn As New System.Collections.Generic.List(Of GetCobraCouponsClassDefn)
        Dim l_GetCobraCouponsClassDefn As New GetCobraCouponsClassDefn
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty, filterExpVal As String
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetCobraCouponsClassDefn.ErrMsg = "Session Expired"
            GetCobraCouponsClassDefn.Add(l_GetCobraCouponsClassDefn)
            Return GetCobraCouponsClassDefn
        End If

        For Each expression As GridFilterExpression In filterExpression


            If expression.FieldName = "start_date" Or expression.FieldName = "end_date" Or expression.FieldName = "period_date" Or expression.FieldName = "last_update_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next


        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " start_date DESC ", sortExpression)

        Try
            query = " SELECT * FROM (                                           " & _
                    "       SELECT                                              " & _
                    "           cpc.cbr_pln_cpn_id          pln_cpn_id          " & _
                    "           , cpc.cbr_ofr_id            cbr_ofr_id          " & _
                    "           , cpc.cpn_period_start_date start_date          " & _
                    "           , cpc.cpn_period_end_date   end_date            " & _
                    "           , cpc.cpn_period_rate       period_rate         " & _
                    "           , cpc.last_update_date      last_update_date    " & _
                    "           , cpc.last_updated_by       last_updated_by     " & _
                    "       FROM                                                " & _
                    "           cobra_plan_coupons cpc                          " & _
                    " ) WHERE cbr_ofr_id = " & cbr_ofr_id & l_filterExp.ToUpper & sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetCobraCouponsClassDefn = New GetCobraCouponsClassDefn
                l_GetCobraCouponsClassDefn.pln_cpn_id = dr("pln_cpn_id").ToString
                l_GetCobraCouponsClassDefn.cbr_ofr_id = dr("cbr_ofr_id").ToString
                l_GetCobraCouponsClassDefn.start_date = Format(dr("start_date"), "MM-dd-yyyy")
                l_GetCobraCouponsClassDefn.end_date = Format(dr("end_date"), "MM-dd-yyyy")
                l_GetCobraCouponsClassDefn.period_rate = String.Format("{0:n2}", dr("period_rate"))
                l_GetCobraCouponsClassDefn.last_update_date = Format(dr("last_update_date"), "MM-dd-yyyy")
                l_GetCobraCouponsClassDefn.last_updated_by = dr("last_updated_by").ToString
                l_GetCobraCouponsClassDefn.ErrMsg = "SUCCESS"
                GetCobraCouponsClassDefn.Add(l_GetCobraCouponsClassDefn)
            Next

        Catch ex As Exception
            l_GetCobraCouponsClassDefn = New GetCobraCouponsClassDefn
            l_GetCobraCouponsClassDefn.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetCobraCouponsClassDefn.Add(l_GetCobraCouponsClassDefn)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetCobraCouponsClassDefn
    End Function

    Public Class GetCobraCouponsClassDefn
        Private _pln_cpn_id As Int32
        Private _cbr_ofr_id As Int32
        Private _start_date As String
        Private _end_date As String
        Private _period_rate As String
        Private _last_update_date As String
        Private _last_updated_by As String
        Private _ErrMsg As String

        Public Property pln_cpn_id As Int32
            Get
                Return _pln_cpn_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_cpn_id <> value Then
                    Me._pln_cpn_id = value
                End If
            End Set
        End Property

        Public Property cbr_ofr_id As Int32
            Get
                Return _cbr_ofr_id
            End Get
            Set(ByVal value As Int32)
                If Me._cbr_ofr_id <> value Then
                    Me._cbr_ofr_id = value
                End If
            End Set
        End Property

        Public Property start_date As String
            Get
                Return Me._start_date
            End Get
            Set(ByVal value As String)
                If Me._start_date <> value Then
                    Me._start_date = value
                End If
            End Set
        End Property

        Public Property end_date As String
            Get
                Return Me._end_date
            End Get
            Set(ByVal value As String)
                If Me._end_date <> value Then
                    Me._end_date = value
                End If
            End Set
        End Property

        Public Property period_rate As String
            Get
                Return Me._period_rate
            End Get
            Set(ByVal value As String)
                If Me._period_rate <> value Then
                    Me._period_rate = value
                End If
            End Set
        End Property

        Public Property last_update_date As String
            Get
                Return Me._last_update_date
            End Get
            Set(ByVal value As String)
                If Me._last_update_date <> value Then
                    Me._last_update_date = value
                End If
            End Set
        End Property

        Public Property last_updated_by As String
            Get
                Return Me._last_updated_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCoupons(ByVal mode As String, ByVal cbr_pln_cpn_id As String, ByVal cbr_ofr_id As String, ByVal start_date As String, ByVal end_date As String, ByVal rate As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"
        Dim l_cbr_pln_cpn_id As New OracleParameter
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " BEGIN                                                                                     " & _
                    "   IF :P_MODE = 'INSERT' THEN                                                              " & _
                    "       INSERT INTO COBRA_PLAN_COUPONS (                                                    " & _
                    " 			cpn_period_start_date                                                           " & _
                    " 			, cpn_period_end_date                                                           " & _
                    " 			, cpn_period_rate                                                               " & _
                    "           , cbr_ofr_id )                                                                  " & _
                    " 		VALUES (                                                                            " & _
                    " 			:P_START_DATE                                                                   " & _
                    " 			,:P_END_DATE                                                                    " & _
                    " 			,:P_PERIOD_RATE                                                                 " & _
                    "           ,:P_CBR_OFR_ID )                                                                " & _
                    " 	    RETURNING                                                                           " & _
                    " 		    cbr_pln_cpn_id                                                                  " & _
                    " 	    INTO		                                                                        " & _
                    " 		    :P_CBR_PLN_CPN_ID ;                                                             " & _
                    " 	ELSIF :P_MODE = 'UPDATE' THEN                                                           " & _
                    " 		UPDATE                                                                              " & _
                    " 			cobra_plan_coupons                                                              " & _
                    " 		SET                                                                                 " & _
                    " 			cpn_period_start_date   = :P_START_DATE                                         " & _
                    " 			, cpn_period_end_date   = :P_END_DATE                                           " & _
                    " 			, cpn_period_rate	    = :P_PERIOD_RATE                                        " & _
                    "           , cbr_ofr_id            = :P_CBR_OFR_ID                                         " & _
                    " 		WHERE                                                                               " & _
                    " 			cbr_pln_cpn_id = :P_CBR_PLN_CPN_ID ;                                            " & _
                    "   ELSIF :P_MODE = 'DELETE' THEN                                                           " & _
                    "       DELETE FROM                                                                         " & _
                    "           cobra_plan_coupons                                                              " & _
                    "       WHERE                                                                               " & _
                    "           cbr_pln_cpn_id = :P_CBR_PLN_CPN_ID;                                             " & _
                    "   ELSE                                                                                    " & _
                    "       NULL ;                                                                              " & _
                    " 	END IF ;                                                                                " & _
                    " 	:P_MESSAGE := 'SUCCESS' ;                                                               " & _
                    " EXCEPTION                                                                                 " & _
                    " 	WHEN OTHERS THEN                                                                        " & _
                    " 		:P_MESSAGE := 'PROBLEM IN MANAGING COBRA PLAN COUPONS - ' || SQLERRM ;              " & _
                    " 		ROLLBACK ;                                                                          " & _
                    " END ;                                                                                     "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_START_DATE", OracleType.DateTime).Value = IIf(start_date <> "", start_date, DBNull.Value)
            cmd.Parameters.Add("P_END_DATE", OracleType.DateTime).Value = IIf(end_date <> "", end_date, DBNull.Value)
            cmd.Parameters.Add("P_PERIOD_RATE", OracleType.Number, 12, 2).Value = IIf(rate <> "", rate, DBNull.Value)
            cmd.Parameters.Add("P_CBR_OFR_ID", OracleType.Number, 10).Value = IIf(cbr_ofr_id <> "", cbr_ofr_id, DBNull.Value)
            l_cbr_pln_cpn_id = New OracleParameter("P_CBR_PLN_CPN_ID", OracleType.Number, 10)
            l_cbr_pln_cpn_id.Direction = Data.ParameterDirection.InputOutput
            l_cbr_pln_cpn_id.Value = IIf(cbr_pln_cpn_id <> "", cbr_pln_cpn_id, DBNull.Value)
            cmd.Parameters.Add(l_cbr_pln_cpn_id)
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()

            If msg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + l_cbr_pln_cpn_id.Value.ToString
            Else
                result = "ERROR|" + msg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetErrors(ByVal cbr_out_id As String) As System.Collections.Generic.IList(Of GetErrorClass)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GetErrorClass As New System.Collections.Generic.List(Of GetErrorClass)
        Dim l_GetErrorClass As New GetErrorClass
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty
        Dim wsAccount As New wsAccount
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetErrorClass.ErrMsg = "Session Expired"
            GetErrorClass.Add(l_GetErrorClass)
            Return GetErrorClass
        End If

        Try
            query = " SELECT " &
                    "       cole.cbr_out_let_err_id " &
                    "       , p.fid_ssn " &
                    "       , p.member_id " &
                    "       , trim(p.name)                                  " &
                    "       || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix) )                         " &
                    "       || decode(p.first_name, null, '', ', ')                                         " &
                    "       || trim(p.first_name )                                                          " &
                    "       || DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial)) empname  " &
                    "       , cole.error_description " &
                    "       , cole.error_type " &
                    " FROM " &
                    "       cbr_outbound_letter_errors  cole " &
                    "       JOIN cobra_outbound_letters col     ON (col.cbr_out_id = cole.cbr_out_id) " &
                    "       JOIN parties                p       ON (p.pty_id = col.recipient_pty_id)        " &
                    " WHERE " &
                    "       col.cbr_out_id IN (" & cbr_out_id & ") " &
                    " ORDER BY " &
                    "       cole.error_type "


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetErrorClass = New GetErrorClass
                l_GetErrorClass.cbr_out_let_err_id = dr("cbr_out_let_err_id").ToString
                l_GetErrorClass.fid_ssn = dr("fid_ssn").ToString
                l_GetErrorClass.member_id = dr("member_id").ToString
                l_GetErrorClass.empname = dr("empname").ToString
                l_GetErrorClass.error_description = dr("error_description").ToString
                l_GetErrorClass.error_type = dr("error_type").ToString
                l_GetErrorClass.ErrMsg = "SUCCESS"
                GetErrorClass.Add(l_GetErrorClass)
            Next

        Catch ex As Exception
            l_GetErrorClass = New GetErrorClass
            l_GetErrorClass.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetErrorClass.Add(l_GetErrorClass)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetErrorClass
    End Function

    Public Class GetErrorClass
        Private _cbr_out_let_err_id As Int32
        Private _fid_ssn As String
        Private _member_id As String
        Private _empname As String
        Private _error_description As String
        Private _error_type As String
        Private _ErrMsg As String

        Public Property cbr_out_let_err_id As Int32
            Get
                Return _cbr_out_let_err_id
            End Get
            Set(ByVal value As Int32)
                If Me._cbr_out_let_err_id <> value Then
                    Me._cbr_out_let_err_id = value
                End If
            End Set
        End Property

        Public Property fid_ssn As String
            Get
                Return _fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id As String
            Get
                Return _member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property empname As String
            Get
                Return _empname
            End Get
            Set(ByVal value As String)
                If Me._empname <> value Then
                    Me._empname = value
                End If
            End Set
        End Property

        Public Property error_description As String
            Get
                Return _error_description
            End Get
            Set(ByVal value As String)
                If Me._error_description <> value Then
                    Me._error_description = value
                End If
            End Set
        End Property

        Public Property error_type As String
            Get
                Return Me._error_type
            End Get
            Set(ByVal value As String)
                If Me._error_type <> value Then
                    Me._error_type = value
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

    Protected Sub rgError_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgError.ItemCommand
        Dim query As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If e.CommandName = "ErrorDetails" Then
            query = " SELECT                                                                                            " &
                    "         p.fid_ssn                                                               "" SSN ""         " &
                    "       , p.member_id                                                             "" Member ID ""   " &
                    "       , trim(p.name)                                                                              " &
                    "       || DECODE(p.suffix, NULL, NULL, ' ' || trim(p.suffix) )                                     " &
                    "       || decode(p.first_name, null, '', ', ')                                                     " &
                    "       || trim(p.first_name )                                                                      " &
                    "       || DECODE(p.middle_initial, NULL, NULL, ' ' || trim(p.middle_initial))    "" Name ""        " &
                    "       , cole.error_type                                                         "" Type ""        " &
                    "       , cole.error_description                                                  "" Description "" " &
                    " FROM                                                                                              " &
                    "       cbr_outbound_letter_errors  cole                                                            " &
                    "       JOIN cobra_outbound_letters col     ON (col.cbr_out_id = cole.cbr_out_id)                   " &
                    "       JOIN parties                p       ON (p.pty_id = col.recipient_pty_id)                    " &
                    " WHERE                                                                                             " &
                    "       col.cbr_out_id IN (" & hfCbrOutID.Value & ")                                                " &
                    " ORDER BY                                                                                          " &
                    "       cole.error_type "


            rgErrorDtls.ExportSettings.FileName = String.Format("Error and Warning_{0}", New Random().Next())

            Dim daShare As New OracleDataAdapter
            Dim dsShare As New DataSet()
            daShare.SelectCommand = New OracleCommand(query, con)
            daShare.Fill(dsShare)
            rgErrorDtls.DataSource = dsShare
            rgErrorDtls.Rebind()

            Dim SSN As GridBoundColumn = rgErrorDtls.MasterTableView.GetColumn("SSN")
            SSN.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            SSN.FooterAggregateFormatString = "{0}"
            SSN.HeaderStyle.Font.Bold = True
            SSN.HeaderStyle.HorizontalAlign = HorizontalAlign.Center

            Dim MemberId As GridBoundColumn = rgErrorDtls.MasterTableView.GetColumn("Member ID")
            MemberId.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            MemberId.FooterAggregateFormatString = "{0}"
            MemberId.HeaderStyle.Font.Bold = True
            MemberId.HeaderStyle.HorizontalAlign = HorizontalAlign.Center

            Dim Name As GridBoundColumn = rgErrorDtls.MasterTableView.GetColumn("Name")
            Name.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            Name.FooterAggregateFormatString = "{0}"
            Name.HeaderStyle.Font.Bold = True
            Name.HeaderStyle.HorizontalAlign = HorizontalAlign.Center

            Dim Type As GridBoundColumn = rgErrorDtls.MasterTableView.GetColumn("Type")
            Type.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            Type.FooterAggregateFormatString = "{0}"
            Type.HeaderStyle.Font.Bold = True
            Type.HeaderStyle.HorizontalAlign = HorizontalAlign.Center

            Dim Description As GridBoundColumn = rgErrorDtls.MasterTableView.GetColumn("Description")
            Description.FooterStyle.HorizontalAlign = HorizontalAlign.Right
            Description.FooterAggregateFormatString = "{0}"
            Description.HeaderStyle.Font.Bold = True
            Description.HeaderStyle.HorizontalAlign = HorizontalAlign.Center

            If rgErrorDtls.MasterTableView.Items.Count = 0 Then
                rgErrorDtls.ExportSettings.ExportOnlyData = False
            Else
                rgErrorDtls.ExportSettings.ExportOnlyData = True
            End If

            rgErrorDtls.Rebind()
            rgErrorDtls.MasterTableView.ExportToExcel()
        End If
    End Sub

    Public Function RemoveTags(ByVal RadGridCaption As String) As String
        RadGridCaption = Regex.Replace(RadGridCaption, "&nbsp;", " ")
        RadGridCaption = Regex.Replace(RadGridCaption, "<.*?>", "")
        Return RadGridCaption
    End Function

    '' Added by Saranya A on 27-Mar-2020 to check the count of letter 
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetLetterCount(ByVal cbr_out_ID As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim count As String
        Dim retVal As String = "SUCCESS"

        query = " SELECT " &
                        " COUNT(*) " &
                " FROM " &
                        " cobra_outbound_letters        cl  " &
                        " JOIN cobra_letter_types       clt ON ( cl.cbr_let_id = clt.cbr_let_id ) " &
                        " JOIN enroll_term_events       ete ON ( clt.cbr_let_id = ete.cbr_let_id ) " &
                " WHERE " &
                        " cl.cbr_out_id =  " & cbr_out_ID
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            count = cmd.ExecuteScalar
            retVal = "SUCCESS|" + count
        Catch ex As Exception
            retVal = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    '' Added by Monica V K on (17-Mar-2020) To change report calling path via ReportsWS
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraReport(ByVal fileName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                HttpContext.Current.Session("login_pwd"), "BS", fileName, paramList, "PDF")
        Return OutFileName
    End Function

End Class
