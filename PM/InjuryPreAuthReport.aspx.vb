'================================================================================================================================
' Purpose : To view Past and Future pre Auth Items.

'   Who             When             What
'' --------         -------          -------
'' Nandhinidevi     07-May-2018      Initial
''
'' Nandhinidevi     17-May-2018      Remove Group Validation
''
'' Naveen Kumar K   12-Nov-2018      Calling Trdx to ReportsDev WebService Call
''
'' Naveen Kumar K   17-JAN-2019      Changed Destination format as XlSX Instead of XLS
''===============================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Web.Services
Imports Telerik.Web.UI.GridExcelBuilder
Imports ReportsWS

Partial Class PM_InjuryPreAuthReport
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim wsBackstage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rbExpWReminder.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetUsers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("username") <> "" Then
            query = " SELECT " & _
                        " ou.username username " & _
                        " , ou.org_usr_id " & _
                    " FROM " & _
                        " organization_users ou " & _
                    " WHERE " & _
                        " ou.username IN ( 'ECS', '" & context("username").ToString() & "' ) " & _
                        " OR EXISTS ( " & _
                                    " SELECT " & _
                                        " 1 " & _
                                    " FROM " & _
                                        " group_amd_billing_info gabi " & _
                                    " WHERE " & _
                                        " ou.org_usr_id = gabi.acc_mgr_org_usr_id  " & _
                                " ) " & _
                        " OR EXISTS ( " & _
                                    " SELECT " & _
                                        " 1 " & _
                                    " FROM " & _
                                        " amd_routing_rules  arr " & _
                                    " WHERE " & _
                                        " arr.org_usr_id = ou.org_usr_id " & _
                                        " AND arr.ads_pre_auth_flag = 'Y'  " & _
                                " ) " & _
                    " ORDER BY " & _
                        " ou.username "
        End If

        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable()

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each dtRow As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("username").ToString()
                itemData.Value = dtRow("org_usr_id").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CalculatePeriod(ByVal ToDate As String, ByVal FromDate As String) As Array
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdCalculate As New OracleCommand
        Dim result(2) As String

        Try

            Dim Query As String = " SELECT " & _
                                           " ROUND(months_between ( to_date('" & ToDate & "') + 1, to_date( ' " & FromDate & " ' )), 2)  " & _
                                " FROM " & _
                                          " dual "

            con.Open()
            cmdCalculate = New OracleCommand(Query, con)
            result(1) = cmdCalculate.ExecuteScalar()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunInjuryPriothReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "Injury_Pre_Auth_Report", paramList, "XLSX")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
