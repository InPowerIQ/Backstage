'================================================================================================================================
''   Who                       When                What  
'' ----------             -----------         ----------------------------
'' M.Ushanandhini         23-Oct-2018         Initial
''
'' Deepika G              15-Nov-2018         Added Combobox for selecting school and carrier
''
'' Deepika G              30-Nov-2018         Removed EnableLoadOnDemand Property in rcbGroup Combobox
''
'' Deepika G              03-Dec-2018         Changes in Combobox Filter condition 
''
'' Deepika G              22-Jan-2019         Changed the Excel format as xlsx.
'' 
'' Deepika G              27-Feb-2019         Changed Split[1] in RunReportSuccess() to display the error message.
'================================================================================================================================
Imports System.Web.Services
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.Data

Partial Class PM_NetworkStatusReport
    Inherits System.Web.UI.Page

    Dim report As New wsBackStage
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim l_where As String = ""
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        query = " SELECT " &
                     " g.grp_num " &
                     " , g.grp_id " &
                     " , g.name " &
                " FROM " &
                    " groups g " &
                " WHERE " &
                     " g.school_flag='Y' " &
                      EnterKeyCond &
                " ORDER BY " &
                    " g.grp_num "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProcess As New OracleDataAdapter(cmd)
        Dim dtProcess As New DataTable()

        Try
            con.Open()
            daProcess.Fill(dtProcess)
            For Each dtRow As DataRow In dtProcess.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Text = dtRow("grp_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString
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
            dtProcess.Dispose()
            daProcess.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    "   wf_carr_id " & _
                    " , wf_carr_code " & _
                    " , wf_carr_name " & _
                " FROM " & _
                    " wf_Carriers " & _
                " ORDER BY " & _
                    " wf_carr_code"

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("wf_carr_code").ToString()
                itemData.Value = dtRow("wf_carr_id").ToString()
                itemData.Attributes("wf_carr_name") = dtRow("wf_carr_name").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunNetworkStatusReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ProvCredInfo", param, "xlsx")
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
