''========================================================================
' Purpose : To Generate a Report for Headcount State.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R            09-Jun-16        Initial 
''
'' Sangeetha K          10-Jun-20        To remove GRP NAME parameter in runreport paramlist.
''
'' Monica V K           25-Jun-20        To change the report calling method via ReportsWS webservice for NetwSelExcelEmpwithdeps report.

'' Muthukaalai G        26-Jun-20        To change the report calling method for NetwSelectExcelEmp report.
''
'' Kowsalya L           08-Oct-2020      To change the report calling method via ReportsWS webservice for NetwSelectEmpwithdeps report.

Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Partial Class ReportsMenu_NetworkSelectionReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim l_sqlConnStr As New ConnString
    Dim paramList As String
    Dim Relationship As String = ""
    Dim AsofDate As String = ""
    Dim PlnTypId As String = ""
    Dim PlnTypCode As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        sdsPlanTypes.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucGrpForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupOnClientDropDownClosed"

        rcbGroup.Width = 160
        rcbGroup.TabIndex = 4
        rcbPlanType.Focus()

        If rbEmp.Checked = True Then
            Relationship = "NO"
        Else
            Relationship = "YES"
        End If

        rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetNetwork(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim PtyID As String = ""
        matchStr = context("matchStr").ToString.ToUpper & "%"
        Dim l_constr As New ConnString

        PtyID = context("PtyID").ToString

        EnterKeyCond = String.Format("( pty_num LIKE '{0}' OR name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                            " pty_num " &
                            " , name  " &
                            " , pty_id" &
                    " FROM " &
                            " network_view " &
                    " WHERE " &
                            EnterKeyCond &
                    "    ORDER BY  " &
                            " pty_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daNetwork As New OracleDataAdapter(cmd)
            Dim dtNetwork As New DataTable()
            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                'Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daNetwork.Fill(dtNetwork)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtNetwork.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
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
                dtNetwork.Dispose()
                daNetwork.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    ''Added by Monica V.K on 25-Jun-2020 for changing report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunNetworkSelectionReport(ByVal ParamList As String, ByVal format As String, ByVal reportName As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, ParamList, format)
        Return OutFileName
    End Function
End Class
