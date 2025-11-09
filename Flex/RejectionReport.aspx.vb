'========================================================================================================
' Purpose : To Rejection Report for Flex.

'   Who             When           What
'' --------        -------        -------
''  Saranya. A     06-Nov-15       Intial
''  Shahithya      09-Dec-15       To run the report
''  Uma            25-Jan-16       Tab Index Changes
''  Poorna.K       13-Sep-2016     Add StyleSheeet
''  Ushanandhini M 14-Nov-2016     To add Ajax Loading Panel
''  Muthukaalai G  25-Apr-2019     To Change the report calling method
'' ======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Flex_RejectionReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim rcbRejRepGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbRejRepGroup.OnClientSelectedIndexChanged = "rcbRejRepGroup_SelectedIndexChanged"
        rcbRejRepGroup.OnClientDropDownClosed = "rcbRejRepGroup_OnClientDropDownClosed"
        rcbRejRepGroup.TabIndex = "1"
        rcbRejRepGroup.Focus()

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbPlans As RadComboBox = TryCast(ucPlanNum.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientDropDownClosed = "rcbPlans_OnClientDropDownClosed"
        rcbPlans.TabIndex = "2"

        rbRejRepPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)>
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
        EnterKeyCond = String.Format(" ( pty.FID_SSN like '{0}' OR pty.NAME LIKE '{0}' )", matchStr)

        If context("PLN_ID").ToString <> "" Then

            query = "SELECT " &
                        " pty.FID_SSN" &
                        " , pty.NAME " &
                        " , pty.PTY_ID " &
                        " , p.PLN_NUM " &
                        " , p.DESCRIPTION " &
                        " , PP.PLN_ID " &
                        " , pp.pln_prt_id " &
                        " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	PTY_NAME" &
                    " FROM " &
                        " Plan_participants pp " &
                        " JOIN plans p ON (p.PLN_ID = pp.PLN_ID) " &
                        " JOIN PARTIES pty ON (pty.PTY_ID=pp.PTY_ID) " &
                    " WHERE " &
                            " pp.PLN_ID  = " & context("PLN_ID") & "" &
                            " AND " & EnterKeyCond & "" &
                    "  ORDER BY " &
                        "  pty.FID_SSN"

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
                    itemData.Text = dtRow("FID_SSN").ToString()
                    itemData.Value = dtRow("pln_prt_id").ToString()
                    itemData.Attributes("NAME") = dtRow("NAME").ToString()
                    itemData.Attributes("PLN_NUM") = dtRow("PLN_NUM").ToString()
                    itemData.Attributes("DESCRIPTION") = dtRow("DESCRIPTION").ToString()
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
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    'Added by Muthukaalai G On (25-Apr-2019) - Calling TelerikReport (FlexRejectAmtRep01) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexRejectAmtRep01Report(ByVal format As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlexRejectAmtRep01", paramList, format)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
