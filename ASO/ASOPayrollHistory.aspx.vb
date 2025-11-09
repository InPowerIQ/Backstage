''=====================================================================================
' Purpose : ASO/ Payroll Draft List 

''   Who                    When                What  
'' ----------            -----------           -------
'' Yogesh               16-Oct-2015            Initial
'' Prem                 29-Aug-2016            Loading Panel server side to client side changed  
'' Muthukaalai.G        09-Oct-2018            To Change the report calling method
'' Muthukaalai G        03-Feb-2020            Removed GetPayrollDate(), combobox for payroll date - rcbPayrolldate, 
''                                             Changed P_PAYROLL_DATE To P_EVENT_DATE_FROM And P_EVENT_DATE_TO
'===============================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS
Partial Class ASO_ASOPayrollHistory
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            RadScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        sdsASOSerStatus.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))

        rcbASOGroup.Focus()
        rbPrintXls.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    ''Added by Prem to reterive Aso Groups based on the text entered
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetASOGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_connstr As New ConnString
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' ) ", matchStr)

        If context("matchStr").ToString <> "" Then

            Dim query As String = " SELECT " & _
                            " g.grp_num || ' (' || g.name || ') '  grpName " & _
                            " , g.grp_id " & _
                            " , g.grp_num " & _
                            " , g.name " & _
                    " FROM " & _
                            " groups g " & _
                    " WHERE " & _
                           EnterKeyCond &
                           " AND grp_id in (select grp_id from group_aso_service_hdrs)" & _
                  " ORDER BY " & _
                            " g.grp_num "


            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daASO As New OracleDataAdapter(cmd)
            Dim dtASO As New DataTable()

            Try
                con.Open()
                daASO.Fill(dtASO)
                For Each dtRow As DataRow In dtASO.Rows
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
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtASO.Dispose()
                daASO.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''Added by Prem to reterive Aso PayrollCycle based on the text entered
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayrollCycle(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim grp_id As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_connstr As New ConnString
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( ct.cyc_typ_code like '{0}' OR ct.description LIKE '{0}' ) ", matchStr)

        If context("grp_id").ToString <> "" Then
            grp_id = context("grp_id").ToString
        Else
            grp_id = "NULL"
        End If

        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                             " ct.cyc_typ_id " &
                             " ,ct.cyc_typ_code " &
                             " , ct.description " &
                     " FROM " &
                            " cycle_types ct " &
                     " WHERE " &
                             EnterKeyCond &
                             " AND cyc_typ_id IN(select cyc_typ_id from group_aso_payrolls where grp_id = NVL(" & grp_id & ",grp_id))" &
                    " ORDER BY " &
                             " ct.cyc_typ_code "

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daASO As New OracleDataAdapter(cmd)
            Dim dtASO As New DataTable()

            Try
                con.Open()
                daASO.Fill(dtASO)
                For Each dtRow As DataRow In dtASO.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("cyc_typ_code").ToString()
                    itemData.Value = dtRow("cyc_typ_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("cyc_typ_code") = dtRow("cyc_typ_code").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtASO.Dispose()
                daASO.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    'Added by Muthukaalai G On (09-Oct-2018) - Calling TelerikReport (ASOPayrollHistory) From ReportsWS'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunASOPayrollHistoryReport(ByVal format As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ASOPayrollHistory", paramList, format)
        Return OutFileName
    End Function
    Protected Sub page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
