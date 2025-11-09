'------------------------------------------------------------
' Purpose : Portal User
''-----------------------------------------------------------
''-----------------------------------------------------------
'   Who             When            What
''---------     -------------   -----------------------------
''  Yogesh               14-Jul-2015           Initial
''
'' P.Revathy             08-24-2015         Changes Made For Connection

'' Yogesh                25-Aug-2015        Modified the changes made for connection string.
''
'' Malathy               07-Oct-2015        Changed AdminModel to AdminPortalModel
''
'' Bala                  02-Nov-2015        Done changes for case sensitivity in entity grid filter, commanditemtemplate alignment.

'' Yogesh                23-Dec-2015        Fix the ajax issue while clicking the PerformInsert button and also while adding any records clear the filter.   

'' Yogesh                09-Feb-2016        Fix the slowness by increase the performance by giving filter criteria and also modify the query in GetParties function.

'' Yogesh                19-Apr-2016        Implemented the mass insert on locations per portal user.
''
'' Ramsekar.K            01-Jul-2016        Revisit Page.
''
'' Dhamu                25-Aug-2016     Added option for TFA no of attempts
''
'' Poorna K             22-Nov-2016     Client Conversion
''
'' Poorna K             06-Feb-2017     Implemented multiple insert for Roles grid and tab option to add new record in Locations tab - Users grid
''
'' Poorna K             02-17-2017      Removed Spaces while saving username in portal user grid.
''
'' Saranya R            03-02-2017      Added else condition in rcbSSN_OnClientItemsRequested to restrict press tab twice in order for it to populate the firstname and last name 
''
'' Freeda.S.N           18-May-2017     Added the property Selecting-UseClientSelectColumnOnly for RadWindow rwRolesInsert and fix the string to decimal character while saving select all in EditRole 
''
'' Freeda.S.N           22-May-2017     Added the property Selecting-UseClientSelectColumnOnly for RadWindow rwPortalUserLocations
''
'' Kavitha.M.H          20-Aug-2018     Alignment Changes in rwPortalUserLocations
''
'' Jeevithamary.T       13-Dec-2018     Changed RadTextBox(rtbGroupNum) into RadComboBox(rcbGroup) And Added GetGroup Function.
''
'' Jeevithamary.T       21-Dec-2018     Restrict group dropdown opening if grid has any changes.
''
''Jeevithamary .T       27-Dec-2018     To fix the substring Problem. 
''
'' Bala N               26-Jul-2019     To fix rad numeric text box showing decimal point for count.
'' , Sathish kumar S R                  Changed column header 'No of Attempts' to 'PW Attempts and 'No of TFA Attempts' to 'TFA Attempts.
''
''Sabintaj J            09-Dec-2019   Added rgTFAContacts For TFA to show contact information.
''
''Sabintaj J            20-Dec-2019   To fix the alignment issue in TFAContacts grid and added tabindex for rwTFAContactsInsert
''
'' Divya S.R            31-Mar-2020     Change the datatype of OracleParameter from 'Varchar' into 'Char' for OracleMigration.
''
'' Deepika G            21-Apr-2020     To populate the corresponding date while editing TFA Contact (rgTFAContacts_OnCommand).
''
'' Ramsekar K           26-Aug-2020     While save location, pass the selected records from all pages. 
''
'' Uma Maheswari K      19-Feb-2021     Added rbAssignSports button for COVID_USER Role.
''
'' Pavithra D           24-Feb-2021     Added order by in GetSSN()
''
'' Remalin/Eileen S     01-Sep-2021     Changes made in EditPortalUser
''
'' Roselin Monica J     13-Nov-2023     To add Group Admin User Roles Grid.
''
'' Prema Latha S        08-Mar-2024     Changes made in GetPortalUSers Query
''
'' Prema Latha S        01-Apr-2024     Added Portal User Applications , group admin user roles grid 
'' , Mahalakshmi C                      Added Group Admin User Grid
'' , Sibiyarasu S                       Change TFA Contact Info Grid
''
'' Mahalakshmi C        03-Apr-2024     Added Show All flag in Group Admin User and Tfa Contact Info Grid
'' , Sibiyarasu S 
''
'' Prema Latha S        04-Apr-2024     Added functionality for adding group admin user deparment and group admin user.
'' , Mahalakshmi C   
''
'' Santhosh S           09-Apr-2024     Set sysdate as default value for rdtpEffectiveDate. 
''
'' Mahalakshmi C        09-Apr-2024     Highlight the last inserted row for TFA Contact Info, Group Admin User, Group Admin User Role, Group Admin User Departments Grid
'' , Sibiyarasu S 
'' , Prema Latha S 
''
'' Mahalakshmi C       10-Apr-2024     Added StudentID column in portal user grid.
''
'' Mahalakshmi C       12-Apr-2024     Added hiddenfield for Highlight the last inserted row in Group admin user.
''
'' Deepika M           12-Apr-2024     Added New Tab Portal User Queue. 
''
'' Mahalakshmi C       29-Apr-2024     Added RadTreeView in Group Admin User Grid.
'' 
'' Padmanaban R        09-Aug-2024     Made admin user type caption changes.
''
'' Padmanaban R        10-Sep-2024     To fix the error in admin user roles and portal user roles save.
''
'' Mahalakshmi C       21-Nov-2024     To enable and diable  SSNDisplayFlag based on group admin users.
''========================================================================================================================================================================

Imports System.Data
Imports System.Web.UI
Imports Telerik.Web.UI
Imports System.IO
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data.OracleClient
Imports System.Globalization

