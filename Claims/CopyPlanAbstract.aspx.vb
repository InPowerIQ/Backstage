'=====================================================================
'' Purpose : To Copy Plan Abstract 
''
'' Dependent Pages :
''      ucClaimPlanSearch.ascx                  - To select group and Plan
''     
''   Who                When              Purpose
'' ---------        -----------       ---------------
'' Saranya. A        10-Apr-2016         Initial 
''
'' Saranya. A        12-Jun-2016         Remove focus
''
'' Sahimeenal K      26-Mar-2020         To change the datatype of oracleParameter VarChar to Char
'---------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Claims_CopyPalnAbstract
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rbCopyAbrtract.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDetinationDetails(ByVal PlanId As String, ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of DetinationDetails)

        Dim l_sqlconnstr As New ConnString
        Dim conDetinationDetails As New OracleConnection
        conDetinationDetails.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdDetinationDetails As New OracleCommand
        Dim daDetinationDetails As New OracleDataAdapter
        Dim dsDetinationDetails As New DataSet()
        Dim DetinationDetails As New DetinationDetails
        Dim query As String = String.Empty
        Dim filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""
        Dim DetinationDetailsList As New System.Collections.Generic.List(Of DetinationDetails)

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "q.grp_name,q.plan_type,eff_date desc,term_date desc", sortExpressions)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.ColumnUniqueName = "effective_date" Or expression.ColumnUniqueName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If
        Try
            conDetinationDetails.Open()

            query = "SELECT * FROM ( " & _
                                        " SELECT " & _
                                            " q.* " & _
                                            " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " & _
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM ( " & _
                                                     "SELECT  " & _
                                                                "   gpv.pln_num " & _
                                                                " , gpv.plan_type  " & _
                                                                " , gpv.effective_date " & _
                                                                " , gpv.termination_date " & _
                                                                " , gpv.effective_date          eff_date" & _
                                                                " , gpv.termination_date        term_date" & _
                                                                " , gpv.grp_num " & _
                                                                " , gpv.grp_name " & _
                                                                " , gpv.pln_id " & _
                                                    " FROM " & _
                                                                " group_plans_view		gpv " & _
                                                    " WHERE " & _
                                                                " gpv.pln_id <> " & PlanId & _
                                                " ) q " & l_filterExpression.ToUpper & _
                                     " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmdDetinationDetails = New OracleCommand(query, conDetinationDetails)
            daDetinationDetails.SelectCommand = cmdDetinationDetails
            daDetinationDetails.Fill(dsDetinationDetails)

            For Each drDetinationDetails As DataRow In dsDetinationDetails.Tables(0).Rows
                DetinationDetails = New DetinationDetails
                DetinationDetails.grp_num = drDetinationDetails("grp_num").ToString
                DetinationDetails.grp_name = drDetinationDetails("grp_name").ToString
                If drDetinationDetails("effective_date").ToString <> "" Then
                    DetinationDetails.effective_date = Format(drDetinationDetails("effective_date"), "MM-dd-yyyy")
                End If
                If drDetinationDetails("termination_date").ToString <> "" Then
                    DetinationDetails.termination_date = Format(drDetinationDetails("termination_date"), "MM-dd-yyyy")
                End If
                DetinationDetails.pln_num = drDetinationDetails("pln_num").ToString
                DetinationDetails.plan_type = drDetinationDetails("plan_type").ToString
                DetinationDetails.pln_id = drDetinationDetails("pln_id").ToString
                DetinationDetails.RowCount = drDetinationDetails("rows_count").ToString
                DetinationDetails.ErrMsg = "SUCCESS"
                DetinationDetailsList.Add(DetinationDetails)
            Next
        Catch ex As Exception
            DetinationDetails = New DetinationDetails
            DetinationDetails.ErrMsg = ex.Message.ToString
            DetinationDetailsList.Add(DetinationDetails)
        Finally
            dsDetinationDetails.Clear()
            daDetinationDetails.Dispose()
            cmdDetinationDetails.Dispose()
            conDetinationDetails.Close()
        End Try
        Return DetinationDetailsList
    End Function

    Public Class DetinationDetails
        Private _grp_num As String
        Private _grp_name As String
        Private _effective_date As String
        Private _termination_date As String
        Private _pln_num As String
        Private _plan_type As String
        Private _pln_id As Int32
        Private _RowCount As String
        Private _errMsg As String
        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property
        Public Property plan_type() As String
            Get
                Return Me._plan_type
            End Get
            Set(ByVal value As String)
                If Me._plan_type <> value Then
                    Me._plan_type = value
                End If
            End Set
        End Property
        Public Property pln_id() As Int32
            Get
                Return Me._pln_id
            End Get
            Set(ByVal value As Int32)
                If Me._pln_id <> value Then
                    Me._pln_id = value
                End If
            End Set
        End Property
        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenefitLevel(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        Dim matchStr As String = ""
        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
        Else
            matchStr = "%"
        End If
        If context("PlnClmInfoId").ToString <> "" Then

            query = " SELECT " & _
                            " al.acc_lvl_id " & _
                            " , al.acc_lvl_code " & _
                    " FROM " & _
                            " accrual_levels	al	 " & _
                    "  WHERE " & _
                            " acc_lvl_id in (select pbc.acc_lvl_id from plan_benefit_codes pbc where pbc.pln_clm_info_id= '" & context("PlnClmInfoId") & " ') " & _
                             " AND al.acc_lvl_code  LIKE '" & matchStr & "'" & _
                    " ORDER BY " & _
                            " al.acc_lvl_code  "


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCls As New OracleDataAdapter(cmd)
            Dim dtBenCls As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daBenCls.Fill(dtBenCls)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenCls.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("acc_lvl_id").ToString()
                    itemData.Text = dtRow("acc_lvl_code").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenCls.Dispose()
                daBenCls.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBenefitCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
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

        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
        Else
            matchStr = "%"
        End If
        If context("PlnClmInfoId").ToString <> "" Then
            query = " SELECT " & _
                            " bc.ben_id " & _
                            " , bc.ben_code " & _
                            " , bc.description" & _
                    " FROM " & _
                            " benefit_codes bc	 " & _
                    "  WHERE " & _
                            " ben_id IN (SELECT pbc.ben_id FROM plan_benefit_codes pbc WHERE pbc.pln_clm_info_id = '" & context("PlnClmInfoId") & "' AND pbc.acc_lvl_id ='" & context("AcclvlId") & "') " & _
                            " AND bc.ben_code  LIKE '" & matchStr & "'" & _
                    " ORDER BY " & _
                            " bc.ben_code  "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCode As New OracleDataAdapter(cmd)
            Dim dtBenCode As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daBenCode.Fill(dtBenCode)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("ben_id").ToString()
                    itemData.Text = dtRow("ben_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBenCode.Dispose()
                daBenCode.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-26-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function CopyAbstract(ByVal PlnClmInfoId As String, ByVal SrcPlnId As String, ByVal SrcAccLvlID As String, ByVal SrcBenID As String, ByVal SelPlanId As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim message As New OracleParameter
        Dim DetinationDetailsList As New System.Collections.Generic.List(Of DetinationDetails)


        Try
            con.Open()
            query = " BEGIN " & _
                    " 	FOR dest_rec IN " & _
                    " 	( " & _
                    " 		SELECT " & _
                    " 			pln_id " & _
                    " 		FROM " & _
                    " 			plans " & _
                    " 		WHERE " & _
                    " 			pln_id IN (" & SelPlanId & ") " & _
                    " 	) " & _
                    " 	LOOP " & _
                    " 		/* Copy the Plan Abstract */ " & _
                    " 		copy_pkg.copy_plan_abstract  " & _
                    " 		( " & _
                    " 			P_SOURCE_PLN_ID			=> :P_SRC_PLN_ID " & _
                    " 			, P_SOURCE_PLN_CLM_INFO_ID 	=> :P_PLN_CLM_INFO_ID " & _
                    " 			, P_SOURCE_ACC_LVL_ID 		=> :P_SRC_ACC_LVL_ID " & _
                    " 			, P_SOURCE_BEN_ID 		=> :P_SRC_BEN_ID " & _
                    " 			, P_DEST_PLN_ID 			=> dest_rec.pln_id " & _
                    " 			, p_batch_id 			=> 1 " & _
                    " 		) ; " & _
                    " 	END LOOP ; " & _
                    " 	:P_MESSAGE := 'Plan Abstracts Copied' ; " & _
                    " EXCEPTION " & _
                    " 	WHEN OTHERS THEN " & _
                    " 		:P_MESSAGE := SQLERRM ; " & _
                    " END ; "


            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number, 10).Value = PlnClmInfoId
            cmd.Parameters.Add("P_SRC_PLN_ID", OracleType.Number, 10).Value = SrcPlnId

            If SrcAccLvlID = "" Then
                cmd.Parameters.Add("P_SRC_ACC_LVL_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_SRC_ACC_LVL_ID", OracleType.Number, 10).Value = SrcAccLvlID
            End If

            If SrcBenID = "" Then
                cmd.Parameters.Add("P_SRC_BEN_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_SRC_BEN_ID", OracleType.Number, 10).Value = SrcBenID
            End If

            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            retVal = String.Format(message.Value)
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return retVal
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
