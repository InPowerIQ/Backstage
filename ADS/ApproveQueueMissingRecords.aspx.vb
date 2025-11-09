'================================================================================================================================
'purpose To Generate report for Approve Queue Missing Records

''   Who                        When                What  
'' ----------              -----------         ----------------------------
'' Gayathiri P             08-Feb-2019               Initial
''
'' Sruthi  G                27-Mar-2020             Cloud Migration
'===================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports ReportsWS
Imports Telerik.Web.UI

Partial Class ADS_ApproveQueueMissingRecords
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbShowMissingRecords.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim l_where As String = ""
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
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
                itemData = New RadComboBoxItemData
                itemData.Value = dtRow("grp_id").ToString()
                itemData.Text = dtRow("grp_num").ToString()
                itemData.Attributes("name") = dtRow("name").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function Runapprovequeue(ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ApproveQueueMissingRecords", paramList, "xlsx")
        Return OutFileName
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ApproveQueue(ByVal GroupId As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim sCmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim retMsg As String = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            retMsg = "Session Expired"
            Return retMsg
        End If
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            sCmd = con.CreateCommand()

            sCmd = New OracleCommand("ads_sch_trmt_pkg.apprv_miss_ads_txns", con)
            sCmd.CommandType = Data.CommandType.StoredProcedure

            If GroupId <> "" Then
                sCmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GroupId
            Else
                sCmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = DBNull.Value
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            sCmd.Parameters.Add(ErrMsg)
            sCmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                retMsg = ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            retMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            sCmd.Dispose()
            con.Close()
        End Try

        Return retMsg
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDate() As String
        Dim con As New OracleConnection
        Dim l_OracleConnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            retMsg = "ERROR|Session Expired"
            Return retMsg
        End If
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Dim query As String = "SELECT ads_pkg.atc_appr_eff_date eff_date FROM DUAL "
            cmd = New OracleCommand(query, con)
            retMsg = retMsg + "|" + Format(cmd.ExecuteScalar(), "dd-MMM-yyyy")
        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retMsg
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
