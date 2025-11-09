'========================================================================================
' Purpose : To Generate Audit Details Report.

'   Who             When            What
'' --------        -------         -------
'' Kavikumar        14-Jun-2016     Initial           
''
'' Vijayalakshmi     09-Sep-2016    Report parameter name changed.
''
'' Ushanandhini M   14-Sep-2016     To add Ajax Loading Panel
'' 
'' Vijayalakshmi    05-Oct-2016     To change parameter list for Preloggers combobox
'
'' Kavitha N        21-Apr-2020     Rdf to Trdx Conversion and TrdxReport calling via New Webservice call 
' ======================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_AuditDetails
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.Width = 130
        rcbGroup.TabIndex = 8
        rcbGroup.AutoPostBack = False

        rdpAuditFrom.DateInput.Focus()
        rdpAuditFrom.MaxDate = Date.Now
        rdpAuditThrough.MaxDate = Date.Now

        If Page.IsPostBack = False Then
            rdpAuditFrom.SelectedDate = Date.Now
            rdpAuditThrough.SelectedDate = Date.Now
        End If
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAuditor(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Auditorquery As String
        Dim l_SortExperssion As String
        Dim l_whereCondition As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("Where") = "Auditor" Then
            l_whereCondition = "granted_role = 'ECS_CLAIM_AUDITOR')"

        ElseIf context("Where") = "Examiner" Then
            l_whereCondition = "granted_role = 'ECS_CLAIM_EXAMINER')"

        ElseIf context("Where") = "Prelogger" Then
            l_whereCondition = "granted_role = 'ECS_CLAIM_PRELOGGER')"
        End If

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExperssion = "%"
        End If

        If l_whereCondition <> "" Then

            Auditorquery = "SELECT " & _
                                        " ou.org_usr_id " & _
                                        " , ou.username " & _
                                        " , ou.first_name " & _
                                        " , ou.last_name " & _
                                        " , ou.last_name || decode(ou.first_name,null, '  ', ',  ') || ou.first_name    FullName " & _
                            "  FROM " & _
                                        " organization_users	ou " & _
                            "  WHERE " & _
                                        "ou.username IN " & _
                                        " (SELECT " & _
                                                    " grantee " & _
                                        " FROM " & _
                                                    " dba_role_privs " & _
                                        " WHERE " & _
                                                  " " & l_whereCondition & " " & _
                                        " AND ou.username LIKE '" & l_SortExperssion & "'" & _
                            " ORDER BY " & _
                                            " ou.username "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Auditorquery, con)
            Dim daAuditor As New OracleDataAdapter(cmd)
            Dim dtAuditor As New DataTable()

            Try
                con.Open()
                daAuditor.Fill(dtAuditor)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtAuditor.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("org_usr_id").ToString()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Attributes("username") = dtRow("username").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("last_name") = dtRow("last_name").ToString()
                    itemData.Attributes("FullName") = dtRow("FullName").ToString()
                    result.Add(itemData)
                Next

                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtAuditor.Dispose()
                daAuditor.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''Added by kavitha N on(04-21-2020)  - RDF to Trdx Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAuditDetailsReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimsAudit", paramlist, "PDF")
        Return OutFileName
    End Function
End Class
