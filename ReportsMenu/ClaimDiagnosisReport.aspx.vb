'================================================================================================================================
' Purpose : To Print Claim Diagnosis Report.
''==================================================
''   Who              When           What
'' --------         -------        -------
''  RamSekar.K      13-Jul-16       Initial
''  Vignesh         26-Sep-16       To Add Ajax Loading Panel.
''  Karthick R.M    20-AUG-19       Rdf to Trdx conversion and changed Report calling path via new webservice for UwClmIncRpt.
''  Azhagu          24-Jan-20       Rdf to Trdx conversion for UwClmPaidOnDiagnosis.
''  Sabintaj J      06-Jun-20       Rdf to Trdx conversion for UwClmPaidRpt.
''  Monica V K      30-Jun-20       Changed the default value as false for cbOnDiagnosis.
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class ReportsMenu_ClaimDiagnosisReport
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsFundingType.ConnectionString = l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rcbFundingType.Focus()
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""
        Dim PlnFndID As String = ""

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
            whereCond = String.Format(" AND ( grp_num LIKE '{0}' OR name LIKE '{0}' ) ", match)

            If context("pln_fnd_id").ToString <> "" Then
                PlnFndID = context("pln_fnd_id").ToString
            Else
                PlnFndID = "NULL"
            End If

            Query = " SELECT " & _
                             "  grp_id " & _
                             "  , grp_num " & _
                             "  , name " & _
                    " FROM " & _
                             "  groups " & _
                    " WHERE " & _
                             "  grp_id in (  " & _
                             "  SELECT " & _
                                       "    grp_id   " & _
                             "  FROM  " & _
                                       "    plans " & _
                             "  WHERE  " & _
                                       "    pln_fnd_id = nvl( " & PlnFndID & " , pln_fnd_id ) " & _
                             "    ) " & _
                             whereCond &
                    " ORDER BY " & _
                    " 	    grp_num "

            Dim conGroup As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdGroup As New OracleCommand(Query, conGroup)
            Dim daGroup As New OracleDataAdapter(cmdGroup)
            Dim dtGroup As New DataTable()

            Try
                conGroup.Open()
                daGroup.Fill(dtGroup)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtGroup.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtGroup.Dispose()
                daGroup.Dispose()
                cmdGroup.Dispose()
                conGroup.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim match As String = ""
        Dim whereCond As String = ""
        Dim GrpID As String = ""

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
            whereCond = String.Format(" AND ( fid_ssn LIKE '{0}' OR first_name LIKE '{0}' OR name LIKE '{0}' ) ", match)

            If context("grp_id").ToString <> "" Then
                GrpID = context("grp_id").ToString
            Else
                GrpID = "NULL"
            End If

            Query = " SELECT " & _
                             "    pty_id " & _
                             "  , fid_ssn " & _
                             "  , first_name " & _
                             "  , name " & _
                    " FROM " & _
                             "    parties " & _
                    " WHERE " & _
                             "  EXISTS (  " & _
                                          " SELECT  " & _
                                                    "   1  " & _
                                          " FROM  " & _
                                                    "   group_insured  " & _
                                          " WHERE  " & _
                                                    "   grp_id  = nvl( " & GrpID & ", grp_id)   " & _
                                                    "   AND pty_id = parties.pty_id " & _
                            "   ) " & _
                            whereCond &
                    " ORDER BY " & _
                    " 	    fid_ssn "

            Dim conSSN As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmdSSN As New OracleCommand(Query, conSSN)
            Dim daSSN As New OracleDataAdapter(cmdSSN)
            Dim dtSSN As New DataTable()

            Try
                conSSN.Open()
                daSSN.Fill(dtSSN)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtSSN.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtSSN.Dispose()
                daSSN.Dispose()
                cmdSSN.Dispose()
                conSSN.Close()
            End Try
        End If
        Return comboData
    End Function

    'Protected Sub rbPrint_Click(sender As Object, e As System.EventArgs) Handles rbPrint.Click
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_GRP_NUM=" + hfGroupNum.Value + "+P_PTY_ID=" + rcbSSN.SelectedValue + "+P_SSN=" + hfSSN.Value + "+P_PAID_START_DATE=" + Format(rdpPaidFromDate.SelectedDate, "dd-MMM-yyyy") + "+P_PAID_END_DATE=" + Format(rdpPaidToDate.SelectedDate, "dd-MMM-yyyy") + "+P_DOS_START_DATE=" + Format(rdpDOSFromDate.SelectedDate, "dd-MMM-yyyy") + "+P_DOS_END_DATE=" + Format(rdpDOSToDate.SelectedDate, "dd-MMM-yyyy") + "+P_MIN_THRESHOLD_AMT=" + rntbThresholdMin.Value.ToString + "+P_MAX_THRESHOLD_AMT=" + rntbThresholdMax.Value.ToString + "+P_PLN_FND_ID=" + rcbFundingType.SelectedValue + "+P_HAP_PLANS_ONLY_FLAG=" + IIf(cbHAPPlansOnly.Checked, "Y", "N")

    '    If cbShowUnpaidClaims.Checked = True Then
    '        report.RunReport("uw_clm_inc_rpt", "PDF", paramlist)
    '    ElseIf cbOnDiagnosis.Checked = True Then
    '        report.RunReport("uw_clm_paid_on_diagnosis", "PDF", paramlist)
    '    Else
    '        report.RunReport("uw_clm_paid_rpt", "PDF", paramlist)
    '    End If
    'End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added by Karthick R.M on 20-AUG-2019 for changing Report calling path via ReportsWS webservice. 
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimDiagnosisReport(ByVal ReportName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", ReportName, paramList, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
