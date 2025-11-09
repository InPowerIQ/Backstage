
''    Who             When           What
''-------------      -----------     -------     
''    Rubina A       22-Jul-2020     Initial

Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class ADS_SetupPositionCategory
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
    Public Shared Function SportsCombo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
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
            matchStr = " AND description LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        End If

        query = " SELECT " &
                            " sport_id " &
                            " , description " &
                " FROM " &
                            " student_sports " &
                " WHERE " &
                            " 1=1 " & matchStr &
                " ORDER BY " &
                            " description "
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("sport_id").ToString()
                itemData.Text = dtRow("description").ToString()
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function PositionCodeCombobox(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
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
            matchStr = " AND description LIKE '" + context("matchStr").ToString.ToUpper & "%'"
        End If

        query = " SELECT " &
                            " sp.sport_pos_id " &
                            " , sp.sport_pos_code " &
                            " , sp.description " &
                " FROM " &
                            " sports_positions sp " &
                " WHERE " &
                            " sp.sport_id = " & context("sport_id").ToString &
                            " AND NOT EXISTS " &
                            " ( " &
                            " SELECT 1 FROM position_categories  pc WHERE pc.pos_cat_id = sp.pos_cat_id " &
                            " ) " & matchStr &
                " ORDER BY " &
                            " sp.sport_pos_code "
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("sport_pos_code").ToString()
                itemData.Value = dtRow("sport_pos_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPositionCategoryRecords(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal sport_id As String) As System.Collections.Generic.IList(Of PositionCategory)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_PositionCategory As PositionCategory
        Dim PositionCategoryList As New System.Collections.Generic.List(Of PositionCategory)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PositionCategory = New PositionCategory
            l_PositionCategory.ErrMsg = "Session Expired"
            PositionCategoryList.Add(l_PositionCategory)
            Return PositionCategoryList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " category_description ", sortExpressions)
        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            "FROM ( " &
                                " SELECT " &
                                    " pc.pos_cat_id             pos_cat_id " &
                                    " , pc.description          category_description " &
                                    " , pc.sport_id             sport_id " &
                                    " , ss.description          sport_description " &
                                " FROM " &
                                    " position_categories pc " &
                                    " JOIN student_sports ss ON (pc.sport_id = ss.sport_id) " &
                                " WHERE " &
                                    " pc.sport_id = " & sport_id &
                        " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_PositionCategory = New PositionCategory
                l_PositionCategory.pos_cat_id = dr("pos_cat_id").ToString
                l_PositionCategory.category_description = dr("category_description").ToString
                l_PositionCategory.sport_id = dr("sport_id").ToString
                l_PositionCategory.sport_description = dr("sport_description").ToString
                l_PositionCategory.RowCount = dr("rows_count").ToString
                l_PositionCategory.ErrMsg = "SUCCESS"
                PositionCategoryList.Add(l_PositionCategory)
            Next

        Catch ex As Exception
            l_PositionCategory = New PositionCategory
            l_PositionCategory.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PositionCategoryList.Add(l_PositionCategory)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PositionCategoryList
    End Function
    Public Class PositionCategory
        Private _pos_cat_id As String
        Private _category_description As String
        Private _sport_id As String
        Private _sport_description As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property pos_cat_id() As String
            Get
                Return Me._pos_cat_id
            End Get
            Set(ByVal value As String)
                If Me._pos_cat_id <> value Then
                    Me._pos_cat_id = value
                End If
            End Set
        End Property
        Public Property category_description() As String
            Get
                Return Me._category_description
            End Get
            Set(ByVal value As String)
                If Me._category_description <> value Then
                    Me._category_description = value
                End If
            End Set
        End Property
        Public Property sport_id() As String
            Get
                Return Me._sport_id
            End Get
            Set(ByVal value As String)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property
        Public Property sport_description() As String
            Get
                Return Me._sport_description
            End Get
            Set(ByVal value As String)
                If Me._sport_description <> value Then
                    Me._sport_description = value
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPositionRecords(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal pos_cat_id As String, ByVal sport_id As String) As System.Collections.Generic.IList(Of Position)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim l_Position As Position
        Dim PositionList As New System.Collections.Generic.List(Of Position)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCondition As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Position = New Position
            l_Position.ErrMsg = "Session Expired"
            PositionList.Add(l_Position)
            Return PositionList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " description ", sortExpressions)
        Try
            query = "SELECT * FROM ( " &
                            " SELECT " &
                                " q.* " &
                                " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            "FROM ( " &
                                " SELECT " &
                                    " sp.description            description " &
                                    " , sp.sport_pos_code       sport_pos_code" &
                                    " , sp.sport_pos_id         sport_pos_id" &
                                " FROM " &
                                    " sports_positions sp " &
                                " WHERE sp.pos_cat_id = " & pos_cat_id & " AND sp.sport_id = " & sport_id &
                        " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Position = New Position
                l_Position.description = dr("description").ToString
                l_Position.sport_pos_code = dr("sport_pos_code").ToString
                l_Position.sport_pos_id = dr("sport_pos_id").ToString
                l_Position.RowCount = dr("rows_count").ToString
                l_Position.ErrMsg = "SUCCESS"
                PositionList.Add(l_Position)
            Next

        Catch ex As Exception
            l_Position = New Position
            l_Position.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PositionList.Add(l_Position)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PositionList
    End Function
    Public Class Position
        Private _description As String
        Private _sport_pos_code As String
        Private _sport_pos_id As String
        Private _RowCount As String
        Private _ErrMsg As String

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

        Public Property sport_pos_code() As String
            Get
                Return Me._sport_pos_code
            End Get
            Set(ByVal value As String)
                If Me._sport_pos_code <> value Then
                    Me._sport_pos_code = value
                End If
            End Set
        End Property
        Public Property sport_pos_id() As String
            Get
                Return Me._sport_pos_id
            End Get
            Set(ByVal value As String)
                If Me._sport_pos_id <> value Then
                    Me._sport_pos_id = value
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManagePositionCategory(ByVal mode As String, ByVal sport_id As String, ByVal posCatDesc As String, ByVal posCatID As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim pos_cat_id, ErrMsg As New OracleParameter
        Dim query As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            query = " DECLARE " &
                        " l_err_point        NUMBER := 0 ; " &
                    " BEGIN " &
                        " IF  :P_MODE =  'INSERT'  THEN " &
                            " l_err_point := 1 ; " &
                            " INSERT  INTO " &
                                " position_categories( " &
                                    " description " &
                                    " , sport_id " &
                                    " ) " &
                                " VALUES " &
                                    " ( " &
                                    " :P_DESCRIPTION " &
                                    " , :P_SPORT_ID " &
                                    " ) " &
                                " RETURNING  " &
                                    " pos_cat_id " &
                                " INTO " &
                                    " :P_POS_CAT_ID ; " &
                        " ELSIF :P_MODE =  'UPDATE'  THEN " &
                              " l_err_point := 2 ;  " &
                              " UPDATE	 " &
                                    " position_categories " &
                              " SET " &
                                    " description = 	:P_DESCRIPTION " &
                              " WHERE sport_id =  :P_SPORT_ID AND pos_cat_id = :P_POS_CAT_ID; " &
                        " ELSIF :P_MODE =  'DELETE'  THEN " &
                              " l_err_point := 3 ; " &
                              " DELETE FROM  position_categories WHERE sport_id = :P_SPORT_ID AND pos_cat_id = :P_POS_CAT_ID ;  " &
                        " END IF ;  " &
                        " :P_MESSAGE :=  'SUCCESS' ;  " &
                        " EXCEPTION  " &
                        " WHEN OTHERS THEN  " &
                        " :P_MESSAGE :=  'ERROR ' || l_err_point || ' IN POSITION_CATEGORIES - ' || SQLERRM ;  " &
                        " ROLLBACK ;  " &
                 " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            pos_cat_id = New OracleParameter("P_POS_CAT_ID", OracleType.Number, 10)
            pos_cat_id.Direction = ParameterDirection.InputOutput
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = posCatDesc
            cmd.Parameters.Add("P_SPORT_ID", OracleType.Number, 10).Value = sport_id
            pos_cat_id.Value = IIf(posCatID <> "", posCatID, DBNull.Value)
            cmd.Parameters.Add(pos_cat_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + pos_cat_id.Value.ToString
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
    Public Shared Function ManagePosition(ByVal mode As String, ByVal sportID As String, ByVal posCatID As String, ByVal sportPosID As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim ErrMsg As New OracleParameter
        Dim query As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try

            query = " DECLARE " &
                        " l_err_point        NUMBER := 0 ; " &
                    " BEGIN " &
                            " IF :P_MODE =  'INSERT'  THEN " &
                                " l_err_point := 1 ;  " &
                                " UPDATE " &
                                    " sports_positions " &
                                " SET " &
                                    " pos_cat_id = :P_POS_CAT_ID " &
                                " WHERE sport_id = :P_SPORT_ID AND sport_pos_id = :P_SPORT_POS_ID; " &
                            " ELSIF :P_MODE =  'DELETE'  THEN " &
                                " l_err_point := 2 ; " &
                                " UPDATE	 " &
                                    " sports_positions " &
                                " SET " &
                                    " pos_cat_id = NULL " &
                                " WHERE sport_id = :P_SPORT_ID AND pos_cat_id = :P_POS_CAT_ID AND sport_pos_id = :P_SPORT_POS_ID; " &
                            " END IF ;  " &
                        " :P_MESSAGE :=  'SUCCESS' ;  " &
                        " EXCEPTION  " &
                        " WHEN OTHERS THEN  " &
                        " :P_MESSAGE :=  'ERROR ' || l_err_point || ' IN SPORTS_POSITIONS - ' || SQLERRM ;  " &
                        " ROLLBACK ;  " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_SPORT_POS_ID", OracleType.Number, 10).Value = sportPosID
            cmd.Parameters.Add("P_POS_CAT_ID", OracleType.Number, 10).Value = posCatID
            cmd.Parameters.Add("P_SPORT_ID", OracleType.Number, 10).Value = sportID
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + sportPosID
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
