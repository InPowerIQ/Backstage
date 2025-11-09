'================================================================================================================================
' Purpose : Accounts Summary
'
' Modification history
'
' Who              When           What
''--------        -------        -------
'' Uma           30-Nov-15       Initial
''
'' Uma           25-Jan-16       Tab Index Changes
''
'' Uma           03-Feb-16       SSN/Name Caption Change
''
'' poorna.K      13-Sep-2016     Add StyleSheeet
''
'' Shabitha.S    29-Nov-2016     To Add Ajax Loading Panel
''
'' Krishnamoorthy S 21-feb-2018   To Add Excel Format for converted RDF to generate Report.
''
'' Abinaya B       16-Nov-2018    Calling  flx_acc_sum_rpt_xls report from ReportsWS.
''
'' Abinaya B       17-Jan=2019    To Change the report destination format as “xlsx” instead of “xls” while converting Oracle reports to Telerik reports.
''
'' Abinaya B       27-Feb-2019    Changed alert message for image button (rbExcel)

'' Muthukaalai G   12-Jul-2019    Calling TelerikReport (FlxAccSumRpt) From ReportsWS.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.IO
Imports ReportsWS

Partial Class Flex_AccountsSummary
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage
    Dim rcbGroup As RadComboBox
    Dim rcbReportingLocation As RadComboBox
    Dim rcbPlans As RadComboBox

    Protected Sub Flex_AccountsSummary_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        sdsFlexBenType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsFlex.asmx"))

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        rcbReportingLocation = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_OnClientSelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownOpening = "rcbReportingLocation_OnClientDropDownOpening"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_DropDownClosed"
        rcbReportingLocation.TabIndex = "2"

        rcbPlans = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientDropDownClosed = "rcbPlans_DropDownClosed"
        rcbPlans.TabIndex = "3"

        rbExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFlexBenCount(ByVal pln_id As String, ByVal flx_ben_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim count As String = ""
        Try

            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            cmd.Connection = con
            cmd.CommandText = " SELECT " &
                                          "count(*) " &
                              " FROM " &
                                        " PLAN_FLEX_BENEFITS pfb " &
                              " WHERE " &
                                        " pfb.pln_id =" & pln_id & " " &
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

    'Added - Calling TelerikReport (flx_acc_sum_rpt_xls) From ReportsWS 16-Nov-2018 Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAccountsSummaryXlsReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "flx_acc_sum_rpt_xls", ParamList, "xlsx")
        Return OutFileName
    End Function
    'Added by Muthukaalai G On (12-Jul-2019) - Calling TelerikReport (FlxAccSumRpt) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlxAccSumRptReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlxAccSumRpt", paramList, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
