'================================================================================================================================
' Purpose : To Print missing other coverages report

'    Who              When            What
'' --------         -------          -------
''  Saranya.R       3-Jun-2016       Initial
''  Freeda.S.N      8-sep-2016       To add AjaxLoadingPanel
''  Kavitha S       9-Aug-2019       Trdx Report Calling Via New Webservice Call     
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_MissingOtherCoveragesReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()
        If Not IsPostBack Then
            rdpAsOfDate.SelectedDate = Today.Date
        End If
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackstage.asmx"))
        'Added by Kavitha S  09-Aug-2019'
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReportingLocation(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND ( rp.rep_loc_code LIKE '{0}' OR rp.description LIKE '{0}' )", matchStr)
        End If

        If context("grp_id").ToString <> "" Then

            query = " SELECT " & _
                     " rp.rep_loc_id " & _
                     " , rp.rep_loc_code " & _
                     " , rp.description " & _
            " FROM " & _
                     " reporting_locations rp " & _
                     " JOIN groups grp ON ( grp.grp_id = rp.grp_id ) " & _
            " WHERE " & _
                     " grp.grp_id =  " & context("grp_id").ToString & _
                     " AND rp.billable_flag = 'Y'" & _
                       EnterKeyCond & _
            " ORDER BY " & _
                    " rp.rep_loc_code "


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                da.Fill(dt)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dt.Clear()
                da.Dispose()
                con.Close()
                cmd.Dispose()
            End Try

        End If
        Return comboData
    End Function
    'Added - Calling TelerikReport (OthCvgMissingRpt) From ReportsWS  09-Aug-2019   Kavitha S'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunOthCvgMissingRptReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "OthCvgMissingRpt", param, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub
End Class

