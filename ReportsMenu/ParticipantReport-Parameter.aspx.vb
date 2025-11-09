'================================================================================================================================
' Purpose : To Print Participant Report.

'   Who             When           What
'' --------        ---------        -------
'' Saranya.A      06/02/2016      Intial
''
'' Poorna.K       09/08/2016     Add Ajax Panel
'' Poorna.K       10/06/2016     Changed parameter value for plan type
'' Saranya.A      10/10/2016     Changed Order by in GetPlan Page Method
'' Kiruthiga.S    12/31/2019     Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
'  Nivarthi Raj.G 05/05/2023     Added a Generate Excel button to print the Excel Report - ParticipantXls.trdx
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.IO
Imports ReportsWS

Partial Class ReportsMenu_ParticipantReport_Parameter
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()

        If Not IsPostBack Then
            rdpAsOfDate.SelectedDate = Today.Date
        End If

        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rbReportExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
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
            EnterKeyCond = String.Format(" AND ( rp.rep_loc_code LIKE '{0}' OR rp.description LIKE '{0}' )", matchStr)
        End If


        query = " SELECT " & _
                     " rep_loc.rep_loc_id " & _
                     " , rep_loc.rep_loc_code " & _
                     " , rep_loc.description " & _
            " FROM " & _
                     " reporting_locations rep_loc " & _
            " WHERE " & _
                     " exists( select g.grp_id from  groups g where g.grp_id = rep_loc.grp_id and g.grp_num = '" & context("grp_num").ToString & "' ) " & _
                       EnterKeyCond & _
            " ORDER BY " & _
                    " rep_loc.rep_loc_code "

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
            dt.Dispose()
            da.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPlan(ByVal context As RadComboBoxContext) As RadComboBoxData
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
            EnterKeyCond = String.Format(" AND ( p.pln_num LIKE '{0}' OR p.description LIKE '{0}' )", matchStr)
        End If


        query = " SELECT " &
                     " p.pln_id " &
                     " , p.grp_id " &
                     " , p.pln_num " &
                     " , p.effective_date " &
                     " , p.termination_date " &
                     " , p.description " &
            " FROM " &
                     " plans p " &
            " WHERE " &
                     " grp_id = DECODE('" & context("grp_num").ToString & "', NULL, grp_id, '" & context("grp_id").ToString & "') " &
                       EnterKeyCond &
            " ORDER BY " &
                    " p.effective_date desc, p.termination_date desc, p.pln_num  "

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
                itemData.Text = dtRow("pln_num").ToString()
                itemData.Value = dtRow("pln_id").ToString()
                itemData.Attributes("effective_date") = Format(Convert.ToDateTime(dtRow("effective_date")), "MM-dd-yyyy")
                itemData.Attributes("termination_date") = Format(Convert.ToDateTime(dtRow("termination_date")), "MM-dd-yyyy")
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
            dt.Dispose()
            da.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function
    '' Added by Kiruthiga S on 31-Dec-2019 for calling TrdxReport via New webservice
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunParticipantReportParameter(ByVal rptName As String, ByVal param As String, ByVal format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", rptName, param, format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
