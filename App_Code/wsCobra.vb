'' Who                  When            What  
'' ----------           -----------     -------
'' Anandhi              23-Feb-2016     Modified GetReportingLocation funtion
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.IO
Imports Microsoft.VisualBasic

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsCobra
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString
    Dim ErrMsg As String

    'Added By Bala on 21-Sep-2015- Cobra Adjustment
    'Changed By Ramsekar.K - 17-Jan-2020 - For Member ID.
    <WebMethod(EnableSession:=True)> _
    Public Function GetCobraSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper
            If context("match").ToString.StartsWith("%") Or context("match").ToString.EndsWith("%") Then
                whereCond = String.Format(" AND ( pa.fid_ssn LIKE '{0}' OR pa.member_id LIKE '{0}' OR pa.first_name LIKE '{0}%' OR pa.name LIKE '{0}%' ) ", match)
            Else
                whereCond = String.Format(" AND ( pa.fid_ssn LIKE '%{0}%' OR pa.member_id LIKE '%{0}%' OR pa.first_name LIKE '{0}%' OR pa.name LIKE '{0}%' ) ", match)
            End If
        End If

        If whereCond <> "" Then
            query = " SELECT " &
                                " pa.pty_id " &
                                " , pa.fid_ssn " &
                                " , pa.member_id " &
                                " , pa.birth_date " &
                                " , pa.first_name " &
                                " , pa.name " &
                                " , trim(pa.name) || decode(pa.first_name, null, '', ', ' || trim(pa.first_name ) ) mergeName " &
                     " FROM " &
                                " parties pa " &
                     " WHERE " &
                             " exists ( Select 1  from  group_insured gi where gi.cobra_flag ='Y' and gi.pty_id = pa.pty_id ) " &
                             whereCond &
                     " ORDER BY " &
                             " pa.fid_ssn " &
                             " , pa.birth_date "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daCobraAdjustment As New OracleDataAdapter(cmd)
            Dim dtCobraAdjustment As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daCobraAdjustment.Fill(dtCobraAdjustment)

                If endOffset > dtCobraAdjustment.Rows.Count Then
                    endOffset = dtCobraAdjustment.Rows.Count
                End If

                If endOffset = dtCobraAdjustment.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtCobraAdjustment.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Value = dtCobraAdjustment.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("birth_date", Format(Convert.ToDateTime(dtCobraAdjustment.Rows(DataItem)("birth_date")), "MM-dd-yyyy"))
                    itemData.Attributes.Add("first_name", dtCobraAdjustment.Rows(DataItem)("first_name").ToString())
                    itemData.Attributes.Add("name", dtCobraAdjustment.Rows(DataItem)("name").ToString())
                    itemData.Attributes.Add("mergeName", dtCobraAdjustment.Rows(DataItem)("mergeName").ToString())
                    itemData.Attributes.Add("member_id", dtCobraAdjustment.Rows(DataItem)("member_id").ToString())
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtCobraAdjustment.Dispose()
                daCobraAdjustment.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function
    'Added By Ramsekar on 28-Sep-2015- Payment History Details
    'Changed By Ramsekar on 17-Jan-2020 - For Member ID.
    <WebMethod(EnableSession:=True)> _
    Public Function GetSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""
        Dim whereCond As String = ""
        Dim l_grpID As String
        Dim l_repLocID As String

        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper
            If context("match").ToString.StartsWith("%") Or context("match").ToString.EndsWith("%") Then
                whereCond = String.Format(" AND ( pa.fid_ssn LIKE '{0}' OR pa.member_id LIKE '{0}' OR pa.first_name LIKE '{0}%' OR pa.name LIKE '{0}%' ) ", match)
            Else
                whereCond = String.Format(" AND ( pa.fid_ssn LIKE '%{0}%' OR pa.member_id LIKE '%{0}%' OR pa.first_name LIKE '{0}%' OR pa.name LIKE '{0}%' ) ", match)
            End If
        End If

        If context("grp_id").ToString <> "" Then
            l_grpID = context("grp_id").ToString
        Else
            l_grpID = "NULL"
        End If

        If context("rep_loc_id").ToString <> "" Then
            l_repLocID = context("rep_loc_id").ToString
        Else
            l_repLocID = "NULL"
        End If

        If whereCond <> "" Then
            query = " SELECT " &
                                " pa.pty_id " &
                                " , pa.fid_ssn " &
                                " , pa.member_id " &
                                " , pa.birth_date " &
                                " , pa.first_name " &
                                " , pa.name " &
                                " , trim(pa.name) || decode(pa.first_name, null, '', ', ' || trim(pa.first_name ) ) mergeName " &
                     " FROM " &
                                " parties pa " &
                     " WHERE " &
                                " exists ( " &
                                           " SELECT " &
                                                 " 1 " &
                                           " From " &
                                                 " group_insured gi " &
                                                 " JOIN reporting_locations rl	ON (rl.grp_id = gi.grp_id) " &
                                           " WHERE " &
                                                 " gi.grp_id = " & l_grpID &
                                                 " AND gi.pty_id = pa.pty_id " &
                                                 " AND gi.cobra_flag ='Y' " &
                                                 " AND " &
                                                       " ( " &
                                                           " ( " & l_repLocID & " IS NOT NULL AND rl.rep_loc_id = " & l_repLocID & ") " &
                                                           " OR " &
                                                           " ( " & l_repLocID & " IS NULL) " &
                                                       " ) " &
                                    " ) " &
                                whereCond &
                     " ORDER BY " &
                               " pa.fid_ssn " &
                               " , pa.birth_date "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daCobraAdjustment As New OracleDataAdapter(cmd)
            Dim dtCobraAdjustment As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daCobraAdjustment.Fill(dtCobraAdjustment)

                If endOffset > dtCobraAdjustment.Rows.Count Then
                    endOffset = dtCobraAdjustment.Rows.Count
                End If

                If endOffset = dtCobraAdjustment.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtCobraAdjustment.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Value = dtCobraAdjustment.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("birth_date", Format(Convert.ToDateTime(dtCobraAdjustment.Rows(DataItem)("birth_date")), "MM-dd-yyyy"))
                    itemData.Attributes.Add("first_name", dtCobraAdjustment.Rows(DataItem)("first_name").ToString())
                    itemData.Attributes.Add("name", dtCobraAdjustment.Rows(DataItem)("name").ToString())
                    itemData.Attributes.Add("mergeName", dtCobraAdjustment.Rows(DataItem)("mergeName").ToString())
                    itemData.Attributes.Add("member_id", dtCobraAdjustment.Rows(DataItem)("member_id").ToString())
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtCobraAdjustment.Dispose()
                daCobraAdjustment.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function
    'Added by Ramsekar on 22-09-2015 - ReportingLocation
    'Added by Shahithya on 29-12-2015  - For OrderBy
    'Modified by Anandhi on 23-feb-2016  - to change RepLcocation dropdowm
    <WebMethod(EnableSession:=True)>
    Public Function GetReportingLocation(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim query As String
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND ( rp.rep_loc_code LIKE '{0}' OR rp.description LIKE '{0}' )", matchStr)
        End If

        If context("grp_id").ToString <> "" Then
            query = " SELECT " & _
                         " rp.rep_loc_id " & _
                         " , grp.grp_id " & _
                         " , grp.grp_num " & _
                         " , grp.name " & _
                         " , rp.rep_loc_code " & _
                         " , rp.description " & _
                " FROM " & _
                         " reporting_locations rp " & _
                         " JOIN groups grp ON ( grp.grp_id = rp.grp_id ) " & _
                " WHERE " & _
                         " grp.grp_id =  " & context("grp_id").ToString & _
                           EnterKeyCond & _
                " ORDER BY " & _
                        " rp.rep_loc_code "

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
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    
    'Added by Ramsekar on 29-09-2015 - COBRA Rejected Claims Report
    <WebMethod(EnableSession:=True)> _
    Public Function GetInel(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( ine_code like '{0}' OR ine_comment LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                             " ine_id " & _
                             " , ine_code " & _
                             " , ine_comment " & _
                    " FROM " & _
                             " ineligible_codes " & _
                    " WHERE " & _
                             EnterKeyCond & _
                    " ORDER BY " & _
                            " ine_code "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daInel As New OracleDataAdapter(cmd)
            Dim dtInel As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daInel.Fill(dtInel)
                For Each dtRow As DataRow In dtInel.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("ine_id").ToString()
                    itemData.Text = dtRow("ine_code").ToString()
                    itemData.Attributes("ine_code") = dtRow("ine_code").ToString()
                    itemData.Attributes("ine_comment") = dtRow("ine_comment").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                con.Close()
                cmd.Dispose()
                daInel.Dispose()
                dtInel.Dispose()
            End Try
        End If
        Return comboData
    End Function
    'Added by Ramsekar - 30-09-2015 - Cobra Rejected Claim Details
    'Changed by Ramsekar - 17-Jan-2020 - For Member ID
    <WebMethod(EnableSession:=True)> _
    Public Function GetGroupSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper
        If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
            EnterKeyCond = String.Format(" AND ( p.fid_ssn LIKE '{0}' OR p.member_id LIKE '{0}' OR g.grp_num LIKE '{0}%' OR g.name LIKE '{0}%' ) ", matchStr)
        Else
            EnterKeyCond = String.Format(" AND ( p.fid_ssn LIKE '%{0}%' OR p.member_id LIKE '%{0}%' OR g.grp_num LIKE '{0}%' OR g.name LIKE '{0}%' ) ", matchStr)
        End If

        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                             " gi.pty_id " &
                             " , p.fid_ssn " &
                             " , p.member_id " &
                             " , p.name " &
                             " , p.first_name " &
                             " , gi.hire_date " &
                             " , g.grp_num " &
                             " , g.name grpName " &
                    " From " &
                             " group_insured gi " &
                             " JOIN parties p ON ( p.pty_id = gi.pty_id ) " &
                             " JOIN groups g ON ( g.grp_id = gi.grp_id ) " &
                    " WHERE " &
                             " gi.cobra_flag = 'Y' " &
                             EnterKeyCond &
                    " ORDER BY " &
                            " p.fid_ssn,p.name"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daSSN As New OracleDataAdapter(cmd)
            Dim dtSSN As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daSSN.Fill(dtSSN)
                For Each dtRow As DataRow In dtSSN.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("hire_date") = Format(Convert.ToDateTime(dtRow("hire_date")), "MM-dd-yyyy")
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("grpName") = dtRow("grpName").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtSSN.Dispose()
                daSSN.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    'Added by Ramsekar - 07-10-2015 - Payment History Details - Group Cobra Admin - 'T'
    <WebMethod(EnableSession:=True)> _
    Public Function GetCobraGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        If context("CobraAdmin").ToString = "T" Then
            whereCond = " AND g.cobra_admin = 'T' "
        End If

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " g.grp_id " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                      " FROM " & _
                             " groups g " & _
                     " WHERE " & _
                            EnterKeyCond &
                              whereCond &
                  " ORDER BY " & _
                             " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Added by Palani on 04-Jun-15
    <WebMethod(EnableSession:=True)> _
    Public Function GetSearchCobraGroups(ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CobraGroup)
        Dim conCobraGrp As New OracleConnection
        Dim cmdCobraGrp As New OracleCommand
        Dim daCobraGrp As New OracleDataAdapter
        Dim dsCobraGrp As New DataSet()
        Dim CobraList As New System.Collections.Generic.List(Of CobraGroup)
        Dim cobraGroup As New CobraGroup
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim whereCondition As String = ""

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY GrpNum "
        End If

        Try
            conCobraGrp.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conCobraGrp.Open()

            query = "SELECT * FROM ( " & _
                                                        "SELECT " & _
                                                                        " q.* " & _
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                         " FROM ( " & _
                                                                                 " SELECT" & _
                                                                                                " g.grp_id " & _
                                                                                                ", g.grp_num GrpNum " & _
                                                                                                ", g.name " & _
                                                                                " FROM " & _
                                                                                                " groups g  " & _
                                                                                " WHERE " & _
                                                                                                " g.cobra_admin = 'T' " & _
                                                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                                    " ) "

            cmdCobraGrp = New OracleCommand(query, conCobraGrp)
            daCobraGrp.SelectCommand = cmdCobraGrp
            daCobraGrp.Fill(dsCobraGrp)

            For Each drPayGrp As DataRow In dsCobraGrp.Tables(0).Rows
                cobraGroup = New CobraGroup
                cobraGroup.GrpID = drPayGrp("grp_id").ToString
                cobraGroup.GrpNum = drPayGrp("GrpNum").ToString
                cobraGroup.Name = drPayGrp("name").ToString
                cobraGroup.RowCount = dsCobraGrp.Tables(0).Rows.Count
                cobraGroup.ErrMsg = "SUCCESS"
                CobraList.Add(cobraGroup)
            Next

        Catch ex As Exception
            cobraGroup = New CobraGroup
            cobraGroup.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CobraList.Add(cobraGroup)
        Finally
            dsCobraGrp.Clear()
            daCobraGrp.Dispose()
            cmdCobraGrp.Dispose()
            conCobraGrp.Close()
        End Try

        Return CobraList

    End Function

    Public Class CobraGroup
        Private _GrpNum As String
        Private _Name As String
        Private _GrpID As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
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

    <WebMethod()> _
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        If fieldName = "BATCH_NAME" Then
            fieldName = "UPPER(BATCH_NAME)"
        End If

        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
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
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.LessThan
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                End If
                Exit Select
            Case GridKnownFunction.Between
                strExpression = expression.FieldValue.Split(" ")
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                End If
                Exit Select
            Case GridKnownFunction.NotBetween
                strExpression = expression.FieldValue.Split(" ")
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                End If
                Exit Select
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                End If
                Exit Select
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue = "" Then
                    filterExpressionVal = ""
                Else
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                End If
                Exit Select
        End Select

        Return New String(filterExpressionVal)
    End Function
End Class