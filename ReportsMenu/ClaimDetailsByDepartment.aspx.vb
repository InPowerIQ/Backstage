'=====================================================================================
'' Purpose :To Print Claim Details By Department.

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   22-Jun-2016          Initial
''  Freeda                19-sep-2016          To add StyleSheet
''  Azhagu Subramaniyan   10-Sep-2020          Rdf to Trdx Conversion and Report Calling via new webservice
'======================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS

Partial Class ReportsMenu_ClaimDetailsByDepartment
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim Report As New wsBackStage
    Dim rcbNetworks As RadComboBox
    Dim rcbGroup As RadComboBox
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsReportClaims.asmx"))

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupOnClientDropDownClosed"
        rcbGroup.Width = 130
        rcbGroup.TabIndex = 1
        rcbGroup.Focus()

        rcbNetworks = TryCast(ucCBNetworks.FindControl("rcbNetworks"), RadComboBox)
        rcbNetworks.Width = 130
        rcbNetworks.OnClientDropDownClosed = "rcbNetworks_OnClientDropDownClosed"
        rcbNetworks.TabIndex = 6

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackstage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProvierSSN(ByVal ProvidSSN As String) As String
        Dim l_connstr As New ConnString
        Dim Result As String = ""
        Dim Query As String = ""
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            Query = " SELECT " & _
                          " COUNT(*) " & _
                    " FROM " & _
                          " parties pty " & _
                    " WHERE " & _
                          " fid_ssn = '" & ProvidSSN & "'" & _
                                " AND EXISTS( " & _
                                                " SELECT " & _
                                                            "  1 " & _
                                                " FROM " & _
                                                            " party_usages pu " & _
                                                            " JOIN  party_types pt ON ( pt.pty_typ_id = pu.pty_typ_id) " & _
                                                " WHERE " & _
                                                            "  pu.pty_id = pty.pty_id " & _
                                                            "  AND pt.pty_typ_code = 'PRO') "

            cmd = New OracleCommand(Query, con)
            Result = "SUCCESS" + "|" + cmd.ExecuteScalar().ToString
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString().Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function
    Protected Sub rbfile_Click(sender As Object, e As System.EventArgs) Handles rbfile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunClaimDetailsByDepartmentReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ClaimDetByDepartment", param, "pdf")
        Return OutFileName
    End Function
End Class
