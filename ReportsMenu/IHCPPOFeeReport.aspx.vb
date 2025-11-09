''========================================================================
' Purpose : To Generate a Report for IHCPPOFeeReport.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R            06-Jun-16        Initial 
'' 
'' Poorna.K             21-Sep-16        To add Ajax panel
''
'' ArunPrasad           30-Jul-2019      Report calling path via ReportsWS webservice in the page.
''
'' ================================================================================================================================

Imports System.Data
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports ReportsWS
Partial Class ReportsMenu_IHCPPOFeeReport
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rdpIHCPPOFeeReport.Focus()
        rbIHCPPOPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCount(ByVal IHCBilldate As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result(2) As String

        Try
            Dim Count As String = " SELECT " & _
                                          " COUNT(bh.bil_hdr_id) " & _
                                      " FROM " & _
                                           " groups				    g " & _
                                           " , reporting_locations	rl " & _
                                           " , bill_hdrs			    bh " & _
                                           " , bill_status_types		bst " & _
                                      " WHERE " & _
                                           " g.grp_num LIKE 'IHC%'	 " & _
                                           " AND bh.bill_date = '" & IHCBilldate & "'" &
                                           " AND g.grp_id = rl.grp_id " & _
                                           " AND rl.rep_loc_id = bh.rep_loc_id " & _
                                           " AND bh.bil_sta_id = bst.bil_sta_id " & _
                                           " AND bst.bill_status_code = 'NEW' "
            Con.Open()
            cmd = New OracleCommand(Count, Con)
            result(1) = cmd.ExecuteScalar.ToString
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return result
    End Function

    ' Added by ArunPrasad on 07-30-2019 - Begin
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunIhcPpoFeeReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "IhcPpoFeeReport", ParamList, "PDF")
        Return OutFileName
    End Function
    ' Added by ArunPrasad on 07-30-2019 - End

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
