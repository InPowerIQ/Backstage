'================================================================================================================================
' Purpose : To Add Counties and Cities

'  Who                         When             What
' --------                   -------            -------
'' Yohapriya s              10-Jul-2020         Initial
''======================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class ADS_SetupCountiesandCities
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function StateCombo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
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
        If context("matchStr").ToString <> "" Then
            matchStr = " AND state_code LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        End If
        query = " SELECT " &
                            " ps.payroll_state_id " &
                            " , ps.state_code " &
                            " , ps.state_name " &
                " FROM " &
                            " payroll_states ps " &
                " WHERE " &
                            " 1=1 " & matchStr &
                " ORDER BY " &
                            " ps.state_code "

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCPT As New OracleDataAdapter(cmd)
        Dim dtCPT As New DataTable()

        Try
            con.Open()
            daCPT.Fill(dtCPT)

            For Each dtRow As DataRow In dtCPT.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("payroll_state_id").ToString()
                itemData.Text = dtRow("state_code").ToString()
                itemData.Attributes("state_name") = dtRow("state_name").ToString()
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
            dtCPT.Dispose()
            daCPT.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CountyCombo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        ''Dim payrol As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("matchStr").ToString <> "" Then
            matchStr = " AND county LIKE '" + context("matchStr").ToString & "%'"
        End If

        query = " SELECT " &
                            " sc.sta_coun_id " &
                            " , sc.county " &
                " FROM " &
                            " state_counties sc " &
                            " JOIN payroll_states ps ON ( ps.payroll_state_id = sc.payroll_state_id ) " &
                " WHERE " &
                        " NOT EXISTS ( SELECT 1 from county_cities where sta_city_id = " & context("sta_city_id").ToString & "AND sta_coun_id = sc.sta_coun_id AND ps.payroll_state_id = " & context("payrol_sta_id").ToString & " ) " &
                        " AND ps.payroll_state_id = " & context("payrol_sta_id").ToString &
                         matchStr &
                " ORDER BY " &
                            " sc.sta_coun_id "


        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCPT As New OracleDataAdapter(cmd)
        Dim dtCPT As New DataTable()

        Try
            con.Open()
            daCPT.Fill(dtCPT)

            For Each dtRow As DataRow In dtCPT.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("sta_coun_id").ToString()
                itemData.Text = dtRow("county").ToString()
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
            dtCPT.Dispose()
            daCPT.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function CityCombo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        ''Dim payrolid As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("matchStr").ToString <> "" Then
            matchStr = " AND city LIKE '" + context("matchStr").ToString & "%'"
        End If
        query = " SELECT " &
                            " sc.sta_city_id " &
                            " , sc.city " &
                " FROM " &
                            " state_cities sc " &
                            " JOIN payroll_states ps ON ( ps.payroll_state_id = sc.payroll_state_id ) " &
                " WHERE " &
                            " NOT EXISTS ( SELECT 1 from county_cities where sta_coun_id = " & context("state_id").ToString & "AND sta_city_id = sc.sta_city_id AND ps.payroll_state_id = " & context("payrol_sta_id").ToString & " ) " &
                            " AND ps.payroll_state_id = " & context("payrol_sta_id").ToString & matchStr &
                " ORDER BY " &
                            " sc.sta_city_id "


        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCPT As New OracleDataAdapter(cmd)
        Dim dtCPT As New DataTable()

        Try
            con.Open()
            daCPT.Fill(dtCPT)

            For Each dtRow As DataRow In dtCPT.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("sta_city_id").ToString()
                itemData.Text = dtRow("city").ToString()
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
            dtCPT.Dispose()
            daCPT.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCountiesRecords(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal stateId As String) As System.Collections.Generic.IList(Of Counties)
        Dim counties As New System.Collections.Generic.List(Of Counties)
        Dim l_Counties As New Counties
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim filterExpressionVal As String
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim WhereCondition As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Counties = New Counties
            l_Counties.ErrMsg = "Session Expired"
            counties.Add(l_Counties)
            Return counties
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "state_id,county", sortExpressions)

        If stateId <> "" Then
            WhereCondition = " WHERE ps.payroll_state_id = " & stateId
        End If

        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            "FROM ( " &
                                " SELECT " &
                                    " sc.sta_coun_id        state_id " &
                                    " , sc.County           county " &
                                    " , ps.payroll_state_id payrol_sta_id " &
                                    " , ps.state_code       state_code " &
                                    " , ps.state_name       state_name " &
                                " FROM " &
                                    " state_counties sc " &
                                    " JOIN payroll_states ps ON (ps.payroll_state_id = sc.payroll_state_id) " &
                                     WhereCondition &
                        " ) q WHERE 1=1 " & l_filterExpression &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Counties = New Counties
                l_Counties.state_id = dr("state_id").ToString
                l_Counties.county = dr("county").ToString
                l_Counties.payrol_sta_id = dr("payrol_sta_id").ToString
                l_Counties.state_code = dr("state_code").ToString
                l_Counties.state_name = dr("state_name").ToString
                l_Counties.RowCount = dr("rows_count").ToString
                l_Counties.ErrMsg = "SUCCESS"
                counties.Add(l_Counties)
            Next
        Catch ex As Exception
            l_Counties = New Counties
            l_Counties.ErrMsg = ex.Message.ToString.Replace("""", "'")
            counties.Add(l_Counties)
        Finally
            ds.Clear()
            ds.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return counties
    End Function
    Public Class Counties
        Private _state_id As String
        Private _county As String
        Private _payrol_sta_id As String
        Private _state_code As String
        Private _state_name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property state_id() As String
            Get
                Return Me._state_id
            End Get
            Set(ByVal value As String)
                If Me.state_id <> value Then
                    Me._state_id = value
                End If
            End Set
        End Property
        Public Property county() As String
            Get
                Return Me._county
            End Get
            Set(ByVal value As String)
                If Me.county <> value Then
                    Me._county = value
                End If
            End Set
        End Property
        Public Property payrol_sta_id() As String
            Get
                Return Me._payrol_sta_id
            End Get
            Set(ByVal value As String)
                If Me.payrol_sta_id <> value Then
                    Me._payrol_sta_id = value
                End If
            End Set
        End Property
        Public Property state_code() As String
            Get
                Return Me._state_code
            End Get
            Set(ByVal value As String)
                If Me.state_code <> value Then
                    Me._state_code = value
                End If
            End Set
        End Property
        Public Property state_name() As String
            Get
                Return Me._state_name
            End Get
            Set(ByVal value As String)
                If Me.state_name <> value Then
                    Me._state_name = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCountyCitiesRecords(ByVal CountId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CountyCities)
        Dim countycities As New System.Collections.Generic.List(Of CountyCities)
        Dim l_Cities As New CountyCities
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim filterExpressionVal As String
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCondition As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Cities = New CountyCities
            l_Cities.ErrMsg = "Session Expired"
            countycities.Add(l_Cities)
            Return countycities
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If CountId <> "" Then
            whereCondition = " WHERE cc.sta_coun_id = " & CountId
        End If

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "sta_city_id,city", sortExpressions)

        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            " FROM ( " &
                                " SELECT " &
                                    " cc.coun_city_id     sta_city_id " &
                                    " , sc.city           city " &
                                    " , ps.state_code     sta_city_code " &
                                    " , ps.state_name     sta_city_name" &
                                " FROM " &
                                    " county_cities cc " &
                                     " JOIN state_cities sc ON ( cc.sta_city_id = sc.sta_city_id ) " &
                                     " JOIN payroll_states ps ON ( ps.payroll_state_id = sc.payroll_state_id ) " & whereCondition &
                        " ) q WHERE 1=1 " & l_filterExpression &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Cities = New CountyCities
                l_Cities.sta_city_id = dr("sta_city_id").ToString
                l_Cities.city = dr("city").ToString
                l_Cities.sta_city_code = dr("sta_city_code").ToString
                l_Cities.sta_city_name = dr("sta_city_name").ToString
                l_Cities.RowCount = dr("rows_count").ToString
                l_Cities.ErrMsg = "SUCCESS"
                countycities.Add(l_Cities)
            Next
        Catch ex As Exception
            l_Cities = New CountyCities
            l_Cities.ErrMsg = ex.Message.ToString.Replace("""", "'")
            countycities.Add(l_Cities)
        Finally
            ds.Clear()
            ds.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return countycities
    End Function
    Public Class CountyCities
        Private _sta_city_id As String
        Private _city As String
        Private _sta_city_code As String
        Private _sta_city_name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property sta_city_id() As String
            Get
                Return Me._sta_city_id
            End Get
            Set(ByVal value As String)
                If Me.sta_city_id <> value Then
                    Me._sta_city_id = value
                End If
            End Set
        End Property
        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me.city <> value Then
                    Me._city = value
                End If
            End Set
        End Property
        Public Property sta_city_code() As String
            Get
                Return Me._sta_city_code
            End Get
            Set(ByVal value As String)
                If Me.sta_city_code <> value Then
                    Me._sta_city_code = value
                End If
            End Set
        End Property
        Public Property sta_city_name() As String
            Get
                Return Me._sta_city_name
            End Get
            Set(ByVal value As String)
                If Me.sta_city_name <> value Then
                    Me._sta_city_name = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCitiesRecords(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal stateId As String) As System.Collections.Generic.IList(Of Cities)
        Dim cities As New System.Collections.Generic.List(Of Cities)
        Dim l_Cities As New Cities
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim filterExpressionVal As String
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCondition As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Cities = New Cities
            l_Cities.ErrMsg = "Session Expired"
            cities.Add(l_Cities)
            Return cities
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If stateId <> "" Then
            whereCondition = " WHERE ps.payroll_state_id = " & stateId
        End If

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "sta_city_id,city", sortExpressions)

        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            "FROM ( " &
                                " SELECT " &
                                    " sc.sta_city_id            sta_city_id " &
                                    " , sc.city                 city " &
                                    " , ps.payroll_state_id    payrol_sta_id " &
                                    " , ps.state_code          sta_city_code " &
                                    " , ps.state_name          sta_city_name " &
                                " FROM " &
                                    " state_cities sc " &
                                    " JOIN payroll_states ps ON (ps.payroll_state_id = sc.payroll_state_id) " &
                                     whereCondition &
                        " ) q WHERE 1=1 " & l_filterExpression &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Cities = New Cities
                l_Cities.sta_city_id = dr("sta_city_id").ToString
                l_Cities.city = dr("city").ToString
                l_Cities.payrol_sta_id = dr("payrol_sta_id").ToString
                l_Cities.sta_city_code = dr("sta_city_code").ToString
                l_Cities.sta_city_name = dr("sta_city_name").ToString
                l_Cities.RowCount = dr("rows_count").ToString
                l_Cities.ErrMsg = "SUCCESS"
                cities.Add(l_Cities)
            Next
        Catch ex As Exception
            l_Cities = New Cities
            l_Cities.ErrMsg = ex.Message.ToString.Replace("""", "'")
            cities.Add(l_Cities)
        Finally
            ds.Clear()
            ds.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return cities
    End Function
    Public Class Cities
        Private _sta_city_id As String
        Private _city As String
        Private _payrol_sta_id As String
        Private _sta_city_code As String
        Private _sta_city_name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property sta_city_id() As String
            Get
                Return Me._sta_city_id
            End Get
            Set(ByVal value As String)
                If Me.sta_city_id <> value Then
                    Me._sta_city_id = value
                End If
            End Set
        End Property
        Public Property payrol_sta_id() As String
            Get
                Return Me._payrol_sta_id
            End Get
            Set(ByVal value As String)
                If Me.payrol_sta_id <> value Then
                    Me._payrol_sta_id = value
                End If
            End Set
        End Property
        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me.city <> value Then
                    Me._city = value
                End If
            End Set
        End Property
        Public Property sta_city_code() As String
            Get
                Return Me._sta_city_code
            End Get
            Set(ByVal value As String)
                If Me.sta_city_code <> value Then
                    Me._sta_city_code = value
                End If
            End Set
        End Property
        Public Property sta_city_name() As String
            Get
                Return Me._sta_city_name
            End Get
            Set(ByVal value As String)
                If Me.sta_city_name <> value Then
                    Me._sta_city_name = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCityCountiesRecords(ByVal CityId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CityCounties)
        Dim citycounties As New System.Collections.Generic.List(Of CityCounties)
        Dim l_Counties As New CityCounties
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim filterExpressionVal As String
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim WhereCondition As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Counties = New CityCounties
            l_Counties.ErrMsg = "Session Expired"
            citycounties.Add(l_Counties)
            Return citycounties
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "state_id,county", sortExpressions)

        If CityId <> "" Then
            WhereCondition = " WHERE cc.sta_city_id = " & CityId
        End If

        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            "FROM ( " &
                                " SELECT " &
                                    " cc.coun_city_id     state_id " &
                                    " , sc.County         county " &
                                    " , ps.state_code     state_code " &
                                    " , ps.state_name     state_name " &
                                " FROM " &
                                    " county_cities cc" &
                                    " JOIN state_counties sc  On ( cc.sta_coun_id = sc.sta_coun_id ) " &
                                    " JOIN payroll_states ps ON (ps.payroll_state_id = sc.payroll_state_id) " & WhereCondition &
                        " ) q WHERE 1=1 " & l_filterExpression &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Counties = New CityCounties
                l_Counties.state_id = dr("state_id").ToString
                l_Counties.county = dr("county").ToString
                l_Counties.state_code = dr("state_code").ToString
                l_Counties.state_name = dr("state_name").ToString
                l_Counties.RowCount = dr("rows_count").ToString
                l_Counties.ErrMsg = "SUCCESS"
                citycounties.Add(l_Counties)
            Next
        Catch ex As Exception
            l_Counties = New CityCounties
            l_Counties.ErrMsg = ex.Message.ToString.Replace("""", "'")
            citycounties.Add(l_Counties)
        Finally
            ds.Clear()
            ds.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return citycounties
    End Function
    Public Class CityCounties
        Private _state_id As String
        Private _county As String
        Private _payrol_sta_id As String
        Private _state_code As String
        Private _state_name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property state_id() As String
            Get
                Return Me._state_id
            End Get
            Set(ByVal value As String)
                If Me.state_id <> value Then
                    Me._state_id = value
                End If
            End Set
        End Property
        Public Property county() As String
            Get
                Return Me._county
            End Get
            Set(ByVal value As String)
                If Me.county <> value Then
                    Me._county = value
                End If
            End Set
        End Property
        Public Property state_code() As String
            Get
                Return Me._state_code
            End Get
            Set(ByVal value As String)
                If Me.state_code <> value Then
                    Me._state_code = value
                End If
            End Set
        End Property
        Public Property state_name() As String
            Get
                Return Me._state_name
            End Get
            Set(ByVal value As String)
                If Me.state_name <> value Then
                    Me._state_name = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageCounties(ByVal mode As String, ByVal county As String, ByVal payroll_state_id As String, ByVal countyid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim count_id, ErrMsg As New OracleParameter
        Dim query As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = " DECLARE " &
                              " l_err_point        NUMBER := 0 ; " &
                         " BEGIN " &
                         " IF  :P_MODE =  'INSERT'  THEN " &
                             " l_err_point := 1 ; " &
                                " INSERT  INTO " &
                                    " state_counties( " &
                                        " county " &
                                        " , payroll_state_id " &
                                        " ) " &
                                " VALUES " &
                                    " ( " &
                                        " :P_COUNTY " &
                                        " , :P_PAYROLL_STATE_ID " &
                                    " ) " &
                                " RETURNING  " &
                                    " sta_coun_id " &
                                " INTO " &
                                    " :P_STA_COUN_ID ; " &
                            " ELSIF :P_MODE =  'UPDATE'  THEN " &
                                             " l_err_point := 2 ;  " &
                                  " UPDATE	 " &
                                    " state_counties " &
                                " SET " &
                                    " county = 	:P_COUNTY " &
                                   " WHERE sta_coun_id =  :P_STA_COUN_ID  ; " &
                            " ELSIF :P_MODE =  'DELETE'  THEN " &
                                             " l_err_point := 3 ; " &
                                " DELETE FROM  state_counties WHERE sta_coun_id =  :P_STA_COUN_ID  ;  " &
                            " END IF ;  " &
                            " :P_MESSAGE :=  'SUCCESS' ;  " &
                        " EXCEPTION  " &
                            " WHEN OTHERS THEN  " &
                                " :P_MESSAGE :=  'ERROR ' || l_err_point || ' IN STATE_COUNTIES - ' || SQLERRM ;  " &
                                " ROLLBACK ;  " &
                        " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            count_id = New OracleParameter("P_STA_COUN_ID", OracleType.Number, 10)
            count_id.Direction = ParameterDirection.InputOutput
            cmd.Parameters.Add("P_PAYROLL_STATE_ID", OracleType.Number, 10).Value = IIf(payroll_state_id <> "", payroll_state_id, DBNull.Value)
            cmd.Parameters.Add("P_COUNTY", OracleType.VarChar, 40).Value = county
            count_id.Value = IIf(countyid <> "", countyid, DBNull.Value)
            cmd.Parameters.Add(count_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + count_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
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
    Public Shared Function ManageCities(ByVal mode As String, ByVal city As String, ByVal payrol_state_id As String, ByVal cityid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim city_id, ErrMsg As New OracleParameter
        Dim query As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = " DECLARE " &
                          " l_err_point        NUMBER := 0 ; " &
                     " BEGIN " &
                     " IF  :P_MODE =  'INSERT'  THEN " &
                         " l_err_point := 1 ; " &
                            " INSERT  INTO " &
                                " state_cities( " &
                                    " city " &
                                    " , payroll_state_id " &
                                    " ) " &
                            " VALUES " &
                                " ( " &
                                    " :P_CITY " &
                                    " , :P_PAYROLL_STATE_ID " &
                                " ) " &
                            " RETURNING  " &
                                " sta_city_id " &
                            " INTO " &
                                " :P_STA_CITY_ID ; " &
                        " ELSIF :P_MODE =  'UPDATE'  THEN " &
                                         " l_err_point := 2 ;  " &
                              " UPDATE	 " &
                                " state_cities " &
                            " SET " &
                                " city = 	:P_CITY " &
                               " WHERE sta_city_id =  :P_STA_CITY_ID  ; " &
                        " ELSIF :P_MODE =  'DELETE'  THEN " &
                                         " l_err_point := 3 ; " &
                            " DELETE FROM  state_cities WHERE sta_city_id =  :P_STA_CITY_ID  ;  " &
                        " END IF ;  " &
                        " :P_MESSAGE :=  'SUCCESS' ;  " &
                    " EXCEPTION  " &
                        " WHEN OTHERS THEN  " &
                            " :P_MESSAGE :=  'ERROR ' || l_err_point || ' IN STATE_CITIES - ' || SQLERRM ;  " &
                            " ROLLBACK ;  " &
                    " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            city_id = New OracleParameter("P_STA_CITY_ID", OracleType.Number, 10)
            city_id.Direction = ParameterDirection.InputOutput
            cmd.Parameters.Add("P_PAYROLL_STATE_ID", OracleType.Number, 10).Value = IIf(payrol_state_id <> "", payrol_state_id, DBNull.Value)
            cmd.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = city
            city_id.Value = IIf(cityid <> "", cityid, DBNull.Value)
            cmd.Parameters.Add(city_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + city_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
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
    Public Shared Function ManageCityCounties(ByVal mode As String, ByVal councityid As String, ByVal stacounid As String, ByVal stacityid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim coun_city_id, ErrMsg As New OracleParameter
        Dim query As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = " DECLARE " &
                          " l_err_point        NUMBER := 0 ; " &
                     " BEGIN " &
                     " IF  :P_MODE =  'INSERT'  THEN " &
                         " l_err_point := 1 ; " &
                            " INSERT  INTO " &
                                " county_cities( " &
                                    " sta_coun_id " &
                                    " , sta_city_id " &
                                    " ) " &
                            " VALUES " &
                                " ( " &
                                    " :P_STA_COUN_ID " &
                                    " , :P_STA_CITY_ID " &
                                " ) " &
                            " RETURNING  " &
                                " coun_city_id " &
                            " INTO " &
                                " :P_COUN_CITY_ID ; " &
                        " ELSIF :P_MODE =  'UPDATE'  THEN " &
                                         " l_err_point := 2 ;  " &
                              " UPDATE	 " &
                                " county_cities " &
                            " SET " &
                                " sta_coun_id = 	:P_STA_COUN_ID " &
                                " , sta_city_id = 	:P_STA_CITY_ID " &
                               " WHERE coun_city_id =  :P_COUN_CITY_ID  ; " &
                        " ELSIF :P_MODE =  'DELETE'  THEN " &
                                         " l_err_point := 3 ; " &
                            " DELETE FROM  county_cities WHERE coun_city_id =  :P_COUN_CITY_ID  ;  " &
                        " END IF ;  " &
                        " :P_MESSAGE :=  'SUCCESS' ;  " &
                    " EXCEPTION  " &
                        " WHEN OTHERS THEN  " &
                            " :P_MESSAGE :=  'ERROR ' || l_err_point || ' IN STATE_CITIES - ' || SQLERRM ;  " &
                            " ROLLBACK ;  " &
                    " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            coun_city_id = New OracleParameter("P_COUN_CITY_ID", OracleType.Number, 10)
            coun_city_id.Direction = ParameterDirection.InputOutput
            cmd.Parameters.Add("P_STA_COUN_ID", OracleType.Number, 10).Value = IIf(stacounid = "", DBNull.Value, stacounid)
            cmd.Parameters.Add("P_STA_CITY_ID", OracleType.Number, 10).Value = IIf(stacityid = "", DBNull.Value, stacityid)
            coun_city_id.Value = IIf(councityid <> "", councityid, DBNull.Value)
            cmd.Parameters.Add(coun_city_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + coun_city_id.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
End Class
