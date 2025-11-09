'' Purpose: To Setup ASO Group.
'' ========================================================================================
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi             11-Jan-2016           Initial
''
'' Ramsekar.K            13-Oct-2016           Revisit Page. 
''
'' Vijaya Vaishnavi.J.M  16-Mar-2017           Changed EntityDataSource into Client side function and Implementing BatchEdit
''
'' Vinith C              22-Nov-2019           Changed ABA_ROUTING_NUMBER in AppendPayServiceXML 
''
'' Saranya R             25-Mar-2020           Changed DataType from Varchar to Char for output parameter - ODAC Cloud Migration 12.2
'==========================================================================================

Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class ASO_AsoGroupSetup
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbASOGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbASOGrp.Focus()
        rcbASOGrp.OnClientDropDownOpening = "rcbASOGrp_DropDownOpening"
        rcbASOGrp.OnClientSelectedIndexChanged = "rcbASOGrp_SelectedIndexChanged"
        rcbASOGrp.OnClientDropDownClosed = "rcbASOGrp_OnClientDropDownClosed"

        rwSchedule.VisibleOnPageLoad = False
    End Sub

    ''rgPayServices

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayServices(ByVal GrpId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal filterExpressionSQL As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PayServices)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPayServices As New OracleDataAdapter
        Dim dsPayServices As New DataSet
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim PayServicesList As New System.Collections.Generic.List(Of PayServices)
        Dim l_payservices As New PayServices
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim filterExpressionVal As String

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_payservices = New PayServices
            l_payservices.ErrMsg = "Session Expired"
            PayServicesList.Add(l_payservices)
            Return PayServicesList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " , grp_aso_pay_id"
        Else
            l_sortExpression = " ORDER BY eff_date desc , grp_aso_pay_id "
        End If

        For Each expression As GridFilterExpression In filterExpList
            If expression.ColumnUniqueName = "eff_date" Or expression.ColumnUniqueName = "term_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") < 0 Then
                        If expression.FieldValue.Length >= 6 Then
                            expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                        End If
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    expression.FieldName = expression.ColumnUniqueName
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If

                If l_filterExpression <> "" Then
                    l_filterExpression = Replace(l_filterExpression, "day_of_week", "UPPER(day_of_week)")
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() PayServicesCount" & _
                                                    " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT  " & _
                                                     " gap.GRP_ASO_PAY_ID		    grp_aso_pay_id " & _
                                                     " ,gap.CYC_TYP_ID			    cyc_typ_id " & _
                                                     " ,gap.GRP_ID			        grp_id " & _
                                                     " ,gap.BNK_ACC_ID			    bnk_acc_id " & _
                                                     " ,gap.PAYROLL_PTY_ID		    pay_pty_id " & _
                                                     " ,INITCAP (gap.DAY_OF_WEEK)   day_of_week " & _
                                                     " ,gap.DAY_OF_MONTH		    day_of_month " & _
                                                     " ,gap.DAY_OF_MONTH_SEMI		day_of_month_semi " & _
                                                     " ,gap.EDAS_FEE_METHOD		    edas_fee_method " & _
                                                     " ,gap.HEADCOUNT_PERCENTAGE	head_percent " & _
                                                     " ,gap.EFFECTIVE_DATE		    eff_date " & _
                                                     " ,gap.TERMINATION_DATE		term_date " & _
                                                     " ,gap.GROUP_BANK_NAME		    grp_bnk_name " & _
                                                     " ,gap.ACCOUNT_NUMBER		    acc_numb " & _
                                                     " ,gap.ABA_ROUTING_NUMBER		aba_rout_numb " & _
                                                     " ,ct.CYC_TYP_CODE			    cyc_typ_code " & _
                                                     " ,p.PTY_NUM			        pty_num " & _
                                                     " ,ba.BNK_ACC_CODE 		    bnk_acc_code " & _
                                                " FROM " & _
                                                     " GROUP_ASO_PAYROLLS		    gap " & _
                                                     " JOIN CYCLE_TYPES			    ct	ON ( ct.cyc_typ_id = gap.cyc_typ_id ) " & _
                                                     " JOIN PARTIES			        p	ON ( p.pty_id = gap.payroll_pty_id) " & _
                                                     " JOIN BANK_ACCOUNTS		    ba	ON ( ba.bnk_acc_id = gap.bnk_acc_id ) " & _
                                                     " WHERE " & _
                                                        " gap.grp_id = " & GrpId &
                                                " ORDER BY " & _
                                                     " gap.EFFECTIVE_DATE desc " & _
                                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(Query, con)
            daPayServices.SelectCommand = cmd
            daPayServices.Fill(dsPayServices)

            For Each drPayServices As DataRow In dsPayServices.Tables(0).Rows
                l_payservices = New PayServices
                l_payservices.grp_aso_pay_id = drPayServices("grp_aso_pay_id").ToString
                l_payservices.cyc_typ_id = drPayServices("cyc_typ_id").ToString
                l_payservices.grp_id = drPayServices("grp_id").ToString
                l_payservices.bnk_acc_id = drPayServices("bnk_acc_id").ToString
                l_payservices.pay_pty_id = drPayServices("pay_pty_id").ToString
                l_payservices.day_of_week = drPayServices("day_of_week").ToString
                l_payservices.day_of_month = drPayServices("day_of_month").ToString
                l_payservices.day_of_month_semi = drPayServices("day_of_month_semi").ToString
                l_payservices.edas_fee_method = drPayServices("edas_fee_method").ToString
                l_payservices.head_percent = String.Format("{0:n2}", drPayServices("head_percent"))
                If drPayServices("eff_date").ToString <> "" Then
                    l_payservices.eff_date = Format(drPayServices("eff_date"), "MM-dd-yyyy")
                End If
                If drPayServices("term_date").ToString <> "" Then
                    l_payservices.term_date = Format(drPayServices("term_date"), "MM-dd-yyyy")
                End If
                l_payservices.grp_bnk_name = drPayServices("grp_bnk_name").ToString
                l_payservices.acc_numb = drPayServices("acc_numb").ToString
                l_payservices.aba_rout_numb = drPayServices("aba_rout_numb").ToString
                l_payservices.cyc_typ_code = drPayServices("cyc_typ_code").ToString
                l_payservices.pty_num = drPayServices("pty_num").ToString
                l_payservices.bnk_acc_code = drPayServices("bnk_acc_code").ToString
                l_payservices.RowCount = drPayServices("PayServicesCount").ToString
                l_payservices.ErrMsg = "SUCCESS"
                PayServicesList.Add(l_payservices)
            Next
        Catch ex As Exception
            l_payservices = New PayServices
            l_payservices.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PayServicesList.Add(l_payservices)
        Finally
            dsPayServices.Dispose()
            daPayServices.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PayServicesList
    End Function

    Public Class PayServices
        Private _grp_aso_pay_id As String
        Private _cyc_typ_id As String
        Private _grp_id As String
        Private _bnk_acc_id As String
        Private _pay_pty_id As String
        Private _day_of_week As String
        Private _day_of_month As String
        Private _day_of_month_semi As String
        Private _edas_fee_method As String
        Private _head_percent As String
        Private _eff_date As String
        Private _term_date As String
        Private _grp_bnk_name As String
        Private _acc_numb As String
        Private _aba_rout_numb As String
        Private _cyc_typ_code As String
        Private _pty_num As String
        Private _bnk_acc_code As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property grp_aso_pay_id() As String
            Get
                Return Me._grp_aso_pay_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_pay_id <> value Then
                    Me._grp_aso_pay_id = value
                End If
            End Set
        End Property

        Public Property cyc_typ_id() As String
            Get
                Return Me._cyc_typ_id
            End Get
            Set(ByVal value As String)
                If Me._cyc_typ_id <> value Then
                    Me._cyc_typ_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property bnk_acc_id() As String
            Get
                Return Me._bnk_acc_id
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_id <> value Then
                    Me._bnk_acc_id = value
                End If
            End Set
        End Property

        Public Property pay_pty_id() As String
            Get
                Return Me._pay_pty_id
            End Get
            Set(ByVal value As String)
                If Me._pay_pty_id <> value Then
                    Me._pay_pty_id = value
                End If
            End Set
        End Property

        Public Property day_of_week() As String
            Get
                Return Me._day_of_week
            End Get
            Set(ByVal value As String)
                If Me._day_of_week <> value Then
                    Me._day_of_week = value
                End If
            End Set
        End Property

        Public Property day_of_month() As String
            Get
                Return Me._day_of_month
            End Get
            Set(ByVal value As String)
                If Me._day_of_month <> value Then
                    Me._day_of_month = value
                End If
            End Set
        End Property

        Public Property day_of_month_semi() As String
            Get
                Return Me._day_of_month_semi
            End Get
            Set(ByVal value As String)
                If Me._day_of_month_semi <> value Then
                    Me._day_of_month_semi = value
                End If
            End Set
        End Property

        Public Property edas_fee_method() As String
            Get
                Return Me._edas_fee_method
            End Get
            Set(ByVal value As String)
                If Me._edas_fee_method <> value Then
                    Me._edas_fee_method = value
                End If
            End Set
        End Property

        Public Property head_percent() As String
            Get
                Return Me._head_percent
            End Get
            Set(ByVal value As String)
                If Me._head_percent <> value Then
                    Me._head_percent = value
                End If
            End Set
        End Property

        Public Property eff_date() As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property

        Public Property term_date() As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property grp_bnk_name() As String
            Get
                Return Me._grp_bnk_name
            End Get
            Set(ByVal value As String)
                If Me._grp_bnk_name <> value Then
                    Me._grp_bnk_name = value
                End If
            End Set
        End Property

        Public Property acc_numb() As String
            Get
                Return Me._acc_numb
            End Get
            Set(ByVal value As String)
                If Me._acc_numb <> value Then
                    Me._acc_numb = value
                End If
            End Set
        End Property

        Public Property aba_rout_numb() As String
            Get
                Return Me._aba_rout_numb
            End Get
            Set(ByVal value As String)
                If Me._aba_rout_numb <> value Then
                    Me._aba_rout_numb = value
                End If
            End Set
        End Property

        Public Property cyc_typ_code() As String
            Get
                Return Me._cyc_typ_code
            End Get
            Set(ByVal value As String)
                If Me._cyc_typ_code <> value Then
                    Me._cyc_typ_code = value
                End If
            End Set
        End Property

        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property bnk_acc_code() As String
            Get
                Return Me._bnk_acc_code
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_code <> value Then
                    Me._bnk_acc_code = value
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

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpDelPayServices(ByVal PayServiceXML As String) As String
        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            cmd = New OracleCommand("backst_aso_pkg.mng_grp_aso_payroll", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_GRP_ASO_PAY_XML", OracleType.Clob).Value = PayServiceXML

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCycleTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim comboData As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        query = " SELECT " & _
                    "   cyc_typ_code " & _
                    " , description " & _
                    " , cyc_typ_id " & _
                " FROM " & _
                    " cycle_types "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPayServices As New OracleDataAdapter(cmd)
        Dim dtPayServices As New DataTable

        Try
            con.Open()
            daPayServices.Fill(dtPayServices)
            For Each drPayServices As DataRow In dtPayServices.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("cyc_typ_id").ToString
                itemData.Text = drPayServices("cyc_typ_code").ToString
                itemData.Attributes("cyc_typ_code") = drPayServices("cyc_typ_code").ToString
                itemData.Attributes("description") = drPayServices("description").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPayServices.Dispose()
            daPayServices.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim comboData As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        query = " SELECT  " & _
                    " p.pty_id              pay_pty_id  " & _
                    " , p.pty_num           pty_num" & _
                    " , p.name              name" & _
                    " , pt.pty_typ_code     pty_typ_code" & _
                " FROM  " & _
                    " parties                   p  " & _
                    " JOIN  party_usages        pu  ON (p.pty_id=pu.pty_id)  " & _
                    " JOIN  party_types         pt  ON  (pu.pty_typ_id=pt.pty_typ_id)  " & _
                " WHERE  " & _
                    " pt.pty_typ_code='PAY'  " & _
                " ORDER BY  " & _
                    " p.pty_num "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daParties As New OracleDataAdapter(cmd)
        Dim dtParties As New DataTable

        Try
            con.Open()
            daParties.Fill(dtParties)
            For Each drParties As DataRow In dtParties.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drParties("pay_pty_id").ToString
                itemData.Text = drParties("pty_num").ToString
                itemData.Attributes("pty_num") = drParties("pty_num").ToString
                itemData.Attributes("name") = drParties("name").ToString
                itemData.Attributes("pty_typ_code") = drParties("pty_typ_code").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtParties.Dispose()
            daParties.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBankAccounts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim comboData As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        query = " SELECT  " & _
                    " bnk_acc_code  " & _
                    " , bnk_acc_id  " & _
                    " , description  " & _
                    " , bnk_acc_num  " & _
                "  FROM  " & _
                    " bank_accounts  " & _
                " ORDER BY  " & _
                        " bnk_acc_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daBnkAcc As New OracleDataAdapter(cmd)
        Dim dtBnkAcc As New DataTable

        Try
            con.Open()
            daBnkAcc.Fill(dtBnkAcc)
            For Each drBnkAcc As DataRow In dtBnkAcc.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drBnkAcc("bnk_acc_id").ToString
                itemData.Text = drBnkAcc("bnk_acc_code").ToString
                itemData.Attributes("bnk_acc_code") = drBnkAcc("bnk_acc_code").ToString
                itemData.Attributes("description") = drBnkAcc("description").ToString
                itemData.Attributes("bnk_acc_num") = drBnkAcc("bnk_acc_num").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtBnkAcc.Dispose()
            daBnkAcc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''rgAsoServices

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAsoServices(ByVal GrpAsoPayId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal filterExpressionSQL As String, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AsoServices)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daAsoServices As New OracleDataAdapter
        Dim dsAsoServices As New DataSet
        Dim l_sortExpression As String
        Dim Query, filterExpression As String
        Dim AsoServicesList As New System.Collections.Generic.List(Of AsoServices)
        Dim l_AsoServices As New AsoServices
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim filterExpressionVal As String

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AsoServices = New AsoServices
            l_AsoServices.ErrMsg = "Session Expired"
            AsoServicesList.Add(l_AsoServices)
            Return AsoServicesList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & " , grp_aso_id"
        Else
            l_sortExpression = " ORDER BY seq_numb , grp_aso_id "
        End If

        For Each expression As GridFilterExpression In filterExpList
            If expression.ColumnUniqueName = "eff_date" Or expression.ColumnUniqueName = "term_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") < 0 Then
                        If expression.FieldValue.Length >= 6 Then
                            expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                        End If
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    expression.FieldName = expression.ColumnUniqueName
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If

                If l_filterExpression <> "" Then
                    l_filterExpression = Replace(l_filterExpression, "day_of_week", "UPPER(day_of_week)")
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() AsoServicesCount" & _
                                                    " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT  " & _
                                                     " grpserv.SEQ_NUMBER			                                        seq_numb " & _
                                                     " ,grpserv.EFFECTIVE_DATE			                                    eff_date " & _
                                                     " ,grpserv.TERMINATION_DATE			                                term_date " & _
                                                     " ,grpserv.DRAFT_BY_EDAS			                                    draft_by_edas " & _
                                                     " ,grpserv.ADVANCE_DRAFT_DAYS		                                    adv_draft_days " & _
                                                     " ,grpserv.DRAFT_BY_PAYROLL_PROVIDER	                                draft_by_payroll_prov " & _
                                                     " ,grpserv.SUPPORT_DOC_REQUIRED		                                supp_doc_req " & _
                                                     " ,grpserv.PAID_OUT				                                    paid_out " & _
                                                     " ,grpserv.RECEPIENT_ADD_ID			                                recepient_add_id " & _
                                                     " ,grpserv.PAYMENT_SCH_DAYS			                                pay_sch_days " & _
                                                     " ,grpserv.PAYMENT_METHOD			                                    pay_methods " & _
                                                     " ,grpserv.INCLUDE_FOR_FEE_CALC		                                include_for_fee_calc " & _
                                                     " ,grpserv.REMARKS				                                        remarks " & _
                                                     " ,grpserv.SYSTEM_DEFINED			                                    sys_defined " & _
                                                     " ,grpserv.GRP_ASO_PAY_ID			                                    grp_aso_pay_id " & _
                                                     " ,grpserv.GRP_ASO_ID			                                        grp_aso_id " & _
                                                     " ,ast.ast_id                                                          ast_id " & _
                                                     " ,ast.ASO_CODE				                                        aso_code " & _
                                                     " ,p.pty_id                                                            recepient_pty_id " & _
                                                     " ,p.PTY_NUM				                                            pty_num " & _
                                                     " , SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 30)					    pty_name " & _
                                                     " ,ia.GL_ACCOUNT				                                        gl_account " & _
                                                     " ,ia.DESCRIPTION				                                        description " & _
                                                     " ,clm_pkg.get_address(grpserv.RECEPIENT_ADD_ID)                       address   " & _
                                            " FROM " & _
                                                     " GROUP_ASO_SERVICES		grpserv " & _
                                                     " JOIN ASO_SERVICE_TYPES  		ast	ON ( ast.ast_id = grpserv.ast_id ) " & _
                                                     " JOIN INTERFACE_ACCOUNTS 		ia	ON ( ia.int_acc_id = ast.int_acc_id) " & _
                                                     " LEFT JOIN PARTIES 			p	ON ( p.pty_id = grpserv.recepient_pty_id ) " & _
                                            " WHERE " & _
                                                    " grpserv.GRP_ASO_PAY_ID =  " & GrpAsoPayId & _
                                            " ORDER BY " & _
                                                    " grpserv.SEQ_NUMBER " & _
                                        " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daAsoServices.SelectCommand = cmd
            daAsoServices.Fill(dsAsoServices)

            For Each drAsoServices As DataRow In dsAsoServices.Tables(0).Rows
                l_AsoServices = New AsoServices
                l_AsoServices.seq_numb = drAsoServices("seq_numb").ToString

                If drAsoServices("eff_date").ToString <> "" Then
                    l_AsoServices.eff_date = Format(drAsoServices("eff_date"), "MM-dd-yyyy")
                End If
                If drAsoServices("term_date").ToString <> "" Then
                    l_AsoServices.term_date = Format(drAsoServices("term_date"), "MM-dd-yyyy")
                End If
                l_AsoServices.draft_by_edas = drAsoServices("draft_by_edas").ToString
                l_AsoServices.adv_draft_days = drAsoServices("adv_draft_days").ToString
                l_AsoServices.draft_by_payroll_prov = drAsoServices("draft_by_payroll_prov").ToString
                l_AsoServices.supp_doc_req = drAsoServices("supp_doc_req").ToString
                l_AsoServices.paid_out = drAsoServices("paid_out").ToString
                l_AsoServices.recepient_add_id = drAsoServices("recepient_add_id").ToString
                l_AsoServices.pay_sch_days = drAsoServices("pay_sch_days").ToString
                l_AsoServices.pay_methods = drAsoServices("pay_methods").ToString
                l_AsoServices.include_for_fee_calc = drAsoServices("include_for_fee_calc").ToString
                l_AsoServices.remarks = drAsoServices("remarks").ToString
                l_AsoServices.sys_defined = drAsoServices("sys_defined").ToString
                l_AsoServices.grp_aso_pay_id = drAsoServices("grp_aso_pay_id").ToString
                l_AsoServices.grp_aso_id = drAsoServices("grp_aso_id").ToString
                l_AsoServices.ast_id = drAsoServices("ast_id").ToString
                l_AsoServices.aso_code = drAsoServices("aso_code").ToString
                l_AsoServices.recepient_pty_id = drAsoServices("recepient_pty_id").ToString
                l_AsoServices.pty_num = drAsoServices("pty_num").ToString
                l_AsoServices.pty_name = drAsoServices("pty_name").ToString
                l_AsoServices.gl_account = drAsoServices("gl_account").ToString
                l_AsoServices.description = drAsoServices("description").ToString
                l_AsoServices.address = drAsoServices("address").ToString
                l_AsoServices.RowCount = drAsoServices("AsoServicesCount").ToString
                l_AsoServices.ErrMsg = "SUCCESS"
                AsoServicesList.Add(l_AsoServices)
            Next

        Catch ex As Exception
            l_AsoServices = New AsoServices
            l_AsoServices.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AsoServicesList.Add(l_AsoServices)
        Finally
            dsAsoServices.Dispose()
            daAsoServices.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AsoServicesList
    End Function

    Public Class AsoServices
        Private _seq_numb As String
        Private _eff_date As String
        Private _term_date As String
        Private _draft_by_edas As String
        Private _adv_draft_days As String
        Private _draft_by_payroll_prov As String
        Private _supp_doc_req As String
        Private _paid_out As String
        Private _recepient_add_id As String
        Private _pay_sch_days As String
        Private _pay_methods As String
        Private _include_for_fee_calc As String
        Private _remarks As String
        Private _sys_defined As String
        Private _grp_aso_pay_id As String
        Private _grp_aso_id As String
        Private _ast_id As String
        Private _aso_code As String
        Private _recepient_pty_id As String
        Private _pty_num As String
        Private _pty_name As String
        Private _gl_account As String
        Private _description As String
        Private _address As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property seq_numb() As String
            Get
                Return Me._seq_numb
            End Get
            Set(ByVal value As String)
                If Me._seq_numb <> value Then
                    Me._seq_numb = value
                End If
            End Set
        End Property

        Public Property eff_date() As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property

        Public Property term_date() As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property draft_by_edas() As String
            Get
                Return Me._draft_by_edas
            End Get
            Set(ByVal value As String)
                If Me._draft_by_edas <> value Then
                    Me._draft_by_edas = value
                End If
            End Set
        End Property

        Public Property adv_draft_days() As String
            Get
                Return Me._adv_draft_days
            End Get
            Set(ByVal value As String)
                If Me._adv_draft_days <> value Then
                    Me._adv_draft_days = value
                End If
            End Set
        End Property

        Public Property draft_by_payroll_prov() As String
            Get
                Return Me._draft_by_payroll_prov
            End Get
            Set(ByVal value As String)
                If Me._draft_by_payroll_prov <> value Then
                    Me._draft_by_payroll_prov = value
                End If
            End Set
        End Property

        Public Property supp_doc_req() As String
            Get
                Return Me._supp_doc_req
            End Get
            Set(ByVal value As String)
                If Me._supp_doc_req <> value Then
                    Me._supp_doc_req = value
                End If
            End Set
        End Property

        Public Property paid_out() As String
            Get
                Return Me._paid_out
            End Get
            Set(ByVal value As String)
                If Me._paid_out <> value Then
                    Me._paid_out = value
                End If
            End Set
        End Property

        Public Property recepient_add_id() As String
            Get
                Return Me._recepient_add_id
            End Get
            Set(ByVal value As String)
                If Me._recepient_add_id <> value Then
                    Me._recepient_add_id = value
                End If
            End Set
        End Property

        Public Property pay_sch_days() As String
            Get
                Return Me._pay_sch_days
            End Get
            Set(ByVal value As String)
                If Me._pay_sch_days <> value Then
                    Me._pay_sch_days = value
                End If
            End Set
        End Property

        Public Property pay_methods() As String
            Get
                Return Me._pay_methods
            End Get
            Set(ByVal value As String)
                If Me._pay_methods <> value Then
                    Me._pay_methods = value
                End If
            End Set
        End Property

        Public Property include_for_fee_calc() As String
            Get
                Return Me._include_for_fee_calc
            End Get
            Set(ByVal value As String)
                If Me._include_for_fee_calc <> value Then
                    Me._include_for_fee_calc = value
                End If
            End Set
        End Property

        Public Property remarks() As String
            Get
                Return Me._remarks
            End Get
            Set(ByVal value As String)
                If Me._remarks <> value Then
                    Me._remarks = value
                End If
            End Set
        End Property

        Public Property sys_defined() As String
            Get
                Return Me._sys_defined
            End Get
            Set(ByVal value As String)
                If Me._sys_defined <> value Then
                    Me._sys_defined = value
                End If
            End Set
        End Property

        Public Property grp_aso_pay_id() As String
            Get
                Return Me._grp_aso_pay_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_pay_id <> value Then
                    Me._grp_aso_pay_id = value
                End If
            End Set
        End Property

        Public Property grp_aso_id() As String
            Get
                Return Me._grp_aso_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_id <> value Then
                    Me._grp_aso_id = value
                End If
            End Set
        End Property

        Public Property ast_id() As String
            Get
                Return Me._ast_id
            End Get
            Set(ByVal value As String)
                If Me._ast_id <> value Then
                    Me._ast_id = value
                End If
            End Set
        End Property

        Public Property aso_code() As String
            Get
                Return Me._aso_code
            End Get
            Set(ByVal value As String)
                If Me._aso_code <> value Then
                    Me._aso_code = value
                End If
            End Set
        End Property

        Public Property recepient_pty_id() As String
            Get
                Return Me._recepient_pty_id
            End Get
            Set(ByVal value As String)
                If Me._recepient_pty_id <> value Then
                    Me._recepient_pty_id = value
                End If
            End Set
        End Property

        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property pty_name() As String
            Get
                Return Me._pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property

        Public Property gl_account() As String
            Get
                Return Me._gl_account
            End Get
            Set(ByVal value As String)
                If Me._gl_account <> value Then
                    Me._gl_account = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property address() As String
            Get
                Return Me._address
            End Get
            Set(ByVal value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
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
    Public Shared Function InsUpDelAsoServices(ByVal AsoServiceXML As String) As String
        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If

        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            cmd = New OracleCommand("backst_aso_pkg.mng_aso_services", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_GRP_ASO_SER_XML", OracleType.Clob).Value = AsoServiceXML

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetServiceTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim comboData As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
            Return comboData
        End If

        query = " SELECT   " & _
                    " ast.ast_id   " & _
                    " , ast.description   " & _
                    " , ast.aso_code   " & _
                    " , ast.def_seq_num   " & _
                    " , ast.def_draft_by_edas   " & _
                    " , ast.def_draft_by_payroll_provider   " & _
                    " , ast.def_paid_out   " & _
                    " , ast.def_payment_method   " & _
                    " , ast.def_document_required   " & _
                    " , ast.def_advance_draft_days   " & _
                    " , ia.gl_account   " & _
                    " , ia.description              gl_description   " & _
                    " , ast.int_acc_id   " & _
                " FROM   " & _
                    " aso_service_types             ast   " & _
                    " JOIN interface_accounts       ia  ON (ast.int_acc_id=ia.int_acc_id)   " & _
            " ORDER BY   " & _
                    " ast.def_seq_num,ast.aso_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daServTyp As New OracleDataAdapter(cmd)
        Dim dtServTyp As New DataTable

        Try
            con.Open()
            daServTyp.Fill(dtServTyp)
            For Each drServTyp As DataRow In dtServTyp.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drServTyp("ast_id").ToString
                itemData.Text = drServTyp("aso_code").ToString
                itemData.Attributes("aso_code") = drServTyp("aso_code").ToString
                itemData.Attributes("description") = drServTyp("description").ToString
                itemData.Attributes("def_seq_num") = drServTyp("def_seq_num").ToString
                itemData.Attributes("def_draft_by_edas") = drServTyp("def_draft_by_edas").ToString
                itemData.Attributes("def_draft_by_payroll_provider") = drServTyp("def_draft_by_payroll_provider").ToString
                itemData.Attributes("def_paid_out") = drServTyp("def_paid_out").ToString
                itemData.Attributes("def_payment_method") = drServTyp("def_payment_method").ToString
                itemData.Attributes("def_document_required") = drServTyp("def_document_required").ToString
                itemData.Attributes("def_advance_draft_days") = drServTyp("def_advance_draft_days").ToString
                itemData.Attributes("gl_account") = drServTyp("gl_account").ToString
                itemData.Attributes("gl_description") = drServTyp("gl_description").ToString
                itemData.Attributes("int_acc_id") = drServTyp("int_acc_id").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtServTyp.Dispose()
            daServTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddressRecipient(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim AddressData As New RadComboBoxData()
        Dim AddressItemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim ptyId As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            AddressItemData = New RadComboBoxItemData()
            AddressItemData.Text = "Session Expired"
            AddressItemData.Value = "0"
            result.Add(AddressItemData)
            AddressData.Items = result.ToArray()
            Return AddressData
        End If

        If context("pty_id").ToString <> "" Then
            ptyId = context("pty_id").ToString
        Else
            ptyId = "NULL"
        End If

        'If context("matchStr").ToString <> "" Then

        query = String.Format(" SELECT " & _
                                    "  a.add_id            recepient_add_id" & _
                                    "  , TO_CHAR(a.effective_date, 'MM-dd-yyyy') EffDate " & _
                                    "  , TO_CHAR(a.termination_date, 'MM-dd-yyyy') termDate " & _
                                    "  , at.add_type_code   " & _
                                    "  , p.fid_ssn    " & _
                                    "  , p.first_name " & _
                                    "  , p.name       " & _
                                    "  , a.address_1  " & _
                                    "  , a.address_2  " & _
                                    "  , a.address_3  " & _
                                    "  , a.city       " & _
                                    "  , a.state      " & _
                                    "  , a.zip        " & _
                                    "  , SUBSTR(pty_pkg.get_pty_name(a.pty_id), 1, 30)     PROVIDER   " & _
                                    "  , clm_pkg.get_address(a.add_id)     ADDRESS    " & _
                                " FROM   " & _
                                    " addresses   a   " & _
                                    " JOIN  address_types       at    ON (a.add_type_id=at.add_type_id)  " & _
                                    " JOIN  parties              p    ON (a.pty_id=p.pty_id)   " & _
                                " WHERE  " & _
                                    " p.pty_id= " & ptyId & _
                                " ORDER BY   " & _
                                    "  p.name , p.first_name ")

        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAddress As New OracleDataAdapter(cmd)
        Dim dtAddress As New DataTable()
        Try
            con.Open()
            daAddress.Fill(dtAddress)
            For Each dtRow As DataRow In dtAddress.Rows
                AddressItemData = New RadComboBoxItemData()
                AddressItemData.Value = dtRow("recepient_add_id").ToString()
                AddressItemData.Text = dtRow("ADDRESS").ToString()
                AddressItemData.Attributes("effective_date") = dtRow("EffDate").ToString
                AddressItemData.Attributes("termination_date") = dtRow("termDate").ToString
                AddressItemData.Attributes("add_type_code") = dtRow("add_type_code").ToString
                AddressItemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString
                AddressItemData.Attributes("first_name") = dtRow("first_name").ToString
                AddressItemData.Attributes("name") = dtRow("name").ToString
                AddressItemData.Attributes("address_1") = dtRow("address_1").ToString
                AddressItemData.Attributes("address_2") = dtRow("address_2").ToString
                AddressItemData.Attributes("address_3") = dtRow("address_3").ToString
                AddressItemData.Attributes("city") = dtRow("city").ToString
                AddressItemData.Attributes("state") = dtRow("state").ToString
                AddressItemData.Attributes("zip") = dtRow("zip").ToString
                AddressItemData.Attributes("PROVIDER") = dtRow("PROVIDER").ToString
                result.Add(AddressItemData)
            Next
            AddressData.Items = result.ToArray
        Catch ex As Exception
            AddressItemData = New RadComboBoxItemData()
            AddressItemData.Text = "Error"
            AddressItemData.Value = "0"
            AddressItemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
            result.Add(AddressItemData)
            AddressData.Items = result.ToArray()
        Finally
            dtAddress.Dispose()
            daAddress.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        'End If
        Return AddressData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPartyNum(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( p.pty_num LIKE '{0}' OR p.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = String.Format(" SELECT " & _
                                    " 	p.pty_id    recepient_pty_id " & _
                                    " 	, p.pty_num " & _
                                    " 	, p.name " & _
                                    " 	, pt.pty_typ_code       " & _
                                    " FROM  " & _
                                    " 	parties             p      " & _
                                    " 	JOIN  party_usages  pu          ON (p.pty_id=pu.pty_id) " & _
                                    " 	JOIN  party_types   pt          ON  (pu.pty_typ_id=pt.pty_typ_id)       " & _
                                    " WHERE " & _
                                    " 	pt.pty_typ_code='PAYRCP' " & _
                                    EnterKeyCond &
                                    " ORDER BY    " & _
                                    " 	p.pty_num ")

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daParties As New OracleDataAdapter(cmd)
            Dim dtParties As New DataTable()
            Try
                con.Open()
                daParties.Fill(dtParties)
                For Each dtRow As DataRow In dtParties.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("RECEPIENT_PTY_ID").ToString()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Attributes("pty_num") = dtRow("pty_num").ToString
                    itemData.Attributes("name") = dtRow("name").ToString
                    itemData.Attributes("pty_typ_code") = dtRow("pty_typ_code").ToString
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParties.Dispose()
                daParties.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''rgSchedules

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSchedules(ByVal GrpAsoPayId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String) As System.Collections.Generic.IList(Of Schedules)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSchedules As New OracleDataAdapter
        Dim dsSchedules As New DataSet
        Dim l_sortExpression As String
        Dim Query As String
        Dim SchedulesList As New System.Collections.Generic.List(Of Schedules)
        Dim l_schedules As New Schedules
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_schedules = New Schedules
            l_schedules.ErrMsg = "Session Expired"
            SchedulesList.Add(l_schedules)
            Return SchedulesList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ", aso_pay_id"
        Else
            l_sortExpression = " ORDER BY aso_pay_id "
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            Query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() ScheduleCount" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT  " & _
                                                    " GRP_ASO_PAY_ID		aso_pay_id " & _
                                                     " ,ASO_PAY_SCH_ID		aso_pay_sch_id " & _
                                                     " ,SCHEDULE_SEQ		schedule_seq " & _
                                                     " ,SCHEDULE_DATE		schedule_date " & _
                                                     " ,TO_CHAR(SCHEDULE_DATE,'Day') day " & _
                                                " FROM " & _
                                                    " GROUP_ASO_PAY_SCHEDULES " & _
                                                " WHERE " & _
                                                    " GRP_ASO_PAY_ID = " & GrpAsoPayId & _
                                                " ORDER BY " & _
                                                    "schedule_seq " & _
                                        " ) q WHERE 1 = 1 " & _
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(Query, con)
            daSchedules.SelectCommand = cmd
            daSchedules.Fill(dsSchedules)

            For Each drSchedules As DataRow In dsSchedules.Tables(0).Rows
                l_schedules = New Schedules
                l_schedules.aso_pay_id = drSchedules("aso_pay_id").ToString
                l_schedules.aso_pay_sch_id = drSchedules("aso_pay_sch_id").ToString
                l_schedules.schedule_seq = drSchedules("schedule_seq").ToString
                If drSchedules("schedule_date").ToString <> "" Then
                    l_schedules.schedule_date = Format(drSchedules("schedule_date"), "MM-dd-yyyy")
                End If
                l_schedules.day = drSchedules("day").ToString
                l_schedules.RowCount = drSchedules("ScheduleCount").ToString
                l_schedules.ErrMsg = "SUCCESS"
                SchedulesList.Add(l_schedules)
            Next
        Catch ex As Exception
            l_schedules = New Schedules
            l_schedules.ErrMsg = ex.Message.ToString.Replace("""", "'")
            SchedulesList.Add(l_schedules)
        Finally
            dsSchedules.Dispose()
            daSchedules.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SchedulesList
    End Function

    Public Class Schedules
        Private _aso_pay_id As String
        Private _aso_pay_sch_id As String
        Private _schedule_seq As String
        Private _schedule_date As String
        Private _day As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property aso_pay_id() As String
            Get
                Return Me._aso_pay_id
            End Get
            Set(ByVal value As String)
                If Me._aso_pay_id <> value Then
                    Me._aso_pay_id = value
                End If
            End Set
        End Property

        Public Property aso_pay_sch_id() As String
            Get
                Return Me._aso_pay_sch_id
            End Get
            Set(ByVal value As String)
                If Me._aso_pay_sch_id <> value Then
                    Me._aso_pay_sch_id = value
                End If
            End Set
        End Property

        Public Property schedule_seq() As String
            Get
                Return Me._schedule_seq
            End Get
            Set(ByVal value As String)
                If Me._schedule_seq <> value Then
                    Me._schedule_seq = value
                End If
            End Set
        End Property

        Public Property schedule_date() As String
            Get
                Return Me._schedule_date
            End Get
            Set(ByVal value As String)
                If Me._schedule_date <> value Then
                    Me._schedule_date = value
                End If
            End Set
        End Property

        Public Property day() As String
            Get
                Return Me._day
            End Get
            Set(ByVal value As String)
                If Me._day <> value Then
                    Me._day = value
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

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdSchedule(ByVal UpdSchXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim Query As String = " DECLARE " & _
                                        " l_clob	CLOB ; " & _
                                        " BEGIN " & _
                                            " l_clob := :P_GRP_ASO_PAY_SCH ; " & _
                                                " FOR grp_aso_pay_sch IN " & _
                                                    " ( " & _
                                                            " SELECT " & _
                                                                   " TRIM(EXTRACTVALUE(VALUE(X), '/ASO_PAY_SCH/ASO_PAY_SCH_ID'))	aso_pay_sch_id " & _
                                                                   " ,TRIM(EXTRACTVALUE(VALUE(X), '/ASO_PAY_SCH/SCHEDULE_DATE'))	sch_date " & _
                                                            " FROM " & _
                                                                   " TABLE(XMLSEQUENCE(XMLTYPE(l_clob).extract('/GRP_ASO_PAY_SCH/ASO_PAY_SCH'))) X " & _
                                                    " ) " & _
                                                " LOOP " & _
                                                    " UPDATE " & _
                                                        " group_aso_pay_schedules " & _
                                                    " SET " & _
                                                        " schedule_date = grp_aso_pay_sch.sch_date " & _
                                                    " WHERE " & _
                                                        " aso_pay_sch_id = grp_aso_pay_sch.aso_pay_sch_id ; " & _
                                                " END LOOP ; " & _
                                                " :P_MESSAGE :='SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE :='ERR IN GRP_ASO_PAY_SCH ' || SQLERRM ; " & _
                                            " ROLLBACK; " & _
                                        " END; "

            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_GRP_ASO_PAY_SCH", OracleType.Clob).Value = UpdSchXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
