'' ============================================================================================
''
'' Purpose : To Setup Web Action Configuration.
''
'' Who                  When                 What
'' --------             ---------            ---------------------------------------------------
'' Nandini R,           16-Mar-2023          Initial
'' Nivetha P
''
'' Nivetha P            15-May-2024          Made MaxLength changes in rtbAction, rtbPackageName, rtbProcedureName and rtbTimedOut.
'' ==============================================================================================
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Web.UI.HtmlControls.HtmlGenericControl
Partial Class Admin_WebActionConfiguration
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetApplicationName(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ApplicationConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_appConfig As ApplicationConfig
        Dim applicationConfigList As New System.Collections.Generic.List(Of ApplicationConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_appConfig = New ApplicationConfig
            l_appConfig.ErrMsg = "Session Expired"
            applicationConfigList.Add(l_appConfig)
            Return applicationConfigList
        End If

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " app_id ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    " FROM (                                                            " &
                    "       SELECT                                                      " &
                    "             app_id                                                " &
                    "             , application_name                                    " &
                    "             , type                                                " &
                    "       FROM                                                        " &
                    "             application_names                                     " &
                    "       ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_appConfig = New ApplicationConfig
                l_appConfig.app_id = dr("app_id").ToString
                l_appConfig.application_name = dr("application_name").ToString
                l_appConfig.type = dr("type").ToString
                l_appConfig.RowCount = dr("rows_count").ToString
                l_appConfig.ErrMsg = "SUCCESS"
                applicationConfigList.Add(l_appConfig)
            Next
        Catch ex As Exception
            l_appConfig = New ApplicationConfig
            l_appConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return applicationConfigList
    End Function
    Public Class ApplicationConfig
        Private _app_id As String
        Private _application_name As String
        Private _type As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property app_id() As String
            Get
                Return Me._app_id
            End Get
            Set(ByVal value As String)
                If Me._app_id <> value Then
                    Me._app_id = value
                End If
            End Set
        End Property
        Public Property application_name() As String
            Get
                Return Me._application_name
            End Get
            Set(ByVal value As String)
                If Me._application_name <> value Then
                    Me._application_name = value
                End If
            End Set
        End Property
        Public Property type() As String
            Get
                Return Me._type
            End Get
            Set(ByVal value As String)
                If Me._type <> value Then
                    Me._type = value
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
    Public Shared Function InsertUpdDelApplication(ByVal rtbApplicationName As String, ByVal rcbAppType As String, ByVal appID As String, ByVal mode As String) As String

        Dim errMsg, app_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("API_CONFIG_PKG.MNG_APP_NAME", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_APPLICATION_NAME", OracleType.VarChar, 60).Value = IIf(rtbApplicationName <> "", rtbApplicationName, DBNull.Value)
            cmd.Parameters.Add("P_TYPE", OracleType.VarChar, 3).Value = IIf(rcbAppType <> "", rcbAppType, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            app_id = New OracleParameter("P_APP_ID", OracleType.Number, 10)
            app_id.Direction = ParameterDirection.InputOutput
            app_id.Value = IIf(appID <> "", appID, DBNull.Value)
            cmd.Parameters.Add(app_id)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            If errMsg.Value.ToString.Trim = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = errMsg.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetControllerName(ByVal appID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ControllerConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_controllerConfig As ControllerConfig
        Dim controllerConfigList As New System.Collections.Generic.List(Of ControllerConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_controllerConfig = New ControllerConfig
            l_controllerConfig.ErrMsg = "Session Expired"
            controllerConfigList.Add(l_controllerConfig)
            Return controllerConfigList
        End If

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " controller_name ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    " FROM (                                                            " &
                    "       SELECT                                                      " &
                    "             cn.cont_id                                            " &
                    "             , cn.app_id                                           " &
                    "             , cn.controller_name                                  " &
                    "             , cn.comments                                         " &
                    "       FROM                                                        " &
                    "             controller_names           cn                                         " &
                    "       WHERE                                                                       " &
                    "           cn.app_id = :P_APP_ID                                                   " &
                    "       ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_APP_ID", OracleType.Number, 10).Value = IIf(appID <> "", appID, DBNull.Value)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_controllerConfig = New ControllerConfig
                l_controllerConfig.cont_id = dr("cont_id").ToString
                l_controllerConfig.app_id = dr("app_id").ToString
                l_controllerConfig.controller_name = dr("controller_name").ToString
                l_controllerConfig.comments = dr("comments").ToString
                l_controllerConfig.RowCount = dr("rows_count").ToString
                l_controllerConfig.ErrMsg = "SUCCESS"
                controllerConfigList.Add(l_controllerConfig)
            Next
        Catch ex As Exception
            l_controllerConfig = New ControllerConfig
            l_controllerConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return controllerConfigList
    End Function
    Public Class ControllerConfig
        Private _cont_id As String
        Private _app_id As String
        Private _controller_name As String
        Private _comments As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property cont_id() As String
            Get
                Return Me._cont_id
            End Get
            Set(ByVal value As String)
                If Me._cont_id <> value Then
                    Me._cont_id = value
                End If
            End Set
        End Property
        Public Property app_id() As String
            Get
                Return Me._app_id
            End Get
            Set(ByVal value As String)
                If Me._app_id <> value Then
                    Me._app_id = value
                End If
            End Set
        End Property
        Public Property controller_name() As String
            Get
                Return Me._controller_name
            End Get
            Set(ByVal value As String)
                If Me._controller_name <> value Then
                    Me._controller_name = value
                End If
            End Set
        End Property
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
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
    Public Shared Function InsertUpdDelController(ByVal applID As String, ByVal rtbControllerName As String, ByVal rtbContComments As String, ByVal cntrlID As String, ByVal mode As String) As String

        Dim errMsg, cont_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("API_CONFIG_PKG.MNG_CONT_NAME", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CONTROLLER_NAME", OracleType.VarChar, 60).Value = IIf(rtbControllerName <> "", rtbControllerName, DBNull.Value)
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 4000).Value = IIf(rtbContComments <> "", rtbContComments, DBNull.Value)
            cmd.Parameters.Add("P_APP_ID", OracleType.Number, 10).Value = IIf(applID <> "", applID, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cont_id = New OracleParameter("P_CONT_ID", OracleType.Number, 10)
            cont_id.Direction = ParameterDirection.InputOutput
            cont_id.Value = IIf(cntrlID <> "", cntrlID, DBNull.Value)
            cmd.Parameters.Add(cont_id)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            If errMsg.Value.ToString.Trim = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = errMsg.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetControllerUsagesName(ByVal contID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ControllerUsgConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_controllerUsgConfig As ControllerUsgConfig
        Dim controllerUsgConfigList As New System.Collections.Generic.List(Of ControllerUsgConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_controllerUsgConfig = New ControllerUsgConfig
            l_controllerUsgConfig.ErrMsg = "Session Expired"
            controllerUsgConfigList.Add(l_controllerUsgConfig)
            Return controllerUsgConfigList
        End If

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " controller_name ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    " FROM (                                                            " &
                    "       SELECT                                                      " &
                    "           cn.controller_name                                      " &
                    "           ,cu.cont_usg_id                                         " &
                    "           , cu.role_specified_flag                                   " &
                    "           , cu.widget_description                                    " &
                    "           , cn.cont_id                                    " &
                    "       FROM                                                        " &
                    "	        controller_usages	    cu                              " &
                    "           JOIN controller_names	cn	ON ( cu.called_cont_id = cn.cont_id )    " &
                    "       WHERE                                                       " &
                    "           cu.calling_cont_id = :P_CALLING_CONT_ID                 " &
                    "           ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_CALLING_CONT_ID", OracleType.Number, 10).Value = IIf(contID <> "", contID, DBNull.Value)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_controllerUsgConfig = New ControllerUsgConfig
                l_controllerUsgConfig.controller_name = dr("controller_name").ToString
                l_controllerUsgConfig.cont_usg_id = dr("cont_usg_id").ToString
                l_controllerUsgConfig.role_specified_flag = dr("role_specified_flag").ToString
                l_controllerUsgConfig.widget_description = dr("widget_description").ToString
                l_controllerUsgConfig.cont_id = dr("cont_id").ToString
                l_controllerUsgConfig.RowCount = dr("rows_count").ToString
                l_controllerUsgConfig.ErrMsg = "SUCCESS"
                controllerUsgConfigList.Add(l_controllerUsgConfig)
            Next
        Catch ex As Exception
            l_controllerUsgConfig = New ControllerUsgConfig
            l_controllerUsgConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return controllerUsgConfigList
    End Function
    Public Class ControllerUsgConfig
        Private _cont_usg_id As String
        Private _controller_name As String
        Private _role_specified_flag As String
        Private _widget_description As String
        Private _cont_id As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property cont_usg_id() As String
            Get
                Return Me._cont_usg_id
            End Get
            Set(ByVal value As String)
                If Me._cont_usg_id <> value Then
                    Me._cont_usg_id = value
                End If
            End Set
        End Property
        Public Property controller_name() As String
            Get
                Return Me._controller_name
            End Get
            Set(ByVal value As String)
                If Me._controller_name <> value Then
                    Me._controller_name = value
                End If
            End Set
        End Property
        Public Property role_specified_flag() As String
            Get
                Return Me._role_specified_flag
            End Get
            Set(ByVal value As String)
                If Me._role_specified_flag <> value Then
                    Me._role_specified_flag = value
                End If
            End Set
        End Property
        Public Property widget_description() As String
            Get
                Return Me._widget_description
            End Get
            Set(ByVal value As String)
                If Me._widget_description <> value Then
                    Me._widget_description = value
                End If
            End Set
        End Property
        Public Property cont_id() As String
            Get
                Return Me._cont_id
            End Get
            Set(ByVal value As String)
                If Me._cont_id <> value Then
                    Me._cont_id = value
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
    Public Shared Function InsertUpdDelControllerUsage(ByVal contUsgID As String, ByVal callingContID As String, ByVal calledContId As String, ByVal cbCntUsageRoleSpecific As String, ByVal rtbCntUsageWidgetDesc As String, ByVal mode As String) As String

        Dim errMsg, con_usg_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("API_CONFIG_PKG.MNG_CONT_USAGES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CALLING_CONT_ID", OracleType.Number, 10).Value = IIf(callingContID <> "", callingContID, DBNull.Value)
            cmd.Parameters.Add("P_CALLED_CONT_ID", OracleType.Number, 10).Value = IIf(calledContId <> "", calledContId, DBNull.Value)
            cmd.Parameters.Add("P_ROLE_SPECIFIED_FLAG", OracleType.VarChar, 1).Value = IIf(cbCntUsageRoleSpecific <> "", cbCntUsageRoleSpecific, DBNull.Value)
            cmd.Parameters.Add("P_WIDGET_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(rtbCntUsageWidgetDesc <> "", rtbCntUsageWidgetDesc, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            con_usg_id = New OracleParameter("P_CONT_USG_ID", OracleType.Number, 10)
            con_usg_id.Direction = ParameterDirection.InputOutput
            con_usg_id.Value = IIf(contUsgID <> "", contUsgID, DBNull.Value)
            cmd.Parameters.Add(con_usg_id)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            If errMsg.Value.ToString.Trim = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = errMsg.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetControllerUsage(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String

        query = " SELECT                                    " &
                "       cn.controller_name                  " &
                "       , cn.cont_id		called_cont_id  " &
                " FROM                                      " &
                "	    controller_names	cn              " &
                " WHERE                                     " &
                "	    cn.app_id = " & context("ApptID") &
                "       AND cn.cont_id NOT IN (" & context("ContID") & ")   " &
                "       AND NOT EXISTS (SELECT 1 FROM controller_usages cu WHERE cu.calling_cont_id = (" & context("ContID") & ") AND cn.cont_id = cu.called_cont_id )                                                    " &
                " ORDER BY                                                  " &
                "       cn.controller_name                   "

        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daRole As New OracleDataAdapter(cmd)
        Dim dtRole As New DataTable()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)()
            con.Open()
            daRole.Fill(dtRole)
            For Each dtRow As DataRow In dtRole.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("controller_name").ToString()
                itemData.Value = dtRow("called_cont_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtRole.Dispose()
            daRole.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAction(ByVal controlID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ActionConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_actionConfig As ActionConfig
        Dim actionConfigList As New System.Collections.Generic.List(Of ActionConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_actionConfig = New ActionConfig
            l_actionConfig.ErrMsg = "Session Expired"
            actionConfigList.Add(l_actionConfig)
            Return actionConfigList
        End If

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " And " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " action_name ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    " FROM (                                                            " &
                    "       SELECT                                                      " &
                    "           an.act_id                                               " &
                    "           , an.cont_id                                            " &
                    "           , an.action_name                                        " &
                    "           , an.pkg_name                                           " &
                    "           , an.procedure_name                                     " &
                    "           , an.timed_out                                          " &
                    "           , an.comments                                           " &
                    "           , an.role_specified_flag                                " &
                    "           , an.widget_description                                 " &
                    "           , an.wid_item_id                                        " &
                    "           , wi.description        widget_item_description         " &
                    "       FROM                                                        " &
                    "           action_names                  an                        " &
                    "           LEFT JOIN widget_items        wi      ON  ( an.wid_item_id = wi.wid_item_id )       " &
                     "       WHERE                                                      " &
                    "           cont_id = :P_CONT_ID                                    " &
                    "       ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_CONT_ID", OracleType.Number, 10).Value = IIf(controlID = "", DBNull.Value, controlID)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_actionConfig = New ActionConfig
                l_actionConfig.act_id = dr("act_id").ToString
                l_actionConfig.cont_id = dr("cont_id").ToString
                l_actionConfig.action_name = dr("action_name").ToString
                l_actionConfig.pkg_name = dr("pkg_name").ToString
                l_actionConfig.procedure_name = dr("procedure_name").ToString
                l_actionConfig.timed_out = dr("timed_out").ToString
                l_actionConfig.role_specified_flag = dr("role_specified_flag").ToString
                'l_actionConfig.widget_description = dr("widget_description").ToString
                l_actionConfig.widget_item_description = dr("widget_item_description").ToString
                l_actionConfig.wid_item_id = dr("wid_item_id").ToString
                l_actionConfig.comments = dr("comments").ToString
                l_actionConfig.RowCount = dr("rows_count").ToString
                l_actionConfig.ErrMsg = "SUCCESS"
                actionConfigList.Add(l_actionConfig)
            Next
        Catch ex As Exception
            l_actionConfig = New ActionConfig
            l_actionConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return actionConfigList
    End Function
    Public Class ActionConfig
        Private _act_id As String
        Private _cont_id As String
        Private _action_name As String
        Private _pkg_name As String
        Private _procedure_name As String
        Private _timed_out As String
        Private _role_specified_flag As String
        'Private _widget_description As String
        Private _wid_item_id As String
        Private _widget_item_description As String
        Private _comments As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property act_id() As String
            Get
                Return Me._act_id
            End Get
            Set(ByVal value As String)
                If Me._act_id <> value Then
                    Me._act_id = value
                End If
            End Set
        End Property
        Public Property cont_id() As String
            Get
                Return Me._cont_id
            End Get
            Set(ByVal value As String)
                If Me._cont_id <> value Then
                    Me._cont_id = value
                End If
            End Set
        End Property
        Public Property action_name() As String
            Get
                Return Me._action_name
            End Get
            Set(ByVal value As String)
                If Me._action_name <> value Then
                    Me._action_name = value
                End If
            End Set
        End Property
        Public Property pkg_name() As String
            Get
                Return Me._pkg_name
            End Get
            Set(ByVal value As String)
                If Me._pkg_name <> value Then
                    Me._pkg_name = value
                End If
            End Set
        End Property
        Public Property procedure_name() As String
            Get
                Return Me._procedure_name
            End Get
            Set(ByVal value As String)
                If Me._procedure_name <> value Then
                    Me._procedure_name = value
                End If
            End Set
        End Property
        Public Property timed_out() As String
            Get
                Return Me._timed_out
            End Get
            Set(ByVal value As String)
                If Me._timed_out <> value Then
                    Me._timed_out = value
                End If
            End Set
        End Property
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property
        Public Property role_specified_flag() As String
            Get
                Return Me._role_specified_flag
            End Get
            Set(ByVal value As String)
                If Me._role_specified_flag <> value Then
                    Me._role_specified_flag = value
                End If
            End Set
        End Property
        'Public Property widget_description() As String
        '    Get
        '        Return Me._widget_description
        '    End Get
        '    Set(ByVal value As String)
        '        If Me._widget_description <> value Then
        '            Me._widget_description = value
        '        End If
        '    End Set
        'End Property
        Public Property widget_item_description() As String
            Get
                Return Me._widget_item_description
            End Get
            Set(ByVal value As String)
                If Me._widget_item_description <> value Then
                    Me._widget_item_description = value
                End If
            End Set
        End Property
        Public Property wid_item_id() As String
            Get
                Return Me._wid_item_id
            End Get
            Set(ByVal value As String)
                If Me._wid_item_id <> value Then
                    Me._wid_item_id = value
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
    Public Shared Function GetWidgetItem(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String

        query = " SELECT                                        " &
                "       wi.wid_item_id                          " &
                "       , wi.description                        " &
                " FROM                                          " &
                "	    widget_containers            wc         " &
                "	    JOIN widget_container_items  wci ON  ( wc.wid_con_id = wci.wid_con_id )     " &
                "	    JOIN widget_items            wi  ON  ( wci.wid_item_id = wi.wid_item_id )    " &
                " WHERE                                         " &
                "        wc.wid_con_code = 'PENDING_ACTIONS'    " &
                " ORDER BY                                      " &
                "        2                                      "

        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daRole As New OracleDataAdapter(cmd)
        Dim dtRole As New DataTable()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)()
            con.Open()
            daRole.Fill(dtRole)
            For Each dtRow As DataRow In dtRole.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("description").ToString()
                itemData.Value = dtRow("wid_item_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtRole.Dispose()
            daRole.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertUpdDelAction(ByVal controllerID As String, ByVal rtbAction As String, ByVal rtbPackageName As String, ByVal rtbProcedureName As String, ByVal rtbTimedOut As String, ByVal rcbWidgetID As String, ByVal rtbActionComments As String, ByVal cbRolesSpecifiedFlag As String, ByVal rtbWidgetDesc As String, ByVal actionId As String, ByVal mode As String) As String

        Dim errMsg, action_id As OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("API_CONFIG_PKG.MNG_ACTION_NAME", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CONT_ID", OracleType.Number, 10).Value = IIf(controllerID <> "", controllerID, DBNull.Value)
            cmd.Parameters.Add("P_ACTION_NAME", OracleType.VarChar, 60).Value = IIf(rtbAction <> "", rtbAction, DBNull.Value)
            cmd.Parameters.Add("P_PKG_NAME", OracleType.VarChar, 60).Value = IIf(rtbPackageName <> "", rtbPackageName, DBNull.Value)
            cmd.Parameters.Add("P_PROCEDURE_NAME", OracleType.VarChar, 60).Value = IIf(rtbProcedureName <> "", rtbProcedureName, DBNull.Value)
            cmd.Parameters.Add("P_TIMED_OUT", OracleType.VarChar, 10).Value = IIf(rtbTimedOut <> "", rtbTimedOut, DBNull.Value)
            cmd.Parameters.Add("P_WIDGET_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(rtbWidgetDesc <> "", rtbWidgetDesc, DBNull.Value)
            cmd.Parameters.Add("P_WID_ITEM_ID", OracleType.VarChar, 60).Value = IIf(rcbWidgetID <> "", rcbWidgetID, DBNull.Value)
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 4000).Value = IIf(rtbActionComments <> "", rtbActionComments, DBNull.Value)
            cmd.Parameters.Add("P_ROLE_SPECIFIED_FLAG", OracleType.VarChar, 1).Value = IIf(cbRolesSpecifiedFlag <> "", cbRolesSpecifiedFlag, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            action_id = New OracleParameter("P_ACT_ID", OracleType.Number, 10)
            action_id.Direction = ParameterDirection.InputOutput
            action_id.Value = IIf(actionId <> "", actionId, DBNull.Value)
            cmd.Parameters.Add(action_id)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            If errMsg.Value.ToString.Trim = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = errMsg.Value
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAPIDtls(ByVal rgActID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of APIConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_apiConfig As APIConfig
        Dim apiConfigList As New System.Collections.Generic.List(Of APIConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_apiConfig = New APIConfig
            l_apiConfig.ErrMsg = "Session Expired"
            apiConfigList.Add(l_apiConfig)
            Return apiConfigList
        End If
        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "application_name,controller_name,action_name ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    "       FROM (                                                      " &
                    "           SELECT                                                  " &
                    "               an.application_name            application_name     " &
                    "               , cn.controller_name           controller_name      " &
                    "               , acn.action_name              action_name          " &
                    "               , acn.act_id                                        " &
                    "               , q.api_usg_id                                      " &
                    "           FROM                                                    " &
                    "               (SELECT                                             " &
                    "                   au.api_act_id                                   " &
                    "                   ,au.api_usg_id                                  " &
                    "               FROM                                                " &
                    "                   api_usages			au	                        " &
                    "               WHERE                                               " &
                    "                   au.mvc_act_id = :P_MVC_ACT_ID                   " &
                    "               ) q                                                 " &
                    "               JOIN action_names       acn ON ( q.api_act_id = acn.act_id )                    " &
                    "               JOIN controller_names   cn  ON ( acn.cont_id = cn.cont_id )                     " &
                    "               JOIN application_names  an  ON ( cn.app_id = an.app_id AND an.type = 'API')     " &
                    "           ORDER BY                                                " &
                    "               an.application_name                                 " &
                    "               , cn.controller_name                                " &
                    "               , acn.action_name                                   " &
                    "          ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_MVC_ACT_ID", OracleType.Number, 10).Value = IIf(rgActID = "", DBNull.Value, rgActID)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_apiConfig = New APIConfig
                l_apiConfig.application_name = dr("application_name").ToString
                l_apiConfig.controller_name = dr("controller_name").ToString
                l_apiConfig.action_name = dr("action_name").ToString
                l_apiConfig.act_id = dr("act_id").ToString
                l_apiConfig.api_usg_id = dr("api_usg_id").ToString
                l_apiConfig.RowCount = dr("rows_count").ToString
                l_apiConfig.ErrMsg = "SUCCESS"
                apiConfigList.Add(l_apiConfig)
            Next
        Catch ex As Exception
            l_apiConfig = New APIConfig
            l_apiConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return apiConfigList
    End Function
    Public Class APIConfig
        Private _application_name As String
        Private _controller_name As String
        Private _action_name As String
        Private _act_id As String
        Private _api_usg_id As String
        Private _api_act_id As String
        Private _mvc_act_id As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property application_name() As String
            Get
                Return Me._application_name
            End Get
            Set(ByVal value As String)
                If Me._application_name <> value Then
                    Me._application_name = value
                End If
            End Set
        End Property
        Public Property controller_name() As String
            Get
                Return Me._controller_name
            End Get
            Set(ByVal value As String)
                If Me._controller_name <> value Then
                    Me._controller_name = value
                End If
            End Set
        End Property
        Public Property action_name() As String
            Get
                Return Me._action_name
            End Get
            Set(ByVal value As String)
                If Me._action_name <> value Then
                    Me._action_name = value
                End If
            End Set
        End Property
        Public Property act_id() As String
            Get
                Return Me._act_id
            End Get
            Set(ByVal value As String)
                If Me._act_id <> value Then
                    Me._act_id = value
                End If
            End Set
        End Property
        Public Property api_act_id() As String
            Get
                Return Me._api_act_id
            End Get
            Set(ByVal value As String)
                If Me._api_act_id <> value Then
                    Me._api_act_id = value
                End If
            End Set
        End Property
        Public Property mvc_act_id() As String
            Get
                Return Me._mvc_act_id
            End Get
            Set(ByVal value As String)
                If Me._mvc_act_id <> value Then
                    Me._mvc_act_id = value
                End If
            End Set
        End Property
        Public Property api_usg_id() As String
            Get
                Return Me._api_usg_id
            End Get
            Set(ByVal value As String)
                If Me._api_usg_id <> value Then
                    Me._api_usg_id = value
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
    ''Radwindow
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAPI(ByVal rgActID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ApiUsages)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_api As ApiUsages
        Dim apiUsagesList As New System.Collections.Generic.List(Of ApiUsages)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_api = New ApiUsages
            l_api.ErrMsg = "Session Expired"
            apiUsagesList.Add(l_api)
            Return apiUsagesList
        End If
        For Each expression As GridFilterExpression In filterExpList
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterExpression = " WHERE 1=1 " & l_filterExpression
        Else
            l_filterExpression = ""
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " application_name, controller_name, action_name ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    "       FROM (                                                      " &
                    "           SELECT                                                  " &
                    "               an.application_name     application_name            " &
                    "               , cn.controller_name    controller_name             " &
                    "               , acn.action_name       action_name                 " &
                    "               , acn.act_id            act_id                      " &
                    "           FROM                                                    " &
                    "               application_names 		an                                      " &
                    "               JOIN controller_names 	cn    ON ( an.app_id = cn.app_id )      " &
                    "               JOIN action_names 		acn   ON ( cn.cont_id = acn.cont_id )   " &
                    "           WHERE                                                   " &
                    "               an.type = 'API'                                     " &
                    "               AND NOT EXISTS ( SELECT au.api_act_id FROM api_usages au WHERE au.api_act_id = acn.act_id and au.mvc_act_id = :P_MVC_ACT_ID ) " &
                    "          ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_MVC_ACT_ID", OracleType.Number, 10).Value = IIf(rgActID = "", DBNull.Value, rgActID)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_api = New ApiUsages
                l_api.application_name = dr("application_name").ToString
                l_api.controller_name = dr("controller_name").ToString
                l_api.action_name = dr("action_name").ToString
                l_api.act_id = dr("act_id").ToString
                l_api.RowCount = dr("rows_count").ToString
                l_api.ErrMsg = "SUCCESS"
                apiUsagesList.Add(l_api)
            Next
        Catch ex As Exception
            l_api = New ApiUsages
            l_api.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return apiUsagesList
    End Function
    Public Class ApiUsages
        Private _application_name As String
        Private _controller_name As String
        Private _action_name As String
        Private _act_id As String
        Private _api_usg_id As String
        Private _mvc_act_id As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property application_name() As String
            Get
                Return Me._application_name
            End Get
            Set(ByVal value As String)
                If Me._application_name <> value Then
                    Me._application_name = value
                End If
            End Set
        End Property
        Public Property controller_name() As String
            Get
                Return Me._controller_name
            End Get
            Set(ByVal value As String)
                If Me._controller_name <> value Then
                    Me._controller_name = value
                End If
            End Set
        End Property
        Public Property action_name() As String
            Get
                Return Me._action_name
            End Get
            Set(ByVal value As String)
                If Me._action_name <> value Then
                    Me._action_name = value
                End If
            End Set
        End Property
        Public Property act_id() As String
            Get
                Return Me._act_id
            End Get
            Set(ByVal value As String)
                If Me._act_id <> value Then
                    Me._act_id = value
                End If
            End Set
        End Property
        Public Property api_usg_id() As String
            Get
                Return Me._api_usg_id
            End Get
            Set(ByVal value As String)
                If Me._api_usg_id <> value Then
                    Me._api_usg_id = value
                End If
            End Set
        End Property
        Public Property mvc_act_id() As String
            Get
                Return Me._mvc_act_id
            End Get
            Set(ByVal value As String)
                If Me._mvc_act_id <> value Then
                    Me._mvc_act_id = value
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
    Public Shared Function ManageAPIUsages(ByVal APIXML As String, ByVal mode As String, ByVal apiUsgID As String) As String

        Dim errMsg, api_usg_id As OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("API_CONFIG_PKG.MNG_API_USG_XML", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_API_USG_XML", OracleType.Clob).Value = IIf(APIXML <> "", APIXML, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            api_usg_id = New OracleParameter("P_API_USG_ID", OracleType.Number, 10)
            api_usg_id.Direction = ParameterDirection.InputOutput
            api_usg_id.Value = IIf(apiUsgID <> "", apiUsgID, DBNull.Value)
            cmd.Parameters.Add(api_usg_id)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            If errMsg.Value.ToString.Trim = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = errMsg.Value
            End If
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