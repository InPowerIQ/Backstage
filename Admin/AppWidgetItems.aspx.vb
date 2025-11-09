'=====================================================================================
'' Purpose :        v      To access menus from a mobile app.

''   Who                    When                What  
'' ----------            -----------           -------
''  SivaKumar           20-Sep-2023           Initial
''
Imports System
Imports System.Collections
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Web.UI
Imports Telerik.Web.UI
Partial Class Admin_AppWidgetItems
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppWidgetItems(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Items)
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
                    "                       mwi.mob_wid_item_id                                                      " &
                    "                       , mwi.wid_item_code                                                      " &
                    "                       , mwi.description                                                        " &
                    "                       , mwi.icon_file_name                                                     " &
                    "                       , mwi.action_page                                                  " &
                    "                       , mwi.show_cobra_flag                                                    " &
                    "                       , mwi.show_term_emp                                                      " &
                    "                       , mwi.tint_color                                                         " &
                    "                       , mwi.app_name                                                         " &
                    "                       , mwi.role_specific_flag                                               " &
                    "                   FROM                                                                        " &
                    "                       mob_widget_items            mwi                                         " &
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
                    Items.Mob_Wid_Item_Id = dr("mob_wid_item_id").ToString
                    Items.Wid_Item_Code = dr("wid_item_code").ToString
                    Items.Description = dr("description").ToString
                    Items.Icon_File_Name = dr("icon_file_name").ToString
                    Items.React_Native_Action = dr("action_page").ToString
                    Items.Show_Cobra_Flag = dr("show_cobra_flag").ToString
                    Items.Show_Term_Emp = dr("show_term_emp").ToString
                    Items.Tint_Color = dr("tint_color").ToString
                    Items.App_Name = dr("app_name").ToString
                    Items.Role_Specific_Flag = dr("role_specific_flag").ToString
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
        Private _Mob_Wid_Item_Id As Int32
        Private _Wid_Item_Code As String
        Private _Description As String
        Private _Type As String
        Private _Icon_File_Name As String
        Private _React_Native_Action As String
        Private _Show_Cobra_Flag As String
        Private _Show_Term_Emp As String
        Private _Tint_Color As String
        Private _App_Name As String
        Private _Role_Specific_Flag As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Mob_Wid_Item_Id() As Int32
            Get
                Return Me._Mob_Wid_Item_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Mob_Wid_Item_Id <> value Then
                    Me._Mob_Wid_Item_Id = value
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
        Public Property Show_Cobra_Flag() As String
            Get
                Return Me._Show_Cobra_Flag
            End Get
            Set(ByVal value As String)
                If Me._Show_Cobra_Flag <> value Then
                    Me._Show_Cobra_Flag = value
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
        Public Property Tint_Color() As String
            Get
                Return Me._Tint_Color
            End Get
            Set(ByVal value As String)
                If Me._Tint_Color <> value Then
                    Me._Tint_Color = value
                End If
            End Set
        End Property
        Public Property Role_Specific_Flag() As String
            Get
                Return Me._Role_Specific_Flag
            End Get
            Set(ByVal value As String)
                If Me._Role_Specific_Flag <> value Then
                    Me._Role_Specific_Flag = value
                End If
            End Set
        End Property

        Public Property App_Name() As String
            Get
                Return Me._App_Name
            End Get
            Set(ByVal value As String)
                If Me._App_Name <> value Then
                    Me._App_Name = value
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
                    "                   mwir.mob_wid_item_id                                                        " &
                    "                   , mwir.mob_wid_item_role_id                                                 " &
                    "                   , pr.port_role                                                              " &
                    "                   , pr.description                                                            " &
                    "               FROM                                                                            " &
                    "                   mob_widget_item_roles	    mwir                                            " &
                    "                   JOIN  portal_roles		pr 	ON ( mwir.port_role_id = pr.port_role_id )      " &
                    "               WHERE                                                                           " &
                    "                   mwir.mob_wid_item_id = " & Widget_Item_ID &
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
                    Roles.Mob_Widget_Item_ID = dr("mob_wid_item_id").ToString
                    Roles.Mob_Wid_Item_Role_Id = dr("mob_wid_item_role_id").ToString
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
        Private _Mob_Widget_Item_ID As String
        Private _Mob_Wid_Item_Role_Id As Int32
        Private _Port_Role As String
        Private _Description As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Mob_Widget_Item_ID() As String
            Get
                Return Me._Mob_Widget_Item_ID
            End Get
            Set(ByVal value As String)
                If Me._Mob_Widget_Item_ID <> value Then
                    Me._Mob_Widget_Item_ID = value
                End If
            End Set
        End Property
        Public Property Mob_Wid_Item_Role_Id() As Int32
            Get
                Return Me._Mob_Wid_Item_Role_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Mob_Wid_Item_Role_Id <> value Then
                    Me._Mob_Wid_Item_Role_Id = value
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
                    "                    mwis.mob_wid_item_id                                                        " &
                    "                    , mwis.mob_wid_item_ser_id                                                  " &
                    "                    , a.adm_serv_code                                                           " &
                    "                    , a.description                                                             " &
                    "                FROM                                                                            " &
                    "                    mob_widget_item_services	mwis                                             " &
                    "                    JOIN  admin_services	a 	ON ( mwis.adm_serv_id = a.adm_serv_id )          " &
                    "                WHERE                                                                           " &
                    "                    mwis.mob_wid_item_id =  " & Widget_Item_ID &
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
                    Service.Mob_Wid_Item_ID = dr("mob_wid_item_id").ToString
                    Service.Mob_Wid_Item_Ser_Id = dr("mob_wid_item_ser_id").ToString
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
        Private _Mob_Wid_Item_ID As String
        Private _Mob_Wid_Item_Ser_Id As Int32
        Private _Adm_Serv_Code As String
        Private _Description As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Mob_Wid_Item_ID() As String
            Get
                Return Me._Mob_Wid_Item_ID
            End Get
            Set(ByVal value As String)
                If Me._Mob_Wid_Item_ID <> value Then
                    Me._Mob_Wid_Item_ID = value
                End If
            End Set
        End Property
        Public Property Mob_Wid_Item_Ser_Id() As Int32
            Get
                Return Me._Mob_Wid_Item_Ser_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Mob_Wid_Item_Ser_Id <> value Then
                    Me._Mob_Wid_Item_Ser_Id = value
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
    Public Shared Function AppWidgetItemSave(ByVal mode As String, ByVal rcbAppName As String, ByVal rtbCode As String, ByVal rtbDescription As String, ByVal rtbIconFileName As String,
                                              ByVal rtbReactNativeAction As String,
                                             ByVal cbShowCobraEmp As String, ByVal cbShowTermEmp As String, ByVal tintColor As String, ByVal roleSpecific As String, ByVal wid_item_id As String) As String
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
            cmd = New OracleCommand("mobile_widget_pkg.mng_mob_widget_items", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_WID_ITEM_CODE", OracleType.VarChar, 40).Value = IIf(rtbCode <> "", rtbCode, DBNull.Value)
            cmd.Parameters.Add("P_APP_NAME", OracleType.VarChar, 40).Value = IIf(rcbAppName <> "", rcbAppName, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(rtbDescription <> "", rtbDescription, DBNull.Value)
            cmd.Parameters.Add("P_ICON_FILE_NAME", OracleType.VarChar, 128).Value = IIf(rtbIconFileName <> "", rtbIconFileName, DBNull.Value)
            cmd.Parameters.Add("P_ACTION_PAGE", OracleType.VarChar, 128).Value = IIf(rtbReactNativeAction <> "", rtbReactNativeAction, DBNull.Value)
            cmd.Parameters.Add("P_SHOW_COBRA_FLAG", OracleType.VarChar, 1).Value = IIf(cbShowCobraEmp <> "", cbShowCobraEmp, DBNull.Value)
            cmd.Parameters.Add("P_SHOW_TERM_EMP", OracleType.VarChar, 1).Value = IIf(cbShowTermEmp <> "", cbShowTermEmp, DBNull.Value)
            cmd.Parameters.Add("P_TINT_COLOR", OracleType.VarChar, 20).Value = IIf(tintColor <> "", tintColor, DBNull.Value)
            cmd.Parameters.Add("P_ROLE_SPECIFIC_FLAG", OracleType.VarChar, 20).Value = IIf(roleSpecific <> "", roleSpecific, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            l_wid_item_id = New OracleParameter("P_Mob_WID_ITEM_ID", OracleType.Number, 10)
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
            cmd = New OracleCommand("mobile_widget_pkg.mng_mob_widget_item_role", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(rcbPortRole <> "", rcbPortRole, DBNull.Value)
            cmd.Parameters.Add("P_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(Widget_Item_Id <> "", Widget_Item_Id, DBNull.Value)
            l_wid_item_role_id = New OracleParameter("P_MOB_WID_ITEM_ROLE_ID", OracleType.Number, 10)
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
            cmd = New OracleCommand("mobile_widget_pkg.mng_mob_wid_item_service", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ADM_SERV_ID", OracleType.Number, 10).Value = IIf(rcbPortService <> "", rcbPortService, DBNull.Value)
            cmd.Parameters.Add("P_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(Widget_Item_Id <> "", Widget_Item_Id, DBNull.Value)
            l_wid_item_serv_id = New OracleParameter("P_MOB_WID_ITEM_SER_ID", OracleType.Number, 10)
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
                "       , cn.controller_name        controller_name                     " &
                "        , acn.action_name          action_name                         " &
                "        , acn.act_id               act_id                              " &
                "  FROM                                                                 " &
                "        application_names	        an                                  " &
                "        JOIN controller_names	    cn	ON ( an.app_id = cn.app_id )    " &
                "        JOIN action_names	        acn	ON ( cn.cont_id = acn.cont_id ) " &
                "  WHERE                                                                " &
                "        an.type = 'MVC'                                                " &
                "        AND action_name = 'INDEX'                                      "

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

    'API Usage

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAPIDtls(ByVal rgItemID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of APIConfig)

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
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " act_id ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    "       FROM (                                                      " &
                    "           WITH                                                    " &
                    "              api_usages  AS (                                     " &
                    "               SELECT                                              " &
                    "                 mau.api_act_id            api_act_id,             " &
                    "                 mau.mob_api_usg_id        mob_api_usg_id          " &
                    "              FROM                                                 " &
                    "                 mob_api_usages			mau                     " &
                    "                 WHERE                                             " &
                    "            mau.mob_wid_item_id = :P_MOB_WID_ITEM_ID )             " &
                    "               SELECT                                              " &
                    "                   an.application_name                             " &
                    "                  , cn.controller_name                             " &
                    "                  , acn.action_name                                " &
                    "                  , acn.act_id                                     " &
                    "                  , au.mob_api_usg_id                              " &
                    "               FROM                                                " &
                    "                   api_usages			    au	                    " &
                    "                   JOIN action_names       acn ON ( au.api_act_id = acn.act_id )	            " &
                    "                   JOIN controller_names   cn  ON ( acn.cont_id = cn.cont_id )	                " &
                    "                  JOIN application_names   an  ON ( cn.app_id = an.app_id AND an.type = 'API') " &
                    "          ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(rgItemID = "", DBNull.Value, rgItemID)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_apiConfig = New APIConfig
                l_apiConfig.application_name = dr("application_name").ToString
                l_apiConfig.controller_name = dr("controller_name").ToString
                l_apiConfig.action_name = dr("action_name").ToString
                l_apiConfig.act_id = dr("act_id").ToString
                l_apiConfig.mob_api_usg_id = dr("mob_api_usg_id").ToString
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
        Private _mob_api_usg_id As String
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
        Public Property mob_api_usg_id() As String
            Get
                Return Me._mob_api_usg_id
            End Get
            Set(ByVal value As String)
                If Me._mob_api_usg_id <> value Then
                    Me._mob_api_usg_id = value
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
    Public Shared Function GetAPI(ByVal rgItemID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ApiUsages)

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
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " act_id ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    "       FROM (                                                      " &
                    "           SELECT                                                  " &
                    "               an.application_name                                 " &
                    "               , cn.controller_name                                " &
                    "               , acn.action_name                                   " &
                    "               , acn.act_id                                        " &
                    "           FROM                                                    " &
                    "               application_names 		an                                      " &
                    "               JOIN controller_names 	cn    ON ( an.app_id = cn.app_id )      " &
                    "               JOIN action_names 		acn   ON ( cn.cont_id = acn.cont_id )   " &
                    "           WHERE                                                   " &
                    "               an.type = 'API'                                     " &
                    "               AND an.application_name = 'API_MYORCHR'             " &
                    "               AND NOT EXISTS ( SELECT mau.api_act_id FROM mob_api_usages mau WHERE mau.api_act_id = acn.act_id and mau.mob_wid_item_id = :P_MOB_WID_ITEM_ID )" &
                    "          ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(rgItemID = "", DBNull.Value, rgItemID)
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
            cmd = New OracleCommand("MOBILE_WIDGET_PKG.MNG_MOB_API_USG_XML", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MOB_API_USG_XML", OracleType.Clob).Value = IIf(APIXML <> "", APIXML, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            api_usg_id = New OracleParameter("P_MOB_API_USG_ID", OracleType.Number, 10)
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

    'Item Usage
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetItemUsages(ByVal itemID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ItemUsgConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ItemUsgConfig As ItemUsgConfig
        Dim ItemUsgConfigList As New System.Collections.Generic.List(Of ItemUsgConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ItemUsgConfig = New ItemUsgConfig
            l_ItemUsgConfig.ErrMsg = "Session Expired"
            ItemUsgConfigList.Add(l_ItemUsgConfig)
            Return ItemUsgConfigList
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
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "wid_item_code", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    " FROM (     Select                                                 " &
                    "       mwi.wid_item_code                                           " &
                    "       , mwu.mob_wid_usg_id                                        " &
                    " FROM                                                              " &
                    "	    mob_widget_usages	    mwu                                 " &
                    "	    JOIN mob_widget_items    mwi	On ( mwu.called_mob_wid_item_id = mwi.mob_wid_item_id )         " &
                    " WHERE                                                             " &
                    "mwu.calling_mob_wid_item_id = :P_CALLING_MOB_WID_ITEM_ID           " &
                    "           ) q " & l_filterExpression.ToUpper &
                    "    ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_CALLING_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(itemID <> "", itemID, DBNull.Value)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_ItemUsgConfig = New ItemUsgConfig
                l_ItemUsgConfig.wid_item_code = dr("wid_item_code").ToString
                l_ItemUsgConfig.mob_wid_usg_id = dr("mob_wid_usg_id").ToString
                l_ItemUsgConfig.RowCount = dr("rows_count").ToString
                l_ItemUsgConfig.ErrMsg = "SUCCESS"
                ItemUsgConfigList.Add(l_ItemUsgConfig)
            Next
        Catch ex As Exception
            l_ItemUsgConfig = New ItemUsgConfig
            l_ItemUsgConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ItemUsgConfigList
    End Function
    Public Class ItemUsgConfig
        Private _wid_item_code As String
        Private _mob_wid_usg_id As String
        Private _RowCount As String
        Private _ErrMsg As String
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
        Public Property mob_wid_usg_id() As String
            Get
                Return Me._mob_wid_usg_id
            End Get
            Set(ByVal value As String)
                If Me._mob_wid_usg_id <> value Then
                    Me._mob_wid_usg_id = value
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
    Public Shared Function InsertUpdDelControllerUsage(ByVal itemUsgID As String, ByVal callingitemID As String, ByVal calleditemID As String, ByVal mode As String) As String

        Dim errMsg, con_usg_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("MOBILE_WIDGET_PKG.MNG_MOB_WID_USAGES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CALLING_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(callingitemID <> "", callingitemID, DBNull.Value)
            cmd.Parameters.Add("P_CALLED_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = IIf(calleditemID <> "", calleditemID, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            con_usg_id = New OracleParameter("P_MOB_WID_USG_ID", OracleType.Number, 10)
            con_usg_id.Direction = ParameterDirection.InputOutput
            con_usg_id.Value = IIf(itemUsgID <> "", itemUsgID, DBNull.Value)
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
    Public Shared Function GetItemUsagesName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_ConnStr As New ConnString
        Dim query As String

        query = "       SELECT                                                      " &
                    "            mwi.wid_item_code                                      " &
                    "           , mwi.mob_wid_item_id		called_mob_wid_item_id      " &
                    "       FROM                                                        " &
                    "	        mob_widget_items	mwi                                 " &
                    "       WHERE                                                       " &
                    "            mwi.mob_wid_item_id NOT IN ( :P_MOB_WID_ITEM_ID  )     " &
                    "            AND NOT EXISTS (SELECT 1 FROM mob_widget_usages mwu WHERE mwu.calling_mob_wid_item_id = ( :P_CALLING_MOB_WID_ITEM_ID ) AND mwi.mob_wid_item_id = mwu.called_mob_wid_item_id )   " &
                    "           ORDER BY   " &
                    "           mwi.wid_item_code"

        Dim con As New OracleConnection
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daRole As New OracleDataAdapter(cmd)
        Dim dtRole As New DataTable()
        cmd.Parameters.Add("P_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = context("Mob_Wid_Item_Id").ToString
        cmd.Parameters.Add("P_CALLING_MOB_WID_ITEM_ID", OracleType.Number, 10).Value = context("Mob_Wid_Item_Id").ToString
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)()
            con.Open()
            daRole.Fill(dtRole)
            For Each dtRow As DataRow In dtRole.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("wid_item_code").ToString()
                itemData.Value = dtRow("called_mob_wid_item_id").ToString()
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
