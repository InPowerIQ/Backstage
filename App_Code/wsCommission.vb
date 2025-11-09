

' Who             When           What
''--------        -------        -------
''Yogesh         28-Dec-15       Given the order by in GetCommParties function.
''
''Karthik        13-Jan-16       Changed the order by clause in GetCommParties function.
''
''Jaiyanthi      17-Mar-16       Removed GetRecipientParties function and Added Alert To Check Error.
''===========================================================================================


Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Data.OracleClient

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsCommission
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    <WebMethod(EnableSession:=True)> _
    Public Function GetCommParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""


        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " & _
                                    " p.name || NVL2(p.first_name, ', ' || p.first_name, '') || ' (' || p.pty_num || ') ' PartyName " & _
                                    " , p.fid_ssn " & _
                                    " , p.name  " & _
                                    " , p.first_name   " & _
                                    " , DECODE(p.gender,'M','Male','F','Female') gender   " & _
                                    " , TO_CHAR(p.birth_date,'MM-dd-yyyy')  birth_date " & _
                                    " , p.marital_status   " & _
                                    " , p.pty_id   " & _
                                    " , p.pty_num " & _
                                " FROM  " & _
                                        " parties                  p  " & _
                                " WHERE " & _
                                        String.Format(" EXISTS ( " & _
                                                " SELECT " & _
                                                    " 1 " & _
                                                " FROM " & _
                                                    " party_usages              pu " & _
                                                    " JOIN party_types          pt            ON         ( pt.pty_typ_id = pu.pty_typ_id ) " & _
                                                " WHERE " & _
                                                    " pu.pty_id = p.pty_id " & _
                                                    " AND pt.pty_typ_code IN ({0}) " & _
                                            " ) " & _
                                            " AND ( " & _
                                                " p.fid_ssn like '{1}' " & _
                                                " OR p.name like '{1}' " & _
                                                " OR p.first_name like '{1}' " & _
                                                " OR p.pty_num like '{1}' " & _
                                            " ) ", context("partyTypes"), matchStr) & _
                                  " ORDER BY " & _
                                                    " p.pty_num, p.name "



            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtParty.Rows(DataItem)("pty_num").ToString()
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtParty.Rows(DataItem)("fid_ssn").ToString())
                    itemData.Attributes.Add("name", dtParty.Rows(DataItem)("name").ToString())
                    itemData.Attributes.Add("first_name", dtParty.Rows(DataItem)("first_name").ToString())
                    itemData.Attributes.Add("gender", dtParty.Rows(DataItem)("gender").ToString())
                    itemData.Attributes.Add("birth_date", dtParty.Rows(DataItem)("birth_date").ToString())
                    itemData.Attributes.Add("marital_status", dtParty.Rows(DataItem)("marital_status").ToString())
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
                dtParty.Dispose()
                daParty.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetCommGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("matchStr").ToString <> "" Then

            query = String.Format(" SELECT " & _
                             " name " & _
                             " , comm_grp_id " & _
                             " , grp_id " & _
                             " , receivable_type " & _
                      " FROM " & _
                             " comm_groups " & _
                     " WHERE " & _
                            " name Like '{0}'" & _
                  " ORDER BY " & _
                             " name ", matchStr)


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGroups As New OracleDataAdapter(cmd)
            Dim dtGroups As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daGroups.Fill(dtGroups)
                For Each dtRow As DataRow In dtGroups.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("comm_grp_id").ToString()
                    itemData.Attributes("GrpID") = dtRow("grp_id").ToString()
                    itemData.Attributes("ReceivableType") = dtRow("receivable_type").ToString()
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
                dtGroups.Dispose()
                daGroups.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    'Added by Yogesh on 02-Sep-2015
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
    'Added by Yogesh on 02-Sep-2015 - To bind Commission Groups in the grid
    <WebMethod(EnableSession:=True)> _
    Public Function GetCommGrpList(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CommGroup)
        Dim conCommGrp As New OracleConnection
        Dim cmdCommGrp As New OracleCommand
        Dim daCommGrp As New OracleDataAdapter
        Dim dsCommGrp As New DataSet()
        Dim GrpCommList As New System.Collections.Generic.List(Of CommGroup)
        Dim CommGroup As New CommGroup
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""


        conCommGrp.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY name "
        End If

        Try
            conCommGrp.Open()
            query = "SELECT * FROM ( " & _
                                                        "SELECT " & _
                                                                        " q.* " & _
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                         " FROM ( " & _
                                                                        "SELECT" & _
                                                                                  " name Name " & _
                                                                                 " , comm_grp_id CommGrpID " & _
                                                                                 " , grp_id GrpID " & _
                                                                                 " , receivable_type ReceType " & _
                                                                         " FROM " & _
                                                                                  " comm_groups " & _
                                                                    " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                                    " ) "

            cmdCommGrp = New OracleCommand(query, conCommGrp)
            daCommGrp.SelectCommand = cmdCommGrp
            daCommGrp.Fill(dsCommGrp)

            For Each drCommGrp As DataRow In dsCommGrp.Tables(0).Rows
                CommGroup = New CommGroup
                CommGroup.Name = drCommGrp("Name").ToString
                CommGroup.GrpID = drCommGrp("GrpID").ToString
                CommGroup.CommGrpID = drCommGrp("CommGrpID").ToString
                CommGroup.ReceType = drCommGrp("ReceType").ToString
                CommGroup.RowCount = dsCommGrp.Tables(0).Rows.Count
                CommGroup.ErrMsg = "SUCCESS"
                GrpCommList.Add(CommGroup)
            Next
        Catch ex As Exception
            CommGroup = New CommGroup
            CommGroup.ErrMsg = ex.Message.Replace("""", "'")
            GrpCommList.Add(CommGroup)
        Finally
            dsCommGrp.Clear()
            daCommGrp.Dispose()
            cmdCommGrp.Dispose()
            conCommGrp.Close()
        End Try

        Return GrpCommList
    End Function

    Public Class CommGroup

        Private _Name As String
        Private _GrpID As String
        Private _ReceType As String
        Private _CommGrpID As String
        Private _RowCount As Integer
        Private _errMsg As String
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
        Public Property CommGrpID() As String
            Get
                Return Me._CommGrpID
            End Get
            Set(ByVal value As String)
                If Me._CommGrpID <> value Then
                    Me._CommGrpID = value
                End If
            End Set
        End Property
        Public Property ReceType() As String
            Get
                Return Me._ReceType
            End Get
            Set(ByVal value As String)
                If Me._ReceType <> value Then
                    Me._ReceType = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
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
End Class