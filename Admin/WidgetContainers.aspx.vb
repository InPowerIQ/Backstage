'============================================================================
'' Purpose: To setup Widget Containers
''===========================================================================
''Created By :
''
''      Who                            When                          What
''-----------------                 -----------                     ---------------------------------------
'' Mahalakshmi C                    25-Oct-2021                     Initial
'' ,Priyadharshini P    
''
'' Mahalakshmi C                    14-Jun-2022                     To Change the matchStr condition for combobox.
''
'' Mahalakshmi C                    27-Jun-2022                     To remove application combobox, restriction for adding containeritems 
''                                                                  and add Shortcut in rcbtype.

Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Partial Class Admin_WidgetContainers
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetWidgetContainers(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of WidgetContainers)
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim containerList As New System.Collections.Generic.List(Of WidgetContainers)
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim itemdata As New WidgetContainers
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            itemdata = New WidgetContainers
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
                    "               SELECT                                                          " &
                    "                   wid_con_id	                                                " &
                    "                   , wid_con_code                                              " &
                    "                   , description	                                            " &
                    "                   , icon_file_name	                                        " &
                    "                   , display_seq                                               " &
                    "                   , allow_customization_flag                                  " &
                    "               FROM                                                            " &
                    "                   widget_containers                                           " &
                    "             ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    itemdata = New WidgetContainers
                    itemdata.wid_con_id = dr("wid_con_id").ToString
                    itemdata.wid_con_code = dr("wid_con_code").ToString
                    itemdata.description = dr("description").ToString
                    itemdata.icon_file_name = dr("icon_file_name").ToString
                    itemdata.display_seq = dr("display_seq").ToString
                    itemdata.allow_customization_flag = dr("allow_customization_flag").ToString
                    itemdata.RowCount = dr("rows_count").ToString
                    itemdata.ErrMsg = "SUCCESS"
                    containerList.Add(itemdata)
                Next
            End If
        Catch ex As Exception
            itemdata = New WidgetContainers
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
    Public Class WidgetContainers
        Private _wid_con_id As String
        Private _wid_con_code As String
        Private _description As String
        Private _icon_file_name As String
        Private _display_seq As Int32
        Private _allow_customization_flag As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property wid_con_id() As String
            Get
                Return Me._wid_con_id
            End Get
            Set(ByVal value As String)
                If Me._wid_con_id <> value Then
                    Me._wid_con_id = value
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
        Public Property allow_customization_flag() As String
            Get
                Return Me._allow_customization_flag
            End Get
            Set(ByVal value As String)
                If Me._allow_customization_flag <> value Then
                    Me._allow_customization_flag = value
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
    Public Shared Function ManageWidgetContainer(ByVal mode As String, ByVal code As String, ByVal description As String, ByVal iconFileName As String, ByVal displaySequence As String, ByVal allowCustomization As String, ByVal widConId As String) As String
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
            cmd = New OracleCommand("widget_pkg.mng_widget_container", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_WID_CON_CODE", OracleType.VarChar, 20).Value = IIf(code <> "", code, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(description <> "", description, DBNull.Value)
            cmd.Parameters.Add("P_ICON_FILE_NAME", OracleType.VarChar, 60).Value = IIf(iconFileName <> "", iconFileName, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(displaySequence <> "", displaySequence, DBNull.Value)
            cmd.Parameters.Add("P_ALLOW_CUSTOMIZATION_FLAG", OracleType.VarChar, 1).Value = IIf(allowCustomization <> "", allowCustomization, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            l_wid_con_id = New OracleParameter("P_WID_CON_ID", OracleType.Number, 10)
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
    Public Shared Function GetWidContainerItems(ByVal widgetContID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of WidgetContainersItems)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim WidgetContainersItems As New WidgetContainersItems
        Dim itemList As New System.Collections.Generic.List(Of WidgetContainersItems)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            WidgetContainersItems = New WidgetContainersItems
            WidgetContainersItems.ErrMsg = "Session Expired"
            itemList.Add(WidgetContainersItems)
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
                    "        FROM (                                                                                                        " &
                    "                SELECT                                                                                                " &
                    "                   wi.description                                                                                    " &
                    "                   , wi.type                                                                                         " &
                    "                   , NVL( wi.cond_menu_action, pm.menu_action )	menu_action                                                           " &
                    "                   , wci.display_seq                                                                                 " &
                    "                   , wi.wid_item_code                                                                                " &
                    "                   , wci.wid_con_id                                                                                  " &
                    "                   , wci.wid_con_item_id                                                                             " &
                    "                   , wci.wid_item_id                                                                                 " &
                    "                FROM                                                                                                 " &
                    "                    widget_container_items	wci	                                                                      " &
                    "                    JOIN widget_items		wi	ON	( wi.wid_item_id = wci.wid_item_id )                              " &
                    "                    LEFT JOIN portal_menu	pm	ON	( pm.port_menu_id = wi.port_menu_id )                             " &
                    "                WHERE                                                                                                " &
                    "                    wci.wid_con_id  = " & widgetContID &
                    "         ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    WidgetContainersItems = New WidgetContainersItems
                    WidgetContainersItems.Description = dr("description").ToString
                    WidgetContainersItems.type = dr("type").ToString
                    WidgetContainersItems.menu_action = dr("menu_action").ToString
                    WidgetContainersItems.display_seq = dr("display_seq").ToString
                    WidgetContainersItems.wid_item_code = dr("wid_item_code").ToString
                    WidgetContainersItems.wid_con_id = dr("wid_con_id").ToString
                    WidgetContainersItems.wid_con_item_id = dr("wid_con_item_id").ToString
                    WidgetContainersItems.wid_item_id = dr("wid_item_id").ToString
                    WidgetContainersItems.RowCount = dr("rows_count").ToString
                    WidgetContainersItems.ErrMsg = "SUCCESS"
                    itemList.Add(WidgetContainersItems)
                Next
            End If
        Catch ex As Exception
            WidgetContainersItems = New WidgetContainersItems
            WidgetContainersItems.ErrMsg = ex.Message.Replace("""", "'")
            itemList.Add(WidgetContainersItems)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return itemList
    End Function
    Public Class WidgetContainersItems
        Private _Description As String
        Private _type As String
        Private _menu_action As String
        Private _display_seq As String
        Private _wid_item_code As String
        Private _wid_con_item_id As String
        Private _wid_con_id As String
        Private _wid_item_id As String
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
        Public Property menu_action() As String
            Get
                Return Me._menu_action
            End Get
            Set(ByVal value As String)
                If Me._menu_action <> value Then
                    Me._menu_action = value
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
        Public Property wid_con_item_id() As String
            Get
                Return Me._wid_con_item_id
            End Get
            Set(ByVal value As String)
                If Me._wid_con_item_id <> value Then
                    Me._wid_con_item_id = value
                End If
            End Set
        End Property
        Public Property wid_con_id() As String
            Get
                Return Me._wid_con_id
            End Get
            Set(ByVal value As String)
                If Me._wid_con_id <> value Then
                    Me._wid_con_id = value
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
    Public Shared Function ManageWidgetContainerItems(ByVal mode As String, ByVal widItemID As String, ByVal dispSeq As String, ByVal widgetContID As String, ByVal widConItemID As String) As String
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
            cmd = New OracleCommand("widget_pkg.mng_wid_con_item", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_WID_CON_ID", OracleType.Number, 10).Value = IIf(widgetContID <> "", widgetContID, DBNull.Value)
            cmd.Parameters.Add("P_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(widItemID <> "", widItemID, DBNull.Value)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(dispSeq <> "", dispSeq, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            l_wid_con_item_id = New OracleParameter("P_WID_CON_ITEM_ID", OracleType.Number, 10)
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
            EnterKeyCond = String.Format("AND UPPER(wi.description) LIKE '{0}' ", matchStr)
        End If

        Try
            con.Open()
            query = " SELECT UNIQUE                                                                                 " &
                       " wi.description                                                                             " &
                       " , wi.wid_item_id                                                                           " &
                       " , wi.type                                                                                  " &
                       " , wi.wid_item_code                                                                         " &
                    " FROM                                                                                          " &
                       " widget_items                      wi                                                       " &
                       " JOIN widget_item_roles            wir     ON      ( wi.wid_item_id = wir.wid_item_id )     " &
                       " JOIN portal_roles                 pr      ON      ( wir.port_role_id = pr.port_role_id )   " &
                    " WHERE                                                  " &
                       " wi.type = :P_TYPE                                                                      " &
                       " AND NOT EXISTS ( SELECT                                                                    " &
                       "                        1                                                                   " &
                       "                  FROM                                                                      " &
                       "                        widget_container_items  wci                                         " &
                       "                  WHERE                                                                     " &
                       "                        wci.wid_item_id = wi.wid_item_id                                    " &
                       "                        AND wci.wid_con_id = :P_WID_CONT_ID                                 " &
                       "    )  " & EnterKeyCond &
                    " ORDER BY                                                                                      " &
                       " wi.description                                                                             "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_TYPE", OracleType.VarChar, 30).Value = context("type").ToString
            cmd.Parameters.Add("P_WID_CONT_ID", OracleType.Number, 10).Value = context("widget_cont_id").ToString
            da.SelectCommand = cmd
            da.Fill(dt)
            If dt.Rows.Count > 0 Then
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("description").ToString()
                    itemData.Value = dtRow("wid_item_id").ToString()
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