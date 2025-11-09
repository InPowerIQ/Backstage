'==============================================================================================
'' Purpose : View the Claims paid details by the CPT code.

''   Who                    When                What  
'' ----------            -----------           -------
'' Malathy               30-Nov-2016            Initial
''
'' Pavithra D           12-Nov-2018             Changed Report calling path via New web service
''
'' Pavithra D           17-Jan-2019             Changed destination format as xlsx instead of xls
'==================================================================================================

Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI
Imports ReportsWS

Partial Class PM_ClaimPaidByCPTCode
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupNum_OnClientDropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function CalculatePeriod(ByVal ToDate As String, ByVal FromDate As String) As Array
        Dim con As New OracleConnection
        Dim l_SqlConnstr As New ConnString
        con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result(2) As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result(0) = "Session Expired"
            Return result
        End If

        Try

            Dim Query As String = " SELECT " &
                                           " ROUND(months_between ( to_date('" & ToDate & "') + 1, to_date( ' " & FromDate & " ' )), 2)  " &
                                " FROM " &
                                          " dual "

            con.Open()
            cmd = New OracleCommand(Query, con)
            result(1) = cmd.ExecuteScalar()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimPaidByCPTCode(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimPaidByCPTCode", paramList, "xlsx")
        Return OutFileName
    End Function


End Class
