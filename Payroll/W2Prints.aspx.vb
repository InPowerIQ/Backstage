'====================================================================================================================================================================================
'' Purpose : To Correct W2 Prints

'' History :

''  Who                          When                        What
'' --------------------------------------------------------------------------------
''  Shabitha S                  10-Mar-2017                 Initial
''
''  Saranya A                   31-Mar-2020                 Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''=====================================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Payroll_W2Prints
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim l_sqlConnStr As New ConnString
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rbBox12Cancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbBox14Cancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbStateTaxDetailsCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbLocalTaxDetailsCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetW2Prints(ByVal w2_print_id As String, ByVal w2_tax_year As String, ByVal record_type As String, ByVal group_number As String, ByVal SSN As String, ByVal w2_print_status As String, ByVal er_ein As String) As Hashtable
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As New Hashtable
        Dim dr As OracleDataReader
        Dim WhereCon As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result.Add("ErrMsg", "Session Expired")
            Return result
        End If

        WhereCon = " ( " &
                        " user IN ('YourRepName', 'ECS') " &
                    " OR " &
                        " wp.grp_id NOT IN (SELECT grp_id FROM view_rules) " &
                    " ) "


        If w2_tax_year <> "" Then
            WhereCon = WhereCon + " AND w2_tax_year = '" & w2_tax_year.ToUpper & "' "
        End If

        If w2_print_id <> "" Then
            WhereCon = WhereCon + " AND wp.w2_print_id = '" & w2_print_id.ToUpper & "' "
        End If

        If SSN <> "" Then
            WhereCon = WhereCon + " AND wp.emp_ssn = '" & SSN.ToUpper & "' "
        End If

        If w2_print_status <> "" Then
            WhereCon = WhereCon + " AND wp.w2_print_status = '" & w2_print_status.ToUpper & "' "
        End If

        If er_ein <> "" Then
            WhereCon = WhereCon + " AND wp.er_ein = '" & er_ein.ToUpper & "' "
        End If

        If record_type <> "" Then
            WhereCon = WhereCon + " AND wp.record_type = '" & record_type.ToUpper & "' "
        End If


        If group_number <> "" Then
            WhereCon = WhereCon + " AND wp.group_number = '" & group_number.ToUpper & "' "
        End If


        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                             " wp.w2_print_id " & _
                             " , wp.w2_tax_year " & _
                             " , wp.record_type " & _
                             " , wp.group_number " & _
                             " , wp.emp_ssn " & _
                             " , wp.er_ein " & _
                             " , wp.box_01_fit_wages " & _
                             " , wp.box_02_fit_tax " & _
                             " , wp.w2_print_status " & _
                             " , wp.box_03_fica_wages " & _
                             " , wp.box_04_fica_tax " & _
                             " , wp.box_05_medi_wages " & _
                             " , wp.box_06_medi_tax " & _
                             " , wp.er_legal_name " & _
                             " , wp.control_number " & _
                             " , wp.er_location_address " & _
                             " , wp.er_delivery_address " & _
                             " , wp.er_city " & _
                             " , wp.er_state " & _
                             " , wp.er_zip " & _
                             " , wp.ee_last_name " & _
                             " , wp.ee_suffix " & _
                             " , wp.ee_first_name " & _
                             " , wp.ee_middle_initial " & _
                             " , wp.ee_location_address " & _
                             " , wp.ee_delivery_address " & _
                             " , wp.ee_city " & _
                             " , wp.ee_state " & _
                             " , wp.ee_zip " & _
                             " , wp.ee_zip_extn " & _
                             " , wp.box_13_stat_emp_flag " & _
                             " , wp.box_13_retire_flag " & _
                             " , wp.box_13_3rd_pty_sick " & _
                             " , wp.box_07_ss_tips " & _
                             " , wp.box_08_alloc_tips " & _
                             " , wp.box_09_eic_tax " & _
                             " , wp.box_10_dep_care " & _
                             " , wp.box_11_nonqual_plan " & _
                " FROM " & _
                             " w2_prints wp " & _
                " WHERE " & WhereCon & _
                " ORDER BY " & _
                             " wp.w2_print_id "


            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result.Add("w2_print_id", dr("w2_print_id").ToString)
                result.Add("w2_tax_year", dr("w2_tax_year").ToString)
                result.Add("record_type", dr("record_type").ToString)
                result.Add("group_number", dr("group_number").ToString)
                result.Add("emp_ssn", dr("emp_ssn").ToString)
                result.Add("box_01_fit_wages", String.Format("{0:n}", dr("box_01_fit_wages")))
                result.Add("box_02_fit_tax", String.Format("{0:n}", dr("box_02_fit_tax")))
                result.Add("w2_print_status", dr("w2_print_status").ToString)
                result.Add("er_ein", dr("er_ein").ToString)
                result.Add("box_03_fica_wages", String.Format("{0:n}", dr("box_03_fica_wages")))
                result.Add("box_04_fica_tax", String.Format("{0:n}", dr("box_04_fica_tax")))
                result.Add("box_05_medi_wages", String.Format("{0:n}", dr("box_05_medi_wages")))
                result.Add("box_06_medi_tax", String.Format("{0:n}", dr("box_06_medi_tax")))
                result.Add("er_legal_name", dr("er_legal_name").ToString)
                result.Add("control_number", dr("control_number").ToString)
                result.Add("er_location_address", dr("er_location_address").ToString)
                result.Add("er_delivery_address", dr("er_delivery_address").ToString)
                result.Add("er_city", dr("er_city").ToString)
                result.Add("er_state", dr("er_state").ToString)
                result.Add("er_zip", dr("er_zip").ToString)
                result.Add("ee_last_name", dr("ee_last_name").ToString)
                result.Add("ee_suffix", dr("ee_suffix").ToString)
                result.Add("ee_first_name", dr("ee_first_name").ToString)
                result.Add("ee_middle_initial", dr("ee_middle_initial").ToString)
                result.Add("ee_location_address", dr("ee_location_address").ToString)
                result.Add("ee_delivery_address", dr("ee_delivery_address").ToString)
                result.Add("ee_city", dr("ee_city").ToString)
                result.Add("ee_state", dr("ee_state").ToString)
                result.Add("ee_zip_extn", dr("ee_zip_extn").ToString)

                result.Add("box_08_alloc_tips", String.Format("{0:n}", dr("box_08_alloc_tips")))
                result.Add("box_09_eic_tax", String.Format("{0:n}", dr("box_09_eic_tax")))
                result.Add("box_10_dep_care", String.Format("{0:n}", dr("box_10_dep_care")))
                result.Add("box_11_nonqual_plan", String.Format("{0:n}", dr("box_11_nonqual_plan")))
                result.Add("box_07_ss_tips", String.Format("{0:n}", dr("box_07_ss_tips")))

                result.Add("box_13_stat_emp_flag", dr("box_13_stat_emp_flag").ToString)
                result.Add("box_13_retire_flag", dr("box_13_retire_flag").ToString)
                result.Add("box_13_3rd_pty_sick", dr("box_13_3rd_pty_sick").ToString)
                result.Add("ee_zip", dr("ee_zip").ToString)
                result.Add("ErrMsg", "SUCCESS")
            Else
                result.Add("w2_print_id", "")
                result.Add("w2_tax_year", "")
                result.Add("record_type", "")
                result.Add("group_number", "")
                result.Add("emp_ssn", "")
                result.Add("box_01_fit_wages", "")
                result.Add("box_02_fit_tax", "")
                result.Add("w2_print_status", "")
                result.Add("er_ein", "")
                result.Add("box_03_fica_wages", "")
                result.Add("box_04_fica_tax", "")
                result.Add("box_05_medi_wages", "")
                result.Add("box_06_medi_tax", "")
                result.Add("er_legal_name", "")
                result.Add("control_number", "")
                result.Add("er_location_address", "")
                result.Add("er_delivery_address", "")
                result.Add("er_city", "")
                result.Add("er_state", "")
                result.Add("er_zip", "")
                result.Add("ee_last_name", "")
                result.Add("ee_suffix", "")
                result.Add("ee_first_name", "")
                result.Add("ee_middle_initial", "")
                result.Add("ee_location_address", "")
                result.Add("ee_delivery_address", "")
                result.Add("ee_city", "")
                result.Add("ee_state", "")
                result.Add("ee_zip_extn", "")
                result.Add("box_08_alloc_tips", "")
                result.Add("box_09_eic_tax", "")
                result.Add("box_10_dep_care", "")
                result.Add("box_11_nonqual_plan", "")
                result.Add("box_07_ss_tips", "")
                result.Add("box_13_stat_emp_flag", "")
                result.Add("box_13_retire_flag", "")
                result.Add("box_13_3rd_pty_sick", "")
                result.Add("ee_zip", "")
                result.Add("ErrMsg", "SUCCESS")
                ''   result = result + "|" + dr("w2_print_id").ToString + "|" + dr("w2_tax_year").ToString + "|" + dr("record_type").ToString + "|" + dr("group_number").ToString + "|" + dr("emp_ssn").ToString + "|" + dr("er_ein").ToString + "|" + dr("box_01_fit_wages").ToString + "|" + dr("box_02_fit_tax").ToString + "|" + dr("w2_print_status").ToString + "|" + dr("box_03_fica_wages").ToString + "|" + dr("box_04_fica_tax").ToString + "|" + dr("box_05_medi_wages").ToString + "|" + dr("box_06_medi_tax").ToString + "|" + dr("er_legal_name").ToString + "|" + dr("control_number").ToString + "|" + dr("er_location_address").ToString + "|" + dr("er_delivery_address").ToString + "|" + dr("er_city").ToString + "|" + dr("er_state").ToString + +"|" + dr("er_zip").ToString + "|" + dr("ee_last_name").ToString + "|" + dr("ee_suffix").ToString + "|" + dr("ee_first_name").ToString + "|" + dr("ee_middle_initial").ToString + "|" + dr("ee_location_address").ToString + "|" + dr("ee_delivery_address").ToString + "|" + dr("ee_city").ToString + "|" + dr("ee_state").ToString + "|" + dr("ee_zip").ToString + "|" + dr("ee_zip_extn").ToString + "|" + dr("box_07_ss_tips").ToString + "|" + dr("box_08_alloc_tips").ToString + "|" + dr("box_09_eic_tax").ToString + "|" + dr("box_10_dep_care").ToString + "|" + dr("box_11_nonqual_plan").ToString + "|" + dr("box_13_stat_emp_flag").ToString + "|" + dr("box_13_retire_flag").ToString + "|" + dr("box_13_3rd_pty_sick").ToString
                'result = res + "|" + String.Format("{0}|{1}|{2}|{3}|{4}|{5}|{6}|{8}|{9}|{10}|{11}|{12}|{13}|{14}|{15}|{16}|{17}|{18}|{19}|{20}|{21}|{22}|{23}|{24}|{25}|{26}|{27}|{28}|{29}|{30}|{31}|{32}|{33}|{34}|{35}|{36}|{37}", dr("w2_print_id").ToString, dr("w2_tax_year").ToString, dr("record_type").ToString, dr("group_number").ToString, dr("emp_ssn").ToString, dr("box_01_fit_wages").ToString, dr("box_02_fit_tax").ToString, dr("w2_print_status").ToString, dr("er_ein").ToString, dr("box_03_fica_wages").ToString, dr("box_04_fica_tax").ToString, dr("box_05_medi_wages").ToString, dr("box_06_medi_tax").ToString, dr("er_legal_name").ToString, dr("control_number").ToString, dr("er_location_address").ToString, dr("er_delivery_address").ToString, dr("er_city").ToString, dr("er_state").ToString, dr("er_zip").ToString, dr("ee_last_name").ToString, dr("ee_suffix").ToString, dr("ee_first_name").ToString, dr("ee_middle_initial").ToString, dr("ee_location_address").ToString, dr("ee_delivery_address").ToString, dr("ee_city").ToString, dr("ee_state").ToString, dr("ee_zip_extn").ToString, dr("box_08_alloc_tips").ToString, dr("box_09_eic_tax").ToString, dr("box_10_dep_care").ToString, dr("box_11_nonqual_plan").ToString, dr("box_07_ss_tips").ToString, dr("box_13_stat_emp_flag").ToString, dr("box_13_retire_flag").ToString, dr("box_13_3rd_pty_sick").ToString, dr("ee_zip").ToString)
            End If

            dr.Close()
        Catch ex As Exception
            result.Add("ErrMsg", ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindW2PrintBox12(ByVal w2_print_id As Int32, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of W2Printbox12)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daW2Printbox12 As New OracleDataAdapter
        Dim dsW2Printbox12 As New DataSet
        Dim query As String = ""
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_W2Printbox12 As New W2Printbox12
        Dim W2Printbox12List As New System.Collections.Generic.List(Of W2Printbox12)
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            l_W2Printbox12 = New W2Printbox12
            l_W2Printbox12.ErrMsg = "Session Expired"
            W2Printbox12List.Add(l_W2Printbox12)
            Return W2Printbox12List
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY wpb12.box_code " & ""
        End If

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                ElseIf filterExpressionVal <> "" Then
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                    " SELECT " & _
                                            " wpb12.w2_print_box12_id " & _
                                            " , wpb12.box_code " & _
                                            " , wpb12.box_amount " & _
                                    " FROM " & _
                                            "  w2_print_box12   wpb12" & _
                                    " WHERE " & _
                                            " wpb12.w2_print_id = " & w2_print_id & _
                                                l_sortExpression & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daW2Printbox12.SelectCommand = cmd
            daW2Printbox12.Fill(dsW2Printbox12)

            For Each drW2Printbox12 As DataRow In dsW2Printbox12.Tables(0).Rows
                l_W2Printbox12 = New W2Printbox12
                l_W2Printbox12.w2_print_box12_id = drW2Printbox12("w2_print_box12_id").ToString
                l_W2Printbox12.box_code = drW2Printbox12("box_code").ToString
                l_W2Printbox12.box_amount = String.Format("{0:n}", drW2Printbox12("box_amount"))
                l_W2Printbox12.ErrMsg = "SUCCESS"
                W2Printbox12List.Add(l_W2Printbox12)
            Next

        Catch ex As Exception
            l_W2Printbox12 = New W2Printbox12
            l_W2Printbox12.ErrMsg = ex.Message.ToString.Replace("""", "'")
            W2Printbox12List.Add(l_W2Printbox12)
        Finally
            dsW2Printbox12.Clear()
            daW2Printbox12.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return W2Printbox12List
    End Function
    Public Class W2Printbox12
        Private _w2_print_box12_id As String
        Private _box_code As String
        Private _box_amount As String
        Private _ErrMsg As String
        Public Property w2_print_box12_id() As String
            Get
                Return Me._w2_print_box12_id
            End Get

            Set(ByVal value As String)
                If Me._w2_print_box12_id <> value Then
                    Me._w2_print_box12_id = value
                End If

            End Set
        End Property

        Public Property box_code() As String
            Get
                Return Me._box_code
            End Get

            Set(ByVal value As String)
                If Me._box_code <> value Then
                    Me._box_code = value
                End If

            End Set
        End Property


        Public Property box_amount() As String
            Get
                Return Me._box_amount
            End Get

            Set(ByVal value As String)
                If Me._box_amount <> value Then
                    Me._box_amount = value
                End If

            End Set
        End Property


        Public Property ErrMsg() As String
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
    Public Shared Function BindW2PrintBox14(ByVal w2_print_id As Int32, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of W2Printbox14)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daW2Printbox14 As New OracleDataAdapter
        Dim dsW2Printbox14 As New DataSet
        Dim query As String = ""
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_W2Printbox14 As New W2Printbox14
        Dim W2Printbox14List As New System.Collections.Generic.List(Of W2Printbox14)
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            l_W2Printbox14 = New W2Printbox14
            l_W2Printbox14.ErrMsg = "Session Expired"
            W2Printbox14List.Add(l_W2Printbox14)
            Return W2Printbox14List
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY wpb14.box_print_value " & ""
        End If

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                ElseIf filterExpressionVal <> "" Then
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                " SELECT" & _
                                        " wpb14.w2_print_box14_id " & _
                                        " , wpb14.box_print_value " & _
                                        " , wpb14.box_code " & _
                                        " , wpb14.box_amount " & _
                                " FROM " & _
                                        " w2_print_box14 wpb14" & _
                                " WHERE " & _
                                        " wpb14.w2_print_id = " & w2_print_id & _
                                         l_sortExpression & _
                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper


            con.Open()
            cmd = New OracleCommand(query, con)
            daW2Printbox14.SelectCommand = cmd
            daW2Printbox14.Fill(dsW2Printbox14)

            For Each drW2Printbox114 As DataRow In dsW2Printbox14.Tables(0).Rows
                l_W2Printbox14 = New W2Printbox14
                l_W2Printbox14.w2_print_box14_id = drW2Printbox114("w2_print_box14_id").ToString
                l_W2Printbox14.box_print_value = drW2Printbox114("box_print_value").ToString
                l_W2Printbox14.box_code = drW2Printbox114("box_code").ToString
                l_W2Printbox14.box_amount = String.Format("{0:n}", drW2Printbox114("box_amount"))
                l_W2Printbox14.ErrMsg = "SUCCESS"
                W2Printbox14List.Add(l_W2Printbox14)
            Next
        Catch ex As Exception
            l_W2Printbox14 = New W2Printbox14
            l_W2Printbox14.ErrMsg = ex.Message.ToString.Replace("""", "'")
            W2Printbox14List.Add(l_W2Printbox14)
        Finally
            dsW2Printbox14.Clear()
            daW2Printbox14.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return W2Printbox14List
    End Function
    Public Class W2Printbox14
        Private _w2_print_box14_id As String
        Private _box_print_value As String
        Private _box_code As String
        Private _box_amount As String
        Private _ErrMsg As String
        Public Property w2_print_box14_id() As String
            Get
                Return Me._w2_print_box14_id
            End Get

            Set(ByVal value As String)
                If Me._w2_print_box14_id <> value Then
                    Me._w2_print_box14_id = value
                End If
            End Set
        End Property
        Public Property box_print_value() As String
            Get
                Return Me._box_print_value
            End Get

            Set(ByVal value As String)
                If Me._box_print_value <> value Then
                    Me._box_print_value = value
                End If
            End Set
        End Property
        Public Property box_code() As String
            Get
                Return Me._box_code
            End Get

            Set(ByVal value As String)
                If Me._box_code <> value Then
                    Me._box_code = value
                End If
            End Set
        End Property
        Public Property box_amount() As String
            Get
                Return Me._box_amount
            End Get

            Set(ByVal value As String)
                If Me._box_amount <> value Then
                    Me._box_amount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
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
    Public Shared Function BindW2PrintStateTaxDetails(ByVal w2_print_id As Int32, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of W2PrintStateTaxDetails)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daW2PrintStateTaxDetails As New OracleDataAdapter
        Dim dsW2PrintStateTaxDetails As New DataSet
        Dim query As String = ""
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_W2PrintStateTaxDetails As New W2PrintStateTaxDetails
        Dim W2PrintStateTaxDetailsList As New System.Collections.Generic.List(Of W2PrintStateTaxDetails)
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            l_W2PrintStateTaxDetails = New W2PrintStateTaxDetails
            l_W2PrintStateTaxDetails.ErrMsg = "Session Expired"
            W2PrintStateTaxDetailsList.Add(l_W2PrintStateTaxDetails)
            Return W2PrintStateTaxDetailsList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY wps.state_code " & ""
        End If

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                ElseIf filterExpressionVal <> "" Then
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                    " SELECT" & _
                                                " wps.w2_print_state_id " & _
                                                " , wps.state_code " & _
                                                " , wps.state_id_number " & _
                                                " , wps.state_wage " & _
                                                " , wps.state_tax " & _
                                    " FROM " & _
                                                " w2_print_states wps " & _
                                    " WHERE " & _
                                                " wps.w2_print_id = " & w2_print_id & _
                                                l_sortExpression & _
                    " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daW2PrintStateTaxDetails.SelectCommand = cmd
            daW2PrintStateTaxDetails.Fill(dsW2PrintStateTaxDetails)

            For Each drW2PrintStateTaxDetails As DataRow In dsW2PrintStateTaxDetails.Tables(0).Rows
                l_W2PrintStateTaxDetails = New W2PrintStateTaxDetails
                l_W2PrintStateTaxDetails.w2_print_state_id = drW2PrintStateTaxDetails("w2_print_state_id").ToString
                l_W2PrintStateTaxDetails.state_code = drW2PrintStateTaxDetails("state_code").ToString
                l_W2PrintStateTaxDetails.state_id_number = drW2PrintStateTaxDetails("state_id_number").ToString
                l_W2PrintStateTaxDetails.state_wage = String.Format("{0:n}", drW2PrintStateTaxDetails("state_wage"))
                l_W2PrintStateTaxDetails.state_tax = String.Format("{0:n}", drW2PrintStateTaxDetails("state_tax"))
                l_W2PrintStateTaxDetails.ErrMsg = "SUCCESS"
                W2PrintStateTaxDetailsList.Add(l_W2PrintStateTaxDetails)
            Next
        Catch ex As Exception
            l_W2PrintStateTaxDetails = New W2PrintStateTaxDetails
            l_W2PrintStateTaxDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
            W2PrintStateTaxDetailsList.Add(l_W2PrintStateTaxDetails)
        Finally
            dsW2PrintStateTaxDetails.Clear()
            daW2PrintStateTaxDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return W2PrintStateTaxDetailsList
    End Function
    Public Class W2PrintStateTaxDetails
        Private _w2_print_state_id As String
        Private _state_code As String
        Private _state_id_number As String
        Private _state_wage As String
        Private _state_tax As String
        Private _ErrMsg As String
        Public Property w2_print_state_id() As String
            Get
                Return Me._w2_print_state_id
            End Get

            Set(ByVal value As String)
                If Me._w2_print_state_id <> value Then
                    Me._w2_print_state_id = value
                End If
            End Set
        End Property
        Public Property state_code() As String
            Get
                Return Me._state_code
            End Get

            Set(ByVal value As String)
                If Me._state_code <> value Then
                    Me._state_code = value
                End If
            End Set
        End Property
        Public Property state_id_number() As String
            Get
                Return Me._state_id_number
            End Get

            Set(ByVal value As String)
                If Me._state_id_number <> value Then
                    Me._state_id_number = value
                End If
            End Set
        End Property
        Public Property state_wage() As String
            Get
                Return Me._state_wage
            End Get

            Set(ByVal value As String)
                If Me._state_wage <> value Then
                    Me._state_wage = value
                End If
            End Set
        End Property
        Public Property state_tax() As String
            Get
                Return Me._state_tax
            End Get

            Set(ByVal value As String)
                If Me._state_tax <> value Then
                    Me._state_tax = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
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
    Public Shared Function BindW2PrintLocalTaxDetails(ByVal w2_print_id As Int32, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of W2PrintLocalTaxDetails)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daW2PrintLocalTaxDetails As New OracleDataAdapter
        Dim dsW2PrintLocalTaxDetails As New DataSet
        Dim query As String = ""
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String
        Dim l_W2PrintLocalTaxDetails As New W2PrintLocalTaxDetails
        Dim W2PrintLocalTaxDetailsList As New System.Collections.Generic.List(Of W2PrintLocalTaxDetails)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_W2PrintLocalTaxDetails = New W2PrintLocalTaxDetails
            l_W2PrintLocalTaxDetails.ErrMsg = "Session Expired"
            W2PrintLocalTaxDetailsList.Add(l_W2PrintLocalTaxDetails)
            Return W2PrintLocalTaxDetailsList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY wpl.locality_name " & ""
        End If

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next



        Try
            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                     " SELECT" & _
                                                " wpl.w2_print_local_id " & _
                                                " , wpl.local_wage " & _
                                                " , wpl.local_tax " & _
                                                " , wpl.locality_name " & _
                                    " FROM " & _
                                                " w2_print_locals  wpl " & _
                                    " WHERE " & _
                                                " wpl.w2_print_id = " & w2_print_id & _
                                                l_sortExpression & _
                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daW2PrintLocalTaxDetails.SelectCommand = cmd
            daW2PrintLocalTaxDetails.Fill(dsW2PrintLocalTaxDetails)

            For Each drW2PrintLocalTaxDetails As DataRow In dsW2PrintLocalTaxDetails.Tables(0).Rows
                l_W2PrintLocalTaxDetails = New W2PrintLocalTaxDetails
                l_W2PrintLocalTaxDetails.w2_print_local_id = drW2PrintLocalTaxDetails("w2_print_local_id").ToString
                l_W2PrintLocalTaxDetails.local_wage = String.Format("{0:n}", drW2PrintLocalTaxDetails("local_wage"))
                l_W2PrintLocalTaxDetails.local_tax = String.Format("{0:n}", drW2PrintLocalTaxDetails("local_tax"))
                l_W2PrintLocalTaxDetails.locality_name = drW2PrintLocalTaxDetails("locality_name").ToString
                l_W2PrintLocalTaxDetails.ErrMsg = "SUCCESS"
                W2PrintLocalTaxDetailsList.Add(l_W2PrintLocalTaxDetails)
            Next
        Catch ex As Exception
            l_W2PrintLocalTaxDetails = New W2PrintLocalTaxDetails
            l_W2PrintLocalTaxDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
            W2PrintLocalTaxDetailsList.Add(l_W2PrintLocalTaxDetails)
        Finally
            dsW2PrintLocalTaxDetails.Clear()
            daW2PrintLocalTaxDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return W2PrintLocalTaxDetailsList
    End Function
    Public Class W2PrintLocalTaxDetails
        Private _w2_print_local_id As String
        Private _local_wage As String
        Private _local_tax As String
        Private _locality_name As String
        Private _ErrMsg As String
        Public Property w2_print_local_id() As String
            Get
                Return Me._w2_print_local_id
            End Get

            Set(ByVal value As String)
                If Me._w2_print_local_id <> value Then
                    Me._w2_print_local_id = value
                End If
            End Set
        End Property
        Public Property local_wage() As String
            Get
                Return Me._local_wage
            End Get

            Set(ByVal value As String)
                If Me._local_wage <> value Then
                    Me._local_wage = value
                End If
            End Set
        End Property
        Public Property local_tax() As String
            Get
                Return Me._local_tax
            End Get

            Set(ByVal value As String)
                If Me._local_tax <> value Then
                    Me._local_tax = value
                End If
            End Set
        End Property
        Public Property locality_name() As String
            Get
                Return Me._locality_name
            End Get

            Set(ByVal value As String)
                If Me._locality_name <> value Then
                    Me._locality_name = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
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
    Public Shared Function ManageW2Prints(ByVal w2_print_id As String, ByVal Mode As String, w2_tax_year As String, ByVal record_type As String, ByVal group_number As String, ByVal emp_ssn As String,
                                           ByVal er_ein As String, ByVal box_01_fit_wages As String, ByVal box_02_fit_tax As String, ByVal w2_print_status As String,
                                            ByVal box_03_fica_wages As String, ByVal box_04_fica_tax As String, ByVal box_05_medi_wages As String, ByVal box_06_medi_tax As String,
                                             ByVal er_legal_name As String, ByVal control_number As String, ByVal er_location_address As String, ByVal er_delivery_address As String,
                                             ByVal er_city As String, ByVal er_state As String, ByVal er_zip As String, ByVal ee_last_name As String,
                                             ByVal ee_suffix As String, ByVal ee_first_name As String, ByVal ee_middle_initial As String, ByVal ee_location_address As String,
                                              ByVal ee_delivery_address As String, ByVal ee_city As String, ByVal ee_state As String, ByVal ee_zip As String, ByVal ee_zip_extn As String,
                                               ByVal box_07_ss_tips As String, ByVal box_08_alloc_tips As String, ByVal box_09_eic_tax As String, ByVal box_10_dep_care As String,
                                                ByVal box_11_nonqual_plan As String, ByVal box_13_stat_emp_flag As String, ByVal box_13_retire_flag As String, ByVal box_13_3rd_pty_sick As String) As String
        Dim query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        Dim l_w2printid As New OracleParameter
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))



            If Mode = "UPDATE" Then
                query = " BEGIN " & _
                            " IF :P_MODE = 'UPDATE' THEN " & _
                                    " UPDATE " & _
                                            " w2_prints " & _
                                    " SET " & _
                                            " w2_tax_year = :P_W2_TAX_YEAR " & _
                                            " , record_type = :P_RECORD_TYPE " & _
                                            " , group_number = :P_GROUP_NUMBER " & _
                                            " , emp_ssn = :P_EMP_SSN " & _
                                            " , er_ein = :P_ER_EIN " & _
                                            " , box_01_fit_wages = :P_BOX_01_FIT_WAGES " & _
                                            " , box_02_fit_tax = :P_BOX_02_FIT_TAX " & _
                                            " , w2_print_status = :P_W2_PRINT_STATUS " & _
                                            " , box_03_fica_wages = :P_BOX_03_FICA_WAGES " & _
                                            " , box_04_fica_tax = :P_BOX_04_FICA_TAX " & _
                                            " , box_05_medi_wages = :P_BOX_05_MEDI_WAGES " & _
                                            " , box_06_medi_tax = :P_BOX_06_MEDI_TAX " & _
                                            " , er_legal_name = :P_ER_LEGAL_NAME " & _
                                            " , control_number = :P_ER_CONTROL_NUMBER " & _
                                            " , er_location_address = :P_ER_LOCATION_ADDRESS " & _
                                            " , er_delivery_address = :P_ER_DELIVERY_ADDRESS " & _
                                            " , er_city = :P_ER_CITY " & _
                                            " , er_state = :P_ER_STATE " & _
                                            " , er_zip = :P_ER_ZIP " & _
                                            " , ee_last_name = :P_EE_LAST_NAME " & _
                                            " , ee_suffix = :P_EE_SUFFIX " & _
                                            " , ee_first_name = :P_EE_FIRST_NAME " & _
                                            " , ee_middle_initial = :P_EE_MIDDLE_INITIAL " & _
                                            " , ee_location_address = :P_EE_LOCATION_ADDRESS " & _
                                            " , ee_delivery_address = :P_EE_DELIVERY_ADDRESS " & _
                                            " , ee_city = :P_EE_CITY " & _
                                            " , ee_state = :P_EE_STATE " & _
                                            " , ee_zip = :P_EE_ZIP " & _
                                            " , ee_zip_extn = :P_EE_ZIP_EXTN " & _
                                            " , box_13_stat_emp_flag =  :P_BOX_13_STAT_EMP_FLAG " & _
                                            " , box_13_retire_flag = :P_BOX_13_RETIRE_FLAG " & _
                                            " , box_13_3rd_pty_sick = :P_BOX_13_3RD_PTY_SICK " & _
                                            " , box_07_ss_tips = :P_BOX_07_SS_TIPS " & _
                                            " , box_08_alloc_tips = :P_BOX_08_ALLOC_TIPS " & _
                                            " , box_09_eic_tax = :P_BOX_09_EIC_TIPS " & _
                                            " , box_10_dep_care = :P_BOX_10_DEP_CARE " & _
                                            " , box_11_nonqual_plan = :P_BOX_11_NONQUAL_PLAN " & _
                                " WHERE " & _
                                            " w2_print_id  = :P_W2_PRINT_ID ; " & _
                    " END IF ;  " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                         " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINTS -' || SQLERRM ; " & _
                                " ROLLBACK ; " & _
                    " END ; "

                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text

                l_w2printid = New OracleParameter("P_W2_PRINT_ID", OracleType.Number, 10)
                If w2_print_id = "" Then
                    l_w2printid.Value = DBNull.Value
                Else
                    l_w2printid.Value = w2_print_id
                End If
                cmd.Parameters.Add(l_w2printid)

                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_W2_TAX_YEAR", OracleType.VarChar, 38).Value = w2_tax_year
                cmd.Parameters.Add("P_RECORD_TYPE", OracleType.VarChar, 10).Value = record_type
                cmd.Parameters.Add("P_GROUP_NUMBER", OracleType.VarChar, 10).Value = group_number
                cmd.Parameters.Add("P_EMP_SSN", OracleType.VarChar, 9).Value = emp_ssn
                cmd.Parameters.Add("P_ER_EIN", OracleType.VarChar, 9).Value = er_ein
                cmd.Parameters.Add("P_BOX_01_FIT_WAGES", OracleType.Number, 13).Value = box_01_fit_wages
                cmd.Parameters.Add("P_BOX_02_FIT_TAX", OracleType.Number, 13).Value = box_02_fit_tax
                cmd.Parameters.Add("P_W2_PRINT_STATUS", OracleType.VarChar, 10).Value = w2_print_status
                cmd.Parameters.Add("P_BOX_03_FICA_WAGES", OracleType.Number, 13).Value = box_03_fica_wages
                cmd.Parameters.Add("P_BOX_04_FICA_TAX", OracleType.Number, 13).Value = IIf(box_04_fica_tax <> "", box_04_fica_tax, DBNull.Value)
                cmd.Parameters.Add("P_BOX_05_MEDI_WAGES", OracleType.Number, 13).Value = box_05_medi_wages
                cmd.Parameters.Add("P_BOX_06_MEDI_TAX", OracleType.Number, 13).Value = box_06_medi_tax
                cmd.Parameters.Add("P_ER_LEGAL_NAME", OracleType.VarChar, 57).Value = er_legal_name

                cmd.Parameters.Add("P_ER_DELIVERY_ADDRESS", OracleType.VarChar, 40).Value = er_delivery_address
                cmd.Parameters.Add("P_ER_CITY", OracleType.VarChar, 30).Value = er_city
                cmd.Parameters.Add("P_ER_STATE", OracleType.VarChar, 2).Value = er_state
                cmd.Parameters.Add("P_ER_ZIP", OracleType.VarChar, 10).Value = er_zip

                cmd.Parameters.Add("P_EE_LAST_NAME", OracleType.VarChar, 40).Value = ee_last_name
                cmd.Parameters.Add("P_EE_FIRST_NAME", OracleType.VarChar, 40).Value = ee_first_name
                cmd.Parameters.Add("P_EE_DELIVERY_ADDRESS", OracleType.VarChar, 40).Value = ee_delivery_address
                cmd.Parameters.Add("P_EE_CITY", OracleType.VarChar, 30).Value = ee_city
                cmd.Parameters.Add("P_EE_STATE", OracleType.VarChar, 2).Value = ee_state
                cmd.Parameters.Add("P_EE_ZIP", OracleType.VarChar, 5).Value = ee_zip


                cmd.Parameters.Add("P_BOX_13_STAT_EMP_FLAG", OracleType.VarChar, 1).Value = box_13_stat_emp_flag
                cmd.Parameters.Add("P_BOX_13_RETIRE_FLAG", OracleType.VarChar, 1).Value = box_13_retire_flag
                cmd.Parameters.Add("P_BOX_13_3RD_PTY_SICK", OracleType.VarChar, 1).Value = box_13_3rd_pty_sick
                cmd.Parameters.Add("P_BOX_07_SS_TIPS", OracleType.Number, 13).Value = box_07_ss_tips
                cmd.Parameters.Add("P_BOX_08_ALLOC_TIPS", OracleType.Number, 13).Value = box_08_alloc_tips
                cmd.Parameters.Add("P_BOX_09_EIC_TIPS", OracleType.Number, 13).Value = box_09_eic_tax
                cmd.Parameters.Add("P_BOX_10_DEP_CARE", OracleType.Number, 13).Value = box_10_dep_care
                cmd.Parameters.Add("P_BOX_11_NONQUAL_PLAN", OracleType.Number, 13).Value = box_11_nonqual_plan

                cmd.Parameters.Add("P_ER_LOCATION_ADDRESS", OracleType.VarChar, 40).Value = IIf(er_location_address <> "", er_location_address, DBNull.Value)
                cmd.Parameters.Add("P_EE_LOCATION_ADDRESS", OracleType.VarChar, 40).Value = IIf(ee_location_address <> "", ee_location_address, DBNull.Value)
                cmd.Parameters.Add("P_EE_SUFFIX", OracleType.VarChar, 10).Value = IIf(ee_suffix <> "", ee_suffix, DBNull.Value)
                cmd.Parameters.Add("P_EE_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = IIf(ee_middle_initial <> "", ee_middle_initial, DBNull.Value)
                cmd.Parameters.Add("P_EE_ZIP_EXTN", OracleType.VarChar, 5).Value = IIf(ee_zip_extn <> "", ee_zip_extn, DBNull.Value)
                cmd.Parameters.Add("P_ER_CONTROL_NUMBER", OracleType.VarChar, 20).Value = IIf(control_number <> "", control_number, DBNull.Value)

            ElseIf Mode = "DELETE" Then

                query = " BEGIN " & _
                                " DELETE FROM w2_prints WHERE w2_print_id  = :P_W2_PRINT_ID ; " & _
                                " :P_MESSAGE := 'SUCCESS'; " & _
                        " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_BOX12 -' || SQLERRM ; " & _
                                    " ROLLBACK ; " & _
                        " END ; "

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_W2_PRINT_ID", OracleType.Number, 10).Value = w2_print_id
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_w2printid.Value = ""
                End If
                result = "SUCCESS|" + l_w2printid.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageBox12(ByVal Mode As String, ByVal w2_print_id As String, ByVal w2_print_box12_id As String, ByVal box_code As String, ByVal box_amount As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_w2_print_box12_id As New OracleParameter
        Dim query As String = ""
        Dim result As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = (l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            If Mode <> "DELETE" Then
                query = " BEGIN " & _
                            " IF :P_MODE = 'INSERT' THEN " & _
                                        " INSERT INTO " & _
                                            " w2_print_box12 ( " & _
                                                            " w2_print_id " & _
                                                            " , box_code " & _
                                                            " , box_amount " & _
                                                        " ) " & _
                                    " VALUES ( " & _
                                            " :P_W2_PRINT_ID " & _
                                            " , :P_BOX_CODE " & _
                                            " , :P_BOX_AMOUNT " & _
                                            " ) " & _
                                    " RETURNING " & _
                                            " w2_print_box12_id " & _
                                    " INTO " & _
                                            " :P_W2_PRINT_BOX12_ID ; " & _
                            " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                    " UPDATE " & _
                                            " w2_print_box12 " & _
                                    " SET " & _
                                            "  box_code = :P_BOX_CODE " & _
                                            " , box_amount = :P_BOX_AMOUNT " & _
                                    " WHERE " & _
                                            " w2_print_box12_id = :P_W2_PRINT_BOX12_ID ; " & _
                            " END IF ; " & _
                                            " :P_MESSAGE := 'SUCCESS'; " & _
                            " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_BOX12 -' || SQLERRM ; " & _
                                                    " ROLLBACK ; " & _
                            " END ; "


                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text

                l_w2_print_box12_id = New OracleParameter("P_W2_PRINT_BOX12_ID", OracleType.Number, 10)
                l_w2_print_box12_id.Direction = Data.ParameterDirection.InputOutput

                If Mode = "UPDATE" Then
                    l_w2_print_box12_id.Value = w2_print_box12_id
                Else
                    l_w2_print_box12_id.Value = DBNull.Value
                End If

                cmd.Parameters.Add(l_w2_print_box12_id)
                ''cmd.Parameters.Add("P_W2_PRINT_BOX12_ID", OracleType.Number, 10).Value = w2_print_box12_id
                cmd.Parameters.Add("P_BOX_CODE", OracleType.VarChar, 2).Value = box_code
                cmd.Parameters.Add("P_BOX_AMOUNT", OracleType.Number, 13).Value = box_amount
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_W2_PRINT_ID", OracleType.Number, 10).Value = w2_print_id


            ElseIf Mode = "DELETE" Then
                query = " BEGIN " & _
                                    " DELETE FROM w2_print_box12 WHERE w2_print_box12_id = :P_W2_PRINT_BOX12_ID; " & _
                                     " :P_MESSAGE := 'SUCCESS'; " & _
                        " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_BOX12 -' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                        " END ; "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_W2_PRINT_BOX12_ID", OracleType.Number, 10).Value = w2_print_box12_id

            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_w2_print_box12_id.Value = ""
                End If
                result = "SUCCESS|" + l_w2_print_box12_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageBox14(ByVal Mode As String, ByVal w2_print_id As String, ByVal w2_print_box14_id As String, ByVal box_print_value As String, ByVal box_code As String, ByVal box_amount As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim query As String = ""
        Dim ErrMsg As New OracleParameter
        Dim l_w2_print_box14_id As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = (l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            If Mode <> "DELETE" Then
                query = " BEGIN " & _
                                " IF :P_MODE = 'INSERT' THEN " & _
                                        " INSERT INTO " & _
                                                " w2_print_box14 ( " & _
                                                                   " w2_print_id " & _
                                                                   " , box_print_value " & _
                                                                   " , box_code " & _
                                                                   " , box_amount " & _
                                                                 " ) " & _
                                        " VALUES ( " & _
                                            " :P_W2_PRINT_ID " & _
                                            " , :P_BOX_PRINT_VALUE " & _
                                            " , :P_BOX_CODE " & _
                                            " , :P_BOX_AMOUNT " & _
                                            " ) " & _
                                    " RETURNING " & _
                                            " w2_print_box14_id " & _
                                    " INTO " & _
                                            " :P_W2_PRINT_BOX14_ID ; " & _
                                " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                        " w2_print_box14 " & _
                                                " SET " & _
                                                        " box_print_value = :P_BOX_PRINT_VALUE " & _
                                                        " , box_code = :P_BOX_CODE " & _
                                                        " , box_amount = :P_BOX_AMOUNT " & _
                                                " WHERE " & _
                                                        " w2_print_box14_id = :P_W2_PRINT_BOX14_ID ; " & _
                                " END IF ; " & _
                                                    " :P_MESSAGE := 'SUCCESS'; " & _
                                " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_BOX14 -' || SQLERRM ; " & _
                                                        " ROLLBACK ; " & _
                                " END ; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text

                l_w2_print_box14_id = New OracleParameter("P_W2_PRINT_BOX14_ID", OracleType.Number, 10)
                l_w2_print_box14_id.Direction = Data.ParameterDirection.InputOutput

                If Mode = "UPDATE" Then
                    l_w2_print_box14_id.Value = w2_print_box14_id
                Else
                    l_w2_print_box14_id.Value = DBNull.Value
                End If
                cmd.Parameters.Add(l_w2_print_box14_id)
                cmd.Parameters.Add("P_BOX_PRINT_VALUE", OracleType.VarChar, 40).Value = box_print_value
                cmd.Parameters.Add("P_BOX_CODE", OracleType.VarChar, 10).Value = box_code
                cmd.Parameters.Add("P_BOX_AMOUNT", OracleType.Number, 13).Value = box_amount
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_W2_PRINT_ID", OracleType.Number, 10).Value = w2_print_id

            ElseIf Mode = "DELETE" Then
                query =
                        " BEGIN " & _
                                    " DELETE FROM w2_print_box14 WHERE w2_print_box14_id = :P_W2_PRINT_BOX14_ID; " & _
                                    " :P_MESSAGE := 'SUCCESS'; " & _
                        " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_BOX14 -' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                        " END ; "

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_W2_PRINT_BOX14_ID", OracleType.Number, 10).Value = w2_print_box14_id
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_w2_print_box14_id.Value = ""
                End If
                result = "SUCCESS|" + l_w2_print_box14_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageStateTaxDetails(ByVal Mode As String, ByVal w2_print_id As String, ByVal w2_print_state_id As String, ByVal state_code As String, ByVal state_id_number As String, ByVal state_wage As String, ByVal state_tax As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim query As String = ""
        Dim ErrMsg As New OracleParameter
        Dim l_w2_print_state_id As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = (l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            If Mode <> "DELETE" Then
                query = " BEGIN " & _
                                " IF :P_MODE = 'INSERT' THEN " & _
                                            " INSERT INTO " & _
                                                " w2_print_states ( " & _
                                                            " w2_print_id " & _
                                                            " , state_code " & _
                                                            " , state_id_number " & _
                                                            " , state_wage " & _
                                                            " , state_tax " & _
                                                            " , record_type " & _
                                                        " ) " & _
                                             " VALUES ( " & _
                                                            " :P_W2_PRINT_ID " & _
                                                            " , :P_STATE_CODE " & _
                                                            " , :P_STATE_ID_NUMBER " & _
                                                            " , :P_STATE_WAGE " & _
                                                            " , :P_STATE_TAX " & _
                                                            " , 'SYSTEM' " & _
                                                                " ) " & _
                                            " RETURNING " & _
                                                    " w2_print_state_id " & _
                                            " INTO " & _
                                                    " :P_W2_PRINT_STATE_ID ; " & _
                                " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                        " w2_print_states " & _
                                                " SET " & _
                                                        " state_code = :P_STATE_CODE " & _
                                                        " , state_id_number = :P_STATE_ID_NUMBER " & _
                                                        " , state_wage = :P_STATE_WAGE " & _
                                                        " , state_tax = :P_STATE_TAX " & _
                                                " WHERE " & _
                                                        " w2_print_state_id = :P_W2_PRINT_STATE_ID ; " & _
                                " END IF ; " & _
                                                    " :P_MESSAGE := 'SUCCESS'; " & _
                                " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_STATES -' || SQLERRM ; " & _
                                                        " ROLLBACK ; " & _
                                " END ; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text

                l_w2_print_state_id = New OracleParameter("P_W2_PRINT_STATE_ID", OracleType.Number, 10)
                l_w2_print_state_id.Direction = Data.ParameterDirection.InputOutput

                If Mode = "UPDATE" Then
                    l_w2_print_state_id.Value = w2_print_state_id
                Else
                    l_w2_print_state_id.Value = DBNull.Value
                End If

                cmd.Parameters.Add(l_w2_print_state_id)
                cmd.Parameters.Add("P_W2_PRINT_ID", OracleType.Number, 10).Value = w2_print_id
                cmd.Parameters.Add("P_STATE_CODE", OracleType.VarChar, 2).Value = state_code
                cmd.Parameters.Add("P_STATE_ID_NUMBER", OracleType.VarChar, 20).Value = state_id_number
                cmd.Parameters.Add("P_STATE_WAGE", OracleType.Number, 13).Value = state_wage
                cmd.Parameters.Add("P_STATE_TAX", OracleType.Number, 13).Value = state_tax
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            ElseIf Mode = "DELETE" Then
                query = " BEGIN " & _
                                    " DELETE FROM w2_print_states WHERE w2_print_state_id = :P_W2_PRINT_STATE_ID; " & _
                                            " :P_MESSAGE := 'SUCCESS'; " & _
                        " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_STATES -' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                        " END ; "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_W2_PRINT_STATE_ID", OracleType.Number, 10).Value = w2_print_state_id
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_w2_print_state_id.Value = ""
                End If
                result = "SUCCESS|" + l_w2_print_state_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageLocalTaxDetails(ByVal Mode As String, ByVal w2_print_id As String, ByVal w2_print_local_id As String, ByVal local_wage As String, ByVal local_tax As String, ByVal locality_name As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim query As String = ""
        Dim ErrMsg As New OracleParameter
        Dim l_w2_print_local_id As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try

            con.ConnectionString = (l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            If Mode <> "DELETE" Then

                query = " BEGIN " & _
                                " IF :P_MODE = 'INSERT' THEN " & _
                                            " INSERT INTO " & _
                                                " w2_print_locals ( " & _
                                                            " w2_print_id " & _
                                                            " , local_wage " & _
                                                            " , local_tax " & _
                                                            " , locality_name " & _
                                                            " , record_type " & _
                                                        " ) " & _
                                            " VALUES ( " & _
                                                            " :P_W2_PRINT_ID " & _
                                                            " , :P_LOCAL_WAGE " & _
                                                            " , :P_LOCAL_TAX " & _
                                                            " , :P_LOCALITY_NAME " & _
                                                            " , 'SYSTEM' " & _
                                                    " ) " & _
                                            " RETURNING " & _
                                                    " w2_print_local_id " & _
                                            " INTO " & _
                                                    " :P_W2_PRINT_LOCAL_ID ; " & _
                                " ELSIF :P_MODE = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                        " w2_print_locals " & _
                                                " SET " & _
                                                        " local_wage = :P_LOCAL_WAGE " & _
                                                        " , local_tax = :P_LOCAL_TAX " & _
                                                        " , locality_name = :P_LOCALITY_NAME " & _
                                                " WHERE " & _
                                                        " w2_print_local_id = :P_W2_PRINT_LOCAL_ID ; " & _
                                " END IF ; " & _
                                                " :P_MESSAGE := 'SUCCESS'; " & _
                                " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_LOCALS -' || SQLERRM ; " & _
                                                        " ROLLBACK ; " & _
                                " END ; "

                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text

                l_w2_print_local_id = New OracleParameter("P_W2_PRINT_LOCAL_ID", OracleType.Number, 10)
                l_w2_print_local_id.Direction = Data.ParameterDirection.InputOutput

                If Mode = "UPDATE" Then
                    l_w2_print_local_id.Value = w2_print_local_id
                Else
                    l_w2_print_local_id.Value = DBNull.Value
                End If

                cmd.Parameters.Add(l_w2_print_local_id)
                cmd.Parameters.Add("P_LOCAL_WAGE", OracleType.Number, 13).Value = local_wage
                cmd.Parameters.Add("P_LOCAL_TAX", OracleType.Number, 13).Value = local_tax
                cmd.Parameters.Add("P_LOCALITY_NAME", OracleType.VarChar, 60).Value = locality_name
                cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
                cmd.Parameters.Add("P_W2_PRINT_ID", OracleType.Number, 10).Value = w2_print_id


            ElseIf Mode = "DELETE" Then
                query = " BEGIN " & _
                                   " DELETE FROM w2_print_locals WHERE w2_print_local_id = :P_W2_PRINT_LOCAL_ID; " & _
                                           " :P_MESSAGE := 'SUCCESS'; " & _
                       " EXCEPTION " & _
                                   " WHEN OTHERS THEN " & _
                                           " :P_MESSAGE := 'PROBLEM IN MANAGING W2_PRINT_LOCALS -' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                       " END ; "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_W2_PRINT_LOCAL_ID", OracleType.Number, 10).Value = w2_print_local_id

            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_w2_print_local_id.Value = ""
                End If
                result = "SUCCESS|" + l_w2_print_local_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNextPrevW2Prints(ByVal Mode As String, ByVal w2_tax_year As String, ByVal w2_print_id As String, ByVal sort_order As String) As String
        Dim query As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim W2PrintId As New OracleParameter
        Dim ErrMsg As New OracleParameter
        Dim sortorder As New OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = " DECLARE " & _
                            " l_w2_print_id  NUMBER := NULL ; " & _
                            " l_sort_order   NUMBER := NULL ; " & _
                            " l_max_sort_order  NUMBER := NULL ; " & _
                    " BEGIN " & _
                            " IF :P_MODE = 'SELECT' THEN " & _
                                " SELECT " & _
                                        " w2_print_id " & _
                                        " , sort_order " & _
                                        " , max_sort_order " & _
                                " INTO " & _
                                        " l_w2_print_id " & _
                                        " ,l_sort_order " & _
                                        " ,l_max_sort_order " & _
                                " FROM " & _
                                        " ( " & _
                                            " SELECT " & _
                                                " w2_print_id " & _
                                                " , sort_order " & _
                                                " , MAX(sort_order) OVER()  max_sort_order " & _
                                            " FROM " & _
                                                    " (  " & _
                                                        " SELECT " & _
                                                                " w2_print_id " & _
                                                                " , ROW_NUMBER() OVER (ORDER BY w2_print_id)  sort_order " & _
                                                        " FROM " & _
                                                                " w2_prints " & _
                                                        " WHERE " & _
                                                                " w2_tax_year = " & w2_tax_year & _
                                                " ) " & _
                                        " ) " & _
                                            " WHERE " & _
                                                        " w2_print_id  = :P_W2_PRINT_ID ;  " & _
                            " ELSE " & _
                                " IF :P_MODE = 'NEXT' THEN " & _
                                    " :P_SORT_ORDER := :P_SORT_ORDER + 1 ; " & _
                                " ELSE " & _
                                        " :P_SORT_ORDER := :P_SORT_ORDER - 1 ; " & _
                                " END IF ; " & _
                                " SELECT   " & _
                                            " w2_print_id " & _
                                            " , sort_order   " & _
                                            " , max_sort_order " & _
                                " INTO " & _
                                            " l_w2_print_id " & _
                                            " ,l_sort_order " & _
                                            " ,l_max_sort_order " & _
                                " FROM " & _
                                    " ( " & _
                                       " SELECT " & _
                                                   " w2_print_id " & _
                                                   " , sort_order   " & _
                                                   " , MAX(sort_order) OVER()  max_sort_order " & _
                                       " FROM  " & _
                                            " ( " & _
                                                 " SELECT " & _
                                                       " w2_print_id " & _
                                                       " ,ROW_NUMBER() OVER (ORDER BY w2_print_id)  sort_order " & _
                                                 " FROM " & _
                                                          " w2_prints  " & _
                                                 " WHERE " & _
                                                          " w2_tax_year = :P_W2_TAX_YEAR " & _
                                                    " ) " & _
                                            " ) " & _
                            " WHERE " & _
                                    " sort_order = :P_SORT_ORDER ; " & _
                        " END IF ;" & _
                            " :P_W2_PRINT_ID := l_w2_print_id ; " & _
                            " :P_SORT_ORDER  := l_sort_order ; " & _
                            " IF l_sort_order = 1 AND l_sort_order = l_max_sort_order THEN " & _
                                " :P_MESSAGE := 'SINGLE_RECORD' ; " & _
                            " ELSIF l_sort_order = l_max_sort_order THEN " & _
                                " :P_MESSAGE := 'LAST_RECORD' ; " & _
                            " ELSIF l_sort_order = 1 THEN " & _
                                " :P_MESSAGE := 'FIRST_RECORD' ; " & _
                            " ELSE " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                            " END IF ;" & _
            " EXCEPTION " & _
                    " WHEN NO_DATA_FOUND THEN " & _
                         " :P_MESSAGE := 'NO_RECORD_FOUND' ; " & _
                    " WHEN OTHERS THEN " & _
                         " :P_MESSAGE := 'ERROR - ' || SQLERRM ; " &
            " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            W2PrintId = New OracleParameter("P_W2_PRINT_ID", OracleType.Number, 10)
            W2PrintId.Direction = ParameterDirection.InputOutput


            If w2_print_id = "" Then
                W2PrintId.Value = DBNull.Value
            Else
                W2PrintId.Value = w2_print_id
            End If
            cmd.Parameters.Add(W2PrintId)
            sortorder = New OracleParameter("P_SORT_ORDER", OracleType.Number, 10)
            sortorder.Direction = ParameterDirection.InputOutput

            If sort_order = "" Then
                sortorder.Value = DBNull.Value
            Else
                sortorder.Value = sort_order
            End If
            cmd.Parameters.Add(sortorder)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            cmd.Parameters.Add("P_W2_TAX_YEAR", OracleType.VarChar, 38).Value = IIf(w2_tax_year = "", DBNull.Value, w2_tax_year)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "ERROR" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            ElseIf ErrMsg.Value = "LAST_RECORD" Or ErrMsg.Value = "FIRST_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + W2PrintId.Value.ToString + "|" + sortorder.Value.ToString
            ElseIf ErrMsg.Value = "SINGLE_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + W2PrintId.Value.ToString
            Else
                result = "SUCCESS|" + W2PrintId.Value.ToString + "|" + sortorder.Value.ToString
            End If



        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
            Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload

    End Sub
End Class
