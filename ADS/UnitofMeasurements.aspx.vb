'============================================================================
'' Purpose: To View Unit of Measurements
''===========================================================================
''Created By :
''
''      Who                            When                          What
''-----------------                 -----------                     ---------------------------------------
'' Yohapriyadharshni S               06-Aug-2019                    Initial
''
'' Sruthi G                             27-Mar-2020                 Cloud Migration
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class ADS_UnitofMeasurements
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
    Public Shared Function GetUnitOfMeasurementRecords(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of UnitOfMeasurements)
        Dim Unit_of_Measurement As New System.Collections.Generic.List(Of UnitOfMeasurements)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim filterExpressionVal As String
        Dim l_Unit_of_Measurement As New UnitOfMeasurements
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Unit_of_Measurement = New UnitOfMeasurements
            l_Unit_of_Measurement.ErrMsg = "Session Expired"
            Unit_of_Measurement.Add(l_Unit_of_Measurement)
            Return Unit_of_Measurement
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

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "uom_type,uom_code", sortExpressions)

        Try
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                       " FROM ( " &
                                                " SELECT " &
                                                    " uom.uom_id " &
                                                    "  ,uom.uom_type" &
                                                    " , uom.uom_code " &
                                                    " , uom.uom_description	" &
                                                    " , uom.result_uom_id " &
                                                    " , (SELECT uom_code FROM unit_of_measurements WHERE uom_id = uom.result_uom_id) result_uom_code " &
                                                    " , (SELECT uom_description FROM unit_of_measurements WHERE uom_id = uom.result_uom_id) result_uom_desc " &
                                                " FROM " &
                                                    "  unit_of_measurements uom " &
                                                 " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Unit_of_Measurement = New UnitOfMeasurements
                l_Unit_of_Measurement.uom_id = dr("UOM_ID").ToString
                l_Unit_of_Measurement.uom_type = dr("UOM_TYPE").ToString
                l_Unit_of_Measurement.uom_code = dr("UOM_CODE").ToString
                l_Unit_of_Measurement.uom_description = dr("UOM_DESCRIPTION").ToString
                l_Unit_of_Measurement.result_uom_id = dr("RESULT_UOM_ID").ToString
                l_Unit_of_Measurement.result_uom_code = dr("RESULT_UOM_CODE").ToString
                l_Unit_of_Measurement.result_uom_desc = dr("RESULT_UOM_DESC").ToString
                l_Unit_of_Measurement.RowCount = dr("rows_count").ToString
                l_Unit_of_Measurement.ErrMsg = "SUCCESS"
                Unit_of_Measurement.Add(l_Unit_of_Measurement)
            Next
        Catch ex As Exception
            l_Unit_of_Measurement = New UnitOfMeasurements
            l_Unit_of_Measurement.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Unit_of_Measurement.Add(l_Unit_of_Measurement)
        End Try
        Return Unit_of_Measurement
    End Function
    Public Class UnitOfMeasurements
        Private _uom_id As String
        Private _uom_type As String
        Private _uom_code As String
        Private _uom_description As String
        Private _result_uom_id As String
        Private _result_uom_code As String
        Private _result_uom_desc As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property uom_id() As String
            Get
                Return Me._uom_id
            End Get
            Set(ByVal value As String)
                If Me.uom_id <> value Then
                    Me._uom_id = value
                End If
            End Set
        End Property
        Public Property uom_type() As String
            Get
                Return Me._uom_type
            End Get
            Set(ByVal value As String)
                If Me.uom_type <> value Then
                    Me._uom_type = value
                End If
            End Set
        End Property
        Public Property uom_code() As String
            Get
                Return Me._uom_code
            End Get
            Set(ByVal value As String)
                If Me.uom_code <> value Then
                    Me._uom_code = value
                End If
            End Set
        End Property
        Public Property uom_description() As String
            Get
                Return Me._uom_description
            End Get
            Set(ByVal value As String)
                If Me.uom_description <> value Then
                    Me._uom_description = value
                End If
            End Set
        End Property
        Public Property result_uom_id() As String
            Get
                Return Me._result_uom_id
            End Get
            Set(ByVal value As String)
                If Me.result_uom_id <> value Then
                    Me._result_uom_id = value
                End If
            End Set
        End Property
        Public Property result_uom_code() As String
            Get
                Return Me._result_uom_code
            End Get
            Set(ByVal value As String)
                If Me.result_uom_code <> value Then
                    Me._result_uom_code = value
                End If
            End Set
        End Property
        Public Property result_uom_desc() As String
            Get
                Return Me._result_uom_desc
            End Get
            Set(ByVal value As String)
                If Me.result_uom_desc <> value Then
                    Me._result_uom_desc = value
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
    Public Shared Function GetResultUOM(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData()
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim whereCond As String = ""
        Dim da As New OracleDataAdapter
        Dim ds As New DataTable
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context.ContainsValue("METRIC") Then
            whereCond = "AND uom.uom_type <> 'IMPERIAL'"
        ElseIf context.ContainsValue("IMPERIAL") Then
            whereCond = "AND uom.uom_type <> 'METRIC'"
        Else
            whereCond = "AND uom.uom_type = 'BOTH'"
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim query As String = " SELECT " &
                                        " uom.uom_id " &
                                        " ,uom.uom_code " &
                                        " ,uom.uom_description " &
                                  " FROM " &
                                        " unit_of_measurements uom " &
                                  " WHERE " &
                                        " result_uom_id Is Not NULL " & whereCond
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = dr("uom_id").ToString()
                itemData.Text = dr("uom_code").ToString()
                itemData.Attributes("uom_description") = dr("uom_description").ToString()
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Next
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageUnitOfMeasurements(ByVal mode As String, ByVal type As String, ByVal code As String, ByVal desc As String, ByVal result_uom_id As String, ByVal uomid As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim uom_id, errmsg As New OracleParameter
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            Dim query As String = " BEGIN " &
                                        " INSERT INTO " &
                                            " unit_of_measurements ( " &
                                                " uom_type " &
                                                " ,uom_code " &
                                                " ,uom_description " &
                                                " ,result_uom_id " &
                                                " ) " &
                                        " VALUES ( " &
                                                " :P_UOM_TYPE " &
                                                " ,:P_UOM_CODE " &
                                                " ,:P_UOM_DESC " &
                                                " ,:P_RESULT_UOM_ID " &
                                                " ); " &
                                  " :P_MESSAGE := 'SUCCESS'; " &
                                  " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'ERROR - IN MNG_SETUP_UOMS' || SQLERRM; " &
                                            " ROLLBACK; " &
                                  " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_UOM_TYPE", OracleType.VarChar, 15).Value = type
            cmd.Parameters.Add("P_UOM_CODE", OracleType.VarChar, 30).Value = code.ToUpper
            cmd.Parameters.Add("P_UOM_DESC", OracleType.VarChar, 60).Value = desc
            If result_uom_id <> "" Then
                cmd.Parameters.Add("P_RESULT_UOM_ID", OracleType.VarChar, 15).Value = result_uom_id
            Else
                cmd.Parameters.Add("P_RESULT_UOM_ID", OracleType.VarChar, 15).Value = DBNull.Value
            End If
            errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errmsg)
            cmd.ExecuteNonQuery()
            errmsg.Value = errmsg.Value.ToString().Trim()
            If errmsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS"
            Else
                result = "ERROR" + errmsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + ex.Message.ToString.Replace("""", "'")
        End Try
        Return result
    End Function
End Class
