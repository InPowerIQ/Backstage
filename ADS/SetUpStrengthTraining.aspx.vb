''==================================================================
'' Purpose : To Setup Strength Training.
''
''  Who                          When                What
'' --------                     -------             ---------
'' Vijaya Vaishnavi.J.M         10-May-2017          Initial
'' ,Jones
''
'' Jone Selas N                 16-May-2018         Added rnum in GetStrTraining web method, cleared the filter for rcbTrackFlag,
''                                                                  added multicolumn sorting and changed the Grid Created in rgStrTraining.
''
'' Jone Selas N                 05-Mar-2019        Added Tolerance Level(rgToleranceLevel) and Tolerance Code grids(rgToleranceCode).

'' Muthukaalai G                16-Jul-2019        Changes for Sport Based Workout
''
'' Sruthi G                     27-MAr-2020         cloud migration
''========================================================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class ADS_SetUpStrengthTraining
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim l_OracleConnstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_OracleConnstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        rbStrTrainCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbCancelToleranceCode.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetStrTraining(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of StrTraining)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim l_filterExpression As String = ""
        Dim daStrTraining As New OracleDataAdapter
        Dim dsStrTraining As New DataSet
        Dim l_StrTraining As New StrTraining
        Dim query As String = String.Empty
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer
        Dim StrTrainingList As New System.Collections.Generic.List(Of StrTraining)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_StrTraining = New StrTraining
            l_StrTraining.ErrMsg = "Session Expired"
            StrTrainingList.Add(l_StrTraining)
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            con.Open()

            sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " str_tra_code, str_tra_id ", sortExpression)

            For Each expression As GridFilterExpression In filterExpressionlist
                filterExp = wsBackStage.GetFilterExpression(expression)
                If filterExp <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
                End If
            Next


            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                                " q.* " &
                                                " , Count(*) OVER() StrTrainingCount" &
                                                " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                                    " SELECT " &
                                                            " str_tra_id " &
                                                            " , str_tra_code " &
                                                            " , description " &
                                                            " , trackable_flag " &
                                                    " FROM " &
                                                        " STRENGTH_TRAININGS " &
                                                    " ORDER BY str_tra_code " &
                                                " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            daStrTraining.SelectCommand = cmd
            daStrTraining.Fill(dsStrTraining)

            For Each dr As DataRow In dsStrTraining.Tables(0).Rows
                l_StrTraining = New StrTraining
                l_StrTraining.str_tra_id = dr("str_tra_id").ToString
                l_StrTraining.str_tra_code = dr("str_tra_code").ToString
                l_StrTraining.description = dr("description").ToString
                l_StrTraining.trackable_flag = dr("trackable_flag").ToString
                l_StrTraining.RowCount = dr("StrTrainingCount").ToString
                l_StrTraining.ErrMsg = "SUCCESS"
                StrTrainingList.Add(l_StrTraining)
            Next
        Catch ex As Exception
            l_StrTraining = New StrTraining
            l_StrTraining.ErrMsg = ex.Message.Replace("""", "'")
            StrTrainingList.Add(l_StrTraining)
        Finally
            dsStrTraining.Clear()
            daStrTraining.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return StrTrainingList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function StrTrainingSave(ByVal Mode As String, ByVal Code As String, ByVal Description As String, ByVal Trackflag As String, ByVal StrTraId As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_StrTraining As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            query = " BEGIN " &
                            " IF :P_MODE = 'INSERT' THEN " &
                                    " INSERT INTO STRENGTH_TRAININGS " &
                                            " ( " &
                                                 " STR_TRA_CODE " &
                                                 " , DESCRIPTION " &
                                                 " , TRACKABLE_FLAG " &
                                            " ) " &
                                    " VALUES ( " &
                                                "   :P_STR_TRA_CODE " &
                                                " , :P_DESCRIPTION " &
                                                " , :P_TRACKABLE_FLAG " &
                                            " ) " &
                                            " RETURNING STR_TRA_ID INTO :P_STR_TRA_ID ; " &
                            " ELSIF :P_MODE = 'UPDATE' THEN " &
                                    " UPDATE STRENGTH_TRAININGS " &
                                        " SET " &
                                            "  DESCRIPTION     =:P_DESCRIPTION " &
                                            " , TRACKABLE_FLAG  =:P_TRACKABLE_FLAG" &
                                    " WHERE  " &
                                        " STR_TRA_ID =:P_STR_TRA_ID ; " &
                            " ELSIF :P_MODE = 'DELETE' THEN " &
                                    " DELETE FROM STRENGTH_TRAININGS WHERE" &
                                        " STR_TRA_ID =:P_STR_TRA_ID ; " &
                            " END IF;  " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                        " :P_MESSAGE := 'PROBLEM IN PROCEDURE - ' || SQLERRM ; " &
                    " ROLLBACK ; " &
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_StrTraining = New OracleParameter("P_STR_TRA_ID", OracleType.Number, 10)
            l_StrTraining.Direction = ParameterDirection.InputOutput
            If StrTraId = "" Then
                l_StrTraining.Value = DBNull.Value
            Else
                l_StrTraining.Value = StrTraId
            End If

            cmd.Parameters.Add(l_StrTraining)
            cmd.Parameters.Add("P_STR_TRA_CODE", OracleType.VarChar, 20).Value = IIf(Code <> "", Code, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(Description <> "", Description, DBNull.Value)
            cmd.Parameters.Add("P_TRACKABLE_FLAG", OracleType.VarChar, 1).Value = IIf(Trackflag <> "", Trackflag, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_StrTraining.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetStrengthToleranceLevel(ByVal sortExpression As String) As IList(Of ToleranceLevel)
        Dim ToleranceLevelList As New List(Of ToleranceLevel)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim daTolerancelevel As New OracleDataAdapter
        Dim dsToleranceLevel As New DataSet
        Dim l_ToleranceLevel As New ToleranceLevel

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ToleranceLevel = New ToleranceLevel
            l_ToleranceLevel.ErrMsg = "Session Expired"
            ToleranceLevelList.Add(l_ToleranceLevel)
        End If

        Try
            con.Open()

            sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "str_tol_lev_id", sortExpression)

            query = " SELECT " &
                                 " q.* " &
                                 " , Count(*) OVER() TolreanceLevelCount" &
                         " FROM ( " &
                                        " SELECT " &
                                                " str_tol_lev_id " &
                                                " , tolerance_level " &
                                         " FROM " &
                                                " strength_tolerance_levels " &
                                         " WHERE " &
                                                " display_flag = 'Y' " &
                          " ) q WHERE 1=1 "

            cmd = New OracleCommand(query, con)
            daTolerancelevel.SelectCommand = cmd
            daTolerancelevel.Fill(dsToleranceLevel)

            For Each dr As DataRow In dsToleranceLevel.Tables(0).Rows
                l_ToleranceLevel = New ToleranceLevel
                l_ToleranceLevel.str_tol_lev_id = dr("str_tol_lev_id").ToString
                l_ToleranceLevel.tolerance_level = dr("tolerance_level").ToString
                l_ToleranceLevel.ToleranceLevelCount = dr("TolreanceLevelCount").ToString
                l_ToleranceLevel.ErrMsg = "SUCCESS"
                ToleranceLevelList.Add(l_ToleranceLevel)
            Next
        Catch ex As Exception
            l_ToleranceLevel = New ToleranceLevel
            l_ToleranceLevel.ErrMsg = ex.Message.Replace("""", "'")
            ToleranceLevelList.Add(l_ToleranceLevel)
        Finally
            dsToleranceLevel.Clear()
            daTolerancelevel.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ToleranceLevelList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetToleranceCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemdata As RadComboBoxItemData
        Dim query As String
        Dim l_squat_where As String = ""
        Dim result As New List(Of RadComboBoxItemData)(context.NumberOfItems)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        If context("str_tra_code") = "BBSQ" Then
            l_squat_where = " AND stt.squat_type = '" & context("squat_type") & "' "
        End If

        query = " SELECT " &
                        " stc.str_tol_cod_id " &
                        " , stc.code " &
                    " FROM " &
                        " strength_tolerance_codes stc" &
                    " WHERE " &
                        " stc.str_tol_cod_id NOT IN ( " &
                                                                    " SELECT " &
                                                                            " stt.str_tol_cod_id " &
                                                                    " FROM " &
                                                                            " strength_train_tolerances stt " &
                                                                    " WHERE " &
                                                                            " stt.str_tra_id = " & context("str_tra_id") &
                                                                            " AND stt.str_tol_lev_id = " & context("str_tol_lev_id") &
                                                                            l_squat_where &
                                                                " ) " &
                    " ORDER BY " &
                        " stc.str_tol_cod_id "
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daTolCode As New OracleDataAdapter(cmd)
        Dim dtTolCode As New DataTable()
        Try
            con.Open()
            daTolCode.Fill(dtTolCode)

            For Each dtRow As DataRow In dtTolCode.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Value = dtRow("str_tol_cod_id").ToString()
                itemdata.Text = dtRow("code").ToString()
                result.Add(itemdata)
            Next
            combodata.Items = result.ToArray()

        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            combodata.Items = result.ToArray()
        Finally
            dtTolCode.Dispose()
            daTolCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetStrengthToleranceCode(ByVal str_tra_id As String, ByVal str_tol_lev_id As String, ByVal sortExpression As String) As IList(Of ToleranceCode)
        Dim ToleranceCodeList As New List(Of ToleranceCode)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As OracleCommand
        Dim query As String = String.Empty
        Dim daTolerancCode As New OracleDataAdapter
        Dim dsToleranceCode As New DataSet
        Dim l_ToleranceCode As New ToleranceCode

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ToleranceCode = New ToleranceCode
            l_ToleranceCode.ErrMsg = "Session Expired"
            ToleranceCodeList.Add(l_ToleranceCode)
        End If

        Try
            con.Open()

            sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "squat_type, code, str_tol_cod_id", sortExpression)

            query = " SELECT " &
                                 " q.* " &
                                 " , Count(*) OVER() ToleranceCodeCount" &
                                 " , ROW_NUMBER() OVER ( " & sortExpression & " )  " &
                        " FROM ( " &
                                        " SELECT " &
                                                " stt.str_tra_tol_id        str_tra_tol_id " &
                                                " , stc.str_tol_cod_id        str_tol_cod_id " &
                                                " , stc.code                    code " &
                                                " , stt.tolerance_value     tolerance_value " &
                                                " , stt.squat_type           squat_type " &
                                         " FROM " &
                                                " strength_tolerance_codes  stc " &
                                                " JOIN strength_train_tolerances    stt ON ( stt.str_tol_cod_id = stc.str_tol_cod_id ) " &
                                         " WHERE " &
                                                " stt.str_tra_id =" & str_tra_id &
                                                " AND stt.str_tol_lev_id =" & str_tol_lev_id &
                                         " ORDER BY " &
                                                "  stt.squat_type " &
                                                 " , stc.code " &
                                                " , stt.tolerance_value " &
                          " ) q WHERE 1=1 "
            cmd = New OracleCommand(query, con)
            daTolerancCode.SelectCommand = cmd
            daTolerancCode.Fill(dsToleranceCode)

            For Each dr As DataRow In dsToleranceCode.Tables(0).Rows
                l_ToleranceCode = New ToleranceCode
                l_ToleranceCode.str_tra_tol_id = dr("str_tra_tol_id").ToString
                l_ToleranceCode.str_tol_cod_id = dr("str_tol_cod_id").ToString
                l_ToleranceCode.code = dr("code").ToString
                l_ToleranceCode.tolerance_value = dr("tolerance_value").ToString

                If dr("squat_type").ToString() = "NORMAL" Then
                    l_ToleranceCode.squat_type = "Normal"
                ElseIf dr("squat_type").ToString() = "TOO_CLOSE" Then
                    l_ToleranceCode.squat_type = "Too Close"
                Else
                    l_ToleranceCode.squat_type = dr("squat_type").ToString()
                End If

                l_ToleranceCode.ToleranceCodeCount = dr("ToleranceCodeCount").ToString
                l_ToleranceCode.ErrMsg = "SUCCESS"
                ToleranceCodeList.Add(l_ToleranceCode)
            Next

        Catch ex As Exception
            l_ToleranceCode = New ToleranceCode
            l_ToleranceCode.ErrMsg = ex.Message.Replace("""", "'")
            ToleranceCodeList.Add(l_ToleranceCode)
        Finally
            daTolerancCode.Dispose()
            dsToleranceCode.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return ToleranceCodeList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function SaveToleranceCodes(ByVal ToleranceCodeMode As String, ByVal str_tra_id As String, ByVal str_tol_lev_id As String, ByVal str_tra_tol_id As String,
                                              ByVal str_tol_cod_id As String, ByVal ToleranceValue As String, ByVal SquatType As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg, StrTraTolID As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            cmd = New OracleCommand("str_tra_pkg.mng_str_tra_tol", con)
            cmd.CommandType = CommandType.StoredProcedure

            StrTraTolID = New OracleParameter("P_STR_TRA_TOL_ID", OracleType.Number, 10)
            StrTraTolID.Direction = ParameterDirection.InputOutput
            If ToleranceCodeMode = "INSERT" Then
                StrTraTolID.Value = DBNull.Value
            Else
                StrTraTolID.Value = str_tra_tol_id
            End If
            cmd.Parameters.Add(StrTraTolID)

            cmd.Parameters.Add("P_TOLERANCE_VALUE", OracleType.Number, 10).Value = IIf(ToleranceValue = "", DBNull.Value, ToleranceValue)
            cmd.Parameters.Add("P_STR_TRA_ID", OracleType.Number, 10).Value = IIf(str_tra_id = "", DBNull.Value, str_tra_id)
            cmd.Parameters.Add("P_STR_TOL_COD_ID", OracleType.Number, 10).Value = IIf(str_tol_cod_id = "", DBNull.Value, str_tol_cod_id)
            cmd.Parameters.Add("P_STR_TOL_LEV_ID", OracleType.Number, 10).Value = IIf(str_tol_lev_id = "", DBNull.Value, str_tol_lev_id)
            cmd.Parameters.Add("P_SQUAT_TYPE", OracleType.VarChar, 20).Value = IIf(SquatType = "", DBNull.Value, SquatType)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = ToleranceCodeMode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Public Class StrTraining
        Private _str_tra_id As String
        Private _str_tra_code As String
        Private _description As String
        Private _trackable_flag As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property str_tra_id() As String
            Get
                Return Me._str_tra_id
            End Get
            Set(ByVal value As String)
                If Me._str_tra_id <> value Then
                    Me._str_tra_id = value
                End If
            End Set
        End Property

        Public Property str_tra_code() As String
            Get
                Return Me._str_tra_code
            End Get
            Set(ByVal value As String)
                If Me._str_tra_code <> value Then
                    Me._str_tra_code = value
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

        Public Property trackable_flag() As String
            Get
                Return Me._trackable_flag
            End Get
            Set(ByVal value As String)
                If Me._trackable_flag <> value Then
                    Me._trackable_flag = value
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

    Public Class ToleranceLevel
        Private _str_tol_lev_id As String
        Private _tolerance_level As String
        Private _ToleranceLevelCount As String
        Private _ErrMsg As String

        Public Property str_tol_lev_id() As String
            Get
                Return Me._str_tol_lev_id
            End Get
            Set(ByVal value As String)
                If Me._str_tol_lev_id <> value Then
                    Me._str_tol_lev_id = value
                End If
            End Set
        End Property
        Public Property tolerance_level() As String
            Get
                Return Me._tolerance_level
            End Get
            Set(ByVal value As String)
                If Me._tolerance_level <> value Then
                    Me._tolerance_level = value
                End If
            End Set
        End Property
        Public Property ToleranceLevelCount() As String
            Get
                Return Me._ToleranceLevelCount
            End Get
            Set(ByVal value As String)
                If Me._ToleranceLevelCount <> value Then
                    Me._ToleranceLevelCount = value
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

    Public Class ToleranceCode
        Private _str_tra_tol_id As String
        Private _str_tol_cod_id As String
        Private _code As String
        Private _tolerance_value As String
        Private _squat_type As String
        Private _ToleranceCodeCount As String
        Private _ErrMsg As String
        Public Property str_tra_tol_id() As String
            Get
                Return Me._str_tra_tol_id
            End Get
            Set(ByVal value As String)
                If Me._str_tra_tol_id <> value Then
                    Me._str_tra_tol_id = value
                End If
            End Set
        End Property
        Public Property str_tol_cod_id() As String
            Get
                Return Me._str_tol_cod_id
            End Get
            Set(ByVal value As String)
                If Me._str_tol_cod_id <> value Then
                    Me._str_tol_cod_id = value
                End If
            End Set
        End Property
        Public Property code() As String
            Get
                Return Me._code
            End Get
            Set(ByVal value As String)
                If Me._code <> value Then
                    Me._code = value
                End If
            End Set
        End Property
        Public Property tolerance_value() As String
            Get
                Return Me._tolerance_value
            End Get
            Set(ByVal value As String)
                If Me._tolerance_value <> value Then
                    Me._tolerance_value = value
                End If
            End Set
        End Property

        Public Property squat_type() As String
            Get
                Return Me._squat_type
            End Get
            Set(ByVal value As String)
                If Me._squat_type <> value Then
                    Me._squat_type = value
                End If
            End Set
        End Property
        Public Property ToleranceCodeCount() As String
            Get
                Return Me._ToleranceCodeCount
            End Get
            Set(ByVal value As String)
                If Me._ToleranceCodeCount <> value Then
                    Me._ToleranceCodeCount = value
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    'Added by Muthukaalai G on 16-Jul-2019 - For Sport basis Workout'
    Protected Sub rgStrTraining_ItemDataBound(sender As Object, e As GridItemEventArgs) Handles rgStrTraining.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgSport As ImageButton = TryCast(dataitem.FindControl("imgSportIcon"), ImageButton)
            If e.Item.ItemIndex >= 0 Then
                imgSport.OnClientClick = String.Format("return imgSportIcon_OnClientClick(this, {0});", e.Item.ItemIndex)
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSports(ByVal TrainingID As String) As System.Collections.Generic.IList(Of Sports)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSports As New OracleDataAdapter
        Dim dsSports As New DataSet
        Dim SportsList As New System.Collections.Generic.List(Of Sports)
        Dim l_Sports As New Sports
        Dim ErrMsg As New OracleParameter

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_Sports = New Sports
            l_Sports.ErrMsg = "Session Expired"
            SportsList.Add(l_Sports)
            Return SportsList
        End If

        Try
            con.Open()

            Dim query As String = " SELECT " &
                                    " sport_id " &
                                    " , description	    sport_desc " &
                                    " , NVL2((SELECT sts.sport_id FROM str_train_sports sts WHERE sts.sport_id =  ss.sport_id AND sts.str_tra_id = " & TrainingID & "), 'True', 'False') selSport " &
                    " FROM " &
                                    " student_sports	ss  " &
                    " ORDER BY " &
                                    " selSport DESC, ss.description "

            cmd = New OracleCommand(query, con)
            daSports.SelectCommand = cmd
            daSports.Fill(dsSports)

            For Each drSport As DataRow In dsSports.Tables(0).Rows
                l_Sports = New Sports
                l_Sports.sport_id = drSport("sport_id").ToString
                l_Sports.sport_desc = drSport("sport_desc").ToString
                l_Sports.selSport = drSport("selSport").ToString
                l_Sports.ErrMsg = "SUCCESS"
                SportsList.Add(l_Sports)
            Next

        Catch ex As Exception
            l_Sports = New Sports
            l_Sports.ErrMsg = ex.Message.Replace("""", "'")
            SportsList.Add(l_Sports)

        Finally
            dsSports.Dispose()
            daSports.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SportsList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSportsList(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim query As String = " SELECT " &
                                    " sport_id " &
                                    " , description	    sport_desc " &
                    " FROM " &
                                    " student_sports	 " &
                    " ORDER BY " &
                                    " description "

        Dim cmd As New OracleCommand(query, con)
        Dim daSportList As New OracleDataAdapter(cmd)
        Dim dtSportList As New DataTable

        Try
            con.Open()
            daSportList.Fill(dtSportList)
            For Each dtRow As DataRow In dtSportList.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("sport_desc").ToString()
                itemData.Value = dtRow("sport_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            daSportList.Dispose()
            dtSportList.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ModifySports(ByVal StrTrainID As String, ByVal l_SportList As String) As String
        Dim ErrMsg As OracleParameter
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim Result As String = ""

        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            Cmd = New OracleCommand("str_tra_pkg.mng_str_tra_sports", Con)
            Cmd.CommandType = CommandType.StoredProcedure
            Cmd.Parameters.Add("P_CONTEXT", OracleType.VarChar).Value = "SPORT"
            Cmd.Parameters.Add("P_STR_TRA_ID", OracleType.Clob).Value = StrTrainID
            Cmd.Parameters.Add("P_SPORT_ID", OracleType.Clob).Value = IIf(l_SportList = "", DBNull.Value, l_SportList)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)

            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS"
            Else
                Result = ErrMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            Result = ex.Message.ToString
        Finally
            Cmd.Dispose()
            Con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSportTraining(ByVal SportID As Int64, ByVal pageIndex As String, ByVal pageSize As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of SportTraining)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSportTraining As New OracleDataAdapter
        Dim dsSportTraining As New DataSet
        Dim SportTrainingList As New System.Collections.Generic.List(Of SportTraining)
        Dim l_SportTraining As New SportTraining
        Dim ErrMsg As New OracleParameter
        Dim filterExpressionval As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_SportTraining = New SportTraining
            l_SportTraining.ErrMsg = "Session Expired"
            SportTrainingList.Add(l_SportTraining)
            Return SportTrainingList
        End If

        For Each expression As GridFilterExpression In filterExpression
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionval = wsBackStage.GetFilterExpression(expression)
            If filterExpressionval <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionval.ToUpper
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " code ", sortExpression)

        Try
            con.Open()
            Dim query As String = " SELECT * FROM ( " &
                                            " SELECT " &
                                                        " q.* " &
                                                        " , count(*) OVER()				RowCount " &
                                                        " , ROW_NUMBER() OVER (" & l_sortExpression & ")	rnum " &
                                            " FROM " &
                                                            " ( SELECT " &
                                                                            " st.str_tra_id " &
                                                                            " , st.str_tra_code     code " &
                                                                            " , st.description      training_description " &
                                                                            " , st.trackable_flag " &
                                                                            " , sts.sport_id " &
                                                                " FROM " &
                                                                            " strength_trainings 	st " &
                                                                            " JOIN str_train_sports	sts ON (sts.str_tra_id = st.str_tra_id) " &
                                                                " WHERE " &
                                                                            " sts.sport_id = " & SportID &
                                    " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            daSportTraining.SelectCommand = cmd
            daSportTraining.Fill(dsSportTraining)

            For Each drSportTraining As DataRow In dsSportTraining.Tables(0).Rows
                l_SportTraining = New SportTraining
                l_SportTraining.sport_id = drSportTraining("sport_id").ToString
                l_SportTraining.str_tra_id = drSportTraining("str_tra_id").ToString
                l_SportTraining.code = drSportTraining("code").ToString
                l_SportTraining.training_description = drSportTraining("training_description").ToString
                l_SportTraining.trackable_flag = drSportTraining("trackable_flag").ToString
                l_SportTraining.RowCount = drSportTraining("RowCount").ToString
                l_SportTraining.ErrMsg = "SUCCESS"
                SportTrainingList.Add(l_SportTraining)
            Next

        Catch ex As Exception
            l_SportTraining = New SportTraining
            l_SportTraining.ErrMsg = ex.Message.Replace("""", "'")
            SportTrainingList.Add(l_SportTraining)
        Finally
            dsSportTraining.Clear()
            daSportTraining.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SportTrainingList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTrainingForSport(ByVal sportId As String, ByVal sort_order As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of TrainingForSport)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTrainingForSport As New OracleDataAdapter
        Dim dsTrainingForSport As New DataSet
        Dim TrainingList As New System.Collections.Generic.List(Of TrainingForSport)
        Dim l_Training As New TrainingForSport

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Training = New TrainingForSport
            l_Training.ErrMsg = "Session Expired"
            TrainingList.Add(l_Training)
            Return TrainingList
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " sort_order, code ", sortExpression)

        Try
            con.Open()

            Dim query As String = " SELECT * FROM ( " &
                                        " SELECT " &
                                                    " q.* " &
                                                    " , MAX(ROWNUM) OVER( PARTITION BY 1 )				RowCount " &
                                                    " , ROW_NUMBER() OVER (" & sortExpression & ")	    rnum " &
                                        " FROM " &
                                                        " ( SELECT " &
                                                                        " st.str_tra_id " &
                                                                        " , st.str_tra_code         code " &
                                                                        " , st.description          description " &
                                                                        " , st.trackable_flag " &
                                                                        " , sts.sport_id " &
                                                                        " , NVL2(sts.str_tra_sport_id, 1, 2)              sort_order " &
                                                            " FROM " &
                                                                        " strength_trainings 	st " &
                                                                        " LEFT JOIN str_train_sports	sts ON (sts.str_tra_id = st.str_tra_id AND sts.sport_id = " & sportId & ") " &
                                " ) q " &
                      " ) "

            cmd = New OracleCommand(query, con)
            daTrainingForSport.SelectCommand = cmd
            daTrainingForSport.Fill(dsTrainingForSport)

            For Each drSportTraining As DataRow In dsTrainingForSport.Tables(0).Rows
                l_Training = New TrainingForSport
                l_Training.sport_id = drSportTraining("sport_id").ToString
                l_Training.str_tra_id = drSportTraining("str_tra_id").ToString
                l_Training.code = drSportTraining("code").ToString
                l_Training.description = drSportTraining("description").ToString
                l_Training.trackable_flag = drSportTraining("trackable_flag").ToString
                l_Training.sort_order = drSportTraining("sort_order").ToString
                l_Training.RowCount = drSportTraining("RowCount").ToString
                l_Training.ErrMsg = "SUCCESS"
                TrainingList.Add(l_Training)
            Next

        Catch ex As Exception
            l_Training = New TrainingForSport
            l_Training.ErrMsg = ex.Message.Replace("""", "'")
            TrainingList.Add(l_Training)
        Finally
            dsTrainingForSport.Clear()
            daTrainingForSport.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TrainingList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ModifyTrainings(ByVal l_TrainingList As String, ByVal SportID As String) As String
        Dim ErrMsg As OracleParameter
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim Result As String = ""

        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            Cmd = New OracleCommand("str_tra_pkg.mng_str_tra_sports", Con)
            Cmd.CommandType = CommandType.StoredProcedure
            Cmd.Parameters.Add("P_CONTEXT", OracleType.VarChar).Value = "TRAINING"
            Cmd.Parameters.Add("P_STR_TRA_ID", OracleType.Clob).Value = IIf(l_TrainingList = "", DBNull.Value, l_TrainingList)
            Cmd.Parameters.Add("P_SPORT_ID", OracleType.Clob).Value = SportID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)

            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS"
            Else
                Result = ErrMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            Result = ex.Message.ToString
        Finally
            Cmd.Dispose()
            Con.Close()
        End Try
        Return Result
    End Function

    Public Class Sports
        Private _sport_id As Int64
        Private _sport_desc As String
        Private _selSport As String
        Private _ErrMsg As String

        Public Property sport_id As Int64
            Get
                Return _sport_id
            End Get
            Set(ByVal value As Int64)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property

        Public Property sport_desc As String
            Get
                Return _sport_desc
            End Get
            Set(ByVal value As String)
                If Me._sport_desc <> value Then
                    Me._sport_desc = value
                End If
            End Set
        End Property
        Public Property selSport As String
            Get
                Return _selSport
            End Get
            Set(ByVal value As String)
                If Me._selSport <> value Then
                    Me._selSport = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class SportTraining
        Private _sport_id As Int64
        Private _str_tra_id As Int64
        Private _code As String
        Private _training_description As String
        Private _trackable_flag As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property sport_id As Int64
            Get
                Return _sport_id
            End Get
            Set(ByVal value As Int64)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property

        Public Property str_tra_id As Int64
            Get
                Return _str_tra_id
            End Get
            Set(ByVal value As Int64)
                If Me._str_tra_id <> value Then
                    Me._str_tra_id = value
                End If
            End Set
        End Property

        Public Property code As String
            Get
                Return _code
            End Get
            Set(ByVal value As String)
                If Me._code <> value Then
                    Me._code = value
                End If
            End Set
        End Property
        Public Property training_description As String
            Get
                Return _training_description
            End Get
            Set(ByVal value As String)
                If Me._training_description <> value Then
                    Me._training_description = value
                End If
            End Set
        End Property
        Public Property trackable_flag As String
            Get
                Return _trackable_flag
            End Get
            Set(ByVal value As String)
                If Me._trackable_flag <> value Then
                    Me._trackable_flag = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    Public Class TrainingForSport
        Private _sport_id As String
        Private _str_tra_id As Int64
        Private _code As String
        Private _description As String
        Private _trackable_flag As String
        Private _sort_order As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property sport_id As String
            Get
                Return _sport_id
            End Get
            Set(ByVal value As String)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property

        Public Property str_tra_id As Int64
            Get
                Return _str_tra_id
            End Get
            Set(ByVal value As Int64)
                If Me._str_tra_id <> value Then
                    Me._str_tra_id = value
                End If
            End Set
        End Property

        Public Property code As String
            Get
                Return _code
            End Get
            Set(ByVal value As String)
                If Me._code <> value Then
                    Me._code = value
                End If
            End Set
        End Property
        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property sort_order As String
            Get
                Return _sort_order
            End Get
            Set(ByVal value As String)
                If Me._sort_order <> value Then
                    Me._sort_order = value
                End If
            End Set
        End Property
        Public Property trackable_flag As String
            Get
                Return _trackable_flag
            End Get
            Set(ByVal value As String)
                If Me._trackable_flag <> value Then
                    Me._trackable_flag = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

End Class


