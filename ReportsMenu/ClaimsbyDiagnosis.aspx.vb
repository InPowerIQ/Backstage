' ''========================================================================
'' Purpose : To Generate report for Claims by Diagnosis.
' ''=======================================================================
' ''=======================================================================
' ''    Who                When            What
' '' -----------         -----------    ----------------------
' '' Saranya. K           07-13-2016        Initial 
' '' Reshma.R             09-23-2016        To add Ajax Loading Panel
' '' Monica B             01-02-2019        Changed Report Calling Path via New Web Service
' '' Monica B             09-11-2019        To Remove P_CLM_STA_ID and P_PAID_FROM in trdx Report Calling
' '' Monica B             10-04-2019        To add Excel button and P_FOR_EXCEL parameter for Report 
' ''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports Telerik.Reporting
Imports ReportsWS

Partial Class ReportsMenu_ClaimsbyDiagnosis
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsPlnFndTyp.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbPayrollGroups As RadComboBox = TryCast(Groups.FindControl("rcbGroup"), RadComboBox)

        rcbPayrollGroups.OnClientSelectedIndexChanged = "Group_SelectedIndexChanged"
        rcbPayrollGroups.OnClientDropDownClosed = "Group_DropDownClosed"
        rcbPayrollGroups.TabIndex = "5"
        rdpDOSFrom.Focus()

        rbReport.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function getDiagnosisCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlconnstr As New ConnString
        Dim Query As String = ""
        Dim l_SortExperssion As String

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"
        Else
            l_SortExperssion = "%"
        End If

        If context("matchStr") <> "" Then
            Query = " SELECT " & _
                                " dc.dx_id " & _
                                " , dc.dx_code " & _
                                " , dc.icd_type " & _
                                " , dc.description " & _
                        " FROM " & _
                                " diagnosis_codes dc" & _
                        " WHERE " & _
                                " dc.dx_code LIKE '" & l_SortExperssion & "'" & _
                        " ORDER BY " & _
                                "dc.dx_code"

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(Query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()
            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                da.Fill(dt)
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("dx_id").ToString()
                    itemData.Text = dtRow("dx_code").ToString()
                    itemData.Attributes("dx_code") = dtRow("dx_code").ToString()
                    itemData.Attributes("icd_type") = dtRow("icd_type").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dt.Dispose()
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function getProcedureCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlconnstr As New ConnString
        Dim ProcQuery As String = ""
        Dim l_SortExperssion As String

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"
        Else
            l_SortExperssion = "%"
        End If

        If context("matchStr") <> "" Then
            ProcQuery = " SELECT " &
                                " pc.prc_id " &
                                " , pc.prc_code " &
                                " , pc.prc_type " &
                                " , pc.description " &
                        " FROM " &
                                " procedure_codes pc" &
                        " WHERE " &
                                " pc.prc_code LIKE '" & l_SortExperssion & "'" &
                        " ORDER BY " &
                                " pc.prc_code"

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(ProcQuery, con)
            Dim daProc As New OracleDataAdapter(cmd)
            Dim dtProc As New DataTable()
            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daProc.Fill(dtProc)
                For Each dtRow As DataRow In dtProc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("prc_id").ToString()
                    itemData.Text = dtRow("prc_code").ToString()
                    itemData.Attributes("prcCode") = dtRow("prc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtProc.Dispose()
                daProc.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    '' Added By Monica B On 12-31-2018 - New WebService Call For Report Conversion
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimsbyDiagnosisReport(ByVal param As String, ByVal format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "UwClmQueryDetail", param, format)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
