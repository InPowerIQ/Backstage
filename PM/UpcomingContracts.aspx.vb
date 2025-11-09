'    Who              When            What
'' --------         -------         -------
''  Priyanka C.S.   03-Apr-2018     Initial

''  Bilal.J         12-Nov-2018     Changed Report path calling from New Server

''  Bilal.J         12-Feb-2019     Changed Destination Format As xlsx Instead Of xls. 
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class PM_UpcomingContracts
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub page_load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''if session expired redirect to welcome screen
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectTowelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        If Not Page.IsPostBack Then
            rdpAsOnDate.SelectedDate = Date.Today
            rdpAsOnDate.Focus()
            rntbUpcomingDays.Value = "15"
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetHealthCenter(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_ConnStr As New ConnString

        If context("grp_id").ToString <> "" Then

            query = " SELECT " &
                            "  hc.hc_name  " &
                            ", g.name  " &
                            ", hc.hc_id " &
               " FROM " &
                            " health_centers hc " &
                            " JOIN groups g  ON (g.grp_id=hc.grp_id) " &
               " WHERE " &
                            " g.grp_id=" & context("grp_id").ToString &
               " ORDER BY " &
                           "  g.name, hc.hc_name"

        End If

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAction As New OracleDataAdapter(cmd)
        Dim dtAction As New DataTable()

        Try
            con.Open()
            daAction.Fill(dtAction)
            For Each dtRow As DataRow In dtAction.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("hc_name").ToString
                itemData.Value = dtRow("hc_id").ToString
                itemData.Attributes.Add("name", dtRow("name").ToString())
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
        Finally
            dtAction.Dispose()
            daAction.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAccountManager(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_ConnStr As New ConnString
        Dim whereCond As String = ""

        If context("grp_id").ToString <> "" Then
            whereCond = " UNION ALL " &
                        " Select " &
                               " ou.org_usr_id " &
                               ", ou.username " &
                               " , 'Y' disable_flag " &
                  "  FROM " &
                               " group_amd_billing_info gabi " &
                               " JOIN organization_users ou ON (gabi.acc_mgr_org_usr_id = ou.org_usr_id) " &
                  " WHERE " &
                               "gabi.grp_id = " & context("grp_id").ToString &
                               " AND " &
                                  "( " &
                               " NOT EXISTS (SELECT 1 FROM dba_users du WHERE du.username = ou.username) " &
                               " OR " &
                               " NOT EXISTS ( " &
                               " SELECT " &
                                 " 1 " &
                               " FROM " &
                               "dba_role_privs drp " &
                               " WHERE " &
                               "   drp.grantee = ou.username " &
                               " AND drp.granted_role IN ('ECS_PM_ADMIN', 'ECS_ATHLETIC_SOLUTIONS_ADMIN') " &
                               "   )  " &
                               " ) "
        Else
            whereCond = ""
        End If


        query = " SELECT " &
                         " ou.org_usr_id " &
                         "  , ou.username " &
                         " , 'N' disable_flag " &
                 " FROM " &
                         " organization_users ou " &
                          " JOIN dba_users du  ON (du.username = ou.username) " &
                 " WHERE " &
                                       "EXISTS " &
                                            " ( " &
                                                   " SELECT " &
                                                           " 1 " &
                                                       " FROM " &
                                                           " dba_role_privs " &
                                                       " WHERE " &
                                                           " grantee = ou.username " &
                                                               " AND granted_role IN ('ECS_PM_ADMIN', 'ECS_ATHLETIC_SOLUTIONS_ADMIN') " &
                                      "  ) " &
                                       whereCond &
                              "  ORDER BY " &
                                   " username"

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAction As New OracleDataAdapter(cmd)
        Dim dtAction As New DataTable()

        Try
            con.Open()
            daAction.Fill(dtAction)
            For Each dtRow As DataRow In dtAction.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("username").ToString
                itemData.Value = dtRow("org_usr_id").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
        Finally
            dtAction.Dispose()
            daAction.Dispose()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunUpcomingReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "upcoming_contracts_xls", paramlist, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
