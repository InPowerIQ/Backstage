'========================================================================
''  Who         When                                 What
''  --------    -------                     ----------------------------------------------------
''
'' Dhamu    16-Oct-2015         Clear connection pool in page unload
''
'' Dhamu    12-Jan-2016         Fixed to prevent Save password option for all browsers
''
'' Prasanna 13-Jan-2016         Clear the password text box while throwing error.
''
'' Dhamu,   02-Feb-2016         IE Password issue fixed.
'' Prasanna
''
'' Palani R 10-Aug-2016         Prevent same url using same browser
''
'' Dhamu    30-Jan-2019        Added textmode=password in else condition to hide password in server IE version
''
'' Malathy  06-Jun-2019         Made alignment Changes
''
'' Malathy  10-Jul-2019         Changed Title based on Backstage Dev, Demo, Production
''
''Nandhini A  12-Jul-2019       Changed title from Backstage Dev into Backstage Development
''
'' Poorna K 30-Jul-2019         To restrict save password popup in browser.
''
'' Poorna K 26-Mar-2020         Added icon to show and hide password.
''
''Naveen Kumar S   05-Jan-2021  Added a new grid(rgSysAvailTime) for Maintenance Message.
''====================================================================================================================
Imports System.Data.OracleClient
Imports System.Data

Partial Class WelcomeScreen
    Inherits System.Web.UI.Page
    Dim cmd, cmdInjuryDetails, cmdBkgd, Eventcmd As New OracleCommand
    Dim con As New OracleConnection
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        lblFailureText.Text = ""

        rtbUserName.Focus()
        rtbDatabase.Text = ConfigurationManager.AppSettings("PortalDataBase")
        If rtbDatabase.Text = "ECSDEV" Then
            lblBackStage.Text = "ECS Backstage Development"
            Page.Title = "Backstage - Development"
        ElseIf rtbDatabase.Text = "ECSDEMO" Then
            lblBackStage.Text = "ECS Backstage Demo"
            Page.Title = "Backstage - Demo"
        Else
            lblBackStage.Text = "ECS Backstage Production"
            Page.Title = "Backstage - Production"
        End If

        '' Commented by Poorna K on 07-30-2019
        ''Dhamu Added for prevent save password on 12-Jan-2016
        'Dim currBrowser As String = Request.Browser.Browser
        'Dim currBrowserVersion As String = Request.Browser.Version

        'If currBrowser = "IE" And (currBrowserVersion = "8.0" Or currBrowserVersion = "7.0" Or currBrowserVersion = "6.0" Or currBrowserVersion = "5.0") Then
        '    rtbPassword.TextMode = Telerik.Web.UI.InputMode.Password
        'ElseIf currBrowser = "IE" And currBrowserVersion = "9.0" Then
        '    rtbPassword.Attributes.Add("onfocus", "this.type='password';")
        '    rtbPassword.Attributes.Add("onblur", "this.type='password';")
        '    rtbPassword.TextMode = Telerik.Web.UI.InputMode.Password
        'Else
        '    rtbPassword.TextMode = Telerik.Web.UI.InputMode.Password
        '    rtbPassword.Attributes.Add("onfocus", "this.type='password';")
        '    rtbPassword.Attributes.Add("onblur", "this.type='password';")
        'End If

        If Not IsPostBack Then
            If Session("PageID") Is Nothing Then
                Dim myGuid As String = Guid.NewGuid().ToString()
                Session("PageID") = myGuid.ToString()
            Else
                Response.Redirect("~/LogOut.aspx")
            End If
            rgSysAvailTime.DataBind()
            If rgSysAvailTime.Items.Count > 0 Then
                tblSysAvailTime.Visible = True
            Else
                tblSysAvailTime.Visible = False
            End If
        End If
        rtbPassword.TextMode = TextBoxMode.Password
        tdShowHidePwd.Style.Add("display", "none")
    End Sub

    Protected Sub rbLogin_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbLogin.Click
        Dim RetVal As Boolean

        Try
            con.ConnectionString = l_ConnStr.GetConnString(rtbUserName.Text.Trim, rtbPassword.Text.Trim, rtbDatabase.Text.Trim, "")
            con.Open()
            Dim Query As String = "SELECT ecs_pkg.get_blob_dir('PORTAL') FROM DUAL"
            cmd = New OracleCommand(Query, con)
            If Session("blob_dir") Is Nothing Then
                Session("blob_dir") = cmd.ExecuteScalar
            End If
        Catch ex As Exception
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        RetVal = CheckLoginCredentials()
        If (RetVal = True) Then
            Session("UserName") = rtbUserName.Text.Trim.ToUpper
            Session("login_pwd") = rtbPassword.Text.Trim
            Session("login_db") = rtbDatabase.Text.Trim.ToUpper
            Response.Redirect("~/BackStageMDI.aspx")
        Else
            rtbPassword.Text = ""   ''Added by Prasanna on 13-Jan-2016

            lblFailureText.Text = "Invalid Login. Please try again."
        End If

    End Sub

    Protected Function CheckLoginCredentials() As Boolean
        Dim logStatus As Boolean = False
        Try
            con.ConnectionString = l_ConnStr.GetConnString(rtbUserName.Text.Trim, rtbPassword.Text.Trim, rtbDatabase.Text.Trim, "")
            con.Open()
            Dim myComm As New OracleCommand("SELECT org_usr_id FROM organization_users WHERE username = '" & rtbUserName.Text.Trim.ToUpper & "'", con)
            Session("org_usr_id") = myComm.ExecuteScalar
            If Not Session("org_usr_id") Is Nothing Then
                If Session("org_usr_id").ToString <> "" Then
                    logStatus = True
                Else
                    logStatus = False
                End If
            Else
                logStatus = False
            End If
            myComm.Dispose()
            con.Close()
        Catch ex As Exception
            logStatus = False
            rtbPassword.Text = ""   ''Added by Prasanna on 13-Jan-2016

            lblFailureText.Text = "Invalid Login. Please try again."
            con.Close()
            Return False
        Finally
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
        End Try
        Return logStatus
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
