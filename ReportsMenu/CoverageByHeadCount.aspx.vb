'' Purpose : To Run Report
'' -----------------------------------------------------
'' Modification History
'' -----------------------------------------------------
'' Who              When            What
'' -----------------------------------------------------
'' Sridevi K R      07-14-2016      Initial
'' Reshma.R         09-21-2016      To add Ajax Loading Panel
'' Ruba P           08-08-2019      Trdx report calling Via New WebService Call
''------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.IO
Imports ReportsWS
Partial Class ReportsMenu_CoverageByHeadCount
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        Dim rcbGroup As RadComboBox = TryCast(ucGrpForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "GroupSelectedIndexChange"
        rcbGroup.OnClientDropDownClosed = "Group_OnClientDropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Width = 120
        rcbGroup.Focus()
        rbGenRpt.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        'added by Ruba P 08-Aug-2019'
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPlanTypeCode() As String
        Dim conPlnCode As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmdPlnCode As New OracleCommand
        Dim result As String = ""

        Try
            Dim queryCode As String = String.Format(" SELECT " & _
                                                         "  pln_typ_id  " & _
                                                    " FROM   " & _
                                                         " plan_types  " & _
                                                    " WHERE  " & _
                                                        " pln_typ_code ='MEDICAL' ")

            conPlnCode.Open()
            cmdPlnCode = New OracleCommand(queryCode, conPlnCode)
            result = cmdPlnCode.ExecuteScalar()


        Catch ex As Exception
            result = "ERROR|" & ex.Message.Replace("""", "'")
            cmdPlnCode.Dispose()
            conPlnCode.Close()

        Finally
            cmdPlnCode.Dispose()
            conPlnCode.Close()
        End Try
        Return result
    End Function

    'Added - Calling TelerikReport (CoverageByHeadCount) From ReportsWS  08-Aug-2019  Ruba P'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCoverageByHeadcountReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "CoverageByHeadcount", paramlist, "xlsx")
        Return OutFileName
    End Function
End Class
