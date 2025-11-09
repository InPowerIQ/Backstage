'================================================================================================================================
' Purpose : To Generate FindHaltNotes.

'   Who             When           What
'' --------        -------        -------
''Manimaran        07-Dec-15      Validate Parameters NameRoutine Implemented 
'' prem            12-May_16      Added Welcome JavaScript added maxlenth Radtextbox
'' Divya Priya      12-Sep-16        To Add Style Sheet
'' ================================================================================================================================
Imports System.Data.OracleClient
Imports System.Data
Partial Class Support_FindHaltNotes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        sdsFindHaltNotes.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbGetNotes.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        rtbCheckNo.Focus()
    End Sub

    Protected Sub rbGetNotes_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetNotes.Click
        If rtbCheckNo.Text <> "" Then
            rgCopyRates.Rebind()
        End If
    End Sub
End Class
