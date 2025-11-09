'================================================================================================================================
' Purpose : To Reset the Password for Athelets.

'   Who                     When                What
'' --------                 -------             -------
''  Ragavi M                08-June-22          Initial
''
'================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic
Partial Class Support_AthletesResetPWD
    Inherits System.Web.UI.Page
    Dim rcbGroup As RadComboBox
    Dim rtbGrpName As RadTextBox
    Dim count As String
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        TryCast(ucGroupForGridgrp.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        rcbGroup = TryCast(ucGroupForGridgrp.FindControl("rcbGroup"), RadComboBox)
        rtbGrpName = TryCast(sender.FindControl("rtbGroupName"), RadTextBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function AthResetPwd(ByVal grpID As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("PORTAL_PKG.ATH_RESET_PWD", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = grpID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value.ToString().Contains("|") Then
                result = ErrMsg.Value.ToString().Trim()
            Else
                result = "ERROR|" + ErrMsg.Value.ToString().Trim()
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
End Class
