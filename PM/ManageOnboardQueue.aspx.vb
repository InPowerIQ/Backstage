'================================================================================================================================================
' Purpose : To initiate the Onboard Transactions
''
'    Who                          When              Purpose
''  --------                    ----------        ------------
''  Vijaya Vaishnavi J M        02-Sep-2018         Initial
''
''  Vijaya Vaishnavi J M        14-Sep-2018         Changes done in GetOnboardTask query and removed Context(hc_id) in GetTrainer
''                                                  Multiselect option for rcbProvider, rcbTrainer combobox, Added athletic_billing_center_flag in GetHealthCenter function
''  Vijaya Vaishnavi J M        30-Nov-2018         Removed display_flag in GetHeathCenter, GetProvider, GetTrainer functions, Removed Filter="StartsWith" in rcbGroup.
''  Vijaya Vaishnavi J M        07-Dec-2018         Added loopcount variable in CreateQueue function while adding multiple Provider, Trainer
''  Vijaya Vaishnavi J M        10-Dec-2018         Changed loopcount variable as Integer in CreateQueue function
''  Vijaya Vaishnavi J M        14-Feb-2019         Added display_flag in GetHeathCenter, GetProvider, GetTrainer functions, added also certified_trainer_flag in GetTrainer.
''  Sarulatha T S               05-Mar-2019         Added Process Task Override rule for reinitiating process and task
''  Sarulatha T S               21-Mar-2019         Removed Left Join in GetOnboardProcess and GetOnboardTask, Added refresh button for Process grid.
''  Vijaya Vaishnavi J M        01-Apr-2019         To enable Override flag only when single Process/Task is selected.
''  Poorna K                    10-Apr-2020         Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class PM_ManageOnboardQueue
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbGroup.Focus()
        rbClearAll.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetHeathCenter(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        If context("entity_type") = "TRAINER_FACILITY" Then
            l_where = " AND hc.athletic_billing_center_flag = 'Y' "
        Else
            l_where = " OR hc.athletic_billing_center_flag = 'Y' "
        End If

        query = " SELECT " & _
                        " hc.hc_name " & _
                        " , hc.hc_id " & _
                        " , hc.amd_facility_code " & _
                " FROM " & _
                        " health_centers hc " & _
                " WHERE " & _
                        " hc.grp_id = " & context("grp_id").ToString &
                        " AND ( " & _
                                " hc.display_flag = 'Y'" & _
                                l_where & _
                            " ) " & _
                " ORDER BY " & _
                        " hc.hc_name "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each drPayServices As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("hc_id").ToString
                itemData.Text = drPayServices("amd_facility_code").ToString
                itemData.Attributes("amd_facility_code") = drPayServices("amd_facility_code").ToString
                itemData.Attributes("hc_name") = drPayServices("hc_name").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProvider(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()
        Dim HC_ID As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        If context("hc_id").ToString <> "" Then
            HC_ID = " AND hc.hc_id = " & context("hc_id").ToString
        End If

        query = " SELECT DISTINCT " & _
                            " pmr.pm_res_id " & _
                            " , pmr.first_name " & _
                            " , pmr.name " & _
                            " , TRIM(pmr.first_name  || NVL2(pmr.middle_initial, ' ' || pmr.middle_initial, '') || ' ' || pmr.name || ' ' || pmr.title)         full_name " & _
                " FROM " & _
                            " pm_resources                              pmr " & _
                            " LEFT JOIN pm_prov_facility_lookup         ppfl    ON ( ppfl.pm_res_id = pmr.pm_res_id ) " & _
                            " LEFT JOIN health_centers                  hc      ON ( hc.hc_id = ppfl.hc_id ) " & _
                " WHERE " & _
                            " pmr.grp_id = " & context("grp_id").ToString & _
                            " AND pmr.resource_type = 'P' " &
                            " AND pmr.display_flag = 'Y' " & _
                            HC_ID &
                " ORDER BY " & _
                            " pmr.first_name " &
                            " , pmr.name "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each drPayServices As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("pm_res_id").ToString
                itemData.Text = drPayServices("full_name").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTrainer(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        query = " SELECT " & _
                    " ath_trainer_id " & _
                    " , first_name " & _
                    " , last_name  " & _
                    " , first_name || ' ' || last_name     trainer_name " & _
                " FROM " & _
                    " athletic_trainers  " & _
                " WHERE  " & _
                    " grp_id = " & context("grp_id").ToString &
                    " AND display_flag = 'Y'" &
                    " AND certified_trainer_flag = 'Y' " &
                " ORDER BY " & _
                    " first_name, last_name "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each drPayServices As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("ath_trainer_id").ToString
                itemData.Text = drPayServices("trainer_name").ToString
                itemData.Attributes("first_name") = drPayServices("first_name").ToString
                itemData.Attributes("last_name") = drPayServices("last_name").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    "   wf_carr_id " & _
                    " , wf_carr_code " & _
                    " , wf_carr_name " & _
                " FROM " & _
                    " wf_Carriers " & _
                " ORDER BY " & _
                    " wf_carr_code"

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("wf_carr_code").ToString()
                itemData.Value = dtRow("wf_carr_id").ToString()
                itemData.Attributes("wf_carr_name") = dtRow("wf_carr_name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    ''Create Queue 

    <WebMethod(EnableSession:=True)>
    Public Shared Function CreateQueue(ByVal EntityType As String, ByVal Grp_Id As String, ByVal Hc_Id As String, ByVal Pm_res_Id As String,
                                       ByVal Ath_trainer_Id As String, ByVal CarrierId As String, ByVal ProcessId As String, ByVal TaskId As String,
                                       ByVal proc_ovride_flag As String, ByVal task_ovride_flag As String) As String

        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, ProcessCount, StartTime As OracleParameter
        Dim result As String = "SUCCESS"
        Dim pm_res_id_count As String = ""
        pm_res_id_count = Pm_res_Id.ToString.Split("|").Length
        Dim ath_tra_id_count As String = ""
        ath_tra_id_count = Ath_trainer_Id.ToString.Split("|").Length
        Dim loopcount As Integer = 1
        Dim l_Pm_Res_Id As String = ""
        Dim l_Ath_Trainer_Id As String = ""
        Dim l_ProcessCount As String = ""
        Dim l_startTime As String = ""

        If Pm_res_Id <> "" Then
            loopcount = pm_res_id_count
        ElseIf Ath_trainer_Id <> "" Then
            loopcount = ath_tra_id_count
        End If

        For i = 0 To loopcount - 1
            Try
                con.Open()
                cmd = New OracleCommand("wf_pkg.wf_init_txns", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_ENTITY_TYPE", OracleType.VarChar, 20).Value = EntityType
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = Grp_Id
                cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = IIf(Hc_Id <> "", Hc_Id, DBNull.Value)
                If Pm_res_Id <> "" Then
                    If Pm_res_Id.Split("|").Length > 0 Then
                        l_Pm_Res_Id = Pm_res_Id.Split("|")(i)
                    Else
                        l_Pm_Res_Id = ""
                    End If
                Else
                    l_Pm_Res_Id = ""
                End If
                If Ath_trainer_Id <> "" Then
                    If Ath_trainer_Id.Split("|").Length > 0 Then
                        l_Ath_Trainer_Id = Ath_trainer_Id.Split("|")(i)
                    Else
                        l_Ath_Trainer_Id = ""
                    End If
                End If
                cmd.Parameters.Add("P_PM_RES_ID", OracleType.VarChar, 10).Value = IIf(l_Pm_Res_Id <> "", l_Pm_Res_Id, DBNull.Value)
                cmd.Parameters.Add("P_ATH_TRAINER_ID", OracleType.VarChar, 10).Value = IIf(l_Ath_Trainer_Id <> "", l_Ath_Trainer_Id, DBNull.Value)
                cmd.Parameters.Add("P_WF_CARR_ID", OracleType.Number, 10).Value = IIf(CarrierId <> "", CarrierId, DBNull.Value)
                cmd.Parameters.Add("P_WF_PROCESS_ID", OracleType.Number, 10).Value = IIf(ProcessId <> "", ProcessId, DBNull.Value)
                cmd.Parameters.Add("P_WF_TASK_ID", OracleType.Number, 10).Value = IIf(TaskId <> "", TaskId, DBNull.Value)
                cmd.Parameters.Add("P_SOURCE_TASK_TXN_ID", OracleType.Number, 10).Value = DBNull.Value
                cmd.Parameters.Add("P_PROCESS_OVERRIDE_FLAG", OracleType.VarChar, 1).Value = proc_ovride_flag
                cmd.Parameters.Add("P_TASK_OVERRIDE_FLAG", OracleType.VarChar, 1).Value = task_ovride_flag
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                ProcessCount = New OracleParameter("P_PROC_TXN_CNT", OracleType.Number, 2)
                ProcessCount.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ProcessCount)
                StartTime = New OracleParameter("P_START_TIME", OracleType.Char, 60)
                StartTime.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(StartTime)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                StartTime.Value = StartTime.Value.ToString().Trim()
                If l_ProcessCount = "" Then
                    l_ProcessCount = ProcessCount.Value.ToString
                Else
                    l_ProcessCount = l_ProcessCount + ProcessCount.Value
                End If
                If l_startTime = "" Then
                    l_startTime = StartTime.Value.ToString
                End If
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
                Return result
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        Next
        result = result + "|" + l_ProcessCount + "|" + l_startTime
        Return result
    End Function

    ''rgOnboardProcess

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOnboardProcess(ByVal entity As String, ByVal grp_id As String, ByVal hc_id As String, ByVal pm_res_id As String,
                                                ByVal ath_trainer_id As String, ByVal wf_carr_id As String, ByVal starttime As String) As System.Collections.Generic.IList(Of OnboardProcessClass)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim OnboardProcess As New OnboardProcessClass
        Dim query As String = String.Empty
        Dim OnboardProcessList As New System.Collections.Generic.List(Of OnboardProcessClass)
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            OnboardProcess = New OnboardProcessClass
            OnboardProcess.ErrMsg = "Session Expired"
            OnboardProcessList.Add(OnboardProcess)
            Return OnboardProcess
        End If

        If entity = "SCHOOL" Then
            l_where = " AND wfpt.grp_id = " & grp_id
        ElseIf entity = "FACILITY" Then
            l_where = " AND wfpt.hc_id = " & hc_id
        ElseIf entity = "PROVIDER" Then
            l_where = " AND wfpt.pm_res_id = REGEXP_SUBSTR( wfpt.pm_res_id, '" & pm_res_id & "' ) "
        ElseIf entity = "TRAINER" Then
            l_where = " AND wfpt.ath_trainer_id = REGEXP_SUBSTR( wfpt.ath_trainer_id, '" & ath_trainer_id & "' ) "
        ElseIf entity = "PROV_FACILITY" Then
            l_where = " AND wfpt.hc_id = " & hc_id & " AND wfpt.pm_res_id  = REGEXP_SUBSTR( wfpt.pm_res_id, '" & pm_res_id & "' ) "
        ElseIf entity = "TRAINER_FACILITY" Then
            l_where = " AND wfpt.hc_id = " & hc_id & " AND wfpt.ath_trainer_id = REGEXP_SUBSTR( wfpt.ath_trainer_id, '" & ath_trainer_id & "' )"
        ElseIf entity = "CARRIER_SCHOOL" Then
            l_where = " AND wfpt.wf_carr_id = " & wf_carr_id
        End If


        Try
            con.Open()

            query = " SELECT " &
                            " wfp.wf_process_id " &
                            " , wfp.entity_type " &
                            " , wfp.process_code " &
                            " , wfp.process_desc " &
                            " , wfpt.wf_proc_txn_id " &
                            " , TO_CHAR(wfpt.start_date, 'MM-dd-yyyy')                                                              start_date" &
                            " , DECODE(NVL(wfpt.complete_flag, 'NA'), 'Y', 'COMPLETED', 'N', 'NOT COMPLETED', 'NOT STARTED')        process_status " &
                            " , wfpt.start_date " &
                            " , LISTAGG ( DECODE(wfpt.start_date, NULL,  " &
                            "               DECODE(wfcp.process_code, NULL, 'STATE - '|| ps.state_code || ' needs to be ' || wfc.condition || 'D'  " &
                            "               ,  'PROCESS - '|| wfcp.process_code || ' needs to be completed' )  " &
                            "               , null ), CHR(10)) WITHIN GROUP (ORDER BY wfc.wf_cond_id )                                 dep_cond " &
                            " , CASE WHEN TO_CHAR(wfpt.start_date,'MM-dd-yyyy HH:MI:SS AM') >= '" & starttime & "' THEN 'Y'ELSE 'N' END            highlightProcess " &
                            " , TO_CHAR(wfpt.completion_date,'MM-dd-yyyy')                                                          completion_date " &
                            " , NVL( pm_pkg.get_resource_name(wfpt.pm_res_id),  " &
                            "       ( SELECT first_name || ' ' || last_name FROM athletic_trainers WHERE ath_trainer_id = wfpt.ath_trainer_id ))  provider_trainer_name " &
                            " , wfpt.manually_created_flag " &
                    " FROM " &
                            " wf_processes                      wfp     " &
                            " JOIN wf_process_txns              wfpt 	ON ( wfpt.wf_process_id = wfp.wf_process_id " & l_where & " ) " &
                            " LEFT JOIN wf_conditions           wfc     ON ( wfp.wf_process_id = wfc.wf_process_id ) " &
                            " LEFT JOIN wf_processes            wfcp    ON ( wfc.cond_wf_process_id = wfcp.wf_process_id ) " &
                            " LEFT JOIN payroll_states          ps      ON ( wfc.cond_payroll_state_id = ps.payroll_state_id ) " &
                    " WHERE " &
                            " wfp.entity_type = '" & entity & "'" &
                    " GROUP BY " &
                            " wfp.wf_process_id " &
                            " , wfp.entity_type " &
                            " , wfp.process_code " &
                            " , wfp.process_desc " &
                            " , wfpt.wf_proc_txn_id " &
                            " , wfpt.start_date " &
                            " , wfpt.complete_flag " &
                            " , wfpt.completion_date " &
                            " , wfpt.ath_trainer_id " &
                            " , wfpt.pm_res_id " &
                            " , wfpt.manually_created_flag " &
                    " ORDER BY" &
                            " process_status " &
                            " , wfp.process_code "


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                OnboardProcess = New OnboardProcessClass
                OnboardProcess.wf_process_id = dr("wf_process_id").ToString
                OnboardProcess.entity_type = dr("entity_type").ToString
                OnboardProcess.process_code = dr("process_code").ToString
                OnboardProcess.process_desc = dr("process_desc").ToString
                OnboardProcess.wf_proc_txn_id = dr("wf_proc_txn_id").ToString
                OnboardProcess.start_date = dr("start_date").ToString
                OnboardProcess.status = dr("process_status").ToString
                OnboardProcess.dep_cond = dr("dep_cond").ToString
                OnboardProcess.highlightProcess = dr("highlightProcess").ToString
                OnboardProcess.completion_date = dr("completion_date").ToString
                OnboardProcess.provider_trainer_name = dr("provider_trainer_name").ToString
                OnboardProcess.manually_created_flag = dr("manually_created_flag").ToString
                OnboardProcess.ErrMsg = "SUCCESS"
                OnboardProcessList.Add(OnboardProcess)
            Next

        Catch ex As Exception
            OnboardProcess = New OnboardProcessClass
            OnboardProcess.ErrMsg = ex.Message.Replace("""", "'")
            OnboardProcessList.Add(OnboardProcess)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OnboardProcessList
    End Function

    Public Class OnboardProcessClass
        Private _wf_process_id As String
        Private _entity_type As String
        Private _process_code As String
        Private _process_desc As String
        Private _wf_proc_txn_id As String
        Private _start_date As String
        Private _status As String
        Private _dep_cond As String
        Private _highlightProcess As String
        Private _completion_date As String
        Private _provider_trainer_name As String
        Private _manually_created_flag As String
        Private _ErrMsg As String

        Public Property wf_process_id As String
            Get
                Return _wf_process_id
            End Get
            Set(ByVal value As String)
                If Me._wf_process_id <> value Then
                    Me._wf_process_id = value
                End If
            End Set
        End Property

        Public Property entity_type As String
            Get
                Return _entity_type
            End Get
            Set(ByVal value As String)
                If Me._entity_type <> value Then
                    Me._entity_type = value
                End If
            End Set
        End Property

        Public Property process_code As String
            Get
                Return _process_code
            End Get
            Set(ByVal value As String)
                If Me._process_code <> value Then
                    Me._process_code = value
                End If
            End Set
        End Property

        Public Property process_desc As String
            Get
                Return _process_desc
            End Get
            Set(ByVal value As String)
                If Me._process_desc <> value Then
                    Me._process_desc = value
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

        Public Property start_date As String
            Get
                Return _start_date
            End Get
            Set(ByVal value As String)
                If Me._start_date <> value Then
                    Me._start_date = value
                End If
            End Set
        End Property

        Public Property status As String
            Get
                Return _status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property dep_cond As String
            Get
                Return _dep_cond
            End Get
            Set(ByVal value As String)
                If Me._dep_cond <> value Then
                    Me._dep_cond = value
                End If
            End Set
        End Property

        Public Property highlightProcess As String
            Get
                Return _highlightProcess
            End Get
            Set(ByVal value As String)
                If Me._highlightProcess <> value Then
                    Me._highlightProcess = value
                End If
            End Set
        End Property

        Public Property completion_date As String
            Get
                Return _completion_date
            End Get
            Set(ByVal value As String)
                If Me._completion_date <> value Then
                    Me._completion_date = value
                End If
            End Set
        End Property

        Public Property provider_trainer_name As String
            Get
                Return _provider_trainer_name
            End Get
            Set(ByVal value As String)
                If Me._provider_trainer_name <> value Then
                    Me._provider_trainer_name = value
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

    ''rgOnboardTasks

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOnboardTask(ByVal wf_process_id As String, ByVal wf_proc_txn_id As String, ByVal starttime As String) As System.Collections.Generic.IList(Of OnboardTaskClass)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim OnboardTask As New OnboardTaskClass
        Dim query As String = String.Empty
        Dim OnboardTaskList As New System.Collections.Generic.List(Of OnboardTaskClass)
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            OnboardTask = New OnboardTaskClass
            OnboardTask.ErrMsg = "Session Expired"
            OnboardTaskList.Add(OnboardTask)
            Return OnboardTask
        End If

        If wf_proc_txn_id <> "" Then
            l_where = " AND wtt.wf_proc_txn_id = " & wf_proc_txn_id
        End If

        Try
            con.Open()

            query = " SELECT " &
                            " wtt.wf_task_txn_id " &
                            " , wt.wf_task_id " &
                            " , wt.task_code " &
                            " , wt.task_desc " &
                            " , wtt.start_date " &
                            " , TO_CHAR(wtt.start_date, 'MM-DD-YYYY')		                                                        task_start_date " &
                            " , DECODE(NVL(wtt.complete_flag, 'NA'), 'Y', 'COMPLETED', 'N','NOT COMPLETED', 'NOT STARTED')	        task_status " &
                            " , LISTAGG ( DECODE(wtt.start_date, NULL, " &
                                            " DECODE(wfcp.process_code, NULL,  " &
                                                " DECODE(ps.state_code, null,   " &
                                                    " NVL2(wfct.task_code , wfct.task_code|| ' needs to be completed' , null)  " &
                                                    " , ps.state_code|| ' needs to be ' || wfc.condition || 'D' ) " &
                                                    " ,  wfcp.process_code || ' needs to be completed' ) " &
                                                    " , null ), CHR(10)) WITHIN GROUP (ORDER BY wfc.wf_cond_id )                    dep_cond " &
                            " , DECODE( TO_CHAR(wtt.start_date,'MM-dd-yyyy HH:MI:SS AM'),'" & starttime & "' , 'Y','N' )            highlightTask " &
                            " , TO_CHAR(wtt.completion_date, 'MM-DD-YYYY')                                                          completion_date" &
                            " , NVL2(wtt.completion_date, ou.username, null)         ResolvedOwner " &
                            " , tou.username " &
                            " , wtt.manually_created_flag " &
                    " FROM " &
                            " wf_tasks			                wt " &
                            " JOIN wf_task_txns	                wtt	        ON ( wt.wf_task_id = wtt.wf_task_id " & l_where & " ) " &
                            " LEFT JOIN wf_conditions           wfc         ON ( wt.wf_task_id = wfc.wf_task_id ) " &
                            " LEFT JOIN wf_processes            wfcp        ON ( wfc.cond_wf_process_id = wfcp.wf_process_id ) " &
                            " LEFT JOIN wf_tasks	            wfct        ON ( wfc.cond_wf_task_id = wfct.wf_task_id ) " &
                            " LEFT JOIN payroll_states          ps          ON ( wfc.cond_payroll_state_id = ps.payroll_state_id ) " &
                            " LEFT JOIN wf_task_txn_dtls        wttd        ON ( wtt.recent_txn_dtl_id = wttd.wf_task_txn_dtl_id ) " &
                            " LEFT JOIN organization_users      tou         ON ( wtt.org_usr_id = tou.org_usr_id ) " &
                            " LEFT JOIN organization_users      ou          ON ( wttd.resolved_org_usr_id = ou.org_usr_id ) " &
                    " WHERE " &
                            " wt.wf_process_id = " & wf_process_id &
                    " GROUP BY " &
                             " wtt.wf_task_txn_id " &
                             " , wt.wf_task_id " &
                             " , wt.task_code " &
                             " , wt.task_desc " &
                             " , wtt.start_date " &
                             " , wtt.complete_flag " &
                             " , wtt.completion_date " &
                             " , ou.username " &
                             " , tou.username " &
                             " , wtt.manually_created_flag " &
                    " ORDER BY " &
                            " task_status " &
                            " , task_code "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                OnboardTask = New OnboardTaskClass
                OnboardTask.wf_task_txn_id = dr("wf_task_txn_id").ToString
                OnboardTask.wf_task_id = dr("wf_task_id").ToString
                OnboardTask.task_code = dr("task_code").ToString
                OnboardTask.task_desc = dr("task_desc").ToString
                OnboardTask.task_start_date = dr("task_start_date").ToString
                OnboardTask.task_status = dr("task_status").ToString
                OnboardTask.start_date = dr("start_date").ToString
                OnboardTask.dep_cond = dr("dep_cond").ToString
                OnboardTask.highlightTask = dr("highlightTask").ToString
                OnboardTask.completion_date = IIf(dr("completion_date").ToString <> "", dr("completion_date").ToString, " ")
                OnboardTask.ResolvedOwner = dr("ResolvedOwner").ToString
                OnboardTask.username = dr("username").ToString
                OnboardTask.manually_created_flag = dr("manually_created_flag").ToString
                OnboardTask.ErrMsg = "SUCCESS"
                OnboardTaskList.Add(OnboardTask)
            Next

        Catch ex As Exception
            OnboardTask = New OnboardTaskClass
            OnboardTask.ErrMsg = ex.Message.Replace("""", "'")
            OnboardTaskList.Add(OnboardTask)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OnboardTaskList
    End Function

    Public Class OnboardTaskClass
        Private _wf_task_txn_id As String
        Private _wf_task_id As String
        Private _task_code As String
        Private _task_desc As String
        Private _task_start_date As String
        Private _start_date As String
        Private _task_status As String
        Private _dep_cond As String
        Private _highlightTask As String
        Private _completion_date As String
        Private _ResolvedOwner As String
        Private _username As String
        Private _manually_created_flag As String
        Private _ErrMsg As String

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

        Public Property task_code As String
            Get
                Return _task_code
            End Get
            Set(ByVal value As String)
                If Me._task_code <> value Then
                    Me._task_code = value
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

        Public Property task_start_date As String
            Get
                Return _task_start_date
            End Get
            Set(ByVal value As String)
                If Me._task_start_date <> value Then
                    Me._task_start_date = value
                End If
            End Set
        End Property

        Public Property start_date As String
            Get
                Return _start_date
            End Get
            Set(ByVal value As String)
                If Me._start_date <> value Then
                    Me._start_date = value
                End If
            End Set
        End Property

        Public Property task_status As String
            Get
                Return _task_status
            End Get
            Set(ByVal value As String)
                If Me._task_status <> value Then
                    Me._task_status = value
                End If
            End Set
        End Property

        Public Property dep_cond As String
            Get
                Return _dep_cond
            End Get
            Set(ByVal value As String)
                If Me._dep_cond <> value Then
                    Me._dep_cond = value
                End If
            End Set
        End Property

        Public Property highlightTask() As String
            Get
                Return Me._highlightTask
            End Get
            Set(ByVal value As String)
                If Me._highlightTask <> value Then
                    Me._highlightTask = value
                End If
            End Set
        End Property

        Public Property completion_date() As String
            Get
                Return Me._completion_date
            End Get
            Set(ByVal value As String)
                If Me._completion_date <> value Then
                    Me._completion_date = value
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

        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property

        Public Property manually_created_flag() As String
            Get
                Return Me._manually_created_flag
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

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetProcess(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        query = " SELECT " &
                        " wf_process_id " &
                        " , entity_type " &
                        " , process_code " &
                        " , process_desc " &
                " FROM " &
                        " wf_processes " &
                " WHERE " &
                        " entity_type = '" & context("entity_type").ToString & "'" &
                        " AND active_flag = 'Y' " &
                " ORDER BY " &
                        " process_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each drPayServices As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("wf_process_id").ToString
                itemData.Text = drPayServices("process_code").ToString
                itemData.Attributes("process_desc") = drPayServices("process_desc").ToString
                itemData.Attributes("entity_type") = drPayServices("entity_type").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTask(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()
        Dim l_where As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        If context("wf_process_id").ToString <> "" Then
            l_where = " AND wp.wf_process_id = " & context("wf_process_id").ToString
        End If

        query = " SELECT " &
                        " wt.wf_task_id " &
                        " , wt.task_code " &
                        " , wt.task_desc " &
                        " , wp.process_code " &
                        " , wp.process_desc " &
                " FROM " &
                        " wf_tasks                  wt " &
                        " JOIN wf_processes         wp      ON ( wt.wf_process_id = wp.wf_process_id ) " &
                " WHERE " &
                        " wt.active_flag = 'Y' " &
                        " AND wp.entity_type = '" & context("entity_type").ToString & "'" &
                        l_where &
                " ORDER BY " &
                           " wp.process_code " &
                           " , wt.task_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each drPayServices As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = drPayServices("wf_task_id").ToString
                itemData.Text = drPayServices("task_code").ToString
                itemData.Attributes("task_desc") = drPayServices("task_desc").ToString
                itemData.Attributes("process_code") = drPayServices("process_code").ToString
                itemData.Attributes("process_desc") = drPayServices("process_desc").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

End Class
