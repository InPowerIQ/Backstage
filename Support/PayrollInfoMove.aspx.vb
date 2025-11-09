'================================================================================================================================
' Purpose : To move the payroll information 

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       28-Sep-2016       Initial
''
''  Saranya. A      07-Oct-2016       Changed the confirmation into yes/no
''
''  Suganya R       26-Mar-2020       Change the datatype of oracleparameter from 'varchar' into 'char' for OracleMigration 
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Support_PayrollInfoMove
    Inherits System.Web.UI.Page
    Dim Con As New OracleConnection
    Dim Cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbGroup.Focus()
        rbConfirmToMove.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num LIKE '{0}' OR g.name LIKE '{0}' OR cpi.legal_name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT" & _
                                    " cpi.client_pay_info_id " & _
                                    ", g.grp_id " & _
                                    ", cpi.legal_name " & _
                                    ", g.grp_num " & _
                                    ", g.name " & _
                        " FROM " & _
                                    " client_payroll_info cpi " & _
                                    " JOIN groups g ON (g.grp_id = cpi.grp_id) " & _
                        " WHERE " & _
                                        EnterKeyCond &
                        " ORDER BY " & _
                                    " g.name " & _
                                    " , g.grp_num "

            Dim conGrp As New OracleConnection
            conGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, conGrp)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try

                conGrp.Open()
                daGrp.Fill(dtGrp)
                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("legalName") = dtRow("legal_name").ToString()
                    itemData.Attributes("client_pay_info_id") = dtRow("client_pay_info_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrp.Dispose()
                daGrp.Dispose()
                conGrp.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetOldSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_grpID As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If



        If context("grp_id").ToString <> "" Then
            l_grpID = context("grp_id").ToString
        End If

        If context("matchStr").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND (epi.fid_ssn LIKE '{0}' OR epi.emp_name LIKE '{0}' ) ", matchStr)
            query = " SELECT" & _
                                    " epi.grp_ins_id " & _
                                    " , epi.fid_ssn " & _
                                    ", epi.emp_name" & _
                                    ", TO_CHAR(epi.hire_date, 'MM-dd-yyyy')       hire_date " & _
                                    ", TO_CHAR(epi.termination_date, 'MM-dd-yyyy') termination_date" & _
                    " FROM " & _
                                    " emp_pay_info_view    epi " & _
                       " WHERE " & _
                                        " epi.grp_id = " & l_grpID & _
                                        " AND  epi.emp_pay_info_id IS NOT NULL " & _
                                        EnterKeyCond

            Dim conGrp As New OracleConnection
            conGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            Dim cmd As New OracleCommand(query, conGrp)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try

                conGrp.Open()
                daGrp.Fill(dtGrp)
                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("grp_ins_id").ToString()
                    itemData.Attributes("EmpName") = dtRow("emp_name").ToString()
                    itemData.Attributes("HireDate") = dtRow("hire_date").ToString()
                    itemData.Attributes("TerminationDate") = dtRow("termination_date").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrp.Dispose()
                daGrp.Dispose()
                conGrp.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNewSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_grpID As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If



        If context("grp_id").ToString <> "" Then
            l_grpID = context("grp_id").ToString
        End If

        If context("matchStr").ToString <> "" And context("grp_ins_id").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND (epi.fid_ssn LIKE '{0}' OR epi.emp_name LIKE '{0}' ) ", matchStr)
            query = " SELECT" & _
                                    " epi.grp_ins_id " & _
                                    " , epi.fid_ssn " & _
                                    ", epi.emp_name" & _
                                    ", TO_CHAR(epi.hire_date, 'MM-dd-yyyy')       hire_date " & _
                                    ", TO_CHAR(epi.termination_date, 'MM-dd-yyyy')    termination_date" & _
                    " FROM " & _
                                    " emp_pay_info_view    epi " & _
                       " WHERE " & _
                                        " epi.grp_id = " & l_grpID & _
                                        " AND  epi.emp_pay_info_id IS NULL " & _
                                        " AND  epi.grp_ins_id <> " & context("grp_ins_id").ToString & _
            EnterKeyCond

            Dim conGrp As New OracleConnection
            conGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            Dim cmd As New OracleCommand(query, conGrp)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try

                conGrp.Open()
                daGrp.Fill(dtGrp)
                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("grp_ins_id").ToString()
                    itemData.Attributes("EmpName") = dtRow("emp_name").ToString()
                    itemData.Attributes("HireDate") = dtRow("hire_date").ToString()
                    itemData.Attributes("TerminationDate") = dtRow("termination_date").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrp.Dispose()
                daGrp.Dispose()
                conGrp.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ConfirmToMove(ByVal NewGrpInsId As String, ByVal OldGrpInsId As String) As String
        Dim con As New OracleConnection
        Dim l_SqlConnstr As New ConnString
        con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ErrMsg As OracleParameter
        Dim result As String = ""

        Try
            query = "BEGIN" & _
                           " UPDATE emp_payroll_info SET grp_ins_id = :P_NEW_GRP_INS_ID WHERE grp_ins_id = :P_OLD_GRP_INS_ID ;" & _
                           " :P_MESSAGE := 'SUCCESS' ;" & _
                   " EXCEPTION " & _
                            " 	WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := 'Error while updating this Payroll Information move..' || SQLERRM ; " & _
                                    " ROLLBACK ;" & _
                    "END;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_NEW_GRP_INS_ID", OracleType.Number, 10).Value = NewGrpInsId
            cmd.Parameters.Add("P_OLD_GRP_INS_ID", OracleType.Number, 10).Value = OldGrpInsId
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format(ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
End Class
