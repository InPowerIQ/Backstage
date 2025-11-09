'=====================================================================================
'' Purpose :        v      To access menus from a mobile app.

''   Who                    When                What  
'' ----------            -----------           -------
''  SivaKumar           20-Sep-2023           Initial
''
''  Yoseph Asir         23-May-2024           Add container item section “Display Type” instead of  “Type”
Imports System
Imports System.Collections
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Web.UI
Imports Telerik.Web.UI
Partial Class Admin_AppWidgetContainers
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppWidgetContainers(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AppWidgetContainers)
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim containerList As New System.Collections.Generic.List(Of AppWidgetContainers)
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim itemdata As New AppWidgetContainers
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            itemdata = New AppWidgetContainers
            itemdata.ErrMsg = "Session Expired"
            containerList.Add(itemdata)
            Return containerList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " display_seq,description ", sortExpression)

        Try
            con.Open()
            query = " SELECT                                                                        " &
                    "   *                                                                           " &
                    " FROM (                                                                        " &
                    "       SELECT                                                                  " &
                    "           q.*                                                                 " &
                    "           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                 " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                    " &
                    "       FROM (                                                                  " &
                                   "SELECT                                                          " &
                    "                   mob_wid_con_id		                                        " &
                    "                   , wid_con_code                                              " &
                    "                   , description	                                            " &
                    "                   , icon_file_name	                                        " &
                    "                   , display_seq                                               " &
                    "                   , app_name                                                  " &
                    "                   , action_page                                       " &
                    "                   , landing_page                                              " &
                    "               FROM                                                            " &
                    "                   mob_widget_containers                                       " &
                    "             ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    itemdata = New AppWidgetContainers
                    itemdata.mob_wid_con_id = dr("mob_wid_con_id").ToString
                    itemdata.wid_con_code = dr("wid_con_code").ToString
                    itemdata.description = dr("description").ToString
                    itemdata.icon_file_name = dr("icon_file_name").ToString
                    itemdata.display_seq = dr("display_seq").ToString
                    itemdata.app_name = dr("app_name").ToString
                    itemdata.React_Native_Action = dr("action_page").ToString
                    itemdata.landing_page = dr("landing_page").ToString
                    itemdata.RowCount = dr("rows_count").ToString
                    itemdata.ErrMsg = "SUCCESS"
                    containerList.Add(itemdata)
                Next
            End If
        Catch ex As Exception
            itemdata = New AppWidgetContainers
            itemdata.ErrMsg = ex.Message.Replace("""", "'")
            containerList.Add(itemdata)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return containerList
    End Function
    Public Class AppWidgetContainers
        Private _mob_wid_con_id As String
        Private _wid_con_code As String
        Private _description As String
        Private _icon_file_name As String
        Private _display_seq As Int32
        Private _app_name As String
        Private _React_Native_Action As String
        Private _landing_page As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property mob_wid_con_id() As String
            Get
                Return Me._mob_wid_con_id
            End Get
            Set(ByVal value As String)
                If Me._mob_wid_con_id <> value Then
                    Me._mob_wid_con_id = value
                End If
            End Set
        End Property
        Public Property wid_con_code() As String
            Get
                Return Me._wid_con_code
            End Get
            Set(ByVal value As String)
                If Me._wid_con_code <> value Then
                    Me._wid_con_code = value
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
        Public Property icon_file_name() As String
            Get
                Return Me._icon_file_name
            End Get
            Set(ByVal value As String)
                If Me._icon_file_name <> value Then
                    Me._icon_file_name = value
                End If
            End Set
        End Property
        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property
        Public Property app_name() As String
            Get
                Return Me._app_name
            End Get
            Set(ByVal value As String)
                If Me._app_name <> value Then
                    Me._app_name = value
                End If
            End Set
        End Property
        Public Property React_Native_Action() As String
            Get
                Return Me._React_Native_Action
            End Get
            Set(ByVal value As String)
                If Me._React_Native_Action <> value Then
                    Me._React_Native_Action = value
                End If
            End Set
        End Property

        Public Property landing_page() As String
            Get
                Return Me._landing_page
            End Get
            Set(ByVal value As String)
                If Me._landing_page <> value Then
                    Me._landing_page = value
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
    Public Shared Function ManageAppWidgetContainer(ByVal mode As String, ByVal code As String, ByVal description As String, ByVal iconFileName As String,
                                                    ByVal displaySequence As String, ByVal app_name As String, ByVal rtbReactNativeAction As String,
                                                    ByVal landingPage As String, ByVal widConId As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim l_wid_con_id, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            cmd = New OracleCommand("mobile_widget_pkg.mng_mob_widget_container", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_WID_CON_CODE", OracleType.VarChar, 20).Value = IIf(code <> "", code, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(description <> "", description, DBNull.Value)
            cmd.Parameters.Add("P_ICON_FILE_NAME", OracleType.VarChar, 60).Value = IIf(iconFileName <> "", iconFileName, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(displaySequence <> "", displaySequence, DBNull.Value)
            cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 20).Value = IIf(app_name <> "", app_name, DBNull.Value)
            cmd.Parameters.Add("P_ACTION_PAGE", OracleType.VarChar, 128).Value = IIf(rtbReactNativeAction <> "", rtbReactNativeAction, DBNull.Value)
            cmd.Parameters.Add("P_LANDING_PAGE", OracleType.VarChar, 128).Value = IIf(landingPage <> "", landingPage, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            l_wid_con_id = New OracleParameter("P_MOB_WID_CON_ID", OracleType.Number, 10)
            l_wid_con_id.Direction = Data.ParameterDirection.InputOutput
            l_wid_con_id.Value = IIf(widConId <> "", widConId, DBNull.Value)
            cmd.Parameters.Add(l_wid_con_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + l_wid_con_id.Value.ToString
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
    Public Shared Function GetAppWidContainerItems(ByVal widgetContID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AppWidgetContainersItems)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim AppWidgetContainersItems As New AppWidgetContainersItems
        Dim itemList As New System.Collections.Generic.List(Of AppWidgetContainersItems)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            AppWidgetContainersItems = New AppWidgetContainersItems
            AppWidgetContainersItems.ErrMsg = "Session Expired"
            itemList.Add(AppWidgetContainersItems)
            Return itemList
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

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

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " display_seq,description ", sortExpression)

        If widgetContID = "" Then
            widgetContID = 0
        End If

        Try
            con.Open()
            query = " SELECT                                                                                                              " &
                    "    *                                                                                                                " &
                    " FROM (                                                                                                              " &
                    "        SELECT                                                                                                       " &
                    "            q.*                                                                                                      " &
                    "            , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                                      " &
                    "            , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                         " &
                    "        FROM (                                                                                                       " &
                    "                SELECT                                                                                               " &
                    "                   mwi.description                                                                                   " &
                    "                   , mwci.display_type  type                                                                                        " &
                    "                   , mwi.action_page                                                                             " &
                    "                   , mwci.display_seq                                                                                " &
                    "                   , mwi.wid_item_code                                                                               " &
                    "                   , mwci.mob_wid_con_id                                                                             " &
                    "                   , mwci.mob_wid_con_item_id                                                                        " &
                    "                   , mwci.mob_wid_item_id                                                                            " &
                    "                FROM                                                                                                 " &
                    "                    mob_wid_container_items	mwci	                                                              " &
                    "                    JOIN mob_widget_items	mwi	ON	( mwci.mob_wid_item_id = mwi.mob_wid_item_id )                    " &
                    "                WHERE                                                                                                " &
                    "                    mwci.mob_wid_con_id  = " & widgetContID &
                    "         ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    AppWidgetContainersItems = New AppWidgetContainersItems
                    AppWidgetContainersItems.Description = dr("description").ToString
                    AppWidgetContainersItems.type = dr("type").ToString
                    AppWidgetContainersItems.react_native_action = dr("action_page").ToString
                    AppWidgetContainersItems.display_seq = dr("display_seq").ToString
                    AppWidgetContainersItems.wid_item_code = dr("wid_item_code").ToString
                    AppWidgetContainersItems.mob_wid_con_id = dr("mob_wid_con_id").ToString
                    AppWidgetContainersItems.mob_wid_con_item_id = dr("mob_wid_con_item_id").ToString
                    AppWidgetContainersItems.mob_wid_item_id = dr("mob_wid_item_id").ToString
                    AppWidgetContainersItems.RowCount = dr("rows_count").ToString
                    AppWidgetContainersItems.ErrMsg = "SUCCESS"
                    itemList.Add(AppWidgetContainersItems)
                Next
            End If
        Catch ex As Exception
            AppWidgetContainersItems = New AppWidgetContainersItems
            AppWidgetContainersItems.ErrMsg = ex.Message.Replace("""", "'")
            itemList.Add(AppWidgetContainersItems)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return itemList
    End Function
    Public Class AppWidgetContainersItems
        Private _Description As String
        Private _type As String
        Private _react_native_action As String
        Private _display_seq As String
        Private _wid_item_code As String
        Private _mob_wid_con_item_id As String
        Private _mob_wid_con_id As String
        Private _mob_wid_item_id As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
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
        Public Property react_native_action() As String
            Get
                Return Me._react_native_action
            End Get
            Set(ByVal value As String)
                If Me._react_native_action <> value Then
                    Me._react_native_action = value
                End If
            End Set
        End Property
        Public Property display_seq() As String
            Get
                Return Me._display_seq
            End Get
            Set(ByVal value As String)
                If Me._display_seq <> value Then
                    Me._display_seq = value
                End If
            End Set
        End Property
        Public Property wid_item_code() As String
            Get
                Return Me._wid_item_code
            End Get
            Set(ByVal value As String)
                If Me._wid_item_code <> value Then
                    Me._wid_item_code = value
                End If
            End Set
        End Property
        Public Property mob_wid_con_item_id() As String
            Get
                Return Me._mob_wid_con_item_id
            End Get
            Set(ByVal value As String)
                If Me._mob_wid_con_item_id <> value Then
                    Me._mob_wid_con_item_id = value
                End If
            End Set
        End Property
        Public Property mob_wid_con_id() As String
            Get
                Return Me._mob_wid_con_id
            End Get
            Set(ByVal value As String)
                If Me._mob_wid_con_id <> value Then
                    Me._mob_wid_con_id = value
                End If
            End Set
        End Property
        Public Property mob_wid_item_id() As String
            Get
                Return Me._mob_wid_item_id
            End Get
            Set(ByVal value As String)
                If Me._mob_wid_item_id <> value Then
                    Me._mob_wid_item_id = value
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
    Public Shared Function ManageAppWidgetContainerItems(ByVal mode As String, ByVal widItemID As String, ByVal dispSeq As String, ByVal dispType As String, ByVal widgetContID As String, ByVal widConItemID As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim l_wid_con_item_id, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            cmd = New OracleCommand("mobile_widget_pkg.mng_mob_wid_con_item", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MOB_WID_CON_ID", OracleType.Number, 10).Value = IIf(widgetContID <> "", widgetContID, DBNull.Value)
            cmd.Parameters.Add("P_Mob_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(widItemID <> "", widItemID, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(dispSeq <> "", dispSeq, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_TYPE", OracleType.VarChar, 30).Value = dispType
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            l_wid_con_item_id = New OracleParameter("P_MOB_WID_CON_ITEM_ID", OracleType.Number, 10)
            l_wid_con_item_id.Direction = Data.ParameterDirection.InputOutput
            l_wid_con_item_id.Value = IIf(widConItemID <> "", widConItemID, DBNull.Value)
            cmd.Parameters.Add(l_wid_con_item_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" + l_wid_con_item_id.Value.ToString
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
    Public Shared Function GetMenuName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String
        Dim con As New OracleConnection
        Dim da As New OracleDataAdapter
        Dim dt As New DataTable()
        Dim cmd As New OracleCommand
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND UPPER(mwi.description) LIKE '{0}' ", matchStr)
        End If

        Try
            con.Open()
            query = " SELECT UNIQUE                                                                                 " &
                       " mwi.description                                                                            " &
                       " , mwi.mob_wid_item_id                                                                      " &
                       " , mwi.wid_item_code                                                                        " &
                    " FROM                                                                                          " &
                       " mob_widget_items               mwi                                                         " &
                    " WHERE                                                                                         " &
                       "NOT EXISTS ( SELECT                                                                         " &
                       "                        1                                                                   " &
                       "                  FROM                                                                      " &
                       "                        mob_wid_container_items  mwci                                       " &
                       "                  WHERE                                                                     " &
                       "                        mwci.mob_wid_item_id = mwi.mob_wid_item_id                          " &
                       "                        AND mwci.mob_wid_con_id = :P_MOB_WID_CONT_ID                        " &
                       " ) AND NOT EXISTS ( SELECT                                                                  " &
                       "                        1                                                                   " &
                       "                  FROM                                                                      " &
                       "                    mob_widget_usages  mwu                                                  " &
                       "                  WHERE                                                                     " &
                       "                        mwu.called_mob_wid_item_id = mwi.mob_wid_item_id                    " &
                       "    )  " & EnterKeyCond &
                    " ORDER BY                                                                                      " &
                       " mwi.description                                                                            "

            cmd = New OracleCommand(query, con)
            'cmd.Parameters.Add("_TYPE", OracleType.VarChar, 30).Value = context("display_type").ToString
            cmd.Parameters.Add("P_MOB_WID_CONT_ID", OracleType.Number, 10).Value = context("widget_cont_id").ToString
            da.SelectCommand = cmd
            da.Fill(dt)
            If dt.Rows.Count > 0 Then
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("description").ToString()
                    itemData.Value = dtRow("mob_wid_item_id").ToString()
                    itemData.Attributes("wid_item_code") = dtRow("wid_item_code").ToString()
                    result.Add(itemData)
                Next
            End If
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            cmd.Dispose()
            dt.Dispose()
            da.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function



    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        OracleConnection.ClearAllPools()
    End Sub
End Class
