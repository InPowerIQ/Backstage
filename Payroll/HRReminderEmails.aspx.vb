'==========================================================================
'' Purpose: To Send the HR Reminder Emails.
'' Who                    When               What
'' -----                 ---------          ----------
'' Santhi                18-Apr-2017         Initial
''
'' Santhi                09-May-2017         Added Hint Message for Adding new Reminder Email.
''
'' Santhi                16-Aug-2017         Clear the Node(rtvRemEmail) while changing the group.
''
'' SushmithaS.R.         11-May-2018         Added where condition in GetPartyFunction.
''
'' Anusha                21-Jan-2019         Changed Report calling path via ReportsWS webservice.
''
'' Saranya A             25-Mar-2020         Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''====================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS


Partial Class Payroll_HRReminderEmails
    Inherits System.Web.UI.Page
    Dim drRepLoc As OracleDataReader          '   Declaration of Oracle Data Reader
    Dim TreeViewIndex As Integer                '   Declaration of Integer value to check the Treeview Index
    Dim ExpandedStatus As String                '   Declaration of String value to get the ExpandedStatus in Treeview
    Dim ListIndex As Integer                    '   Declaration of Integer value to count the List Array Index
    Dim EmailCount As Integer = 0
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        sdsRemEmail.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        If Not Page.IsPostBack Then
            rtvRemEmail.Visible = False
            rgRemEmails.Visible = False
            imgSearchbtnFind.Focus()
        End If
    End Sub
    ''Added by Anusha on 21-Jan-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunHRReminderEmailsReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "HRReminderEmails", ParamList, "xls")
        Return OutFileName
    End Function

    Protected Sub btnHidden_Click(sender As Object, e As System.EventArgs) Handles btnHidden.Click
        TreeViewIndex = 0
        If hfSelGrpID.Value <> "" Then
            rtvRemEmail.Nodes.Clear()
            LoadTreeView()  '   Subroutine calling to the Treeview content
        End If
    End Sub

    Private Sub LoadTreeView()
        Try
            con.Open()

            cmd = New OracleCommand(" SELECT " & _
                                        " rl.rep_loc_id " & _
                                     " , rl.rep_loc_code " & _
                                     " , level " & _
                                     " , (SELECT COUNT(*) FROM hr_reminder_emails hre WHERE hre.rep_loc_id = rl.rep_loc_id)  count " & _
                                    " FROM " & _
                                        " reporting_locations   rl " & _
                                    " WHERE " & _
                                     " rl.grp_id = " & hfSelGrpID.Value & _
                                    " CONNECT BY PRIOR " & _
                                        " rl.rep_loc_id = rl.parent_rep_loc_id " & _
                                    " START WITH " & _
                                     " rl.parent_rep_loc_id IS NULL ", con)

            '   Execute the DataReader to load the Treeview
            drRepLoc = cmd.ExecuteReader()

            '   While Loop starts to assign the values to the rtvRemEmail
            While drRepLoc.Read()
                EmailCount = drRepLoc("count")
                If drRepLoc("level") = 1 Then
                    Dim ParentNode As New RadTreeNode

                    ParentNode.Text = drRepLoc("rep_loc_code").ToString
                    ParentNode.Value = drRepLoc("rep_loc_id").ToString

                    rtvRemEmail.Nodes.Add(ParentNode)

                    TreeViewIndex += 1
                Else
                    AddChildNode(rtvRemEmail.Nodes(rtvRemEmail.Nodes.Count - 1), drRepLoc("level") - 1)
                End If
            End While
            drRepLoc.Close()
        Catch ex As Exception
            cmd.Dispose()
            '   Close the connection
            con.Close()
        Finally
            drRepLoc.Dispose()
            cmd.Dispose()
            '   Close the connection
            con.Close()
        End Try

        rtvRemEmail.CollapseAllNodes()
        rtvRemEmail.Nodes(0).Selected = True
        rtvRemEmail.Visible = True
        rgRemEmails.Visible = True
        hfNodeId.Value = rtvRemEmail.SelectedValue
        BindRemEmail()
    End Sub

    Private Sub AddChildNode(ByVal ParentNode As RadTreeNode, ByVal level As Integer)
        If level = 1 Then
            Dim ChildNode As New RadTreeNode()

            ChildNode.Text = drRepLoc("rep_loc_code").ToString
            ChildNode.Value = drRepLoc("rep_loc_id").ToString

            TreeViewIndex += 1

            ParentNode.Nodes.Add(ChildNode)
        Else
            AddChildNode(ParentNode.Nodes(ParentNode.Nodes.Count - 1), level - 1)
        End If
    End Sub

    Protected Sub btnhiddEmail_Click(sender As Object, e As System.EventArgs) Handles btnhiddEmail.Click
        BindRemEmail()
    End Sub

    Protected Sub rtvRemEmail_NodeClick(sender As Object, e As Telerik.Web.UI.RadTreeNodeEventArgs) Handles rtvRemEmail.NodeClick
        hfHRRemEmailID.Value = ""
        hfNodeId.Value = rtvRemEmail.SelectedValue
        BindRemEmail()
    End Sub

    Protected Sub rgRemEmails_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRemEmails.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            BindRemEmail()
        End If
    End Sub

    Protected Sub rgRemEmails_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRemEmails.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If TryCast(dataitem.FindControl("lblActiveFlag"), Label).Text = "N" Then
                TryCast(dataitem.FindControl("lblName"), Label).ForeColor = Drawing.Color.Red
                TryCast(dataitem.FindControl("lblEmail"), Label).ForeColor = Drawing.Color.Red
            Else
                TryCast(dataitem.FindControl("lblName"), Label).ForeColor = Drawing.Color.Black
                TryCast(dataitem.FindControl("lblEmail"), Label).ForeColor = Drawing.Color.Black
            End If
            If TryCast(dataitem.FindControl("lblChkGroup"), Label).Text = "DIFF_GROUP" Then
                e.Item.BackColor = Drawing.Color.Yellow
            End If
        End If
    End Sub

    Protected Sub BindRemEmail()
        If hfNodeId.Value <> "" Then
            sdsRemEmail.SelectCommand = " SELECT " & _
                                             " hre.hr_rem_email_id " & _
                                             " , hre.pty_id " & _
                                             " , pty_pkg.get_pty_name( hre.pty_id )	pty_name " & _
                                             " , LOWER(hre.email)   email " & _
                                             " , NVL2(gi.grp_ins_id " & _
                                                    " ,               CASE WHEN SYSDATE BETWEEN gi.hire_date AND NVL(gi.termination_date, SYSDATE) THEN " & _
                                                                        " 'Y' " & _
                                                                      " Else " & _
                                                                        " 'N' " & _
                                                                      " End " & _
                                                    " , 'Y' " & _
                                                    " )              active_flag " & _
                                            " , DECODE(gi.grp_id, " & hfSelGrpID.Value & ", 'SAME_GROUP', 'DIFF_GROUP')  check_group " & _
                                        " FROM " & _
                                            " hr_reminder_emails hre " & _
                                            " JOIN reporting_locations          rl             ON ( hre.rep_loc_id = rl.rep_loc_id ) " & _
                                            " JOIN groups                       g              ON ( rl.grp_id = g.grp_id ) " & _
                                            " LEFT JOIN group_insured           gi             ON ( g.grp_id = gi.grp_id And hre.pty_id = gi.pty_id ) " & _
                                        " WHERE " & _
                                            " hre.rep_loc_id = " & hfNodeId.Value & _
                                        " ORDER BY " & _
                                            " hre.hr_rem_email_id "

            lblEmailContext.Text = ""
            lblEmailContext.Text = "Reminder Email for Location: " + rtvRemEmail.SelectedNode.Text
            rgRemEmails.DataSourceID = sdsRemEmail.ID
            rgRemEmails.Rebind()
            If rgRemEmails.MasterTableView.Items.Count > 0 Then
                rtvRemEmail.SelectedNode.Font.Bold = True
            Else
                rtvRemEmail.SelectedNode.Font.Bold = False
            End If
        Else
            rgRemEmails.DataSource = String.Empty
            rgRemEmails.Rebind()
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function Manage_HR_Remind_Email(ByVal hr_rem_email_id As String, ByVal mode As String, ByVal email As String, ByVal rep_loc_id As String, ByVal pty_id As String) As String
        Dim l_query As String = String.Empty
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("hr_reminder_pkg.mng_hr_remind_emails", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_HR_REM_EMAIL_ID", OracleType.Number, 10).Value = IIf(hr_rem_email_id <> "", hr_rem_email_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_EMAIL", OracleType.VarChar, 4000).Value = email
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(rep_loc_id <> "", rep_loc_id, DBNull.Value)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(pty_id <> "", pty_id, DBNull.Value)
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "PORT_SESSION_ID_MISSING" Then
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + "Problem in saving the HR Reminder Email. Please contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPtyName(ByVal pty_id As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim drPtyName As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            query = " SELECT " &
                        " LISTAGG(ci.info, ',') WITHIN GROUP ( ORDER BY ci.info )   info " &
                    " FROM " &
                        " contact_info  ci " &
                        " JOIN contact_info_types	cit	ON ( ci.inf_typ_id = cit.inf_typ_id ) " &
                    " WHERE " &
                        " ci.pty_id = " & pty_id &
                        " AND cit.inf_typ_code = 'EMAIL' " &
                        " AND SYSDATE BETWEEN ci.effective_date AND NVL(ci.termination_date, SYSDATE) "



            cmd = New OracleCommand(query, con)
            drPtyName = cmd.ExecuteReader
            If drPtyName.HasRows Then
                drPtyName.Read()
                result = "SUCCESS|" + drPtyName("info").ToString
            End If
            drPtyName.Dispose()
        Catch ex As Exception
            result = "ERROR|" + "Problem in retrieving Employee List. Please contact Administrator"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPtyList(ByVal pageIndex As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal grpID As String) As System.Collections.Generic.IList(Of Party)
        Dim conPty As New OracleConnection
        Dim l_connStr As New ConnString
        conPty.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdPty As New OracleCommand
        Dim daPty As New OracleDataAdapter
        Dim dsPty As New Data.DataSet
        Dim ptyList As New System.Collections.Generic.List(Of Party)
        Dim l_party As New Party
        Dim ErrMsg As String = ""
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " PtyNum, LastName, FirstName", sortExpression)
        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        Try
            conPty.Open()
            query = " SELECT * FROM ( " & _
                                                    " SELECT " & _
                                                            " q.* " & _
                                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                    " FROM ( " & _
                                                            " SELECT " & _
                                                                     " p.name	            LastName " & _
                                                                     " , p.first_name	    FirstName	 " & _
                                                                     " , p.fid_ssn	        SSN " & _
                                                                     " , p.middle_initial   MI " & _
                                                                     " , p.suffix           Suffix " & _
                                                                     " , p.birth_date       DOB " & _
                                                                     " , p.pty_id	        PtyID " & _
                                                                     " , p.pty_num          PtyNum" & _
                                                            " FROM " & _
                                                                     " parties              p " & _
                                                            " ORDER BY " & _
                                                                     " PtyNum, LastName, FirstName " & _
                                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
                              " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo



            cmdPty = New OracleCommand(query, conPty)
            daPty.SelectCommand = cmdPty
            daPty.Fill(dsPty)

            cmdPty.Dispose()

            query = " SELECT COUNT(*) FROM ( " & _
                                    " SELECT " & _
                                            " q.* " & _
                                    " FROM ( " & _
                                            " SELECT " & _
                                                     " p.name	            LastName " & _
                                                     " , p.first_name	    FirstName	 " & _
                                                     " , p.fid_ssn	        SSN " & _
                                                     " , p.middle_initial   MI " & _
                                                     " , p.suffix           Suffix " & _
                                                     " , p.birth_date       DOB " & _
                                                     " , p.pty_id	        PtyID " & _
                                                     " , p.pty_num          PtyNum" & _
                                            " FROM " & _
                                                     " parties              p " & _
                                            " ORDER BY " & _
                                                     " PtyNum, LastName, FirstName " & _
                                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & _
              " ) "
            cmdPty = New OracleCommand(query, conPty)
            Dim partyCnt As Integer = cmdPty.ExecuteScalar

            For Each drPty As Data.DataRow In dsPty.Tables(0).Rows
                l_party = New Party
                l_party.LastName = drPty("LastName").ToString
                l_party.FirstName = drPty("FirstName").ToString
                l_party.SSN = drPty("SSN").ToString
                l_party.MI = drPty("MI").ToString
                l_party.Suffix = drPty("Suffix").ToString
                If drPty("DOB").ToString <> "" Then
                    l_party.DOB = Format(drPty("DOB"), "MM-dd-yyyy")
                End If
                l_party.PtyID = drPty("PtyID").ToString
                l_party.PtyNum = drPty("PtyNum").ToString
                l_party.RowCount = partyCnt
                l_party.ErrMsg = "SUCCESS"
                ptyList.Add(l_party)
            Next
        Catch ex As Exception
            l_party = New Party
            l_party.ErrMsg = "Problem in retrieving party List. Please contact Administrator"
            ptyList.Add(l_party)
        Finally
            dsPty.Clear()
            daPty.Dispose()
            cmdPty.Dispose()
            conPty.Close()
        End Try

        Return ptyList
    End Function

    Protected Sub rtvRemEmail_NodeCreated(sender As Object, e As Telerik.Web.UI.RadTreeNodeEventArgs) Handles rtvRemEmail.NodeCreated
        e.Node.ToolTip = "Right Click to add Reminder Email"
        If EmailCount > 0 Then
            e.Node.Font.Bold = True
        End If
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Class Employee
        Private _LastName As String
        Private _FirstName As String
        Private _ptyID As String
        Private _GrpName As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property GrpName() As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class Party
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _MI As String
        Private _Suffix As String
        Private _DOB As String
        Private _ptyID As String
        Private _STU_ID As String
        Private _StudentId As String
        Private _PtyNum As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property

        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property

        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If Me._MI <> value Then
                    Me._MI = value
                End If
            End Set
        End Property

        Public Property Suffix() As String
            Get
                Return Me._Suffix
            End Get
            Set(ByVal value As String)
                If Me._Suffix <> value Then
                    Me._Suffix = value
                End If
            End Set
        End Property

        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property

        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property

        Public Property stu_id() As String
            Get
                Return Me._STU_ID
            End Get
            Set(ByVal value As String)
                If Me._STU_ID <> value Then
                    Me._STU_ID = value
                End If
            End Set
        End Property

        Public Property Student_id() As String
            Get
                Return Me._StudentId
            End Get
            Set(ByVal value As String)
                If Me._StudentId <> value Then
                    Me._StudentId = value
                End If
            End Set
        End Property

        Public Property PtyNum() As String
            Get
                Return Me._PtyNum
            End Get
            Set(ByVal value As String)
                If Me._PtyNum <> value Then
                    Me._PtyNum = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

End Class
