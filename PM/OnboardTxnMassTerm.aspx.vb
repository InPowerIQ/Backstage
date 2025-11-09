'=======================================================================================================================================
'' Purpose : To mass write off the open transactions
''
''      Who                         When                        What
''  ------------------------    --------------------        ------------------------
''    Sarulatha T S               04-23-2019                  Initial
''
''    K. Jusmitha                 03-25-2020                  Cloud Migration - Changed Varchar as char with size 2000 in SaveWfTaskTxnDtl, SaveMassTerm     
''
''=======================================================================================================================================
Imports System.Web.Services
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.Data

Partial Class PM_OnboardTxnMassTerm
    Inherits System.Web.UI.Page
    Dim strFilePath As String
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        strFilePath = Session("blob_dir")
        If Not IsPostBack Then
            hfPostbackFlag.Value = "Y"
            hfUsrPostbackFlag.Value = "Y"
        End If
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

        If context("showFutureFollowup").ToString = "N" Then
            l_where = " AND TRUNC(NVL(wtt.followup_date, SYSDATE)) <= TRUNC(SYSDATE) "
        End If

        If context("UserID").ToString <> "0" And context("UserID").ToString <> "" Then
            l_where = l_where + " AND wtt.org_usr_id = " & context("UserID").ToString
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
                                    " AND wtt.complete_flag = 'N'         " &
                                    l_where &
                            " ) " &
                            EnterKeyCond &
                " ORDER BY " &
                    " name "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProcess As New OracleDataAdapter(cmd)
        Dim dtProcess As New DataTable()

        Try
            con.Open()
            daProcess.Fill(dtProcess)
            For Each dtRow As DataRow In dtProcess.Rows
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
            dtProcess.Dispose()
            daProcess.Dispose()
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

        If context("showFutureFollowup").ToString = "N" Then
            l_where = " AND TRUNC(NVL(wtt.followup_date, SYSDATE)) <= TRUNC(SYSDATE) "
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( username like '{0}' ) ", matchStr)

        query = " SELECT  " &
                        " ou.username UserId  " &
                        " , ou.org_usr_id  " &
                        " , ou.first_name " &
                        " , ou.last_name " &
                        " , ou.username " &
                " FROM  " &
                        " organization_users ou  " &
                " WHERE  " &
                        " ou.org_usr_id IN ( SELECT wtt.org_usr_id FROM wf_task_txns wtt WHERE wtt.complete_flag = 'N' " & l_where & " )  " &
                        " OR  " &
                            " ou.username = USER  " &
                            EnterKeyCond &
                " ORDER BY " &
                        " ou.first_name "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProcess As New OracleDataAdapter(cmd)
        Dim dtProcess As New DataTable()

        Try
            con.Open()
            daProcess.Fill(dtProcess)

            For Each dtRow As DataRow In dtProcess.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("org_usr_id").ToString()
                itemData.Text = dtRow("UserId").ToString()
                itemData.Attributes("first_name") = dtRow("first_name").ToString
                itemData.Attributes("last_name") = dtRow("last_name").ToString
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
            dtProcess.Dispose()
            daProcess.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    'rgOnboardTxn - Start

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOnboardTxns(ByVal org_usr_id As String, ByVal process_id As String, ByVal grp_id As String, ByVal showFutrueFollowup As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal SortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of OnboardTxns)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim OnboardTxns As New OnboardTxns
        Dim query As String = String.Empty
        Dim OnboardTxnList As New System.Collections.Generic.List(Of OnboardTxns)
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            OnboardTxns = New OnboardTxns
            OnboardTxns.ErrMsg = "Session Expired"
            OnboardTxnList.Add(OnboardTxns)
            Return OnboardTxnList
        End If

        If showFutrueFollowup = "N" Then
            l_where = " AND TRUNC(NVL(wtt.followup_date, SYSDATE)) <= TRUNC(SYSDATE) "
        End If

        If org_usr_id <> "0" Then
            l_where = l_where + " AND wtt.org_usr_id = " & org_usr_id
        End If

        If grp_id <> "0" And grp_id <> "" Then
            l_where = l_where + "  AND vwpg.grp_id = " & grp_id
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "Followupdate ,GrpName ,HCName ,Provname,TrainerName, CarrierName ,process_display_seq, ProcessCode, task_display_seq, TaskCode", SortExpression) & ",wf_task_id"

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "TaskStartDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
                End If
            End If

            If expression.FieldName = "TaskFollowupdate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
                End If
            End If

            If expression.FieldName = "TaskDesc" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(TaskDesc)"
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

            query = "   SELECT * FROM (                                                                                                                                                                                                     " &
                    "                       SELECT                                                                                                                                                                                          " &
                    "                               q.*                                                                                                                                                                                     " &
                    "                               , Count(*) OVER() RowCount                                                                                                                                                              " &
                    "                               , ROW_NUMBER() OVER (" & SortExpression & ") rnum                                                                                                                                       " &
                    "                       FROM (                                                                                                                                                                                          " &
                    "                                   SELECT                                                                                                                                                                              " &
                    "                                           wt.wf_task_id                                                                                       wf_task_id                                                              " &
                    "                                           , wtt.wf_task_txn_id                                                                                wf_task_txn_id                                                          " &
                    "                                           , wt.task_code                                                                                      TaskCode                                                                " &
                    "                                           , wt.task_desc                                                                                      TaskDesc                                                                " &
                    "                                           , wp.process_code                                                                                   ProcessCode                                                             " &
                    "                                           , wp.process_desc                                                                                   ProcessDesc                                                             " &
                    "                                           , wp.entity_type                                                                                    EntityType                                                              " &
                    "                                           , vwpg.grp_id                                                                                       grp_id                                                                  " &
                    "                                           , vwpg.grp_num                                                                                      GrpNum                                                                  " &
                    "                                           , vwpg.name                                                                                         GrpName                                                                 " &
                    "                                           , vwpg.hc_name                                                                                      HCName                                                                  " &
                    "                                           , vwpg.hc_id                                                                                        hc_id                                                                   " &
                    "                                           , vwpg.pm_res_id                                                                                    pm_res_id                                                               " &
                    "                                           , pm_pkg.get_resource_name(vwpg.pm_res_id)                                                          ProvName                                                                " &
                    "                                           , vwpg.trainer_name                                                                                 TrainerName                                                             " &
                    "                                           , ou.username                                                                                       OwnerName                                                               " &
                    "                                           , NVL(vwpg.carr_name, wc.wf_carr_name)                                                              CarrierName                                                             " &
                    "                                           , TO_CHAR(wtt.start_date, 'MM-dd-yyyy')                                                             TaskStartDate                                                           " &
                    "                                           , TO_CHAR(wtt.followup_date, 'MM-dd-yyyy')                                                          TaskFollowupdate                                                        " &
                    "                                           , wtt.followup_date                                                                                 Followupdate                                                            " &
                    "                                           , vwpg.wf_proc_txn_id                                                                               wf_proc_txn_id                                                          " &
                    "                                           , wtt.followup_date                                                                                 followup_date                                                           " &
                    "                                           , wf_pkg.get_wf_proc_txn_desc(wtt.wf_task_txn_id)                                                   for_desc                                                                " &
                    "                                           , wf_pkg.get_wf_grp_state(vwpg.grp_id)                                                              state_code                                                              " &
                    "                                           , vwpg.ath_trainer_id                                                                               ath_trainer_id                                                          " &
                    "                                           , vwpg.wf_carr_id                                                                                   wf_carr_id                                                              " &
                    "                                           , ( SELECT                                                                                                                                                                  " &
                    "                                                   DECODE(LISTAGG(DECODE(wc.condition, 'EXCLUDE', ' <> ', '') || NVL(state_code, adm_serv_code) , ',') WITHIN GROUP ( ORDER BY condition DESC ) , NULL, NULL,                   " &
                    "                                                       LISTAGG(DECODE(wc.condition, 'EXCLUDE', ' <> ', '') || NVL(state_code, adm_serv_code), ',') WITHIN GROUP ( ORDER BY condition DESC)) " &
                    "                                               FROM                                                                                                                                                                    " &
                    "                                                       wf_conditions               wc                                                                                                                                  " &
                    "                                                       LEFT JOIN payroll_states    ps           ON ( ps.payroll_state_id = wc.cond_payroll_state_id )                                                                   " &
                    "                                                       LEFT JOIN  admin_services   ads	         ON ( ads.adm_serv_id = wc.cond_adm_serv_id )                                                                             " &
                    "                                               WHERE                                                                                                                                                                   " &
                    "                                                       wc.wf_task_id = wtt.wf_task_id                                                                                          " &
                    "                                             )      state_condition                                                                                                                                                    " &
                    "                                           , wp.display_seq                                                                                    process_display_seq                                                     " &
                    "                                           , wt.display_seq                                                                                    task_display_seq                                                        " &
                    "                                           , wtt.manually_created_flag                                                                         manually_created_flag                                                   " &
                    "                                    FROM                                                                                                                                                                               " &
                    "                                           wf_tasks                                wt                                                                                                                                  " &
                    "                                           JOIN wf_processes                       wp      ON ( wp.wf_process_id = wt.wf_process_id )                                                                                  " &
                    "                                           JOIN vw_wf_process_grps                 vwpg    ON ( wp.wf_process_id = vwpg.wf_process_id )                                                                                " &
                    "                                           JOIN wf_task_txns                       wtt     ON ( wtt.wf_task_id = wt.wf_task_id AND vwpg.wf_proc_txn_id = wtt.wf_proc_txn_id )                                          " &
                    "                                           JOIN organization_users                 ou      ON ( wtt.org_usr_id = ou.org_usr_id )                                                                                       " &
                    "                                           LEFT JOIN wf_carriers                   wc      ON ( wt.wf_carr_id = wc.wf_carr_id )                                                                                        " &
                    "                                   WHERE                                                                                                                                                                               " &
                    "                                           wtt.complete_flag = 'N'                                                                                                                                                     " &
                                                                l_where &
                    "                                   ORDER BY                                                                                                                                                                            " &
                    "                                           Followupdate                                                                                                                                                                " &
                    "                                           , GrpName                                                                                                                                                                   " &
                    "                                           , HCName                                                                                                                                                                    " &
                    "                                           , Provname                                                                                                                                                                  " &
                    "                                           , CarrierName                                                                                                                                                               " &
                    "                                           , wp.display_seq                                                                                                                                                            " &
                    "                                           , wt.display_seq                                                                                                                                                            " &
                    "                                           , TaskCode                                                                                                                                                                  " &
                    "                           ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                    "               )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                OnboardTxns = New OnboardTxns
                OnboardTxns.wf_task_id = dr("wf_task_id").ToString
                OnboardTxns.wf_task_txn_id = dr("wf_task_txn_id").ToString
                OnboardTxns.TaskCode = dr("TaskCode").ToString
                OnboardTxns.TaskDesc = dr("TaskDesc").ToString
                OnboardTxns.ProcessCode = dr("ProcessCode").ToString
                OnboardTxns.ProcessDesc = dr("ProcessDesc").ToString
                OnboardTxns.EntityType = dr("EntityType").ToString
                OnboardTxns.grp_id = dr("grp_id").ToString
                OnboardTxns.GrpNum = dr("GrpNum").ToString
                OnboardTxns.GrpName = dr("GrpName").ToString
                OnboardTxns.hc_id = dr("hc_id").ToString
                OnboardTxns.HCName = IIf(dr("HCName").ToString <> "", dr("HCName").ToString, " ")
                OnboardTxns.pm_res_id = dr("pm_res_id").ToString
                OnboardTxns.TrainerName = dr("TrainerName").ToString
                OnboardTxns.ProvName = IIf(dr("ProvName").ToString <> "", dr("ProvName").ToString, " ")
                OnboardTxns.OwnerName = IIf(dr("OwnerName").ToString <> "", dr("OwnerName").ToString, " ")
                OnboardTxns.CarrierName = IIf(dr("CarrierName").ToString <> "", dr("CarrierName").ToString, " ")
                OnboardTxns.TaskStartDate = dr("TaskStartDate").ToString
                OnboardTxns.TaskFollowupdate = IIf(dr("TaskFollowupdate").ToString <> "", dr("TaskFollowupdate").ToString, " ")
                OnboardTxns.followup_date = dr("followup_date").ToString
                OnboardTxns.wf_proc_txn_id = dr("wf_proc_txn_id").ToString
                OnboardTxns.for_desc = dr("for_desc").ToString
                OnboardTxns.state_code = dr("state_code").ToString
                OnboardTxns.RowCount = dr("RowCount").ToString
                OnboardTxns.ath_trainer_id = dr("ath_trainer_id").ToString
                OnboardTxns.state_condition = dr("state_condition").ToString
                OnboardTxns.wf_carr_id = dr("wf_carr_id").ToString
                OnboardTxns.process_display_seq = dr("process_display_seq").ToString
                OnboardTxns.task_display_seq = dr("task_display_seq").ToString
                OnboardTxns.manually_created_flag = dr("manually_created_flag").ToString
                OnboardTxns.ErrMsg = "SUCCESS"
                OnboardTxnList.Add(OnboardTxns)
            Next

        Catch ex As Exception
            OnboardTxns = New OnboardTxns
            OnboardTxns.ErrMsg = ex.Message.Replace("""", "'")
            OnboardTxnList.Add(OnboardTxns)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OnboardTxnList
    End Function

    Public Class OnboardTxns
        Private _wf_task_id As String
        Private _wf_task_txn_id As String
        Private _TaskCode As String
        Private _TaskDesc As String
        Private _ProcessCode As String
        Private _ProcessDesc As String
        Private _EntityType As String
        Private _grp_id As String
        Private _GrpNum As String
        Private _GrpName As String
        Private _HCName As String
        Private _hc_id As String
        Private _pm_res_id As String
        Private _TrainerName As String
        Private _ProvName As String
        Private _OwnerName As String
        Private _CarrierName As String
        Private _TaskStartDate As String
        Private _TaskFollowupdate As String
        Private _wf_proc_txn_id As String
        Private _for_desc As String
        Private _state_code As String
        Private _followup_date As String
        Private _RowCount As String
        Private _ath_trainer_id As String
        Private _state_condition As String
        Private _wf_carr_id As String
        Private _process_display_seq As String
        Private _task_display_seq As String
        Private _manually_created_flag As String
        Private _ErrMsg As String

        Public Property wf_task_id As String
            Get
                Return _wf_task_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_id <> value Then
                    Me._wf_task_id = value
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

        Public Property TaskCode As String
            Get
                Return _TaskCode
            End Get
            Set(ByVal value As String)
                If Me._TaskCode <> value Then
                    Me._TaskCode = value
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

        Public Property ProcessCode As String
            Get
                Return _ProcessCode
            End Get
            Set(ByVal value As String)
                If Me._ProcessCode <> value Then
                    Me._ProcessCode = value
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

        Public Property grp_id As String
            Get
                Return _grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return _GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property GrpName As String
            Get
                Return _GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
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

        Public Property hc_id As String
            Get
                Return _hc_id
            End Get
            Set(ByVal value As String)
                If Me._hc_id <> value Then
                    Me._hc_id = value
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

        Public Property TrainerName As String
            Get
                Return _TrainerName
            End Get
            Set(ByVal value As String)
                If Me._TrainerName <> value Then
                    Me._TrainerName = value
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

        Public Property TaskStartDate As String
            Get
                Return _TaskStartDate
            End Get
            Set(ByVal value As String)
                If Me._TaskStartDate <> value Then
                    Me._TaskStartDate = value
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

        Public Property wf_proc_txn_id As String
            Get
                Return _wf_proc_txn_id
            End Get
            Set(ByVal value As String)
                If Me._wf_proc_txn_id <> value Then
                    Me._wf_proc_txn_id = value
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

        Public Property state_code As String
            Get
                Return _state_code
            End Get
            Set(ByVal value As String)
                If Me._state_code <> value Then
                    Me._state_code = value
                End If
            End Set
        End Property

        Public Property followup_date As String
            Get
                Return _followup_date
            End Get
            Set(ByVal value As String)
                If Me._followup_date <> value Then
                    Me._followup_date = value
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

        Public Property ath_trainer_id As String
            Get
                Return _ath_trainer_id
            End Get
            Set(ByVal value As String)
                If Me._ath_trainer_id <> value Then
                    Me._ath_trainer_id = value
                End If
            End Set
        End Property

        Public Property state_condition As String
            Get
                Return _state_condition
            End Get
            Set(ByVal value As String)
                If Me._state_condition <> value Then
                    Me._state_condition = value
                End If
            End Set
        End Property

        Public Property wf_carr_id As String
            Get
                Return _wf_carr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_id <> value Then
                    Me._wf_carr_id = value
                End If
            End Set
        End Property

        Public Property process_display_seq As String
            Get
                Return _process_display_seq
            End Get
            Set(ByVal value As String)
                If Me._process_display_seq <> value Then
                    Me._process_display_seq = value
                End If
            End Set
        End Property

        Public Property task_display_seq As String
            Get
                Return _task_display_seq
            End Get
            Set(ByVal value As String)
                If Me._task_display_seq <> value Then
                    Me._task_display_seq = value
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

    'rgOnboardTxn - End

    'rwOnboardTxns - Start   

    'Protected Sub rbSave_Click(sender As Object, e As System.EventArgs) Handles rbSave.Click
    '    Dim l_FileName As String = ""
    '    Dim Attachcon As New OracleConnection
    '    Dim cmd As New OracleCommand
    '    Dim l_ConnStr As New ConnString
    '    Dim result = "SUCCESS"
    '    Dim FollowupDate As String = ""
    '    Dim fName As String = ""
    '    Dim valNotes As String = ""
    '    Dim valDesc As String = ""
    '    Dim valAttType As String = ""
    '    Dim errMsg As New OracleParameter
    '    Attachcon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

    '    If rtbNotes.Text <> "" Then
    '        valNotes = rtbNotes.Text
    '    End If

    '    If rtbDesc.Text <> "" Then
    '        valDesc = rtbNotes.Text
    '    End If

    '    If rcbAttDocType.SelectedValue <> "" Then
    '        valAttType = rcbAttDocType.SelectedValue
    '    End If

    '    Try
    '        Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
    '        If ruAttachment.UploadedFiles.Count > 0 Then
    '            fName = ruAttachment.UploadedFiles.Item(0).FileName
    '            Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
    '            For splchrindex = 0 To SplChr.Length - 1
    '                fName = fName.Replace(SplChr(splchrindex), "_")
    '            Next
    '            Dim uploadAttachFile As UploadedFile = ruAttachment.UploadedFiles.Item(0)
    '            l_FileName = strFilePath & fName
    '            uploadAttachFile.SaveAs(l_FileName, True)

    '        End If

    '        If Not rdpfollowupDate.SelectedDate Is Nothing Then
    '            FollowupDate = Format(rdpfollowupDate.SelectedDate, "MM-dd-yyyy")
    '        End If

    '        Attachcon.Open()
    '        cmd = New OracleCommand("wf_pkg.wf_upd_txns", Attachcon)
    '        cmd.CommandType = Data.CommandType.StoredProcedure
    '        cmd.Parameters.Add("P_WF_TASK_TXN_ID", OracleType.Number, 10).Value = hfwfTaskTxnId.Value
    '        cmd.Parameters.Add("P_WF_RESP_ID", OracleType.Number, 10).Value = hfResponseId.Value
    '        cmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = IIf(FollowupDate <> "", FollowupDate, DBNull.Value)
    '        cmd.Parameters.Add("P_NOTES", OracleType.Clob).Value = IIf(valNotes <> "", valNotes, DBNull.Value)
    '        cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = IIf(fName <> "", fName, DBNull.Value)
    '        cmd.Parameters.Add("P_FILE_DESC", OracleType.VarChar, 60).Value = IIf(valDesc <> "", valDesc, DBNull.Value)
    '        cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = IIf(valAttType <> "", valAttType, DBNull.Value)
    '        cmd.Parameters.Add("P_NETWORK_STATUS", OracleType.VarChar, 80).Value = IIf(rtbNetworkStatus.Text <> "", rtbNetworkStatus.Text, DBNull.Value)
    '        errMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
    '        errMsg.Direction = Data.ParameterDirection.Output
    '        cmd.Parameters.Add(errMsg)
    '        cmd.ExecuteNonQuery()

    '        If errMsg.Value <> "SUCCESS" Then
    '            result = "ERROR|" + errMsg.Value.ToString
    '        End If

    '    Catch ex As Exception
    '        result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
    '    Finally
    '        Attachcon.Close()
    '        cmd.Dispose()
    '    End Try
    'End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTaskTxnDtls(ByVal TaskTxnId As String) As System.Collections.Generic.IList(Of TaskTxnDtl)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim TaskTxnDtl As New TaskTxnDtl
        Dim query As String = String.Empty
        Dim TaskTxnDtlList As New System.Collections.Generic.List(Of TaskTxnDtl)

        If HttpContext.Current.Session("username") Is Nothing Then
            TaskTxnDtl = New TaskTxnDtl
            TaskTxnDtl.ErrMsg = "Session Expired"
            TaskTxnDtlList.Add(TaskTxnDtl)
            Return TaskTxnDtlList
        End If


        Try
            con.Open()

            query = " SELECT " &
                            " TO_CHAR(wttd.resolved_date, 'MM-DD-YYYY')                                                       resolvedon " &
                            " , wttd.resolved_date                                                                            resolved_date " &
                            " , wttd.notes                                                                                    notes " &
                            " , wttd.wf_resp_id                                                                               wf_resp_id " &
                            " , NVL2(wfr.response_desc, wfr.response_desc || ' - ' || wfr.display_description, NULL)          response_desc " &
                            " , wttd.resolved_org_usr_id                                                                      resolved_org_usr_id " &
                            " , ou.username                                                                                   resolverName " &
                            " , wt.task_desc " &
                            " , wttd.wf_task_txn_dtl_id " &
                            " , att.att_id " &
                            " , REPLACE(wttd.network_status,CHR(10),'</br>') network_status" &
                            " , wttd.manually_created_flag                                                                    dtl_manual_create_flag " &
                            " , wftr.wf_term_reason_desc                                                                      termed_reason " &
                    " FROM " &
                            " wf_task_txns                  wtt " &
                            " JOIN wf_task_txn_dtls    		wttd  	ON ( wtt.wf_task_txn_id = wttd.wf_task_txn_id) " &
                            " JOIN wf_tasks      		    wt  	ON ( wtt.wf_task_id = wt.wf_task_id) " &
                            " JOIN organization_users       ou      ON ( wttd.resolved_org_usr_id = ou.org_usr_id ) " &
                            " LEFT JOIN wf_responses        wfr     ON ( wttd.wf_resp_id = wfr.wf_resp_id ) " &
                            " LEFT JOIN wf_term_reasons     wftr    ON ( wttd.wf_term_reason_id = wftr.wf_term_reason_id ) " &
                            " LEFT JOIN attachments         att     ON ( wttd.wf_task_txn_dtl_id = att.wf_task_txn_dtl_id ) " &
                    " WHERE " &
                            " wtt.wf_task_txn_id = " & TaskTxnId &
                    " ORDER BY " &
                            " wttd.resolved_date DESC "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                TaskTxnDtl = New TaskTxnDtl
                TaskTxnDtl.resolvedon = dr("resolvedon").ToString
                TaskTxnDtl.resolved_date = dr("resolved_date").ToString
                TaskTxnDtl.notes = dr("notes").ToString
                TaskTxnDtl.wf_resp_id = dr("wf_resp_id").ToString
                TaskTxnDtl.task_desc = dr("task_desc").ToString
                TaskTxnDtl.response_desc = dr("response_desc").ToString
                TaskTxnDtl.resolved_org_usr_id = dr("resolved_org_usr_id").ToString
                TaskTxnDtl.resolverName = dr("resolverName").ToString
                TaskTxnDtl.wf_task_txn_dtl_id = dr("wf_task_txn_dtl_id").ToString
                TaskTxnDtl.att_id = dr("att_id").ToString
                TaskTxnDtl.network_status = dr("network_status").ToString
                TaskTxnDtl.dtl_manual_create_flag = dr("dtl_manual_create_flag").ToString
                TaskTxnDtl.termed_reason = dr("termed_reason").ToString
                TaskTxnDtl.ErrMsg = "SUCCESS"
                TaskTxnDtlList.Add(TaskTxnDtl)
            Next

        Catch ex As Exception
            TaskTxnDtl = New TaskTxnDtl
            TaskTxnDtl.ErrMsg = ex.Message.Replace("""", "'")
            TaskTxnDtlList.Add(TaskTxnDtl)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TaskTxnDtlList
    End Function

    Public Class TaskTxnDtl
        Private _resolvedon As String
        Private _resolved_date As String
        Private _notes As String
        Private _wf_resp_id As String
        Private _task_desc As String
        Private _response_desc As String
        Private _resolved_org_usr_id As String
        Private _resolverName As String
        Private _wf_task_txn_dtl_id As String
        Private _att_id As String
        Private _network_status As String
        Private _dtl_manual_create_flag As String
        Private _termed_reason As String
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

        Public Property wf_task_txn_dtl_id As String
            Get
                Return _wf_task_txn_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_txn_dtl_id <> value Then
                    Me._wf_task_txn_dtl_id = value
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

        Public Property network_status As String
            Get
                Return _network_status
            End Get
            Set(ByVal value As String)
                If Me._network_status <> value Then
                    Me._network_status = value
                End If
            End Set
        End Property

        Public Property dtl_manual_create_flag As String
            Get
                Return _dtl_manual_create_flag
            End Get
            Set(ByVal value As String)
                If Me._dtl_manual_create_flag <> value Then
                    Me._dtl_manual_create_flag = value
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
    Public Shared Function GetRelatedTask(ByVal ProcTxnId As String, ByVal TaskTxnId As String) As System.Collections.Generic.IList(Of RelatedTask)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_RelatedTask As New RelatedTask
        Dim RelatedTaskList As New System.Collections.Generic.List(Of RelatedTask)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_RelatedTask = New RelatedTask
            l_RelatedTask.ErrMsg = "Session Expired"
            RelatedTaskList.Add(l_RelatedTask)
            Return RelatedTaskList
        End If

        Try
            con.Open()
            query = " SELECT " &
                    " 	    wt.task_code " &
                    " 	    , wp.entity_type " &
                    " 	    , wt.task_desc " &
                    " 	    , wt.wf_task_id " &
                    " 	    , wp.process_desc " &
                    " 	    , wtt.wf_task_txn_id " &
                    "   	, TO_CHAR(wtt.start_date, 'MM-dd-yyyy') start_date " &
                    "    	, TO_CHAR(wtt.completion_date, 'MM-dd-yyyy')                                                            task_completion_date " &
                    "   	, DECODE(wtt.complete_flag, 'Y', rou.username, NULL )                                                   ResolvedOwner " &
                    "   	, DECODE(wtt.complete_flag, 'N', TO_CHAR(wtt.followup_date, 'MM-dd-yyyy'), NULL )                       task_followup_date " &
                    "   	, wtt.complete_flag " &
                    "    	, wtt.wf_task_txn_id " &
                    "       , DECODE(wp.entity_type, 'SCHOOL', 5, 'FACILITY', 4, 'PROVIDER', 3, 'TRAINER', 2, 'CARRIER_SCHOOL', 1)  entity_order " &
                    "  	    , DECODE(wp.entity_type, 'PROV_FACILITY', 1, 'FACILITY', 2, 'SCHOOL', 4 )                              prov_sort_order " &
                    "   	, DECODE(wp.entity_type, 'TRAINER_FACILITY', 1, 'FACILITY', 2, 'SCHOOL', 4)                            trainer_sort_order " &
                    "   	, wp.display_seq                                                                                       process_display_seq " &
                    "   	, wt.display_seq                                                                                       task_display_seq    " &
                    " FROM " &
                    " 	    wf_process_txns 		        wpt " &
                    " 	    JOIN wf_processes       	    wp	    ON ( wp.wf_process_id = wpt.wf_process_id) " &
                    "       JOIN wf_tasks                   wt	    ON ( wp.wf_process_id = wt.wf_process_id) " &
                    "    	JOIN wf_task_txns               wtt     ON ( wpt.wf_proc_txn_id = wtt.wf_proc_txn_id AND wt.wf_task_id = wtt.wf_task_id ) " &
                    "    	JOIN organization_users         ou      ON ( wtt.org_usr_id = ou.org_usr_id ) " &
                    "       LEFT JOIN wf_task_txn_dtls      wttd    ON ( wtt.recent_txn_dtl_id = wttd.wf_task_txn_dtl_id ) " &
                    "       LEFT JOIN wf_responses          wr      ON ( wttd.wf_resp_id = wr.wf_resp_id ) " &
                    "       LEFT JOIN organization_users	rou	    ON ( wttd.resolved_org_usr_id = rou.org_usr_id ) " &
                    " WHERE " &
                    " 	    wtt.wf_task_txn_id  <> " & TaskTxnId &
                    "    	AND EXISTS  (  " &
                    " 		                SELECT 1  " &
                    " 		                FROM  " &
                    " 			                   vw_wf_process_grps vw  " &
                    " 		                WHERE  " &
                    " 			                   vw.wf_proc_txn_id = " & ProcTxnId &
                    "            			        AND (    " &
                                                            " ( " &
                                                                " wpt.grp_id IS NOT NULL AND wpt.grp_id = vw.grp_id " &
                                                                " AND wpt.hc_id IS NULL AND wpt.pm_res_id IS NULL AND wpt.ath_trainer_id IS NULL AND wpt.wf_carr_id IS NULL " &
                                                            " ) " &
                                                            " OR " &
                                                                " ( " &
                                                                    " wpt.wf_carr_id IS NOT NULL AND wpt.wf_carr_id = vw.wf_carr_id " &
                                                                    " AND wpt.hc_id IS NULL AND wpt.pm_res_id IS NULL AND wpt.ath_trainer_id IS NULL  " &
                                                                " ) " &
                                                            " OR " &
                                                                " ( " &
                                                                    " wpt.hc_id IS NOT NULL AND wpt.hc_id = vw.hc_id " &
                                                                    " AND  wpt.pm_res_id IS NULL AND wpt.ath_trainer_id IS NULL AND wpt.wf_carr_id IS NULL  " &
                                                                " ) " &
                                                            " OR " &
                                                                " ( " &
                                                                    " ( wpt.pm_res_id IS NOT NULL AND  wpt.ath_trainer_id IS NULL)   " &
                                                                    " AND (  " &
                                                                            " 	(wpt.hc_id IS NULL AND vw.pm_res_id = wpt.pm_res_id ) " &
                                                                            " 	OR " &
                                                                            " 	(wpt.hc_id IS NOT NULL AND wpt.hc_id = vw.hc_id AND vw.pm_res_id = wpt.pm_res_id  ) " &
                                                                    " ) " &
                                                                " ) " &
                                                            " OR " &
                                                                " (	 " &
                                                                    " ( wpt.ath_trainer_id IS NOT NULL AND wpt.pm_res_id IS NULL) " &
                                                                    " AND (  " &
                                                                        " 	(wpt.hc_id IS NULL AND vw.ath_trainer_id = wpt.ath_trainer_id)   " &
                                                                        " 	OR " &
                                                                        " 	(wpt.hc_id IS NOT NULL AND wpt.hc_id = vw.hc_id AND vw.ath_trainer_id = wpt.ath_trainer_id )   " &
                                                                    " ) " &
                                                                " ) " &
                                                        " )  " &
                    " 	               ) " &
                    " ORDER BY " &
                    "       DECODE(wp.entity_type, 'PROV_FACILITY', prov_sort_order, 'TRAINER_FACILITY', trainer_sort_order, entity_order ) " &
                    "       , wtt.complete_flag desc " &
                    "       , wttd.resolved_org_usr_id NULLS LAST " &
                    "       , process_display_seq " &
                    "       , process_code " &
                    "       , task_display_seq " &
                    "       , task_code "


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_RelatedTask = New RelatedTask
                l_RelatedTask.task_code = dr("task_code").ToString
                l_RelatedTask.task_desc = dr("task_desc").ToString
                l_RelatedTask.process_desc = dr("process_desc").ToString
                l_RelatedTask.start_date = dr("start_date").ToString
                l_RelatedTask.task_followup_date = IIf(dr("task_followup_date").ToString <> "", dr("task_followup_date").ToString, "")
                l_RelatedTask.task_completion_date = IIf(dr("task_completion_date").ToString <> "", dr("task_completion_date").ToString, " ")
                l_RelatedTask.complete_flag = dr("complete_flag").ToString
                l_RelatedTask.ResolvedOwner = dr("ResolvedOwner").ToString
                l_RelatedTask.wf_task_txn_id = dr("wf_task_txn_id").ToString
                l_RelatedTask.entity_type = dr("entity_type").ToString
                l_RelatedTask.process_display_seq = dr("process_display_seq").ToString
                l_RelatedTask.task_display_seq = dr("task_display_seq").ToString
                l_RelatedTask.ErrMsg = "SUCCESS"
                RelatedTaskList.Add(l_RelatedTask)
            Next
        Catch ex As Exception
            l_RelatedTask = New RelatedTask
            l_RelatedTask.ErrMsg = ex.Message.Replace("""", "'")
            RelatedTaskList.Add(l_RelatedTask)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return RelatedTaskList
    End Function

    Public Class RelatedTask
        Private _task_code As String
        Private _task_desc As String
        Private _process_desc As String
        Private _start_date As String
        Private _task_followup_date As String
        Private _task_completion_date As String
        Private _complete_flag As String
        Private _Ownername As String
        Private _ResolvedOwner As String
        Private _wf_task_txn_id As String
        Private _entity_type As String
        Private _process_display_seq As String
        Private _task_display_seq As String
        Private _ErrMsg As String

        Public Property task_code() As String
            Get
                Return Me._task_code
            End Get
            Set(ByVal value As String)
                If Me._task_code <> value Then
                    Me._task_code = value
                End If
            End Set
        End Property

        Public Property task_desc() As String
            Get
                Return Me._task_desc
            End Get
            Set(ByVal value As String)
                If Me._task_desc <> value Then
                    Me._task_desc = value
                End If
            End Set
        End Property

        Public Property process_desc() As String
            Get
                Return Me._process_desc
            End Get
            Set(ByVal value As String)
                If Me._process_desc <> value Then
                    Me._process_desc = value
                End If
            End Set
        End Property

        Public Property start_date() As String
            Get
                Return Me._start_date
            End Get
            Set(ByVal value As String)
                If Me._start_date <> value Then
                    Me._start_date = value
                End If
            End Set
        End Property

        Public Property task_followup_date() As String
            Get
                Return Me._task_followup_date
            End Get
            Set(ByVal value As String)
                If Me._task_followup_date <> value Then
                    Me._task_followup_date = value
                End If
            End Set
        End Property

        Public Property task_completion_date() As String
            Get
                Return Me._task_completion_date
            End Get
            Set(ByVal value As String)
                If Me._task_completion_date <> value Then
                    Me._task_completion_date = value
                End If
            End Set
        End Property

        Public Property complete_flag() As String
            Get
                Return Me._complete_flag
            End Get
            Set(ByVal value As String)
                If Me._complete_flag <> value Then
                    Me._complete_flag = value
                End If
            End Set
        End Property

        Public Property Ownername() As String
            Get
                Return Me._Ownername
            End Get
            Set(ByVal value As String)
                If Me._Ownername <> value Then
                    Me._Ownername = value
                End If
            End Set
        End Property

        Public Property ResolvedOwner() As String
            Get
                Return Me._ResolvedOwner
            End Get
            Set(ByVal value As String)
                If Me._ResolvedOwner <> value Then
                    Me._ResolvedOwner = value
                End If
            End Set
        End Property

        Public Property wf_task_txn_id() As String
            Get
                Return Me._wf_task_txn_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_txn_id <> value Then
                    Me._wf_task_txn_id = value
                End If
            End Set
        End Property

        Public Property entity_type() As String
            Get
                Return Me._entity_type
            End Get
            Set(ByVal value As String)
                If Me._entity_type <> value Then
                    Me._entity_type = value
                End If
            End Set
        End Property

        Public Property process_display_seq() As String
            Get
                Return Me._process_display_seq
            End Get
            Set(ByVal value As String)
                If Me._process_display_seq <> value Then
                    Me._process_display_seq = value
                End If
            End Set
        End Property

        Public Property task_display_seq() As String
            Get
                Return Me._task_display_seq
            End Get
            Set(ByVal value As String)
                If Me._task_display_seq <> value Then
                    Me._task_display_seq = value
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
    Public Shared Function GetResponseDetails(ByVal TaskId As String, ByVal manualy_crtd As String) As System.Collections.Generic.IList(Of ResponseDtls)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_ResponseDetails As New ResponseDtls
        Dim ResponseDetailsList As New System.Collections.Generic.List(Of ResponseDtls)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ResponseDetails = New ResponseDtls
            l_ResponseDetails.ErrMsg = "Session Expired"
            ResponseDetailsList.Add(l_ResponseDetails)
            Return l_ResponseDetails
        End If

        Try
            con.Open()
            query = " SELECT  " &
                        " wr.wf_resp_id " &
                        " , wr.response_desc             " &
                        " , wr.display_description      report_desc " &
                        " , wr.followup_days            " &
                        " , wr.wf_task_id " &
                        " , wr.followup_wf_process_id " &
                        " , wr.followup_wf_task_id " &
                        " , wr.notes                    help_text " &
                        " , NVL2(wt.task_desc, wt.task_desc, wp.process_desc)     followupdesc " &
                        " , NVL2(wt.task_code, wt.task_code, wp.process_code)       followupCode " &
                        " , NVL2(wt.task_code, 'Next Task:', 'Next Process:')       next_title " &
                        " , wr.display_seq  " &
                " FROM " &
                        " wf_responses  wr " &
                        " LEFT JOIN wf_tasks        wt ON ( wt.wf_task_id = wr.followup_wf_task_id ) " &
                        " LEFT JOIN wf_processes    wp ON ( wp.wf_process_id = wr.followup_wf_process_id ) " &
                " WHERE " &
                        " wr.wf_task_id  = " & TaskId &
                        " AND ( 'N' = '" & manualy_crtd & "' OR ('Y' = '" & manualy_crtd & "' AND EXISTS ( SELECT 1 FROM wf_responses WHERE wf_task_id = wr.wf_task_id AND wr.followup_wf_task_id IS NULL AND wr.followup_wf_process_id IS NULL ))) " &
                " ORDER BY " &
                        " wr.display_seq  " &
                        " , wr.response_desc "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_ResponseDetails = New ResponseDtls
                l_ResponseDetails.wf_resp_id = dr("wf_resp_id").ToString
                l_ResponseDetails.response_desc = dr("response_desc").ToString
                l_ResponseDetails.report_desc = dr("report_desc").ToString
                l_ResponseDetails.followup_days = dr("followup_days").ToString
                l_ResponseDetails.help_text = dr("help_text").ToString
                l_ResponseDetails.followupdesc = dr("followupdesc").ToString
                l_ResponseDetails.next_title = dr("next_title").ToString
                l_ResponseDetails.ErrMsg = "SUCCESS"
                ResponseDetailsList.Add(l_ResponseDetails)
            Next

        Catch ex As Exception
            l_ResponseDetails = New ResponseDtls
            l_ResponseDetails.ErrMsg = ex.Message.Replace("""", "'")
            ResponseDetailsList.Add(l_ResponseDetails)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return ResponseDetailsList
    End Function

    Public Class ResponseDtls
        Private _wf_resp_id As String
        Private _response_desc As String
        Private _report_desc As String
        Private _followup_days As String
        Private _help_text As String
        Private _followupdesc As String
        Private _next_title As String
        Private _ErrMsg As String

        Public Property wf_resp_id() As String
            Get
                Return Me._wf_resp_id
            End Get
            Set(ByVal value As String)
                If Me._wf_resp_id <> value Then
                    Me._wf_resp_id = value
                End If
            End Set
        End Property

        Public Property response_desc() As String
            Get
                Return Me._response_desc
            End Get
            Set(ByVal value As String)
                If Me._response_desc <> value Then
                    Me._response_desc = value
                End If
            End Set
        End Property

        Public Property report_desc() As String
            Get
                Return Me._report_desc
            End Get
            Set(ByVal value As String)
                If Me._report_desc <> value Then
                    Me._report_desc = value
                End If
            End Set
        End Property

        Public Property followup_days() As String
            Get
                Return Me._followup_days
            End Get
            Set(ByVal value As String)
                If Me._followup_days <> value Then
                    Me._followup_days = value
                End If
            End Set
        End Property

        Public Property help_text() As String
            Get
                Return Me._help_text
            End Get
            Set(ByVal value As String)
                If Me._help_text <> value Then
                    Me._help_text = value
                End If
            End Set
        End Property

        Public Property followupdesc() As String
            Get
                Return Me._followupdesc
            End Get
            Set(ByVal value As String)
                If Me._followupdesc <> value Then
                    Me._followupdesc = value
                End If
            End Set
        End Property

        Public Property next_title() As String
            Get
                Return Me._next_title
            End Get
            Set(ByVal value As String)
                If Me._next_title <> value Then
                    Me._next_title = value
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

    'rwOnboardTxns - End  

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetListOfAttachment(ByVal WfRespId As String) As System.Collections.Generic.IList(Of ListOfRespAttachment)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_listOfRespAtt As New ListOfRespAttachment
        Dim query As String = String.Empty
        Dim l_listOfRespAttachList As New System.Collections.Generic.List(Of ListOfRespAttachment)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_listOfRespAtt = New ListOfRespAttachment
            l_listOfRespAtt.ErrMsg = "Session Expired"
            l_listOfRespAttachList.Add(l_listOfRespAtt)
            Return l_listOfRespAttachList
        End If


        Try
            con.Open()

            query = " SELECT " &
                            " att.att_id " &
                            " , att.file_name " &
                            " , att.description " &
                            " , at.att_typ_code " &
                    " FROM " &
                            " attachments               att " &
                            " JOIN attachment_types     at   ON ( att.att_typ_id = at.att_typ_id ) " &
                    " WHERE " &
                            "  att.wf_resp_id = " & WfRespId

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_listOfRespAtt = New ListOfRespAttachment
                l_listOfRespAtt.att_id = dr("att_id").ToString
                l_listOfRespAtt.file_name = dr("file_name").ToString
                l_listOfRespAtt.description = dr("description").ToString
                l_listOfRespAtt.att_typ_code = dr("att_typ_code").ToString
                l_listOfRespAtt.ErrMsg = "SUCCESS"
                l_listOfRespAttachList.Add(l_listOfRespAtt)
            Next

        Catch ex As Exception
            l_listOfRespAtt = New ListOfRespAttachment
            l_listOfRespAtt.ErrMsg = ex.Message.Replace("""", "'")
            l_listOfRespAttachList.Add(l_listOfRespAtt)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return l_listOfRespAttachList
    End Function

    Public Class ListOfRespAttachment
        Private _att_id As String
        Private _file_name As String
        Private _description As String
        Private _att_typ_code As String
        Private _ErrMsg As String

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

        Public Property file_name As String
            Get
                Return _file_name
            End Get
            Set(ByVal value As String)
                If Me._file_name <> value Then
                    Me._file_name = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property att_typ_code As String
            Get
                Return _att_typ_code
            End Get
            Set(ByVal value As String)
                If Me._att_typ_code <> value Then
                    Me._att_typ_code = value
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

    Protected Sub btnViewAttach_Click(sender As Object, e As System.EventArgs) Handles btnViewAttach.Click
        Report.ShowBlobDirFile(hfViewAttId.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function SaveWfTaskTxnDtl(ByVal wfTaskTxnId As String, ByVal responseId As String, ByVal followupDate As String,
                                            ByVal notes As String, ByVal TxnDtlAttDox As String, ByVal networkStatus As String) As String

        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("wf_pkg.wf_upd_txns", con)
            cmd.CommandType = CommandType.StoredProcedure

            cmd.Parameters.Add("P_WF_TASK_TXN_ID", OracleType.VarChar, 4000).Value = wfTaskTxnId
            cmd.Parameters.Add("P_WF_RESP_ID", OracleType.VarChar, 10).Value = responseId
            cmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = IIf(followupDate <> "", followupDate, DBNull.Value)
            cmd.Parameters.Add("P_NOTES", OracleType.Clob).Value = IIf(notes <> "", notes, DBNull.Value)
            cmd.Parameters.Add("P_FILE_NAME_XML", OracleType.Clob).Value = IIf(TxnDtlAttDox <> "", TxnDtlAttDox, DBNull.Value)
            cmd.Parameters.Add("P_NETWORK_STATUS", OracleType.VarChar, 20).Value = IIf(networkStatus <> "", networkStatus, DBNull.Value)
            cmd.Parameters.Add("P_WF_TERM_REASON_ID", OracleType.VarChar, 10).Value = DBNull.Value

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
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

    Protected Sub rbAddAttach_Click(sender As Object, e As System.EventArgs) Handles rbAddAttach.Click
        Dim fName As String = ""
        Dim l_FileName As String = ""
        Try
            Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
            If ruAttachment.UploadedFiles.Count > 0 Then
                fName = ruAttachment.UploadedFiles.Item(0).FileName
                Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
                For splchrindex = 0 To SplChr.Length - 1
                    fName = fName.Replace(SplChr(splchrindex), "_")
                Next
                Dim uploadAttachFile As UploadedFile = ruAttachment.UploadedFiles.Item(0)
                l_FileName = strFilePath & fName
                uploadAttachFile.SaveAs(l_FileName, True)
                hfFilename.Value = rcbAttDocType.Text + "|" + rcbAttDocType.SelectedValue + "|" + rtbDesc.Text + "|" + fName
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttachmentType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim AttachQuery As String
        Dim l_connstr As New ConnString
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

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND at.att_typ_code like '{0}' ", matchStr)

        AttachQuery = " SELECT " &
                               " at.att_typ_id " &
                               " , at.att_typ_code          att_typ_code " &
                               " , at.description           description " &
                        " FROM " &
                               " attachment_types     at " &
                       " WHERE " &
                                " at.att_typ_code LIKE 'CRED%'" &
                                EnterKeyCond &
                        " ORDER BY " &
                               " at.att_typ_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Attachcmd As New OracleCommand(AttachQuery, con)
        Dim daAttach As New OracleDataAdapter(Attachcmd)
        Dim dtAttach As New DataTable()

        Try
            con.Open()
            daAttach.Fill(dtAttach)
            For Each dtRow As DataRow In dtAttach.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("att_typ_code").ToString
                itemData.Value = dtRow("att_typ_id").ToString
                itemData.Attributes("description") = dtRow("description").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
        Finally
            dtAttach.Dispose()
            daAttach.Dispose()
            Attachcmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function checkForHcCredInfoId(ByVal hc_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim dr As OracleDataReader
        Dim result As String = "SUCCESS|"

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
        End If

        Try
            con.Open()
            query = " SELECT " &
                        " COUNT (*)   count_hc_cred_info_id " &
                    " FROM " &
                        " hc_cred_info 	 " &
                    " WHERE " &
                         " hc_id = " & hc_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + dr("count_hc_cred_info_id").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function AssignToMe(ByVal WF_TASK_TXN_ID As String, ByVal ORG_USR_ID As String) As String
        Dim result As String = "SUCCESS|"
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
            query = " UPDATE " &
                        " wf_task_txns " &
                    " SET " &
                        " org_usr_id = :P_ORG_USR_ID " &
                    " WHERE " &
                        " wf_task_txn_id = :P_WF_TASK_TXN_ID "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_WF_TASK_TXN_ID", OracleType.Number, 10).Value = WF_TASK_TXN_ID
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = ORG_USR_ID
            cmd.ExecuteNonQuery()

            Return result
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAssignUser(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        query = " SELECT  DISTINCT              " &
                    " ou.org_usr_id           " &
                    " , ou.username	UserId          " &
                    " , ou.first_name " &
                    " , ou.last_name " &
                " FROM                          " &
                    " organization_users ou   " &
                " WHERE   " &
                    " EXISTS ( SELECT 1 FROM dba_role_privs WHERE granted_role = 'ECS_WORKFLOW_USER' AND grantee = ou.username ) " &
                    " OR " &
                    " EXISTS ( SELECT 1 FROM group_amd_billing_info gabi WHERE gabi.acc_mgr_org_usr_id = ou.org_usr_id) " &
                " ORDER BY " &
                    " ou.first_name "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProcess As New OracleDataAdapter(cmd)
        Dim dtProcess As New DataTable()

        Try
            con.Open()
            daProcess.Fill(dtProcess)

            For Each dtRow As DataRow In dtProcess.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("org_usr_id").ToString()
                itemData.Text = dtRow("UserId").ToString()
                itemData.Attributes("first_name") = dtRow("first_name").ToString
                itemData.Attributes("last_name") = dtRow("last_name").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtProcess.Dispose()
            daProcess.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTermReason(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        query = " SELECT " &
                    " wtr.wf_term_reason_id         " &
                    " , wtr.wf_term_reason_code     " &
                    " , wtr.wf_term_reason_desc     " &
                " FROM  " &
                    " wf_term_reasons         wtr   " &
                " ORDER BY " &
                    " wtr.wf_term_reason_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProcess As New OracleDataAdapter(cmd)
        Dim dtProcess As New DataTable()

        Try
            con.Open()
            daProcess.Fill(dtProcess)

            For Each dtRow As DataRow In dtProcess.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("wf_term_reason_id").ToString()
                itemData.Text = dtRow("wf_term_reason_desc").ToString()
                itemData.Attributes("wf_term_reason_code") = dtRow("wf_term_reason_code").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtProcess.Dispose()
            daProcess.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function SaveMassTerm(ByVal wfTaskTxnId As String, ByVal wfTermReasonId As String, ByVal notes As String) As String

        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("wf_pkg.wf_upd_txns", con)
            cmd.CommandType = CommandType.StoredProcedure

            cmd.Parameters.Add("P_WF_TASK_TXN_ID", OracleType.VarChar, 4000).Value = wfTaskTxnId
            cmd.Parameters.Add("P_WF_RESP_ID", OracleType.VarChar, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = DBNull.Value
            cmd.Parameters.Add("P_NOTES", OracleType.Clob).Value = notes
            cmd.Parameters.Add("P_FILE_NAME_XML", OracleType.Clob).Value = DBNull.Value
            cmd.Parameters.Add("P_NETWORK_STATUS", OracleType.VarChar, 20).Value = DBNull.Value
            cmd.Parameters.Add("P_WF_TERM_REASON_ID", OracleType.VarChar, 20).Value = wfTermReasonId

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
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
End Class
