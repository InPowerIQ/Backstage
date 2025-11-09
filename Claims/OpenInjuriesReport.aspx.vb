''
''=========================================================================================================================================================
'' Purpose : To Generate Open Injury Report.
''
'' Who                      When            What
''-----------------     --------------  ------------------------------------------------------------------------------------------------------------------------
'' Balabhuvana             14-May-2021    Initial


Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Partial Class Claims_OpenInjuriesReport
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rcbGroup.Focus()
        rbPrintExcel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim l_OracleConnStr As New ConnString
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format("  ( g.grp_num like '{0}' OR g.name LIKE '{0}') AND ", matchStr)


        query = " SELECT " &
                             " g.grp_num || ' (' || g.name || ') '  grpName " &
                             " , g.grp_id " &
                             " , g.grp_num " &
                             " , g.name " &
               " FROM " &
                             " groups g " &
              " WHERE " &
                    EnterKeyCond &
                    " EXISTS( " &
                            " SELECT " &
                                    " 1 " &
                            " FROM " &
                                    " plans p " &
                            " WHERE " &
                                    " p.grp_id = g.grp_id  " &
                                    " AND p.secondary_insurance_flag = 'Y' " &
                            " ) "


        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()
            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunOpenInjuriesReport(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "OpenInjuriesReport", paramList, "xlsx")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