Partial Class Admin_PortalUser
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''If session is Timeout, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        rbPortUserCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        If Not Page.IsPostBack Then
            hfSelPortUserID.Value = "0"
            hfRepLocationID.Value = "0"
            rdtpEffectiveDate.SelectedDate = DateTime.Now
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortalUSers(ByVal PortUserPKID As String, ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PortalUser)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPortalUser As New OracleDataAdapter
        Dim dsPortalUser As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim PortalUserList As New System.Collections.Generic.List(Of PortalUser)
        Dim l_PortalUser As New PortalUser
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim wherCond As String = ""

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PortalUser = New PortalUser
            l_PortalUser.ErrMsg = "Session Expired"
            PortalUserList.Add(l_PortalUser)
            Return PortalUserList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY username" & ""
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        If PortUserPKID = "" Then
            wherCond = l_filterExpression.ToUpper
        Else
            wherCond = " AND port_user_id IN ( " & PortUserPKID & " ) "
        End If

        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() PortalUserCnt" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                " SELECT " &
                                                "              pu.active_flag " &
                                                "              , pu.username " &
                                                "              , pu.password                        pwd " &
                                                "              , pu.password_type " &
                                                "              , pu.reset_pwd_on_login " &
                                                "              , pu.no_of_attempts " &
                                                "              , pu.internal_user " &
                                                "              , pu.port_user_id " &
                                                "              , pu.tfa_grid_no_of_attempts " &
                                                "              , pty.fid_ssn " &
                                                "              , pty.pty_id " &
                                                "              , (SELECT s.student_id FROM students s where s.pty_id = pu.pty_id )     student_id    " &
                                                "              , pty.name                           UserLastName" &
                                                "              , pty.first_name " &
                                                " FROM " &
                                                "              portal_users             pu " &
                                                "              LEFT JOIN parties        pty   ON ( pu.pty_id = pty.pty_id ) " &
                                                " WHERE " &
                                                               "( " &
                                                                   " EXISTS " &
                                                                         "( " &
                                                                            " SELECT " &
                                                                                    " 1 " &
                                                                            " FROM " &
                                                                                    " portal_user_roles pur, portal_roles pr " &
                                                                            " WHERE " &
                                                                                    " pur.port_user_id = pu.port_user_id " &
                                                                                    " And pr.port_role_id = pur.port_role_id " &
                                                                        " ) " &
                                                                    " OR " &
                                                                    " ( " &
                                                                    " SELECT " &
                                                                            " COUNT(pur.port_user_id) " &
                                                                    " FROM " &
                                                                            " portal_user_roles     pur " &
                                                                    " WHERE " &
                                                                            " pur.port_user_id = pu.port_user_id " &
                                                                    " ) = 0 " &
                                                                " ) " &
                                                " ORDER BY   username " &
                                        " ) q WHERE  1 = 1 " & wherCond &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daPortalUser.SelectCommand = cmd
            daPortalUser.Fill(dsPortalUser)

            For Each drPortalUser As DataRow In dsPortalUser.Tables(0).Rows
                l_PortalUser = New PortalUser
                l_PortalUser.active_flag = drPortalUser("active_flag").ToString
                l_PortalUser.username = drPortalUser("username").ToString
                l_PortalUser.pwd = drPortalUser("pwd").ToString
                l_PortalUser.password_type = drPortalUser("password_type").ToString
                l_PortalUser.reset_pwd_on_login = drPortalUser("reset_pwd_on_login").ToString
                l_PortalUser.no_of_attempts = drPortalUser("no_of_attempts").ToString
                l_PortalUser.internal_user = drPortalUser("internal_user").ToString
                l_PortalUser.port_user_id = drPortalUser("port_user_id").ToString
                l_PortalUser.tfa_grid_no_of_attempts = drPortalUser("tfa_grid_no_of_attempts").ToString
                l_PortalUser.fid_ssn = drPortalUser("fid_ssn").ToString
                l_PortalUser.pty_id = drPortalUser("pty_id").ToString
                l_PortalUser.student_id = drPortalUser("student_id").ToString
                l_PortalUser.UserLastName = drPortalUser("UserLastName").ToString
                l_PortalUser.first_name = drPortalUser("first_name").ToString
                l_PortalUser.RowCount = drPortalUser("PortalUserCnt").ToString
                l_PortalUser.ErrMsg = "SUCCESS"
                PortalUserList.Add(l_PortalUser)
            Next

        Catch ex As Exception
            l_PortalUser = New PortalUser
            l_PortalUser.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PortalUserList.Add(l_PortalUser)
        Finally
            dsPortalUser.Clear()
            daPortalUser.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PortalUserList
    End Function


    <WebMethod(EnableSession:=True)>
    Public Shared Function EditPortalUser(ByVal PortalUserID As String, ByVal active As String, ByVal username As String, ByVal pwd As String,
                                          ByVal PartyID As String, ByVal pwdtype As String, ByVal resetlogin As String, ByVal attempts As String,
                                          ByVal TFAAttempts As String, ByVal internaluser As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_PortUserID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If
        Try
            Dim query = "DECLARE" &
                            " l_exists_usr_type  VARCHAR2(20) := NULL ;" &
                        " BEGIN " &
                               " IF :P_MODE IN ('INSERT', 'UPDATE') THEN " &
                                     " BEGIN " &
                                            " SELECT NVL2(pty_id, 'EMPLOYEE/STUDENT', 'ADMIN') INTO l_exists_usr_type FROM portal_users " &
                                                " WHERE TRIM(username) = UPPER(TRIM(:P_USERNAME)) " &
                                                " AND (:P_MODE <> 'UPDATE' OR (:P_MODE = 'UPDATE' AND port_user_id <> :P_PORT_USER_ID)) ; " &
                                     " EXCEPTION " &
                                        " WHEN NO_DATA_FOUND THEN " &
                                            " l_exists_usr_type := NULL ; " &
                                     " END;" &
                                     " IF l_exists_usr_type IS NOT NULL THEN " &
                                        " :P_MESSAGE := ' Username ' || UPPER(:P_USERNAME) || ' is already assigned to ' || l_exists_usr_type ; " &
                                        " RETURN ; " &
                                     " END IF ; " &
                                " END IF ; " &
                                " IF :P_MODE = 'INSERT' THEN " &
                                    " INSERT INTO portal_users " &
                                         " ( " &
                                              " username " &
                                              " , password " &
                                              " , password_type " &
                                              " , active_flag " &
                                              " , no_of_attempts " &
                                              " , reset_pwd_on_login " &
                                              " , pty_id " &
                                              " , internal_user " &
                                              " , tfa_grid_no_of_attempts " &
                                         " ) " &
                                     " VALUES ( " &
                                              " :P_USERNAME " &
                                              " , :P_PASSWORD " &
                                              " , :P_PASSWORD_TYPE " &
                                              " , :P_ACTIVE_FLAG " &
                                              " , :P_NO_OF_ATTEMPTS " &
                                              " , :P_RESET_PWD_ON_LOGIN " &
                                              " , :P_PTY_ID " &
                                              " , :P_INTERNAL_USER " &
                                              " , :P_TFA_GRID_NO_OF_ATTEMPTS " &
                                          " ) " &
                                    " RETURNING port_user_id INTO :P_PORT_USER_ID ; " &
                               " ELSIF :P_MODE = 'UPDATE' THEN " &
                                    " UPDATE " &
                                            " portal_users " &
                                    " SET " &
                                             " username 		            = :P_USERNAME " &
                                             " , password 		            = :P_PASSWORD " &
                                             " , password_type 		        = :P_PASSWORD_TYPE " &
                                             " , active_flag 		        = :P_ACTIVE_FLAG " &
                                             " , no_of_attempts 		    = :P_NO_OF_ATTEMPTS " &
                                             " , tfa_grid_no_of_attempts    = :P_TFA_GRID_NO_OF_ATTEMPTS " &
                                             " , reset_pwd_on_login 	    = :P_RESET_PWD_ON_LOGIN " &
                                             " , pty_id			            = :P_PTY_ID " &
                                             " , internal_user 		        = :P_INTERNAL_USER " &
                                    " WHERE " &
                                        " port_user_id = :P_PORT_USER_ID ; " &
                               " ELSIF :P_MODE = 'DELETE' THEN " &
                                    " DELETE FROM portal_users WHERE port_user_id = :P_PORT_USER_ID ; " &
                               " END IF ; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                              " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'Error in Saving Portal Users  - ' || SQLERRM ; " &
                                    " ROLLBACK ; " &
                              " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_PortUserID = New OracleParameter("P_PORT_USER_ID", OracleType.Number, 10)
            l_PortUserID.Direction = ParameterDirection.InputOutput
            If PortalUserID = "" Then
                l_PortUserID.Value = DBNull.Value
            Else
                l_PortUserID.Value = PortalUserID
            End If
            cmd.Parameters.Add(l_PortUserID)
            cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = active
            cmd.Parameters.Add("P_USERNAME", OracleType.VarChar, 40).Value = username
            cmd.Parameters.Add("P_PASSWORD", OracleType.VarChar, 40).Value = pwd
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(PartyID <> "", PartyID, DBNull.Value)
            cmd.Parameters.Add("P_PASSWORD_TYPE", OracleType.VarChar, 10).Value = pwdtype
            cmd.Parameters.Add("P_RESET_PWD_ON_LOGIN", OracleType.VarChar, 1).Value = resetlogin
            cmd.Parameters.Add("P_NO_OF_ATTEMPTS", OracleType.Number, 3).Value = IIf(attempts <> "", attempts, DBNull.Value)
            cmd.Parameters.Add("P_TFA_GRID_NO_OF_ATTEMPTS", OracleType.Number, 3).Value = IIf(TFAAttempts <> "", TFAAttempts, DBNull.Value)
            cmd.Parameters.Add("P_INTERNAL_USER", OracleType.VarChar, 1).Value = internaluser
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_PortUserID.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function EncryptPwd(ByVal Pwd As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim EncryptedPwd As String

        If HttpContext.Current.Session("username") Is Nothing Then
            EncryptedPwd = "Session Expired"
            EncryptedPwd = "ERROR|" + EncryptedPwd
            Return EncryptedPwd
        End If

        Try
            con.Open()
            Dim cmdtxt As String = " SELECT " &
                                        " portal_pkg.encrypt_pwd('" & Pwd & "')" &
                                    " FROM " &
                                          " DUAL"

            cmd = con.CreateCommand
            cmd.CommandText = cmdtxt
            EncryptedPwd = "SUCCESS|" + cmd.ExecuteScalar.ToString

        Catch ex As Exception
            EncryptedPwd = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return EncryptedPwd
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortalUserLocations(ByVal PortalUserID As String, ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of RepLoc)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim RepLocList As New System.Collections.Generic.List(Of RepLoc)
        Dim l_RepLoc As New RepLoc
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_RepLoc = New RepLoc
            l_RepLoc.ErrMsg = "Session Expired"
            RepLocList.Add(l_RepLoc)
            Return RepLocList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY GrpNum" & ""
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() PortLocCnt" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                "SELECT " &
                                                            " pul.port_user_loc_id " &
                                                            " ,  pul.port_user_id " &
                                                            " ,  g.grp_num	        GrpNum " &
                                                            " ,  g.name	            " &
                                                            " ,  rl.rep_loc_code	locCode " &
                                                            " ,  rl.description	    locDesc " &
                                                " FROM " &
                                                            " portal_user_locations	    pul " &
                                                            " JOIN reporting_locations	    rl	ON (rl.rep_loc_id = pul.rep_loc_id) " &
                                                            " JOIN groups		            g	ON (g.grp_id = rl.grp_id) " &
                                                " WHERE " &
                                                            " port_user_id = " & PortalUserID &
                                                " ORDER BY " &
                                                            " g.grp_num " &
                                                            " , rl.rep_loc_code " &
                                                " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            daRepLoc.SelectCommand = cmd
            daRepLoc.Fill(dsRepLoc)

            For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                l_RepLoc = New RepLoc
                l_RepLoc.port_user_id = drRepLoc("port_user_id").ToString
                l_RepLoc.port_user_loc_id = drRepLoc("port_user_loc_id").ToString
                l_RepLoc.GrpNum = drRepLoc("GrpNum").ToString
                l_RepLoc.name = drRepLoc("name").ToString
                l_RepLoc.locCode = drRepLoc("locCode").ToString
                l_RepLoc.locDesc = drRepLoc("locDesc").ToString
                l_RepLoc.RowCount = drRepLoc("PortLocCnt").ToString
                l_RepLoc.ErrMsg = "SUCCESS"
                RepLocList.Add(l_RepLoc)
            Next

        Catch ex As Exception
            l_RepLoc = New RepLoc
            l_RepLoc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepLocList.Add(l_RepLoc)
        Finally
            dsRepLoc.Clear()
            daRepLoc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return RepLocList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPrtPortalUserLocation(ByVal pageIndex As String, ByVal filterExpression As String, ByVal port_user_id As String) As System.Collections.Generic.IList(Of PortalUserLocation)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdPortalLoc As New OracleCommand
        Dim daPortalLoc As New OracleDataAdapter
        Dim dsPortalLoc As New DataSet()
        Dim portaluserloc As New System.Collections.Generic.List(Of PortalUserLocation)
        Dim l_portalUserLoc As New PortalUserLocation
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_portalUserLoc = New PortalUserLocation
            l_portalUserLoc.ErrMsg = "Session Expired"
            portaluserloc.Add(l_portalUserLoc)
            Return portaluserloc
        End If

        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        query = " SELECT " &
                    " * " &
                " FROM " &
                    " (  " &
                        " SELECT  " &
                            " q.*  " &
                            " , ROWNUM	rnum  " &
                            " , MAX(ROWNUM)  OVER ( PARTITION BY 1 )	rows_count  " &
                        " FROM " &
                            " (  " &
                                " SELECT  " &
                                    " rl.rep_loc_id		replocid " &
                                    " , LPAD(' ', level - 1, ' ') || rl.rep_loc_code	locCode  " &
                                    " , LPAD(' ', level - 1, ' ') || rl.description	locDesc  " &
                                    " , g.grp_num		GrpNum  " &
                                    " , rl.billable_flag    BillableFlag " &
                                 " FROM  " &
                                    " reporting_locations rl " &
                                    " JOIN groups			g ON (g.grp_id = rl.grp_id) " &
                                " WHERE " &
                                    " 1 = 1 " &
                                    filterExpression.ToUpper() &
                                    " AND NOT EXISTS ( " &
                                        " SELECT " &
                                            " 1 " &
                                        " FROM " &
                                            " portal_user_locations pul " &
                                        " WHERE " &
                                            " pul.rep_loc_id = rl.rep_loc_id " &
                                            " AND pul.port_user_id = " & port_user_id &
                                    " ) " &
                                " CONNECT BY PRIOR " &
                                    " rl.rep_loc_id = rl.parent_rep_loc_id " &
                                " START WITH " &
                                    " rl.parent_rep_loc_id IS NULL " &
                                " ORDER BY g.grp_num ,rl.rep_loc_code " &
                            " ) q  " &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


        Try
            cmdPortalLoc = New OracleCommand(query, con)
            daPortalLoc.SelectCommand = cmdPortalLoc
            daPortalLoc.Fill(dsPortalLoc)
            For Each drPortalLoc As DataRow In dsPortalLoc.Tables(0).Rows
                l_portalUserLoc = New PortalUserLocation
                l_portalUserLoc.replocid = drPortalLoc("replocid").ToString
                l_portalUserLoc.locCode = drPortalLoc("locCode").ToString.Replace(" ", "&nbsp;&nbsp;&nbsp;")
                l_portalUserLoc.locDesc = drPortalLoc("locDesc").ToString.Replace(" ", "&nbsp;&nbsp;&nbsp;")
                l_portalUserLoc.GrpNum = drPortalLoc("GrpNum").ToString
                l_portalUserLoc.BillableFlag = (drPortalLoc("BillableFlag").ToString = "Y")
                l_portalUserLoc.RowCount = drPortalLoc("rows_count")
                l_portalUserLoc.ErrMsg = "SUCCESS"
                portaluserloc.Add(l_portalUserLoc)
            Next
        Catch ex As Exception
            l_portalUserLoc = New PortalUserLocation
            l_portalUserLoc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            portaluserloc.Add(l_portalUserLoc)
        Finally
            dsPortalLoc.Clear()
            daPortalLoc.Dispose()
            cmdPortalLoc.Dispose()
            con.Close()
        End Try

        Return portaluserloc
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetLocSave(ByVal portuserID As String, ByVal replocID As String, ByVal portuserlocID As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_msg As OracleParameter
        Dim query As String
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
        End If
        Dim l_ReportingLocID As String = ""
        If replocID = "" Then
            l_ReportingLocID = "0"
        Else
            l_ReportingLocID = replocID
        End If
        Try

            query = " BEGIN " &
                            " IF :P_MODE = 'INSERT' THEN " &
                                     " FOR rep_loc_rec IN ( " &
                               " SELECT " &
                                               " rl.rep_loc_id " &
                               " FROM " &
                                               " reporting_locations rl " &
                               " WHERE" &
                                               " rl.rep_loc_id IN (" & l_ReportingLocID & ") " &
                                            " ) " &
                            " LOOP " &
                               " /* Inserting into portal_user_locations */ " &
                                        " INSERT INTO " &
                                                   " portal_user_locations ( " &
                                                               " port_user_id " &
                                                               " , rep_loc_id " &
                                                      " ) " &
                                               " VALUES ( " &
                                                               " :P_PORT_USER_ID " &
                                                               " , rep_loc_rec.rep_loc_id " &
                                                      "  ) ; " &
                             " END LOOP ; " &
                             " ELSIF :P_MODE = 'DELETE' THEN " &
                                    " DELETE FROM portal_user_locations WHERE port_user_loc_id = :P_PORT_USER_LOC_ID ; " &
                             " END IF ; " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                   " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'PROBLEM IN ADDING LOCATIONS - ' || SQLERRM ; " &
                                            " ROLLBACK ; " &
                   " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_PORT_USER_LOC_ID", OracleType.Number, 10).Value = IIf(portuserlocID <> "", portuserlocID, DBNull.Value)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = portuserID
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()
            l_msg.Value = l_msg.Value.ToString().Trim()

            If l_msg.Value <> "SUCCESS" Then
                result = "ERROR|" + l_msg.Value.ToString
            Else
                result = "SUCCESS|"
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRoles(ByVal PortUserID As String, ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Roles)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daRole As New OracleDataAdapter
        Dim dsRole As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim RoleList As New System.Collections.Generic.List(Of Roles)
        Dim l_role As New Roles
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_role = New Roles
            l_role.ErrMsg = "Session Expired"
            RoleList.Add(l_role)
            Return RoleList
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = "ORDER BY role" & ""
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() PortRoleCnt" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                " SELECT " &
                                                            " pur.port_user_role_id " &
                                                            " , pur.port_user_id" &
                                                            " , pr.port_role_id" &
                                                            " ,  pr.port_role 	role " &
                                                " FROM " &
                                                            " portal_user_roles	pur " &
                                                            " JOIN portal_roles	pr  	ON (pr.port_role_id = pur.port_role_id) " &
                                                " WHERE " &
                                                            " port_user_id = " & PortUserID &
                                                " ORDER BY " &
                                                            " pr.port_role " &
                                   " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daRole.SelectCommand = cmd
            daRole.Fill(dsRole)

            For Each drRole As DataRow In dsRole.Tables(0).Rows
                l_role = New Roles
                l_role.port_user_id = drRole("port_user_id").ToString
                l_role.port_user_role_id = drRole("port_user_role_id").ToString
                l_role.port_role_id = drRole("port_role_id").ToString
                l_role.role = drRole("role").ToString
                l_role.RowCount = drRole("PortRoleCnt").ToString
                l_role.ErrMsg = "SUCCESS"
                RoleList.Add(l_role)
            Next

        Catch ex As Exception
            l_role = New Roles
            l_role.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RoleList.Add(l_role)
        Finally
            dsRole.Clear()
            daRole.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return RoleList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsertRoles(ByVal port_user_id As String, ByVal filterCond As String) As System.Collections.Generic.IList(Of RoleIns)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdRoleIns As New OracleCommand
        Dim daRoleIns As New OracleDataAdapter
        Dim dsRoleIns As New DataSet()
        Dim PortalRoles As New System.Collections.Generic.List(Of RoleIns)
        Dim l_PortalRoles As New RoleIns
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PortalRoles = New RoleIns
            l_PortalRoles.ErrMsg = "Session Expired"
            PortalRoles.Add(l_PortalRoles)
            Return PortalRoles
        End If

        If filterCond = "" Then
            filterCond = ""
        Else
            filterCond = " 1 = 1 " & filterCond.ToUpper() & " AND "
        End If

        query = " SELECT " &
                        " pr.port_role_id " &
                        " , pr.port_role " &
                        " , pr.description " &
                " FROM " &
                    " portal_roles pr" &
                " WHERE " &
                    filterCond &
                        " NOT EXISTS ( " &
                            " SELECT " &
                                " 1 " &
                            " FROM " &
                                " portal_user_roles pur " &
                            " WHERE " &
                                " pur.port_role_id = pr.port_role_id " &
                                " AND pur.port_user_id = " & port_user_id &
                            " ) " &
                " ORDER BY " &
                    " pr.port_role "
        Try
            cmdRoleIns = New OracleCommand(query, con)
            daRoleIns.SelectCommand = cmdRoleIns
            daRoleIns.Fill(dsRoleIns)
            For Each drRolesIns As DataRow In dsRoleIns.Tables(0).Rows
                l_PortalRoles = New RoleIns
                l_PortalRoles.port_role_id = drRolesIns("port_role_id").ToString
                l_PortalRoles.port_role = drRolesIns("port_role").ToString
                l_PortalRoles.description = drRolesIns("description").ToString
                l_PortalRoles.ErrMsg = "SUCCESS"
                PortalRoles.Add(l_PortalRoles)
            Next
        Catch ex As Exception
            l_PortalRoles = New RoleIns
            l_PortalRoles.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PortalRoles.Add(l_PortalRoles)
        Finally
            dsRoleIns.Clear()
            daRoleIns.Dispose()
            cmdRoleIns.Dispose()
            con.Close()
        End Try

        Return PortalRoles
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function EditRole(ByVal PortalUserID As String, ByVal UserRoleID As String, ByVal PortalRoleID As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_roleID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try

            Dim query = " BEGIN " &
                            " IF :P_MODE = 'INSERT' THEN " &
                                        " FOR port_role_rec IN ( " &
                                    " SELECT " &
                                        " pr.port_role_id " &
                                    " FROM " &
                                        " portal_roles pr " &
                                    " WHERE " &
                                        " pr.port_role_id IN ( " & PortalRoleID & "  ) " &
                                        " ) " &
                                    " LOOP " &
                                            " INSERT INTO " &
                                                    " portal_user_roles ( " &
                                                    " port_user_id " &
                                                    " , port_role_id " &
                                                    " ) " &
                                            " VALUES ( " &
                                                    " :P_PORT_USER_ID " &
                                                    " , port_role_rec.port_role_id " &
                                            " ) ; " &
                                    " END LOOP ; " &
                             " ELSIF :P_MODE = 'UPDATE' THEN " &
                                         " UPDATE " &
                                                 " portal_user_roles " &
                                         " SET " &
                                                 " port_role_id =  :P_PORT_ROLE_ID " &
                                         " WHERE " &
                                                 " port_user_role_id = :P_PORT_USER_ROLE_ID ; " &
                             " END IF ; " &
                             " :P_MESSAGE := 'SUCCESS' ; " &
                 " EXCEPTION " &
                             " WHEN OTHERS THEN " &
                                         " :P_MESSAGE := 'Error in saving portal user roles' || SQLERRM ; " &
                                         " ROLLBACK ; " &
                 " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_roleID = New OracleParameter("P_PORT_USER_ROLE_ID", OracleType.Number, 10)
            l_roleID.Direction = ParameterDirection.InputOutput
            If UserRoleID = "" Then
                l_roleID.Value = DBNull.Value
            Else
                l_roleID.Value = UserRoleID
            End If
            cmd.Parameters.Add(l_roleID)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = PortalUserID
            If mode = "UPDATE" Then
                cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(PortalRoleID <> "", PortalRoleID, DBNull.Value)
            Else
                cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_roleID.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function DeleteRole(ByVal portuserlocid As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            Dim query = " BEGIN " &
                                " DELETE FROM portal_user_roles WHERE port_user_role_id = :P_PORT_USER_ROLE_ID ; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                        " 	:P_MESSAGE := SQLERRM ; " &
                                        " ROLLBACK ; " &
                        " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PORT_USER_ROLE_ID", OracleType.Number, 10).Value = portuserlocid
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUsers(ByVal replocID As String, ByVal pageIndex As Int16, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Users)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daUser As New OracleDataAdapter
        Dim dsUser As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim UserList As New System.Collections.Generic.List(Of Users)
        Dim l_User As New Users
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_User = New Users
            l_User.ErrMsg = "Session Expired"
            UserList.Add(l_User)
            Return UserList
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = "ORDER BY username" & ""
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try

            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() usercnt" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                " SELECT " &
                                                        " pul.port_user_loc_id " &
                                                        " , pul.port_user_id " &
                                                        " , pul.rep_loc_id " &
                                                        " , pu.username " &
                                                        " , pu.active_flag  loc_active_flag" &
                                                " FROM " &
                                                        " portal_user_locations              pul " &
                                                        " JOIN portal_users                  pu   ON (pu.port_user_id = pul.port_user_id) " &
                                                " WHERE " &
                                                        " pul.rep_loc_id = " & replocID &
                                                " ORDER BY " &
                                                        " pu.username " &
                                   " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daUser.SelectCommand = cmd
            daUser.Fill(dsUser)

            For Each drUser As DataRow In dsUser.Tables(0).Rows
                l_User = New Users
                l_User.port_user_loc_id = drUser("port_user_loc_id").ToString
                l_User.port_user_id = drUser("port_user_id").ToString
                l_User.rep_loc_id = drUser("rep_loc_id").ToString
                l_User.username = drUser("username").ToString
                l_User.loc_active_flag = drUser("loc_active_flag").ToString
                l_User.RowCount = drUser("usercnt").ToString
                l_User.ErrMsg = "SUCCESS"
                UserList.Add(l_User)
            Next

        Catch ex As Exception
            l_User = New Users
            l_User.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UserList.Add(l_User)
        Finally
            dsUser.Clear()
            daUser.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return UserList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function UsersUpdate(ByVal PortUserxml As String, ByVal RepLocID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
        End If

        Try

            Dim query = " DECLARE " &
                        " 	l_err_point	NUMBER := 0 ; " &
                        " BEGIN " &
                          " FOR rec IN  " &
                          "	( " &
                                    "   SELECT " &
                                        "	TRIM (EXTRACTVALUE (VALUE (X), '/PortalUser/PortUsrLocID'))		port_user_loc_id " &
                                        "	, TRIM (EXTRACTVALUE (VALUE (X), '/PortalUser/PortUsrID'))		port_user_id " &
                                        "	, TRIM (EXTRACTVALUE (VALUE (X), '/PortalUser/Mode'))		    port_mode " &
                                    "	FROM " &
                                        "	TABLE (XMLSEQUENCE (XMLTYPE (:P_PORT_USER_XML).extract ('/PortalUsers/PortalUser'))) X " &
                                    "	) " &
                            "	LOOP " &
                                    "	l_err_point := 1 ; " &
                            " " &
                                    "	IF rec.port_mode = 'INSERT' THEN " &
                                        "	INSERT INTO " &
                                            "	portal_user_locations ( " &
                                                "	port_user_id " &
                                                "	, rep_loc_id " &
                                                "	) " &
                                            "	VALUES ( " &
                                                "	rec.port_user_id " &
                                                "	, :P_REP_LOC_ID " &
                                            "	) ; " &
                                        "	l_err_point := 2 ; " &
                            " " &
                                    "	ELSIF rec.port_mode = 'UPDATE' THEN " &
                                        "	UPDATE  " &
                                            "	portal_user_locations " &
                                        "	SET " &
                                            "	port_user_id = rec.port_user_id " &
                                        "	WHERE " &
                                            "	port_user_loc_id = rec.port_user_loc_id ; " &
                                        "	l_err_point := 3 ; " &
                             " " &
                                    "	ELSIF rec.port_mode = 'DELETE' THEN " &
                                        "	DELETE FROM portal_user_locations WHERE port_user_loc_id = rec.port_user_loc_id ; " &
                                        "	l_err_point := 4 ; " &
                             " " &
                                    "	END IF ; " &
                         "	END LOOP ; " &
                            "	:P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                             "	WHEN OTHERS THEN " &
                                "	:P_MESSAGE := 'ERROR - ' || l_err_point || ' - ' || SQLERRM ; " &
                                "	ROLLBACK ; " &
                        " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PORT_USER_XML", OracleType.Clob).Value = IIf(PortUserxml <> "", PortUserxml, DBNull.Value)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = RepLocID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSSN(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT  " &
                                " p.pty_id          pty_id" &
                                " , p.fid_ssn       fid_ssn" &
                                " , p.name          name  " &
                                " , p.first_name    first_name " &
                    " FROM  " &
                                 " parties p   " &
                    " WHERE  " &
                                 " EXISTS " &
                                                 " ( " &
                                                        " SELECT " &
                                                                   "  1  " &
                                                       "  FROM  " &
                                                                    " party_usages pu " &
                                                                    " , party_types pt  " &
                                                       "  WHERE  " &
                                                                   "  pu.pty_id = p.pty_id  " &
                                                                   " AND pt.pty_typ_id=pu.pty_typ_id  " &
                                                                   "  AND pt.pty_typ_code='INS' " &
                                                    "  ) " &
                                                            " AND " &
                                                    " (  " &
                                                                "  ( " &
                                   " EXISTS " &
                                   "  ( " &
                                    "             SELECT 1 FROM party_relationships WHERE principal_pty_id = p.pty_id " &
                                    " ) " &
                       "  OR " &
                                    " EXISTS " &
                                    " ( " &
                                     "            SELECT 1 FROM group_insured gi WHERE gi.pty_id = p.pty_id " &
                                   "  ) " &
                       "  OR " &
                                   "  NOT EXISTS " &
                                    " ( " &
                                     "            SELECT 1 FROM party_relationships WHERE  related_pty_id = p.pty_id " &
                                    " ) " &
                        " ) " &
            " ) " &
                           " AND ( p.fid_ssn LIKE '" & matchStr & "'" &
                           " OR p.name LIKE '" & matchStr & "'" &
                           " OR p.first_name LIKE '" & matchStr & "' ) " &
              " ORDER BY " &
                           " p.fid_ssn " &
                           " , p.name ASC" &
                           " , p.first_name ASC "

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRole(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                        " port_role_id " &
                        " ,port_role " &
                        " , description " &
                " FROM " &
                    " portal_roles " &
                " ORDER BY " &
                    " port_role "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            con.Open()
            daStud.Fill(dtStud)
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("port_role").ToString()
                itemData.Value = dtRow("port_role_id").ToString()
                itemData.Attributes("port_role") = dtRow("port_role").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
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
    Public Shared Function GetUsername(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = " SELECT " &
                            " pneuvw.port_user_id " &
                            " , pneuvw.username " &
               " FROM " &
                          " portal_non_emp_users_view pneuvw " &
              " WHERE " &
                          "  pneuvw.username LIKE '" & matchStr & "'" &
             " ORDER BY " &
                          " pneuvw.username "

            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daUsername As New OracleDataAdapter(cmd)
            Dim dtUsername As New DataTable()

            Try
                con.Open()
                daUsername.Fill(dtUsername)
                For Each dtRow As DataRow In dtUsername.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Value = dtRow("port_user_id").ToString()
                    itemData.Attributes("username") = dtRow("username").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtUsername.Dispose()
                daUsername.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Public Class PortalUser
        Private _active_flag As String
        Private _username As String
        Private _pwd As String
        Private _fid_ssn As String
        Private _pty_id As String
        Private _student_id As String
        Private _UserLastName As String
        Private _first_name As String
        Private _password_type As String
        Private _reset_pwd_on_login As String
        Private _no_of_attempts As String
        Private _tfa_grid_no_of_attempts As String
        Private _internal_user As String
        Private _port_user_id As String
        Private _errMsg As String
        Private _RowCount As String

        Public Property active_flag() As String
            Get
                Return Me._active_flag
            End Get
            Set(ByVal value As String)
                If Me._active_flag <> value Then
                    Me._active_flag = value
                End If
            End Set
        End Property

        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property

        Public Property pwd() As String
            Get
                Return Me._pwd
            End Get
            Set(ByVal value As String)
                If Me._pwd <> value Then
                    Me._pwd = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property student_id() As String
            Get
                Return Me._student_id
            End Get
            Set(ByVal value As String)
                If Me._student_id <> value Then
                    Me._student_id = value
                End If
            End Set
        End Property

        Public Property UserLastName() As String
            Get
                Return Me._UserLastName
            End Get
            Set(ByVal value As String)
                If Me._UserLastName <> value Then
                    Me._UserLastName = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property password_type() As String
            Get
                Return Me._password_type
            End Get
            Set(ByVal value As String)
                If Me._password_type <> value Then
                    Me._password_type = value
                End If
            End Set
        End Property

        Public Property reset_pwd_on_login() As String
            Get
                Return Me._reset_pwd_on_login
            End Get
            Set(ByVal value As String)
                If Me._reset_pwd_on_login <> value Then
                    Me._reset_pwd_on_login = value
                End If
            End Set
        End Property

        Public Property no_of_attempts() As String
            Get
                Return Me._no_of_attempts
            End Get
            Set(ByVal value As String)
                If Me._no_of_attempts <> value Then
                    Me._no_of_attempts = value
                End If
            End Set
        End Property

        Public Property tfa_grid_no_of_attempts() As String
            Get
                Return Me._tfa_grid_no_of_attempts
            End Get
            Set(ByVal value As String)
                If Me._tfa_grid_no_of_attempts <> value Then
                    Me._tfa_grid_no_of_attempts = value
                End If
            End Set
        End Property

        Public Property internal_user() As String
            Get
                Return Me._internal_user
            End Get
            Set(ByVal value As String)
                If Me._internal_user <> value Then
                    Me._internal_user = value
                End If
            End Set
        End Property

        Public Property port_user_id() As String
            Get
                Return Me._port_user_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_id <> value Then
                    Me._port_user_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    Public Class RepLoc
        Private _port_user_id As String
        Private _port_user_loc_id As String
        Private _GrpNum As String
        Private _locCode As String
        Private _locDesc As String
        Private _name As String
        Private _errMsg As String
        Private _RowCount As String

        Public Property port_user_id() As String
            Get
                Return Me._port_user_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_id <> value Then
                    Me._port_user_id = value
                End If
            End Set
        End Property

        Public Property port_user_loc_id() As String
            Get
                Return Me._port_user_loc_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_loc_id <> value Then
                    Me._port_user_loc_id = value
                End If
            End Set
        End Property

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property locCode() As String
            Get
                Return Me._locCode
            End Get
            Set(ByVal value As String)
                If Me._locCode <> value Then
                    Me._locCode = value
                End If
            End Set
        End Property

        Public Property locDesc() As String
            Get
                Return Me._locDesc
            End Get
            Set(ByVal value As String)
                If Me._locDesc <> value Then
                    Me._locDesc = value
                End If
            End Set
        End Property

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    Public Class Roles
        Private _port_user_id As String
        Private _port_user_role_id As String
        Private _port_role_id As String
        Private _role As String
        Private _errMsg As String
        Private _RowCount As String

        Public Property port_user_id() As String
            Get
                Return Me._port_user_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_id <> value Then
                    Me._port_user_id = value
                End If
            End Set
        End Property

        Public Property port_user_role_id() As String
            Get
                Return Me._port_user_role_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_role_id <> value Then
                    Me._port_user_role_id = value
                End If
            End Set
        End Property

        Public Property port_role_id() As String
            Get
                Return Me._port_role_id
            End Get
            Set(ByVal value As String)
                If Me._port_role_id <> value Then
                    Me._port_role_id = value
                End If
            End Set
        End Property

        Public Property role() As String
            Get
                Return Me._role
            End Get
            Set(ByVal value As String)
                If Me._role <> value Then
                    Me._role = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    Public Class RoleIns
        Private _port_role_id As String
        Private _port_role As String
        Private _description As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property port_role_id() As String
            Get
                Return Me._port_role_id
            End Get
            Set(ByVal value As String)
                If Me._port_role_id <> value Then
                    Me._port_role_id = value
                End If
            End Set
        End Property

        Public Property port_role() As String
            Get
                Return Me._port_role
            End Get
            Set(ByVal value As String)
                If Me._port_role <> value Then
                    Me._port_role = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class PortalUserLocation
        Private _replocid As String
        Private _locCode As String
        Private _locDesc As String
        Private _GrpNum As String
        Private _BillableFlag As Boolean
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property replocid() As String
            Get
                Return Me._replocid
            End Get
            Set(ByVal value As String)
                If Me._replocid <> value Then
                    Me._replocid = value
                End If
            End Set
        End Property

        Public Property locCode() As String
            Get
                Return Me._locCode
            End Get
            Set(ByVal value As String)
                If Me._locCode <> value Then
                    Me._locCode = value
                End If
            End Set
        End Property

        Public Property locDesc() As String
            Get
                Return Me._locDesc
            End Get
            Set(ByVal value As String)
                If Me._locDesc <> value Then
                    Me._locDesc = value
                End If
            End Set
        End Property

        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property BillableFlag() As Boolean
            Get
                Return Me._BillableFlag
            End Get
            Set(ByVal value As Boolean)
                If Me._BillableFlag <> value Then
                    Me._BillableFlag = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class Users
        Private _port_user_loc_id As String
        Private _port_user_id As String
        Private _rep_loc_id As String
        Private _username As String
        Private _loc_active_flag As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property port_user_loc_id() As String
            Get
                Return Me._port_user_loc_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_loc_id <> value Then
                    Me._port_user_loc_id = value
                End If
            End Set
        End Property

        Public Property port_user_id() As String
            Get
                Return Me._port_user_id
            End Get
            Set(ByVal value As String)
                If Me._port_user_id <> value Then
                    Me._port_user_id = value
                End If
            End Set
        End Property

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property

        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property

        Public Property loc_active_flag() As String
            Get
                Return Me._loc_active_flag
            End Get
            Set(ByVal value As String)
                If Me._loc_active_flag <> value Then
                    Me._loc_active_flag = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    ''Added by Jeevithamary.T - 13-Dec-2018  
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim itemData As RadComboBoxItemData
        Dim cmd As New OracleCommand
        Dim result As New Generic.List(Of RadComboBoxItemData)()
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""



        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format("AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)
        If context("matchStr").ToString <> "" Then


            query = " SELECT  " &
                                        " rl.rep_loc_id		replocid " &
                                         " , LPAD(' ', level - 1, ' ') || rl.rep_loc_code	locCode  " &
                                         " , LPAD(' ', level - 1, ' ') || rl.description	locDesc  " &
                                         " , rl.rep_loc_code		locationCode " &
                                         " , rl.description 		locationDesc " &
                                         " , g.grp_num		        GrpNum  " &
                                         " , g.grp_id               GrpId " &
                                         " , g.name	            	GrpName  " &
                                         " , rl.billable_flag    BillableFlag " &
                                    " FROM  " &
                                        " reporting_locations rl " &
                                        " JOIN groups			g ON (g.grp_id = rl.grp_id) " &
                                    " WHERE " &
                                            " 1 = 1 " &
                                               EnterKeyCond &
                                  " CONNECT BY PRIOR " &
                                        " rl.rep_loc_id = rl.parent_rep_loc_id " &
                                    " START WITH " &
                                        " rl.parent_rep_loc_id IS NULL "


            cmd = New OracleCommand(query, con)
            Dim daGroup As New OracleDataAdapter(cmd)
            Dim dtGroup As New DataTable()
            Try

                con.Open()
                daGroup.Fill(dtGroup)

                For Each drGroup As DataRow In dtGroup.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = drGroup("GrpNum").ToString()
                    itemData.Value = drGroup("replocid").ToString()
                    itemData.Attributes.Add("locCode", drGroup("locCode").ToString())
                    itemData.Attributes.Add("locationCode", drGroup("locationCode").ToString())
                    itemData.Attributes.Add("locDesc", drGroup("locDesc").ToString())
                    itemData.Attributes.Add("GrpName", drGroup("GrpName").ToString())
                    itemData.Attributes.Add("BillableFlag", drGroup("BillableFlag").ToString())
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
                daGroup.Dispose()
                daGroup.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function
    ''Added by Sabintaj J - 02-Dec-2019
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTFAContacts(ByVal showAllFlag As String, ByVal PortUserPKID As String, ByVal pageIndex As Int64, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TFAContacts)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTFAContacts As New OracleDataAdapter
        Dim dsTFAContacts As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim TFAContactList As New System.Collections.Generic.List(Of TFAContacts)
        Dim l_TFAContacts As New TFAContacts
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            l_TFAContacts = New TFAContacts
            l_TFAContacts.ErrMsg = "Session Expired"
            TFAContactList.Add(l_TFAContacts)
            Return TFAContactList
        End If

        If sortExpression <> "" Then
            l_sortExpression = "ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = "ORDER BY term_date DESC NULLS FIRST,  inf_typ_code" & ""
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT  * FROM " &
                            "   (                                                                                                                        " &
                            "   SELECT                                                                                                             " &
                            "       q.*                                                                                                                            " &
                            "       , ROW_NUMBER() OVER (" & l_sortExpression & " ) rnum                                           " &
                            "       , Count(*) OVER() TFAContactsCnt                                                                             " &
                            "       , MAX(ROWNUM) OVER(PARTITION BY 1) rows_count                                                                               " &
                            "   FROM (                                                                                                                                                       " &
                            "          SELECT                                                                                                                                               " &
                             "   		    tci.contact_info        info                                                                                                                                             " &
                             "              , DECODE(tci.contact_type,'E', 'email','C','cell')      inf_typ_code                                                                                                                              " &
 "              , tci.effective_datetime   effective_date                    " &
 "              , tci.termination_datetime   termination_date         " &
 "              , tci.termination_datetime     term_date                                                                                                       " &
 "              , tci.tfa_con_info_id            con_inf_id                                                                                                                                  " &
 "         FROM                                                                                                                                                " &
 "                portal_users                     pu                                                                                                         " &
 "                JOIN tfa_contact_info            tci      ON ( pu.port_user_id = tci.port_user_id  ) " &
 "         WHERE                                                                                                                                               " &
 " 		         pu.port_user_id = " & PortUserPKID &
 "                AND tci.contact_type IN ('E', 'C')                                                    " &
                              "                AND (                                                                                             " &
                             "                          (                                                                               " &
                             "                                 '" & showAllFlag & "' ='N'                                                                             " &
                             "                                  AND SYSDATE BETWEEN tci.effective_datetime AND NVL(tci.termination_datetime, SYSDATE)           " &
                             "                          )                                                                                                       " &
                             "                          OR (                                                                                                    " &
"                                                            '" & showAllFlag & "' ='Y'                                                                            " &
                             "                          )                                                                                                        " &
                             "                      )                                                                                                            " &
                            " )  q WHERE  1 = 1                                                    " & l_filterExpression.ToLower &
                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            daTFAContacts.SelectCommand = cmd
            daTFAContacts.Fill(dsTFAContacts)
            For Each drTFAContacts As DataRow In dsTFAContacts.Tables(0).Rows
                l_TFAContacts = New TFAContacts
                l_TFAContacts.con_inf_id = drTFAContacts("con_inf_id").ToString
                l_TFAContacts.info = drTFAContacts("info").ToString
                l_TFAContacts.inf_typ_code = drTFAContacts("inf_typ_code").ToString.ToUpper
                'l_TFAContacts.effective_date = drTFAContacts("effective_date").ToString
                'l_TFAContacts.termination_date = drTFAContacts("termination_date").ToString
                l_TFAContacts.effective_date = Format(drTFAContacts("effective_date"), "MM-dd-yyyy  hh:mm tt ").ToString
                If l_TFAContacts.termination_date = "" Then
                    l_TFAContacts.termination_date = drTFAContacts("termination_date").ToString
                Else
                    l_TFAContacts.termination_date = Format(drTFAContacts("termination_date"), "MM-dd-yyyy").ToString
                End If
                l_TFAContacts.rows_count = drTFAContacts("TFAContactsCnt").ToString
                l_TFAContacts.ErrMsg = "SUCCESS"
                TFAContactList.Add(l_TFAContacts)
            Next
        Catch ex As Exception
            l_TFAContacts = New TFAContacts
            l_TFAContacts.ErrMsg = ex.Message.ToString.Replace("""", "'")
            TFAContactList.Add(l_TFAContacts)
        Finally
            dsTFAContacts.Clear()
            daTFAContacts.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TFAContactList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetContactType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                        " DECODE(tci.contact_type, 'E', 'EMAIL', 'CELL' ) inf_typ_code " &
                " FROM " &
                        " tfa_contact_info      tci " &
                " WHERE " &
                        " tci.contact_type IN ('E','C')" &
                         " AND SYSDATE BETWEEN tci.effective_datetime AND NVL(tci.termination_datetime, SYSDATE )" &
                        " group by  tci.contact_type" &
                " ORDER BY " &
                        " tci.contact_type  "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            con.Open()
            daTyp.Fill(dtTyp)
            For Each dtRow As DataRow In dtTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("inf_typ_code").ToString()
                itemData.Value = dtRow("inf_typ_code").ToString()
                itemData.Attributes("inf_typ_code") = dtRow("inf_typ_code").ToString()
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
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Public Class TFAContacts
        Private _con_inf_id As String
        Private _info As String
        Private _inf_typ_id As String
        Private _inf_typ_code As String
        Private _effective_date As String
        Private _termination_date As String
        Private _rows_count As String
        Private _ErrMsg As String
        Public Property con_inf_id() As String
            Get
                Return Me._con_inf_id
            End Get
            Set(ByVal value As String)
                If Me._con_inf_id <> value Then
                    Me._con_inf_id = value
                End If
            End Set
        End Property
        Public Property info() As String
            Get
                Return Me._info
            End Get
            Set(ByVal value As String)
                If Me._info <> value Then
                    Me._info = value
                End If
            End Set
        End Property

        Public Property inf_typ_code() As String
            Get
                Return Me._inf_typ_code
            End Get
            Set(ByVal value As String)
                If Me._inf_typ_code <> value Then
                    Me._inf_typ_code = value
                End If
            End Set
        End Property

        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property rows_count() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageTFAContactInfo(ByVal hfConInfID As String, ByVal inf_typ_id As String, ByVal info As String, ByVal port_user_id As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ConInfID As New OracleParameter
        Dim ErrMsg, l_tfa_con_info_id As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try

            con.Open()
            cmd = New OracleCommand("BACKST_PORT_USER_PKG.MANAGE_TFA_CONTACT_INFO", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CONTACT_TYPE", OracleType.VarChar, 10).Value = inf_typ_id
            cmd.Parameters.Add("P_CONTACT_INFO", OracleType.VarChar, 60).Value = info
            'If effective_date = "" Then
            '    cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.Timestamp).Value = DBNull.Value
            'Else
            '    cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.Timestamp).Value = Convert.ToDateTime(effective_date)
            'End If

            'If termination_date = "" Then
            '    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.Timestamp).Value = DBNull.Value
            'Else
            '    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.Timestamp).Value = Convert.ToDateTime(termination_date)
            'End If

            'cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.Timestamp).Value = IIf(effective_date <> "", Convert.ToDateTime(effective_date), DBNull.Value)
            'IIf(effective_date <> "", Convert.ToDateTime(effective_date), DBNull.Value)
            'IIf(effective_date <> "", effective_date, DBNull.Value)
            'cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.Timestamp).Value = IIf(termination_date <> "", Convert.ToDateTime(termination_date), DBNull.Value)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = IIf(port_user_id <> "", port_user_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            '// P_TFA_CON_INFO_ID IN OUT NUMBER

            l_tfa_con_info_id = New OracleParameter("P_TFA_CON_INFO_ID", OracleType.Number, 10)
            l_tfa_con_info_id.Direction = Data.ParameterDirection.InputOutput
            l_tfa_con_info_id.Value = IIf(hfConInfID <> "", hfConInfID, DBNull.Value)
            cmd.Parameters.Add(l_tfa_con_info_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + l_tfa_con_info_id.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If

            'If ErrMsg.Value <> "SUCCESS" Then
            '    result = "ERROR|" + ErrMsg.Value.ToString
            'End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSports(ByVal PortUserID As String) As System.Collections.Generic.IList(Of Sports)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSports As New OracleDataAdapter
        Dim dsSports As New DataSet
        Dim SportsList As New System.Collections.Generic.List(Of Sports)
        Dim l_Sports As New Sports
        Dim ErrMsg As New OracleParameter

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Sports = New Sports
            l_Sports.ErrMsg = "Session Expired"
            SportsList.Add(l_Sports)
            Return SportsList
        End If

        Try
            con.Open()

            Dim query As String = " SELECT " &
                                    " ss.sport_id " &
                                    " , ss.description  Sport_Desc" &
                                    " , NVL2((SELECT pusa.sport_id FROM portal_user_sport_access pusa WHERE pusa.sport_id = ss.sport_id AND pusa.port_user_id = " & PortUserID & " ), 'True', 'False')  SelSport" &
                                  " FROM " &
                                    " student_sports ss  " &
                    " ORDER BY " &
                                    " ss.description "

            cmd = New OracleCommand(query, con)
            daSports.SelectCommand = cmd
            daSports.Fill(dsSports)

            For Each drTest As DataRow In dsSports.Tables(0).Rows
                l_Sports = New Sports
                l_Sports.sport_id = drTest("sport_id").ToString
                l_Sports.Sport_Desc = drTest("Sport_Desc").ToString
                l_Sports.SelSport = drTest("SelSport").ToString
                l_Sports.ErrMsg = "SUCCESS"
                SportsList.Add(l_Sports)
            Next
        Catch ex As Exception
            l_Sports = New Sports
            l_Sports.ErrMsg = ex.Message.Replace("""", "'")
            SportsList.Add(l_Sports)
        Finally
            dsSports.Dispose()
            daSports.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try
        Return SportsList
    End Function
    Public Class Sports
        Private _sport_id As Int64
        Private _Sport_Desc As String
        Private _SelSport As String
        Private _ErrMsg As String
        Public Property sport_id As Int64
            Get
                Return _sport_id
            End Get
            Set(ByVal value As Int64)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property
        Public Property SelSport As String
            Get
                Return _SelSport
            End Get
            Set(ByVal value As String)
                If Me._SelSport <> value Then
                    Me._SelSport = value
                End If
            End Set
        End Property
        Public Property Sport_Desc As String
            Get
                Return _Sport_Desc
            End Get
            Set(ByVal value As String)
                If Me._Sport_Desc <> value Then
                    Me._Sport_Desc = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function ModifySports(ByVal l_SportListXML As String, ByVal hfSelPortUserID As String) As String
        Dim ErrMsg As OracleParameter
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim Result As String = ""

        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            Dim query As String = " DECLARE " &
                                        " l_err_point       NUMBER := 0 ; " &
                                        " l_cnt             NUMBER ; " &
                                        " l_sport           XMLTYPE:=xmltype.createxml(:P_SPORT_XML) ; " &
                                  " BEGIN " &
                                        " l_err_point := 1 ; " &
                                        " SELECT COUNT(*) INTO l_cnt FROM portal_user_sport_access WHERE port_user_id = :P_PORT_USER_ID ; " &
                                        " l_err_point := 2 ; " &
                                        " If l_cnt > 0 Then " &
                                            " DELETE FROM portal_user_sport_access WHERE port_user_id = :P_PORT_USER_ID ; " &
                                        " END IF ; " &
                                        " l_err_point := 3 ; " &
                                        " INSERT  INTO " &
                                            " portal_user_sport_access ( " &
                                                " sport_id " &
                                                ", port_user_id " &
                                            " ) " &
                                            " SELECT " &
                                               " TRIM(EXTRACTVALUE(VALUE(X), '/sport_id'))  sport_id " &
                                               " , :P_PORT_USER_ID " &
                                            " FROM " &
                                              " TABLE(XMLSEQUENCE(l_sport.EXTRACT('/Sports/sport_id'))) X  ; " &
                                              " :P_MESSAGE := 'SUCCESS'; " &
                                 " EXCEPTION " &
                                     " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING - MNG_PORT_USER_SPORT_ACCESS' || SQLERRM ; " &
                                         " ROLLBACK ; " &
                                 " END ; "
            Cmd = New OracleCommand(query, Con)
            Cmd.CommandType = Data.CommandType.Text
            Cmd.Parameters.Add("P_SPORT_XML", OracleType.Clob).Value = IIf(l_SportListXML <> "", l_SportListXML, DBNull.Value)
            Cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = hfSelPortUserID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS"
            Else
                Result = "Error" + "|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            Con.Close()
            Cmd.Dispose()
        End Try
        Return Result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpAdmUsrRoles(ByVal grp_admin_user_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GrpAdmUsrRoles)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim GrpAdm As New GrpAdmUsrRoles
        Dim GrpAdmList As New System.Collections.Generic.List(Of GrpAdmUsrRoles)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            GrpAdm = New GrpAdmUsrRoles
            GrpAdm.ErrMsg = "Session Expired"
            GrpAdmList.Add(GrpAdm)
            Return GrpAdmList
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            'If expression.FieldName = "Effective_Date" Then
            '    If expression.FieldValue <> "" Then
            '        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
            '    End If
            'End If

            'If expression.FieldName = "Termination_Date" Then
            '    If expression.FieldValue <> "" Then
            '        expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy hh.mm.ss.ffffff tt")
            '    End If
            'End If

            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " group_admin_role, portal_role  ", sortExpression)
        Try
            con.Open()
            query = " SELECT                                                                                                    " &
                    "   *                                                                                                       " &
                    " FROM (                                                                                                    " &
                    "        SELECT                                                                                             " &
                    "           q.*                                                                                             " &
                    "           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                             " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                " &
                    "        FROM (                                                                                             " &
                    "               SELECT                                                                                      " &
                    "	                gaur.grp_adm_user_role_id       grp_adm_user_role_id                                    " &
                    "	                , pr.port_role_id               port_role_id                                            " &
                    "	                , gar.grp_adm_role_id           grp_adm_role_id                                         " &
                    "	                , pr.description                portal_role                                             " &
                    "	                , gar.role_name                 group_admin_role                                        " &
                    "	                , g.grp_num                     grp_num                                                 " &
                    "	                , g.name                        name                                                    " &
                    "               FROM                                                                                        " &
                    "               	group_admin_users			    gau                                                     " &
                    "               	JOIN group_admin_user_roles		gaur ON ( gau. grp_adm_user_id = gaur.grp_adm_user_id ) " &
                    "               	LEFT JOIN portal_roles			pr	ON	( gaur.port_role_id = pr.port_role_id)          " &
                    "               	LEFT JOIN group_admin_roles     gar ON  ( gaur.grp_adm_role_id = gar.grp_adm_role_id )  " &
                    "               	JOIN groups				        g	ON	( gau.grp_id = g.grp_id)                        " &
                    "               WHERE                                                                                       " &
                    "               	gaur.grp_adm_user_id = " & grp_admin_user_id &
                    "               ORDER BY                                                                                    " &
                    "               	group_admin_role                                                                        " &
                    "               	, portal_role                                                                           " &
                    "           ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    "   )                                                                                                       " &
                    " WHERE                                                                                                     " &
                    "       rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    GrpAdm = New GrpAdmUsrRoles
                    GrpAdm.Grp_Adm_User_Role_Id = dr("grp_adm_user_role_id").ToString
                    GrpAdm.Grp_Num = dr("grp_num").ToString
                    GrpAdm.Name = dr("name").ToString
                    GrpAdm.Portal_Role = dr("portal_role").ToString
                    GrpAdm.Group_Admin_Role = dr("group_admin_role").ToString
                    GrpAdm.Port_Role_ID = dr("port_role_id").ToString
                    GrpAdm.Grp_Adm_role_id = dr("grp_adm_role_id").ToString
                    GrpAdm.RowCount = dr("rows_count").ToString
                    GrpAdm.ErrMsg = "SUCCESS"
                    GrpAdmList.Add(GrpAdm)
                Next
            End If
        Catch ex As Exception
            GrpAdm = New GrpAdmUsrRoles
            GrpAdm.ErrMsg = ex.Message.Replace("""", "'")
            GrpAdmList.Add(GrpAdm)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GrpAdmList
    End Function
    Public Class GrpAdmUsrRoles
        Private _Grp_Adm_User_Role_Id As Int32
        Private _Grp_Num As String
        Private _Name As String
        Private _Grp_Id As String
        Private _Portal_Role As String
        Private _Group_Admin_Role As String
        Private _Port_Role_Id As String
        Private _Grp_Adm_role_id As String
        Private _Effective_Date As String
        Private _Termination_Date As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Public Property Grp_Adm_User_Role_Id() As Int32
            Get
                Return Me._Grp_Adm_User_Role_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Grp_Adm_User_Role_Id <> value Then
                    Me._Grp_Adm_User_Role_Id = value
                End If
            End Set
        End Property
        Public Property Grp_Num() As String
            Get
                Return Me._Grp_Num
            End Get
            Set(ByVal value As String)
                If Me._Grp_Num <> value Then
                    Me._Grp_Num = value
                End If
            End Set
        End Property
        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property Grp_Id() As String
            Get
                Return Me._Grp_Id
            End Get
            Set(ByVal value As String)
                If Me._Grp_Id <> value Then
                    Me._Grp_Id = value
                End If
            End Set
        End Property
        Public Property Portal_Role() As String
            Get
                Return Me._Portal_Role
            End Get
            Set(ByVal value As String)
                If Me._Portal_Role <> value Then
                    Me._Portal_Role = value
                End If
            End Set
        End Property
        Public Property Group_Admin_Role() As String
            Get
                Return Me._Group_Admin_Role
            End Get
            Set(ByVal value As String)
                If Me._Group_Admin_Role <> value Then
                    Me._Group_Admin_Role = value
                End If
            End Set
        End Property
        Public Property Grp_Adm_role_id() As String
            Get
                Return Me._Grp_Adm_role_id
            End Get
            Set(ByVal value As String)
                If Me._Grp_Adm_role_id <> value Then
                    Me._Grp_Adm_role_id = value
                End If
            End Set
        End Property
        Public Property Port_Role_ID() As String
            Get
                Return Me._Port_Role_Id
            End Get
            Set(ByVal value As String)
                If Me._Port_Role_Id <> value Then
                    Me._Port_Role_Id = value
                End If
            End Set
        End Property
        Public Property Effective_Date() As String
            Get
                Return Me._Effective_Date
            End Get
            Set(ByVal value As String)
                If Me._Effective_Date <> value Then
                    Me._Effective_Date = value
                End If
            End Set
        End Property
        Public Property Termination_Date() As String
            Get
                Return Me._Termination_Date
            End Get
            Set(ByVal value As String)
                If Me._Termination_Date <> value Then
                    Me._Termination_Date = value
                End If
            End Set
        End Property
        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpAdminUser(ByVal port_user_id As String, ByVal app_name As String, ByVal showAllAdminUserFlag As String, pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GrpAdminUser)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim GrpAdm As New GrpAdminUser
        Dim GrpAdmList As New System.Collections.Generic.List(Of GrpAdminUser)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            GrpAdm = New GrpAdminUser
            GrpAdm.ErrMsg = "Session Expired"
            GrpAdmList.Add(GrpAdm)
            Return GrpAdmList
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "Effective_Date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy hh.mm.ss.ffffff tt")
                End If
            End If

            If expression.FieldName = "Termination_Date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy hh.mm.ss.ffffff tt")
                End If
            End If

            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " grp_num,name ", sortExpression)

        Try
            con.Open()
            query = " SELECT                                                                                                                                " &
                    "   *                                                                                                                                   " &
                    " FROM (                                                                                                                                " &
                    "        SELECT                                                                                                                         " &
                    "           q.*                                                                                                                         " &
                    "           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                                                         " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                                            " &
                    "        FROM (                                                                                                                         " &
                    "               SELECT                                                                                                                  " &
                    "	                gau.grp_adm_user_id                                                                                                 " &
                    "	                , g.grp_id                                                                                                          " &
                    "	                , g.grp_num                                                                                                         " &
                    "	                , g.name                                                                                                            " &
                    "	                , DECODE(gau.user_type, 'CS', 'INTERNAL SUPERADMIN', 'CA' , 'INTERNAL ADMIN', 'GS', 'CLIENT SUPERADMIN', 'CLIENT ADMIN')   user_type       " &
                    "	                , gau.effective_date                                                                                                " &
                    "	                , gau.termination_date                                                                                              " &
                    "	                , gau.ssn_disp_flag                                                                                                 " &
                    "	                , gau.notes                                                                                                         " &
                    "               FROM                                                                                                                    " &
                    "               	group_admin_users			    gau                                                                                 " &
                    "               	JOIN groups				        g	ON	( gau.grp_id = g.grp_id)                                                    " &
                    "               WHERE                                                                                                                   " &
                    "               	gau.port_user_id = " & port_user_id &
                    "               	AND (('" & showAllAdminUserFlag & "' = 'Y') OR ('" & showAllAdminUserFlag & "' = 'N'   AND  ( sysdate BETWEEN gau.effective_date AND NVL(gau.termination_date, sysdate) " &
                    "                   OR (sysdate <= gau.effective_date) )AND NVL(gau.termination_date, gau.effective_date) >= gau.effective_date) )        " &
                    "               	AND (                                                                                   " &
                    "               	 (                                                                                      " &
                    "               	  ( '" & app_name & "'= 'CORP' AND g.corporate_flag = 'Y' ) OR ( '" & app_name & "' IN ( 'ADS','PM','COUNSEL') AND g.school_flag = 'Y' )         " &
                    "               	  )                                                                                     " &
                    "               	  )                                                                                     " &
                    "               ORDER BY                                                                                    " &
                    "               	g.grp_num                                                                               " &
                    "               	, g.name                                                                                " &
                    "           ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    "   )                                                                                                       " &
                    " WHERE                                                                                                     " &
                    "   rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    GrpAdm = New GrpAdminUser
                    GrpAdm.Grp_Adm_User_Id = dr("grp_adm_user_id").ToString
                    GrpAdm.Grp_Num = dr("grp_num").ToString
                    GrpAdm.Name = dr("name").ToString
                    GrpAdm.Grp_Id = dr("grp_id").ToString
                    GrpAdm.User_Type = dr("user_type").ToString
                    'GrpAdm.Role = dr("role").ToString
                    'GrpAdm.Role_Id = dr("role_id").ToString
                    GrpAdm.Effective_Date = Format(dr("effective_date"), "MM-dd-yyyy hh:mm tt").ToString
                    'GrpAdm.Effective_Date = dr("effective_date").ToString
                    If dr("termination_date") Is DBNull.Value Then
                        GrpAdm.Termination_Date = dr("termination_date").ToString
                    Else
                        GrpAdm.Termination_Date = Format(dr("termination_date"), "MM-dd-yyyy hh:mm tt").ToString
                    End If

                    GrpAdm.ssn_disp_flag = dr("ssn_disp_flag").ToString
                    GrpAdm.notes = dr("notes").ToString
                    GrpAdm.RowCount = dr("rows_count").ToString
                    GrpAdm.ErrMsg = "SUCCESS"
                    GrpAdmList.Add(GrpAdm)
                Next
            End If
        Catch ex As Exception
            GrpAdm = New GrpAdminUser
            GrpAdm.ErrMsg = ex.Message.Replace("""", "'")
            GrpAdmList.Add(GrpAdm)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GrpAdmList
    End Function
    Public Class GrpAdminUser
        Private _Grp_Adm_User_Id As Int32
        Private _Grp_Num As String
        Private _Name As String
        Private _Grp_Id As String
        Private _User_Type As String
        'Private _Role As String
        'Private _Role_Id As String
        Private _Effective_Date As String
        Private _Termination_Date As String
        Private _ssn_disp_flag As String
        Private _notes As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property Grp_Adm_User_Id() As Int32
            Get
                Return Me._Grp_Adm_User_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Grp_Adm_User_Id <> value Then
                    Me._Grp_Adm_User_Id = value
                End If
            End Set
        End Property
        Public Property Grp_Num() As String
            Get
                Return Me._Grp_Num
            End Get
            Set(ByVal value As String)
                If Me._Grp_Num <> value Then
                    Me._Grp_Num = value
                End If
            End Set
        End Property
        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property User_Type() As String
            Get
                Return Me._User_Type
            End Get
            Set(ByVal value As String)
                If Me._User_Type <> value Then
                    Me._User_Type = value
                End If
            End Set
        End Property
        Public Property Grp_Id() As String
            Get
                Return Me._Grp_Id
            End Get
            Set(ByVal value As String)
                If Me._Grp_Id <> value Then
                    Me._Grp_Id = value
                End If
            End Set
        End Property
        'Public Property Role() As String
        '    Get
        '        Return Me._Role
        '    End Get
        '    Set(ByVal value As String)
        '        If Me._Role <> value Then
        '            Me._Role = value
        '        End If
        '    End Set
        'End Property
        'Public Property Role_Id() As String
        '    Get
        '        Return Me._Role_Id
        '    End Get
        '    Set(ByVal value As String)
        '        If Me._Role_Id <> value Then
        '            Me._Role_Id = value
        '        End If
        '    End Set
        'End Property
        'Public Property Port_Role_ID() As Int32
        '    Get
        '        Return Me._Port_Role_ID
        '    End Get
        '    Set(ByVal value As Int32)
        '        If Me._Port_Role_ID <> value Then
        '            Me._Port_Role_ID = value
        '        End If
        '    End Set
        'End Property
        Public Property Effective_Date() As String
            Get
                Return Me._Effective_Date
            End Get
            Set(ByVal value As String)
                If Me._Effective_Date <> value Then
                    Me._Effective_Date = value
                End If
            End Set
        End Property
        Public Property Termination_Date() As String
            Get
                Return Me._Termination_Date
            End Get
            Set(ByVal value As String)
                If Me._Termination_Date <> value Then
                    Me._Termination_Date = value
                End If
            End Set
        End Property
        Public Property ssn_disp_flag() As String
            Get
                Return Me._ssn_disp_flag
            End Get
            Set(ByVal value As String)
                If Me._ssn_disp_flag <> value Then
                    Me._ssn_disp_flag = value
                End If
            End Set
        End Property
        Public Property notes() As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property
        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortalUserApps(ByVal PortUserPKID As String, ByVal pageIndex As Int64, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PortalUserApps)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPortalUserApps As New OracleDataAdapter
        Dim dsPortalUserApps As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim PortalUserAppsList As New System.Collections.Generic.List(Of PortalUserApps)
        Dim l_PortalUserApps As New PortalUserApps
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            l_PortalUserApps = New PortalUserApps
            l_PortalUserApps.ErrMsg = "Session Expired"
            PortalUserAppsList.Add(l_PortalUserApps)
            Return PortalUserAppsList
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " port_app_name ", sortExpression)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT  * FROM " &
                            "   (                                                                                                               " &
                            "   SELECT                                                                                                          " &
                            "       q.*                                                                                                         " &
                            "       , ROW_NUMBER() OVER (" & sortExpression & " ) rnum                                                          " &
                            "       , MAX(ROWNUM) OVER(PARTITION BY 1) rows_count                                                               " &
                            "   FROM (                                                                                                          " &
                            "          SELECT                                                                                                   " &
                            "   		    pua.port_user_app_id        port_user_app_id                                                        " &
                            "   		   , pua.port_app_id            port_app_id                                                             " &
                            "              , pa.app_code                port_app_code                                                           " &
                            "              , pa.app_name                port_app_name                                                           " &
                            "         FROM                                                                                                      " &
                            "                portal_user_apps               pua                                                                 " &
                            "                JOIN portal_applications       pa     ON ( pua.port_app_id = pa.port_app_id )                      " &
                            "         WHERE                                                                                                     " &
                            " 		         pua.port_user_id = " & PortUserPKID & "                                                            " &
                            "         ORDER BY                                                                                                  " &
                            "                pa.app_name                                                                                        " &
                            " )  q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                            "   )                                                                                                               " &
                            " WHERE                                                                                                             " &
                            "       rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daPortalUserApps.SelectCommand = cmd
            daPortalUserApps.Fill(dsPortalUserApps)
            For Each drPortalUserApps As DataRow In dsPortalUserApps.Tables(0).Rows
                l_PortalUserApps = New PortalUserApps
                l_PortalUserApps.port_user_app_id = drPortalUserApps("port_user_app_id").ToString
                l_PortalUserApps.port_app_id = drPortalUserApps("port_app_id").ToString
                l_PortalUserApps.port_app_code = drPortalUserApps("port_app_code").ToString
                l_PortalUserApps.port_app_name = drPortalUserApps("port_app_name").ToString
                'l_PortalUserApps.last_sel_grp_id = drPortalUserApps("last_sel_grp_id").ToString
                'l_PortalUserApps.last_sel_grp_num = drPortalUserApps("last_sel_grp_num").ToString
                'l_PortalUserApps.last_sel_grp_name = drPortalUserApps("last_selected_group_name").ToString
                l_PortalUserApps.rows_count = drPortalUserApps("rows_count").ToString
                l_PortalUserApps.ErrMsg = "SUCCESS"
                PortalUserAppsList.Add(l_PortalUserApps)
            Next
        Catch ex As Exception
            l_PortalUserApps = New PortalUserApps
            l_PortalUserApps.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PortalUserAppsList.Add(l_PortalUserApps)
        Finally
            dsPortalUserApps.Clear()
            daPortalUserApps.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PortalUserAppsList
    End Function



    Public Class PortalUserApps
        Private _port_user_app_id As Int32
        Private _port_app_id As Int32
        Private _port_app_code As String
        Private _port_app_name As String
        'Private _last_sel_grp_id As Int32
        'Private _last_sel_grp_num As String
        'Private _last_sel_grp_name As String
        Private _rows_count As Int32
        Private _ErrMsg As String
        Public Property port_user_app_id() As Int32
            Get
                Return Me._port_user_app_id
            End Get
            Set(ByVal value As Int32)
                If Me._port_user_app_id <> value Then
                    Me._port_user_app_id = value
                End If
            End Set
        End Property
        Public Property port_app_id() As Int32
            Get
                Return Me._port_app_id
            End Get
            Set(ByVal value As Int32)
                If Me._port_app_id <> value Then
                    Me._port_app_id = value
                End If
            End Set
        End Property
        Public Property port_app_code() As String
            Get
                Return Me._port_app_code
            End Get
            Set(ByVal value As String)
                If Me._port_app_code <> value Then
                    Me._port_app_code = value
                End If
            End Set
        End Property
        Public Property port_app_name() As String
            Get
                Return Me._port_app_name
            End Get
            Set(ByVal value As String)
                If Me._port_app_name <> value Then
                    Me._port_app_name = value
                End If
            End Set
        End Property
        'Public Property last_sel_grp_id() As Int32
        '    Get
        '        Return Me._last_sel_grp_id
        '    End Get
        '    Set(ByVal value As Int32)
        '        If Me._last_sel_grp_id <> value Then
        '            Me._last_sel_grp_id = value
        '        End If
        '    End Set
        'End Property
        'Public Property last_sel_grp_num() As String
        '    Get
        '        Return Me._last_sel_grp_num
        '    End Get
        '    Set(ByVal value As String)
        '        If Me._last_sel_grp_num <> value Then
        '            Me._last_sel_grp_num = value
        '        End If
        '    End Set
        'End Property
        'Public Property last_sel_grp_name() As String
        '    Get
        '        Return Me._last_sel_grp_name
        '    End Get
        '    Set(ByVal value As String)
        '        If Me._last_sel_grp_name <> value Then
        '            Me._last_sel_grp_name = value
        '        End If
        '    End Set
        'End Property



        Public Property rows_count() As Int32
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As Int32)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPortalApplication(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboboxdata As New RadComboBox
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND( pa.app_name like '{0}' OR pa.app_code like '{0}')", matchStr)
        End If

        'If context("matchStr").ToString <> "" Then

        query = "	SELECT 							                                                        " &
                    "       pa.port_app_id                                                                      " &
                    "		, pa.app_name				                                                        " &
                    "		, pa.app_code        			                                                    " &
                    "	FROM 							                                                        " &
                    "		portal_applications    pa		                                                    " &
                    "	WHERE							                                                        " &
                    "		pa.port_app_id NOT IN ( 	                                                        " &
                    "		                    SELECT 						                                    " &
                    "		                        pua.port_app_id                                             " &
                    "		                    FROM                                                            " &
                    "		                        portal_user_apps    pua                                     " &
                    "		                    WHERE                                                           " &
                    "		                        pua.port_user_id = '" & context("portuserid") & "'          " &
                    "		                    )                                                               " &
                           EnterKeyCond &
                    "   ORDER BY                                                                                " &
                    "       pa.app_name                                                                         "


        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daPortApps As New OracleDataAdapter(cmd)
        Dim dtPortApps As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daPortApps.Fill(dtPortApps)
            If dtPortApps.Rows.Count > 0 Then
                For Each dtRow As DataRow In dtPortApps.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("port_app_id").ToString()
                    itemData.Text = dtRow("app_name").ToString()
                    itemData.Attributes("appcode") = dtRow("app_code").ToString()
                    result.Add(itemData)
                Next
            Else
                itemData.Text = ""
                itemData.Value = ""
            End If
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtPortApps.Dispose()
            daPortApps.Dispose()
            con.Close()
        End Try
        'End If
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboboxdata As New RadComboBox
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND (g.grp_num like '{0}' OR g.name like '{0}')", matchStr)
        End If

        If context("matchStr").ToString <> "" Then

            query = "	SELECT				" &
                    "		g.grp_id		" &
                    "		, g.grp_num		" &
                    "		, g.name 		" &
                    "	FROM				" &
                    "		groups  g       " &
                    "	WHERE				" &
                    "	g.grp_id NOT IN ( SELECT grp_id FROM group_admin_users WHERE port_user_id = :P_PORT_USER_ID   AND  ( ( sysdate BETWEEN effective_date AND NVL(termination_date, sysdate) " &
                    "           Or (sysdate <= effective_date) )AND NVL(termination_date, effective_date) >= effective_date) )  " &
                    "	AND                 " &
                    "	(                   " &
                    "	 ( :PORT_APP_NAME= 'CORP' AND g.corporate_flag = 'Y' ) OR ( :PORT_APP_NAME IN ( 'ADS','PM','COUNSEL') AND g.school_flag = 'Y' )    " &
                    "   )                   " &
                        EnterKeyCond &
                    "   ORDER BY            " &
                    "      g.grp_num        " &
                    "      , g.name         "

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daGroups As New OracleDataAdapter(cmd)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = context("port_user_id").ToString
            cmd.Parameters.Add("PORT_APP_NAME", OracleType.VarChar, 20).Value = context("app_name").ToString
            Dim dtGroups As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daGroups.Fill(dtGroups)

                If dtGroups.Rows.Count > 0 Then
                    For Each dtRow As DataRow In dtGroups.Rows
                        itemData = New RadComboBoxItemData()
                        itemData.Value = dtRow("grp_id").ToString()
                        itemData.Text = dtRow("grp_num").ToString()
                        itemData.Attributes("name") = dtRow("name").ToString()
                        result.Add(itemData)
                    Next
                Else
                    itemData.Text = ""
                    itemData.Value = ""
                End If

                comboData.Items = result.ToArray()

            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGroups.Dispose()
                daGroups.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupRoles(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboboxdata As New RadComboBox
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("userType").ToString = "GA" Then
            query = "	SELECT 							                                                                        " &
                    "		gar.grp_adm_role_id     role_id 	                                                                " &
                    "		, gar.role_code         role_code 			                                                        " &
                    "		, gar.role_name         role_name 			                                                        " &
                    "	FROM 							                                                                        " &
                    "		group_admin_roles       gar		                                                                    " &
                    "	WHERE							                                                                        " &
                    "		gar.active_flag  = 'Y' 	                                                                            " &
                    "		AND 						                                                                        " &
                    "		gar.grp_id = '" & context("grpAdminGrpId") & "'                                                     " &
                    "		AND                                                                                                 " &
                    "		gar.grp_adm_role_id NOT IN ( SELECT                                                                 " &
                    "		                                    NVL(gaur.grp_adm_role_id, 0 )                                   " &
                    "		                             FROM                                                                   " &
                    "		                                    group_admin_user_roles			    gaur                        " &
                    "		                             WHERE                                                                  " &
                    "		                                    gaur.grp_adm_user_id = '" & context("grpAdminUserId") & "'      " &
                    "		           )                                                                                        " &
                    "   ORDER BY                                                                                                " &
                    "       role_code ,role_name                                                                                "
        Else
            query = "	SELECT 							                                        " &
                    "       pr.port_role_id      role_id                                        " &
                    "		, pr.port_role       role_code	                                    " &
                    "		, pr.description     role_name 	                                    " &
                    "	FROM 							                                        " &
                    "		portal_roles    pr		                                            " &
                    "	WHERE							                                        " &
                    "		pr.show_in_bo_flag = 'Y' 	                                        " &
                    "		AND pr.port_role_id NOT IN                                          " &
                    "		 ( SELECT                                                           " &
                    "		         NVL( gaur.port_role_id, 0 )                                " &
                    "		   FROM                                                             " &
                    "		      group_admin_user_roles				    gaur                " &
                    "		   WHERE                                                            " &
                    "		       gaur.grp_adm_user_id = '" & context("grpAdminUserId") & "'   " &
                    "		 )                                                                  " &
                    "   ORDER BY                                                                " &
                    "       role_code ,role_name                                                "
        End If

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroupRoles As New OracleDataAdapter(cmd)
        Dim dtGroupRoles As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daGroupRoles.Fill(dtGroupRoles)
            If dtGroupRoles.Rows.Count > 0 Then
                For Each dtRow As DataRow In dtGroupRoles.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("role_id").ToString()
                    itemData.Text = dtRow("role_code").ToString()
                    itemData.Attributes("description") = dtRow("role_name").ToString()
                    result.Add(itemData)
                Next
            Else
                itemData.Text = ""
                itemData.Value = ""
            End If
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtGroupRoles.Dispose()
            daGroupRoles.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAdminGroupUserType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboboxdata As New RadComboBox
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format("AND( pr.port_role like '{0}' OR pr.description like '{0}')", matchStr)
        End If

        If context("matchStr").ToString <> "" Then

            query = "	SELECT 							    " &
                    "       pr.port_role_id                 " &
                    "		,pr.port_role				    " &
                    "		,pr.description 			    " &
                    "	FROM 							    " &
                    "		portal_roles    pr		        " &
                    "	WHERE							    " &
                    "		pr.show_in_bo_flag = 'Y' 	    " &
                    "		AND 						    " &
                    "		pr.application_name = 'CORP'    " &
                            EnterKeyCond

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daGroupRoles As New OracleDataAdapter(cmd)
            Dim dtGroupRoles As New DataTable()

            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daGroupRoles.Fill(dtGroupRoles)
                If dtGroupRoles.Rows.Count > 0 Then
                    For Each dtRow As DataRow In dtGroupRoles.Rows
                        itemData = New RadComboBoxItemData()
                        itemData.Value = dtRow("port_role_id").ToString()
                        itemData.Text = dtRow("port_role").ToString()
                        itemData.Attributes("description") = dtRow("description").ToString()
                        result.Add(itemData)
                    Next
                Else
                    itemData.Text = ""
                    itemData.Value = ""
                End If
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGroupRoles.Dispose()
                daGroupRoles.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function MngGrpAdminUser(ByVal mode As String, ByVal grp_id As String, ByVal port_user_id As String, ByVal usertype As String, ByVal rdpEffectiveDate As String, ByVal rdtpTerminationDate As String, ByVal cbSSNDisplay As String, ByVal rtbnotes As String, ByVal grp_adm_usr_id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim ErrMsg, grp_adm_user_id As New OracleParameter
        Dim TerminationDate As String = rdtpTerminationDate
        Dim EffectiveDate As String = rdpEffectiveDate
        Dim TermDate As DateTime
        Dim EffDate As DateTime

        If TerminationDate <> "" Then
            TermDate = DateTime.ParseExact(TerminationDate, "MM-dd-yyyy HH.mm.ss tt", CultureInfo.InvariantCulture)
        End If
        If EffectiveDate <> "" Then
            EffDate = DateTime.ParseExact(EffectiveDate, "MM-dd-yyyy HH.mm.ss tt", CultureInfo.InvariantCulture)
        End If

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            cmd = New OracleCommand("BACKST_PORT_USER_PKG.MNG_GROUP_ADMIN_USER", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grp_id <> "", grp_id, DBNull.Value)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = IIf(port_user_id <> "", port_user_id, DBNull.Value)
            cmd.Parameters.Add("P_USER_TYPE", OracleType.VarChar, 2).Value = IIf(usertype <> "", usertype, DBNull.Value)
            cmd.Parameters.Add("P_SSN_DISP_FLAG", OracleType.VarChar, 1).Value = IIf(cbSSNDisplay <> "", cbSSNDisplay, DBNull.Value)
            If rdpEffectiveDate = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.Timestamp).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.Timestamp).Value = EffDate
            End If
            If rdtpTerminationDate = "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.Timestamp).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.Timestamp).Value = TermDate
            End If
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = IIf(rtbnotes <> "", rtbnotes, DBNull.Value)
            grp_adm_user_id = New OracleParameter("P_GRP_ADM_USER_ID", OracleType.Number, 10)
            grp_adm_user_id.Direction = Data.ParameterDirection.InputOutput
            grp_adm_user_id.Value = IIf(grp_adm_usr_id <> "", grp_adm_usr_id, DBNull.Value)
            cmd.Parameters.Add(grp_adm_user_id)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + grp_adm_user_id.Value.ToString
            Else
                result = ErrMsg.Value.ToString + "|" + grp_adm_user_id.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function MngGrpAdmUsrRoleSave(ByVal mode As String, ByVal grp_adm_user_id As String, ByVal port_role_id As String, ByVal grp_adm_usr_role_id As String, ByVal user_type As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        'Dim InsUpdDelRepLocQuery As String = ""
        Dim grp_adm_usr_role, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            cmd = New OracleCommand("BACKST_PORT_USER_PKG.MNG_GRP_ADMN_USR_ROL", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            If user_type = "GA" Then
                cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = DBNull.Value
                cmd.Parameters.Add("P_GRP_ADM_ROLE_ID", OracleType.Number, 10).Value = IIf(port_role_id <> "", port_role_id, DBNull.Value)
            Else
                cmd.Parameters.Add("P_PORT_ROLE_ID", OracleType.Number, 10).Value = IIf(port_role_id <> "", port_role_id, DBNull.Value)
                cmd.Parameters.Add("P_GRP_ADM_ROLE_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_GRP_ADM_USER_ID", OracleType.Number, 10).Value = IIf(grp_adm_user_id <> "", grp_adm_user_id, DBNull.Value)

            grp_adm_usr_role = New OracleParameter("P_GRP_ADM_USER_ROLE_ID", OracleType.Number, 10)
            grp_adm_usr_role.Direction = Data.ParameterDirection.InputOutput
            If grp_adm_usr_role_id = "" Then
                grp_adm_usr_role.Value = DBNull.Value
            Else
                grp_adm_usr_role.Value = grp_adm_usr_role_id
            End If
            cmd.Parameters.Add(grp_adm_usr_role)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + grp_adm_usr_role.Value.ToString
            Else
                result = ErrMsg.Value.ToString + "|" + grp_adm_usr_role.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function MngPortalUserAppsSave(ByVal mode As String, ByVal port_user_id As String, ByVal port_app_id As String, ByVal port_user_app_id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim port_user_app, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            cmd = New OracleCommand("BACKST_PORT_USER_PKG.MNG_PORTAL_USER_APPS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = IIf(port_user_id <> "", port_user_id, DBNull.Value)
            cmd.Parameters.Add("P_PORT_APP_ID", OracleType.Number, 10).Value = IIf(port_app_id <> "", port_app_id, DBNull.Value)

            port_user_app = New OracleParameter("P_PORT_USER_APP_ID", OracleType.Number, 10)
            port_user_app.Direction = Data.ParameterDirection.InputOutput
            If port_user_app_id = "" Then
                port_user_app.Value = DBNull.Value
            Else
                port_user_app.Value = port_user_app_id
            End If
            cmd.Parameters.Add(port_user_app)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + port_user_app.Value.ToString
            Else
                result = ErrMsg.Value.ToString + "|" + port_user_app.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpAdminDepartments(ByVal grp_admin_user_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GrpAdminDepartments)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim query, filterExpressionVal As String
        Dim l_constr As New ConnString
        Dim GrpAdm As New GrpAdminDepartments
        Dim GrpAdmList As New System.Collections.Generic.List(Of GrpAdminDepartments)
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            GrpAdm = New GrpAdminDepartments
            GrpAdm.ErrMsg = "Session Expired"
            GrpAdmList.Add(GrpAdm)
            Return GrpAdmList
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "Effective_Date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
                End If
            End If

            If expression.FieldName = "Termination_Date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy hh.mm.ss.ffffff tt")
                End If
            End If

            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " grp_adm_user_id ", sortExpression)

        Try
            con.Open()
            query = " SELECT                                                                                                    " &
                    "   *                                                                                                       " &
                    " FROM (                                                                                                    " &
                    "        SELECT                                                                                             " &
                    "           q.*                                                                                             " &
                    "           , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                                             " &
                    "           , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                                                " &
                    "        FROM (                                                                                             " &
                    "               SELECT                                                                                      " &
                    "	                gad.grp_adm_rep_loc_id                                                                  " &
                    "	                , gad.grp_adm_user_id                                                                   " &
                    "	                , rl.rep_loc_id                                                                         " &
                    "	                , rl.rep_loc_code                                                                       " &
                    "	                , rl.description                                                                        " &
                    "               FROM                                                                                        " &
                    "               	group_admin_dept                gad                                                     " &
                    "               	JOIN reporting_locations        rl ON ( gad.rep_loc_id = rl.rep_loc_id  )               " &
                    "               WHERE                                                                                       " &
                    "               	gad.grp_adm_user_id = " & grp_admin_user_id &
                    "               ORDER BY                                                                                    " &
                    "               	rl.description                                                                          " &
                    "           ) q WHERE 1=1 " & l_filterExpression.ToUpper &
                    "   )                                                                                                       " &
                    " WHERE                                                                                                     " &
                    "       rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            If ds.Tables(0).Rows.Count > 0 Then
                For Each dr As DataRow In ds.Tables(0).Rows
                    GrpAdm = New GrpAdminDepartments
                    GrpAdm.Grp_Adm_Rep_Loc_Id = dr("grp_adm_rep_loc_id").ToString
                    GrpAdm.Grp_Adm_User_Id = dr("grp_adm_user_id").ToString
                    GrpAdm.rep_loc_id = dr("rep_loc_id").ToString
                    GrpAdm.rep_loc_code = dr("rep_loc_code").ToString
                    GrpAdm.description = dr("description").ToString
                    GrpAdm.RowCount = dr("rows_count").ToString
                    GrpAdm.ErrMsg = "SUCCESS"
                    GrpAdmList.Add(GrpAdm)
                Next
            End If
        Catch ex As Exception
            GrpAdm = New GrpAdminDepartments
            GrpAdm.ErrMsg = ex.Message.Replace("""", "'")
            GrpAdmList.Add(GrpAdm)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GrpAdmList
    End Function
    Public Class GrpAdminDepartments
        Private _Grp_Adm_Rep_Loc_Id As Int32
        Private _Grp_Adm_User_Id As Int32
        Private _rep_loc_id As String
        Private _rep_loc_code As String
        Private _description As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property Grp_Adm_Rep_Loc_Id() As Int32
            Get
                Return Me._Grp_Adm_Rep_Loc_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Grp_Adm_Rep_Loc_Id <> value Then
                    Me._Grp_Adm_Rep_Loc_Id = value
                End If
            End Set
        End Property
        Public Property Grp_Adm_User_Id() As Int32
            Get
                Return Me._Grp_Adm_User_Id
            End Get
            Set(ByVal value As Int32)
                If Me._Grp_Adm_User_Id <> value Then
                    Me._Grp_Adm_User_Id = value
                End If
            End Set
        End Property
        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property
        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property RowCount() As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    <WebMethod()>
    Public Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.NotIsEmpty
                filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                Exit Select
            Case GridKnownFunction.IsNull
                filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                Exit Select
            Case GridKnownFunction.NotIsNull
                filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                Exit Select
        End Select

        Return New String(filterExpressionVal)
    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBenReportingLocation(ByVal grp_adm_grp_id As String, ByVal grp_adm_usr_id As String, ByVal context As String)
        Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
        Dim cmd As New OracleCommand
        Dim BenRepLocation As New BenReportingLocationData
        Dim BenRepLocationList As New System.Collections.Generic.List(Of BenReportingLocationData)
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As String = String.Empty
        Dim dt As New DataTable
        Dim da As New OracleDataAdapter

        If HttpContext.Current.Session("username") Is Nothing Then
            BenRepLocation = New BenReportingLocationData
            BenRepLocation.description = "Session Expired"
            BenRepLocationList.Add(BenRepLocation)
            Return BenRepLocationList
        End If


        Dim query As String = "SELECT " &
                              "     LEVEL                       rep_loc_level                                                                                   " &
                              "     , rl.description            ben_rep_loc_desc                                                                                " &
                              "     , rl.rep_loc_code           rep_loc_code                                                                                    " &
                              "     , rl.description    	    description                                                                                     " &
                              "     , rl.rep_loc_id             rep_loc_id                                                                                      " &
                              "     , rl.parent_rep_loc_id      parent_rep_loc_id                                                                               " &
                              "     , DECODE(( SELECT COUNT (*) FROM reporting_locations WHERE parent_rep_loc_id = rl.rep_loc_id ) ,0,'N','Y')  parent_flag     " &
                              "FROM                                                                                                                             " &
                              "     reporting_locations 	    rl                                                                                              " &
                              "WHERE                                                                                                                            " &
                              "     rl.grp_id = :P_GRP_ID                                                                                                       " &
                              "     AND rl.billable_flag = 'Y'                                                                                                  " &
                              "     AND rl.client_dept_flag = 'N'                                                                                               " &
                              "     AND rl.rep_loc_id  NOT IN                                                                                                   " &
                              "    (                                                                                                                            " &
                              "     SELECT                                                                                                                      " &
                              "         gad.rep_loc_id                                                                                                          " &
                              "     FROM                                                                                                                        " &
                              "         group_admin_dept        gad                                                                                             " &
                              "     WHERE                                                                                                                       " &
                              "         gad.grp_adm_user_id = '" & grp_adm_usr_id & "'                                                                          " &
                              "   )                                                                                                                             " &
                              "     CONNECT BY PRIOR                                                                                                            " &
                              "     rl.rep_loc_id = rl.parent_rep_loc_id                                                                                        " &
                              "     START WITH                                                                                                                  " &
                              "     ( rl.parent_rep_loc_id IS NULL AND rl.billable_flag = 'Y' AND rl.client_dept_flag = 'N')                                    " &
                              "ORDER BY                                                                                                                         " &
                              "     rep_loc_level                                                                                                               " &
                              "     , ben_rep_loc_desc                                                                                                          " &
                              "     , rep_loc_code                                                                                                              "
        cmd = New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grp_adm_grp_id
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        Dim list = New List(Of BenReportingLocationData)()
        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                Dim obj As New BenReportingLocationData()
                obj.description = dtRow("description").ToString()
                obj.rep_loc_id = dtRow("rep_loc_id").ToString()
                obj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                obj.rep_loc_code = dtRow("rep_loc_code").ToString()
                obj.parent_flag = dtRow("parent_flag").ToString()
                list.Add(obj)
            Next
        Catch ex As Exception
            If CBool(con.State) Then
                da.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try

        Return list.ToArray()
    End Function
    Public Class BenReportingLocationData
        Private _Name As String
        Private _Value As String
        Private _ID As String
        Private _ParentID As String
        Private _ParentFlag As String
        Public Property description As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property rep_loc_code As String
            Get
                Return _Value
            End Get
            Set(ByVal value As String)
                If Me._Value <> value Then
                    Me._Value = value
                End If
            End Set
        End Property
        Public Property rep_loc_id As String
            Get
                Return _ID
            End Get
            Set(ByVal value As String)
                If Me._ID <> value Then
                    Me._ID = value
                End If
            End Set
        End Property
        Public Property parent_rep_loc_id As String
            Get
                Return _ParentID
            End Get
            Set(ByVal value As String)
                If Me._ParentID <> value Then
                    Me._ParentID = value
                End If
            End Set
        End Property
        Public Property parent_flag As String
            Get
                Return _ParentFlag
            End Get
            Set(ByVal value As String)
                If Me._ParentFlag <> value Then
                    Me._ParentFlag = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetClientReportingLocation(ByVal grp_adm_grp_id As String, ByVal grp_adm_usr_id As String, ByVal context As String)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim ClientReportingLocationObj As New ClientReportingLocationData()
        Dim ClientReportingLocationList = New List(Of ClientReportingLocationData)()

        If HttpContext.Current.Session("UserName") Is Nothing Then
            ClientReportingLocationObj = New ClientReportingLocationData()
            ClientReportingLocationObj.description = "Session Expired"
            ClientReportingLocationObj.rep_loc_id = "0"
            ClientReportingLocationList.Add(ClientReportingLocationObj)
        End If


        query = " SELECT 																							                                    " &
                "  	    rl.rep_loc_id  			    rep_loc_id   															                            " &
                " 	    , rl.rep_loc_code		    rep_loc_code 															                            " &
                " 	    , rl.parent_rep_loc_id	    parent_rep_loc_id             											                            " &
                " 	    , rl.description    		description           													                            " &
                " 	    , LEVEL             		rep_loc_level															                            " &
                "       , DECODE(( SELECT COUNT (*) FROM reporting_locations WHERE parent_rep_loc_id = rl.rep_loc_id ) ,0,'N','Y')  parent_flag         " &
                " FROM 																								                                    " &
                " 	    reporting_locations 	rl 																		                                " &
                " WHERE 																							                                    " &
                "	    rl.grp_id = :P_GRP_ID																			                                " &
                "       AND rl.client_dept_flag = 'Y'                                                                                                   " &
                "       AND rl.rep_loc_id  NOT IN                                                                                                       " &
                "       (                                                                                                                               " &
                "       SELECT                                                                                                                          " &
                "           gad.rep_loc_id                                                                                                              " &
                "       FROM                                                                                                                            " &
                "           group_admin_dept        gad                                                                                                 " &
                "       WHERE                                                                                                                           " &
                "           gad.grp_adm_user_id = '" & grp_adm_usr_id & "'                                                                              " &
                "       )                                                                                                                               " &
                "       CONNECT BY PRIOR 																					                            " &
                " 	    rl.rep_loc_id = rl.parent_rep_loc_id  															                                " &
                "       START WITH 																						                                " &
                "	    ( rl.parent_rep_loc_id IS NULL AND rl.client_dept_flag =  'Y'  ) 	                                                            " &
                " ORDER BY 																							                                    " &
                " 	    rep_loc_level 																					                                " &
                "	    , description																					                                "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grp_adm_grp_id
        Dim daBenCls As New OracleDataAdapter(cmd)
        Dim dtBenCls As New DataTable()
        ClientReportingLocationList = New List(Of ClientReportingLocationData)()
        Try

            con.Open()
            daBenCls.Fill(dtBenCls)

            For Each dtRow As DataRow In dtBenCls.Rows
                ClientReportingLocationObj = New ClientReportingLocationData()
                ClientReportingLocationObj.description = dtRow("description").ToString()
                ClientReportingLocationObj.rep_loc_id = dtRow("rep_loc_id").ToString()
                ClientReportingLocationObj.parent_rep_loc_id = dtRow("parent_rep_loc_id").ToString()
                ClientReportingLocationObj.rep_loc_code = dtRow("rep_loc_code").ToString()
                ClientReportingLocationList.Add(ClientReportingLocationObj)
            Next
        Catch ex As Exception
            ClientReportingLocationObj = New ClientReportingLocationData()
            ClientReportingLocationObj.description = "ERROR"
            ClientReportingLocationObj.rep_loc_id = "0"
            ClientReportingLocationList.Add(ClientReportingLocationObj)
        Finally
            dtBenCls.Dispose()
            daBenCls.Dispose()
            con.Close()
        End Try
        Return ClientReportingLocationList.ToArray()
    End Function
    Public Class ClientReportingLocationData
        Private _Name As String
        Private _Value As String
        Private _ID As String
        Private _ParentID As String
        Public Property description As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property rep_loc_code As String
            Get
                Return _Value
            End Get
            Set(ByVal value As String)
                If Me._Value <> value Then
                    Me._Value = value
                End If
            End Set
        End Property
        Public Property rep_loc_id As String
            Get
                Return _ID
            End Get
            Set(ByVal value As String)
                If Me._ID <> value Then
                    Me._ID = value
                End If
            End Set
        End Property
        Public Property parent_rep_loc_id As String
            Get
                Return _ParentID
            End Get
            Set(ByVal value As String)
                If Me._ParentID <> value Then
                    Me._ParentID = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)>
    Public Shared Function MngGrpAdmUsrDeptSave(ByVal mode As String, ByVal grp_adm_user_id As String, ByVal rep_loc_id As String, ByVal grp_adm_rep_loc_id As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim grp_adm_rep_loc, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            cmd = New OracleCommand("BACKST_PORT_USER_PKG.MNG_GROUP_ADMIN_DEPT", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_GRP_ADM_USER_ID", OracleType.Number, 10).Value = IIf(grp_adm_user_id <> "", grp_adm_user_id, DBNull.Value)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(rep_loc_id <> "", rep_loc_id, DBNull.Value)

            grp_adm_rep_loc = New OracleParameter("P_GRP_ADM_REP_LOC_ID", OracleType.Number, 10)
            grp_adm_rep_loc.Direction = Data.ParameterDirection.InputOutput
            If grp_adm_rep_loc_id = "" Then
                grp_adm_rep_loc.Value = DBNull.Value
            Else
                grp_adm_rep_loc.Value = grp_adm_rep_loc_id
            End If
            cmd.Parameters.Add(grp_adm_rep_loc)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = ErrMsg.Value.ToString + "|" + grp_adm_rep_loc.Value.ToString
            Else
                result = ErrMsg.Value.ToString + "|" + grp_adm_rep_loc.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetContactInfo(ByVal rtbEmailContact As String, ByVal ContactInfoFlag As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ContactInfo)
        Dim Contact_Info As New System.Collections.Generic.List(Of ContactInfo)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim filterExpressionVal As String
        Dim l_Contact_Info As New ContactInfo
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Contact_Info = New ContactInfo
            l_Contact_Info.ErrMsg = "Session Expired"
            Contact_Info.Add(l_Contact_Info)
            Return Contact_Info
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "username,first_name", sortExpressions)

        Try
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                       " FROM ( " &
                                                " SELECT " &
                                                    " pu.username  " &
                                                    "  , p.first_name" &
                                                    "  , p.name  last_name" &
                                                    "  , TO_CHAR(p.birth_date,'MM-dd-yyyy')	birth_date" &
                                                    "  , p.fid_ssn " &
                                                    "  , stu.student_id " &
                                                " FROM " &
                                                    "  tfa_contact_info         tci " &
                                                    "  JOIN portal_users 	    pu 	ON ( tci.port_user_id      = pu.port_user_id  )  " &
                                                    "  LEFT JOIN parties		p	ON ( pu.pty_id = p.pty_id )  " &
                                                    "  LEFT JOIN students		stu	ON ( pu.pty_id = stu.pty_id )  " &
                                                 " WHERE " &
                                                    " tci.contact_info  = '" & rtbEmailContact & "'" &
                                                    " AND tci.contact_type = '" & ContactInfoFlag & "'" &
                                                    " AND SYSDATE BETWEEN tci.effective_datetime and NVL(tci.termination_datetime,SYSDATE)  " &
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Contact_Info = New ContactInfo
                l_Contact_Info.username = dr("username").ToString
                l_Contact_Info.first_name = dr("first_name").ToString
                l_Contact_Info.last_name = dr("last_name").ToString
                l_Contact_Info.birth_date = dr("birth_date").ToString
                l_Contact_Info.fid_ssn = dr("fid_ssn").ToString
                l_Contact_Info.student_id = dr("student_id").ToString
                l_Contact_Info.RowCount = dr("rows_count").ToString
                l_Contact_Info.ErrMsg = "SUCCESS"
                Contact_Info.Add(l_Contact_Info)
            Next
        Catch ex As Exception
            l_Contact_Info = New ContactInfo
            l_Contact_Info.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Contact_Info.Add(l_Contact_Info)
        End Try
        Return Contact_Info
    End Function
    Public Class ContactInfo
        Private _username As String
        Private _first_name As String
        Private _last_name As String
        Private _birth_date As String
        Private _fid_ssn As String
        Private _student_id As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me.username <> value Then
                    Me._username = value
                End If
            End Set
        End Property
        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me.first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property
        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me.last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property
        Public Property birth_date() As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me.birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property
        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me.fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property student_id() As String
            Get
                Return Me._student_id
            End Get
            Set(ByVal value As String)
                If Me.student_id <> value Then
                    Me._student_id = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEmploymentRecInfo(ByVal rtbEmpUserName As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpressions As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of EmploymentRecInfo)
        Dim EmploymentRec_Info As New System.Collections.Generic.List(Of EmploymentRecInfo)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim filterExpressionVal As String
        Dim l_EmploymentRec_Info As New EmploymentRecInfo
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_EmploymentRec_Info = New EmploymentRecInfo
            l_EmploymentRec_Info.ErrMsg = "Session Expired"
            EmploymentRec_Info.Add(l_EmploymentRec_Info)
            Return EmploymentRec_Info
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpressions = "ORDER BY " & If(sortExpressions = String.Empty, "group_name", sortExpressions)

        Try
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & sortExpressions & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                       " FROM ( " &
                                                " SELECT " &
                                                    " g.grp_num  group_num" &
                                                    " , To_Char(gi.hire_date,'MM-dd-yyyy') hire_date " &
                                                    " , To_Char(gi.termination_date,'MM-dd-yyyy') termination_date" &
                                                    " , gi.cobra_flag	" &
                                                    " , g.name    group_name" &
                                                    " , stu.student_id " &
                                                    " , pu.username " &
                                                    " , p.fid_ssn " &
                                                " FROM " &
                                                    "  portal_users             pu " &
                                                    "  JOIN portal_user_apps    pua ON (pu.port_user_id = pua.port_user_id) " &
                                                    "  JOIN portal_applications pa  ON (pua.port_app_id = pa.port_app_id ) " &
                                                    "  LEFT JOIN group_insured  gi  ON ( pu.pty_id = gi.pty_id ) " &
                                                    "  LEFT JOIN parties        p   ON ( pu.pty_id = p.pty_id )  " &
                                                    "  LEFT JOIN groups         g   ON ( gi.grp_id = g.grp_id AND ( ( app_code = 'EMPLOYEE' AND g.corporate_flag = 'Y' ) OR (app_code = 'STUDENT' AND g.school_flag = 'Y') ))  " &
                                                    "  LEFT JOIN students       stu ON ( pu.pty_id = stu.pty_id  AND g.grp_id = stu.grp_id ) " &
                                                 " WHERE " &
                                                    " pu.username = '" & rtbEmpUserName & "'" &
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_EmploymentRec_Info = New EmploymentRecInfo
                l_EmploymentRec_Info.fid_ssn = dr("fid_ssn").ToString
                l_EmploymentRec_Info.group_num = dr("group_num").ToString
                l_EmploymentRec_Info.group_name = dr("group_name").ToString
                l_EmploymentRec_Info.hire_date = dr("hire_date").ToString
                l_EmploymentRec_Info.termination_date = dr("termination_date").ToString
                l_EmploymentRec_Info.cobra_flag = dr("cobra_flag").ToString
                l_EmploymentRec_Info.student_id = dr("student_id").ToString
                l_EmploymentRec_Info.RowCount = dr("rows_count").ToString
                l_EmploymentRec_Info.ErrMsg = "SUCCESS"
                EmploymentRec_Info.Add(l_EmploymentRec_Info)
            Next
        Catch ex As Exception
            l_EmploymentRec_Info = New EmploymentRecInfo
            l_EmploymentRec_Info.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EmploymentRec_Info.Add(l_EmploymentRec_Info)
        End Try
        Return EmploymentRec_Info
    End Function
    Public Class EmploymentRecInfo
        Private _fid_ssn As String
        Private _group_num As String
        Private _group_name As String
        Private _hire_date As String
        Private _termination_date As String
        Private _cobra_flag As String
        Private _student_id As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me.fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property group_num() As String
            Get
                Return Me._group_num
            End Get
            Set(ByVal value As String)
                If Me.group_num <> value Then
                    Me._group_num = value
                End If
            End Set
        End Property
        Public Property group_name() As String
            Get
                Return Me._group_name
            End Get
            Set(ByVal value As String)
                If Me.group_name <> value Then
                    Me._group_name = value
                End If
            End Set
        End Property
        Public Property hire_date() As String
            Get
                Return Me._hire_date
            End Get
            Set(ByVal value As String)
                If Me.hire_date <> value Then
                    Me._hire_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me.termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property cobra_flag() As String
            Get
                Return Me._cobra_flag
            End Get
            Set(ByVal value As String)
                If Me.cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property
        Public Property student_id() As String
            Get
                Return Me._student_id
            End Get
            Set(ByVal value As String)
                If Me.student_id <> value Then
                    Me._student_id = value
                End If
            End Set
        End Property
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me.RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetMenuTree(ByVal prtUserID As String, ByVal PortAppName As String, ByVal grpID As String) As List(Of MenuTree)
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim dataList As New List(Of MenuTree)()
        Dim GrpMenuTree As New System.Collections.Generic.List(Of MenuTree)
        Dim dsRepLoc As New DataSet()
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dtRepLoc As New DataTable()

        query = "   SELECT                                                                                              " &
                "          q.menu_desc        menu_desc  													            " &
                "          , q.menu_action    menu_action       														" &
                "          , q.menu_level     menu_level																" &
                "          , q.port_menu_id      																	    " &
                "          , q.parent_port_menu_id      																" &
                "          , q.disp_seq    																			    " &
                "          , q.menu_name  																			    " &
                "   FROM         																				        " &
                "            portal_menu_view q																	        " &
                "	WHERE                                   												            " &
                "           q.port_user_id = :P_PORT_USER_ID                                                            " &
                "           AND q.grp_id = :P_GRP_ID 																    " &
                "          AND q.application_name = :P_APPLICATION_NAME            										" &
                "	ORDER BY                                                                                            " &
                "            q.disp_seq                                                                                 "

        Try
            con.Open()
            Dim daRepLoc As New OracleDataAdapter()
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = IIf(prtUserID <> "", prtUserID, DBNull.Value)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grpID <> "", grpID, DBNull.Value)
            cmd.Parameters.Add("P_APPLICATION_NAME", OracleType.VarChar, 20).Value = IIf(PortAppName <> "", PortAppName, DBNull.Value)
            daRepLoc.SelectCommand = cmd
            daRepLoc.Fill(dsRepLoc)
            If dsRepLoc.Tables(0).Rows.Count > 0 Then
                For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                    Dim l_Menu As New MenuTree
                    l_Menu = New MenuTree
                    l_Menu.menu_desc = drRepLoc("menu_desc").ToString
                    l_Menu.port_menu_id = drRepLoc("port_menu_id")
                    l_Menu.parent_port_menu_id = drRepLoc("parent_port_menu_id").ToString
                    l_Menu.menu_name = drRepLoc("menu_name").ToString

                    l_Menu.ErrMsg = "SUCCESS"
                    GrpMenuTree.Add(l_Menu)
                Next
            Else
                Dim l_Menu As New MenuTree
                l_Menu.ErrMsg = "No Records Found."
                GrpMenuTree.Add(l_Menu)
            End If
        Catch ex As Exception
            Dim l_Menu As New MenuTree
            l_Menu.ErrMsg = ex.Message.ToString
            GrpMenuTree.Add(l_Menu)
        Finally
            dtRepLoc.Dispose()
            con.Close()
        End Try
        Return GrpMenuTree
    End Function

    Public Class MenuTree
        Private _menu_desc As String
        Private _port_menu_id As Int32
        Private _menu_name As String
        Private _parent_port_menu_id As String
        Private _rows_count As String
        Private _errMsg As String


        Public Property menu_desc() As String
            Get
                Return Me._menu_desc
            End Get
            Set(ByVal value As String)
                If Me._menu_desc <> value Then
                    Me._menu_desc = value
                End If
            End Set
        End Property

        Public Property port_menu_id() As Int32
            Get
                Return Me._port_menu_id
            End Get
            Set(ByVal value As Int32)
                If Me._port_menu_id <> value Then
                    Me._port_menu_id = value
                End If
            End Set
        End Property

        Public Property menu_name() As String
            Get
                Return Me._menu_name
            End Get
            Set(ByVal value As String)
                If Me._menu_name <> value Then
                    Me._menu_name = value
                End If
            End Set
        End Property

        Public Property parent_port_menu_id() As String
            Get
                Return Me._parent_port_menu_id
            End Get
            Set(ByVal value As String)
                If Me._parent_port_menu_id <> value Then
                    Me._parent_port_menu_id = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property


    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetWidgetTree(ByVal prtUserID As String, ByVal PortAppName As String, ByVal grpID As String) As List(Of WidgetTree)
        Dim query As String
        Dim l_sqlconnstr As New ConnString
        Dim dataList As New List(Of WidgetTree)()
        Dim GrpWidgetTree As New System.Collections.Generic.List(Of WidgetTree)
        Dim dsRepLoc As New DataSet()
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim dtRepLoc As New DataTable()

        query = "   SELECT                                                                                              " &
                "           x.wid_con_id				wid_con_id									                    " &
                "         , x.cont_desc      			cont_desc														" &
                "           , x.wid_item_id		        wid_item_id												        " &
                "            , x.item_desc     			item_desc														" &
                "   FROM         																				        " &
                "           TABLE ( CAST(widget_pkg.get_bind_items(:P_GRP_ID, :P_PORT_USER_ID                           " &
                "    , :P_PORT_SESSION_ID, :P_APPLICATION_NAME) AS wid_item_tab_type) )x 																	"


        Try
            con.Open()
            Dim daRepLoc As New OracleDataAdapter()
            Dim cmd As New OracleCommand(query, con)
            cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = IIf(prtUserID <> "", prtUserID, DBNull.Value)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(grpID <> "", grpID, DBNull.Value)
            cmd.Parameters.Add("P_APPLICATION_NAME", OracleType.VarChar, 20).Value = IIf(PortAppName <> "", PortAppName, DBNull.Value)
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            daRepLoc.SelectCommand = cmd
            daRepLoc.Fill(dsRepLoc)
            If dsRepLoc.Tables(0).Rows.Count > 0 Then
                For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                    Dim l_RepLoc As New WidgetTree
                    l_RepLoc = New WidgetTree
                    l_RepLoc.cont_desc = drRepLoc("cont_desc").ToString
                    l_RepLoc.wid_con_id = drRepLoc("wid_con_id")
                    l_RepLoc.wid_item_id = drRepLoc("wid_item_id")
                    l_RepLoc.item_desc = drRepLoc("item_desc").ToString

                    l_RepLoc.ErrMsg = "SUCCESS"
                    GrpWidgetTree.Add(l_RepLoc)
                Next
            Else
                Dim l_RepLoc As New WidgetTree
                l_RepLoc.ErrMsg = "No Records Found."
                GrpWidgetTree.Add(l_RepLoc)
            End If
        Catch ex As Exception
            Dim l_RepLoc As New WidgetTree
            l_RepLoc.ErrMsg = ex.Message.ToString
            GrpWidgetTree.Add(l_RepLoc)
        Finally
            dtRepLoc.Dispose()
            con.Close()
        End Try
        Return GrpWidgetTree
    End Function
    Public Class WidgetTree
        Private _cont_desc As String
        Private _wid_con_id As Int32
        Private _wid_item_id As Int32
        Private _item_desc As String
        Private _rows_count As String
        Private _errMsg As String


        Public Property cont_desc() As String
            Get
                Return Me._cont_desc
            End Get
            Set(ByVal value As String)
                If Me._cont_desc <> value Then
                    Me._cont_desc = value
                End If
            End Set
        End Property

        Public Property wid_item_id() As Int32
            Get
                Return Me._wid_item_id
            End Get
            Set(ByVal value As Int32)
                If Me._wid_item_id <> value Then
                    Me._wid_item_id = value
                End If
            End Set
        End Property
        Public Property wid_con_id() As Int32
            Get
                Return Me._wid_con_id
            End Get
            Set(ByVal value As Int32)
                If Me._wid_con_id <> value Then
                    Me._wid_con_id = value
                End If
            End Set
        End Property

        Public Property item_desc() As String
            Get
                Return Me._item_desc
            End Get
            Set(ByVal value As String)
                If Me._item_desc <> value Then
                    Me._item_desc = value
                End If
            End Set
        End Property



        Public Property RowCount() As String
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property


    End Class


End Class

