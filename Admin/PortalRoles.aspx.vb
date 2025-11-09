''=======================================================================================================
''
'    Who              When            Purpose
''--------            -------         ------
'' Ashok              04-16-2015       Initial
'' Ramsekar           16-Sep-2015      Added OnClientKeyPressing for ComboBox 
''
''Malathy             07-Oct-2015      Changed AdminModel to AdminPortalModel

'' Sethu               11-Nov_2015    Ititiated Filter function
'' Palani R           29-Jun-2016       Revisit
''
'' kavitha M H        29-Oct-2018       Added a RadCombobox(rcbFtApplicationName) in Application column for filtering.
''
'' Divyaeswari R      01-Mar-2021       Added Show In BO? column in rgRoles.
''
'' Ragavi M           23-Apr-2024       Added Applicable of Level 0,1,2,3,4 ? columns in rgRoles.
'' 
'' Ragavi M           29-Apr-2024       Added RadGrid(rgMenu,rgWidget), RadTreeView(rtvPortalMenuTree,rtvWidgetTree).
'' 
'' Ragavi M           07-May-2024       Added Scroll on RadTreeView(rtvPortalMenuListTree,rtvWidgetListTree).
''=======================================================================================================
'' Grid Used
'' 1.rgRoles        - EntityDataSource    - edsRole, 
''                  
''=======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Admin_PortalRoles
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Port_role As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsRole.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgRoles.MasterTableView.GetColumn("PORT_ROLE").CurrentFilterValue = "" Then
            rgRoles.MasterTableView.GetColumn("PORT_ROLE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRoles.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRoles.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgRoles_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRoles.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Port_role = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_ROLE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Port_role = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgRoles.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRoles.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Then
            edsRole.InsertParameters("SHOW_IN_BO_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbShowInBOFlag"), CheckBox).Checked, "Y", "N")
            edsRole.InsertParameters("APPLICABLE_LEVEL00").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel0"), CheckBox).Checked, "Y", "N")
            edsRole.InsertParameters("APPLICABLE_LEVEL01").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel1"), CheckBox).Checked, "Y", "N")
            edsRole.InsertParameters("APPLICABLE_LEVEL02").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel2"), CheckBox).Checked, "Y", "N")
            edsRole.InsertParameters("APPLICABLE_LEVEL03").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel3"), CheckBox).Checked, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsRole.UpdateParameters("SHOW_IN_BO_FLAG").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbShowInBOFlag"), CheckBox).Checked, "Y", "N")
            edsRole.UpdateParameters("APPLICABLE_LEVEL00").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel0"), CheckBox).Checked, "Y", "N")
            edsRole.UpdateParameters("APPLICABLE_LEVEL01").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel1"), CheckBox).Checked, "Y", "N")
            edsRole.UpdateParameters("APPLICABLE_LEVEL02").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel2"), CheckBox).Checked, "Y", "N")
            edsRole.UpdateParameters("APPLICABLE_LEVEL03").DefaultValue = IIf(DirectCast(e.Item.FindControl("cbApplicableLevel3"), CheckBox).Checked, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgRoles.AllowFilteringByColumn = True
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgRoles.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRoles.AllowFilteringByColumn = False
            PortRoleClearFilter(rgRoles)
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgRoles.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PortRoleClearFilter(rgRoles)
            rgRoles.Rebind()
            rgRoles.AllowFilteringByColumn = True
        End If

        If e.CommandName = "InitInsert" Then
            rgRoles.AllowFilteringByColumn = False
            PortRoleClearFilter(rgRoles)
            rgRoles.Rebind()
        End If
    End Sub

    Protected Sub PortRoleClearFilter(ByVal filtergrid As RadGrid)
        For Each PortRoleCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PortRoleCol Is GridTemplateColumn Then
                Dim PortRoleClumn As GridTemplateColumn = TryCast(PortRoleCol, GridTemplateColumn)
                PortRoleClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgRoles_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRoles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgRoles.EditIndexes.Count > 0 Or rgRoles.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("MenuEditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("MenuDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Portal Role : " + DataBinder.Eval(e.Item.DataItem, "PORT_ROLE").ToString
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAdmRoleShwFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAdmRoleClrFiltr"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkAdmRoleShwFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAdmRoleClrFiltr"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRoles.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PORT_ROLE").FindControl("rtbRole"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRoles.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PORT_ROLE").FindControl("rtbRole"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgRoles_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRoles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRoles_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRoles.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRoles_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRoles.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsRole_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRole.Inserted
        If e.Exception Is Nothing Then
            l_Port_role = TryCast(e.Entity, AdminPortalModel.PORTAL_ROLES).PORT_ROLE_ID
        End If
    End Sub

    Protected Sub edsRole_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsRole.Inserting
        Dim l_port_role = TryCast(e.Entity, AdminPortalModel.PORTAL_ROLES)
        If l_port_role IsNot Nothing Then
            l_port_role.PORT_ROLE = l_port_role.PORT_ROLE.Trim
        End If
    End Sub

    Protected Sub edsRole_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRole.Selecting
        If rgRoles.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRoles, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsRole_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRole.Updated
        If e.Exception Is Nothing Then
            l_Port_role = TryCast(e.Entity, AdminPortalModel.PORTAL_ROLES).PORT_ROLE_ID
        End If
    End Sub

    Protected Sub edsRole_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsRole.Updating
        Dim l_port_role = TryCast(e.Entity, AdminPortalModel.PORTAL_ROLES)
        If l_port_role IsNot Nothing Then
            l_port_role.PORT_ROLE = l_port_role.PORT_ROLE.Trim
        End If
    End Sub

    Protected Sub rgRoles_PreRender(sender As Object, e As System.EventArgs) Handles rgRoles.PreRender
        If l_Port_role = "" Then
            If rgRoles.MasterTableView.Items.Count <> 0 And rgRoles.MasterTableView.IsItemInserted <> True Then
                If rgRoles.SelectedIndexes.Count = 0 And rgRoles.EditIndexes.Count = 0 Then
                    rgRoles.SelectedIndexes.Add(0)
                    rgRoles.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgRoles.MasterTableView.FindItemByKeyValue("PORT_ROLE_ID", Convert.ToInt32(l_Port_role)) IsNot Nothing Then
                rgRoles.MasterTableView.FindItemByKeyValue("PORT_ROLE_ID", Convert.ToInt32(l_Port_role)).Selected = True
            End If
        End If

        If rgRoles.AllowFilteringByColumn Then
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRoles.AllowFilteringByColumn Then
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmRoleClrFiltr"), LinkButton).Visible = False
        End If

    End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortalMenu(ByVal portroleID As String, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PortalMenuConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_portalmenuConfig As PortalMenuConfig
        Dim portalMenuConfigList As New System.Collections.Generic.List(Of PortalMenuConfig)
        Dim da As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_portalmenuConfig = New PortalMenuConfig
            l_portalmenuConfig.ErrMsg = "Session Expired"
            portalMenuConfigList.Add(l_portalmenuConfig)
            Return portalMenuConfigList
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
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " disp_seq ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    " FROM (                                                            " &
                    "       SELECT                                                      " &
                    "                 pm.port_menu_id                                   " &
                    "               , pmr.port_role_menu_id                             " &
                    "               , pm.parent_port_menu_id                            " &
                    "               , pm.menu_name                                      " &
                    "               , pm.description menu_desc                          " &
                    "               , pm1.description parent_desc                       " &
                    "               , pm.menu_action                                    " &
                    "               , pm.disp_seq                                       " &
                    "       FROM                                                        " &
                    "	        portal_roles                 pr                         " &
                    "           JOIN portal_menu_roles       pmr    ON ( pr.port_role_id = pmr.port_role_id AND pr.port_role_id = :P_PORT_ROLE_ID )     " &
                    "           JOIN portal_menu  		     pm     ON ( pmr.port_menu_id = pm.port_menu_id )       " &
                    "           LEFT JOIN portal_menu  		 pm1    ON ( pm.parent_port_menu_id  = pm1.port_menu_id )       " &
                    "           ORDER BY        pm.disp_seq                                                     " &
                    "           ) q " & l_filterExpression.ToUpper &
                    "    ) "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number).Value = IIf(portroleID <> "", portroleID, DBNull.Value)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_portalmenuConfig = New PortalMenuConfig
                l_portalmenuConfig.menu_name = dr("menu_name").ToString
                l_portalmenuConfig.menu_desc = dr("menu_desc").ToString
                l_portalmenuConfig.parent_desc = dr("parent_desc").ToString
                l_portalmenuConfig.disp_seq = dr("disp_seq").ToString
                l_portalmenuConfig.port_role_menu_id = dr("port_role_menu_id").ToString
                l_portalmenuConfig.ErrMsg = "SUCCESS"
                portalMenuConfigList.Add(l_portalmenuConfig)
            Next
        Catch ex As Exception
            l_portalmenuConfig = New PortalMenuConfig
            l_portalmenuConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return portalMenuConfigList
    End Function

    Public Class PortalMenuConfig
        Private _menu_name As String
        Private _menu_desc As String
        Private _parent_desc As String
        Private _disp_seq As String
        Private _port_role_menu_id As String
        Private _ErrMsg As String
        Public Property menu_name() As String
            Get
                Return Me._menu_name
            End Get
            Set(ByVal value As String)
                If Me._menu_name <> value Then
                    Me._menu_name = value
                End If
            End Set
        End Property
        Public Property menu_desc() As String
            Get
                Return Me._menu_desc
            End Get
            Set(ByVal value As String)
                If Me._menu_desc <> value Then
                    Me._menu_desc = value
                End If
            End Set
        End Property
        Public Property parent_desc() As String
            Get
                Return Me._parent_desc
            End Get
            Set(ByVal value As String)
                If Me._parent_desc <> value Then
                    Me._parent_desc = value
                End If
            End Set
        End Property
        Public Property port_role_menu_id() As String
            Get
                Return Me._port_role_menu_id
            End Get
            Set(ByVal value As String)
                If Me._port_role_menu_id <> value Then
                    Me._port_role_menu_id = value
                End If
            End Set
        End Property

        Public Property disp_seq() As String
            Get
                Return Me._disp_seq
            End Get
            Set(ByVal value As String)
                If Me._disp_seq <> value Then
                    Me._disp_seq = value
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
    Public Shared Function GetWidget(ByVal portroleID As String, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of WidgetConfig)

        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_WidgetConfig As WidgetConfig
        Dim WidgetConfigList As New System.Collections.Generic.List(Of WidgetConfig)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_WidgetConfig = New WidgetConfig
            l_WidgetConfig.ErrMsg = "Session Expired"
            WidgetConfigList.Add(l_WidgetConfig)
            Return WidgetConfigList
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
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, " item_desc ", sortExpressions)
        Try
            query = " SELECT * FROM (                                                   " &
                    "       SELECT                                                      " &
                    "           q.*                                                     " &
                    "           , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum    " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count        " &
                    " FROM (                                                            " &
                    "       SELECT                                                      " &
                    "            wir.wid_item_role_id                                   " &
                    "           ,wi.wid_item_code                                       " &
                    "           ,wi.description item_desc                               " &
                    "           ,wc.description con_desc                                " &
                    "           , wci.display_seq                                       " &
                    "       FROM                                                        " &
                    "	        portal_roles                    pr                      " &
                    "           JOIN widget_item_roles          wir     ON ( pr.port_role_id = wir.port_role_id AND pr.port_role_id = :P_PORT_ROLE_ID )     " &
                    "           JOIN widget_items               wi      ON ( wir.wid_item_id = wi.wid_item_id )    " &
                    "           JOIN widget_container_items     wci     ON ( wi.wid_item_id = wci.wid_item_id )    " &
                    "           JOIN widget_containers          wc      ON ( wci.wid_con_id = wc.wid_con_id )      " &
                    "           ORDER BY        wi.description                                                     " &
                    "           ) q " & l_filterExpression.ToUpper &
                    "    ) "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number).Value = IIf(portroleID <> "", portroleID, DBNull.Value)
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_WidgetConfig = New WidgetConfig
                l_WidgetConfig.wid_item_role_id = dr("wid_item_role_id").ToString
                l_WidgetConfig.wid_item_code = dr("wid_item_code").ToString
                l_WidgetConfig.item_desc = dr("item_desc").ToString
                l_WidgetConfig.con_desc = dr("con_desc").ToString
                l_WidgetConfig.display_seq = dr("display_seq").ToString
                l_WidgetConfig.ErrMsg = "SUCCESS"
                WidgetConfigList.Add(l_WidgetConfig)
            Next
        Catch ex As Exception
            l_WidgetConfig = New WidgetConfig
            l_WidgetConfig.ErrMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return WidgetConfigList
    End Function

    Public Class WidgetConfig
        Private _wid_item_role_id As String
        Private _wid_item_code As String
        Private _item_desc As String
        Private _con_desc As String
        Private _display_seq As String
        Private _ErrMsg As String
        Public Property wid_item_role_id() As String
            Get
                Return Me._wid_item_role_id
            End Get
            Set(ByVal value As String)
                If Me._wid_item_role_id <> value Then
                    Me._wid_item_role_id = value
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
        Public Property item_desc() As String
            Get
                Return Me._item_desc
            End Get
            Set(ByVal value As String)
                If Me._item_desc <> value Then
                    Me._item_desc = value
                End If
            End Set
        End Property
        Public Property con_desc() As String
            Get
                Return Me._con_desc
            End Get
            Set(ByVal value As String)
                If Me._con_desc <> value Then
                    Me._con_desc = value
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
    Public Shared Function GetPrvPortalMenuTree(ByVal portRoleID As String) As List(Of PreviewPortalMenu)
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim dataList As New List(Of PreviewPortalMenu)()
        Dim GetPrvPortalMenutreeview As New System.Collections.Generic.List(Of PreviewPortalMenu)
        Dim dsPrvPMTree As New DataSet()
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dtPrvPMTree As New DataTable()

        query = " WITH cli_super_roles AS                           " &
                "    (                                              " &
                "   SELECT                                          " &
                "                pm.*                               " &
                " FROM                                              " &
                "           portal_roles                     pr		" &
                "          JOIN portal_menu_roles           pmr  ON  ( pr.port_role_id = pmr.port_role_id )	" &
                "          JOIN portal_menu                 pm   ON  ( pmr.port_menu_id = pm.port_menu_id )	" &
                "  WHERE			                                " &
                "           pr.port_role_id = :P_PORT_ROLE_ID	    " &
                "  )	                                            " &
                " SELECT	                                        " &
                "           LEVEL	                                " &
                "         , pm.port_menu_id	                        " &
                "         , pm.menu_name	                        " &
                "        , pm.description	                        " &
                "        , pm.disp_seq	                            " &
                "        , pm.parent_port_menu_id	                " &
                "        , pm.description          disp_menu	    " &
                " FROM	                                            " &
                "                portal_menu       pm	            " &
                " WHERE	                                            " &
                "               EXISTS ( SELECT 1 FROM cli_super_roles WHERE port_menu_id = pm.port_menu_id )	" &
                " CONNECT BY PRIOR	                                " &
                "    pm.port_menu_id = pm.parent_port_menu_id	    " &
                " START WITH	                                    " &
                "         pm.parent_port_menu_id IS NULL		    " &
                " ORDER SIBLINGS BY	                                " &
                "            pm.disp_seq"

        Try
            con.Open()
            Dim daPrvTree As New OracleDataAdapter()
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(portRoleID <> "", portRoleID, DBNull.Value)
            daPrvTree.SelectCommand = cmd
            daPrvTree.Fill(dsPrvPMTree)
            If dsPrvPMTree.Tables(0).Rows.Count > 0 Then
                For Each drPrvPMTree As DataRow In dsPrvPMTree.Tables(0).Rows
                    Dim l_PrvPMTree As New PreviewPortalMenu
                    l_PrvPMTree = New PreviewPortalMenu
                    l_PrvPMTree.port_menu_id = drPrvPMTree("port_menu_id")
                    l_PrvPMTree.menu_name = drPrvPMTree("menu_name").ToString
                    If drPrvPMTree("parent_port_menu_id").ToString <> "" Then
                        l_PrvPMTree.parent_port_menu_id = drPrvPMTree("parent_port_menu_id").ToString
                    Else
                        l_PrvPMTree.parent_port_menu_id = DBNull.Value.ToString
                    End If
                    l_PrvPMTree.description = drPrvPMTree("description").ToString

                    l_PrvPMTree.ErrMsg = "SUCCESS"
                    GetPrvPortalMenutreeview.Add(l_PrvPMTree)
                Next
            Else
                Dim l_PrvPMTree As New PreviewPortalMenu
                l_PrvPMTree.ErrMsg = "No Records Found."
                GetPrvPortalMenutreeview.Add(l_PrvPMTree)
            End If
        Catch ex As Exception
            Dim l_PrvPMTree As New PreviewPortalMenu
            l_PrvPMTree.ErrMsg = ex.Message.ToString
            GetPrvPortalMenutreeview.Add(l_PrvPMTree)
        Finally
            dtPrvPMTree.Dispose()
            con.Close()
        End Try
        Return GetPrvPortalMenutreeview
    End Function

    Public Class PreviewPortalMenu
        Private _port_menu_id As Int32
        Private _menu_name As String
        Private _parent_port_menu_id As String
        Private _description As String
        Private _ErrMsg As String

        Public Property port_menu_id() As Int32
            Get
                Return Me._port_menu_id
            End Get
            Set(ByVal value As Int32)
                If Me._port_menu_id <> value Then
                    Me._port_menu_id = value
                End If
            End Set
        End Property

        Public Property menu_name() As String
            Get
                Return Me._menu_name
            End Get
            Set(ByVal value As String)
                If Me._menu_name <> value Then
                    Me._menu_name = value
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
        Public Property parent_port_menu_id() As String
            Get
                Return Me._parent_port_menu_id
            End Get
            Set(ByVal value As String)
                If Me._parent_port_menu_id <> value Then
                    Me._parent_port_menu_id = value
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
    Public Shared Function GetPrvWidgetTree(ByVal portRoleID As String) As List(Of PreviewWidgetTree)
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim dataList As New List(Of PreviewWidgetTree)()
        Dim PrvWidgetTree As New System.Collections.Generic.List(Of PreviewWidgetTree)
        Dim dsPrvWTree As New DataSet()
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dtPrvWTree As New DataTable()

        query = "   SELECT                                                  " &
                "             wc.wid_con_id				wid_con_id		    " &
                "           , wc.description      		cont_desc			" &
                "           , wi.wid_item_id		    wid_item_id			" &
                "           , wi.description     		item_desc			" &
                "   FROM         											" &
                "           portal_roles                    pr              " &
                "           JOIN widget_item_roles          wir  ON  ( pr.port_role_id = wir.port_role_id )    " &
                "           JOIN widget_items               wi   ON  ( wir.wid_item_id = wi.wid_item_id )      " &
                "           JOIN widget_container_items     wci  ON  ( wi.wid_item_id = wci.wid_item_id )      " &
                "           JOIN widget_containers          wc   ON  ( wci.wid_con_id = wc.wid_con_id )        " &
                "  WHERE                                    " &
                "      pr.port_role_id = :P_PORT_ROLE_ID    " &
                "  ORDER BY                                 " &
                "                   wc.display_seq          " &
                "                 , wc.description          " &
                "                 , wci.display_seq         " &
                "                 , wi.description "


        Try
            con.Open()
            Dim daPrvWTree As New OracleDataAdapter()
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(portRoleID <> "", portRoleID, DBNull.Value)
            daPrvWTree.SelectCommand = cmd
            daPrvWTree.Fill(dsPrvWTree)
            If dsPrvWTree.Tables(0).Rows.Count > 0 Then
                For Each drPrvWTree As DataRow In dsPrvWTree.Tables(0).Rows
                    Dim l_PrvWTree As New PreviewWidgetTree
                    l_PrvWTree = New PreviewWidgetTree
                    l_PrvWTree.cont_desc = drPrvWTree("cont_desc").ToString
                    l_PrvWTree.wid_con_id = drPrvWTree("wid_con_id")
                    l_PrvWTree.wid_item_id = drPrvWTree("wid_item_id")
                    l_PrvWTree.item_desc = drPrvWTree("item_desc").ToString

                    l_PrvWTree.ErrMsg = "SUCCESS"
                    PrvWidgetTree.Add(l_PrvWTree)
                Next
            Else
                Dim l_PrvWTree As New PreviewWidgetTree
                l_PrvWTree.ErrMsg = "No Records Found."
                PrvWidgetTree.Add(l_PrvWTree)
            End If
        Catch ex As Exception
            Dim l_PrvWTree As New PreviewWidgetTree
            l_PrvWTree.ErrMsg = ex.Message.ToString
            PrvWidgetTree.Add(l_PrvWTree)
        Finally
            dtPrvWTree.Dispose()
            con.Close()
        End Try
        Return PrvWidgetTree
    End Function
    Public Class PreviewWidgetTree
        Private _cont_desc As String
        Private _wid_con_id As Int32
        Private _wid_item_id As Int32
        Private _item_desc As String
        Private _rows_count As String
        Private _errMsg As String


        Public Property cont_desc() As String
            Get
                Return Me._cont_desc
            End Get
            Set(ByVal value As String)
                If Me._cont_desc <> value Then
                    Me._cont_desc = value
                End If
            End Set
        End Property

        Public Property wid_item_id() As Int32
            Get
                Return Me._wid_item_id
            End Get
            Set(ByVal value As Int32)
                If Me._wid_item_id <> value Then
                    Me._wid_item_id = value
                End If
            End Set
        End Property
        Public Property wid_con_id() As Int32
            Get
                Return Me._wid_con_id
            End Get
            Set(ByVal value As Int32)
                If Me._wid_con_id <> value Then
                    Me._wid_con_id = value
                End If
            End Set
        End Property

        Public Property item_desc() As String
            Get
                Return Me._item_desc
            End Get
            Set(ByVal value As String)
                If Me._item_desc <> value Then
                    Me._item_desc = value
                End If
            End Set
        End Property



        Public Property RowCount() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property


    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortalMenuTreeList(ByVal portRoleID As String) As List(Of PortalMenuTreeList)
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim dataList As New List(Of PortalMenuTreeList)()
        Dim GetPortalMenutreeview As New System.Collections.Generic.List(Of PortalMenuTreeList)
        Dim dsPMTreeList As New DataSet()
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dtPMTreeList As New DataTable()

        query = " WITH cli_super_roles AS                           " &
                "    (                                              " &
                "   SELECT                                          " &
                "                pm.*                               " &
                " FROM                                              " &
                "           portal_roles                     pr		" &
                "          JOIN portal_menu_roles           pmr  ON  ( pr.port_role_id = pmr.port_role_id )	" &
                "          JOIN portal_menu                 pm   ON  ( pmr.port_menu_id = pm.port_menu_id )	" &
                "  WHERE			                                " &
                "           pr.port_role_id = :P_PORT_ROLE_ID	    " &
                "  AND                                              " &
                "  (                                                " &
                "    (                                              " &
                            " SELECT	                            " &
                            "       COUNT(*)	                    " &
                            "  FROM	                                " &
                            "       portal_menu	                    " &
                            "  WHERE		                        " &
                            "       parent_port_menu_id = pm.port_menu_id	" &
                            ") = 		                            " &
                            "  (			                        " &
                            "   SELECT	                            " &
                            "       COUNT(*)	                    " &
                            " FROM		                            " &
                            "       portal_menu_roles		        " &
                            " WHERE		                            " &
                            "       port_role_id = : P_PORT_ROLE_ID	" &
                            " AND port_menu_id IN (	                " &
                            "      SELECT				            " &
                            "          nvl( port_menu_id, 0 )		" &
                            "      FROM		                        " &
                            "          portal_menu	                " &
                            "     WHERE		                        " &
                            "       parent_port_menu_id = pm.port_menu_id ) 	" &
                            "    ) 	                                " &
                            "  )	                                " &
                "  )	                                            " &
                " SELECT	                                        " &
                "           LEVEL	                                " &
                "         , pm.port_menu_id	                        " &
                "         , pm.menu_name	                        " &
                "        , pm.description	                        " &
                "        , pm.disp_seq	                            " &
                "        , pm.parent_port_menu_id	                " &
                "        , pm.description          disp_menu	    " &
                " FROM	                                            " &
                "                portal_menu       pm	            " &
                " WHERE	                                            " &
                "               NOT EXISTS ( SELECT 1 FROM cli_super_roles WHERE port_menu_id = pm.port_menu_id )	" &
                " CONNECT BY PRIOR	                                " &
                "    pm.port_menu_id = pm.parent_port_menu_id	    " &
                " START WITH	                                    " &
                "         pm.parent_port_menu_id IS NULL		    " &
                " ORDER SIBLINGS BY	                                " &
                "            pm.disp_seq"

        Try
            con.Open()
            Dim daPMTreeList As New OracleDataAdapter()
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(portRoleID <> "", portRoleID, DBNull.Value)
            daPMTreeList.SelectCommand = cmd
            daPMTreeList.Fill(dsPMTreeList)
            If dsPMTreeList.Tables(0).Rows.Count > 0 Then
                For Each drPMTreeList As DataRow In dsPMTreeList.Tables(0).Rows
                    Dim l_PMTreeList As New PortalMenuTreeList
                    l_PMTreeList = New PortalMenuTreeList
                    l_PMTreeList.port_menu_id = drPMTreeList("port_menu_id")
                    l_PMTreeList.menu_name = drPMTreeList("menu_name").ToString
                    If drPMTreeList("parent_port_menu_id").ToString <> "" Then
                        l_PMTreeList.parent_port_menu_id = drPMTreeList("parent_port_menu_id").ToString
                    Else
                        l_PMTreeList.parent_port_menu_id = DBNull.Value.ToString
                    End If
                    'l_RepLoc.parent_port_menu_id = drRepLoc("parent_port_menu_id")
                    l_PMTreeList.description = drPMTreeList("description").ToString

                    l_PMTreeList.ErrMsg = "SUCCESS"
                    GetPortalMenutreeview.Add(l_PMTreeList)
                Next
            Else
                Dim l_PMTreeList As New PortalMenuTreeList
                l_PMTreeList.ErrMsg = "No Records Found."
                GetPortalMenutreeview.Add(l_PMTreeList)
            End If
        Catch ex As Exception
            Dim l_PMTreeList As New PortalMenuTreeList
            l_PMTreeList.ErrMsg = ex.Message.ToString
            GetPortalMenutreeview.Add(l_PMTreeList)
        Finally
            dtPMTreeList.Dispose()
            con.Close()
        End Try
        Return GetPortalMenutreeview
    End Function

    Public Class PortalMenuTreeList
        Private _port_menu_id As Int32
        Private _menu_name As String
        Private _parent_port_menu_id As String
        Private _description As String
        Private _ErrMsg As String

        Public Property port_menu_id() As Int32
            Get
                Return Me._port_menu_id
            End Get
            Set(ByVal value As Int32)
                If Me._port_menu_id <> value Then
                    Me._port_menu_id = value
                End If
            End Set
        End Property

        Public Property menu_name() As String
            Get
                Return Me._menu_name
            End Get
            Set(ByVal value As String)
                If Me._menu_name <> value Then
                    Me._menu_name = value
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
        Public Property parent_port_menu_id() As String
            Get
                Return Me._parent_port_menu_id
            End Get
            Set(ByVal value As String)
                If Me._parent_port_menu_id <> value Then
                    Me._parent_port_menu_id = value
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
    Public Shared Function InsertDelPortalMenu(ByVal checkedNodesValue As String, ByVal portroleID As String, ByVal portmenuID As String, ByVal mode As String) As String

        Dim errMsg, port_menu_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("BACKSTAGE_PORT_ROLE_PKG.MNG_PORTAL_MENU_ROLES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_PORT_MENU_ID_LIST", OracleType.VarChar, 60).Value = checkedNodesValue
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number).Value = IIf(portroleID <> "", portroleID, DBNull.Value)
            cmd.Parameters.Add("P_PORT_ROLE_MENU_ID", OracleType.Number, 10).Value = IIf(portmenuID <> "", portmenuID, DBNull.Value)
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
    Public Shared Function GetWidgetTreeList(ByVal portRoleID As String, ByVal applicationname As String) As List(Of WidgetTreeList)
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim dataList As New List(Of WidgetTreeList)()
        Dim WidgetTreeList As New System.Collections.Generic.List(Of WidgetTreeList)
        Dim dsWTreeList As New DataSet()
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dtWTreeList As New DataTable()
        Dim appName As String = ""

        query = "   SELECT                                                  " &
                "             wc.wid_con_id				wid_con_id		    " &
                "           , wc.description      		cont_desc			" &
                "           , wi.wid_item_id		    wid_item_id			" &
                "           , wi.description     		item_desc			" &
                "   FROM         											" &
                "           widget_items                    wi              " &
                "           JOIN widget_container_items     wci  ON  ( wi.wid_item_id = wci.wid_item_id )    " &
                "           JOIN widget_containers          wc   ON  ( wci.wid_con_id = wc.wid_con_id )      " &
                "   WHERE                                                   " &
                "           NOT EXISTS ( SELECT                             " &
                "           1                                               " &
                "           FROM                                            " &
                "           portal_roles                    pr              " &
                "           JOIN widget_item_roles          wir  ON  ( pr.port_role_id = wir.port_role_id )  " &
                "  WHERE                                    " &
                "      wi.wid_item_id = wir.wid_item_id AND pr.port_role_id = :P_PORT_ROLE_ID )    " &
                "  ORDER BY                                 " &
                "                   wc.display_seq          " &
                "                 , wc.description          " &
                "                 , wci.display_seq         " &
                "                 , wi.description "


        Try
            con.Open()
            Dim daWTreeList As New OracleDataAdapter()
            Dim cmd As New OracleCommand(query, con)
            'cmd.Parameters.Add("P_APPLICATION_NAME", OracleType.VarChar, 40).Value = IIf(applicationname <> "", applicationname, DBNull.Value)
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(portRoleID <> "", portRoleID, DBNull.Value)
            daWTreeList.SelectCommand = cmd
            daWTreeList.Fill(dsWTreeList)
            If dsWTreeList.Tables(0).Rows.Count > 0 Then
                For Each drWTreeList As DataRow In dsWTreeList.Tables(0).Rows
                    Dim l_WTreeList As New WidgetTreeList
                    l_WTreeList = New WidgetTreeList
                    l_WTreeList.cont_desc = drWTreeList("cont_desc").ToString
                    l_WTreeList.wid_con_id = drWTreeList("wid_con_id")
                    l_WTreeList.wid_item_id = drWTreeList("wid_item_id")
                    l_WTreeList.item_desc = drWTreeList("item_desc").ToString

                    l_WTreeList.ErrMsg = "SUCCESS"
                    WidgetTreeList.Add(l_WTreeList)
                Next
            Else
                Dim l_WTreeList As New WidgetTreeList
                l_WTreeList.ErrMsg = "No Records Found."
                WidgetTreeList.Add(l_WTreeList)
            End If
        Catch ex As Exception
            Dim l_WTreeList As New WidgetTreeList
            l_WTreeList.ErrMsg = ex.Message.ToString
            WidgetTreeList.Add(l_WTreeList)
        Finally
            dtWTreeList.Dispose()
            con.Close()
        End Try
        Return WidgetTreeList
    End Function
    Public Class WidgetTreeList
        Private _cont_desc As String
        Private _wid_con_id As Int32
        Private _wid_item_id As Int32
        Private _item_desc As String
        Private _rows_count As String
        Private _errMsg As String


        Public Property cont_desc() As String
            Get
                Return Me._cont_desc
            End Get
            Set(ByVal value As String)
                If Me._cont_desc <> value Then
                    Me._cont_desc = value
                End If
            End Set
        End Property

        Public Property wid_item_id() As Int32
            Get
                Return Me._wid_item_id
            End Get
            Set(ByVal value As Int32)
                If Me._wid_item_id <> value Then
                    Me._wid_item_id = value
                End If
            End Set
        End Property
        Public Property wid_con_id() As Int32
            Get
                Return Me._wid_con_id
            End Get
            Set(ByVal value As Int32)
                If Me._wid_con_id <> value Then
                    Me._wid_con_id = value
                End If
            End Set
        End Property

        Public Property item_desc() As String
            Get
                Return Me._item_desc
            End Get
            Set(ByVal value As String)
                If Me._item_desc <> value Then
                    Me._item_desc = value
                End If
            End Set
        End Property



        Public Property RowCount() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property


    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertDelWidget(ByVal mode As String, ByVal widItemIDList As String, ByVal portroleID As String, ByVal widItemRoleID As String) As String

        Dim errMsg, port_menu_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"

        Try
            con.Open()
            cmd = New OracleCommand("BACKSTAGE_PORT_ROLE_PKG.MNG_WIDGET_ITEM_ROLES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_WID_ITEM_ID_LIST", OracleType.VarChar, 60).Value = widItemIDList
            cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number).Value = IIf(portroleID <> "", portroleID, DBNull.Value)
            cmd.Parameters.Add("P_WID_ITEM_ROLE_ID", OracleType.Number, 10).Value = IIf(widItemRoleID <> "", widItemRoleID, DBNull.Value)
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
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub


End Class
