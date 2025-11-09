'================================================================================================================================
' Purpose : To Termination Exception Report (Either in Payroll or Benefit)

'   Who             When           What
'' --------        ---------        -------
'' Saranya.A      06/06/2016      Intial
''
'' Poorna.K       09/09/2016      Add Ajax panel
''
'' Sahimeenal K   08/07/2020      Rdf to Trdx conversion and Report Calling path via ReportsWs webservice for the Report(party_term_exception_report).
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Imports System.Collections.Generic

Partial Class ReportsMenu_TerminationExectionReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rcbGroup.Focus()
        rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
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

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND ( grp.grp_num LIKE '{0}' OR grp.name LIKE '{0}' )", matchStr)
        End If


        query = " SELECT " &
                     " grp.grp_num " &
                     " , grp.grp_id " &
                     " , grp.name " &
            " FROM " &
                     " groups grp " &
            " WHERE " &
                     " EXISTS( SELECT 1 FROM carrier_premium_payments cpp WHERE  cpp.grp_id = grp.grp_id ) " &
                       EnterKeyCond &
            " ORDER BY " &
                    " grp.grp_num "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)
            For Each dtRow As DataRow In dt.Rows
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
            itemData.Attributes("ErrorMsg") = ex.ToString.Replace("""", "'")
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPartyTermExceptionRpt(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "PartyTermExceptionReport", paramList, "xlsx")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
