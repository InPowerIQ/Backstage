'=======================================================================================================================
'' Purpose : To Generate OnboardDashBoard Report.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Anuranjana A         12-Sep-2018           Initial
''
''  Anuranjana A         14-Sep-2018           To Set ALL for Group and Process Combobox
''
''  Anuranjana A         16-Nov-2018           Changed Report calling path via New web service 
''
''  Deepika G            03-Dec-2018           Removed EnableLoadOnDemand Property in rcbGroup Combobox and Filter condition changes.
''
''  Deepika G            16-Jan-2019           To change the Excel format to xlsx           
' ======================================================================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class PM_OnboardDashBoardReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    ''Added by Anuranjana A on  16-Nov-2018 for Report calling path via New web service 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunDashboardReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "OnboardDashboard", ParamList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim whereCond As String = ""
        Dim l_connStr As New ConnString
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

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        query = " SELECT " & _
                            " g.name name " & _
                            " , g.grp_num " & _
                            " , g.grp_id " & _
                " FROM " & _
                            "  groups g " & _
                " WHERE " & _
                           " g.school_flag = 'Y' " & _
                            EnterKeyCond &
                 " ORDER BY " & _
                            " g.name "


        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)
            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Text = dtRow("grp_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString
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
            dt.Dispose()
            da.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProcess(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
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

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( entity_type like '{0}' OR process_code LIKE '{0}'  ) ", matchStr)

        query = " SELECT " & _
                    " wf_process_id " & _
                    " , process_code " & _
                    " , entity_type " & _
                    " , process_desc " & _
                " FROM " & _
                    " wf_processes wp " & _
                " WHERE " & _
                    " active_flag  = 'Y' " & _
                    " AND EXISTS (  " & _
                        " SELECT " & _
                            " 1 " & _
                        " FROM " & _
                            " wf_tasks          wt " & _
                            " JOIN wf_responses wr  ON ( wt.wf_task_id = wr.wf_task_id ) " & _
                        " WHERE " & _
                            " wp.wf_process_id = wt.wf_process_id " & _
                    " ) " & _
                     EnterKeyCond &
                " ORDER BY " & _
                    " active_flag desc  " & _
                    " , entity_type " & _
                    " , process_code "


        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("process_code").ToString()
                itemData.Value = dtRow("wf_process_id").ToString()
                itemData.Attributes("entity_type") = dtRow("entity_type").ToString()
                itemData.Attributes("process_desc") = dtRow("process_desc").ToString()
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

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
