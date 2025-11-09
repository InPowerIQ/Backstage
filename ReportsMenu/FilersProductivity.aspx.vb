'========================================================================
' Purpose : To create Filers Productivity Report 
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Prem.K              06/17/2016     Initial 
'' 
'' Freeda.S.N          09/16/2016     To add AjaxLoading Panel
''
'' K.K.premkumar       11-07-2016   To  changed new date to ret date
''
'' Sabintaj J                01-14-2020   Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_FilersProductivity
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbUser.OnClientSelectedIndexChanged = "rcbUser_SelectedIndexChanged"
        rcbUser.Width = "140"
        rcbUser.Focus()
        rcbUser.TabIndex = 1
        If Not IsPostBack Then
            rdpFromDate.SelectedDate = Today.Date
            rdptoDate.SelectedDate = Date.Today
        End If

        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFilersProductivity(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""
        Dim l_sqlconnstr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper.Replace("'", "''")
            EnterKeyCond = String.Format(" AND (org.username LIKE '{0}%'  )", matchStr)

            query = "SELECT " & _
                           " org.org_usr_id" & _
                           " ,org.userName " & _
                           " ,org.Last_Name " & _
                           " ,org.First_Name" & _
                           " , org.last_name || decode(org.first_name,null, '  ', ',  ') || org.first_name    FullName " & _
                    " FROM " & _
                           " organization_users org " & _
                   " WHERE " & _
                         "exists (SELECT distinct grantee FROM dba_role_privs WHERE grantee = org.username and granted_role IN ('ECS_SUPER_USER','ECS_CLAIM_ADMIN','ECS_CLAIM_SCANNER')) " & _
                         EnterKeyCond & _
                    " ORDER BY " & _
                            " org.username "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGetClaimProductivity As New OracleDataAdapter(cmd)
            Dim dtGetClaimProductivity As New DataTable()

            Try
                con.Open()
                daGetClaimProductivity.Fill(dtGetClaimProductivity)

                For Each dtRow As DataRow In dtGetClaimProductivity.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("org_usr_id").ToString()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Attributes("username") = dtRow("username").ToString()
                    itemData.Attributes("First_Name") = dtRow("First_Name").ToString()
                    itemData.Attributes("Last_Name") = dtRow("Last_Name").ToString()
                    itemData.Attributes("FullName") = dtRow("FullName").ToString()

                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGetClaimProductivity.Dispose()
                daGetClaimProductivity.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Sabintaj J on 01-14-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFilersProductivityReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "FilersProductivity", ParamList, "pdf")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
