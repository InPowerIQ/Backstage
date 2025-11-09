'========================================================================================================================================
''  purpose : To view all the Records
'' 
''      Who              When               What 
''   ----------      ------------    -------------
''    Kavitha N       13-Aug-2018      Initial
''    Kavitha N       18-Sep-2018      Made Changes in Query, Removed Expand and Collapse columns in rgOnboardQueue 
''                                      and in rgOnboardQueue_OnRowSelected rebind Task History grid
''    Anuranjana A    23-Oct-2018      Added attachments in rgResponseDetails.
''   
''    Kavitha N       25-Oct-2018      Based on the login user add and delete controls are Restricted in rwAttachment.
''
''    Anuranjana      30-Oct-2018      Removed dba_roles from AddAtachment().
''
''    Anuranjana      05-Nov-2018      Made Query Changes GetOnboardQueue (for Desc) Column.
''
''    Karthika R       30-Nov-2018     Added CommandItemTemplate and EntityType Column in rgOnboardQueue 
''   
''    Kavitha N       03-Dec-2018      Added First_name and Last_name in rcbUsers Combobox and fixed the filter issues.
''
''
''    Kavitha N       10-Dec-2018      Added Matchstr in rcbHdrGroup combobox  and added BindEmptyReponseDetails() in rcbHdrGroup_OnClientItemsRequested
''
''    Kavitha N       12-Mar-2019      Added Manually Created? Column in  rgOnboardQueue.
''
''    Kavitha N       01-Apr-2019      Added Manually Created? Column in  rgResponseDetails
''    
''    Priyanka A      25-Apr-2019     Added Task Ref # Column in rgOnboardQueue and Term Reason Column in rgOnboardQueue and rgResponseDetails
'=============================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class PM_OnboardQueueQuery
    Inherits System.Web.UI.Page
    Dim l_constr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rdpResolvedFrom.MaxDate = Date.Now
        rdpResolvedTO.MaxDate = Date.Now

        ''wsBackstage is called for Attachment 
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rwAttachment As RadWindow = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow)
        rwAttachment.OnClientClose = "rwAttachmentOnClientClose"
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetHdrGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim l_where As String = ""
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

        If context("UserID").ToString <> "0" And context("UserID").ToString <> "" Then
            l_where = " AND wtt.org_usr_id = " & context("UserID").ToString
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( grp_num like '{0}' OR name LIKE '{0}') ", matchStr)

        query = " SELECT DISTINCT " &
                        " grp_id " &
                        " , grp_num " &
                        " , name " &
                " FROM " &
                        " vw_wf_process_grps vwpg " &
                " WHERE " &
                         " EXISTS ( " &
                                    " SELECT  " &
                                        " 1 " &
                                    " FROM " &
                                        " wf_task_txns    wtt " &
                                " WHERE " &
                                        " wtt.wf_proc_txn_id = vwpg.wf_proc_txn_id " &
                                        l_where &
                                " ) " &
                                EnterKeyCond &
                " ORDER BY " &
                        " name "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroups As New OracleDataAdapter(cmd)
        Dim dtGroups As New DataTable()

        Try
            con.Open()
            daGroups.Fill(dtGroups)
            For Each dtRow As DataRow In dtGroups.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("name").ToString()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Attributes("name") = dtRow("name").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroups.Dispose()
            daGroups.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUser(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT   " &
                    " ou.username User_Name  " &
                    " , ou.org_usr_id  " &
                   " , ou.FIRST_NAME    Firstname" &
                   " , ou.LAST_NAME      Lastname " &
                " FROM  " &
                    " organization_users ou  " &
                " WHERE  " &
                    "   ou.org_usr_id IN ( SELECT wtt.org_usr_id FROM wf_task_txns wtt WHERE wtt.complete_flag = 'N' )  " &
                    " OR  " &
                    "   ou.username = USER  " &
                " ORDER BY " &
                    " ou.username "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable()

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each dtRow As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("org_usr_id").ToString()
                itemData.Text = dtRow("User_Name").ToString()
                itemData.Attributes("Firstname") = dtRow("Firstname").ToString
                itemData.Attributes("Lastname") = dtRow("Lastname").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    'rgOnboardQueue - Start
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOnboardQueue(ByVal grp_id As String, ByVal User As String, ByVal ResolvedFrom As String, ByVal ResolvedTo As String, ByVal ShowResolvedTasks As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal SortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of OnboardQueue)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_OnboardQueue As OnboardQueue
        Dim query As String = String.Empty
        Dim OnboardQueueList As New System.Collections.Generic.List(Of OnboardQueue)
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_OnboardQueue = New OnboardQueue
            l_OnboardQueue.ErrMsg = "Session Expired"
            OnboardQueueList.Add(l_OnboardQueue)
            Return OnboardQueueList
        End If

        If grp_id <> "" And grp_id <> "0" Then
            l_where = l_where + " vwpg.grp_id = " & grp_id
        End If

        If (grp_id = "" Or grp_id = "0") And User <> "" And User <> "0" Then
            l_where = " wtt.org_usr_id = " & User
        ElseIf User <> "" And User <> "0" Then
            l_where = l_where + " AND wtt.org_usr_id = " & User
        End If

        If (grp_id = "" Or grp_id = "0") And (User = "" Or User = "0") And ShowResolvedTasks = "Y" Then
            l_where = l_where + " wtt.complete_flag = '" & ShowResolvedTasks & "'"
        ElseIf ShowResolvedTasks = "Y" Then
            l_where = l_where + " AND wtt.complete_flag = '" & ShowResolvedTasks & "'"
        End If

        If (grp_id = "" Or grp_id = "0") And (User = "" Or User = "0") And ShowResolvedTasks = "N" And (ResolvedFrom <> "" And ResolvedTo <> "") Then
            l_where = l_where + " TRUNC(wtt.completion_date) BETWEEN TO_DATE ('" & ResolvedFrom & "','MM-DD-YYYY') AND TO_DATE( '" & ResolvedTo & "', 'MM-DD-YYYY')"
        ElseIf ResolvedFrom <> "" And ResolvedTo <> "" Then
            l_where = l_where + " AND TRUNC(wtt.completion_date) BETWEEN TO_DATE ('" & ResolvedFrom & "','MM-DD-YYYY') AND TO_DATE( '" & ResolvedTo & "', 'MM-DD-YYYY')"
        End If

        If (grp_id = "" Or grp_id = "0") And (User = "" Or User = "0") And ShowResolvedTasks = "N" And (ResolvedFrom <> "" And ResolvedTo = "") Then
            l_where = l_where + " TRUNC(wtt.completion_date) >= TO_DATE ('" & ResolvedFrom & "','MM-DD-YYYY') "
        ElseIf ResolvedFrom <> "" And ResolvedTo = "" Then
            l_where = l_where + " AND TRUNC(wtt.completion_date) >= TO_DATE ('" & ResolvedFrom & "','MM-DD-YYYY') "
        End If

        If (grp_id = "" Or grp_id = "0") And (User = "" Or User = "0") And ShowResolvedTasks = "N" And (ResolvedTo <> "" And ResolvedFrom = "") Then
            l_where = l_where + " TRUNC(wtt.completion_date) <= TO_DATE ('" & ResolvedTo & "','MM-DD-YYYY') "
        ElseIf ResolvedTo <> "" And ResolvedFrom = "" Then
            l_where = l_where + " AND TRUNC(wtt.completion_date) <= TO_DATE ('" & ResolvedTo & "','MM-DD-YYYY') "
        End If

        If l_where <> "" Then
            l_where = " WHERE " + l_where
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " name, HCName ,Provname, CarrierName, completion_date, TaskFollowupdate, ProcessDesc, TaskDesc", SortExpression)

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "ProcessDesc" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(ProcessDesc)"
                End If
            End If

            If expression.FieldName = "TaskDesc" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(TaskDesc)"
                End If
            End If
            If expression.FieldName = "ResponseDesc" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(ResponseDesc)"
                End If
            End If

            If expression.FieldName = "notes" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(notes)"
                End If
            End If

            If expression.FieldName = "ResolvedOwner" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(ResolvedOwner)"
                End If
            End If
            If expression.FieldName = "OwnerName" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(OwnerName)"
                End If
            End If

            If expression.FieldName = "name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(name)"
                End If
            End If

            If expression.FieldName = "HCName" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(HCName)"
                End If
            End If

            If expression.FieldName = "ath_trainer_name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(ath_trainer_name)"
                End If
            End If

            If expression.FieldName = "ProvName" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(ProvName)"
                End If
            End If

            If expression.FieldName = "CarrierName" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(CarrierName)"
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " And " + filterExpressionVal
                Else
                    l_filterExpression = " And " + filterExpressionVal
                End If
            End If
        Next

        Try
            con.Open()

            query = " SELECT * FROM (            " &
                        " SELECT " &
                            " q.*                   " &
                            " , COUNT(*) OVER() RowCount               " &
                            " , ROW_NUMBER() OVER (" & SortExpression & ") rnum " &
                        " FROM ( " &
                            " SELECT " &
                                " wtt.wf_task_txn_id " &
                                " , vwpg.name  " &
                                " , vwpg.hc_id    " &
                                " , vwpg.pm_res_id    " &
                                " , wtt.Complete_Flag          " &
                                " , wp.process_code            " &
                                " , wp.entity_type              EntityType " &
                                " , wt.task_code               " &
                                " , wttd.notes                 " &
                                ", wf_pkg.get_wf_proc_txn_desc(wtt.wf_task_txn_id)                                   for_desc        " &
                                " , wt.task_desc                                        TaskDesc " &
                                " , wp.process_desc                                     ProcessDesc " &
                                " , vwpg.hc_name                                        HCName " &
                                " , ou.username                                         OwnerName    " &
                                " , wc.wf_carr_name                                     CarrierName  " &
                                " , pm_pkg.get_resource_name(vwpg.pm_res_id)            ProvName " &
                                " , vwpg.trainer_name                                   ath_trainer_name    " &
                                " , TO_CHAR(wtt.followup_date, 'MM-dd-yyyy')            TaskFollowupdate    " &
                                " , wtt.followup_date                                      " &
                                " , TO_CHAR(wtt.completion_date, 'MM-dd-yyyy')          CompletionDate    " &
                                " , wtt.completion_date                                  " &
                                " , NVL2(wr.response_desc, wr.response_desc || ' - ' || wr.display_description, NULL)                   ResponseDesc " &
                                " , (SELECT COUNT(*) FROM wf_task_txn_dtls wtd WHERE wtd.wf_task_txn_id = wtt.wf_task_txn_id )          dtl_cnt      " &
                                " , CASE WHEN wtt.completion_date IS NOT NULL THEN    " &
                                "         (SELECT ou.username FROM organization_users ou WHERE ou.org_usr_id = wttd.resolved_org_usr_id ) " &
                                "     ELSE NULL END                                                                                     ResolvedOwner" &
                                " , vwpg.manually_created_flag                                                                      manually_created_flag " &
                                " , wftr.wf_term_reason_desc           termed_reason " &
                            " FROM              " &
                                " wf_tasks                      wt          " &
                                " JOIN wf_processes             wp      ON ( wt.wf_process_id = wp.wf_process_id )    " &
                                " JOIN vw_wf_process_grps       vwpg    ON ( wp.wf_process_id = vwpg.wf_process_id )       " &
                                " JOIN wf_task_txns             wtt     ON ( wt.wf_task_id = wtt.wf_task_id AND vwpg.wf_proc_txn_id = wtt.wf_proc_txn_id )       " &
                                " JOIN organization_users       ou      ON ( wtt.org_usr_id = ou.org_usr_id ) " &
                                " LEFT JOIN wf_carriers         wc      ON ( vwpg.wf_carr_id = wc.wf_carr_id )         " &
                                " LEFT JOIN wf_task_txn_dtls    wttd    ON ( wtt.recent_txn_dtl_id = wttd.wf_task_txn_dtl_id )                   " &
                                " LEFT JOIN wf_responses        wr      ON ( wttd.wf_resp_id = wr.wf_resp_id )    " &
                                "  LEFT JOIN wf_term_reasons	wftr	ON (wttd.wf_term_reason_id = wftr.wf_term_reason_id )" &
                                l_where &
                            " ) q WHERE 1 = 1" & l_filterExpression.ToUpper &
                    " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_OnboardQueue = New OnboardQueue
                l_OnboardQueue.name = dr("name").ToString
                l_OnboardQueue.wf_task_txn_id = dr("wf_task_txn_id").ToString
                l_OnboardQueue.ResponseDesc = dr("ResponseDesc").ToString
                l_OnboardQueue.TaskDesc = dr("TaskDesc").ToString
                l_OnboardQueue.ProcessDesc = dr("ProcessDesc").ToString
                l_OnboardQueue.EntityType = dr("EntityType").ToString
                l_OnboardQueue.HCName = IIf(dr("HCName").ToString <> "", dr("HCName").ToString, " ")
                l_OnboardQueue.pm_res_id = dr("pm_res_id").ToString
                l_OnboardQueue.ath_trainer_name = dr("ath_trainer_name").ToString
                l_OnboardQueue.ProvName = IIf(dr("ProvName").ToString <> "", dr("ProvName").ToString, " ")
                l_OnboardQueue.OwnerName = IIf(dr("OwnerName").ToString <> "", dr("OwnerName").ToString, " ")
                l_OnboardQueue.CarrierName = IIf(dr("CarrierName").ToString <> "", dr("CarrierName").ToString, " ")
                l_OnboardQueue.CompletionDate = IIf(dr("CompletionDate").ToString <> " ", dr("CompletionDate").ToString, " ")
                l_OnboardQueue.ResolvedOwner = dr("ResolvedOwner").ToString
                l_OnboardQueue.dtl_cnt = dr("dtl_cnt").ToString
                l_OnboardQueue.notes = dr("notes").ToString
                l_OnboardQueue.for_desc = dr("for_desc").ToString
                l_OnboardQueue.TaskFollowupdate = IIf(dr("TaskFollowupdate").ToString <> " ", dr("TaskFollowupdate").ToString, " ")
                l_OnboardQueue.RowCount = dr("RowCount").ToString
                l_OnboardQueue.manually_created_flag = dr("manually_created_flag").ToString
                l_OnboardQueue.termed_reason = dr("termed_reason").ToString
                l_OnboardQueue.ErrMsg = "SUCCESS"
                OnboardQueueList.Add(l_OnboardQueue)
            Next
        Catch ex As Exception
            l_OnboardQueue = New OnboardQueue
            l_OnboardQueue.ErrMsg = ex.Message.Replace("""", "'")
            OnboardQueueList.Add(l_OnboardQueue)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OnboardQueueList
    End Function
    Public Class OnboardQueue
        Private _wf_task_txn_id As String
        Private _name As String
        Private _ResponseDesc As String
        Private _TaskDesc As String
        Private _ProcessDesc As String
        Private _EntityType As String
        Private _HCName As String
        Private _pm_res_id As String
        Private _ath_trainer_name As String
        Private _ProvName As String
        Private _OwnerName As String
        Private _CarrierName As String
        Private _CompletionDate As String
        Private _ResolvedOwner As String
        Private _notes As String
        Private _for_desc As String
        Private _TaskFollowupdate As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _dtl_cnt As String
        Private _manually_created_flag As String
        Private _termed_reason As String

        Public Property name As String
            Get
                Return _name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property wf_task_txn_id As String
            Get
                Return _wf_task_txn_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_txn_id <> value Then
                    Me._wf_task_txn_id = value
                End If
            End Set
        End Property
        Public Property dtl_cnt As String
            Get
                Return _dtl_cnt
            End Get
            Set(ByVal value As String)
                If Me._dtl_cnt <> value Then
                    Me._dtl_cnt = value
                End If
            End Set
        End Property

        Public Property ResponseDesc As String
            Get
                Return _ResponseDesc
            End Get
            Set(ByVal value As String)
                If Me._ResponseDesc <> value Then
                    Me._ResponseDesc = value
                End If
            End Set
        End Property
        Public Property TaskDesc As String
            Get
                Return _TaskDesc
            End Get
            Set(ByVal value As String)
                If Me._TaskDesc <> value Then
                    Me._TaskDesc = value
                End If
            End Set
        End Property
        Public Property ProcessDesc As String
            Get
                Return _ProcessDesc
            End Get
            Set(ByVal value As String)
                If Me._ProcessDesc <> value Then
                    Me._ProcessDesc = value
                End If
            End Set
        End Property
        Public Property EntityType As String
            Get
                Return _EntityType
            End Get
            Set(ByVal value As String)
                If Me._EntityType <> value Then
                    Me._EntityType = value
                End If
            End Set
        End Property
        Public Property HCName As String
            Get
                Return _HCName
            End Get
            Set(ByVal value As String)
                If Me._HCName <> value Then
                    Me._HCName = value
                End If
            End Set
        End Property
        Public Property pm_res_id As String
            Get
                Return _pm_res_id
            End Get
            Set(ByVal value As String)
                If Me._pm_res_id <> value Then
                    Me._pm_res_id = value
                End If
            End Set
        End Property

        Public Property ath_trainer_name As String
            Get
                Return _ath_trainer_name
            End Get
            Set(ByVal value As String)
                If Me._ath_trainer_name <> value Then
                    Me._ath_trainer_name = value
                End If
            End Set
        End Property

        Public Property ProvName As String
            Get
                Return _ProvName
            End Get
            Set(ByVal value As String)
                If Me._ProvName <> value Then
                    Me._ProvName = value
                End If
            End Set
        End Property

        Public Property OwnerName As String
            Get
                Return _OwnerName
            End Get
            Set(ByVal value As String)
                If Me._OwnerName <> value Then
                    Me._OwnerName = value
                End If
            End Set
        End Property
        Public Property notes As String
            Get
                Return _notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property
        Public Property for_desc As String
            Get
                Return _for_desc
            End Get
            Set(ByVal value As String)
                If Me._for_desc <> value Then
                    Me._for_desc = value
                End If
            End Set
        End Property
        Public Property CarrierName As String
            Get
                Return _CarrierName
            End Get
            Set(ByVal value As String)
                If Me._CarrierName <> value Then
                    Me._CarrierName = value
                End If
            End Set
        End Property

        Public Property CompletionDate As String
            Get
                Return _CompletionDate
            End Get
            Set(ByVal value As String)
                If Me._CompletionDate <> value Then
                    Me._CompletionDate = value
                End If
            End Set
        End Property

        Public Property ResolvedOwner As String
            Get
                Return _ResolvedOwner
            End Get
            Set(ByVal value As String)
                If Me._ResolvedOwner <> value Then
                    Me._ResolvedOwner = value
                End If
            End Set
        End Property
        Public Property TaskFollowupdate As String
            Get
                Return _TaskFollowupdate
            End Get
            Set(ByVal value As String)
                If Me._TaskFollowupdate <> value Then
                    Me._TaskFollowupdate = value
                End If
            End Set
        End Property
        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property manually_created_flag As String
            Get
                Return _manually_created_flag
            End Get
            Set(ByVal value As String)
                If Me._manually_created_flag <> value Then
                    Me._manually_created_flag = value
                End If
            End Set
        End Property
        Public Property termed_reason As String
            Get
                Return _termed_reason
            End Get
            Set(ByVal value As String)
                If Me._termed_reason <> value Then
                    Me._termed_reason = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetResponseDetails(ByVal TaskTxnId As String) As System.Collections.Generic.IList(Of TaskTxnDetails)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_TaskTxnDetails As New TaskTxnDetails
        Dim query As String = String.Empty
        Dim TaskTxnDtlList As New System.Collections.Generic.List(Of TaskTxnDetails)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_TaskTxnDetails = New TaskTxnDetails
            l_TaskTxnDetails.ErrMsg = "Session Expired"
            TaskTxnDtlList.Add(l_TaskTxnDetails)
            Return TaskTxnDtlList
        End If


        Try
            con.Open()
            query = " SELECT                                                                                                                            " &
                            " TO_CHAR(wttd.resolved_date, 'MM-DD-YYYY')                                                             resolvedon          " &
                            " , wttd.wf_task_txn_dtl_id                                                                             task_txn_dtl_id     " &
                            " , wttd.resolved_date                                                                                  resolved_date       " &
                            " , wttd.notes                                                                                          notes               " &
                            " , wttd.wf_resp_id                                                                                     wf_resp_id          " &
                            " , NVL2(wfr.response_desc, wfr.response_desc  || ' - ' || wfr.display_description, NULL)               response_desc       " &
                            " , wttd.resolved_org_usr_id                                                                            resolved_org_usr_id " &
                            " , ou.username                                                                                         resolverName        " &
                            " , ou.username                                                                                         resolverName        " &
                            " , wt.task_desc                                                                                                             " &
                            " , (SELECT COUNT(att.att_id) FROM attachments att WHERE att.wf_task_txn_dtl_id = wttd.wf_task_txn_dtl_id ) att_cnt                                                                                                              " &
                            " , wttd.manually_created_flag                                                                          manually_created_flag " &
                            " , wftr.wf_term_reason_desc " &
                    " FROM                                                                                                                              " &
                            " wf_task_txns              wtt                                                                                         " &
                            " JOIN wf_tasks      		wt      ON ( wtt.wf_task_id = wt.wf_task_id)                                                " &
                            " JOIN wf_task_txn_dtls    	wttd  	ON ( wtt.wf_task_txn_id = wttd.wf_task_txn_id) " &
                            " JOIN organization_users   ou      ON ( wttd.resolved_org_usr_id = ou.org_usr_id )                                     " &
                            " LEFT JOIN wf_responses         wfr     ON ( wttd.wf_resp_id = wfr.wf_resp_id )                                             " &
                            " LEFT JOIN wf_term_reasons	wftr	ON (wttd.wf_term_reason_id = wftr.wf_term_reason_id )" &
                    " WHERE                                                                                                                             " &
                            " wtt.wf_task_txn_id = " & TaskTxnId &
                    " ORDER BY                                                                                                                          " &
                            " wttd.resolved_date DESC "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_TaskTxnDetails = New TaskTxnDetails
                l_TaskTxnDetails.resolvedon = dr("resolvedon").ToString
                l_TaskTxnDetails.resolved_date = dr("resolved_date").ToString
                l_TaskTxnDetails.notes = dr("notes").ToString
                l_TaskTxnDetails.wf_resp_id = dr("wf_resp_id").ToString
                l_TaskTxnDetails.task_txn_dtl_id = dr("task_txn_dtl_id").ToString
                l_TaskTxnDetails.task_desc = dr("task_desc").ToString
                l_TaskTxnDetails.response_desc = dr("response_desc").ToString
                l_TaskTxnDetails.resolved_org_usr_id = dr("resolved_org_usr_id").ToString
                l_TaskTxnDetails.resolverName = dr("resolverName").ToString
                l_TaskTxnDetails.att_id = dr("att_cnt").ToString
                l_TaskTxnDetails.manually_created_flag = dr("manually_created_flag").ToString
                l_TaskTxnDetails.wf_term_reason_desc = dr("wf_term_reason_desc").ToString
                l_TaskTxnDetails.ErrMsg = "SUCCESS"
                TaskTxnDtlList.Add(l_TaskTxnDetails)
            Next

        Catch ex As Exception
            l_TaskTxnDetails = New TaskTxnDetails
            l_TaskTxnDetails.ErrMsg = ex.Message.Replace("""", "'")
            TaskTxnDtlList.Add(l_TaskTxnDetails)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TaskTxnDtlList
    End Function
    Public Class TaskTxnDetails
        Private _resolvedon As String
        Private _resolved_date As String
        Private _notes As String
        Private _wf_resp_id As String
        Private _task_desc As String
        Private _task_txn_dtl_id As String
        Private _response_desc As String
        Private _resolved_org_usr_id As String
        Private _resolverName As String
        Private _att_id As String
        Private _manually_created_flag As String
        Private _wf_term_reason_desc As String
        Private _ErrMsg As String
        Public Property resolvedon As String
            Get
                Return _resolvedon
            End Get
            Set(ByVal value As String)
                If Me._resolvedon <> value Then
                    Me._resolvedon = value
                End If
            End Set
        End Property
        Public Property resolved_date As String
            Get
                Return _resolved_date
            End Get
            Set(ByVal value As String)
                If Me._resolved_date <> value Then
                    Me._resolved_date = value
                End If
            End Set
        End Property

        Public Property notes As String
            Get
                Return _notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property task_desc As String
            Get
                Return _task_desc
            End Get
            Set(ByVal value As String)
                If Me._task_desc <> value Then
                    Me._task_desc = value
                End If
            End Set
        End Property
        Public Property wf_resp_id As String
            Get
                Return _wf_resp_id
            End Get
            Set(ByVal value As String)
                If Me._wf_resp_id <> value Then
                    Me._wf_resp_id = value
                End If
            End Set
        End Property

        Public Property task_txn_dtl_id As String
            Get
                Return _task_txn_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._task_txn_dtl_id <> value Then
                    Me._task_txn_dtl_id = value
                End If
            End Set
        End Property
        Public Property response_desc As String
            Get
                Return _response_desc
            End Get
            Set(ByVal value As String)
                If Me._response_desc <> value Then
                    Me._response_desc = value
                End If
            End Set
        End Property

        Public Property resolved_org_usr_id As String
            Get
                Return _resolved_org_usr_id
            End Get
            Set(ByVal value As String)
                If Me._resolved_org_usr_id <> value Then
                    Me._resolved_org_usr_id = value
                End If
            End Set
        End Property

        Public Property resolverName As String
            Get
                Return _resolverName
            End Get
            Set(ByVal value As String)
                If Me._resolverName <> value Then
                    Me._resolverName = value
                End If
            End Set
        End Property
        Public Property manually_created_flag As String
            Get
                Return _manually_created_flag
            End Get
            Set(ByVal value As String)
                If Me._manually_created_flag <> value Then
                    Me._manually_created_flag = value
                End If
            End Set
        End Property
        Public Property wf_term_reason_desc As String
            Get
                Return _wf_term_reason_desc
            End Get
            Set(ByVal value As String)
                If Me._wf_term_reason_desc <> value Then
                    Me._wf_term_reason_desc = value
                End If
            End Set
        End Property

        Public Property att_id As String
            Get
                Return _att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    '' 
    <WebMethod(EnableSession:=True)>
    Public Shared Function AddAttachment(ByVal UserName As String) As String
        Dim result As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
        End If

        Try
            con.Open()
            query = " SELECT " &
                            " COUNT(1) " &
                    " FROM " &
                            " dba_role_privs drp          " &
                    " WHERE " &
                            " granted_role IN ( 'ECS_CRED_INFO_ADMIN', 'ECS_WORKFLOW_ADMIN', 'ECS_SUPER_USER') " &
                            " AND grantee = '" & UserName & "'"

            cmd = New OracleCommand(query, con)
            result = cmd.ExecuteScalar()
            result = "SUCCESS|" + result
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub Page_Unload(Sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

