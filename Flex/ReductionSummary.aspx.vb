'================================================================================================================================
' Purpose : ReductionSummary
'
' Modification history
'
' Who                   When           What
''--------             -------        -------
'' Uma                  02-Dec-15       Initial
''
'' Uma                  25-Jan-16       Tab Index Changes
'' 
'' Uma                  03-Feb-16       SSN/Name Caption Change
'' 
'' Poorna.K             13-Sep-2016     Add StyleSheeet
'' 
'' Shabitha S           04-Nov-2016     Added Ajax Loading Panel for Print Button
''
'' Rajaganapathy P      25-jan-2018     To Add Excel Format for converted RDF to generate Report.
''
'' Monica V K           16-Nov-2018     Changed report calling path via new webservice.
''
'' Monica V K           17-Jan-2019     Changed excel format from xls to xlsx. 
''
'' Monica V K           27-Feb-2019     Changed alert message for rbExcel button.

'' Muthukaalai G        06-Mar-2019     To Change the report calling method (FlxReductionSSN) and Restricted to bind empty combobox(SSN) in GetFlexParties
''
'' Kowsalya L           13-Feb-2020     To Change the report calling method (FlxReductionRpt).
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Flex_ReductionSummary
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage
    Dim rcbGroup As RadComboBox
    Dim rcbReportingLocation As RadComboBox
    Dim rcbPlans As RadComboBox

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsFlexBenType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        rcbReportingLocation = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_OnClientSelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_DropDownClosed"
        rcbReportingLocation.OnClientDropDownOpening = "rcbReportingLocation_OnClientDropDownOpening"
        rcbReportingLocation.TabIndex = "2"

        rcbPlans = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientDropDownClosed = "rcbPlans_DropDownClosed"
        rcbPlans.TabIndex = "3"

        rbExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlConstr As New ConnString
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( pty.fid_ssn like '{0}' OR pty.first_name LIKE '{0}' OR pty.name LIKE '{0}' )", matchStr)

        If context("PLN_ID").ToString <> "" And context("GRP_ID").ToString <> "" Then

            query = " SELECT " & _
                                " pty.pty_id     " & _
                                " , pty.fid_ssn    " & _
                                " , pty.first_name " & _
                                " , pty.name " & _
                                " , pty.middle_initial " & _
                                " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	PTY_NAME" & _
                        " FROM " & _
                                " parties pty " & _
                                " JOIN group_insured  gi   ON ( gi.pty_id = pty.pty_id ) " & _
                        " WHERE " & _
                                " gi.grp_id = " & context("GRP_ID") & " " & _
                        " AND EXISTS " & _
                                " ( " & _
                                " SELECT  " & _
                                    " 1    " & _
                                " FROM " & _
                                        " plan_participants " & _
                                " WHERE  " & _
                                    " pln_id  = " & context("PLN_ID") & " " & _
                                    " AND  pty_id = gi.pty_id " & _
                                " )" & _
                        " AND " & EnterKeyCond & "" & _
                        " ORDER BY " & _
                               " pty.fid_ssn "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daPty As New OracleDataAdapter(cmd)
        Dim dtPty As New DataTable()
        Try
            con.Open()
            daPty.Fill(dtPty)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtPty.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("fid_ssn").ToString()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Attributes("first_name") = dtRow("first_name").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
                itemData.Attributes("middle_initial") = dtRow("middle_initial").ToString()
                itemData.Attributes("PTY_NAME") = dtRow("PTY_NAME").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPty.Dispose()
            daPty.Dispose()
            con.Close()
        End Try
        Return comboData
        End if
    End Function

    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim report_name As String
    '    If rcbReportBy.SelectedValue = "PLAN" Then
    '        report_name = "flx_reduction_rpt"
    '    Else
    '        report_name = "flx_reduction_ssn"
    '    End If
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_REP_LOC_ID=" + rcbReportingLocation.SelectedValue + "+P_PLN_ID=" + rcbPlans.SelectedValue + "+P_FLX_BEN_ID=" + rcbBenefit.SelectedValue + "+P_PTY_ID=" + rcbSSN.SelectedValue + "+P_MASK_SSN=" & IIf(cbMaskSSN.Checked = True, "Y", "N")
    '    report.RunReport(report_name, "PDF", paramlist)

    'End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexBenCount(ByVal pln_id As String, ByVal flx_ben_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim count As String = ""
        Try

            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          "count(*) " & _
                              " FROM " & _
                                        " PLAN_FLEX_BENEFITS pfb " & _
                              " WHERE " & _
                                        " pfb.pln_id =" & pln_id & " " & _
                                        " AND    pfb.flx_ben_id =" & flx_ben_id
            con.Open()

            count = cmd.ExecuteScalar.ToString()

        Catch ex As Exception
            count = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return count
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    ''Added by Monica V.K on 16-Nov-2018 for changing report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function Runflx_reduction_rpt_xlsReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "flx_reduction_rpt_xls", ParamList, "xlsx")
        Return OutFileName
    End Function

    'Added by Muthukaalai G On (06-Mar-2019) - Calling TelerikReport (FlxReductionSSN) From ReportsWS'
    'Added by Kowsalya L on (13-Feb-2020) - Calling TelerikReport (FlxReductionRpt) From ReportWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlxReductionReport(ByVal trdxName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", trdxName, paramList, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
