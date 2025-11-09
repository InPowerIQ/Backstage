'================================================================================================================================
' Purpose : AccountsDetails
'
' Modification history
'
' Who               When            What
''--------          -------         -------
'' Uma              08-Dec-15       Initial 
''
'' Uma              25-Jan-16       Tab Index Changes
''
'' Uma              03-Feb-16       SSN/Name Caption Change
''
'' poorna.K         13-Sep-2016     Add StyleSheeet
''
'' Freeda.S.N       28-Oct-16       To add Ajax loading Panel
''
'' Karthik          02-Dec-16       Changed operator property in cvToDate.
''
'' Yogeshkumar K G  18-Jun-2020     Rdf To Trdx Conversion.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Flex_AccountsDetails
    Inherits System.Web.UI.Page
    Dim l_connstrs As New ConnString
    Dim report As New wsBackStage
    Dim rcbGroup As RadComboBox
    Dim rcbPlans As RadComboBox

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsFlexBenType.ConnectionString = l_connstrs.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroup_DropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        rcbPlans = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientDropDownClosed = "rcbPlans_DropDownClosed"
        rcbPlans.TabIndex = "2"



        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    'Commenetd by Freeda.S.N
    'Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrint.Click
    '    Dim paramlist As String = "+P_GRP_ID=" + rcbGroup.SelectedValue + "+P_PLN_ID=" + rcbPlans.SelectedValue + "+P_FLX_BEN_ID=" + rcbBenefit.SelectedValue + "+P_PTY_ID=" + rcbSSN.SelectedValue & "+P_START_DATE=" + Format(rdpFromDate.SelectedDate, "dd-MMM-yyyy") & "+P_END_DATE=" + Format(rdpToDate.SelectedDate, "dd-MMM-yyyy") + "+P_MASK_SSN=" & IIf(cbMaskSSN.Checked = True, "Y", "N")
    '    report.RunReport("flx_acc_det_rpt", "PDF", paramlist)
    'End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFlexBenCount(ByVal pln_id As String, ByVal flx_ben_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim count As String = ""

        Try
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
    'Added by Yogeshkumar KG on 18-Jun-2020 - Calling TelerikReport (FlxAccDetRpt) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlxAccDetRptReport(ByVal Param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlxAccDetRpt", Param, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    'Added by Freeda.S.N(28-Oct-16 ) for Ajax Loading Panel
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
