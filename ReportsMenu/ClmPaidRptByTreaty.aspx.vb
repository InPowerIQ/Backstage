'' ------------------------------------------
'' Purpose : To run Report for Treaty
''-------------------------------------------
'' Modification History :
'' =============================================
''  Who                 When                    What
'' ---------------      ----------------        --------------
''  Sridevi K R         07-06-2016              Initial  
''  Vignesh             20-09-2016              To Add Ajax Loading Panel.
''  Priyadharshini P    02-10-2020              Trdx Report Calling Via New Webservice Call 
'' ------------------------------------------------------------------------
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class ReportsMenu_ClmPaidRptByTreaty

    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        rcbTreaties.Focus()
        sdsTreaties.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rbGenReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_constr As New ConnString
        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND ( grp_num LIKE '{0}' OR name LIKE '{0}' )", matchStr)
        End If

        If context("TryID") <> "" Then
            query = " Select " & _
                        " grp_id " & _
                        " , grp_num " & _
                        " , name " & _
                    " FROM " & _
                        " Groups " & _
                    " WHERE " & _
                        " grp_id IN ( " & _
                                      " Select " & _
                                             " p.grp_id " & _
                                      " FROM " & _
                                             " plan_fund_allocations pfa " & _
                                             " JOIN  plans           p     ON ( pfa.pln_id = p.pln_id ) " & _
                                      " WHERE " & _
                                             " pfa.try_id = " & context("TryID") & _
                                             " AND pfa.fnd_all_type = 'TRY ALL' " & _
                                    " ) " & _
                        EnterKeyCond & _
                    " ORDER BY " & _
                            " grp_num"


            Dim con As New OracleConnection
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable
            Try
                con.Open()
                daGrp.Fill(dtGrp)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtGrp.Rows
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
                dtGrp.Dispose()
                daGrp.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (ClaimsPaidReportByTreaty) From ReportsWS  10-Feb-2020   Priyadharshini P'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimsPaidReportByTreatyReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ClaimsPaidReportByTreaty", paramList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
