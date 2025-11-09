'================================================================================================================================
' Purpose : To Print Group Characteristics Report.
''==================================================
''   Who              When           What
'' --------         -------        -------
''  RamSekar.K      12-Jul-16       Initial
''  Vignesh         23-Sep-16       To Add Ajax Loading Panel.
''  Priyanka A      23-Dec-2019    Rdf to Trdx Conversion and TrdxReport calling via New Webservice call. 	
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS
Partial Class ReportsMenu_GroupCharacteristicsReport
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub ReportsMenu_GroupCharacteristicsReport_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsFundingType.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rdpAsOfDate.Focus()
        rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTreaties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then

            match = context("match").ToString.ToUpper & "%"
            whereCond = String.Format(" ( try_id LIKE '{0}' OR description LIKE '{0}' ) ", match)

            Query = " SELECT " &
                            " 	try_id " &
                            " , description " &
                    " FROM " &
                            " 	treaties " &
                    " WHERE " &
                                whereCond &
                    " ORDER BY " &
                            " 	description "

            Dim conTreaty As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdTreaty As New OracleCommand(Query, conTreaty)
            Dim daTreaty As New OracleDataAdapter(cmdTreaty)
            Dim dtTreaty As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conTreaty.Open()
                daTreaty.Fill(dtTreaty)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtTreaty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("try_id").ToString()
                    itemData.Value = dtRow("try_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "ERROR"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtTreaty.Dispose()
                daTreaty.Dispose()
                cmdTreaty.Dispose()
                conTreaty.Close()
            End Try
        End If
        Return comboData
    End Function
    '' Added By Priyanka A On  23-Dec-2019 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunGroupCharacteristicsReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "GroupCharacteristic", ParamList, "xlsx")
        Return OutFileName
    End Function
    'Protected Sub rbGenerateExcel_Click(sender As Object, e As System.EventArgs) Handles rbGenerateExcel.Click
    '    Dim paramlist As String = "+P_TRY_ID=" + rcbTreaty.SelectedValue + "+P_PLN_FND_ID=" + rcbFundingType.SelectedValue + "+P_AS_OF_DATE=" + Format(rdpAsOfDate.SelectedDate, "dd-MMM-yyyy")
    '    report.RunReport("group_characteristic", "EXCEL", paramlist)
    'End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub ReportsMenu_GroupCharacteristicsReport_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
