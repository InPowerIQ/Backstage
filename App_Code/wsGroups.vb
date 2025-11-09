'' Who                  When            What  
'' ----------        -----------     -------
'' Dhamu           01-July-2014     Initial
''
'' Balkis          19-Aug-2016      Modified validate_payrol_cycle_dates, termination_message webmethod
''                                  Comment get_pay_rol_max_min_dates webmethod as per jambu advise.
''                                  Added ManagePayrollSchedule webmethod.
''
''Freeda.S.N      11-Nov-16         To change the date format for GetCopyPlan and GetCopyRenewPlan.
''
''Freeda.S.N      22-Nov-16         To add the session expiration for GetCopyPlan and GetCopyRenewPlan.
''
'' M.Ushanandhini  12-Dec-17         Added ManagePayrollScheduleXML webmethod
''
'' KKSri            25-Mar-2020      Change datatype from 'varchar' to char for oracleparameters with OUTPUT
''
''''=========================================================================================================================

Imports Microsoft.VisualBasic
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.Services
Imports System.IO

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsGroups
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString
    ''Modified by Anandhi on 10-May-2016 to change order by after discussion with jambu
    ''Modified by Freeda.S.N on 11-Nov-16 to change the Date Format
    ''Modified by Freeda.S.N on 22-Nov-16 for session expiration
    <WebMethod(EnableSession:=True)> _
    Public Function GetCopyPlan(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CopyPlan)
        Dim conCpyPlan As New OracleConnection

        Dim cmdCpyPlan As New OracleCommand
        Dim daCpyPlan As New OracleDataAdapter
        Dim dsCpyPlan As New DataSet()
        Dim CopyPlan As New System.Collections.Generic.List(Of CopyPlan)
        Dim l_CpyPlan As New CopyPlan
        Dim query As String = String.Empty
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " effective_date DESC, termination_date DESC, PlanNum ", sortExpression)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_CpyPlan = New CopyPlan
            l_CpyPlan.ErrMsg = "Session Expired"
            CopyPlan.Add(l_CpyPlan)
            Return CopyPlan
        End If

        conCpyPlan.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If filterExpression <> "" Then
            Try
                query = " SELECT * FROM ( " & _
                                        " SELECT " & _
                                            " q.* " & _
                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM ( " & _
                                            " SELECT " & _
                                                " g.grp_num     GroupNum " & _
                                                " , g.name      Name " & _
                                                " , p.pln_num   PlanNum " & _
                                                " , p.description  Description " & _
                                                " , p.effective_date  EffDate " & _
                                                " , p.termination_date  TermDate " & _
                                                " , (p.termination_date + 1 )   NewEffDate " & _
                                                " , add_months((p.termination_date + 1 ),12) - 1   NewTermDate " & _
                                                " , p.status        Status " & _
                                                " , p.effective_date " & _
                                                " , p.termination_date " & _
                                                " , pt.pln_typ_code  Code " & _
                                                " , p.pln_id         PlnID " & _
                                                " , g.grp_id         GrpID " & _
                                            " FROM " & _
                                                " plans p " & _
                                                " JOIN groups g	ON (g.grp_id = p.grp_id) " & _
                                                " JOIN plan_types pt ON (pt.pln_typ_id = p.pln_typ_id) " & _
                                                " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                                        " ) "

                cmdCpyPlan = New OracleCommand(query, conCpyPlan)
                daCpyPlan.SelectCommand = cmdCpyPlan
                daCpyPlan.Fill(dsCpyPlan)

                If dsCpyPlan.Tables(0).Rows.Count > 0 Then
                    For Each drCopyPlan As DataRow In dsCpyPlan.Tables(0).Rows
                        l_CpyPlan = New CopyPlan
                        l_CpyPlan.PlnID = drCopyPlan("PlnID").ToString
                        l_CpyPlan.GrpID = drCopyPlan("GrpID").ToString
                        l_CpyPlan.GroupNum = drCopyPlan("GroupNum").ToString
                        l_CpyPlan.Name = drCopyPlan("Name").ToString
                        l_CpyPlan.PlanNum = drCopyPlan("PlanNum").ToString
                        l_CpyPlan.Description = drCopyPlan("Description").ToString
                        If drCopyPlan("EffDate").ToString <> "" Then
                            l_CpyPlan.EffDate = Format(drCopyPlan("EffDate"), "dd-MMM-yy").ToString.ToUpper
                            l_CpyPlan.EffeDate = drCopyPlan("EffDate").ToString
                        End If
                        If drCopyPlan("TermDate").ToString <> "" Then
                            l_CpyPlan.TermDate = Format(drCopyPlan("TermDate"), "dd-MMM-yy").ToString.ToUpper
                            l_CpyPlan.TerminationDate = drCopyPlan("TermDate").ToString
                        End If
                        l_CpyPlan.Status = drCopyPlan("Status").ToString
                        l_CpyPlan.Code = drCopyPlan("Code").ToString
                        If drCopyPlan("NewEffDate").ToString <> "" Then
                            l_CpyPlan.NewEffDate = drCopyPlan("NewEffDate").ToString
                        End If
                        If drCopyPlan("NewTermDate").ToString <> "" Then
                            l_CpyPlan.NewTermDate = drCopyPlan("NewTermDate").ToString
                        End If
                        l_CpyPlan.RowCount = drCopyPlan("rows_count")
                        l_CpyPlan.ErrMsg = "SUCCESS"
                        CopyPlan.Add(l_CpyPlan)
                    Next
                Else
                    l_CpyPlan = New CopyPlan
                    l_CpyPlan.ErrMsg = "NORECORD"
                    CopyPlan.Add(l_CpyPlan)
                End If

            Catch ex As Exception
                l_CpyPlan = New CopyPlan
                l_CpyPlan.ErrMsg = ex.Message.ToString
                CopyPlan.Add(l_CpyPlan)
            Finally
                dsCpyPlan.Clear()
                daCpyPlan.Dispose()
                cmdCpyPlan.Dispose()
                conCpyPlan.Close()
            End Try
        End If
        Return CopyPlan
    End Function

    ''modified by Kavikumar On 11-Sep-2015 - ComboBox value Field changed into Pln_id
    ''Modified by Anandhi on 17-May-2016 to change order by after discussion with jambu
    ''Modified by Freeda.S.N on 11-Nov-16 to change the Date Format
    ''Modified by Freeda.S.N on 22-Nov-16 for session expiration
    <WebMethod(EnableSession:=True)> _
    Public Function GetCopyRenewPlan(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim FilterStr As String = context("FilterStr").ToString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " & _
                                             " g.grp_num     GroupNum " & _
                                                " , g.name      Name " & _
                                                " , p.pln_num   PlanNum " & _
                                                " , p.description  Description " & _
                                                " , p.effective_date   EffDate " & _
                                                " , p.termination_date   TermDate " & _
                                                " , (p.termination_date + 1 )   NewEffDate " & _
                                                " , add_months((p.termination_date + 1 ),12) - 1   NewTermDate " & _
                                                " , p.status        Status " & _
                                                " , pt.pln_typ_code  Code " & _
                                                " , p.pln_id         PlnID " & _
                                                " , g.grp_id         GrpID " & _
                                            " FROM " & _
                                                " plans p " & _
                                                " JOIN groups g	ON (g.grp_id = p.grp_id) " & _
                                                " JOIN plan_types pt ON (pt.pln_typ_id = p.pln_typ_id) " & _
                                            " WHERE " & _
                                                "  g.grp_num LIKE '" & matchStr & "'" & _
                                                " OR g.name LIKE '" & matchStr & "'" & _
                                            " ORDER BY " & _
                                                  " p.effective_date DESC, p.termination_date DESC, PlanNum "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()
            Try
                ''   Dim lt As New Generic.List(Of RadComboBoxItem)
                ''   Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                ''     Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("GroupNum").ToString()
                    itemData.Value = dtRow("PlnID").ToString()
                    itemData.Attributes("GrpId") = dtRow("GrpID").ToString()
                    itemData.Attributes("PlnId") = dtRow("PlnID").ToString()
                    itemData.Attributes("GrpNum") = dtRow("GroupNum").ToString()
                    itemData.Attributes("Name") = dtRow("Name").ToString()
                    itemData.Attributes("Plan") = dtRow("PlanNum").ToString()
                    itemData.Attributes("Desc") = dtRow("Description").ToString()
                    itemData.Attributes("EffDte") = Format(dtRow("EffDate"), "dd-MMM-yy").ToString().ToUpper()
                    itemData.Attributes("TrmDte") = Format(dtRow("TermDate"), "dd-MMM-yy").ToString().ToUpper()
                    itemData.Attributes("EffDate") = dtRow("EffDate").ToString()
                    itemData.Attributes("TermDate") = dtRow("TermDate").ToString()
                    itemData.Attributes("Status") = dtRow("Status").ToString
                    itemData.Attributes("Code") = dtRow("Code").ToString()
                    itemData.Attributes("NwEffDate") = dtRow("NewEffDate").ToString()
                    itemData.Attributes("NwTermDate") = dtRow("NewTermDate").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function validate_cycle_types(ByVal p_cycle_type_code As String, ByVal p_day_of_week As String, ByVal p_day_of_month As String, ByVal p_day_of_month_semi As String) As String
        Dim conCycTyp As New OracleConnection
        conCycTyp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdCycTyp As New OracleCommand
        Dim l_result As String
        Dim query As String = String.Empty

        Try
            conCycTyp.Open()
            cmdCycTyp = New OracleCommand("pln_pkg.validate_cycle_types", conCycTyp)
            cmdCycTyp.CommandType = CommandType.StoredProcedure
            cmdCycTyp.Parameters.Add("P_CYC_TYP_CODE", OracleType.VarChar, 60).Value = p_cycle_type_code
            cmdCycTyp.Parameters.Add("P_DAY_OF_WEEK", OracleType.VarChar, 1).Value = p_day_of_week
            cmdCycTyp.Parameters.Add("P_DAY_OF_MONTH", OracleType.Number, 10).Value = IIf(p_day_of_month = "", DBNull.Value, p_day_of_month)
            cmdCycTyp.Parameters.Add("P_DAY_OF_MONTH_SEMI", OracleType.Number, 10).Value = IIf(p_day_of_month_semi = "", DBNull.Value, p_day_of_month_semi)
            cmdCycTyp.ExecuteNonQuery()
            l_result = "SUCCESS"
        Catch ex As Exception
            l_result = ex.Message.ToString
            cmdCycTyp.Dispose()
            conCycTyp.Close()
        Finally
            cmdCycTyp.Dispose()
            conCycTyp.Close()
        End Try
        Return l_result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function validate_payrol_cycle_dates(ByVal p_pln_payrol_eff_date As String, ByVal p_pln_payrol_term_date As String, ByVal l_pln_eff_date As String, ByVal l_pln_term_date As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim l_validateErrorMessage As String = ""
        Dim query As String = String.Empty
        Try
            Dim sQuery As String = "DECLARE " & _
                                        " l_pln_eff_date DATE ; " & _
                                        " l_pln_term_date DATE ; " & _
                                    " BEGIN " & _
                                        " l_pln_eff_date  := :P_PLN_EFFECTIVE_DATE ; " & _
                                        " l_pln_term_date := :P_PLN_TERMINATION_DATE ; " & _
                                        " /* The effective date should be within the range  */ " & _
                                        " IF :P_EFFECTIVE_DATE < l_pln_eff_date THEN " & _
                                            " :P_MESSAGE :=  'Payroll Cycle Effective date should be within the range of plan' ; " & _
                                            " ROLLBACK ; " & _
                                            " RETURN ; " & _
                                        " END IF ; " & _
                                        " /* Payroll Cycle dates should not be overlapping the   */ " & _
                                        " /* plan dates  */ " & _
                                        " IF ecs_pkg.dates_within_range(:P_EFFECTIVE_DATE, NVL(:P_TERMINATION_DATE, l_pln_term_date), l_pln_eff_date, l_pln_term_date)  = ecs_pkg.const_false THEN " & _
                                            " :P_MESSAGE := 'The Payroll Cycle dates should be effective and termed with in the plan dates' ; " & _
                                            " ROLLBACK ; " & _
                                            " RETURN ; " & _
                                        " END IF ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                    " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(p_pln_payrol_eff_date)
            If p_pln_payrol_term_date = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = CDate(p_pln_payrol_term_date)
            End If

            cmd.Parameters.Add("P_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(l_pln_eff_date)
            cmd.Parameters.Add("P_PLN_TERMINATION_DATE", OracleType.DateTime).Value = CDate(l_pln_term_date)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)        ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            con.Close()
            l_validateErrorMessage = ErrMsg.Value

        Catch ex As Exception
            l_validateErrorMessage = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_validateErrorMessage
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function termination_message(ByVal l_new_term_date As Date, ByVal pln_cyc_id As Integer) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim l_termMessage As String = ""
        Dim query As String = String.Empty
        Try
            Dim sQuery As String = "DECLARE " & _
                                                " l_old_term_date DATE ; " & _
                                   " BEGIN " & _
                                                " SELECT " & _
                                                            " TERMINATION_DATE " & _
                                                "INTO " & _
                                                            " l_old_term_date " & _
                                                " FROM " & _
                                                            " PLAN_PAYROLL_CYCLES " & _
                                                " WHERE " & _
                                                         " PLN_CYC_ID = :P_PLN_CYC_ID ; " & _
                                                " /* Check if the termination date changed  */ " & _
                                                " IF NVL(:P_TERMINATION_DATE, ecs_pkg.infinite_date) <>  NVL(l_old_term_date, ecs_pkg.infinite_date) AND :P_TERMINATION_DATE IS NOT NULL THEN " & _
                                                " /* Give a warning message  */ " & _
                                                    " :P_MESSAGE := 'PLAN_TERMED' ; " & _
                                                    " RETURN ; " & _
                                                " END IF ; " & _
                                   " :P_MESSAGE :='SUCCESS' ; " & _
                                   " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'Problem in validating termination date - ' || SQLERRM ; " & _
                                   " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = l_new_term_date
            cmd.Parameters.Add("P_PLN_CYC_ID", OracleType.Int32).Value = pln_cyc_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            con.Close()
            l_termMessage = ErrMsg.Value.ToString
        Catch ex As Exception
            l_termMessage = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_termMessage
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function cleanup_payroll_transactions(ByVal l_old_term_date As String, ByVal pln_cyc_id As Integer) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim l_CleanUp As String = ""
        Dim query As String = String.Empty
        Try
            con.Open()
            Dim sQuery As String = "DECLARE " & _
                                        " l_old_term_date DATE ; " & _
                                    " BEGIN " & _
                                        " SELECT " & _
                                            " termination_date " & _
                                        "INTO " & _
                                            " l_old_term_date " & _
                                        " FROM " & _
                                            " PLAN_PAYROLL_CYCLES " & _
                                        " WHERE " & _
                                            " PLN_CYC_ID = :P_PLN_CYC_ID ; " & _
                                        " /* Check if the termination date changed  */ " & _
                                        " IF NVL(:P_TERMINATION_DATE, ecs_pkg.infinite_date) <>  NVL(l_old_term_date, ecs_pkg.infinite_date) THEN " & _
                                            " /* Do not allow removing of a termination date  */ " & _
                                            " IF :P_TERMINATION_DATE IS NULL THEN " & _
                                                    " :P_MESSAGE :='Can not undo a termination date' ; " & _
                                                    " ROLLBACK ; " & _
                                                    " RETURN ; " & _
                                            "  ELSE " & _
                                                    " /* Delete all payroll contributions made after the term date  */ " & _
                                                    " /* and any payroll schedules  */ " & _
                                                    " DELETE FROM participant_contributions pc " & _
                                                    " WHERE EXISTS(SELECT 1 FROM plan_payroll_schedules " & _
                                                    " WHERE pln_pay_id = pc.pln_pay_id " & _
                                                    " AND TRUNC(calendar_date) >= TRUNC(:P_TERMINATION_DATE) " & _
                                                    " AND pln_cyc_id = :P_PLN_CYC_ID) ; " & _
                                                    "/* Delete plan payroll schedules */" & _
                                                    " DELETE FROM plan_payroll_schedules " & _
                                                    " WHERE pln_cyc_id = :P_PLN_CYC_ID " & _
                                                    " AND TRUNC(calendar_date) >= TRUNC(:P_TERMINATION_DATE) ; " & _
                                            " END IF ; " & _
                                        " END IF ; " & _
                                        " :P_MESSAGE :='SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                    " END; "

            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_CYC_ID", OracleType.Int32).Value = pln_cyc_id

            If l_old_term_date = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_PayTermDate As DateTime = Convert.ToDateTime(l_old_term_date)
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = l_PayTermDate
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)      ' kksri modified on 3/25/2020 - 25o to 500
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            con.Close()

            l_CleanUp = ErrMsg.Value
        Catch ex As Exception
            l_CleanUp = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_CleanUp
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function getDependantSSN(ByVal EmployeePtyId As String, ByVal RelCode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_dep_id As String = ""
        Dim l_dep_code As String = ""
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim ds As New DataSet
        Try
            con.Open()

            cmd = New OracleCommand("SELECT  " & _
                                             " LPAD(MAX(dep_id) + 1,2,'0') " & _
                                    " from   " & _
                                             " parties pty " & _
                                    " WHERE  " &
                                             " exists(select 1 from party_relationships " & _
                                    " where principal_pty_id = " & EmployeePtyId & "  " & _
                                    " and related_pty_id = pty.pty_id ) ", con)
            l_dep_id = cmd.ExecuteScalar.ToString
            If RelCode = "SPOUSE" Then
                l_dep_code = "SUCCESS|01"
            ElseIf l_dep_id = "" And RelCode <> "SPOUSE" Then
                l_dep_code = "SUCCESS|02"
            Else
                l_dep_code = "SUCCESS|" + l_dep_id
            End If


        Catch ex As Exception
            l_dep_code = "Failure"
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_dep_code

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function validate_pty_ssn(ByVal fid_ssn As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_cnt As String = ""
        Dim l_chk As String = ""
        Try
            con.Open()
            cmd = New OracleCommand(" SELECT " & _
                                            " COUNT(*) " & _
                                    " FROM " & _
                                            " parties " & _
                                    " WHERE " & _
                                            " pty_num = '" & fid_ssn & "'", con)
            l_cnt = cmd.ExecuteScalar
            If l_cnt > 0 Then
                l_chk = "This SSN already exists.  Please re-enter"
            Else
                l_chk = "SUCCESS"
            End If
        Catch ex As Exception
            l_cnt = "ERROR"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_chk
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function validate_dep_pty_ssn(ByVal fid_ssn As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_cnt As String = ""
        Dim l_chk As String = ""
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Try
            con.Open()
            cmd = New OracleCommand(" SELECT " & _
                                            " COUNT(*) " & _
                                    " FROM " & _
                                            " parties " & _
                                    " WHERE " & _
                                            " fid_ssn = '" & fid_ssn & "'", con)
            l_cnt = cmd.ExecuteScalar
            If l_cnt > 0 Then
                l_chk = "This SSN already exists.  Please re-enter"
            Else
                l_chk = "SUCCESS"
            End If
        Catch ex As Exception
            l_cnt = "ERROR"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_chk
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function get_pty_details(ByVal pty_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPty As New OracleDataAdapter
        Dim dsPty As New DataSet()
        Dim l_pty_details As String = ""
        Dim l_chk As String = ""
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand(" SELECT " & _
                                            "fid_ssn " & _
                                            ", name " & _
                                    " FROM " & _
                                            " parties " & _
                                    " WHERE " & _
                                            " pty_id = '" & pty_id & "'", con)

            daPty.SelectCommand = cmd
            daPty.Fill(dsPty)

            For Each drPty As DataRow In dsPty.Tables(0).Rows
                l_pty_details = drPty("fid_ssn").ToString + "|" + drPty("name").ToString
            Next
        Catch ex As Exception
            l_pty_details = "ERROR"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_pty_details
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function PayrollSchedule(ByVal pln_cyc_id As String) As Generic.List(Of PaySchedule)
        Dim consch As New OracleConnection
        consch.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdsch As New OracleCommand
        Dim query As String = String.Empty
        Dim daPaySch As New OracleDataAdapter
        Dim dsPaySch As New DataSet()
        Dim PaySchedule As New System.Collections.Generic.List(Of PaySchedule)
        Dim l_Pay_Sch As New PaySchedule
        Try
            query = " SELECT " & _
                        " pln_pay_id        plnpayid " & _
                        " ,schedule_seq     ScheduleSeq " & _
                        " ,TO_CHAR(scheduled_date, 'MM-DD-RRRR')    ScheduleDate " & _
                    " FROM " & _
                        " plan_payroll_cycles pc " & _
                        " JOIN plan_payroll_schedules ps ON (ps.pln_cyc_id=pc.pln_cyc_id) " & _
                    " WHERE " & _
                        " pc.pln_cyc_id=  " & pln_cyc_id & " " & _
                    "ORDER BY scheduled_date"

            cmdsch = New OracleCommand(query, consch)
            daPaySch.SelectCommand = cmdsch
            daPaySch.Fill(dsPaySch)

            For Each drPaySch As DataRow In dsPaySch.Tables(0).Rows
                l_Pay_Sch = New PaySchedule
                l_Pay_Sch.PlnPayID = drPaySch("plnpayid").ToString
                l_Pay_Sch.ScheduleSeq = drPaySch("ScheduleSeq").ToString
                l_Pay_Sch.ScheduleDate = drPaySch("ScheduleDate")
                l_Pay_Sch.ErrMsg = "SUCCESS"
                PaySchedule.Add(l_Pay_Sch)
            Next

            If PaySchedule.Count = 0 Then
                l_Pay_Sch = New PaySchedule
                l_Pay_Sch.ErrMsg = "NO RECORD"
                PaySchedule.Add(l_Pay_Sch)
            End If

        Catch ex As Exception
            l_Pay_Sch = New PaySchedule
            l_Pay_Sch.ErrMsg = ex.Message.ToString
            PaySchedule.Add(l_Pay_Sch)
        Finally
            cmdsch.Dispose()
            consch.Close()
        End Try
        Return PaySchedule
    End Function

    'Adde by Balkis on 05-Aug-2016 - End

    ' Commented by Balkis on 18-Aug-2016 - Begin - Remove calendar from plan payroll schedule in setup plans as per jambu advise
    '<WebMethod(EnableSession:=True)> _
    'Public Function get_pay_rol_max_min_dates(ByVal pln_cyc_id As String) As String
    '    Dim con As New OracleConnection
    '    Dim cmd As New OracleCommand
    '    Dim daPayCycle As New OracleDataAdapter
    '    Dim dsPayCycle As New DataSet()
    '    Dim l_Pay_rol_cycle_details As String = ""
    '    Dim l_chk As String = ""
    '    con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    '    Try
    '        con.Open()
    '        cmd = New OracleCommand(" SELECT " & _
    '                                        " min(scheduled_date)    low_date " & _
    '                                        ",max(scheduled_date)   high_date " & _
    '                                " FROM " & _
    '                                        " plan_payroll_schedules " & _
    '                                " WHERE " & _
    '                                        " pln_cyc_id = '" & pln_cyc_id & "'", con)

    '        daPayCycle.SelectCommand = cmd
    '        daPayCycle.Fill(dsPayCycle)

    '        For Each drPayCycle As DataRow In dsPayCycle.Tables(0).Rows
    '            l_Pay_rol_cycle_details = drPayCycle("low_date") + "|" + drPayCycle("high_date")
    '        Next
    '    Catch ex As Exception
    '        l_Pay_rol_cycle_details = "ERROR"
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    '    Return l_Pay_rol_cycle_details
    'End Function
    ' Commented by Balkis on 18-Aug-2016 - End

    'Added by M.Ushanandhini on 12-Dec-17 (To implement BatchEdit) - Begin
    <WebMethod(EnableSession:=True)> _
    Public Function ManagePayrollScheduleXML(ByVal PayrollSchXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(PayrollSchXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            Dim query As String = " DECLARE" & _
                                            " l_clob               CLOB ; " & _
                                          " BEGIN " & _
                                          "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " & _
                                            "   l_clob := :P_PAYROLL_SCH_XML ; " & _
                                                     " FOR rec IN " & _
                                                     " ( " & _
                                                        " SELECT " & _
                                                            "  TRIM(EXTRACTVALUE(VALUE(X),'payroll_sch/schedule_seq'))		                                 schedule_seq " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'payroll_sch/scheduled_date'))			                         scheduled_date " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'payroll_sch/pln_cyc_id'))			                             pln_cyc_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'payroll_sch/pln_pay_id'))			                             pln_pay_id " & _
                                                            " , TRIM(EXTRACTVALUE(VALUE(X),'payroll_sch/mode'))				                                 rec_mode" & _
                                                        " FROM " & _
                                                            " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/payroll_schs/payroll_sch'))) X " & _
                                                  " ) " & _
                                               " LOOP " & _
                                                   " IF rec.rec_mode = 'INSERT' THEN " & _
                                                          " INSERT INTO " & _
                                                              " plan_payroll_schedules " & _
                                                                  " ( " & _
                                                                      "  schedule_seq " & _
                                                                      " , scheduled_date " & _
                                                                      " , calendar_date " & _
                                                                      " , pln_cyc_id " & _
                                                                  " ) " & _
                                                            " VALUES ( " & _
                                                                      " rec.schedule_seq " & _
                                                                      " , rec.scheduled_date " & _
                                                                      " , rec.scheduled_date " & _
                                                                      " , rec.pln_cyc_id " & _
                                                                   " ) ; " & _
                                           " ELSIF rec.rec_mode = 'UPDATE' THEN " & _
                                                          " UPDATE " & _
                                                                  " plan_payroll_schedules " & _
                                                          " SET " & _
                                                                  " schedule_seq = rec.schedule_seq " & _
                                                                  " , scheduled_date = rec.scheduled_date " & _
                                                         " WHERE " & _
                                                                " pln_pay_id = rec.pln_pay_id ; " & _
                                           "ELSIF rec.rec_mode = 'DELETE' THEN " & _
                                               " DELETE FROM plan_payroll_schedules WHERE pln_pay_id = rec.pln_pay_id ; " & _
                                           " END IF ; " & _
                                     " END LOOP ; " & _
                                 " :P_MESSAGE := 'SUCCESS' ; " & _
                             " EXCEPTION " & _
                                 " WHEN OTHERS THEN " & _
                                 " :P_MESSAGE := 'Error in  Saving Plan Payroll Schedules - '|| SQLERRM ; " & _
                             " ROLLBACK ; " & _
                             " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PAYROLL_SCH_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020 
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result

    End Function
    <WebMethod(EnableSession:=True)> _
    Public Function validate_debit_card_interface_flag(ByVal flx_ben_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim l_Debit As String = ""
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim query As String = String.Empty
        Try
            Dim sQuery As String = " DECLARE " & _
                                              " l_cnt number ; " & _
                                      " BEGIN " & _
                                              " SELECT " & _
                                                       " COUNT(*) " & _
                                                " INTO " & _
                                                       " l_cnt " & _
                                                " FROM " & _
                                                       " flex_benefit_types " & _
                                               " WHERE " & _
                                                       " flx_ben_id  = :P_FLX_BEN_ID  " & _
                                                       " and mbi_plan_type IS NOT NULL ; " & _
                                               " IF l_cnt = 0 THEN " & _
                                                       " :P_MESSAGE :=  'Debit Card Interface does not exist for this flex benefit' ; " & _
                                                       " ROLLBACK ; " & _
                                               " END IF ; " & _
                                    " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_FLX_BEN_ID", OracleType.Int32).Value = flx_ben_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)      ' kksri modified on 3/25/2020 - 250 to 500
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            con.Close()
            If ErrMsg.Value.ToString = "" Then
                l_Debit = "SUCCESS"
            Else
                l_Debit = ErrMsg.Value
            End If
        Catch ex As Exception
            l_Debit = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_Debit
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function aca_report_basis(ByVal grp_id As String, ByVal rep_loc_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_aca_report_basis As String = ""
        Dim l_message As String = ""
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand(" SELECT " & _
                                            " aca_report_basis " & _
                                    " FROM " & _
                                            " groups " & _
                                    " WHERE " & _
                                            " grp_id = " & grp_id & "", con)
            l_aca_report_basis = cmd.ExecuteScalar.ToString
            If l_aca_report_basis = "LOCATION" And rep_loc_id = "" Then
                l_message = "You must select a reporting location"
            Else
                l_message = "SUCCESS"
            End If
        Catch ex As Exception
            l_message = "ERROR"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_message
    End Function

    Public Class PaySchedule
        Private _ScheduleSeq As String
        Private _ScheduleDate As String
        Private _PlnPayID As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property ScheduleSeq() As String
            Get
                Return Me._ScheduleSeq
            End Get
            Set(ByVal value As String)
                If Me._ScheduleSeq <> value Then
                    Me._ScheduleSeq = value
                End If
            End Set
        End Property

        Public Property ScheduleDate() As String
            Get
                Return Me._ScheduleDate
            End Get
            Set(ByVal value As String)
                If Me._ScheduleDate <> value Then
                    Me._ScheduleDate = value
                End If
            End Set
        End Property

        Public Property PlnPayID() As String
            Get
                Return Me._PlnPayID
            End Get
            Set(ByVal value As String)
                If Me._PlnPayID <> value Then
                    Me._PlnPayID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class CopyPlan
        Private _GroupNum As String
        Private _Name As String
        Private _PlanNum As String
        Private _Description As String
        Private _EffDate As String
        Private _EffeDate As String
        Private _TermDate As String
        Private _TerminationDate As String
        Private _Status As String
        Private _Code As String
        Private _NewEffDate As String
        Private _NewTermDate As String
        Private _plnID As String
        Private _grpID As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property GroupNum() As String
            Get
                Return Me._GroupNum
            End Get
            Set(ByVal value As String)
                If Me._GroupNum <> value Then
                    Me._GroupNum = value
                End If
            End Set
        End Property

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property PlanNum() As String
            Get
                Return Me._PlanNum
            End Get
            Set(ByVal value As String)
                If Me._PlanNum <> value Then
                    Me._PlanNum = value
                End If
            End Set
        End Property

        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property
        Public Property EffeDate() As String
            Get
                Return Me._EffeDate
            End Get
            Set(ByVal value As String)
                If Me._EffeDate <> value Then
                    Me._EffeDate = value
                End If
            End Set
        End Property

        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property
        Public Property TerminationDate() As String
            Get
                Return Me._TerminationDate
            End Get
            Set(ByVal value As String)
                If Me._TerminationDate <> value Then
                    Me._TerminationDate = value
                End If
            End Set
        End Property
        Public Property Status() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property

        Public Property Code() As String
            Get
                Return Me._Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property NewEffDate() As String
            Get
                Return Me._NewEffDate
            End Get
            Set(ByVal value As String)
                If Me._NewEffDate <> value Then
                    Me._NewEffDate = value
                End If
            End Set
        End Property

        Public Property NewTermDate() As String
            Get
                Return Me._NewTermDate
            End Get
            Set(ByVal value As String)
                If Me._NewTermDate <> value Then
                    Me._NewTermDate = value
                End If
            End Set
        End Property

        Public Property PlnID() As String
            Get
                Return Me._plnID
            End Get
            Set(ByVal value As String)
                If Me._plnID <> value Then
                    Me._plnID = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._grpID
            End Get
            Set(ByVal value As String)
                If Me._grpID <> value Then
                    Me._grpID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class
End Class