'=====================================================================================
'' Purpose : View The Post Term Claims .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj     19-Jun-2015           Initial
''
''  Malathy                  18-May-2016         Initial
''
''  Nandhinidevi             13-sep-2016         Added Stylesheet  
''
''  Vignesh Babu.S.S        11-Oct-2016         To Add Ajax Loading Panel.
''
''  Madhumitha M            30-Dec-2019         Added Memeber ID in rcbSSN Dropdrown.

'' Sathish kumar S R        15-Jun-2020         Rdf to Trdx Conversion and to change the report calling method via ReportsWS webservice

'======================================================================================
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Web.Services

Partial Class Claims_PostTermClaims
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    '' Updated By Vignesh Babu.S.S on 10-11-2016 to Stop the Tab Index in View Button
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        rbView.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rcbGroupNum.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Protected Sub rbView_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbView.Click
    '    Dim param As String = ""
    '    Dim report As New wsBackStage
    '    If rcbGroupNum.Text = "" Then
    '        hfSelGrpID.Value = ""
    '        rtbGrpName.Text = ""
    '    End If
    '    If rcbSSN.Text = "" Then
    '        hfSelPtyID.Value = ""
    '        rtbPartyName.Text = ""
    '    End If
    '    If hfSelGrpID.Value <> "" Then
    '        param = "+p_grp_id=" & hfSelGrpID.Value
    '    End If
    '    If hfSelPtyID.Value <> "" Then
    '        param = param + "+p_pty_id=" & hfSelPtyID.Value
    '    End If
    '    If Not rdpFromDate.SelectedDate Is Nothing Then
    '        param = param + "+p_start_date=" & rdpFromDate.SelectedDate
    '    End If
    '    If Not rdpToDate.SelectedDate Is Nothing Then
    '        param = param + "+p_end_date=" & rdpToDate.SelectedDate
    '    End If
    '    report.RunReport("post_term_claims", "PDF", param)
    'End Sub

    '' Added by Vignesh Babu.S.S on 10-11-2016 To Retrieve The Report File
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub


    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    ''Added by Sathish kumar S R on 15-Jun-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPostTermClaimsReport(ByVal param As String, ByVal format As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "PostTermClaims", param, format)
        Return OutFileName
    End Function
End Class
