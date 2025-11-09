'' Purpose:For Fund Allocation Client Side
''
''
''   Who                    When                What  
'' ----------            -----------           -------
'' Jaiyanthi            12-Oct-2015           Initial
''
'' Jaiyanthi            23-Oct-2015           Added Page_Unload Event ,Clear RadTextBox when group not selected 
''
'' Jaiyanthi            02-Nov-2015           Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed
''
'' Jaiyanthi            31-Dec-2015           Validation added for Ecs Percentage Calculation.
''
'' Jaiyanthi            17-Mar-2016           Revisit -Display NO Columns are deleted,Selecting Commission Groups Validation Added.Alignment Changes.
''
'' Divya Priya          13-Sep-2016          To add style sheet
''
'' Balkis               04-Oct-2016          Modified query in GetRecipientParties function to add additional restriction.
''
'' Sowndarya AN         20-06-2017           Convert the page into Client Side
''
'' Sowndarya AN         19-Oct-2017          Implement F4 Option in radwindow and Palns Grid Order by carrier_name changed in to Eff_date Asc.
''
'' Karthik              08-Nov-2017          Fixed issue with Add button click (record not added in grid in some cases).
''
'' Karthik              12-Jul-2018          Fixed issue with term date validation while update in rgFundAllocation.
''
'' Priyanka C.S.        17-Aug-2018          Set focus on Agent Rep Recd% - rgFundAllocation_OnBatchEditOpened
''
'' Naveen Kumar K       06-Mar-2019          To delete the negative index(empty row) while saving the data in rgFundAllocation.
''
'' Uma Maheswari K      30-Jan-2020          Changed eff_date sorting order to display latest records in GetCommFundAlloc, GetCommFundPlans.
''
'' Saranya R            30-Mar-2020          Changed DataType from Varchar to Char for output parameter - ODAC Cloud Migration 12.2 
''
'' Balkis               24-Nov-2020          Check not null condition before checking get_value()=="" in FundSaveChanges_OnClientClick.
''
''================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class Commission_CommFundAllocClient
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbGroupSel As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbGroupSel.OnClientSelectedIndexChanged = "rcbGroupSel_OnClientSelectedIndexChanged"
        rcbGroupSel.OnClientDropDownClosed = "rcbGroupSel_OnClientDropDownClosed"
        rcbGroupSel.OnClientDropDownOpening = "rcbGroupSel_OnClientDropDownOpening"
        rcbGroupSel.Width = Unit.Pixel(320)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCommFundPlans(ByVal hfCommGroupID As String, ByVal sortExp As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CommFundPlans)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CommFundPlans As New CommFundPlans
        Dim query As String = String.Empty
        Dim CommFundPlansList As New System.Collections.Generic.List(Of CommFundPlans)
        Dim sortexpression As String
        Dim l_CommGroupID As String

        If HttpContext.Current.Session("username") Is Nothing Then
            CommFundPlans = New CommFundPlans
            CommFundPlans.ErrMsg = "Session Expired"
            CommFundPlansList.Add(CommFundPlans)
            Return CommFundPlansList
        End If

        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "eff_date DESC", sortExp)

        If hfCommGroupID = "" Then
            l_CommGroupID = 0

        Else
            l_CommGroupID = hfCommGroupID
        End If


        Try
            con.Open()
            query = " SELECT " & _
                        " q.* " & _
                    " FROM ( " & _
                         "SELECT" & _
                                       "  cp.policy_number           policy_number " & _
                                       " , cp.proj_comm_percent      recd_comm_per " & _
                                       " , cp.effective_date         eff_date " & _
                                       " , cp.termination_date       term_date " & _
                                       " , cp.renewal_date           renew_date " & _
                                       " , cp.product_type           product_type " & _
                                       " , cp.group_type             group_type " & _
                                       " , cp.comm_pln_typ_id " & _
                                       " , cp.comm_pln_id " & _
                                       " , cp.comm_grp_id " & _
                                       " , cp.carrier_pty_id " & _
                                       " , cp.agent_pty_id " & _
                                       " , cp.agency_pty_id " & _
                                       " , cp.registered_agent_pty_id " & _
                                       " , cp.referred_by_pty_id " & _
                                       " , cpt.comm_pln_typ_code	plan_type " & _
                                       " , pty.pty_num	carrier " & _
                                       " , pty.name		carrier_name " & _
                                       " , party.pty_num	agent " & _
                                       " , party.name	agent_name " & _
                        "FROM " & _
                                    " comm_plans  cp " & _
                                    " JOIN parties pty ON ( pty.pty_id = cp.carrier_pty_id ) " & _
                                    " JOIN comm_plan_types cpt ON ( cp.comm_pln_typ_id = cpt.comm_pln_typ_id ) " & _
                                    " JOIN parties party   ON ( party.pty_id = cp.agent_pty_id ) " & _
                        " WHERE " & _
                                         " cp.comm_grp_id = " & l_CommGroupID & _
                        " ) q  WHERE  1 = 1 " & filterExpression.ToUpper & sortexpression


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                CommFundPlans = New CommFundPlans
                CommFundPlans.POLICY_NUMBER = dr("policy_number").ToString()
                CommFundPlans.recd_comm_per = String.Format("{0:n2}", dr("recd_comm_per"))
                If dr("eff_date").ToString <> "" Then
                    CommFundPlans.eff_date = Format(dr("eff_date"), "MM-dd-yyyy").ToUpper
                End If
                If dr("term_date").ToString <> "" Then
                    CommFundPlans.term_date = Format(dr("term_date"), "MM-dd-yyyy").ToUpper
                End If
                If dr("renew_date").ToString <> "" Then
                    CommFundPlans.renew_date = Format(dr("renew_date"), "MM-dd-yyyy").ToUpper
                End If
                CommFundPlans.PRODUCT_TYPE = dr("product_type").ToString()
                CommFundPlans.GROUP_TYPE = dr("group_type").ToString()
                CommFundPlans.COMM_PLN_TYP_ID = dr("comm_pln_typ_id").ToString()
                CommFundPlans.COMM_PLN_ID = dr("comm_pln_id").ToString()
                CommFundPlans.COMM_GRP_ID = dr("comm_grp_id").ToString()
                CommFundPlans.CARRIER_PTY_ID = dr("carrier_pty_id").ToString()
                CommFundPlans.AGENT_PTY_ID = dr("agent_pty_id").ToString()
                CommFundPlans.AGENCY_PTY_ID = dr("agency_pty_id").ToString()
                CommFundPlans.REGISTERED_AGENT_PTY_ID = dr("registered_agent_pty_id").ToString()
                CommFundPlans.REFERRED_BY_PTY_ID = dr("referred_by_pty_id").ToString()
                CommFundPlans.plan_type = dr("plan_type").ToString()
                CommFundPlans.carrier = dr("carrier").ToString()
                CommFundPlans.CARRIER_NAME = dr("carrier_name").ToString()
                CommFundPlans.agent = dr("agent").ToString()
                CommFundPlans.AGENT_NAME = dr("agent_name").ToString()

                CommFundPlans.ErrMsg = "SUCCESS"
                CommFundPlansList.Add(CommFundPlans)
            Next

        Catch ex As Exception
            CommFundPlans = New CommFundPlans
            CommFundPlans.ErrMsg = ex.Message.Replace("""", "'")
            CommFundPlansList.Add(CommFundPlans)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CommFundPlansList
    End Function

    Public Class CommFundPlans
        Private _ErrMsg As String
        Private _COMM_PLN_TYP_ID As String
        Private _POLICY_NUMBER As String
        Private _carrier As String
        Private _agent As String
        Private _recd_comm_per As String
        Private _eff_date As String
        Private _term_date As String
        Private _renew_date As String
        Private _PRODUCT_TYPE As String
        Private _GROUP_TYPE As String
        Private _CARRIER_NAME As String
        Private _AGENT_NAME As String
        Private _COMM_PLN_ID As String
        Private _COMM_GRP_ID As String
        Private _CARRIER_PTY_ID As String
        Private _AGENT_PTY_ID As String
        Private _AGENCY_PTY_ID As String
        Private _REGISTERED_AGENT_PTY_ID As String
        Private _REFERRED_BY_PTY_ID As String
        Private _plan_type As String

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property carrier As String
            Get
                Return Me._carrier
            End Get
            Set(ByVal value As String)
                If Me._carrier <> value Then
                    Me._carrier = value
                End If
            End Set
        End Property
        Public Property agent As String
            Get
                Return Me._agent
            End Get
            Set(ByVal value As String)
                If Me._agent <> value Then
                    Me._agent = value
                End If
            End Set
        End Property

        Public Property plan_type As String
            Get
                Return Me._plan_type
            End Get
            Set(ByVal value As String)
                If Me._plan_type <> value Then
                    Me._plan_type = value
                End If
            End Set
        End Property
        Public Property COMM_PLN_TYP_ID As String
            Get
                Return Me._COMM_PLN_TYP_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_TYP_ID <> value Then
                    Me._COMM_PLN_TYP_ID = value
                End If
            End Set
        End Property
        Public Property COMM_PLN_ID As String
            Get
                Return Me._COMM_PLN_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_ID <> value Then
                    Me._COMM_PLN_ID = value
                End If
            End Set
        End Property
        Public Property COMM_GRP_ID As String
            Get
                Return Me._COMM_GRP_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_GRP_ID <> value Then
                    Me._COMM_GRP_ID = value
                End If
            End Set
        End Property
        Public Property CARRIER_PTY_ID As String
            Get
                Return Me._CARRIER_PTY_ID
            End Get
            Set(ByVal value As String)
                If Me._CARRIER_PTY_ID <> value Then
                    Me._CARRIER_PTY_ID = value
                End If
            End Set
        End Property

        Public Property AGENT_PTY_ID As String
            Get
                Return Me._AGENT_PTY_ID
            End Get
            Set(ByVal value As String)
                If Me._AGENT_PTY_ID <> value Then
                    Me._AGENT_PTY_ID = value
                End If
            End Set
        End Property
        Public Property REGISTERED_AGENT_PTY_ID As String
            Get
                Return Me._REGISTERED_AGENT_PTY_ID
            End Get
            Set(ByVal value As String)
                If Me._REGISTERED_AGENT_PTY_ID <> value Then
                    Me._REGISTERED_AGENT_PTY_ID = value
                End If
            End Set
        End Property
        Public Property AGENCY_PTY_ID As String
            Get
                Return Me._AGENCY_PTY_ID
            End Get
            Set(ByVal value As String)
                If Me._AGENCY_PTY_ID <> value Then
                    Me._AGENCY_PTY_ID = value
                End If
            End Set
        End Property
        Public Property REFERRED_BY_PTY_ID As String
            Get
                Return Me._REFERRED_BY_PTY_ID
            End Get
            Set(ByVal value As String)
                If Me._REFERRED_BY_PTY_ID <> value Then
                    Me._REFERRED_BY_PTY_ID = value
                End If
            End Set
        End Property

        Public Property POLICY_NUMBER As String
            Get
                Return Me._POLICY_NUMBER
            End Get
            Set(ByVal value As String)
                If Me._POLICY_NUMBER <> value Then
                    Me._POLICY_NUMBER = value
                End If
            End Set
        End Property

        Public Property recd_comm_per As String
            Get
                Return Me._recd_comm_per
            End Get
            Set(ByVal value As String)
                If Me._recd_comm_per <> value Then
                    Me._recd_comm_per = value
                End If
            End Set
        End Property

        Public Property eff_date As String
            Get
                Return Me._eff_date
            End Get
            Set(ByVal value As String)
                If Me._eff_date <> value Then
                    Me._eff_date = value
                End If
            End Set
        End Property

        Public Property term_date As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property
        Public Property renew_date As String
            Get
                Return Me._renew_date
            End Get
            Set(ByVal value As String)
                If Me._renew_date <> value Then
                    Me._renew_date = value
                End If
            End Set
        End Property
        Public Property PRODUCT_TYPE As String
            Get
                Return Me._PRODUCT_TYPE
            End Get
            Set(ByVal value As String)
                If Me._PRODUCT_TYPE <> value Then
                    Me._PRODUCT_TYPE = value
                End If
            End Set
        End Property
        Public Property GROUP_TYPE As String
            Get
                Return Me._GROUP_TYPE
            End Get
            Set(ByVal value As String)
                If Me._GROUP_TYPE <> value Then
                    Me._GROUP_TYPE = value
                End If
            End Set
        End Property
        Public Property CARRIER_NAME As String
            Get
                Return Me._CARRIER_NAME
            End Get
            Set(ByVal value As String)
                If Me._CARRIER_NAME <> value Then
                    Me._CARRIER_NAME = value
                End If
            End Set
        End Property
        Public Property AGENT_NAME As String
            Get
                Return Me._AGENT_NAME
            End Get
            Set(ByVal value As String)
                If Me._AGENT_NAME <> value Then
                    Me._AGENT_NAME = value
                End If
            End Set
        End Property

    End Class

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function Selectgroup(ByVal hfCommGroupID As String) As System.Collections.Generic.IList(Of CommFundPlan)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CommFundPlan As New CommFundPlan
        Dim query As String = String.Empty
        Dim CommFundPlanList As New System.Collections.Generic.List(Of CommFundPlan)

        If HttpContext.Current.Session("username") Is Nothing Then
            CommFundPlan = New CommFundPlan
            CommFundPlan.ErrMsg = "Session Expired"
            CommFundPlanList.Add(CommFundPlan)
            Return CommFundPlanList
        End If

        Try
            con.Open()
            query = "SELECT " & _
                                        " g.name gname  " & _
                                        " , cg.receivable_type " & _
                                        " , cg.name cgname" & _
                                        " , cg.grp_id " & _
                                        " , g.grp_id " & _
                                        " , g.grp_num " & _
                             " FROM " & _
                                         " comm_groups    cg  " & _
                                         " LEFT JOIN groups         g  ON ( g.grp_id = cg.grp_id ) " & _
                             " WHERE " & _
                                         " cg.comm_grp_id=" & hfCommGroupID & _
                             " ORDER BY " & _
                                        " cgname "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                CommFundPlan = New CommFundPlan
                CommFundPlan.GRP_NUM = dr("GRP_NUM").ToString()
                CommFundPlan.GNAME = dr("GNAME").ToString()
                CommFundPlan.CGNAME = dr("CGNAME").ToString()
                CommFundPlan.RECEIVABLE_TYPE = dr("RECEIVABLE_TYPE").ToString()
                CommFundPlan.ErrMsg = "SUCCESS"
                CommFundPlanList.Add(CommFundPlan)
            Next

        Catch ex As Exception
            CommFundPlan = New CommFundPlan
            CommFundPlan.ErrMsg = ex.Message.Replace("""", "'")
            CommFundPlanList.Add(CommFundPlan)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CommFundPlanList
    End Function

    Public Class CommFundPlan
        Private _ErrMsg As String
        Private _GRP_NUM As String
        Private _GNAME As String
        Private _RECEIVABLE_TYPE As String
        Private _CGNAME As String

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property GRP_NUM As String
            Get
                Return Me._GRP_NUM
            End Get
            Set(ByVal value As String)
                If Me._GRP_NUM <> value Then
                    Me._GRP_NUM = value
                End If
            End Set
        End Property

        Public Property GNAME As String
            Get
                Return Me._GNAME
            End Get
            Set(ByVal value As String)
                If Me._GNAME <> value Then
                    Me._GNAME = value
                End If
            End Set
        End Property

        Public Property RECEIVABLE_TYPE As String
            Get
                Return Me._RECEIVABLE_TYPE
            End Get
            Set(ByVal value As String)
                If Me._RECEIVABLE_TYPE <> value Then
                    Me._RECEIVABLE_TYPE = value
                End If
            End Set
        End Property

        Public Property CGNAME As String
            Get
                Return Me._CGNAME
            End Get
            Set(ByVal value As String)
                If Me._CGNAME <> value Then
                    Me._CGNAME = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCommFundAlloc(ByVal comm_pln_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExpList As String) As System.Collections.Generic.IList(Of CommFundAlloc)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CommFundAlloc As New CommFundAlloc
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty
        Dim CommFundAllocList As New System.Collections.Generic.List(Of CommFundAlloc)
        Dim sortexpression As String
        Dim l_comm_pln_id As String

        If HttpContext.Current.Session("username") Is Nothing Then
            CommFundAlloc = New CommFundAlloc
            CommFundAlloc.ErrMsg = "Session Expired"
            CommFundAllocList.Add(CommFundAlloc)
            Return CommFundAllocList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        sortexpression = " ORDER BY " & If(sortExp = String.Empty, " EffDate DESC, Recipient ", sortExp) & " , q.comm_fnd_id "

        If comm_pln_id = "" Then
            l_comm_pln_id = 0

        Else
            l_comm_pln_id = comm_pln_id
        End If

        Try
            con.Open()
            query = " SELECT * " & _
                        "  FROM (  " & _
                                    "  SELECT    q.*  " & _
                                            "  , Count(*) OVER() CommfundallocRowCount   " & _
                                            "  , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " & _
                                     " FROM ( " & _
                                             "SELECT" & _
                                                  "  cfa.comm_fnd_id " & _
                                                  " , cfa.percentage             ECSPer " & _
                                                  " , cfa.effective_date         EffDate " & _
                                                  " , cfa.termination_date       TermDate " & _
                                                  " , cfa.alloc_adjust_flag      Adj " & _
                                                  " , cfa.recipient_pty_id " & _
                                                  " , cfa.comm_pln_id " & _
                                                  " , cfa.comm_acc_id " & _
                                                  " , cfa.agent_rep_comm_percent  AgentRepCommPer " & _
                                                  " , cfa.agent_rep_recd_percent  AgentRepRecdPer " & _
                                                  " , cia.comm_gl_number          GLNumber " & _
                                                  " , cia.description " & _
                                                  " , pty.pty_num                 Recipient" & _
                                          " FROM " & _
                                               " comm_fund_allocations  cfa " & _
                                               " JOIN comm_interface_accounts cia ON (cia.comm_acc_id = cfa.comm_acc_id) " & _
                                               " JOIN parties  pty ON (pty.pty_id = cfa.recipient_pty_id) " & _
                                         " WHERE " & _
                                               " cfa.comm_pln_id = " & l_comm_pln_id & _
                                   " ) q  WHERE  1 = 1 " & filterExpList.ToUpper & _
                            "  ) " & _
                    " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                CommFundAlloc = New CommFundAlloc
                CommFundAlloc.COMM_FND_ID = dr("comm_fnd_id").ToString()
                CommFundAlloc.ECSPer = String.Format("{0:n2}", dr("ECSPer"))
                If dr("EffDate").ToString <> "" Then
                    CommFundAlloc.EffDate = Format(dr("EffDate"), "MM-dd-yyyy")
                End If
                If dr("TermDate").ToString <> "" Then
                    CommFundAlloc.TermDate = Format(dr("TermDate"), "MM-dd-yyyy")
                End If
                CommFundAlloc.Adj = dr("Adj").ToString()
                CommFundAlloc.RECIPIENT_PTY_ID = dr("recipient_pty_id").ToString()
                CommFundAlloc.Recipient = dr("Recipient").ToString()
                CommFundAlloc.COMM_PLN_ID = dr("comm_pln_id").ToString()
                CommFundAlloc.AgentRepCommPer = String.Format("{0:n2}", dr("AgentRepCommPer"))
                CommFundAlloc.AgentRepRecdPer = String.Format("{0:n2}", dr("AgentRepRecdPer"))
                CommFundAlloc.GLNumber = dr("GLNumber").ToString()
                CommFundAlloc.DESCRIPTION = dr("description").ToString()
                CommFundAlloc.COMM_ACC_ID = dr("comm_acc_id").ToString()
                CommFundAlloc.CommfundallocRowCount = dr("CommfundallocRowCount").ToString()

                CommFundAlloc.ErrMsg = "SUCCESS"
                CommFundAllocList.Add(CommFundAlloc)
            Next

        Catch ex As Exception
            CommFundAlloc = New CommFundAlloc
            CommFundAlloc.ErrMsg = ex.Message.Replace("""", "'")
            CommFundAllocList.Add(CommFundAlloc)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CommFundAllocList
    End Function
    Public Class CommFundAlloc
        Private _ErrMsg As String
        Private _COMM_FND_ID As String
        Private _ECSPer As String
        Private _EffDate As String
        Private _TermDate As String
        Private _Adj As String
        Private _RECIPIENT_PTY_ID As String
        Private _COMM_PLN_ID As String
        Private _COMM_ACC_ID As String
        Private _AgentRepCommPer As String
        Private _AgentRepRecdPer As String
        Private _GLNumber As String
        Private _DESCRIPTION As String
        Private _Recipient As String
        Private _CommfundallocRowCount As String

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property COMM_FND_ID As String
            Get
                Return Me._COMM_FND_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_FND_ID <> value Then
                    Me._COMM_FND_ID = value
                End If
            End Set
        End Property
        Public Property ECSPer As String
            Get
                Return Me._ECSPer
            End Get
            Set(ByVal value As String)
                If Me._ECSPer <> value Then
                    Me._ECSPer = value
                End If
            End Set
        End Property

        Public Property COMM_PLN_ID As String
            Get
                Return Me._COMM_PLN_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_ID <> value Then
                    Me._COMM_PLN_ID = value
                End If
            End Set
        End Property
        Public Property COMM_ACC_ID As String
            Get
                Return Me._COMM_ACC_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_ACC_ID <> value Then
                    Me._COMM_ACC_ID = value
                End If
            End Set
        End Property
        Public Property AgentRepCommPer As String
            Get
                Return Me._AgentRepCommPer
            End Get
            Set(ByVal value As String)
                If Me._AgentRepCommPer <> value Then
                    Me._AgentRepCommPer = value
                End If
            End Set
        End Property

        Public Property AgentRepRecdPer As String
            Get
                Return Me._AgentRepRecdPer
            End Get
            Set(ByVal value As String)
                If Me._AgentRepRecdPer <> value Then
                    Me._AgentRepRecdPer = value
                End If
            End Set
        End Property
        Public Property DESCRIPTION As String
            Get
                Return Me._DESCRIPTION
            End Get
            Set(ByVal value As String)
                If Me._DESCRIPTION <> value Then
                    Me._DESCRIPTION = value
                End If
            End Set
        End Property
        Public Property GLNumber As String
            Get
                Return Me._GLNumber
            End Get
            Set(ByVal value As String)
                If Me._GLNumber <> value Then
                    Me._GLNumber = value
                End If
            End Set
        End Property

        Public Property EffDate As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property
        Public Property Adj As String
            Get
                Return Me._Adj
            End Get
            Set(ByVal value As String)
                If Me._Adj <> value Then
                    Me._Adj = value
                End If
            End Set
        End Property
        Public Property RECIPIENT_PTY_ID As String
            Get
                Return Me._RECIPIENT_PTY_ID
            End Get
            Set(ByVal value As String)
                If Me._RECIPIENT_PTY_ID <> value Then
                    Me._RECIPIENT_PTY_ID = value
                End If
            End Set
        End Property
        Public Property Recipient As String
            Get
                Return Me._Recipient
            End Get
            Set(ByVal value As String)
                If Me._Recipient <> value Then
                    Me._Recipient = value
                End If
            End Set
        End Property
        Public Property CommfundallocRowCount As String
            Get
                Return Me._CommfundallocRowCount
            End Get
            Set(ByVal value As String)
                If Me._CommfundallocRowCount <> value Then
                    Me._CommfundallocRowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManagePlanXML(ByVal PlanXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(PlanXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " & _
                     " FOR pln_rec IN " & _
                                              " ( " & _
                                                      " SELECT " & _
                                                              " TRIM(EXTRACTVALUE(VALUE(X),'plans/comm_pln_id'))	                                     comm_pln_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'plans/proj_comm_percent'))	                             proj_comm_percent " & _
                                                      " FROM " & _
                                                          " TABLE(XMLSequence(XMLTYPE(:P_COMM_PLN_XML).extract('comm_plan_rec/plans'))) X " & _
                                                  " ) " & _
                                              " LOOP " & _
                                                  " IF pln_rec.comm_pln_id IS NOT NULL THEN " & _
                                                      " UPDATE " & _
                                                              " comm_plans " & _
                                                      " SET " & _
                                                              " proj_comm_percent   = pln_rec.proj_comm_percent " & _
                                                      " WHERE " & _
                                                             " comm_pln_id = pln_rec.comm_pln_id ; " & _
                                                  " END IF ; " & _
                                              " END LOOP; " & _
                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                      " EXCEPTION " & _
                                          " WHEN OTHERS THEN " & _
                                          " :P_MESSAGE := 'ERROR IN UPDATING COMM_PLANS - '|| SQLERRM ; " & _
                                          " ROLLBACK; " & _
                                      " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMM_PLN_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecipientParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ComboParty As New RadComboBoxData()
        Dim itemdata As New RadComboBoxItemData
        Dim dtParty As New DataTable
        Dim daParty As New OracleDataAdapter
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboParty.Items = result.ToArray()
            Return ComboParty
        End If


        If context("match") <> "" Then
            matchStr = " p.pty_num LIKE '" + context("match").ToString.ToUpper & "%'"
            query = "SELECT  " & _
                                   " p.pty_id " & _
                                   " ,p.pty_num " & _
                                   " ,p.name " & _
                            " FROM " & _
                                   " parties  p " & _
                            " WHERE " & _
                                   " EXISTS ( select 1 from party_usages pu, party_types pt where pu.pty_id = p.pty_id and pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code IN ('AGN', 'AGY', 'BRO')) " & _
                                   " AND " & matchStr & _
                            " ORDER BY  " & _
                                   " p.pty_num "
            Try
                cmd = New OracleCommand(query, con)
                daParty.SelectCommand = cmd
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    ComboParty.EndOfItems = True
                Else
                    ComboParty.EndOfItems = False
                End If
                For DataItem As Integer = itemOffset To endOffset - 1
                    itemdata = New RadComboBoxItemData()
                    itemdata.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemdata.Text = dtParty.Rows(DataItem)("pty_num").ToString()
                    itemdata.Attributes.Add("name", dtParty.Rows(DataItem)("name").ToString())
                    result.Add(itemdata)
                Next
                ComboParty.Items = result.ToArray()
            Catch ex As Exception
                itemdata = New RadComboBoxItemData()
                itemdata.Text = "Error"
                itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemdata.Value = "0"
                result.Add(itemdata)
                ComboParty.Items = result.ToArray()
            Finally
                dtParty.Dispose()
                daParty.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return ComboParty
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGLAccount(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ComboGL As New RadComboBoxData()
        Dim itemdata As New RadComboBoxItemData
        Dim dtGLAccount As New DataTable
        Dim daGLAccount As New OracleDataAdapter
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboGL.Items = result.ToArray()
            Return ComboGL
        End If

        If context("match") <> "" Then
            matchStr = " AND comm_gl_number LIKE '" + context("match").ToString.ToUpper & "%'"
        End If
        query = " SELECT  " & _
                                    " comm_gl_number " & _
                                    " ,description  " & _
                                    " ,comm_acc_id  " & _
                             " FROM   " & _
                                    " comm_interface_accounts  " & _
                             "  WHERE " & _
                                        "   1=1 " & matchStr &
                             " ORDER BY " & _
                                    " comm_gl_number "
        Try
            cmd = New OracleCommand(query, con)
            daGLAccount.SelectCommand = cmd
            daGLAccount.Fill(dtGLAccount)
            For Each dtRow As DataRow In dtGLAccount.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Text = dtRow("comm_gl_number").ToString()
                itemdata.Value = dtRow("comm_acc_id").ToString()
                itemdata.Attributes("description") = dtRow("description").ToString()
                result.Add(itemdata)
            Next
            ComboGL.Items = result.ToArray()
        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboGL.Items = result.ToArray()
        Finally
            dtGLAccount.Dispose()
            daGLAccount.Dispose()
            con.Close()
            cmd.Dispose()

        End Try
        Return ComboGL

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageFundAllocationXML(ByVal FundAllocationXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim fnd_Id As New OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(FundAllocationXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " & _
                     " FOR fund_rec  IN " & _
                                              " ( " & _
                                                      " SELECT " & _
                                                              " TRIM(EXTRACTVALUE(VALUE(X),'funds/comm_fnd_id'))	                                     comm_fnd_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/percentage'))	                                      percentage " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/effective_date'))	                                  effective_date " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/termination_date'))		                              termination_date" & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/alloc_adjust_flag'))	                              alloc_adjust_flag " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/recipient_pty_id'))	                                  recipient_pty_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/comm_pln_id'))	                                      comm_pln_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/comm_acc_id'))	                                      comm_acc_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/agent_rep_comm_percent'))	                          agent_rep_comm_percent " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/agent_rep_recd_percent'))	                          agent_rep_recd_percent " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'funds/op_mode'))		                                     op_mode " & _
                                                      " FROM " & _
                                                          " TABLE(XMLSequence(XMLTYPE(:P_COMM_FUND_XML).EXTRACT('comm_fund_rec/funds'))) X " & _
                                                  " ) " & _
                                              " LOOP " & _
                                                  " IF fund_rec.op_mode = 'INSERT' THEN " & _
                                                          " INSERT INTO  " & _
                                                              " comm_fund_allocations " & _
                                                                  " ( " & _
                                                                      "  percentage " & _
                                                                      " , effective_date " & _
                                                                      " , termination_date " & _
                                                                      " , alloc_adjust_flag " & _
                                                                      " , recipient_pty_id " & _
                                                                      " , comm_pln_id " & _
                                                                      " , comm_acc_id " & _
                                                                      " , agent_rep_comm_percent " & _
                                                                      " , agent_rep_recd_percent " & _
                                                                  " ) " & _
                                                           " VALUES ( " & _
                                                                      " fund_rec.percentage " & _
                                                                      " , fund_rec.effective_date " & _
                                                                      " , fund_rec.termination_date " & _
                                                                      " , fund_rec.alloc_adjust_flag " & _
                                                                      " , fund_rec.recipient_pty_id " & _
                                                                      " , fund_rec.comm_pln_id " & _
                                                                      " , fund_rec.comm_acc_id " & _
                                                                      " , fund_rec.agent_rep_comm_percent " & _
                                                                      " , fund_rec.agent_rep_recd_percent " & _
                                                                  " )  " & _
                                                          " RETURNING " & _
                                                                    " comm_fnd_id " & _
                                                          " INTO " & _
                                                                    " :P_COMM_FND_ID ; " & _
                                                  " ELSIF fund_rec.op_mode = 'UPDATE' THEN " & _
                                                      " UPDATE " & _
                                                              " comm_fund_allocations " & _
                                                      " SET " & _
                                                              " alloc_adjust_flag          = fund_rec.alloc_adjust_flag " & _
                                                              " , termination_date         = fund_rec.termination_date " & _
                                                      " WHERE " & _
                                                             " comm_fnd_id   = fund_rec.comm_fnd_id ; " & _
                                                      " :P_COMM_FND_ID  := fund_rec.comm_fnd_id  ; " & _
                                                  " ELSIF fund_rec.op_mode  = 'DELETE' THEN " & _
                                                      " DELETE FROM comm_fund_allocations WHERE comm_fnd_id  = fund_rec.comm_fnd_id ; " & _
                                                       " :P_COMM_FND_ID  := NULL ; " & _
                                                  " END IF ; " & _
                                              " END LOOP; " & _
                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                      " EXCEPTION " & _
                                          " WHEN OTHERS THEN " & _
                                          " :P_MESSAGE := 'ERROR IN MNG COMM_FUND_ALLOCATIONS - '|| SQLERRM ; " & _
                                          " :P_COMM_FND_ID  := NULL ; " & _
                                          " ROLLBACK; " & _
                                      " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMM_FUND_XML", OracleType.Clob).Value = templob
            fnd_Id = New OracleParameter("P_COMM_FND_ID", OracleType.Number, 10)
            fnd_Id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(fnd_Id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function SaveF4Record(ByVal comm_pln_id As String, ByVal rntbAgenreprec As String, ByVal rntbAgenrepcomm As String, ByVal rntECSAmount As String, ByVal rdpEfDate As String, ByVal rdptermdate As String, ByVal rcbrecipient As String, ByVal rcbGLAcc As String, ByVal cbadjflg As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim ErrorMsg As New OracleParameter
        Dim CommFndID As OracleParameter

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            Dim DetSaveQuery As String = " BEGIN " & _
                                            " INSERT INTO " & _
                                                " comm_fund_allocations ( " & _
                                                    " comm_pln_id " & _
                                                    " , agent_rep_recd_percent " & _
                                                    " , agent_rep_comm_percent " & _
                                                    " , percentage " & _
                                                    " , effective_date " & _
                                                    " , termination_date " & _
                                                    " , recipient_pty_id " & _
                                                    " , comm_acc_id " & _
                                                    " , alloc_adjust_flag " & _
                                                    " ) " & _
                                                " VALUES ( " & _
                                                    " :P_COMM_PLN_ID " & _
                                                    " , :P_AGENT_REP_RECD_PERCENT " & _
                                                    " , :P_AGENT_REP_COMM_PERCENT " & _
                                                    " , :P_PERCENTAGE " & _
                                                    " , :P_EFFECTIVE_DATE " & _
                                                    " , :P_TERMINATION_DATE " & _
                                                    " , :P_RECIPIENT_PTY_ID " & _
                                                    " , :P_COMM_ACC_ID " & _
                                                    " , :P_ALLOC_ADJUST_FLAG " & _
                                                    " ) " & _
                                                " RETURNING " & _
                                                    " comm_fnd_id " & _
                                                " INTO " & _
                                                    " :P_COMM_FND_ID ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            "WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                        " END; "

            cmd = New OracleCommand(DetSaveQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_COMM_PLN_ID", OracleType.Number, 10).Value = comm_pln_id
            cmd.Parameters.Add("P_AGENT_REP_RECD_PERCENT", OracleType.Number, 6).Value = rntbAgenreprec
            cmd.Parameters.Add("P_AGENT_REP_COMM_PERCENT", OracleType.Number, 6).Value = rntbAgenrepcomm
            cmd.Parameters.Add("P_PERCENTAGE", OracleType.Number, 6).Value = rntECSAmount

            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = rdpEfDate
            If rdptermdate <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = rdptermdate
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_RECIPIENT_PTY_ID", OracleType.Number, 10).Value = rcbrecipient
            cmd.Parameters.Add("P_COMM_ACC_ID", OracleType.Number, 10).Value = rcbGLAcc
            cmd.Parameters.Add("P_ALLOC_ADJUST_FLAG", OracleType.VarChar, 1).Value = cbadjflg
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            CommFndID = New OracleParameter("P_COMM_FND_ID", OracleType.Number)
            CommFndID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(CommFndID)

            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + CommFndID.Value.ToString
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

End Class
