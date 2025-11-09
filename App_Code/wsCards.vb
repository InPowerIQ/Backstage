'=====================================================================================


''   Who                    When                What  
'' ----------            -----------           -------
'' Saranya               05-02-2016            Added attribute for displaying error message
''
'' Poorna K              04-28-2017            Added active_flag in GetFindDescription function.
''
'' Anisha A              01-02-2020            Added Member Id column in GetcardSSN function.
Imports System.Web
Imports Microsoft.VisualBasic
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data
Imports System.Linq
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.IO
' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsCards
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    <WebMethod()> _
    Public Function HelloWorld() As String
        Return "Hello World"
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetFindParties(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FindPartiesList)
        Dim conFindParties As New OracleConnection
        Dim cmdFindParties As New OracleCommand
        Dim daFindParties As New OracleDataAdapter
        Dim dsFindParties As New DataSet()
        Dim FindPartiesList As New System.Collections.Generic.List(Of FindPartiesList)
        Dim FindParties As New FindPartiesList
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY PTY_NUM "
        End If

        Try

            Dim l_connstr As New ConnString
            conFindParties.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conFindParties.Open()
            query = " SELECT " & _
                                " pty.pty_num PTY_NUM " & _
                                ", pty.name NAME " & _
                                ", pty.pty_id PTY_ID " & _
                      " FROM " & _
                                 " parties pty " & _
                      " WHERE " & _
                                " EXISTS (" & _
                                                " SELECT " & _
                                                            " 1 " & _
                                                " FROM " & _
                                                            " party_usages pu " & _
                                                            " JOIN party_types             pt " & _
                                                            " ON (pt.pty_typ_id = pu.pty_typ_id) " & _
                                                " WHERE " & _
                                                            " pu.pty_id = pty.pty_id " & _
                                                " AND " & _
                                                            " pt.pty_typ_code = 'NET' " & _
                                       "  ) " & _
                                                l_filterExpression & _
                                                 l_sortExpressions

            cmdFindParties = New OracleCommand(query, conFindParties)
            daFindParties.SelectCommand = cmdFindParties
            daFindParties.Fill(dsFindParties)

            For Each drFindGrp As DataRow In dsFindParties.Tables(0).Rows
                FindParties = New FindPartiesList
                FindParties.PTY_NUM = drFindGrp("PTY_NUM").ToString
                FindParties.NAME = drFindGrp("NAME").ToString
                FindParties.PTY_ID = drFindGrp("PTY_ID").ToString
                FindParties.ErrMsg = "SUCCESS"
                FindPartiesList.Add(FindParties)
            Next
        Catch ex As Exception
            FindParties = New FindPartiesList
            FindParties.ErrMsg = "Problem in Groups. Please contact Administrator"
            FindPartiesList.Add(FindParties)
        Finally
            dsFindParties.Clear()
            daFindParties.Dispose()
            cmdFindParties.Dispose()
            conFindParties.Close()
        End Try

        Return FindPartiesList
    End Function

    Public Class FindPartiesList
        Private _Pty_Num As String
        Private _Name As String
        Private _pty_id As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property PTY_NUM As String
            Get
                Return Me._Pty_Num
            End Get
            Set(ByVal value As String)
                If Me._Pty_Num <> value Then
                    Me._Pty_Num = value
                End If
            End Set
        End Property

        Public Property NAME As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property PTY_ID As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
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
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class

    <WebMethod()> _
    Private Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        If fieldName = "PTY_NUM" Then
            fieldName = "UPPER(PTY_NUM)"
        ElseIf fieldName = "DESCRIPTION" Then
            fieldName = "UPPER(DESCRIPTION)"
        End If
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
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
                If expression.FieldValue.ToString <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                Else
                    filterExpressionVal = ""
                End If

                Exit Select
            Case GridKnownFunction.EndsWith
                filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Else
                    filterExpressionVal = ""
                End If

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
    ' Added by Revathi.G - 14.10.2015
    <WebMethod(EnableSession:=True)> _
    Public Function GetCardBatches(ByVal pageIndex As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CardBatchesList)
        Dim conCardBatches As New OracleConnection
        Dim cmdCardBatches As New OracleCommand
        Dim daCardBatches As New OracleDataAdapter
        Dim dsCardBatches As New DataSet()
        Dim CardBatchesList As New System.Collections.Generic.List(Of CardBatchesList)
        Dim CardBatches As New CardBatchesList
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCond As String

        

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression = "" Then
            whereCond = " WHERE cb.status = 'N' "
        Else
            whereCond = ""
        End If


        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY CRD_BAT_ID DESC "
        End If

        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        Try

            Dim l_connstr As New ConnString
            conCardBatches.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conCardBatches.Open()

            query = " SELECT * FROM " & _
                                    " 	( " & _
                                    " 	SELECT " & _
                                    " 		q.* " & _
                                    " 		, ROW_NUMBER() OVER( " & l_sortExpressions & " ) rnum " & _
                                    " 		, MAX(ROWNUM) OVER (PARTITION BY 1) row_count " & _
                                    " 	FROM				 " & _
                                    " 		( " & _
                                    " 			SELECT  " & _
                                    "                                cb.crd_bat_id CRD_BAT_ID   " & _
                                    "                                , cb.description DESCRIPTION  " & _
                                    "                                , cb.created_by CREATED_BY  " & _
                                    "                                , cb.status STATUS  " & _
                                    "                        FROM  " & _
                                    "                                  card_batches cb  " & _
                                                                    whereCond &
                                                                    l_sortExpressions &
                                    " 			) q " & _
                                    " 	WHERE " & _
                                    " 		1 = 1 " & _
                                            l_filterExpression &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdCardBatches = New OracleCommand(query, conCardBatches)
            daCardBatches.SelectCommand = cmdCardBatches
            daCardBatches.Fill(dsCardBatches)

            cmdCardBatches.Dispose()

            query = " SELECT COUNT(*) FROM " & _
                                    " 	( " & _
                                    " 	SELECT " & _
                                    " 		q.* " & _
                                    " 	FROM				 " & _
                                    " 		( " & _
                                    " 			SELECT  " & _
                                    "                                cb.crd_bat_id CRD_BAT_ID   " & _
                                    "                                , cb.description DESCRIPTION  " & _
                                    "                                , cb.created_by CREATED_BY  " & _
                                    "                                , cb.status STATUS  " & _
                                    "                        FROM  " & _
                                    "                                  card_batches cb  " & _
                                                                    whereCond &
                                                                    l_sortExpressions &
                                    " 			) q " & _
                                    " 	WHERE " & _
                                    " 		1 = 1 " & _
                                            l_filterExpression &
                                    " ) "


            cmdCardBatches = New OracleCommand(query, conCardBatches)
            Dim batchCount As Integer = cmdCardBatches.ExecuteScalar

            For Each drCardBatches As DataRow In dsCardBatches.Tables(0).Rows
                CardBatches = New CardBatchesList
                CardBatches.CRD_BAT_ID = drCardBatches("CRD_BAT_ID").ToString
                CardBatches.DESCRIPTION = drCardBatches("DESCRIPTION").ToString
                CardBatches.CREATED_BY = drCardBatches("CREATED_BY").ToString
                CardBatches.STATUS = drCardBatches("STATUS").ToString
                CardBatches.RowCount = batchCount
                CardBatches.ErrMsg = "SUCCESS"
                CardBatchesList.Add(CardBatches)
            Next
        Catch ex As Exception
            CardBatches = New CardBatchesList
            CardBatches.ErrMsg = "Problem in Cards. Please contact Administrator"
            CardBatchesList.Add(CardBatches)
        Finally
            dsCardBatches.Clear()
            daCardBatches.Dispose()
            cmdCardBatches.Dispose()
            conCardBatches.Close()
        End Try

        Return CardBatchesList
    End Function

    Public Class CardBatchesList
        Private _crd_bat_id As String
        Private _description As String
        Private _created_by As String
        Private _status As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property CRD_BAT_ID As String
            Get
                Return Me._crd_bat_id
            End Get
            Set(ByVal value As String)
                If Me._crd_bat_id <> value Then
                    Me._crd_bat_id = value
                End If
            End Set
        End Property

        Public Property DESCRIPTION As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property CREATED_BY As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property
        Public Property STATUS As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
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
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class
    ' Added by Ramsekar - 13.10.2015
    ' Added active_flag column by Poorna K - 04-28-2017
    <WebMethod(EnableSession:=True)> _
    Public Function GetFindDescription(ByVal pageIndex As Int32, ByVal sortExpressions As String, ByVal filterExpressions As String) As System.Collections.Generic.IList(Of FindDescription)
        Dim conFindDesc As New OracleConnection
        Dim cmdFindDesc As New OracleCommand
        Dim daFindDesc As New OracleDataAdapter
        Dim dsFindDesc As New DataSet()
        Dim FindDescription As New System.Collections.Generic.List(Of FindDescription)
        Dim FindDesc As New FindDescription
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim l_sortExpressions, filterExpressionVal As String
        'Dim l_filterExpression As String = ""

        'For Each expression As GridFilterExpression In filterExpressionlist
        '    filterExpressionVal = GetFilterExpression(expression)
        '    If filterExpressionVal <> "" Then
        '        If l_filterExpression <> "" Then
        '            l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
        '        Else
        '            If filterExpressionVal <> "" Then
        '                l_filterExpression = " AND " + filterExpressionVal
        '            End If
        '        End If
        '    End If
        'Next

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY DESCRIPTION "
        End If

        Try
            Dim l_connstr As New ConnString
            conFindDesc.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conFindDesc.Open()

            query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                                    " q.* " & _
                                                    " , Count(*) OVER() descCount" & _
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                                " SELECT " & _
                                                            " description DESCRIPTION " & _
                                                            " , crd_temp_id CRD_TEMP_ID " & _
                                                            " , active_flag " & _
                                                  " FROM " & _
                                                             " card_templates " & _
                                                  " ) q WHERE  1 = 1 " & filterExpressions & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdFindDesc = New OracleCommand(query, conFindDesc)
            daFindDesc.SelectCommand = cmdFindDesc
            daFindDesc.Fill(dsFindDesc)

            For Each drFindGrp As DataRow In dsFindDesc.Tables(0).Rows
                FindDesc = New FindDescription
                FindDesc.DESCRIPTION = drFindGrp("DESCRIPTION").ToString
                FindDesc.CRD_TEMP_ID = drFindGrp("CRD_TEMP_ID").ToString
                FindDesc.active_flag = drFindGrp("active_flag").ToString
                FindDesc.RowCount = drFindGrp("descCount").ToString
                FindDesc.ErrMsg = "SUCCESS"
                FindDescription.Add(FindDesc)
            Next
        Catch ex As Exception
            FindDesc = New FindDescription
            FindDesc.ErrMsg = "Problem in getting Description. Please contact Administrator"
            FindDescription.Add(FindDesc)
        Finally
            dsFindDesc.Clear()
            daFindDesc.Dispose()
            cmdFindDesc.Dispose()
            conFindDesc.Close()
        End Try

        Return FindDescription
    End Function

    Public Class FindDescription
        Private _description As String
        Private _crd_temp_id As String
        Private _active_flag As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property DESCRIPTION As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property CRD_TEMP_ID As String
            Get
                Return Me._crd_temp_id
            End Get
            Set(ByVal value As String)
                If Me._crd_temp_id <> value Then
                    Me._crd_temp_id = value
                End If
            End Set
        End Property

        Public Property active_flag() As String
            Get
                Return Me._active_flag
            End Get
            Set(ByVal value As String)
                If Me._active_flag <> value Then
                    Me._active_flag = value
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
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class
    'Added by Ramsekar - 15-10-2015
    <WebMethod(EnableSession:=True)>
    Public Function GetUnassignedPlans(ByVal sortExperssion As String, ByVal filterExperssion As String) As System.Collections.Generic.IList(Of Plans)
        Dim conPlans As New OracleConnection
        conPlans.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPlans As New OracleCommand
        Dim daPlans As New OracleDataAdapter
        Dim dsplans As New DataSet()
        Dim query As String = ""
        Dim PlansDetails As New System.Collections.Generic.List(Of Plans)
        Dim l_plans As New Plans

        sortExperssion = " ORDER BY " & If(sortExperssion = String.Empty, "GRP_NUM", sortExperssion)
        Try

            query = " SELECT * FROM ( " & _
                                             " SELECT " & _
                                                      " q.* " & _
                                                      " , ROW_NUMBER() OVER (  " & sortExperssion & " ) rnum " & _
                                                      " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                      " FROM ( " & _
                    " SELECT " & _
                             " g.grp_num " & _
                             " , p.pln_num " & _
                             " , pt.pln_typ_code " & _
                             " , p.effective_date " & _
                             " , p.termination_date " & _
                             " , pft.pln_fnd_typ_code " & _
                             " , g.name " & _
                             " , p.description " & _
                             " , p.pln_id " & _
                             " , p.pln_fnd_id " & _
                             " , p.pln_typ_id " & _
                    " FROM " & _
                             " plans p " & _
                             " JOIN groups                g          ON (g.grp_id = p.grp_id) " & _
                             " JOIN plan_types                      pt         ON (pt.pln_typ_id = p.pln_typ_id) " & _
                             " JOIN plan_funding_types       pft        ON (pft.pln_fnd_id = p.pln_fnd_id) " & _
                    " WHERE " & _
                             " Not EXISTS " & _
                                          " ( " & _
                                              " SELECT " & _
                                                       " 1 " & _
                                              " FROM " & _
                                                       " plan_card_templates pct " & _
                                              " WHERE " & _
                                                       " pct.pln_id = p.pln_id " & _
                                          " ) " & _
                            " AND id_card_flag = 'Y' ) q " & _
                            " ) "

            cmdPlans = New OracleCommand(query, conPlans)
            daPlans.SelectCommand = cmdPlans
            daPlans.Fill(dsplans)

            For Each drPlans As DataRow In dsplans.Tables(0).Rows
                l_plans = New Plans
                l_plans.grp_num = drPlans("grp_num").ToString
                l_plans.pln_num = drPlans("pln_num").ToString
                l_plans.pln_typ_code = drPlans("pln_typ_code").ToString
                l_plans.effective_date = Format(Convert.ToDateTime(drPlans("effective_date")), )
                l_plans.termination_date = Format(Convert.ToDateTime(drPlans("termination_date")), "MM-dd-yyyy")
                l_plans.pln_fnd_typ_code = drPlans("pln_fnd_typ_code").ToString
                l_plans.name = drPlans("name").ToString
                l_plans.description = drPlans("description").ToString
                l_plans.RowCount = drPlans("rows_count").ToString
                l_plans.PLN_ID = drPlans("pln_id").ToString
                l_plans.Pln_fnd_id = drPlans("pln_fnd_id").ToString
                l_plans.pln_typ_id = drPlans("pln_typ_id").ToString
                l_plans.ErrMsg = "SUCCESS"
                PlansDetails.Add(l_plans)
            Next
        Catch ex As Exception
            l_plans = New Plans
            l_plans.ErrMsg = "Problem in getting Plans. Please contact Administrator"
            PlansDetails.Add(l_plans)
        Finally
            dsplans.Clear()
            daPlans.Dispose()
            cmdPlans.Dispose()
            conPlans.Close()
        End Try
        Return PlansDetails
    End Function

    Public Class Plans
        Private _GrpNum As String
        Private _PlanNum As String
        Private _PlanTypCode As String
        Private _EffDate As String
        Private _TermDate As String
        Private _FundingType As String
        Private _Name As String
        Private _Description As String
        Private _rows_count As String
        Private _errMsg As String
        Private _pln_id As String
        Private _pln_fnd_id As String
        Private _pln_typ_id As String

        Public Property grp_num As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property pln_num As String
            Get
                Return Me._PlanNum
            End Get
            Set(ByVal value As String)
                If Me._PlanNum <> value Then
                    Me._PlanNum = value
                End If
            End Set
        End Property

        Public Property pln_typ_code As String
            Get
                Return Me._PlanTypCode
            End Get
            Set(ByVal value As String)
                If Me._PlanTypCode <> value Then
                    Me._PlanTypCode = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property pln_fnd_typ_code As String
            Get
                Return Me._FundingType
            End Get
            Set(ByVal value As String)
                If Me._FundingType <> value Then
                    Me._FundingType = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As Integer)
                If (Me._rows_count <> value) Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property PLN_ID() As String
            Get
                Return _pln_id
            End Get
            Set(ByVal value As String)
                If Me._pln_id <> value Then
                    Me._pln_id = value
                End If
            End Set
        End Property

        Public Property Pln_fnd_id() As String
            Get
                Return _pln_fnd_id
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_id <> value Then
                    Me._pln_fnd_id = value
                End If
            End Set
        End Property

        Public Property pln_typ_id() As String
            Get
                Return _pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_id <> value Then
                    Me._pln_typ_id = value
                End If
            End Set
        End Property

    End Class
    'Added by Revathi.G on 22-09-2015 - ReportingLocation
    <WebMethod(EnableSession:=True)>
    Public Function GetReportingLocation(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim query As String
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim grpID As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"
        grpID = context("grp_id").ToString
        EnterKeyCond = String.Format(" AND ( rp.rep_loc_code LIKE '{0}' OR rp.description LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                         " rp.rep_loc_id " & _
                         " , grp.grp_id " & _
                         " , rp.rep_loc_code " & _
                         " , rp.description " & _
                " FROM " & _
                         " reporting_locations rp " & _
                         " JOIN groups grp ON ( grp.grp_id = rp.grp_id ) " & _
                " WHERE " & _
                         " grp.grp_id = " & grpID & _
                         " AND rp.billable_flag = 'Y' " & _
                          EnterKeyCond

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

            Dim cmd As New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                da.Fill(dt)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("rep_loc_id") = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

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
    'Added By Bala on 21-Sep-2015- Card SSN
    'Added By Anisha A on 01-02-2020- Member ID changes
    <WebMethod(EnableSession:=True)>
    Public Function GetcardSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""
        Dim EnterKeyCond As String = ""

        match = context("match").ToString.ToUpper
        If context("match").ToString.StartsWith("%") Or context("match").ToString.EndsWith("%") Then
            EnterKeyCond = String.Format(" ( p.fid_ssn LIKE '{0}' OR p.member_id LIKE '{0}' OR p.first_name LIKE '{0}%' OR p.name LIKE '{0}%' )", match)
        Else
            EnterKeyCond = String.Format(" ( p.fid_ssn LIKE '%{0}%' OR p.member_id LIKE '%{0}%' OR p.first_name LIKE '{0}%' OR p.name LIKE '{0}%' )", match)
        End If
        query = " SELECT " &
                            " pp.pty_id " &
                            " , p.fid_ssn " &
                            " , p.member_id " &
                            " , p.pty_num " &
                            " , p.first_name " &
                            " , p.name " &
                            " , gi.pty_id  principal_pty_id " &
                            " , TO_CHAR(p.birth_date,'MM-dd-RRRR')   birth_date " &
                 " FROM " &
                            " plan_participants  pp " &
                            " JOIN parties       p  ON (p.pty_id = pp.pty_id) " &
                            " JOIN group_insured gi ON (gi.grp_ins_id = pp.grp_ins_id) " &
                " WHERE " &
                           " pp.pln_id = " & context("planid") &
                            " AND " & EnterKeyCond & ""

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daBillGen As New OracleDataAdapter(cmd)
            Dim dtBillGen As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daBillGen.Fill(dtBillGen)

                If endOffset > dtBillGen.Rows.Count Then
                    endOffset = dtBillGen.Rows.Count
                End If

                If endOffset = dtBillGen.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtBillGen.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Value = dtBillGen.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("member_id", dtBillGen.Rows(DataItem)("member_id").ToString())
                    itemData.Attributes.Add("pty_num", dtBillGen.Rows(DataItem)("pty_num").ToString())
                    itemData.Attributes.Add("first_name", dtBillGen.Rows(DataItem)("first_name").ToString())
                    itemData.Attributes.Add("name", dtBillGen.Rows(DataItem)("name").ToString())
                    itemData.Attributes.Add("principal_pty_id", dtBillGen.Rows(DataItem)("principal_pty_id").ToString())
                    itemData.Attributes.Add("birth_date", dtBillGen.Rows(DataItem)("birth_date").ToString())
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtBillGen.Dispose()
                daBillGen.Dispose()
                con.Close()
            End Try
            Return comboData
    End Function
    ''modified by Bala On 15-Oct-2015 - ComboBox value Field changed into Pln_id
    <WebMethod(EnableSession:=True)> _
    Public Function GetCopyRenewPlan(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim FilterStr As String = context("FilterStr").ToString
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                                             " g.grp_num     GroupNum " & _
                                                " , g.name      Name " & _
                                                " , p.pln_num   PlanNum " & _
                                                " , p.description  Description " & _
                                                " , TO_CHAR(p.effective_date,'MM-dd-RRRR')   EffDate " & _
                                                " , TO_CHAR(p.termination_date,'MM-dd-RRRR')   TermDate " & _
                                                " , p.pln_id         PlnID " & _
                                                " , g.grp_id         GrpID " & _
                                            " FROM " & _
                                                " plans p " & _
                                                " JOIN groups g	ON (g.grp_id = p.grp_id) " & _
                                            " WHERE " & _
                                                " pln_typ_id in (SELECT pln_typ_id FROM txn_plan_types WHERE txn_type = 'C') " & _
                                                " AND id_card_flag = 'Y' " & _
                                                EnterKeyCond


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()
            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                'Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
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
                    itemData.Attributes("EffDte") = dtRow("EffDate").ToString()
                    itemData.Attributes("TrmDte") = dtRow("TermDate").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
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
End Class



