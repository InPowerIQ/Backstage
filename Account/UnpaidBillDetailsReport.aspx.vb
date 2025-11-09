'================================================================================================================================
' Purpose : Unpaid Bill Details Report.

'   Who             When           What
'' --------        -------        -------
''  Saranya. A,    12-Nov-15       Intial
''  Karthik
''
''  Karthik        08-Jul-16       Revisit.  
''
''  Gowtham RK     30-Jan-2019     Changed Report calling path via ReportsWS webservice.
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS

Partial Class Account_UnpaidBillDetailsReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            rdpAsToDate.SelectedDate = Date.Today
        End If
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
        rcbGroup.TabIndex = 1
        TryCast(ucGroupForGrid.FindControl("hfAddWhere"), HiddenField).Value = "AND g.cobra_admin='T'"
        If Not Page.IsPostBack Then
            rcbGroup.Focus()
            rbGenerateReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Gowtham RK on 30-Jan-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPayUnpaidBillDetailsReport(ByVal trdxparam As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CobraPcpUnpaidRep", trdxparam, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class