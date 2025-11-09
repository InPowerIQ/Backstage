''=======================================================================================================================================================================================
''   Who                    When                What  
''=======================================================================================================================================================================================
''
'' Roselin Monica J      24-OCT-2023            Initial

'' Sibiyarasu S         25-March-2024            Adding new menu View Payroll Department and it should be view only.
''
'' Manoj Britto A       10-Apr-2024              Clear the Branch Of value(rcbRepLocBranchOf) and hfParentRepoLocId in rcbGrp_OnClientSelectedIndexChanged,
''                                               imgAddRepLocRecord_OnClientClick, rgReportingDepartment_OnCommand , MngReportingLocaiton
''
'' Sibiyarasu S         12-Apr-2024               Changed the RadTreeview bidnding from SDS Binding to PageMethod (GetReportingLocations)
''=======================================================================================================================================================================================

Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Linq
Imports System.Web.Services
Imports Telerik.Web.UI
Partial Class Groups_SetupClientReportingLocations
    Inherits System.Web.UI.Page
    Dim TreeViewIndex As Integer                '   Declaration of Integer value to check the Treeview Index
    Dim l_connstr As New ConnString
    Dim drRepLoc As OracleDataReader
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        'sdsReportingLocationTreeView.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then

            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If


        If Request("Context") = "View" Then
            rgReportingDepartment.MasterTableView.Columns.FindByUniqueName("EditCommandColumn").Visible = False
            rgReportingDepartment.MasterTableView.Columns.FindByUniqueName("Delete").Visible = False


        End If


        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
    End Sub

    Protected Sub rgAltKeys_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReportingDepartment.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgReportingDepartment.MasterTableView.GetItems(GridItemType.CommandItem)(0)

            TryCast(cmdItem.FindControl("imgAddReportingLocation"), ImageButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Enabled = False
            'TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("display", "none")
            TryCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Payroll Department"

        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRepLocSel(ByVal GrpId As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReportingLocations)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRepLoc As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim GrpReportingLoc As New System.Collections.Generic.List(Of ReportingLocations)
        Dim query As String = String.Empty
        Dim FilterExprVal As String
        Dim l_FilterExpresn As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            Dim l_RepLoc As New ReportingLocations
            l_RepLoc.ErrMsg = "Session Expired"
            GrpReportingLoc.Add(l_RepLoc)
            Return GrpReportingLoc
        End If

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " DECODE(parent_rep_loc_id, null, rep_loc_code ,RPAD(rpt_pkg.get_rep_loc_cd(parent_rep_loc_id), 10) || RPAD(rep_loc_code, 10)) ", sortExp)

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
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                    " SELECT																							" &
                                                    " 	rl.rep_loc_id  		        rep_loc_id  														" &
                                                    "	, rl.rep_loc_code		    rep_loc_code														" &
                                                    "	, rl.parent_rep_loc_id	    parent_rep_loc_id                              						" &
                                                    "	, rl.description    	    description															" &
                                                    "	, rl_par.rep_loc_code 	    parent_rep_loc_code    												" &
                                                     "	, rl_par.client_dept_flag 	client_dept_flag_color    											" &
                                                    " FROM																								" &
                                                    " 	reporting_locations 		    rl 																" &
                                                    " 	LEFT JOIN reporting_locations   rl_par ON ( rl.parent_rep_loc_id = rl_par.rep_loc_id )			" &
                                                    " WHERE																								" &
                                                    " 	rl.grp_id = :P_GRP_ID																	    	" &
                                                    "   AND rl.client_dept_flag = 'Y'                                                                   " &
                                                    " ORDER BY																							" &
                                                    "	description 																		            " &
                                                    "	, rep_loc_code																		            " &
                                                                    " ) q " & l_FilterExpresn.ToUpper &
                 " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            Try
                cmdRepLoc = New OracleCommand(query, con)
                cmdRepLoc.Parameters.Add("P_GRP_ID", OracleType.Number).Value = GrpId
                daRepLoc.SelectCommand = cmdRepLoc
                daRepLoc.Fill(dsRepLoc)
                If dsRepLoc.Tables(0).Rows.Count > 0 Then
                    For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                        Dim l_RepLoc As New ReportingLocations
                        l_RepLoc = New ReportingLocations
                        l_RepLoc.rep_loc_id = drRepLoc("rep_loc_id")
                        l_RepLoc.rep_loc_code = drRepLoc("rep_loc_code").ToString
                        l_RepLoc.parent_rep_loc_id = drRepLoc("parent_rep_loc_id").ToString
                        l_RepLoc.description = drRepLoc("description").ToString
                        l_RepLoc.parent_rep_loc_code = drRepLoc("parent_rep_loc_code").ToString
                        'l_RepLoc.rep_loc_level = drRepLoc("rep_loc_level").ToString
                        l_RepLoc.client_dept_flag_color = drRepLoc("client_dept_flag_color").ToString
                        l_RepLoc.ErrMsg = "SUCCESS"
                        l_RepLoc.RowCount = drRepLoc("rows_count").ToString
                        GrpReportingLoc.Add(l_RepLoc)
                    Next
                Else
                    Dim l_RepLoc As New ReportingLocations
                    l_RepLoc.ErrMsg = "NORECORD"
                    GrpReportingLoc.Add(l_RepLoc)
                End If

            Catch ex As Exception
                Dim l_RepLoc As New ReportingLocations
                l_RepLoc.ErrMsg = ex.Message.ToString
                GrpReportingLoc.Add(l_RepLoc)
            Finally
                dsRepLoc.Clear()
                daRepLoc.Dispose()
                cmdRepLoc.Dispose()
                con.Close()
            End Try
        End If

        Return GrpReportingLoc
    End Function
    Public Class ReportingLocations
        Private _rep_loc_id As Int32
        Private _rep_loc_code As String
        Private _description As String
        Private _parent_rep_loc_id As String
        Private _parent_rep_loc_code As String
        Private _rep_loc_level As String
        Private _rows_count As String
        Private _errMsg As String
        Private _client_dept_flag_color As String


        Public Property rep_loc_id() As Int32
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As Int32)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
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
        Public Property parent_rep_loc_code() As String
            Get
                Return Me._parent_rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._parent_rep_loc_code <> value Then
                    Me._parent_rep_loc_code = value
                End If
            End Set
        End Property
        Public Property parent_rep_loc_id() As String
            Get
                Return Me._parent_rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._parent_rep_loc_id <> value Then
                    Me._parent_rep_loc_id = value
                End If
            End Set
        End Property
        Public Property rep_loc_level() As String
            Get
                Return Me._rep_loc_level
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_level <> value Then
                    Me._rep_loc_level = value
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

        Public Property client_dept_flag_color() As String
            Get
                Return Me._client_dept_flag_color
            End Get
            Set(ByVal value As String)
                If Me._client_dept_flag_color <> value Then
                    Me._client_dept_flag_color = value
                End If
            End Set
        End Property
    End Class


    <WebMethod(EnableSession:=True)>
    Public Shared Function MngReportingLocaiton(ByVal mode As String, ByVal rtbDepartment As String, ByVal rtbDescription As String, ByVal parentreplocid As String, ByVal grpid As String, ByVal replocid As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim report_loc_id, ErrMsg As New OracleParameter

        Dim par_rep_loc_id As Int32 = 0
        If parentreplocid <> "" Then
            par_rep_loc_id = Convert.ToInt32(parentreplocid)
        End If

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            cmd = New OracleCommand("CLIENT_DEPT_PKG.MNG_REPORT_LOCATIONS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            cmd.Parameters.Add("P_REP_LOC_CODE", OracleType.VarChar, 10).Value = IIf(rtbDepartment <> "", rtbDepartment, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(rtbDescription <> "", rtbDescription, DBNull.Value)
            If par_rep_loc_id = 0 Then
                cmd.Parameters.Add("P_PARENT_REP_LOC_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PARENT_REP_LOC_ID", OracleType.Number, 10).Value = par_rep_loc_id
            End If
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grpid <> "", grpid, DBNull.Value)
            'cmd.Parameters.Add("P_BILLABLE_FLAG", OracleType.VarChar, 1).Value = IIf(billflag <> "", billflag, DBNull.Value)
            'cmd.Parameters.Add("P_COBRA_FLAG", OracleType.VarChar, 1).Value = IIf(cobra <> "", cobra, DBNull.Value)
            'cmd.Parameters.Add("P_PORTAL_VIEW_FLAG", OracleType.VarChar, 1).Value = IIf(portal <> "", portal, DBNull.Value)
            'cmd.Parameters.Add("P_SHOW_ADJ_DETAILS_FLAG", OracleType.VarChar, 1).Value = IIf(adjdetails <> "", adjdetails, DBNull.Value)
            'cmd.Parameters.Add("P_REP_LOC_SUMMARY_FLAG", OracleType.VarChar, 1).Value = IIf(summary <> "", summary, DBNull.Value)
            'cmd.Parameters.Add("P_BIL_RATE_BREAK", OracleType.VarChar, 1).Value = IIf(ratebreak <> "", ratebreak, DBNull.Value)
            'cmd.Parameters.Add("P_BIL_CENSUS_BREAK", OracleType.VarChar, 1).Value = IIf(censusbreal <> "", censusbreal, DBNull.Value)
            'cmd.Parameters.Add("P_CLIENT_DEPT_FLAG", OracleType.VarChar, 1).Value = IIf(clidepflag <> "", clidepflag, DBNull.Value)

            report_loc_id = New OracleParameter("P_REP_LOC_ID", OracleType.Number, 10)
            report_loc_id.Direction = Data.ParameterDirection.InputOutput
            If replocid = "" Then
                report_loc_id.Value = DBNull.Value
            Else
                report_loc_id.Value = replocid
            End If
            cmd.Parameters.Add(report_loc_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + report_loc_id.Value.ToString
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
    Public Shared Function GetRepLocBranchOf(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboboxdata As New RadComboBox
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim matchStr As String = ""
        Dim deptstr As String = ""
        Dim EnterKeyCond As String = ""
        Dim dptCond As String = ""
        Dim grpid As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("Department").ToString <> "" Then
            deptstr = context("Department").ToString.ToUpper
            dptCond = String.Format("AND UPPER( rl.rep_loc_code) NOT IN '{0}' ", deptstr)
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND (rl.rep_loc_code like '{0}') ", matchStr)
        End If
        grpid = context("GrpID")

        query = "	SELECT										                                                            " &
                "    		rl.rep_loc_id  		rep_loc_id  					                                            " &
                "    		, rl.rep_loc_code		rep_loc_code				                                            " &
                "    		, rl.parent_rep_loc_id	parent_rep_loc_id                                                       " &
                "    		, rl.description    	description    				                                            " &
                "	FROM										                                                            " &
                "    		reporting_locations 	rl 							                                            " &
                "	WHERE										                                                            " &
                "    		rl.grp_id = " & grpid &
                "		    AND rl.client_dept_flag = 'Y'					                                                " &
                "		    AND NOT EXISTS( SELECT  1 FROM group_insured gi WHERE gi.pay_rep_loc_id = rl.rep_loc_id )	    " &
                            dptCond &
                            EnterKeyCond &
                "	ORDER BY									                                                            " &
                "    	description                                                                                         " &
                "    	, rep_loc_code                                                                                       "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daRepLoc As New OracleDataAdapter(cmd)
        Dim dtRepLoc As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daRepLoc.Fill(dtRepLoc)
            ''     Dim i As Integer = 0
            If dtRepLoc.Rows.Count > 0 Then
                For Each dtRow As DataRow In dtRepLoc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Text = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    result.Add(itemData)
                Next
            Else
                itemData.Text = ""
                itemData.Value = ""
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
            dtRepLoc.Dispose()
            daRepLoc.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function


    'Private Sub LoadTreeView()
    '    Try
    '        con.Open()

    '        cmd = New OracleCommand("    SELECT                                                                                     " &
    '                                "       rl.rep_loc_id                                                                           " &
    '                                "       , rl.rep_loc_code                                                                       " &
    '                                "      , rl.parent_rep_loc_id                                                                   " &
    '                                 "      , rl.description                                                                        " &
    '                                "      , level                                                                                  " &
    '                                "   FROM                                                                                        " &
    '                                "       reporting_locations   rl                                                                " &
    '                                "       LEFT JOIN reporting_locations   rl_par ON ( rl.parent_rep_loc_id = rl_par.rep_loc_id )  " &
    '                                "   WHERE                                                                                       " &
    '                                "       rl.grp_id = " & hfSelectedGrpId.Value &
    '                                "       AND rl.client_dept_flag = 'Y'                                                           " &
    '                                "   CONNECT BY PRIOR                                                                            " &
    '                                "       rl.rep_loc_id = rl.parent_rep_loc_id                                                    " &
    '                                "   START WITH                                                                                  " &
    '                                 "      rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag = 'Y'                              " &
    '                                 "  ORDER BY level, rl.description ", con)
    '        'cmd = New OracleCommand(" SELECT " &
    '        '                            " rl.rep_loc_id " &
    '        '                         " , rl.rep_loc_code " &
    '        '                         " , level " &
    '        '                         " , (SELECT COUNT(*) FROM hr_reminder_emails hre WHERE hre.rep_loc_id = rl.rep_loc_id)  count " &
    '        '                        " FROM " &
    '        '                            " reporting_locations   rl " &
    '        '                        " WHERE " &
    '        '                         " rl.grp_id = " & hfSelectedGrpId.Value &
    '        '                        " CONNECT BY PRIOR " &
    '        '                            " rl.rep_loc_id = rl.parent_rep_loc_id " &
    '        '                        " START WITH " &
    '        '                         " rl.parent_rep_loc_id IS NULL ", con)

    '        'Execute the DataReader to load the Treeview

    '        'cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = hfSelectedGrpId.Value
    '        'daRepLoc.SelectCommand = cmd
    '        'daRepLoc.Fill(dsRepLoc)
    '        drRepLoc = cmd.ExecuteReader()

    '        '   While Loop starts to assign the values to the rtvRemEmail
    '        While drRepLoc.Read()
    '            'EmailCount = drRepLoc("count")
    '            If drRepLoc("level") = 1 Then
    '                Dim ParentNode As New RadTreeNode

    '                ParentNode.Text = drRepLoc("rep_loc_code").ToString
    '                ParentNode.Value = drRepLoc("rep_loc_id").ToString


    '                'rtvPayReportingLocation.Nodes.Add(ParentNode)

    '                TreeViewIndex += 1
    '            Else
    '                'AddChildNode(rtvPayReportingLocation.Nodes, drRepLoc)
    '                'AddChildNode(rtvPayReportingLocation.Nodes(rtvPayReportingLocation.Nodes.Count - 1), drRepLoc("level") - 1)
    '            End If
    '        End While
    '        drRepLoc.Close()
    '    Catch ex As Exception
    '        cmd.Dispose()
    '        '   Close the connection
    '        con.Close()
    '    Finally
    '        drRepLoc.Dispose()
    '        cmd.Dispose()
    '        '   Close the connection
    '        con.Close()
    '    End Try

    '    Dim root1 As New RadTreeNode("root1")
    '    rtvPayReportingLocation.Nodes.Add(root1)
    '    Dim root2 As New RadTreeNode("root2")
    '    root2.Nodes.Add(New RadTreeNode("child1"))
    '    root2.Nodes.Add(New RadTreeNode("child2"))
    '    root2.Nodes.Add(New RadTreeNode("child3"))
    '    rtvPayReportingLocation.Nodes.Add(root2)
    '    Dim root3 As New RadTreeNode("root3")
    '    Dim child3 As New RadTreeNode("child3")
    '    child3.Nodes.Add(New RadTreeNode("child node under child3"))
    '    root3.Nodes.Add(child3)
    '    rtvPayReportingLocation.Nodes.Add(root3)

    '    Dim node As New RadTreeNode("New ROOT")
    '    node.Nodes.AddRange(rtvPayReportingLocation.Nodes.Cast(Of RadTreeNode)())
    '    rtvPayReportingLocation.Nodes.Add(node)
    '    'rtvPayReportingLocation.CollapseAllNodes()
    '    'rtvPayReportingLocation.Nodes(0).Selected = True
    '    'rtvPayReportingLocation.Visible = True
    '    'rtvPayReportingLocation.Visible = True
    '    'hfNodeId.Value = rtvPayReportingLocation.SelectedValue

    'End Sub
    'Private Sub AddChildNode(ByVal ParentNode As RadTreeNodeCollection, ByVal reader As OracleDataReader)

    '    'Dim list = DirectCast(ParentNode, IList(Of RadTreeNode))
    '    Dim found = False
    '    For i = 0 To ParentNode.Count - 1
    '        Dim v = ParentNode(i)
    '        If v.Value = reader("parent_rep_loc_id") Then

    '            Dim ChildNode As New RadTreeNode()

    '            ChildNode.Text = reader("rep_loc_code").ToString
    '            ChildNode.Value = reader("rep_loc_id").ToString

    '            'ChildNode.ExpandMode = TreeNodeExpandMode.ClientSide

    '            v.Nodes.Add(ChildNode)

    '            found = True
    '            Exit Sub
    '        End If
    '    Next
    '    If Not found Then
    '        For ii = 0 To ParentNode.Count - 1

    '            AddChildNode(ParentNode(ii).Nodes, reader)
    '        Next

    '    End If


    'End Sub

    'Private Sub AddChildNode(ByVal ParentNode As RadTreeNode, ByVal level As Integer)
    '    If level = 1 Then
    '        Dim ChildNode As New RadTreeNode()

    '        ChildNode.Text = drRepLoc("rep_loc_code").ToString
    '        ChildNode.Value = drRepLoc("rep_loc_id").ToString

    '        TreeViewIndex += 1

    '        ParentNode.Nodes.Add(ChildNode)
    '    Else
    '        AddChildNode(ParentNode.Nodes(ParentNode.Nodes.Count - 1), level - 1)
    '    End If
    'End Sub


    'Protected Sub rbViewAPInvioce_Click1(sender As Object, e As EventArgs)

    '    rwClientReportingLocation.Visible = True
    '    'rtvPayReportingLocation.Nodes.Clear()
    '    'LoadTreeView()
    '    rwClientReportingLocation.VisibleOnPageLoad = True

    'End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReportingLocations(ByVal grpId As String) As List(Of ReportingLocations)
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim dataList As New List(Of ReportingLocation)()
        Dim GrpReportingLoctreeview As New System.Collections.Generic.List(Of ReportingLocations)
        Dim dsRepLoc As New DataSet()
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dtRepLoc As New DataTable()

        query = "   SELECT                                                                                              " &
                "           rl.rep_loc_id  													                            " &
                "           , rl.rep_loc_code        																	" &
                "           , rl.parent_rep_loc_id    																	" &
                "           , rl.description        																	" &
                "           , level           																			" &
                "   FROM         																				        " &
                "            reporting_locations   rl  																	" &
                "           LEFT JOIN reporting_locations   rl_par ON ( rl.parent_rep_loc_id = rl_par.rep_loc_id )		" &
                "	WHERE                                   												            " &
                "           rl.grp_id = :P_GRP_ID                                                                       " &
                "           AND rl.client_dept_flag = 'Y' 																" &
                "           CONNECT BY PRIOR             															    " &
                "               rl.rep_loc_id = rl.parent_rep_loc_id   													" &
                "	        START WITH                       														    " &
                "               rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag = 'Y'   							" &
                "	ORDER BY                                                                                            " &
                "            level,                                                                                     " &
                "            rl.description  														                    "

        Try
            con.Open()
            Dim daRepLoc As New OracleDataAdapter()
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grpId <> "", grpId, DBNull.Value)
            daRepLoc.SelectCommand = cmd
            daRepLoc.Fill(dsRepLoc)
            If dsRepLoc.Tables(0).Rows.Count > 0 Then
                For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                    Dim l_RepLoc As New ReportingLocations
                    l_RepLoc = New ReportingLocations
                    l_RepLoc.rep_loc_id = drRepLoc("rep_loc_id")
                    l_RepLoc.rep_loc_code = drRepLoc("rep_loc_code").ToString
                    l_RepLoc.parent_rep_loc_id = drRepLoc("parent_rep_loc_id").ToString
                    l_RepLoc.description = drRepLoc("description").ToString

                    l_RepLoc.ErrMsg = "SUCCESS"
                    GrpReportingLoctreeview.Add(l_RepLoc)
                Next
            Else
                Dim l_RepLoc As New ReportingLocations
                l_RepLoc.ErrMsg = "No Records Found."
                GrpReportingLoctreeview.Add(l_RepLoc)
            End If
        Catch ex As Exception
            Dim l_RepLoc As New ReportingLocations
            l_RepLoc.ErrMsg = ex.Message.ToString
            GrpReportingLoctreeview.Add(l_RepLoc)
        Finally
            dtRepLoc.Dispose()
            con.Close()
        End Try
        Return GrpReportingLoctreeview
    End Function

    Public Class ReportingLocation
        Private _rep_loc_id As Int32
        Private _rep_loc_code As String
        Private _parent_rep_loc_code As Integer
        Private _description As String
        Private _rep_loc_level As Int32

        Public Property rep_loc_id() As Int32
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As Int32)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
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
        Public Property parent_rep_loc_code() As String
            Get
                Return Me._parent_rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._parent_rep_loc_code <> value Then
                    Me._parent_rep_loc_code = value
                End If
            End Set
        End Property
        Public Property rep_loc_level() As String
            Get
                Return Me._rep_loc_level
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_level <> value Then
                    Me._rep_loc_level = value
                End If
            End Set
        End Property

    End Class

End Class

