'========================================================================
''  Who         When                                 What
''  --------    -------                     ----------------------------------------------------
''
'' Dhamu    16-Oct-2015         Clear connection pool in page unload
'' Anandhi  12-Nov-2015         Added New icon in Help Window
'' Anandhi  19-Nov-2015         Added New icon in Help window(PM,PreAuth,Claim realted icon)
'' Jeyashree    09-Mar-2016     Added New icon in Help window(AR - Receipt, PreAuth info, Allocation)
''
'' Palani R     09-Aug-2016     Remove the session ("PageID") when logout the screen.
''
'' Karthik      24-Nov-2016     Added style for background color to grey.
''
'' Ramsekar.K   01-Mar-2017     Added New icon in Help Window(Reconciliation - Bill Reconciliation Query - View Bill Details Icon) 
''
'' Dhamu            08-Mar-2017     Commented OracleConnection.ClearAllPools()
''
'' M.Ushanandhini   05-April-2017   Added Hot Key,F4Key Icons in Help Window
''
'' Santhi           17-Apr-2017     Added Next Record and Previous Record icon.
''
'' Malathy          19-Apr-2017     Uncommented Clear connection pool in page unload
''
'' Malathy          20-APr-2017     Change Password query changed
''
'' M.Ushanandhini   27-July-2017    Added Page Down,Page Up Icon in Help Window
''
'' D.Nishanthi      26-Mar-2018     Restricted special characters (@, ') since they are used in connection string to run RDF report (report server).
''
'' Meenakshi        25-Jan-2018     Added Sport Icon in Help Window
''
'' Poorna K         26-Mar-2020     Added password restriction information and added icon to show and hide password.
''
'' Poorna K         20-Apr-2020     To show password restriction information based on server host.
''
'' Poorna K         24-Apr-2020     Included spongebob0cld condition also to restrict password information based on server host.
''
'' Santhi           18-Aug-2020     Changed the sso login url from http to https.
''
'' Santhi           25-Aug-2020     Reverted sso login url changes. (https to http)
''
'' Saranya          16-Dec-2020     Changed the sso login url from http to https.
''
'' Nivetha P        01-July-2022    To hide password prompt while input element is clicked.
''
'' Nivetha P        06-July-2022    Fixed rcbUserName drop down opening and autofill issue.
''
'' Ruba P           31-Oct-2022     To restrict special characters in password.
''==============================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Site
    Inherits System.Web.UI.MasterPage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim da As New OracleDataAdapter
    Dim ds As New DataSet
    Dim l_ConnStr As New ConnString
    Dim serverHostName As String = ""
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        rwChangePassword.VisibleOnPageLoad = False
        tdShowEyeNp.Style.Add("display", "none")
        tdShowEyeCnp.Style.Add("display", "none")
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        lblErrMsg.Text = ""
        If Session("UserName") Is Nothing Or Session("login_pwd") Is Nothing Or Session("login_db") Is Nothing Then
            Response.Redirect("~/WelcomeScreen.aspx")
            Session.Remove("PageID")
        End If

        If Page.IsPostBack = False Then
            rcbUserName.Items.Insert(0, New RadComboBoxItem("User ID : " & Session("username"), "UserName"))
            rcbUserName.SelectedValue = 0
            lblHeader.Text = "ECS Backstage -  <i> " & Session("login_db") & "</i>"
            serverHostName = GetServerHostName()
            If serverHostName = "ecspprod2" Then
                trPwdInfo.Visible = True
                rwChangePassword.Height = "370"
            Else
                trPwdInfo.Visible = False
                rwChangePassword.Height = "220"
            End If
        End If

        RadScriptManager.GetCurrent(Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Public Function GetServerHostName() As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = ""
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim query As String = "SELECT LOWER(SYS_CONTEXT('USERENV', 'SERVER_HOST')) FROM DUAL"
            con.Open()
            cmd = New OracleCommand(query, con)
            result = cmd.ExecuteScalar().ToString()
        Catch ex As Exception
            result = ex.Message.ToString().Replace("""", "'")
        End Try
        Return result
    End Function

    Protected Sub rcbUserName_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbUserName.SelectedIndexChanged
        If rcbUserName.SelectedValue = "ChangePassword" Then
            lblUsrName.Text = Session("username").ToString.ToUpper
            rwChangePassword.VisibleOnPageLoad = True
            rwChangePassword.Visible = True
            rtbNewPassword.Focus()
        ElseIf rcbUserName.SelectedValue = "Logout" Then
            Session.Remove("UserName")
            Session.Remove("login_pwd")
            Session.Remove("login_db")
            Session.Remove("PageID")
            'OracleConnection.ClearAllPools()
            Response.Redirect("~/WelcomeScreen.aspx")
        End If
    End Sub

    Protected Sub rbChangePassword_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbChangePassword.Click
        Try
            con.Open()
            Dim userName As String = ""
            Dim selUserName As String = Session("UserName")
            cmd = New OracleCommand("ALTER USER " & selUserName &
                                     "  IDENTIFIED BY """ & rtbConfirmPassword.Text & """ REPLACE """ & Session("login_pwd") & """", con)
            cmd.ExecuteNonQuery()
            cmd.Dispose()
            con.Close()
        Catch ex As Exception
            lblErrMsg.Text = ex.Message.ToString().Replace("""", "'")
            serverHostName = GetServerHostName()
            If serverHostName = "ecspprod2" Then
                rwChangePassword.Height = "385"
            Else
                rwChangePassword.Height = "220"
            End If
            Exit Sub
        Finally
            cmd.Dispose()
            con.Close()
            OracleConnection.ClearAllPools()
            rwChangePassword.VisibleOnPageLoad = True
            rwChangePassword.Visible = True
        End Try
        tableResetPassword.Visible = False
        tblRedirect.Visible = True
        lblSussMsg.Text = "Your Password has been changed now. Please login back again with your new password!"
        lnkLogin.Visible = True
    End Sub

    Protected Sub rbClose_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbClose.Click
        rwChangePassword.VisibleOnPageLoad = False
        rwChangePassword.Visible = False
        If rcbUserName.FindItemByValue("UserName") Is Nothing Then
            rcbUserName.Items.Insert(0, New RadComboBoxItem("User ID : " & Session("username").ToString.ToUpper, "UserName"))
        End If
        rcbUserName.SelectedValue = 0
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub lnkLogin_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles lnkLogin.Click
        Session("PageID") = Nothing
        Response.Redirect("~/WelcomeScreen.aspx")
    End Sub
End Class

