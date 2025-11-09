'============================================================================
'' Purpose: To setup Widget Items.
''===========================================================================
''Created By :
''
''      Who                            When                          What
''-----------------                 -----------                     ----------
'' Roselin Monica.J                 25-Oct-2021                     Initial
'' , Pavithra.K                     
'' Roselin Monica J                 13-Jun-2022                     To change matchStr condition for combobox,
''                                                                  to remove read-only option for rtbMenuAction.
'' Roselin Monica J                 15-Jun-2022                     To remove the mandatory field for Menu combo box and to remove the restriction of Default Flag.
''                                                                  To remove the restriction of adding Link and Shortcut.
''
'' Roselin Monica J                 07-07-2022                      To fix the Shortcut validation. 
''
'' Mahalakshmi C                    3-Oct-2022                      Added bo_core_flag for dotnetcore conversion.
''
'' Nandini R                        25-Apr-2023                     Added ApplicationName, Controller Name, Method Name, MVCUsages combobox and Removed bo_core_menu_action for method-wise authentication.
''
'' Kishore Kumar P                  08-Aug-2023                     Added Termed Employee for Dotnetcore Conversion.
''
'' Mahalakshmi C                    04-April-2023                   Change query in GetMvcUsages .

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Admin_WidgetItems
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetWidgetItems(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Items)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim Items As New Items
        Dim ItemsList As New System.Collections.Generic.List(Of Items)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        If HttpContext.Current.Session("username") Is Nothing Then
            Items = New Items
            Items.ErrMsg = "Session Expired"
            ItemsList.Add(Items)
            Return ItemsList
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

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " description ", sortExpression)
        Try
            con.Open()
            query = " SELECT                                                                                        " &
                    "   *                                                                                           " &
                    " FROM (                                                                                        " &
                    "           SELECT                                                                              " &
                    "               q.*                                                                             " &
                    "               , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                             " &
                    "               , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                " &
                    "           FROM (                                                                              " &
                    "                   SELECT                                                                      " &
                    "                       wi.wid_item_id                                                          " &
                    "                       , wi.wid_item_code                                                      " &
                    "                       , wi.description                                                        " &
                    "                       , wi.type                                                               " &
                    "                       , NVL( wi.cond_menu_action, pm.menu_action )	menu_action             " &
                    "                       , an.application_name                           ApplicationName         " &
                    "                       , cn.controller_name                            ControllerName          " &
                    "                       , acn.action_name                               MethodName              " &
                    "                       , wi.icon_file_name                                                     " &
                    "                       , wi.default_flag                                                       " &
                    "                       , wi.legend_color                                                       " &
                    "                       , wi.port_menu_id                                                       " &
                    "                       , wi.allow_customization_flag                                           " &
                    "                       , wi.bo_core_flag                                                       " &
                    "                       , wi.show_in_dashboard                                                  " &
                    "                       , wi.show_term_emp                                                      " &
                    "                       , wi.act_id                                                             " &
                    "                   FROM                                                                        " &
                    "                       widget_items                wi                                          " &
                    "                       LEFT JOIN action_names		acn	ON	( wi.act_id = acn.act_id )          " &
                    "                       LEFT JOIN controller_names	cn	ON	( acn.cont_id = cn.cont_id )        " &
                    "                       LEFT JOIN application_names	an	ON	( cn.app_id = an.app_id)            " &
                    "                       LEFT JOIN portal_menu   	pm  ON 	( pm.port_menu_id = wi.port_menu_id )    " &
                    "               ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    "   )                                                                                           " &
                    " WHERE                                                                                         " &
                    "   rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    Items = New Items
                    Items.Wid_Item_Id = dr("wid_item_id").ToString
                    Items.Wid_Item_Code = dr("wid_item_code").ToString
                    Items.Description = dr("description").ToString
                    Items.Type = dr("type").ToString
                    Items.Menu_Action = dr("menu_action").ToString
                    Items.ControllerName = dr("ControllerName").ToString
                    Items.ApplicationName = dr("ApplicationName").ToString
                    Items.MethodName = dr("MethodName").ToString
                    Items.act_id = dr("act_id").ToString
                    Items.Icon_File_Name = dr("icon_file_name").ToString
                    Items.Default_Flag = dr("default_flag").ToString
                    Items.Allow_Customization_Flag = dr("allow_customization_flag").ToString
                    Items.Bo_Core_Flag = dr("bo_core_flag").ToString
                    Items.Show_Term_Emp = dr("show_term_emp").ToString
                    Items.Show_In_Dashboard = dr("show_in_dashboard").ToString
                    If dr("port_menu_id").ToString <> "" Then
                        Items.Port_Menu_Id = dr("port_menu_id").ToString
                    End If
                    Items.Legend_Color = dr("legend_color").ToString
                    Items.RowCount = dr("rows_count").ToString
                    Items.ErrMsg = "SUCCESS"
                    ItemsList.Add(Items)
                Next
            End If
        Catch ex As Exception
            Items = New Items
            Items.ErrMsg = ex.Message.Replace("""", "'")
            ItemsList.Add(Items)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ItemsList
    End Function

    Public Class Items
        Private _Wid_Item_Id As Int32
        Private _Wid_Item_Code As String
        Private _Description As String
        Private _Type As String
        Private _Menu_Action As String
        Private _Icon_File_Name As String
        Private _Default_Flag As String
        Private _Allow_Customization_Flag As String
        Private _Bo_Core_Flag As String
        Private _Show_Term_Emp As String
        Private _Show_In_Dashboard As String
        Private _ControllerName As String
        Private _ApplicationName As String
        Private _MethodName As String
        Private _Port_Menu_Id As Int32
        Private _Legend_Color As String
        Private _act_id As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Wid_Item_Id() As Int32
            Get
                Return Me._Wid_Item_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Wid_Item_Id <> value Then
                    Me._Wid_Item_Id = value
                End If
            End Set
        End Property
        Public Property Wid_Item_Code() As String
            Get
                Return Me._Wid_Item_Code
            End Get
            Set(ByVal value As String)
                If Me._Wid_Item_Code <> value Then
                    Me._Wid_Item_Code = value
                End If
            End Set
        End Property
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
        Public Property Type() As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If Me._Type <> value Then
                    Me._Type = value
                End If
            End Set
        End Property
        Public Property Menu_Action() As String
            Get
                Return Me._Menu_Action
            End Get
            Set(ByVal value As String)
                If Me._Menu_Action <> value Then
                    Me._Menu_Action = value
                End If
            End Set
        End Property
        Public Property ApplicationName() As String
            Get
                Return Me._ApplicationName
            End Get
            Set(ByVal value As String)
                If Me._ApplicationName <> value Then
                    Me._ApplicationName = value
                End If
            End Set
        End Property
        Public Property ControllerName() As String
            Get
                Return Me._ControllerName
            End Get
            Set(ByVal value As String)
                If Me._ControllerName <> value Then
                    Me._ControllerName = value
                End If
            End Set
        End Property
        Public Property MethodName() As String
            Get
                Return Me._MethodName
            End Get
            Set(ByVal value As String)
                If Me._MethodName <> value Then
                    Me._MethodName = value
                End If
            End Set
        End Property

        Public Property Icon_File_Name() As String
            Get
                Return Me._Icon_File_Name
            End Get
            Set(ByVal value As String)
                If Me._Icon_File_Name <> value Then
                    Me._Icon_File_Name = value
                End If
            End Set
        End Property

        Public Property Default_Flag() As String
            Get
                Return Me._Default_Flag
            End Get
            Set(ByVal value As String)
                If Me._Default_Flag <> value Then
                    Me._Default_Flag = value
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
        Public Property Port_Menu_Id() As Int32
            Get
                Return Me._Port_Menu_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Port_Menu_Id <> value Then
                    Me._Port_Menu_Id = value
                End If
            End Set
        End Property
        Public Property Allow_Customization_Flag() As String
            Get
                Return Me._Allow_Customization_Flag
            End Get
            Set(ByVal value As String)
                If Me._Allow_Customization_Flag <> value Then
                    Me._Allow_Customization_Flag = value
                End If
            End Set
        End Property
        Public Property Bo_Core_Flag() As String
            Get
                Return Me._Bo_Core_Flag
            End Get
            Set(ByVal value As String)
                If Me._Bo_Core_Flag <> value Then
                    Me._Bo_Core_Flag = value
                End If
            End Set
        End Property
        Public Property Show_Term_Emp() As String
            Get
                Return Me._Show_Term_Emp
            End Get
            Set(ByVal value As String)
                If Me._Show_Term_Emp <> value Then
                    Me._Show_Term_Emp = value
                End If
            End Set
        End Property

        Public Property Show_In_Dashboard() As String
            Get
                Return Me._Show_In_Dashboard
            End Get
            Set(ByVal value As String)
                If Me._Show_In_Dashboard <> value Then
                    Me._Show_In_Dashboard = value
                End If
            End Set
        End Property

        Public Property Legend_Color() As String
            Get
                Return Me._Legend_Color
            End Get
            Set(ByVal value As String)
                If Me._Legend_Color <> value Then
                    Me._Legend_Color = value
                End If
            End Set
        End Property
        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetWidgetRoles(ByVal Widget_Item_ID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Roles)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim Roles As New Roles
        Dim RolesList As New System.Collections.Generic.List(Of Roles)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Roles = New Roles
            Roles.ErrMsg = "Session Expired"
            RolesList.Add(Roles)
            Return RolesList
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
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " port_role ", sortExpression)
        If Widget_Item_ID = "" Then
            Widget_Item_ID = 0
        End If
        Try
            con.Open()
            query = " SELECT                                                                                        " &
                    "   *                                                                                           " &
                    " FROM (                                                                                        " &
                    "        SELECT                                                                                 " &
                    "           q.*                                                                                 " &
                    "           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                 " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                    " &
                    "        FROM (                                                                                 " &
                    "               SELECT                                                                          " &
                    "                   wir.wid_item_id                                                             " &
                    "                   , wir.wid_item_role_id                                                      " &
                    "                   , pr.port_role                                                              " &
                    "                   , pr.description                                                            " &
                    "               FROM                                                                            " &
                    "                   widget_item_roles	    wir                                                 " &
                    "                   JOIN  portal_roles		pr 	ON ( wir.port_role_id = pr.port_role_id )       " &
                    "               WHERE                                                                           " &
                    "                   wir.wid_item_id = " & Widget_Item_ID &
                    "           ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    "   )                                                                                           " &
                    " WHERE                                                                                         " &
                    "   rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    Roles = New Roles
                    Roles.Widget_Item_ID = dr("wid_item_id").ToString
                    Roles.Wid_Item_Role_Id = dr("wid_item_role_id").ToString
                    Roles.Port_Role = dr("port_role").ToString
                    Roles.Description = dr("description").ToString
                    Roles.RowCount = dr("rows_count").ToString
                    Roles.ErrMsg = "SUCCESS"
                    RolesList.Add(Roles)
                Next
            End If
        Catch ex As Exception
            Roles = New Roles
            Roles.ErrMsg = ex.Message.Replace("""", "'")
            RolesList.Add(Roles)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RolesList
    End Function
    Public Class Roles
        Private _Widget_Item_ID As String
        Private _Wid_Item_Role_Id As Int32
        Private _Port_Role As String
        Private _Description As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Widget_Item_ID() As String
            Get
                Return Me._Widget_Item_ID
            End Get
            Set(ByVal value As String)
                If Me._Widget_Item_ID <> value Then
                    Me._Widget_Item_ID = value
                End If
            End Set
        End Property
        Public Property Wid_Item_Role_Id() As Int32
            Get
                Return Me._Wid_Item_Role_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Wid_Item_Role_Id <> value Then
                    Me._Wid_Item_Role_Id = value
                End If
            End Set
        End Property
        Public Property Port_Role() As String
            Get
                Return Me._Port_Role
            End Get
            Set(ByVal value As String)
                If Me._Port_Role <> value Then
                    Me._Port_Role = value
                End If
            End Set
        End Property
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
    Public Shared Function GetWidgetService(ByVal Widget_Item_ID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Service)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim Service As New Service
        Dim ServiceList As New System.Collections.Generic.List(Of Service)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Service = New Service
            Service.ErrMsg = "Session Expired"
            ServiceList.Add(Service)
            Return ServiceList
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
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " adm_serv_code ", sortExpression)
        If Widget_Item_ID = "" Then
            Widget_Item_ID = 0
        End If
        Try
            con.Open()
            query = " SELECT                                                                                         " &
                    "    *                                                                                           " &
                    " FROM (                                                                                         " &
                    "        SELECT                                                                                  " &
                    "            q.*                                                                                 " &
                    "            , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                 " &
                    "            , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                    " &
                    "         FROM (                                                                                 " &
                    "                SELECT                                                                          " &
                    "                    wis.wid_item_id                                                             " &
                    "                    , wis.wid_item_ser_id                                                       " &
                    "                    , a.adm_serv_code                                                           " &
                    "                    , a.description                                                             " &
                    "                FROM                                                                            " &
                    "                    widget_item_services	wis                                                  " &
                    "                    JOIN  admin_services	a 	ON ( wis.adm_serv_id = a.adm_serv_id )           " &
                    "                WHERE                                                                           " &
                    "                    wis.wid_item_id =  " & Widget_Item_ID &
                    "             ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    "    )                                                                                           " &
                    " WHERE                                                                                          " &
                    "    rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    Service = New Service
                    Service.Widget_Item_ID = dr("wid_item_id").ToString
                    Service.Wid_Item_Ser_Id = dr("wid_item_ser_id").ToString
                    Service.Adm_Serv_Code = dr("adm_serv_code").ToString
                    Service.Description = dr("description").ToString
                    Service.RowCount = dr("rows_count").ToString
                    Service.ErrMsg = "SUCCESS"
                    ServiceList.Add(Service)
                Next
            End If
        Catch ex As Exception
            Service = New Service
            Service.ErrMsg = ex.Message.Replace("""", "'")
            ServiceList.Add(Service)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ServiceList
    End Function
    Public Class Service
        Private _Widget_Item_ID As String
        Private _Wid_Item_Ser_Id As Int32
        Private _Adm_Serv_Code As String
        Private _Description As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Widget_Item_ID() As String
            Get
                Return Me._Widget_Item_ID
            End Get
            Set(ByVal value As String)
                If Me._Widget_Item_ID <> value Then
                    Me._Widget_Item_ID = value
                End If
            End Set
        End Property
        Public Property Wid_Item_Ser_Id() As Int32
            Get
                Return Me._Wid_Item_Ser_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Wid_Item_Ser_Id <> value Then
                    Me._Wid_Item_Ser_Id = value
                End If
            End Set
        End Property
        Public Property Adm_Serv_Code() As String
            Get
                Return Me._Adm_Serv_Code
            End Get
            Set(ByVal value As String)
                If Me._Adm_Serv_Code <> value Then
                    Me._Adm_Serv_Code = value
                End If
            End Set
        End Property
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
    Public Shared Function GetItemsMenu(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daDescription As New OracleDataAdapter
        Dim dtDescription As New DataTable
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND UPPER(pm.description) LIKE '{0}' OR UPPER(pm.menu_name) LIKE '{0}' OR UPPER(pm.menu_action) LIKE '{0}'", matchStr)
        End If

        Try
            query = " SELECT                                        " &
                    "   pm.menu_name                                " &
                    "   , pm.port_menu_id                           " &
                    "   , pm.description                            " &
                    "   , pm.menu_action                            " &
                    " FROM                                          " &
                    "   portal_menu   pm                            " &
                    " WHERE                                         " &
                    "   pm.menu_action IS NOT NULL  " & EnterKeyCond

            cmd = New OracleCommand(query, con)
            daDescription = New OracleDataAdapter(cmd)
            daDescription.Fill(dtDescription)
            If dtDescription.Rows.Count > 0 Then
                For Each dtRow As DataRow In dtDescription.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("menu_name").ToString()
                    itemData.Value = dtRow("port_menu_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("menu_action") = dtRow("menu_action").ToString()
                    result.Add(itemData)
                Next
            End If
            combodata.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtDescription.Dispose()
            daDescription.Dispose()
            con.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function WidgetItemSave(ByVal mode As String, ByVal rtbCode As String, ByVal rcbType As String, ByVal rtbDescription As String, ByVal rcbMenu As String, ByVal rtbMenuAction As String, ByVal cbDefault As String, ByVal rcpLegendColor As String, ByVal cbAllowCustomization As String, ByVal cbBOCore As String, ByVal cbShowTermEmp As String, ByVal cbshowDashboard As String, ByVal icon_file_name As String, ByVal actID As String, ByVal wid_item_id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim l_wid_item_id, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            cmd = New OracleCommand("dashboard_corp_pkg.mng_widget_items", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_WID_ITEM_CODE", OracleType.VarChar, 40).Value = IIf(rtbCode <> "", rtbCode, DBNull.Value)
            cmd.Parameters.Add("P_TYPE", OracleType.VarChar, 30).Value = IIf(rcbType <> "", rcbType, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(rtbDescription <> "", rtbDescription, DBNull.Value)
            cmd.Parameters.Add("P_PORT_MENU_ID", OracleType.Number, 10).Value = IIf(rcbMenu <> "", rcbMenu, DBNull.Value)
            cmd.Parameters.Add("P_ACT_ID", OracleType.Number, 10).Value = IIf(actID <> "", actID, DBNull.Value)
            cmd.Parameters.Add("P_COND_MENU_ACTION", OracleType.VarChar, 128).Value = IIf(rtbMenuAction <> "", rtbMenuAction, DBNull.Value)
            cmd.Parameters.Add("P_DEFAULT_FLAG", OracleType.VarChar, 1).Value = IIf(cbDefault <> "", cbDefault, DBNull.Value)
            cmd.Parameters.Add("P_LEGEND_COLOR", OracleType.VarChar, 10).Value = IIf(rcpLegendColor <> "", rcpLegendColor, DBNull.Value)
            cmd.Parameters.Add("P_ICON_FILE_NAME", OracleType.VarChar, 60).Value = IIf(icon_file_name <> "", icon_file_name, DBNull.Value)
            cmd.Parameters.Add("P_ALLOW_CUSTOMIZATION_FLAG", OracleType.VarChar, 1).Value = IIf(cbAllowCustomization <> "", cbAllowCustomization, DBNull.Value)
            cmd.Parameters.Add("P_BO_CORE_FLAG", OracleType.VarChar, 1).Value = IIf(cbBOCore <> "", cbBOCore, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_SHOW_TERM_EMP", OracleType.VarChar, 1).Value = IIf(cbShowTermEmp <> "", cbShowTermEmp, DBNull.Value)
            cmd.Parameters.Add("P_SHOW_IN_DASHBOARD", OracleType.VarChar, 1).Value = IIf(cbshowDashboard <> "", cbshowDashboard, DBNull.Value)
            l_wid_item_id = New OracleParameter("P_WID_ITEM_ID", OracleType.Number, 10)
            l_wid_item_id.Direction = ParameterDirection.InputOutput
            l_wid_item_id.Value = IIf(wid_item_id <> "", wid_item_id, DBNull.Value)
            cmd.Parameters.Add(l_wid_item_id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" & l_wid_item_id.Value.ToString
            Else
                result = "ERROR|" & ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortRole(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRole As New OracleDataAdapter
        Dim dtRole As New DataTable
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND UPPER(description) LIKE '{0}' OR UPPER(port_role) LIKE '{0}'", matchStr)
        End If

        Try
            query = " SELECT                " &
                    "   port_role_id        " &
                    "   , port_role         " &
                    "   , description       " &
                    " FROM                  " &
                    "   portal_roles        " &
                    " WHERE                 " &
                    "   1=1 " & EnterKeyCond &
                    " ORDER BY              " &
                    "   description         "
            cmd = New OracleCommand(query, con)
            daRole = New OracleDataAdapter(cmd)
            daRole.Fill(dtRole)
            For Each dtRow As DataRow In dtRole.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("port_role").ToString()
                itemData.Value = dtRow("port_role_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtRole.Dispose()
            daRole.Dispose()
            con.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortService(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim combodata As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daService As New OracleDataAdapter
        Dim dtService As New DataTable
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""


        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
            Return combodata
        End If

        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND UPPER(description) LIKE '{0}' OR UPPER(adm_serv_code) LIKE '{0}' ", matchStr)
        End If

        Try
            query = " SELECT                " &
                    "   adm_serv_id         " &
                    "   , adm_serv_code     " &
                    "   , description       " &
                    " FROM                  " &
                    "   admin_services      " &
                    " WHERE                 " &
                    "   1=1 " & EnterKeyCond &
                    " ORDER BY              " &
                    "   adm_serv_code       "
            cmd = New OracleCommand(query, con)
            daService = New OracleDataAdapter(cmd)
            daService.Fill(dtService)
            For Each dtRow As DataRow In dtService.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("adm_serv_code").ToString()
                itemData.Value = dtRow("adm_serv_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "ERROR"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtService.Dispose()
            daService.Dispose()
            con.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function WidgetRoleSave(ByVal mode As String, ByVal rcbPortRole As String, ByVal Widget_Item_Id As String, ByVal Wid_Item_Role_Id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim l_wid_item_role_id, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            cmd = New OracleCommand("widget_pkg.mng_widget_item_role", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(rcbPortRole <> "", rcbPortRole, DBNull.Value)
            cmd.Parameters.Add("P_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(Widget_Item_Id <> "", Widget_Item_Id, DBNull.Value)
            l_wid_item_role_id = New OracleParameter("P_WID_ITEM_ROLE_ID", OracleType.Number, 10)
            l_wid_item_role_id.Direction = Data.ParameterDirection.InputOutput
            l_wid_item_role_id.Value = IIf(Wid_Item_Role_Id <> "", Wid_Item_Role_Id, DBNull.Value)
            cmd.Parameters.Add(l_wid_item_role_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" & l_wid_item_role_id.Value.ToString
            Else
                result = "ERROR|" & ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function WidgetServiceSave(ByVal mode As String, ByVal rcbPortService As String, ByVal Widget_Item_Id As String, ByVal Wid_Item_Ser_Id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS|"
        Dim l_wid_item_serv_id, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            cmd = New OracleCommand("widget_pkg.mng_wid_item_service", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ADM_SERV_ID", OracleType.Number, 10).Value = IIf(rcbPortService <> "", rcbPortService, DBNull.Value)
            cmd.Parameters.Add("P_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(Widget_Item_Id <> "", Widget_Item_Id, DBNull.Value)
            l_wid_item_serv_id = New OracleParameter("P_WID_ITEM_SER_ID", OracleType.Number, 10)
            l_wid_item_serv_id.Direction = Data.ParameterDirection.InputOutput
            l_wid_item_serv_id.Value = IIf(Wid_Item_Ser_Id <> "", Wid_Item_Ser_Id, DBNull.Value)
            cmd.Parameters.Add(l_wid_item_serv_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS|" & l_wid_item_serv_id.Value.ToString
            Else
                result = "ERROR|" & ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetMvcUsages(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String

        query = " SELECT                                                                " &
                "        an.application_name        application_name                    " &
                "        , cn.controller_name       controller_name                     " &
                "        , acn.action_name          action_name                         " &
                "        , acn.act_id               act_id                              " &
                " FROM                                                                  " &
                "        application_names	        an                                  " &
                "        JOIN controller_names	    cn	ON ( an.app_id = cn.app_id )    " &
                "        JOIN action_names	        acn ON ( cn.cont_id = acn.cont_id ) " &
                " WHERE                                                                 " &
                "        an.type = 'MVC'                                                " &
                "        AND ( acn.action_name = 'INDEX' OR acn.action_name = cn.controller_name ) " &
                " ORDER BY                                                              " &
                "        an.application_name                                            " &
                "        , cn.controller_name                                           " &
                "        , acn.action_name                                              "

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
                itemData.Text = dtRow("application_name").ToString()
                itemData.Attributes("controller_name") = dtRow("controller_name").ToString()
                itemData.Attributes("action_name") = dtRow("action_name").ToString()
                itemData.Value = dtRow("act_id").ToString()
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        OracleConnection.ClearAllPools()
    End Sub
End Class
