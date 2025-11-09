'================================================================================================================================
' Purpose : Flex/ Forfeiture Summary Details report
'
' Modification history
'
' Who              When           What
''--------        -------        -------
'' Uma           09-Dec-15       Initial
'' Uma           25-Jan-16       Tab Index Changes
'' Uma           03-Feb-16       Alignment & Combobox properties changes 
'' Poorna.K      13-Sep-2016     Add StyleSheeet
'' Surendar.R    10-Nov-2016     To Add Ajax Loading panel
'' Abinaya B     17-Jan-2019     Calling FlxForfeitureRpt01Report from ReportsWS,also vertical alignment changes to be done.
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Flex_ForfeitureSummary
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim report As New wsBackStage
    Dim rcbGroup As RadComboBox
    Dim rcbPlans As RadComboBox

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsFlexBenType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        rcbPlans = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientTextChange = "rcbPlans_OnClientTextChange"
        rcbPlans.TabIndex = "2"

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlConstr As New ConnString
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( pty.fid_ssn like '{0}' OR pty.first_name LIKE '{0}' OR pty.name LIKE '{0}' )", matchStr)

        If context("PLN_ID") <> "" Then
            query = " SELECT " & _
                                    " pty.pty_id     " & _
                                    " , pty.fid_ssn    " & _
                                    " , pty.first_name " & _
                                    " , pty.name " & _
                                    " , pty.middle_initial " & _
                                    " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	PTY_NAME" & _
                            " FROM " & _
                                    " parties pty " & _
                            " WHERE " & _
                                    " EXISTS ( " & _
                                                " SELECT " & _
                                                        " 1 " & _
                                                " FROM  " & _
                                                        "  party_types pt, party_usages pu   " & _
                                                " WHERE " & _
                                                        " pu.pty_id = pty.pty_id  " & _
                                                        " AND  pt.pty_typ_id=pu.pty_typ_id " & _
                                                        " AND  pt.pty_typ_code ='INS'  " & _
                                                        " )" & _
                                    " AND  pty.pty_id IN  " & _
                                            "  ( " & _
                                            "   SELECT " & _
                                                    "  pty_id " & _
                                            "   FROM " & _
                                                    "  plan_participants " & _
                                            "   WHERE " & _
                                                    "  pln_id = " & context("PLN_ID") & " " & _
                                            "  ) " & _
                                    " AND " & EnterKeyCond & ""


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPty As New OracleDataAdapter(cmd)
            Dim dtPty As New DataTable()
            Try
                con.Open()
                daPty.Fill(dtPty)
                For Each dtRow As DataRow In dtPty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("middle_initial") = dtRow("middle_initial").ToString()
                    itemData.Attributes("PTY_NAME") = dtRow("PTY_NAME").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPty.Dispose()
                daPty.Dispose()
                con.Close()
            End Try

        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexBenCount(ByVal pln_id As String, ByVal flx_ben_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim count As String = "SUCCESS|"
        Try

            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            cmd.Connection = con
            cmd.CommandText = " SELECT " & _
                                          "count(*) " & _
                              " FROM " & _
                                        " PLAN_FLEX_BENEFITS pfb " & _
                              " WHERE " & _
                                        " pfb.pln_id =" & pln_id & " " & _
                                        " AND    pfb.flx_ben_id =" & flx_ben_id
            con.Open()

            count = count + cmd.ExecuteScalar.ToString()

        Catch ex As Exception
            count = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return count
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (FlxForfeitureRpt01) From ReportsWS  Jan-17-2019   Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlxForfeitureRpt01Report(ByVal Param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlxForfeitureRpt01", Param, "pdf")
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
