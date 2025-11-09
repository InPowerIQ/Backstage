'========================================================================
' Purpose : Report IncurredClaimAnalysis
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         14-Jun-16    Initial 

'' M Ushanandhini         16-Sep-16    To add Ajax Loading Panel
''
'' Siva Parvathy S        20-Aug-2019  Report calling path via ReportWS webservice in the page.
'=======================================================================

Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class ReportsMenu_IncurredClaimAnalysis
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_SelectedIndexChanged"
        rcbBankAcc.OnClientTextChange = "rcbBankAcc_DropDownClosed"
        rcbBankAcc.Width = 150
        rcbBankAcc.Focus()
        rcbBankAcc.TabIndex = "1"
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_DropDownClosed"

        If Not IsPostBack Then
            rdpFromDate.SelectedDate = Today.Date
            rdptoDate.SelectedDate = Date.Today
        End If

        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    ' Added by Siva Parvathy S on 08-20-2019
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunIncClaimAnalysis(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "IncClaimAnalysis", paramlist, "PDF")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetIncurredClaimAnalysis(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        If context("matchStr") <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND (g.grp_num LIKE '{0}%' OR g.name LIKE '{0}%')", matchStr)
        End If

        query = "SELECT " &
                       "  g.grp_id" &
                       " , g.grp_num" &
                       " , g.name " &
                " FROM " &
                       " groups g" &
               " WHERE " &
                        " g.grp_id IN (SELECT grp_id From plans p  JOIN plan_claim_info pci ON (pci.pln_id = p.pln_id) WHERE pci.bnk_acc_id = " & context("bnk_acc_id") & ") " &
                        EnterKeyCond &
                " ORDER BY " &
                        " g.grp_num "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGetIncurredClaimAnalysis As New OracleDataAdapter(cmd)
        Dim dtGetIncurredClaimAnalysis As New DataTable()

        Try
            con.Open()
            daGetIncurredClaimAnalysis.Fill(dtGetIncurredClaimAnalysis)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtGetIncurredClaimAnalysis.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Text = dtRow("grp_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString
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
            dtGetIncurredClaimAnalysis.Dispose()
            daGetIncurredClaimAnalysis.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
