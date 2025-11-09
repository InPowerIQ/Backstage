
'================================================================================================================================
' Purpose : To PlanRates for Cobra.
''
''  User Control used:
''  =====================================
''      ucGroupForGrid.ascx
''      ucReportingLocation.ascx
''  =====================================
'   Who             When           What
'' --------        -------        -------
''  kprem         24-Sep-15       Intial
''
''  Ramsekar.K    19-Feb-16       Revisit

''  prem kumar k.k. 22-sep-16     Revisit change ajax loadin add client side

''  Kowsalya L      12-Sep-2019   Calling CobraPlanRateListReport From ReportsWS and Alignment Changes
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports System.Web
Imports ReportsWS


Partial Class Cobra_PlanRates
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim wsBackStage As New wsBackStage
  
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"

        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()

        Dim rcbReportingLocation As RadComboBox = TryCast(ucReportingLocation.FindControl("rcbReportingLocation"), RadComboBox)
        rcbReportingLocation.OnClientSelectedIndexChanged = "rcbReportingLocation_SelectedIndexChanged"
        rcbReportingLocation.OnClientDropDownClosed = "rcbReportingLocation_DropDownClosed"
        rcbReportingLocation.TabIndex = 2
        rbReport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTPAGroup(ByVal GrpID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim l_Connstr As New ConnString
        Dim retMsg As String = "SUCCESS|"

        Try
            con.ConnectionString = (l_Connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = String.Format("Select count(*) from groups where grp_id= {0} and nvl(cobra_admin,'X') in('G','T')", GrpID)

            cmd = New OracleCommand(query, con)
            retMsg = retMsg + cmd.ExecuteScalar.ToString()

        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function
    'Added - Calling TelerikReport (CobraPlanRateListReport) From ReportsWS  12-Sep-2019   kowsalya L'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraPlanRateListReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "PlanRateList", paramlist, "pdf")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
