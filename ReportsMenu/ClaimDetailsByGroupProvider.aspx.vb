'=====================================================================================
'' Purpose : To Generate Report Claim Details By Group Provider
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Anaclet S            17-Sep-2019           Initial
''
''=====================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS

Partial Class ReportsMenu_ClaimDetailsByGroupProvider
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim Report As New wsBackStage
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))
        rcbGroup.Width = 130
        rcbGroup.Focus()

        Dim rcbNetworks As RadComboBox = TryCast(ucCBNetworks.FindControl("rcbNetworks"), RadComboBox)
        rcbNetworks.Width = 130
        rcbNetworks.TabIndex = 10

        rcbNetworks.OnClientSelectedIndexChanged = "rcbNetworks_SelectedIndexChanged"
        rcbNetworks.OnClientTextChange = "rcbNetworks_OnClientTextChange"

        rbPrintXLS.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
    
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT DISTINCT" &
                                " g.grp_id " &
                                " , g.grp_num " &
                                " , g.name " &
                    " FROM " &
                                " groups g JOIN plans p ON (g.grp_id=p.grp_id)" &
                    " WHERE " &
                                EnterKeyCond &
                               "AND g.school_flag='Y'" &
                               "AND p.secondary_insurance_flag='Y'" &
                    " ORDER BY " &
                                " g.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrps As New OracleDataAdapter(cmd)
            Dim dtGrps As New DataTable()
            Try
                con.Open()
                daGrps.Fill(dtGrps)
                For Each dtRow As DataRow In dtGrps.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtGrps.Dispose()
                daGrps.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimDetailsByGroupProviderReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimDetailsByGroupProvider", paramlist, "PDF")
        Return OutFileName
    End Function
End Class
