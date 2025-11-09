'========================================================================================================================================
' Purpose : CheckStatusReport

'   Who                         When             What
'' --------                     -------          -------
''  Sethu. A                    01-19-2016       Intial
''
''  Siddharth.R                 21-Mar-2016      Revist on this page
''
''  Freeda                      16-sep-2016      To add StyleSheet
''
''  Vignesh Babu.S.S            14-Nov-2016      To add Ajax Loading Panel
''
''  Azhagu Subramaniyan K R     30-Sep-2019      Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice
'' ======================================================================================================================================
'' RadcomboBox used
'
'  1. rcbBankCode - SqlDataSource - sdsBankAccounts
'' 2. rcbCheckStatus - SqlDataSource - sdsCheckStatus
''=======================================================================================================================================
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class MailRoom_CheckStatusReport
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim Report As New wsBackStage


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If


        sdsBankAccounts.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsCheckStatus.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rbGenerateExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rcbBankCode.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    '' Commented By Vignesh Babu.S.S on 11-14-2016

    'Protected Sub rbGenerateReport_Click(sender As Object, e As System.EventArgs) Handles rbGenerateReport.Click
    '    Dim l_where As String = get_where_clause()
    '    Dim reportname As String = "chk_status_rep_01"

    '    Report.RunReport(reportname, "PDF", "+cg$p_P_WHERE=" & l_where & "+cg$p_p_FOR_EXCEL=N+cg$p_P_bnk_acc_code=" & rcbBankCode.Text & "+cg$p_P_chk_status=" & rcbCheckStatus.Text & "+cg$p_P_prn_from_date=" & Format(rdpPrintFromDate.SelectedDate, "MM-dd-yyyy").ToString & "+cg$p_P_prn_to_date=" & Format(rdpPrintToDate.SelectedDate, "MM-dd-yyyy").ToString & "+cg$p_P_void_from_date=" & Format(rdpVoidFromDate.SelectedDate, "MM-dd-yyyy").ToString & "+cg$p_P_void_to_date=" & Format(rdpVoidToDate.SelectedDate, "MM-dd-yyyy").ToString)
    'End Sub

    '' Commented By Vignesh Babu.S.S on 11-14-2016

    'Protected Function get_where_clause() As String
    '    Dim l_where As String = ""

    '    If rcbBankCode.SelectedValue <> "" Then
    '        l_where = l_where & "NVL(chk_reg.bnk_acc_id,~chk_pkg.get_bnk_for_chk_reg(chk_reg.chk_reg_id))=" & rcbBankCode.SelectedValue
    '    End If

    '    If rcbCheckStatus.SelectedValue <> "" Then
    '        l_where = l_where & "~AND~chk_reg.chk_status_id=" & rcbCheckStatus.SelectedValue
    '    End If

    '    If rdpPrintFromDate.SelectedDate.ToString <> "" Then
    '        l_where = l_where & "~AND~chk_reg.chk_date>=TO_DATE(''" & Format(rdpPrintFromDate.SelectedDate, "dd-MM-yyyy").ToString & "~00:00:00'',''DD-MM-YYYY~HH24:MI:SS'')"
    '    End If

    '    If rdpPrintToDate.SelectedDate.ToString <> "" Then
    '        l_where = l_where & "~AND~chk_reg.chk_date<=TO_DATE(''" & Format(rdpPrintToDate.SelectedDate, "dd-MM-yyyy").ToString & "~23:59:59'',''DD-MM-YYYY~HH24:MI:SS'')"
    '    End If

    '    If rdpVoidFromDate.SelectedDate.ToString <> "" Then
    '        l_where = l_where & "~AND~chk_reg.chk_void_date>=TO_DATE(''" & Format(rdpVoidFromDate.SelectedDate, "dd-MM-yyyy").ToString & "~00:00:00'',''DD-MM-YYYY~HH24:MI:SS'')"
    '    End If

    '    If rdpVoidToDate.SelectedDate.ToString <> "" Then
    '        l_where = l_where & "~AND~chk_reg.chk_void_date<=TO_DATE(''" & Format(rdpVoidToDate.SelectedDate, "dd-MM-yyyy").ToString & "~23:59:59'',''DD-MM-YYYY~HH24:MI:SS'')"
    '    End If

    '    Return l_where
    'End Function

    'Protected Sub rbGenerateExcel_Click(sender As Object, e As System.EventArgs) Handles rbGenerateExcel.Click
    '    Dim l_where As String = get_where_clause()
    '    Dim reportname As String = "chk_status_rep_01"

    '    Report.RunReport(reportname, "DELIMITEDDATA+DELIMITED_HDR=NO", "+cg$p_P_WHERE=" & l_where & "+cg$p_p_FOR_EXCEL=Y+cg$p_P_bnk_acc_code=" & rcbBankCode.Text & "+cg$p_P_chk_status=" & rcbCheckStatus.Text & "+cg$p_P_prn_from_date=" & Format(rdpPrintFromDate.SelectedDate, "MM-dd-yyyy").ToString & "+cg$p_P_prn_to_date=" & Format(rdpPrintToDate.SelectedDate, "MM-dd-yyyy").ToString & "+cg$p_P_void_from_date=" & Format(rdpVoidFromDate.SelectedDate, "MM-dd-yyyy").ToString & "+cg$p_P_void_to_date=" & Format(rdpVoidToDate.SelectedDate, "MM-dd-yyyy").ToString)
    'End Sub

    '' Added By Vignesh Babu.S.S on 11-14-2016 

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunChkStatusRep01Report(ByVal format As String, ByVal Param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ChkStatusRep01", Param, format)
        Return OutFileName
    End Function
End Class
