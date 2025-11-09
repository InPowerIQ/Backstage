''=======================================================================================================
''
'    Who                When               Purpose
'' --------            -----------       ----------
'' Kavikumar          03-Nov-2014         Initial
'' Ramsekar           16-Sep-2015         Added OnClientKeyPressing for ComboBox
'' Revathy            06-Oct-15          Made Change of Admin Model in to ClaimsCodesModel
'' Ramsekar           16-Jun-16          Revisit Page.   
'' Sridevi K R        25-Mar-2020        Changed OracleOutputParameter datatype from Varchar to Char for Cloud migration
''=======================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Admin_CopyAutoCoderScheme
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        edsRuleType.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlansScheme(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlansScheme)
        Dim planSchemeCmd As New OracleCommand
        Dim daClaim As New OracleDataAdapter
        Dim dsClaim As New DataSet()
        Dim PlansList As New System.Collections.Generic.List(Of PlansScheme)
        Dim l_PlanScheme As New PlansScheme
        Dim planScheme As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_sqlconnstr As New ConnString
        Dim planSchemeCon As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("userName") Is Nothing Then
            l_PlanScheme = New PlansScheme
            l_PlanScheme.ErrMsg = "Session Expired"
            PlansList.Add(l_PlanScheme)
            Return PlansList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY ben_sch_code "
        End If

        Try
            planScheme = " SELECT " &
                                  " ben_sch_id " &
                                  " , ben_sch_code " &
                                  " , description " &
                         " FROM " &
                                  " benefit_rule_schemes " &
                         " WHERE " &
                                  " 1 = 1 " &
                                  l_filterExpression &
                                  l_sortExpressions


            planSchemeCon.Open()
            planSchemeCmd = New OracleCommand(planScheme, planSchemeCon)
            daClaim.SelectCommand = planSchemeCmd
            daClaim.Fill(dsClaim)

            For Each drClaimRef As DataRow In dsClaim.Tables(0).Rows
                l_PlanScheme = New PlansScheme
                l_PlanScheme.ben_sch_id = drClaimRef("ben_sch_id").ToString
                l_PlanScheme.ben_sch_code = drClaimRef("ben_sch_code").ToString
                l_PlanScheme.description = drClaimRef("description").ToString
                l_PlanScheme.ErrMsg = "SUCCESS"
                PlansList.Add(l_PlanScheme)
            Next
        Catch ex As Exception
            l_PlanScheme = New PlansScheme
            l_PlanScheme.ErrMsg = "Problem in getting Scheme.Please contact Administrator"
            PlansList.Add(l_PlanScheme)
        Finally
            dsClaim.Clear()
            daClaim.Dispose()
            planSchemeCmd.Dispose()
            planSchemeCon.Close()
        End Try
        Return PlansList
    End Function

    Public Class PlansScheme
        Private _ben_sch_code As String
        Private _description As String
        Private _ben_sch_id As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property ben_sch_code() As String
            Get
                Return Me._ben_sch_code
            End Get
            Set(ByVal value As String)
                If Me._ben_sch_code <> value Then
                    Me._ben_sch_code = value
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

        Public Property ben_sch_id() As String
            Get
                Return Me._ben_sch_id
            End Get
            Set(ByVal value As String)
                If Me._ben_sch_id <> value Then
                    Me._ben_sch_id = value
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

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg = value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod()>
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
                filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.DoesNotContain
                filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.StartsWith
                filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.EndsWith
                filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.EqualTo
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotEqualTo
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.GreaterThan
                filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.LessThan
                filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.GreaterThanOrEqualTo
                filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.LessThanOrEqualTo
                filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.Between
                strExpression = expression.FieldValue.Split(" ")
                filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                Exit Select
            Case GridKnownFunction.NotBetween
                strExpression = expression.FieldValue.Split(" ")
                filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                Exit Select
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                Exit Select
            Case GridKnownFunction.NotIsNull
                filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                Exit Select
        End Select
        Return New String(filterExpressionVal)
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBenCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim ErrMsg As String = "SUCCESS"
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
            whereCond = String.Format(" AND ( bc.ben_code LIKE '{0}' OR bc.description LIKE '{0}' ) ", match)
        End If

        If context("ben_sch_id") <> "" Then
            Query = " SELECT " &
                               " bc.ben_id " &
                               " , bc.ben_code " &
                               " , bc.description " &
                " FROM " &
                               " benefit_codes bc " &
                " WHERE " &
                               " bc.ben_id IN (SELECT brc.ben_id FROM benefit_rules br, benefit_rule_codes brc WHERE br.ben_sch_id = " & context("ben_sch_id") & " AND br.ben_rul_id = brc.ben_rul_id ) " &
                               whereCond &
                " ORDER BY " &
                                " bc.ben_code "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Query, con)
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
                dtBenCode.Dispose()
                daBenCode.Dispose()
                con.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CopyAutoCodeScheme(ByVal Rule_typ_id As String, ByVal BenId As String, ByVal BenSchId As String, ByVal benSchduleValue As String) As String
        Dim ErrMsg As OracleParameter
        Dim l_Sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_Sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ValTermResult As String = ""
        Dim Query As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            Query = " DECLARE " &
                                    " l_cursor	    		SYS_REFCURSOR; " &
                                    " l_dest_ben_sch_id     VARCHAR2(1000) ; " &
                    " BEGIN " &
                                    " OPEN l_cursor FOR  " &
                                                " SELECT ben_sch_id  FROM benefit_rule_schemes WHERE  ben_sch_id IN (" & benSchduleValue & ") ; " &
                                    " LOOP " &
                                                " FETCH l_cursor INTO  l_dest_ben_sch_id ;   " &
                                                " EXIT WHEN l_cursor% NOTFOUND; " &
                                        "copy_pkg.copy_ben_rul_scheme ( p_source_ben_sch_id => " & BenSchId & " , p_source_ben_rul_typ_id=> " & Rule_typ_id & ", p_source_ben_id => " & BenId & " , p_dest_ben_sch_id =>  l_dest_ben_sch_id ); " &
                                    " END LOOP;" &
                                    " CLOSE  l_cursor; " &
                                    " :P_MESSAGE :='SUCCESS'; " &
                    " EXCEPTION " &
                             " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                    " ROLLBACK; " &
                    " END; "

            cmd = New OracleCommand(Query, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            '' Added by Sridevi On 03-25-2020
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                ValTermResult = ErrMsg.Value
            Else
                ValTermResult = "SUCCESS"
            End If

        Catch ex As Exception
            ValTermResult = ex.Message
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return ValTermResult
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
