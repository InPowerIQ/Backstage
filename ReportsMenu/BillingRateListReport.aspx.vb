'================================================================================================================================
' Purpose : To Print Billing Rate List Report.
''==================================================
''   Who              When           What
'' --------         -------        -------
''  RamSekar.K      15-Jul-16       Initial
''
''Freeda.S.N        26-sep-2016     To add AjaxLoading Panel
''
''Kiruthiga S       20-May-2020     Rdf to Trdx Conversion and Report Calling via new webservice
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS


Partial Class ReportsMenu_BillingRateListReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlans(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""
        Dim GrpID As String = ""
        Dim GrpNum As String = ""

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
            whereCond = String.Format(" AND ( pln_num LIKE '{0}' OR description LIKE '{0}' ) ", match)

            If context("grp_id").ToString <> "" Then
                GrpID = context("grp_id").ToString
            Else
                GrpID = "NULL"
            End If

            If context("grp_num").ToString <> "" Then
                GrpNum = context("grp_num").ToString
            Else
                GrpNum = "NULL"
            End If

            Query = " SELECT " &
                             " 	pln_id " &
                             " 	, pln_num " &
                             "	, description " &
                    " FROM   " &
                             "	plans " &
                    " WHERE  " &
                             "	grp_id = DECODE('" & GrpNum & "', 'NULL', grp_id, " & GrpID & ") " &
                             whereCond &
                    " ORDER BY " &
                             "	pln_num "

            Dim conPlan As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdPlan As New OracleCommand(Query, conPlan)
            Dim daPlan As New OracleDataAdapter(cmdPlan)
            Dim dtPlan As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                conPlan.Open()
                daPlan.Fill(dtPlan)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtPlan.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_num").ToString()
                    itemData.Value = dtRow("pln_id").ToString()
                    itemData.Attributes("pln_num") = dtRow("pln_num").ToString()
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
                dtPlan.Dispose()
                daPlan.Dispose()
                cmdPlan.Dispose()
                conPlan.Close()
            End Try
        End If
        Return comboData
    End Function
    '' Added by Kiruthiga S on 20-May-2020 for calling TrdxReport via New webservice
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillingRateListReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "FeeTypesReport", param, "PDF")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
