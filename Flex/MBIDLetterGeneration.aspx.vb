'================================================================================================================================
' Purpose : To MBI ID Letter Generation for Flex

'   Who             When           What
'' --------        -------        -------
''  Sethu. A       08-Dec-15       Intial
''
''  Sethu. A       25-Jan-16       TabIndex Change
''
''  Sethu. A       12-Feb-16       ToolTip Implemented
''
''  Poorna.K       13-Sep-2016     Add StyleSheeet
''
''  Surendar.R     14-Nov-2016     To Add Ajax Loading Panel.
''
''  Monica.V.K     23-Jan-2019     To change the report calling method via ReportsWS webservice
''
''  Prema Latha S  02-May-2024     Made changes to pull record based on the selected employee
''
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Data
Imports ReportsWS

Partial Class Flex_MBI_ID_LetterGeneration
    Inherits System.Web.UI.Page
    Dim Report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbPrint.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rcbGroup.Focus()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' OR g.amd_office_key LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " g.grp_num || ' (' || g.name || ') '  grpName " & _
                             " , g.grp_id " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                      " FROM " & _
                             " groups g " & _
                     " WHERE " & _
                            EnterKeyCond &
                              "AND g.mbi_grp_num IS NOT NULL " &
                  " ORDER BY " & _
                             " g.grp_num "


            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    ''Added by Monica V.K on 23-Jan-2019 for changing report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunMbiEmpIdLetterReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "MbiEmpIdLetter", ParamList, "pdf")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(sender As Object, e As System.EventArgs) Handles rbFile.Click
        Report.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub rcbGroup_OnSelectedIndexChanged(ByVal sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        LoadEmployeeList(rcbGroup.SelectedValue)
    End Sub
    Protected Sub LoadEmployeeList(ByVal grpId As String)
        Dim l_sqlconnstr As New ConnString
        Dim EmpQuery As String
        Dim dsEmployee As New DataSet
        Dim daEmployee As New OracleDataAdapter
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            rcbEmployee.Items.Clear()
            Dim rcbItem As RadComboBoxItem = New RadComboBoxItem("Select", "")
            rcbEmployee.Items.Add(rcbItem)
            EmpQuery = " SELECT UNIQUE                                                                                                                          " &
                            " pty.pty_id										                                                                pty_id          " &
                            " , pty.name || DECODE(pty.suffix, NULL, '', ' ' || pty.suffix) || ', ' || pty.first_name                                           " &
                                            "  || NVL2(pty.middle_initial, ' ' || pty.middle_initial, NULL)	                                    emp_name        " &
                       " FROM                                                                                                                                   " &
                            "   groups				        g                                                                                                   " &
                            "   JOIN mbi_eligibility_txns	met	 ON	 ( g.grp_id = met.grp_id AND met.mbi_record_type = 'IF' )                                   " &
                            "   JOIN parties			    pty	 ON	 ( met.pty_id = pty.pty_id )                                                                " &
                            "   JOIN plan_participants      pp   ON  ( pty.pty_id = pp.pty_id )                                                                 " &
                            "   JOIN addresses			    adr	 ON  ( pty.pty_id = adr.pty_id AND adr.active_flag = 'Y' )                                      " &
                            "   JOIN address_types		    adt	 ON  ( adr.add_type_id = adt.add_type_id AND adt.add_type_code = 'STREET' )                     " &
                       " WHERE                                                                                                                                  " &
                            "  g.grp_id = :P_GRP_ID                                                                                                             " &
                       " ORDER BY                                                                                                                               " &
                            "  emp_name                                                                                                                         " &
                            "  , pty.pty_id "

            daEmployee = New OracleDataAdapter(EmpQuery, con)
            daEmployee.SelectCommand.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grpId

            daEmployee.Fill(dsEmployee)
            rcbEmployee.DataSource = dsEmployee
            rcbEmployee.DataBind()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            daEmployee.Dispose()
            dsEmployee.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
