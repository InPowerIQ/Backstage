'================================================================================================================================
'purpose To Generate report for Covid-19 Test Results 
''   Who                   When                What  
'' ----------              -----------         -----------
'' Santhosh S              04-MAR-2021         Initial
''
'===================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Covid19TestResults
    Inherits System.Web.UI.Page
    Dim ReportsWSObj As New ReportsWS.wsTelerikReport
    Dim TelerikReport As New wsBackStage
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        'Check port user id for null
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            rdpFromDate.SelectedDate = Date.Today.AddDays(-1)
            rdpToDate.SelectedDate = Date.Today.AddDays(-1)
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupsList(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData
        Dim l_connStr As New ConnString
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

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        Dim query As String = " SELECT " &
                                            " g.grp_id    " &
                                            " , g.grp_num " &
                                            " , g.name    " &
                              " FROM " &
                                            " groups g	" &
                              " WHERE " &
                                            " g.school_flag='Y' " &
                                            EnterKeyCond &
                              " ORDER BY " &
                                            " g.grp_num "

        Dim con As New OracleConnection
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroupsList As New OracleDataAdapter(cmd)
        Dim dtGroupsList As New DataTable

        Try
            con.Open()
            itemData = New RadComboBoxItemData
            itemData.Value = ""
            itemData.Text = "All Groups"
            itemData.Attributes("name") = ""
            result.Add(itemData)
            daGroupsList.Fill(dtGroupsList)
            For Each dtRow As DataRow In dtGroupsList.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Text = dtRow("grp_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            daGroupsList.Dispose()
            dtGroupsList.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSportsList(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData
        Dim l_connStr As New ConnString
        Dim l_where = ""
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

        If context("GrpID").ToString <> "" Then
            l_where = " gs.grp_id = " & context("GrpID").ToString
        Else
            l_where = "  1 = 1 "
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        Dim query As String = " SELECT DISTINCT " &
                                            " gs.sport_id " &
                                            " , ss.description " &
                              " FROM " &
                                            " group_sports 	gs " &
                                            " JOIN student_sports	ss	ON ( gs.sport_id = ss.sport_id ) " &
                              " WHERE " &
                                            l_where &
                              " ORDER BY " &
                                            " ss.description "

        Dim con As New OracleConnection
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daSportList As New OracleDataAdapter(cmd)
        Dim dtSportList As New DataTable

        Try
            con.Open()
            itemData = New RadComboBoxItemData
            itemData.Value = ""
            itemData.Text = "All Sports"
            result.Add(itemData)
            daSportList.Fill(dtSportList)
            For Each dtRow As DataRow In dtSportList.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = dtRow("sport_id").ToString()
                itemData.Text = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()

        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()

        Finally
            daSportList.Dispose()
            dtSportList.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function CalculatePeriod(ByVal ToDate As String, ByVal FromDate As String) As Array
        Dim Con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
        Dim cmdCalculate As New OracleCommand
        Dim result(2) As String
        Try

            Dim Query As String = " SELECT " &
                                            " ROUND(months_between ( to_date(:P_TO_DATE) +1, to_date(:P_FROM_DATE)) ,2)  " &
                                  " FROM " &
                                            " dual "

            Con.Open()
            cmdCalculate = New OracleCommand(Query, Con)
            cmdCalculate.Parameters.Add("P_TO_DATE", OracleType.DateTime).Value = ToDate
            cmdCalculate.Parameters.Add("P_FROM_DATE", OracleType.DateTime).Value = FromDate
            result(1) = cmdCalculate.ExecuteScalar()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCovid19TestResultsReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "Covid19TestResults", param, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfDefaultToTrdx.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class