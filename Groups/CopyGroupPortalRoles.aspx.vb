'' ============================================================================================
''
'' Purpose : To Copy Group Portal Roles and WidgetObjects.
''
'' Who                  When                 What
'' --------             ---------            ---------------------------------------------------
'' AjayPandian S,       26-Apr-2024          Initial
'' Nivetha P
''
'' ==============================================================================================

Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Partial Class CopyGroupPortalRoles
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTargetRoles(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT                                                                " &
                            " g.grp_num  grp_num                                        " &
                            " , g.name  name                                            " &
                            " , g.grp_id  grp_id                                        " &
                " FROM                                                                  " &
                            " groups g                                                  " &
                " WHERE                                                                 " &
                            " corporate_flag = 'Y'                                      " &
                            " AND g.grp_id <>  ( " & context("grp_id") & " )            " &
                " ORDER BY                                                              " &
                            " name                                                      " &
                            " , grp_num "
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            If dt.Rows.Count > 0 Then
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                    comboData.Items = result.ToArray()
                Next
            Else
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ""
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            End If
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
    Public Shared Function GetSrcGrpRoles(ByVal GrpId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of SourceGroupRoles)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRepLoc As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim SourceGroupRoles As New System.Collections.Generic.List(Of SourceGroupRoles)
        Dim query As String = String.Empty
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_SrcGrpRoles As New SourceGroupRoles
            l_SrcGrpRoles.ErrMsg = "Session Expired"
            SourceGroupRoles.Add(l_SrcGrpRoles)
            Return SourceGroupRoles
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "role_code , role_name", sortExp)

        For Each expression As GridFilterExpression In filterExpList
            If expression.ColumnUniqueName = "BalFwdDt" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = wsBackStage.GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If GrpId <> "" Then
            query = " SELECT * FROM (                                                                                                               " &
                                    " SELECT                                                                                                        " &
                                        " q.*                                                                                                       " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum                                                              " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                          " &
                                    " FROM (                                                                                                        " &
                                                    " SELECT																						" &
                                                            " gar.grp_adm_role_id  		  grp_adm_role_id						        			" &
                                                            " , gar.role_code  		      role_code 						        				" &
                                                            " , gar.role_name		      role_name							        				" &
                                                            " , g.name                    grp_name         					        	            " &
                                                            " , gar.grp_id                grp_id                                                    " &
                                                    " FROM															                                " &
                                                            "	groups                    g   												        " &
                                                            "	JOIN group_admin_roles    gar ON ( g.grp_id = gar.grp_id )                          " &
                                                    " WHERE														        	                        " &
                                                            " g.grp_id =  " & GrpId & " 												            " &
                                                     " ) q " & l_FilterExpresn.ToUpper &
                 " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            Try
                cmdRepLoc = New OracleCommand(query, con)
                daRepLoc.SelectCommand = cmdRepLoc
                daRepLoc.Fill(dsRepLoc)
                If dsRepLoc.Tables(0).Rows.Count > 0 Then
                    For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                        Dim l_SrcGrpRoles As New SourceGroupRoles
                        l_SrcGrpRoles = New SourceGroupRoles
                        l_SrcGrpRoles.grp_adm_role_id = drRepLoc("grp_adm_role_id")
                        l_SrcGrpRoles.role_code = drRepLoc("role_code")
                        l_SrcGrpRoles.role_name = drRepLoc("role_name")
                        l_SrcGrpRoles.grp_name = drRepLoc("grp_name")
                        l_SrcGrpRoles.grp_id = drRepLoc("grp_id")
                        l_SrcGrpRoles.ErrMsg = "SUCCESS"
                        l_SrcGrpRoles.RowCount = drRepLoc("rows_count").ToString
                        SourceGroupRoles.Add(l_SrcGrpRoles)
                    Next
                Else
                    Dim l_SrcGrpRoles As New SourceGroupRoles
                    l_SrcGrpRoles.ErrMsg = "NORECORD"
                    SourceGroupRoles.Add(l_SrcGrpRoles)
                End If

            Catch ex As Exception
                Dim l_SrcGrpRoles As New SourceGroupRoles
                l_SrcGrpRoles.ErrMsg = ex.Message.ToString
                SourceGroupRoles.Add(l_SrcGrpRoles)
            Finally
                dsRepLoc.Clear()
                daRepLoc.Dispose()
                cmdRepLoc.Dispose()
                con.Close()
            End Try
        End If

        Return SourceGroupRoles
    End Function
    Public Class SourceGroupRoles
        Private _grp_adm_role_id As Int32
        Private _role_code As String
        Private _role_name As String
        Private _grp_name As String
        Private _grp_id As Int32
        Private _errMsg As String
        Private _rows_count As String

        Public Property grp_adm_role_id() As Int32
            Get
                Return Me._grp_adm_role_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_adm_role_id <> value Then
                    Me._grp_adm_role_id = value
                End If
            End Set
        End Property
        Public Property role_code() As String
            Get
                Return Me._role_code
            End Get
            Set(ByVal value As String)
                If Me._role_code <> value Then
                    Me._role_code = value
                End If
            End Set
        End Property

        Public Property role_name() As String
            Get
                Return Me._role_name
            End Get
            Set(ByVal value As String)
                If Me._role_name <> value Then
                    Me._role_name = value
                End If
            End Set
        End Property

        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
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

        Public Property grp_id() As Int32
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As Int32)
                If Me._grp_id <> value Then
                    Me._grp_id = value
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
    Public Shared Function GetTargetGrp(ByVal GrpId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TargetGrp)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRepLoc As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim TargetGrp As New System.Collections.Generic.List(Of TargetGrp)
        Dim query As String = String.Empty
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_TargetGrp As New TargetGrp
            l_TargetGrp.ErrMsg = "Session Expired"
            TargetGrp.Add(l_TargetGrp)
            Return TargetGrp
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "role_code , role_name", sortExp)

        For Each expression As GridFilterExpression In filterExpList
            If expression.ColumnUniqueName = "BalFwdDt" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = wsBackStage.GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If GrpId <> "" Then
            query = " SELECT * FROM (                                                                                                                   " &
                                    " SELECT                                                                                                            " &
                                        " q.*                                                                                                           " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum                                                                  " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                              " &
                                    " FROM (                                                                                                            " &
                                                    " SELECT																							" &
                                                            " gar.grp_adm_role_id  		    grp_adm_role_id						        				" &
                                                            " , gar.role_code  		        role_code 						        					" &
                                                            " , gar.role_name		        role_name							        				" &
                                                            " , g.name                      grp_name         					        	            " &
                                                            " , gar.grp_id                  grp_id         					        	                " &
                                                    " FROM															                                    " &
                                                            " groups                        g   												        " &
                                                            " JOIN group_admin_roles        gar ON ( g.grp_id = gar.grp_id )                            " &
                                                    " WHERE														        	                            " &
                                                            " g.grp_id =  " & GrpId & " 														        " &
                                     " ) q" & l_FilterExpresn.ToUpper &
                      " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            Try
                cmdRepLoc = New OracleCommand(query, con)
                daRepLoc.SelectCommand = cmdRepLoc
                daRepLoc.Fill(dsRepLoc)
                If dsRepLoc.Tables(0).Rows.Count > 0 Then
                    For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                        Dim l_TargetGrp As New TargetGrp
                        l_TargetGrp = New TargetGrp
                        l_TargetGrp.grp_adm_role_id = drRepLoc("grp_adm_role_id")
                        l_TargetGrp.role_code = drRepLoc("role_code")
                        l_TargetGrp.role_name = drRepLoc("role_name")
                        l_TargetGrp.grp_name = drRepLoc("grp_name")
                        l_TargetGrp.grp_id = drRepLoc("grp_id")
                        l_TargetGrp.ErrMsg = "SUCCESS"
                        l_TargetGrp.RowCount = drRepLoc("rows_count").ToString
                        TargetGrp.Add(l_TargetGrp)
                    Next
                Else
                    Dim l_TargetGrp As New TargetGrp
                    l_TargetGrp.ErrMsg = "NORECORD"
                    TargetGrp.Add(l_TargetGrp)
                End If

            Catch ex As Exception
                Dim l_TargetGrp As New TargetGrp
                l_TargetGrp.ErrMsg = ex.Message.ToString
                TargetGrp.Add(l_TargetGrp)
            Finally
                dsRepLoc.Clear()
                daRepLoc.Dispose()
                cmdRepLoc.Dispose()
                con.Close()
            End Try
        End If

        Return TargetGrp
    End Function

    Private Sub rgSrcRoles_Init(sender As Object, e As EventArgs) Handles rgSrcRoles.Init
        rgSrcRoles.MasterTableView.CommandItemSettings.ShowAddNewRecordButton = False
        rgSrcRoles.MasterTableView.CommandItemSettings.ShowRefreshButton = False
    End Sub
    Private Sub rgTargetGrp_Init(sender As Object, e As EventArgs) Handles rgTargetGrp.Init
        rgTargetGrp.MasterTableView.CommandItemSettings.ShowAddNewRecordButton = False
        rgTargetGrp.MasterTableView.CommandItemSettings.ShowRefreshButton = False
    End Sub

    Private Sub rgSrcGrpRoleObject_Init(sender As Object, e As EventArgs) Handles rgSrcGrpRoleObject.Init
        rgSrcGrpRoleObject.MasterTableView.CommandItemSettings.ShowAddNewRecordButton = False
        rgSrcGrpRoleObject.MasterTableView.CommandItemSettings.ShowRefreshButton = False
    End Sub

    Public Class TargetGrp
        Private _grp_adm_role_id As String
        Private _role_code As String
        Private _role_name As String
        Private _grp_name As String
        Private _grp_id As String
        Private _errMsg As String
        Private _rows_count As String

        Public Property grp_adm_role_id() As String
            Get
                Return Me._grp_adm_role_id
            End Get
            Set(ByVal value As String)
                If Me._grp_adm_role_id <> value Then
                    Me._grp_adm_role_id = value
                End If
            End Set
        End Property

        Public Property role_code() As String
            Get
                Return Me._role_code
            End Get
            Set(ByVal value As String)
                If Me._role_code <> value Then
                    Me._role_code = value
                End If
            End Set
        End Property

        Public Property role_name() As String
            Get
                Return Me._role_name
            End Get
            Set(ByVal value As String)
                If Me._role_name <> value Then
                    Me._role_name = value
                End If
            End Set
        End Property

        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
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
    Public Shared Function GetCopyGrpPortRoles(ByVal grpAdminRoleId As String, ByVal grpId As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim ErrMsg As OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.Open()
            cmd = New OracleCommand("copy_role_pkg.MNG_GRP_ADM_ROLES", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = grpId
            cmd.Parameters.Add("P_GRP_ADM_ROLE_ID", OracleType.VarChar, 4000).Value = grpAdminRoleId
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" & ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSrcGrpRoleObj(ByVal GrpAdmRoleId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of SrcGrpRoleObj)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRepLoc As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim SrcGrpRoleObj As New System.Collections.Generic.List(Of SrcGrpRoleObj)
        Dim query As String = String.Empty
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_SrcGrpRoleObj As New SrcGrpRoleObj
            l_SrcGrpRoleObj.ErrMsg = "Session Expired"
            SrcGrpRoleObj.Add(l_SrcGrpRoleObj)
            Return SrcGrpRoleObj
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "wid_con_desc , wid_item_desc, cont_code, item_code", sortExp)

        For Each expression As GridFilterExpression In filterExpList
            If expression.ColumnUniqueName = "BalFwdDt" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = wsBackStage.GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If GrpAdmRoleId <> "" Then
            query = " SELECT * FROM (                                                                                                                                                                                                     " &
                                    " SELECT                                                                                                                                                                                              " &
                                        " q.*                                                                                                                                                                                             " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum                                                                                                                                                    " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                                                                                                                " &
                                    " FROM (                                                                                                                                                                                              " &
                                                    " SELECT																						                                                                              " &
                                                    "   wc.wid_con_code                                 	cont_code 						        						                                                              " &
                                                    "	, UPPER(wc.description)			                    wid_con_desc							        					                                                          " &
                                                    "	, wi.wid_item_code			                        item_code         					        	                                                                              " &
                                                    "	, UPPER(wi.description)			                    wid_item_desc      					        	                                                                              " &
                                                    "	, gar.grp_adm_role_id			                    grp_adm_role_id     					        	                                                                          " &
                                                    "	, wi.wid_item_id			                        wid_item_id     					        	                                                                              " &
                                                    " FROM															                                                                                                                      " &
                                                    "	group_admin_roles			    gar   												                                                                                              " &
                                                    "	JOIN group_admin_role_objects   garo    ON      ( gar.grp_adm_role_id = garo.grp_adm_role_id )   						                                                          " &
                                                    "	JOIN widget_items			    wi 	    ON 	    ( garo.wid_item_id = wi.wid_item_id )                                                                                             " &
                                                    "	JOIN widget_container_items		wci	    ON 	    ( wi.wid_item_id =  wci.wid_item_id )                                                                                             " &
                                                    "	JOIN widget_containers		    wc	    ON 	    ( wci.wid_con_id = wc.wid_con_id )                                                                                                " &
                                                    " WHERE														        	                                                                                                              " &
                                                    " 	 gar.grp_adm_role_id =  " & GrpAdmRoleId & " 														                                                                              " &
                                                                    " ) q" & l_FilterExpresn.ToUpper &
                 " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            Try
                cmdRepLoc = New OracleCommand(query, con)
                daRepLoc.SelectCommand = cmdRepLoc
                daRepLoc.Fill(dsRepLoc)
                If dsRepLoc.Tables(0).Rows.Count > 0 Then
                    For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                        Dim l_SrcGrpRoleObj As New SrcGrpRoleObj
                        l_SrcGrpRoleObj = New SrcGrpRoleObj
                        l_SrcGrpRoleObj.cont_code = drRepLoc("cont_code")
                        l_SrcGrpRoleObj.wid_con_desc = drRepLoc("wid_con_desc")
                        l_SrcGrpRoleObj.item_code = drRepLoc("item_code")
                        l_SrcGrpRoleObj.wid_item_desc = drRepLoc("wid_item_desc")
                        l_SrcGrpRoleObj.grp_adm_role_id = drRepLoc("grp_adm_role_id")
                        l_SrcGrpRoleObj.wid_item_id = drRepLoc("wid_item_id")
                        l_SrcGrpRoleObj.ErrMsg = "SUCCESS"
                        l_SrcGrpRoleObj.RowCount = drRepLoc("rows_count").ToString
                        SrcGrpRoleObj.Add(l_SrcGrpRoleObj)
                    Next
                Else
                    Dim l_SrcGrpRoleObj As New SrcGrpRoleObj
                    l_SrcGrpRoleObj.ErrMsg = "NORECORD"
                    SrcGrpRoleObj.Add(l_SrcGrpRoleObj)
                End If

            Catch ex As Exception
                Dim l_SrcGrpRoleObj As New SrcGrpRoleObj
                l_SrcGrpRoleObj.ErrMsg = ex.Message.ToString
                SrcGrpRoleObj.Add(l_SrcGrpRoleObj)
            Finally
                dsRepLoc.Clear()
                daRepLoc.Dispose()
                cmdRepLoc.Dispose()
                con.Close()
            End Try
        End If

        Return SrcGrpRoleObj
    End Function

    Public Class SrcGrpRoleObj
        Private _cont_code As String
        Private _wid_con_desc As String
        Private _item_code As String
        Private _wid_item_desc As String
        Private _grp_adm_role_id As String
        Private _wid_item_id As String
        Private _errMsg As String
        Private _rows_count As String


        Public Property cont_code() As String
            Get
                Return Me._cont_code
            End Get
            Set(ByVal value As String)
                If Me._cont_code <> value Then
                    Me._cont_code = value
                End If
            End Set
        End Property

        Public Property wid_con_desc() As String
            Get
                Return Me._wid_con_desc
            End Get
            Set(ByVal value As String)
                If Me._wid_con_desc <> value Then
                    Me._wid_con_desc = value
                End If
            End Set
        End Property

        Public Property item_code() As String
            Get
                Return Me._item_code
            End Get
            Set(ByVal value As String)
                If Me._item_code <> value Then
                    Me._item_code = value
                End If
            End Set
        End Property

        Public Property wid_item_desc() As String
            Get
                Return Me._wid_item_desc
            End Get
            Set(ByVal value As String)
                If Me._wid_item_desc <> value Then
                    Me._wid_item_desc = value
                End If
            End Set
        End Property

        Public Property grp_adm_role_id() As String
            Get
                Return Me._grp_adm_role_id
            End Get
            Set(ByVal value As String)
                If Me._grp_adm_role_id <> value Then
                    Me._grp_adm_role_id = value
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
    Public Shared Function GetTrGrpRoleObj(ByVal GrpAdmRoleId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TrGrpRoleObj)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRepLoc As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim TrGrpRoleObj As New System.Collections.Generic.List(Of TrGrpRoleObj)
        Dim query As String = String.Empty
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_TrGrpRoleObj As New TrGrpRoleObj
            l_TrGrpRoleObj.ErrMsg = "Session Expired"
            TrGrpRoleObj.Add(l_TrGrpRoleObj)
            Return TrGrpRoleObj
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, "wid_con_desc , wid_item_desc, cont_code, item_code", sortExp)

        For Each expression As GridFilterExpression In filterExpList
            If expression.ColumnUniqueName = "BalFwdDt" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            FilterExprVal = wsBackStage.GetFilterExpression(expression)
            If FilterExprVal <> "" Then
                l_FilterExpresn = l_FilterExpresn + " AND " + FilterExprVal.ToUpper
            End If
        Next

        If l_FilterExpresn <> "" Then
            l_FilterExpresn = " WHERE 1=1 " & l_FilterExpresn
        Else
            l_FilterExpresn = ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If GrpAdmRoleId <> "" Then
            query = " SELECT * FROM (                                                                                                                                                                                                     " &
                                    " SELECT                                                                                                                                                                                              " &
                                        " q.*                                                                                                                                                                                             " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum                                                                                                                                                    " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                                                                                                                " &
                                    " FROM (                                                                                                                                                                                              " &
                                                    " SELECT																						                                                                              " &
                                                    "   wc.wid_con_code                                 	cont_code 						        						                                                              " &
                                                    "	, UPPER(wc.description)			                    wid_con_desc							        					                                                          " &
                                                    "	, wi.wid_item_code			                        item_code         					        	                                                                              " &
                                                    "	, UPPER(wi.description)			                    wid_item_desc      					        	                                                                              " &
                                                    "	, gar.grp_adm_role_id			                    grp_adm_role_id     					        	                                                                          " &
                                                    "	, wi.wid_item_id			                        wid_item_id     					        	                                                                              " &
                                                    " FROM															                                                                                                                      " &
                                                    "	group_admin_roles			    gar   												                                                                                              " &
                                                    "	JOIN group_admin_role_objects   garo    ON      ( gar.grp_adm_role_id = garo.grp_adm_role_id )   						                                                          " &
                                                    "	JOIN widget_items			    wi 	    ON 	    ( garo.wid_item_id = wi.wid_item_id )                                                                                             " &
                                                    "	JOIN widget_container_items		wci	    ON 	    ( wi.wid_item_id =  wci.wid_item_id )                                                                                             " &
                                                    "	JOIN widget_containers		    wc	    ON 	    ( wci.wid_con_id = wc.wid_con_id )                                                                                                " &
                                                    " WHERE														        	                                                                                                              " &
                                                    " 	 gar.grp_adm_role_id =  " & GrpAdmRoleId & " 														                                                                              " &
                                                                    " ) q" & l_FilterExpresn.ToUpper &
                 " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            Try
                cmdRepLoc = New OracleCommand(query, con)
                daRepLoc.SelectCommand = cmdRepLoc
                daRepLoc.Fill(dsRepLoc)
                If dsRepLoc.Tables(0).Rows.Count > 0 Then
                    For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                        Dim l_TrGrpRoleObj As New TrGrpRoleObj
                        l_TrGrpRoleObj = New TrGrpRoleObj
                        l_TrGrpRoleObj.cont_code = drRepLoc("cont_code")
                        l_TrGrpRoleObj.wid_con_desc = drRepLoc("wid_con_desc")
                        l_TrGrpRoleObj.item_code = drRepLoc("item_code")
                        l_TrGrpRoleObj.wid_item_desc = drRepLoc("wid_item_desc")
                        l_TrGrpRoleObj.grp_adm_role_id = drRepLoc("grp_adm_role_id")
                        l_TrGrpRoleObj.wid_item_id = drRepLoc("wid_item_id")
                        l_TrGrpRoleObj.ErrMsg = "SUCCESS"
                        l_TrGrpRoleObj.RowCount = drRepLoc("rows_count").ToString
                        TrGrpRoleObj.Add(l_TrGrpRoleObj)
                    Next
                Else
                    Dim l_TargetGrp As New TrGrpRoleObj
                    l_TargetGrp.ErrMsg = "NORECORD"
                    TrGrpRoleObj.Add(l_TargetGrp)
                End If

            Catch ex As Exception
                Dim l_TargetGrp As New TrGrpRoleObj
                l_TargetGrp.ErrMsg = ex.Message.ToString
                TrGrpRoleObj.Add(l_TargetGrp)
            Finally
                dsRepLoc.Clear()
                daRepLoc.Dispose()
                cmdRepLoc.Dispose()
                con.Close()
            End Try
        End If

        Return TrGrpRoleObj
    End Function

    Public Class TrGrpRoleObj
        Private _cont_code As String
        Private _wid_con_desc As String
        Private _item_code As String
        Private _wid_item_desc As String
        Private _grp_adm_role_id As String
        Private _wid_item_id As String
        Private _errMsg As String
        Private _rows_count As String


        Public Property cont_code() As String
            Get
                Return Me._cont_code
            End Get
            Set(ByVal value As String)
                If Me._cont_code <> value Then
                    Me._cont_code = value
                End If
            End Set
        End Property

        Public Property wid_con_desc() As String
            Get
                Return Me._wid_con_desc
            End Get
            Set(ByVal value As String)
                If Me._wid_con_desc <> value Then
                    Me._wid_con_desc = value
                End If
            End Set
        End Property

        Public Property item_code() As String
            Get
                Return Me._item_code
            End Get
            Set(ByVal value As String)
                If Me._item_code <> value Then
                    Me._item_code = value
                End If
            End Set
        End Property

        Public Property wid_item_desc() As String
            Get
                Return Me._wid_item_desc
            End Get
            Set(ByVal value As String)
                If Me._wid_item_desc <> value Then
                    Me._wid_item_desc = value
                End If
            End Set
        End Property

        Public Property grp_adm_role_id() As String
            Get
                Return Me._grp_adm_role_id
            End Get
            Set(ByVal value As String)
                If Me._grp_adm_role_id <> value Then
                    Me._grp_adm_role_id = value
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
End Class
