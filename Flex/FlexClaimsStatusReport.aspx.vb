'===================================================================================================
' Purpose : To Flex Claims Status Report for Flex

'   Who              When           What
'' --------         -------        -------
''  Saranya. A      04-Nov-15       Intial
''  Shahithya       08-Dec-15       To run the report
''  Uma             25-JAN-16       TabIndex Changes 
''  Poorna.K        13-Sep-2016     Add StyleSheeet
''  Ushanandhini M  14-Nov-2016     To add Ajax Loading Panel
''  Abinaya B       04-Dec-2018     Calling FlexClmStatusRep01 Report from ReportsWS 
''                                  & also vertical alignment changes to be done , also changed cbMaskSSN default value is checked true.  
'' =================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Flex_FlexClaimsStatusReport
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        Dim rcbFlxClmStaGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbFlxClmStaGroup.OnClientSelectedIndexChanged = "rcbFlxClmStaGroup_SelectedIndexChanged"
        rcbFlxClmStaGroup.OnClientTextChange = "rcbFlxClmStaGroup_OnClientTextChange"
        rcbFlxClmStaGroup.TabIndex = "1"
        rcbFlxClmStaGroup.Focus()

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Dim rcbPlans As RadComboBox = TryCast(ucPlanNum.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientDropDownClosed = "rcbPlans_OnClientDropDownClosed"
        rcbPlans.TabIndex = "2"

        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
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

        EnterKeyCond = String.Format(" ( p.FID_SSN like '{0}' OR p.FIRST_NAME LIKE '{0}' OR p.NAME LIKE '{0}' )", matchStr)

        If context("PLN_ID").ToString <> "" Then
            query = " SELECT " &
                                    " p.PTY_ID     " &
                                    " , p.FID_SSN    " &
                                    " , p.FIRST_NAME " &
                                    " , p.NAME " &
                                    " , p.MIDDLE_INITIAL " &
                                     " , SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 30)	PTY_NAME" &
                            " FROM " &
                                    " parties p " &
                            " WHERE " &
                                    "  EXISTS " &
                                    " ( " &
                                    " SELECT  " &
                                        " 1    " &
                                    " FROM " &
                                            " party_usages pu " &
                                            " , party_types pt " &
                                    " WHERE  " &
                                             " pu.pty_id = p.pty_id " &
                                             " AND  pt.pty_typ_id = pu.pty_typ_id  " &
                                             " AND pt.pty_typ_code='INS'  " &
                                              " ) " &
                                                " AND pty_id in  " &
                                                "   ( " &
                                                "       SELECT  " &
                                                "           pty_id  " &
                                                "       FROM " &
                                                "           plan_participants  " &
                                                "       WHERE " &
                                                " 	        pln_id  = " & context("PLN_ID") & " " &
                                                "   ) " &
                                    " AND " & EnterKeyCond & "" &
                                    "  ORDER BY " &
                                         "  p.NAME,p.FIRST_NAME "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPty As New OracleDataAdapter(cmd)
            Dim dtPty As New DataTable()
            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daPty.Fill(dtPty)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtPty.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("FID_SSN").ToString()
                    itemData.Value = dtRow("PTY_ID").ToString()
                    itemData.Attributes("FIRST_NAME") = dtRow("FIRST_NAME").ToString()
                    itemData.Attributes("NAME") = dtRow("NAME").ToString()
                    itemData.Attributes("MIDDLE_INITIAL") = dtRow("MIDDLE_INITIAL").ToString()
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

    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
    'Added - Calling TelerikReport (FlexclmStatusRep01) From ReportsWS  04-Dec-2018   Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexClaimsStatusReport(ByVal trdxparam As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlexClmStatusRep01", trdxparam, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
