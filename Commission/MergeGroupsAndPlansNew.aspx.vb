'================================================================================================================================
' Purpose : To Merge Groups/Plans for Commission.

'   Who                    When              What
'' --------               -------           -------
''  Krishnamoorthy        19-Oct-17         Initial - Client Side Conversion.
''
''  Saranya R             02-Apr-2020       Change the datatype of oracle parameter from 'varchar' into 'char', double the size – Oracle cloud Migration 
'' ================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class Commission_MergeGroupsAndPlansNew
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbMergeFrom As RadComboBox = TryCast(ucCommGroupForGridMergeFrom.FindControl("rcbCommGroups"), RadComboBox)
        Dim rcbMergeTo As RadComboBox = TryCast(ucCommGroupForGridMergeTo.FindControl("rcbCommGroups"), RadComboBox)
        Dim rcbCommGroups As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbCommGroups.OnClientSelectedIndexChanged = "rcbCommGroups_OnClientSelectedIndexChanged"
        rcbCommGroups.OnClientTextChange = "rcbCommGroups_OnClientTextChange"
        rcbCommGroups.OnClientDropDownClosed = "rcbCommGroups_OnClientDropDownClosed"
        rcbCommGroups.Width = Unit.Pixel(410)
        rcbMergeFrom.Width = Unit.Pixel(410)
        rcbMergeTo.Width = Unit.Pixel(410)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetMergeThisPlan(ByVal COMM_GRP_ID As String, ByVal SortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Commission_MergeGroupsAndPlansNew)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Commission_MergeGroupsAndPlansNew As New System.Collections.Generic.List(Of Commission_MergeGroupsAndPlansNew)
        Dim l_CommMergeGroups As New Commission_MergeGroupsAndPlansNew
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty
        Dim l_CommGroupID As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""


        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CommMergeGroups.ErrMsg = "Session Expired"
            Commission_MergeGroupsAndPlansNew.Add(l_CommMergeGroups)
            Return Commission_MergeGroupsAndPlansNew
        End If

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "EFFECTIVE_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        SortExp = " ORDER BY " & If(SortExp = String.Empty, "q.Type , q.Policy , q.EFFECTIVE_DATE desc", SortExp)


        If COMM_GRP_ID = "" Then
            l_CommGroupID = 0

        Else
            l_CommGroupID = COMM_GRP_ID
        End If
        Try
            query = " SELECT * FROM ( " & _
                           " SELECT " & _
                             " q.*  " & _
                             " , ROW_NUMBER() OVER (" & SortExp & ") rnum " & _
                                   " FROM  ( " & _
                 " SELECT " & _
                                     "  cp.comm_pln_id                       comm_pln_id " & _
                                     " ,cp.policy_number		             Policy " & _
                                     " ,cp.effective_date		             EFFECTIVE_DATE " & _
                                     " ,cp.comm_pln_typ_id                   comm_pln_typ_id " & _
                                     " ,cp.carrier_pty_id                    carrier_pty_id " & _
                                     " ,cp.agent_pty_id                      agent_pty_id  " & _
                                     " ,cp.created_by		                 CreatedBy " & _
                                     " ,cp.comm_grp_id                       comm_grp_id " & _
                                     " ,pty.name			                 Name " & _
                                     " ,cpt.comm_pln_typ_code	             Type " & _
                                     " ,par.pty_num		                     Agent " & _
                    " FROM " & _
                                     " comm_plans cp " & _
                                     " JOIN parties pty ON (pty.pty_id = cp.carrier_pty_id) " & _
                                     " JOIN comm_plan_types cpt ON (cpt.comm_pln_typ_id = cp.comm_pln_typ_id ) " & _
                                     " JOIN parties par 	ON (par.pty_id = cp.agent_pty_id ) " & _
                    " WHERE " & _
                                     " cp.comm_grp_id =" & l_CommGroupID & _
                                     ") q WHERE 1 = 1" & l_filterExpression.ToUpper & _
                                     " ) "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CommMergeGroups = New Commission_MergeGroupsAndPlansNew
                l_CommMergeGroups.comm_pln_id = dr("comm_pln_id").ToString
                l_CommMergeGroups.Name = dr("Name").ToString
                If dr("EFFECTIVE_DATE").ToString <> "" Then
                    l_CommMergeGroups.EFFECTIVE_DATE = Format(dr("EFFECTIVE_DATE"), "MM-dd-yyyy")
                Else
                    l_CommMergeGroups.EFFECTIVE_DATE = " "
                End If
                l_CommMergeGroups.CreatedBy = dr("CreatedBy").ToString
                l_CommMergeGroups.comm_pln_typ_id = dr("comm_pln_typ_id").ToString
                l_CommMergeGroups.Policy = dr("Policy").ToString

                l_CommMergeGroups.carrier_pty_id = dr("carrier_pty_id").ToString
                l_CommMergeGroups.agent_pty_id = dr("agent_pty_id").ToString
                l_CommMergeGroups.Type = dr("Type").ToString
                l_CommMergeGroups.Agent = dr("Agent").ToString
                l_CommMergeGroups.ErrMsg = "SUCCESS"
                Commission_MergeGroupsAndPlansNew.Add(l_CommMergeGroups)
            Next


        Catch ex As Exception
            l_CommMergeGroups = New Commission_MergeGroupsAndPlansNew
            l_CommMergeGroups.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Commission_MergeGroupsAndPlansNew.Add(l_CommMergeGroups)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return Commission_MergeGroupsAndPlansNew
    End Function

    Public Class Commission_MergeGroupsAndPlansNew
        Private _comm_pln_id As String
        Private _Policy As String
        Private _EFFECTIVE_DATE As String
        Private _Name As String
        Private _CreatedBy As String
        Private _Type As String
        Private _comm_pln_typ_id As String
        Private _carrier_pty_id As String
        Private _agent_pty_id As String
        Private _Agent As String
        Private _ErrMsg As String

        Public Property comm_pln_id As String
            Get
                Return Me._comm_pln_id
            End Get
            Set(ByVal value As String)
                If Me._comm_pln_id <> value Then
                    Me._comm_pln_id = value
                End If
            End Set
        End Property
        Public Property Agent As String
            Get
                Return Me._Agent
            End Get
            Set(ByVal value As String)
                If Me._Agent <> value Then
                    Me._Agent = value
                End If
            End Set
        End Property
        Public Property Type As String
            Get
                Return Me._Type
            End Get
            Set(ByVal value As String)
                If Me._Type <> value Then
                    Me._Type = value
                End If
            End Set
        End Property
        Public Property agent_pty_id As String
            Get
                Return Me._agent_pty_id
            End Get
            Set(ByVal value As String)
                If Me._agent_pty_id <> value Then
                    Me._agent_pty_id = value
                End If
            End Set
        End Property
        Public Property carrier_pty_id As String
            Get
                Return Me._carrier_pty_id
            End Get
            Set(ByVal value As String)
                If Me._carrier_pty_id <> value Then
                    Me._carrier_pty_id = value
                End If
            End Set
        End Property
        Public Property comm_pln_typ_id As String
            Get
                Return Me._comm_pln_typ_id
            End Get
            Set(ByVal value As String)
                If Me._comm_pln_typ_id <> value Then
                    Me._comm_pln_typ_id = value
                End If
            End Set
        End Property
        Public Property CreatedBy As String
            Get
                Return Me._CreatedBy
            End Get
            Set(ByVal value As String)
                If Me._CreatedBy <> value Then
                    Me._CreatedBy = value
                End If
            End Set
        End Property
        Public Property Policy As String
            Get
                Return Me._Policy
            End Get
            Set(ByVal value As String)
                If Me._Policy <> value Then
                    Me._Policy = value
                End If
            End Set
        End Property
        Public Property Name As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property EFFECTIVE_DATE As String
            Get
                Return Me._EFFECTIVE_DATE
            End Get
            Set(ByVal value As String)
                If Me._EFFECTIVE_DATE <> value Then
                    Me._EFFECTIVE_DATE = value
                End If
            End Set
        End Property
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
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFundAllocationFrom(ByVal l_pln_id As String, ByVal SortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Commission_MergeGroupsAndPlansNews)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Commission_MergeGroupsAndPlansNews As New System.Collections.Generic.List(Of Commission_MergeGroupsAndPlansNews)
        Dim l_CommMergeGroupsNews As New Commission_MergeGroupsAndPlansNews
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim query As String = String.Empty
        Dim l_CommPlanID As String

        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        ''Dim result As String = "SUCCESS"

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CommMergeGroupsNews.ErrMsg = "Session Expired"
            Commission_MergeGroupsAndPlansNews.Add(l_CommMergeGroupsNews)
            Return Commission_MergeGroupsAndPlansNews
        End If

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "q.effective_date desc ,q.termination_date desc,q.pty_num asc,q.comm_fnd_id", SortExpression)

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next
        If l_pln_id = "" Then
            l_CommPlanID = 0

        Else
            l_CommPlanID = l_pln_id
        End If
        Try
            query = " SELECT * FROM (" & _
                        " SELECT " & _
                                 " q.*  " & _
                                  " , ROW_NUMBER() OVER (" & SortExpression & ") rnum " & _
                        " FROM ( " & _
                            " SELECT " & _
                                     "cfa.comm_fnd_id " & _
                                     " ,cfa.agent_rep_recd_percent " & _
                                     " ,cfa.agent_rep_comm_percent " & _
                                     " ,p.pty_num " & _
                                     " ,cia.comm_gl_number " & _
                                     " ,cfa.percentage " & _
                                     " ,cfa.effective_date " & _
                                     " , cfa.termination_date " & _
                        " FROM " & _
                                     "comm_fund_allocations cfa " & _
                                     "JOIN parties p ON (cfa.recipient_pty_id = p.pty_id) " & _
                                     "JOIN comm_interface_accounts cia ON (cfa.comm_acc_id = cia.comm_acc_id) " & _
                     " WHERE " & _
                                  " comm_pln_id = " & l_CommPlanID & _
                      ") q WHERE 1 = 1" & l_filterExpression.ToUpper & _
                    " ) "





            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CommMergeGroupsNews = New Commission_MergeGroupsAndPlansNews
                l_CommMergeGroupsNews.agent_rep_recd_percent = String.Format("{0:n2}", dr("agent_rep_recd_percent"))
                If dr("effective_date").ToString <> "" Then
                    l_CommMergeGroupsNews.effective_date = Format(dr("effective_date"), "MM-dd-yyyy")
                Else
                    l_CommMergeGroupsNews.effective_date = " "
                End If
                If dr("termination_date").ToString <> "" Then
                    l_CommMergeGroupsNews.termination_date = Format(dr("termination_date"), "MM-dd-yyyy")
                Else
                    l_CommMergeGroupsNews.termination_date = " "
                End If
                l_CommMergeGroupsNews.agent_rep_comm_percent = String.Format("{0:n2}", dr("agent_rep_comm_percent"))
                l_CommMergeGroupsNews.pty_num = dr("pty_num").ToString
                l_CommMergeGroupsNews.percentage = String.Format("{0:n2}", dr("percentage"))
                l_CommMergeGroupsNews.comm_gl_number = dr("comm_gl_number").ToString
                l_CommMergeGroupsNews.ErrMsg = "SUCCESS"
                Commission_MergeGroupsAndPlansNews.Add(l_CommMergeGroupsNews)
            Next


        Catch ex As Exception
            l_CommMergeGroupsNews = New Commission_MergeGroupsAndPlansNews
            l_CommMergeGroupsNews.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Commission_MergeGroupsAndPlansNews.Add(l_CommMergeGroupsNews)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return Commission_MergeGroupsAndPlansNews
    End Function

    Public Class Commission_MergeGroupsAndPlansNews
        Private _agent_rep_recd_percent As String
        Private _percentage As String
        Private _effective_date As String
        Private _termination_date As String
        Private _agent_rep_comm_percent As String
        Private _pty_num As String
        Private _comm_gl_number As String
        Private _ErrMsg As String

        Public Property agent_rep_recd_percent As String
            Get
                Return Me._agent_rep_recd_percent
            End Get
            Set(ByVal value As String)
                If Me._agent_rep_recd_percent <> value Then
                    Me._agent_rep_recd_percent = value
                End If
            End Set
        End Property

        Public Property comm_gl_number As String
            Get
                Return Me._comm_gl_number
            End Get
            Set(ByVal value As String)
                If Me._comm_gl_number <> value Then
                    Me._comm_gl_number = value
                End If
            End Set
        End Property
        Public Property pty_num As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property
        Public Property agent_rep_comm_percent As String
            Get
                Return Me._agent_rep_comm_percent
            End Get
            Set(ByVal value As String)
                If Me._agent_rep_comm_percent <> value Then
                    Me._agent_rep_comm_percent = value
                End If
            End Set
        End Property
        Public Property percentage As String
            Get
                Return Me._percentage
            End Get
            Set(ByVal value As String)
                If Me._percentage <> value Then
                    Me._percentage = value
                End If
            End Set
        End Property
        Public Property termination_date As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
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
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function MergeThisPlan(ByVal mergeFromPlanID As String, ByVal mergeToPlanID As String) As String

        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim retVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If


        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = "DECLARE " & _
                                                  "   l_fund_alloc_count NUMBER ; " & _
                                   "BEGIN " & _
                                   "    /*  -- Check if there are any fund alloc trns */  " & _
                                   " SELECT " & _
                                                  "   count(*) " & _
                                   "  INTO " & _
                                                  "   l_fund_alloc_count " & _
                                   " FROM " & _
                                                  "   comm_fund_alloc_trns fat " & _
                                                  "   , comm_receivables cr " & _
                                   " WHERE " & _
                                                  "    fat.comm_rcv_id = cr.comm_rcv_id " & _
                                                  "     AND cr.comm_pln_id = :P_COMM_PLANS_FROM_COMM_PLN_ID ; " & _
                                   "    /* -- There should not be any fund alloc trns   */  " & _
                                   "  IF l_fund_alloc_count <> 0 THEN " & _
                                                  "       :P_MESSAGE := 'There are some fund allocation txns exist for this plan.  Can not continue!!' ; " & _
                                                  "     RETURN ; " & _
                                   "  END IF ; " & _
                                   "    /*            -- Move receivables  */  " & _
                                   "  UPDATE  " & _
                                                   "  comm_receivables " & _
                                   "  SET " & _
                                                   "  comm_pln_id = :P_COMM_PLANS_TO_COMM_PLN_ID " & _
                                   "  WHERE  " & _
                                                  "    comm_pln_id =  :P_COMM_PLANS_FROM_COMM_PLN_ID ;" & _
                                   "    /*  -- Remove fund allocation  */  " & _
                                   "  DELETE  " & _
                                                  " comm_fund_allocations " & _
                                   "  WHERE  " & _
                                                   "   comm_pln_id =  :P_COMM_PLANS_FROM_COMM_PLN_ID ; " & _
                                   "    /*    -- Remove the plans */  " & _
                                   "  DELETE  " & _
                                                   " comm_plans " & _
                                   "  WHERE  " & _
                                                   "   comm_pln_id =  :P_COMM_PLANS_FROM_COMM_PLN_ID ; " & _
                                   "  COMMIT ; " & _
                                                   "  :P_MESSAGE :='Plans Merged' ; " & _
                                                   "   EXCEPTION " & _
                                                   " WHEN OTHERS THEN " & _
                                                   " :P_MESSAGE := SQLERRM ; " & _
                                   " END;    "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMM_PLANS_FROM_COMM_PLN_ID", OracleType.Number, 10).Value = mergeFromPlanID
            cmd.Parameters.Add("P_COMM_PLANS_TO_COMM_PLN_ID", OracleType.Number, 10).Value = mergeToPlanID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = ErrMsg.Value.ToString.Replace("""", "'")
            End If


        Catch ex As Exception
            retVal = ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function MergeThisGroup(ByVal MergeFromGroupID As String, ByVal MergeToGroupID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim retVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            retVal = "Session Expired"
            Return retVal
        End If


        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            query = "DECLARE " & _
                                      "BEGIN " & _
                                        "    /*       -- Move Plans */  " & _
                                     "UPDATE  " & _
                                              "  comm_plans " & _
                                     "SET   " & _
                                              "    comm_grp_id = :P_MERGE_TO_GRP_ID " & _
                                     " WHERE  " & _
                                              "     comm_grp_id = :P_MERGE_THIS_GRP_ID ; " & _
                                      "    /*    -- Remove the group  */  " & _
                                      "    DELETE  " & _
                                               " comm_groups " & _
                                      " WHERE " & _
                                              "    comm_grp_id = :P_MERGE_THIS_GRP_ID ; " & _
                                       "  COMMIT ; " & _
                                                   "  :P_MESSAGE :='Groups Merged' ; " & _
                                                   "   EXCEPTION " & _
                                                   " WHEN OTHERS THEN " & _
                                                   " :P_MESSAGE := SQLERRM ; " & _
                                      "END;  "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MERGE_THIS_GRP_ID", OracleType.Number, 10).Value = MergeFromGroupID
            cmd.Parameters.Add("P_MERGE_TO_GRP_ID", OracleType.Number, 10).Value = MergeToGroupID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                retVal = "SUCCESS"
            Else
                retVal = ErrMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            retVal = ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal

    End Function
End Class
