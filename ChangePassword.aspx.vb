'=====================================================================================
'' Purpose : Change Password Screen

''   Who                    When                What  
'' ----------            -----------           -------
''  Kumar,              22-Aug-2014           Initial
''  Balkis
''
'=====================================================================================

Imports System.Data
Imports System.Data.OracleClient
Imports System.Data.EntityClient
Imports Telerik.Web.UI

Partial Class ChangePassword
    Inherits System.Web.UI.Page
    Dim l_conn_string As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            Response.Redirect("WelcomeScreen.aspx")
        End If
        lblErrMsg.Text = ""
    End Sub

    Protected Sub rbChangePassword_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbChangePassword.Click
        Try
            con.ConnectionString = l_conn_string.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand("ALTER USER " & Session("UserName") & " IDENTIFIED BY " & rtbConfirmPassword.Text, con)
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            cmd.Dispose()
            con.Close()
            lblErrMsg.Text = "Problem in changing password. Please contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If lblErrMsg.Text = "" Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type='text/javascript'>RedirectWelcomeScreen();</script>", False)
        End If

    End Sub

End Class
