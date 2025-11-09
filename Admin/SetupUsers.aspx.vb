'=====================================================================================================================================================
'' Purpose : To get Admin/Setup Users

''   Who                           When                What  
'' ----------                   -----------           -------
''  Kavikumar                   10-Sep-2014           Initial
''
''  Saravanan Thangaraj         02-Nov-2015           implemented Show filter and Filter insensitive Implemented
''
''   Anandhi                    05-Feb-2015           Added active_flag="Y" in sdsPortalUser sqldatasource 
''
'' Kavikumar                    15-Feb-2015           Chaged Query not all values Binded. only based on user Grid filter Value 

'' Kavikumar                    07-Jul-2016          User Effdate Default sysdate and Insert Mode Create User click event User saved and User Credted
''                                                   Added Multi Roles Insert and Delete. 
''
'' Jeyashree                    29-Jul-2016          Fixed issue to create user while editing.

'' Surendar                     02-Sep-2016          Added a Unlock user button.
''
'' Surendar                     07-Feb-2017          Changed Unlock user button to Link Button in RadGrid(rgOrgusers).
''
'' Surendar                     20-Feb-2017          To get the datakey values while clicking the Drop User and Reset Pwd button.
''
'' Surendar                     20-Apr-2017          To remove the inactive user value on page load and added the alert message while in edit mode.
''
'' Surendar                     02-May-2017          Changed the rcbPortalUser active_flag value into grey enable.
''
''Surendar                      04-May-2017          Allow the active_flag value while initinsert for rcbPortalUser
''
'' M.Ushanandhini               16-May-2017          To remove the rebind in Insert_Update_Delete_orgUser function 
''
'' Divya S.R                    01-Apr-2020          Change the datatype of OracleParameter from 'Varchar' into 'Char' for OracleMigration.
''
'' Poorna K                     13-Apr-2020          To Change default password on creating password for new user or reset password for existing user.
''
'' Poorna K                     20-Apr-2020          To change users password based on server host.
''
'' Poorna K                     24-Apr-2020          Included spongebob0cld condition also to restrict password information based on server host.
''
'' Priyadharshini P             15-Nov-2021          Made query changes in DropUser() to delete user from user_roles.
''
'' Priyadharshini P             09-Dec-2021          Reverted the query to DropUser() from database.
''
'' Mahalakshmi C/Roselin        31-Aug-2023          Added Procedure CREATE_USER and DROP_USER for removing public synonyms.
''
'' Mahalakshmi C                15-Nov-2023          Added user_active_flag in btnCreateUser_Click for create a private  synonyms.
''
'' Sathesh Kumar K              17-Jun-2024          Reverted the last above two changes made by MahaLakshmi and made changes for granting back office user role and dropping user by Admin Team.
'' Thangadurai A
''
'' Sathesh Kumar K               21-Aug-2024         Reverted the changes made on 17-Jun-2024 and moved the code as on 15-Nov-2023
'' Thangadurai A
'======================================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class Admin_SetupUsers
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim ErrMsg, OrgUsrId As OracleParameter
    Dim l_errmsg As String = ""
    Dim orgName As String = ""
    Dim UserKey As String = ""
    Dim AddedRole As String = ""
    Dim serverHostName As String = ""
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If

        sdsOrgusers.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsRoles.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPortalUser.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsOrgname.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        lblError.Text = ""
        hfRoleInsert.Value = ""

        If Not Page.IsPostBack Then
            TryCast(rwRoles.Controls(0).FindControl("rgSaveRole"), RadGrid).DataSource = String.Empty
            TryCast(rwRoles.Controls(0).FindControl("rgSaveRole"), RadGrid).Rebind()
        End If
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

    Protected Sub rgOrgusers_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOrgusers.ItemCommand

        Dim username As String = ""
        Dim first_name As String = ""
        Dim middle_initial As String = ""
        Dim last_name As String = ""
        Dim memo As String = ""
        Dim name As String = ""
        Dim mode As String = ""
        Dim effcetive_date As String = ""
        Dim termination_date As String = ""
        Dim org_usr_id As String = ""
        Dim SSO_Active As String = ""
        Dim SSO_Key As String = ""
        Dim SSO_Port_User_id As String = ""
        Dim Query As String = ""
        Dim OrgQuery As String = ""
        Dim usercount As String = ""
        Dim Oracleusercount As String = ""
        Dim sysdate As DateTime
        Dim user_termination_date? As DateTime


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
                If e.CommandName = "PerformInsert" Then
                    org_usr_id = ""
                    username = TryCast(e.Item.FindControl("rtbUsername"), RadTextBox).Text
                    mode = "INSERT"
                End If
                If e.CommandName = "Update" Then
                    org_usr_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("org_usr_id")
                    username = TryCast(e.Item.FindControl("lblEditUser"), Label).Text
                    mode = "UPDATE"
                End If

                first_name = TryCast(e.Item.FindControl("rtbFirstName"), RadTextBox).Text
                last_name = TryCast(e.Item.FindControl("rtbLastName"), RadTextBox).Text
                middle_initial = TryCast(e.Item.FindControl("rtbMI"), RadTextBox).Text
                name = TryCast(e.Item.FindControl("rcbOrgname"), RadComboBox).SelectedValue
                effcetive_date = TryCast(e.Item.FindControl("rdpEffdate"), RadDatePicker).SelectedDate.ToString
                termination_date = TryCast(e.Item.FindControl("rdpTermdate"), RadDatePicker).SelectedDate.ToString
                user_termination_date = TryCast(e.Item.FindControl("rdpTermdate"), RadDatePicker).SelectedDate

                memo = TryCast(e.Item.FindControl("rtbComment"), RadTextBox).Text
                SSO_Active = If(TryCast(e.Item.FindControl("cbSSO"), CheckBox).Checked, "Y", "N")
                SSO_Port_User_id = TryCast(e.Item.FindControl("rcbPortalUser"), RadComboBox).SelectedValue.ToString
            End If
            If e.CommandName = "Delete" Then
                org_usr_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("org_usr_id")
                username = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OrgUserName")
                mode = "DELETE"
            End If

            Insert_Update_Delete_orgUser(org_usr_id, username, first_name, middle_initial, last_name, name, effcetive_date, termination_date, memo, mode, SSO_Active, SSO_Port_User_id)

            If mode = "UPDATE" Then
                sysdate = DateTime.Now
                Try
                    OrgQuery = " SELECT " &
                                           " COUNT(*) " &
                                       " FROM " &
                                           " dba_users   " &
                                       " WHERE " &
                                          " username  = '" & username & "'"
                    con.Open()
                    cmd = New OracleCommand(OrgQuery, con)
                    If cmd.ExecuteScalar IsNot Nothing Then
                        Oracleusercount = cmd.ExecuteScalar.ToString
                    End If
                    If Oracleusercount = 1 Then
                        Query = " SELECT " &
                                           " COUNT(*) " &
                                       " FROM " &
                                           " DBA_ROLE_PRIVS  " &
                                       " WHERE " &
                                          " GRANTEE = '" & username & "'" &
                                          " AND GRANTED_ROLE ='BACKOFFICE_USERS' "


                        cmd = New OracleCommand(Query, con)
                        If cmd.ExecuteScalar IsNot Nothing Then
                            usercount = cmd.ExecuteScalar.ToString
                        End If
                        If usercount = 0 AndAlso (user_termination_date Is Nothing OrElse sysdate <= user_termination_date) Then
                            cmd = New OracleCommand("ADMIN_SCR_PKG.CREATE_USER", con)
                            cmd.CommandType = Data.CommandType.StoredProcedure
                            cmd.Parameters.Add("P_USERNAME", OracleType.VarChar, 40).Value = username
                            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 500)
                            ErrMsg.Direction = ParameterDirection.Output
                            cmd.Parameters.Add(ErrMsg)
                            cmd.ExecuteNonQuery()
                        End If
                    End If
                Catch ex As Exception
                    lblError.Text = "Problem in Loading User Name. Please contact Administrator"
                End Try
                cmd.Dispose()
                con.Close()
            End If

            If mode = "INSERT" Or memo = "UPDATE" Then
                'If l_errmsg = "DUP_EXISTS" Then
                '    ' e.Canceled = True
                '    ' rgOrgusers.MasterTableView.IsItemInserted = True
                'End If
            End If
        End If

        If e.CommandName = "RowClick" Then
            rgRoles.Rebind()
        End If


        If e.CommandName = "RebindGrid" Then
            rgOrgusers.Rebind()
        End If

        If e.CommandName = "Unlock" Then
            Dim SelUserName = rgOrgusers.MasterTableView.DataKeyValues(e.Item.ItemIndex)("OrgUserName")
            Try
                con.Open()
                cmd = New OracleCommand("ALTER USER " & SelUserName & " ACCOUNT UNLOCK", con)
                cmd.ExecuteNonQuery()
                ramSetupuser.Alert("User " & SelUserName & " unlocked successfully")
                rgOrgusers.Rebind()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If e.CommandName = "ShowFilter" Then
            rgOrgusers.AllowFilteringByColumn = True
            TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).CommandName = "RemoveFilter"
            rgOrgusers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOrgusers.AllowFilteringByColumn = False
            TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).CommandName = "ShowFilter"
            sdsOrgusers.SelectParameters("P_RUN_QUERY").DefaultValue = "N"
            UsersClearFilter(rgOrgusers)
            rgOrgusers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            UsersClearFilter(rgOrgusers)
            rgOrgusers.AllowFilteringByColumn = True
            sdsOrgusers.SelectParameters("P_RUN_QUERY").DefaultValue = "N"
            rgOrgusers.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                UserKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("org_usr_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Then
            UserKey = ""
        End If

        If e.CommandName = "Filter" Or e.CommandName = "InitInsert" Then
            hfInsertuser.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            sdsPortalUser.SelectCommand = " SELECT " &
                                            " pu.port_user_id " &
                                            " , pu.username " &
                                            " , pu.active_flag " &
                                        " FROM " &
                                            " portal_users pu " &
                                        " WHERE " &
                                           " pu.internal_user = 'Y' " &
                                           " AND pu.active_flag = 'Y' " &
                                        " ORDER BY " &
                                           " pu.username "
            sdsPortalUser.DataBind()
            rgOrgusers.AllowFilteringByColumn = False
            UsersClearFilter(rgOrgusers)
            rgOrgusers.Rebind()
        ElseIf e.CommandName = "Edit" Then
            sdsPortalUser.SelectCommand = " SELECT " &
                                            " pu.port_user_id " &
                                            " , pu.username " &
                                            " , pu.active_flag " &
                                        " FROM " &
                                            " portal_users pu " &
                                        " WHERE " &
                                           " pu.internal_user = 'Y' " &
                                        " ORDER BY " &
                                           " pu.username "
            sdsPortalUser.DataBind()
            rgOrgusers.Rebind()
        ElseIf e.CommandName = "PerformInsert" Or e.CommandName = "Cancel" Then
            rgOrgusers.AllowFilteringByColumn = True
        End If
    End Sub
    Protected Sub UsersClearFilter(filtergrid As RadGrid)
        For Each AddressCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AddressCol Is GridTemplateColumn Then
                Dim AddressClmn As GridTemplateColumn = TryCast(AddressCol, GridTemplateColumn)
                AddressClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub btnHidden_Click(sender As Object, e As System.EventArgs) Handles btnHidden.Click
        If cbSetupuser.Checked = True Then
            sdsOrgusers.SelectParameters("P_SHOW_IN_ACTIVE").DefaultValue = "Y"
        Else
            sdsOrgusers.SelectParameters("P_SHOW_IN_ACTIVE").DefaultValue = "N"
        End If
        rgOrgusers.Rebind()
    End Sub

    Protected Sub rgOrgusers_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgOrgusers.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim lnklock As LinkButton = TryCast(e.Item.FindControl("lnklock"), LinkButton)
            lnklock.OnClientClick = String.Format("return lnklock_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            If rgOrgusers.EditIndexes.Count > 0 Or rgOrgusers.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If e.Item.IsInEditMode = False And e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim is_user_locked As String = DataBinder.Eval(e.Item.DataItem, "is_user_locked").ToString
                    If is_user_locked = "Y" Then
                        lnklock.Visible = True
                    Else
                        lnklock.Visible = False
                    End If
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsbtn.Text = "Edit User : " + DataBinder.Eval(e.Item.DataItem, "OrgUserName").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lblUsername As String = TryCast(dataitem.FindControl("lblUsername"), Label).Text
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = "javaScript:if(confirm('Are you sure want to delete the User - " + lblUsername + "?')){ document.getElementById('lblDropUser').innerHTML='Please wait while the drop user is being processed...' };"
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkUserFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkUsersClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Add User"
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOrgusers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("EFFECTIVE_DATE").FindControl("rdpEffdate"), RadDatePicker).SelectedDate = Date.Now
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 11
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOrgusers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 11
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Public Sub Insert_Update_Delete_orgUser(ByVal org_usr_id As String, ByVal username As String, ByVal first_name As String, ByVal middle_initial As String, ByVal last_name As String, ByVal name As String,
                                            ByVal effective_date As String, ByVal termination_date As String, ByVal memo As String, ByVal mode As String, ByVal SSO_Active As String, ByVal SSO_Port_user_id As String)
        Try

            con.Open()
            cmd = New OracleCommand("backstage_pkg.manage_org_users", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            OrgUsrId = New OracleParameter("P_ORG_USR_ID", OracleType.Char, 20)
            OrgUsrId.Direction = ParameterDirection.InputOutput

            If mode = "INSERT" Then
                OrgUsrId.Value = DBNull.Value
            Else
                OrgUsrId.Value = org_usr_id
            End If
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            cmd.Parameters.Add("P_USERNAME", OracleType.VarChar, 40).Value = username
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = first_name
            cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = last_name
            cmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 40).Value = middle_initial
            If effective_date = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(effective_date)
            End If

            If (termination_date = "") Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = CDate(termination_date)
            End If
            cmd.Parameters.Add("P_ORG_ID", OracleType.VarChar, 40).Value = name
            cmd.Parameters.Add("P_SSO_ACTIVE_FLAG", OracleType.VarChar).Value = SSO_Active

            cmd.Parameters.Add("P_SSO_PORT_USER_ID", OracleType.VarChar, 10).Value = IIf(SSO_Port_user_id.ToString = "", DBNull.Value, SSO_Port_user_id)


            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 80).Value = memo



            cmd.Parameters.Add(OrgUsrId)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            OrgUsrId.Value = OrgUsrId.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

        Catch ex As Exception
            If mode = "INSERT" Or mode = "UPDATE" Then
                lblError.Text = "Problem in saving users. Please contact Administrator."
            ElseIf mode = "DELETE" Then
                lblError.Text = "Problem in deleting users. Please contact Administrator."
            End If
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
            If ErrMsg.Value <> "SUCCESS" Then
                l_errmsg = ErrMsg.Value

                If ErrMsg.Value = "DUP_EXISTS" Then
                    ramSetupuser.Alert("User already exists")

                Else
                    ramSetupuser.Alert(ErrMsg.Value.ToString())
                    'If mode = "INSERT" Or mode = "UPDATE" Then
                    '    lblError.Text = "Problem in saving users. Please contact Administrator."
                    'ElseIf mode = "DELETE" Then
                    '    lblError.Text = "Problem in deleting users. Please contact Administrator."
                    'End If
                End If
            Else
                If mode = "DELETE" Then
                    DropUser(username, "N")
                End If
                hfInsertuser.Value = OrgUsrId.Value
                UserKey = OrgUsrId.Value
                rgOrgusers.MasterTableView.IsItemInserted = False
                ' rgOrgusers.Rebind()
            End If
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function ValidateUser(ByVal Username As String) As String
        Dim UserQuery As String = ""
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim count As String = ""
        Dim Result As String = ""

        Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            Con.Open()
            UserQuery = "SELECT COUNT(*) FROM ORGANIZATION_USERS WHERE  TRIM(UPPER(username))=  '" & Username.Trim.ToUpper & "'"
            Cmd = New OracleCommand(UserQuery, Con)
            count = Cmd.ExecuteScalar()

            If count = 0 Then
                Result = "SUCCESS" + "|" + "0"
            Else
                Result = "ERROR" + "|" + "DUP_EXISTS"
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message
        End Try
        Return Result
    End Function

    Protected Sub btnCreateUser_Click(sender As Object, e As System.EventArgs) Handles btnCreateUser.Click

        Dim UserName As String = ""
        Dim SelUserName As String = ""
        Dim result As String = ""
        Dim dr As OracleDataReader
        Dim user_active_flag As String = ""

        If rgOrgusers.SelectedValue.ToString <> "" Then
            Try
                con.Open()

                SelUserName = rgOrgusers.MasterTableView.DataKeyValues(rgOrgusers.SelectedItems(0).ItemIndex)("OrgUserName").ToString

                Dim SQuery As String = "Select USERNAME from ALL_USERS where USERNAME ='" & SelUserName & "'"
                cmd = New OracleCommand(SQuery, con)
                UserName = cmd.ExecuteScalar

                If UserName = "" Then
                    Try
                        Dim OrgQuery As String = " SELECT CASE WHEN  effective_date <= NVL(termination_date,effective_date) AND SYSDATE <= NVL(termination_date,SYSDATE) THEN 'Y' ELSE 'N' End   user_active_flag FROM organization_users WHERE USERNAME ='" & SelUserName & "'"
                        cmd = New OracleCommand(OrgQuery, con)
                        dr = cmd.ExecuteReader

                        If dr.HasRows Then
                            While dr.Read()
                                user_active_flag = dr("user_active_flag").ToString
                            End While
                        End If
                    Catch ex As Exception
                        result = "Problem in loading user active flag. Please contact Administrator."
                    End Try

                    If user_active_flag = "Y" Then
                        Dim pass_word As String = "NewUser$#1234"
                        serverHostName = GetServerHostName()
                        If serverHostName = "ecspprod2" Then
                            pass_word = "NewUser$#1234"
                        End If
                        cmd = New OracleCommand("CREATE USER " & SelUserName &
                                            " IDENTIFIED BY  " & pass_word &
                                            " Default TABLESPACE USERS ", con)
                        cmd.ExecuteNonQuery()
                        cmd.Dispose()

                        cmd = New OracleCommand("GRANT CONNECT To " & SelUserName & " ", con)
                        cmd.ExecuteNonQuery()
                        cmd.Dispose()

                        cmd = New OracleCommand("ADMIN_SCR_PKG.CREATE_USER", con)
                        cmd.CommandType = Data.CommandType.StoredProcedure
                        cmd.Parameters.Add("P_USERNAME", OracleType.VarChar, 40).Value = SelUserName
                        ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
                        ErrMsg.Direction = ParameterDirection.Output
                        cmd.Parameters.Add(ErrMsg)
                        cmd.ExecuteNonQuery()
                        ErrMsg.Value = ErrMsg.Value.ToString().Trim()

                        If ErrMsg.Value = "SUCCESS" Then
                            ramSetupuser.Alert("User " & SelUserName & " created sucessfully And password Is " & pass_word)
                        End If
                    Else
                        ramSetupuser.Alert("User " & SelUserName & " Is inactive.Please check the effective And termination Date.")
                    End If
                    con.Close()
                    lblCreateUser.Text = ""

                Else
                    lblCreateUser.Text = ""
                    ramSetupuser.Alert("User " & SelUserName & " already exists")

                End If
            Catch ex As Exception
                ramSetupuser.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Public Sub rbResetPWD_Click(sender As Object, e As System.EventArgs) Handles rbReSetPwd.Click
        Try
            con.Open()
            Dim UserName As String = ""
            Dim selUserName As String = rgOrgusers.MasterTableView.DataKeyValues(rgOrgusers.SelectedItems(0).ItemIndex)("OrgUserName").ToString
            Dim sQuery As String = "Select USERNAME from ALL_USERS where USERNAME = '" & selUserName & "'"
            cmd = New OracleCommand(sQuery, con)
            UserName = cmd.ExecuteScalar
            If UserName = "" Then
                ramSetupuser.Alert("User " & selUserName & " does not exist. Please Create user")
            Else
                Dim pass_word As String = "InpowerIQ123#"
                serverHostName = GetServerHostName()
                'If serverHostName = "_YourHostName" Then
                '    pass_word = "_YourNewUserDefaultPassword"
                'End If
                cmd = New OracleCommand("ALTER USER " & selUserName &
                                         " IDENTIFIED BY  " & pass_word, con)
                cmd.ExecuteNonQuery()
                cmd.Dispose()
                con.Close()
                ramSetupuser.Alert("User " & selUserName & " password is reset to " & pass_word)
            End If
        Catch ex As Exception
            ramSetupuser.Alert(ex.Message)
        Finally
            con.Dispose()
            con.Close()
        End Try

    End Sub

    Public Sub rbDropUser_Click(sender As Object, e As System.EventArgs) Handles rbdropUser.Click
        Dim UserName As String = ""

        Dim selUserName As String = rgOrgusers.MasterTableView.DataKeyValues(rgOrgusers.SelectedItems(0).ItemIndex)("OrgUserName").ToString
        DropUser(selUserName, "Y")
    End Sub

    Protected Sub DropUser(ByRef selUserName As String, ByVal FailureAlert As String)
        Try
            con.Open()
            Dim UserName As String = ""
            Dim sQuery As String = "Select USERNAME from ALL_USERS where USERNAME = '" & selUserName & "'"
            cmd = New OracleCommand(sQuery, con)
            UserName = cmd.ExecuteScalar
            If UserName = "" Then
                If FailureAlert = "Y" Then
                    ramSetupuser.Alert("User " & selUserName & " does not exist in the database")
                    lblDropUser.Text = ""
                End If
            Else
                Dim query = " DECLARE " &
                               "  l_org_usr_id        NUMBER ;   " &
                               "  l_err_point         NUMBER:=0 ;  " &
                            " BEGIN " &
                                " l_err_point := 1 ; " &
                                        " SELECT org_usr_id INTO l_org_usr_id FROM organization_users WHERE username = :P_USERNAME ; " &
                                " l_err_point := 2 ;  " &
                                        " DELETE FROM user_roles WHERE org_usr_id = l_org_usr_id ;  " &
                                        " COMMIT ; " &
                             " :P_MESSAGE := 'SUCCESS' ;  " &
                            " EXCEPTION " &
                               " WHEN OTHERS THEN  " &
                               " :P_MESSAGE := 'Error in deleting Organization Users in ' || l_err_point || ' - ' || SQLERRM;   " &
                               "  ROLLBACK;  " &
                           "  END ; "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_USERNAME", OracleType.VarChar, 40).Value = selUserName
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                cmd.Dispose()
                con.Close()
                DropUsername(selUserName)
                ramSetupuser.Alert("User " & selUserName & " dropped successfully")
                lblDropUser.Text = ""
                rgRoles.Rebind()
            End If
        Catch ex As Exception
            ramSetupuser.Alert(ex.Message)

        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub DropUsername(ByRef selUserName As String)
        con.Open()
        Dim cmd As OracleCommand
        Try
            cmd = New OracleCommand("ADMIN_SCR_PKG.DROP_USER", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_USER", OracleType.VarChar, 40).Value = selUserName
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgOrgusers.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgusers.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgusers.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgusers.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgusers.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgOrgusers.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgOrgusers.Columns(7).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgusers.Columns(8).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgusers.Columns(9).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgOrgusers.Columns(10).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgRoles.Columns(0).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        If hfInsertuser.Value <> "" Then
            sdsOrgusers.SelectParameters("P_RUN_QUERY").DefaultValue = "Y"
            sdsOrgusers.SelectParameters("P_ORG_USR_ID").DefaultValue = hfInsertuser.Value
            If rgOrgusers.MasterTableView.Items.Count = 0 Then
                rgOrgusers.Rebind()
            End If
        Else
            sdsOrgusers.SelectParameters("P_ORG_USR_ID").DefaultValue = "0"
            If rgOrgusers.MasterTableView.FilterExpression <> "" Then
                sdsOrgusers.SelectParameters("P_RUN_QUERY").DefaultValue = "Y"
                If rgOrgusers.MasterTableView.Items.Count = 0 Then
                    rgOrgusers.Rebind()
                End If
            Else
                sdsOrgusers.SelectParameters("P_RUN_QUERY").DefaultValue = "N"
            End If
        End If

    End Sub

    Protected Sub rgOrgusers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOrgusers.PreRender

        If UserKey = "" Then
            If rgOrgusers.MasterTableView.Items.Count <> 0 And rgOrgusers.SelectedIndexes.Count = 0 And rgOrgusers.EditIndexes.Count = 0 And Not rgOrgusers.MasterTableView.IsItemInserted Then
                rgOrgusers.SelectedIndexes.Add(0)
                rgOrgusers.MasterTableView.Items(0).Selected = True
                rgOrgusers.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If

        Else
            If rgOrgusers.MasterTableView.FindItemByKeyValue("org_usr_id", Convert.ToDecimal(UserKey)) IsNot Nothing Then
                rgOrgusers.MasterTableView.FindItemByKeyValue("org_usr_id", Convert.ToDecimal(UserKey)).Selected = True
                rgOrgusers.MasterTableView.FindItemByKeyValue("org_usr_id", Convert.ToDecimal(UserKey)).FireCommandEvent("RowClick", "")
            End If
        End If


        If rgOrgusers.EditIndexes.Count = 1 Or rgOrgusers.MasterTableView.IsItemInserted Then
            rgOrgusers.ClientSettings.Selecting.AllowRowSelect = False
            rgOrgusers.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgOrgusers.ClientSettings.Selecting.AllowRowSelect = True
            rgOrgusers.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgOrgusers.MasterTableView.IsItemInserted Or rgOrgusers.MasterTableView.Items.Count = 0 Then
            rgRoles.Rebind()
        End If


        If rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgOrgusers.AllowFilteringByColumn Then
                TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgOrgusers.AllowFilteringByColumn Then
                TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUsersClearFilter"), LinkButton).Visible = False
                TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUserFilter"), LinkButton).Text = "Show Filter"
            End If
        End If

    End Sub

    Protected Sub rcbPortalUser_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs)
        If Not e.Item Is Nothing Then
            If e.Item.DataItem("active_flag") = "N" And e.Item.Value <> "Select" Then
                e.Item.Enabled = False
            End If
        End If
    End Sub

    Protected Sub rgRoles_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRoles.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgRoles.AllowFilteringByColumn = True
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRoles.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRoles.AllowFilteringByColumn = False
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).CommandName = "ShowFilter"
            UsersClearFilter(rgRoles)
            rgRoles.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            UsersClearFilter(rgRoles)
            rgRoles.Rebind()
        End If
    End Sub

    Protected Sub rgRoles_PreRender(sender As Object, e As System.EventArgs) Handles rgRoles.PreRender
        If AddedRole = "" Then
            If rgRoles.MasterTableView.Items.Count <> 0 And rgRoles.SelectedIndexes.Count = 0 And Not rgRoles.MasterTableView.IsItemInserted Then
                rgRoles.SelectedIndexes.Add(0)
                rgRoles.MasterTableView.Items(0).Selected = True
                ''   rgRoles.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRoles.MasterTableView.FindItemByKeyValue("GRANTED_ROLE", (AddedRole)) IsNot Nothing Then
                rgRoles.MasterTableView.FindItemByKeyValue("GRANTED_ROLE", (AddedRole)).Selected = True
                ''    rgRoles.MasterTableView.FindItemByKeyValue("GRANTED_ROLE", (AddedRole)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgRoles.AllowFilteringByColumn Then
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRoles.AllowFilteringByColumn Then
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRoles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRoleClearFilter"), LinkButton).Visible = False
        End If
    End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUserRole(ByVal SortExpression As String, ByVal SelUserName As String) As System.Collections.Generic.IList(Of GetRoles)
        Dim l_SqlConnstr As New ConnString
        Dim Con As New OracleConnection
        Dim Cmd As New OracleCommand
        Dim GetRoles As New System.Collections.Generic.List(Of GetRoles)
        Dim daSaveRole As New OracleDataAdapter
        Dim dsSaveRole As New DataSet
        Dim RoleS As New GetRoles
        Dim RoleQuery As String = ""

        Try
            Con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            SortExpression = " ORDER BY " & If(SortExpression = String.Empty, "granted_role DESC,role ASC", SortExpression)
            Con.Open()
            RoleQuery = String.Format(" SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & SortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                                         " SELECT  " &
                                                                                    " dr.role " &
                                                                                    " , NVL2(drp.granted_role, 'TRUE', 'FALSE' )  granted_role" &
                                                                        " FROM " &
                                                                                " dba_roles     dr" &
                                                                                " LEFT JOIN dba_role_privs     drp ON (drp.granted_role = dr.role AND drp.grantee = '" & SelUserName & "') " &
                                                                        " WHERE " &
                                                                                "   dr.role LIKE 'ECS_%' " &
                                                                                 " ) q  " &
                                                                        " ) ")

            Cmd = New OracleCommand(RoleQuery, Con)
            daSaveRole.SelectCommand = Cmd
            daSaveRole.Fill(dsSaveRole)

            For Each drRoles As DataRow In dsSaveRole.Tables(0).Rows
                Dim l_Role = New GetRoles
                l_Role.role = drRoles("role").ToString
                l_Role.RoleValue = drRoles("granted_role").ToString
                l_Role.ErrMsg = "SUCCESS"
                l_Role.RowCount = dsSaveRole.Tables(0).Rows.Count
                GetRoles.Add(l_Role)
            Next

        Catch ex As Exception
            Dim l_Role = New GetRoles
            l_Role.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GetRoles.Add(l_Role)
        Finally
            Con.Close()
            Cmd.Dispose()
        End Try

        Return GetRoles
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ModifyRoles(ByVal SelRoles As String, ByVal UserName As String) As String
        Dim MultiRoleQuery As String = ""
        Dim ErrMsg As OracleParameter
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim Result As String = ""
        Dim RevokeAllRole As String = "N"
        If SelRoles = "" Then
            SelRoles = "'TO_SELECT_ALL_ECS_ROLES'"
            RevokeAllRole = "Y"
        End If
        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            MultiRoleQuery = " DECLARE " &
                                        " l_count     NUMBER ;  " &
                             " BEGIN  " &
                                        " IF '" & RevokeAllRole & "' = 'N' THEN " &
                                            " SELECT COUNT(*) INTO l_count FROM dba_roles WHERE role NOT IN (" & SelRoles & ") ;  " &
                                            " IF l_count > 0 THEN  " &
                                                    " :P_MESSAGE := 'INVALID ROLE EXISTS' ;  " &
                                            " END IF ; " &
                                            " /* Grant multi role */ " &
                                            " FOR grant_rec IN (SELECT role FROM dba_roles WHERE role IN (" & SelRoles & ")) " &
                                            " LOOP " &
                                                " SELECT " &
                                                    " COUNT(*) " &
                                                " INTO  " &
                                                    " l_count " &
                                                " FROM " &
                                                    " dba_role_privs " &
                                                " WHERE " &
                                                    " grantee = :P_GRANTEE " &
                                                    " AND granted_role = grant_rec.role ; " &
                                                " IF l_count = 0 THEN  " &
                                                   "  EXECUTE IMMEDIATE 'GRANT ' || grant_rec.role || ' TO ' || :P_GRANTEE ; " &
                                                " END IF ; " &
                                            " END LOOP ; " &
                                        " END IF ; " &
                                        " /* revoke multi role */ " &
                                        " FOR revoke_rec IN  " &
                                        " ( " &
                                            " SELECT  " &
                                                        " granted_role role " &
                                            " FROM  " &
                                                        " dba_role_privs " &
                                            " WHERE  " &
                                                        " grantee = :P_GRANTEE  " &
                                                        " AND granted_role NOT IN (" & SelRoles & ") " &
                                                        " AND granted_role LIKE ('ECS_%') " &
                                        " ) " &
                                        " LOOP " &
                                            " EXECUTE IMMEDIATE 'REVOKE ' || revoke_rec.role || ' FROM ' || :P_GRANTEE ; " &
                                        " END LOOP ; " &
                                        " :P_MESSAGE := 'SUCCESS'; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                           "  :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ;  " &
                             " END ;  "
            Cmd = New OracleCommand(MultiRoleQuery, Con)
            Cmd.CommandType = Data.CommandType.Text
            Cmd.Parameters.Add("P_GRANTEE", OracleType.VarChar).Value = UserName
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + UserName
            Else
                Result = "ERROR" + "|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")

        Finally
            Con.Close()
            Cmd.Dispose()
        End Try
        Return Result
    End Function

    Protected Sub btnSample_Click(sender As Object, e As System.EventArgs) Handles btnSample.Click
        rgRoles.Rebind()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function VerifyUser(ByVal username As String) As String
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim Result As String = ""

        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            Dim SQuery As String = "Select USERNAME from ALL_USERS where USERNAME ='" & username & "'"
            Cmd = New OracleCommand(SQuery, Con)
            If Cmd.ExecuteScalar() IsNot Nothing Then
                Result = "SUCCESS" + "|" + Cmd.ExecuteScalar().ToString
            Else
                Result = "ERROR" + "|" + "NO_USER"
            End If
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message

        Finally
            Cmd.Dispose()
            Con.Close()
        End Try

        Return Result

    End Function
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub


    Protected Sub btnInsertCrtUser_Click(sender As Object, e As System.EventArgs) Handles btnInsertCrtUser.Click
        Dim cmditem As GridCommandItem = DirectCast(rgOrgusers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim editItem As GridEditableItem = DirectCast(rgOrgusers.MasterTableView.GetInsertItem(), GridEditableItem)
        '    Dim rtbUsername As RadTextBox = TryCast(editItem.FindControl("rtbUsername"), RadTextBox)

        Dim username As String = ""
        Dim first_name As String = ""
        Dim middle_initial As String = ""
        Dim last_name As String = ""
        Dim memo As String = ""
        Dim name As String = ""
        Dim mode As String = ""
        Dim effcetive_date As String = ""
        Dim termination_date As String = ""
        Dim org_usr_id As String = ""
        Dim SSO_Active As String = ""
        Dim SSO_Key As String = ""
        Dim SSO_Port_User_id As String = ""

        org_usr_id = ""
        mode = "INSERT"
        username = TryCast(editItem.FindControl("rtbUsername"), RadTextBox).Text

        first_name = TryCast(editItem.FindControl("rtbFirstName"), RadTextBox).Text
        last_name = TryCast(editItem.FindControl("rtbLastName"), RadTextBox).Text
        middle_initial = TryCast(editItem.FindControl("rtbMI"), RadTextBox).Text
        name = TryCast(editItem.FindControl("rcbOrgname"), RadComboBox).SelectedValue
        effcetive_date = TryCast(editItem.FindControl("rdpEffdate"), RadDatePicker).SelectedDate.ToString
        termination_date = TryCast(editItem.FindControl("rdpTermdate"), RadDatePicker).SelectedDate.ToString
        memo = TryCast(editItem.FindControl("rtbComment"), RadTextBox).Text
        SSO_Active = If(TryCast(editItem.FindControl("cbSSO"), CheckBox).Checked, "Y", "N")
        SSO_Port_User_id = TryCast(editItem.FindControl("rcbPortalUser"), RadComboBox).SelectedValue.ToString

        InsertAndCreate(org_usr_id, username, first_name, middle_initial, last_name, name, effcetive_date, termination_date, memo, mode, SSO_Active, SSO_Port_User_id)

    End Sub

    Public Sub InsertAndCreate(ByVal org_usr_id As String, ByVal username As String, ByVal first_name As String, ByVal middle_initial As String, ByVal last_name As String, ByVal name As String,
                                            ByVal effective_date As String, ByVal termination_date As String, ByVal memo As String, ByVal mode As String, ByVal SSO_Active As String, ByVal SSO_Port_user_id As String)

        Dim CurrentUser As String = username

        Try
            con.Open()
            cmd = New OracleCommand("backstage_pkg.manage_org_users", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            OrgUsrId = New OracleParameter("P_ORG_USR_ID", OracleType.Char, 20)
            OrgUsrId.Direction = ParameterDirection.InputOutput

            If mode = "INSERT" Then
                OrgUsrId.Value = DBNull.Value
            Else
                OrgUsrId.Value = org_usr_id
            End If
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            cmd.Parameters.Add("P_USERNAME", OracleType.VarChar, 40).Value = username.Trim.ToUpper
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = first_name
            cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = last_name
            cmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 40).Value = middle_initial
            If effective_date = "" Then
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = CDate(effective_date)
            End If

            If (termination_date = "") Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = CDate(termination_date)
            End If
            cmd.Parameters.Add("P_ORG_ID", OracleType.VarChar, 40).Value = name
            cmd.Parameters.Add("P_SSO_ACTIVE_FLAG", OracleType.VarChar).Value = SSO_Active

            cmd.Parameters.Add("P_SSO_PORT_USER_ID", OracleType.VarChar, 10).Value = IIf(SSO_Port_user_id.ToString = "", DBNull.Value, SSO_Port_user_id)


            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 80).Value = memo



            cmd.Parameters.Add(OrgUsrId)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            OrgUsrId.Value = OrgUsrId.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                l_errmsg = ErrMsg.Value

                If ErrMsg.Value = "DUP_EXISTS" Then
                    ramSetupuser.Alert("User already exists")

                Else
                    ramSetupuser.Alert(ErrMsg.Value)
                End If
            End If

        Catch ex As Exception

        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        If ErrMsg.Value = "SUCCESS" Then
            Dim UserExsists As String = ""
            Try
                con.Open()

                Dim sQuery As String = "Select USERNAME from ALL_USERS where USERNAME = '" & username.Trim.ToUpper & "'"
                cmd = New OracleCommand(sQuery, con)
                UserExsists = cmd.ExecuteScalar()

                If UserExsists IsNot Nothing Then
                    ramSetupuser.Alert("User " & username.Trim.ToUpper & " already exists")
                Else
                    Dim pass_word As String = "InpowerIQ123#"
                    serverHostName = GetServerHostName()
                    'If serverHostName = "_YourHostName" Then
                    '    pass_word = "_YourNewUserDefaultPassword"
                    'End If
                    cmd = New OracleCommand("CREATE USER " & username.Trim.ToUpper &
                                           " IDENTIFIED BY  " & pass_word &
                                           " DEFAULT TABLESPACE USERS ", con)
                    cmd.ExecuteNonQuery()
                    cmd.Dispose()
                    cmd = New OracleCommand("GRANT CONNECT TO " & username.Trim.ToUpper & " ", con)
                    cmd.ExecuteNonQuery()
                    cmd.Dispose()
                    con.Close()
                    ramSetupuser.Alert("User " & username.Trim.ToUpper & " created sucessfully and password is " & pass_word)

                    hfInsertuser.Value = OrgUsrId.Value
                    UserKey = OrgUsrId.Value
                    rgOrgusers.MasterTableView.IsItemInserted = False
                    rgOrgusers.Rebind()
                End If
            Catch ex As Exception
                ramSetupuser.Alert(ex.Message)
            Finally
                con.Dispose()
                con.Close()
            End Try
        End If
    End Sub
End Class
Public Class GetRoles
    Private _RoleName As String
    Private _RoleValue As String
    Private _ErrMsg As String
    Private _RowCount As String

    Public Property role() As String
        Get
            Return Me._RoleName
        End Get
        Set(value As String)
            If Me._RoleName <> value Then
                Me._RoleName = value
            End If
        End Set
    End Property

    Public Property RoleValue() As String
        Get
            Return Me._RoleValue
        End Get
        Set(value As String)
            If Me._RoleValue <> value Then
                Me._RoleValue = value
            End If
        End Set
    End Property

    Public Property ErrMsg() As String
        Get
            Return Me._ErrMsg
        End Get
        Set(value As String)
            If Me._ErrMsg <> value Then
                Me._ErrMsg = value
            End If
        End Set
    End Property

    Public Property RowCount() As String
        Get
            Return Me._RowCount
        End Get
        Set(value As String)
            If Me._RowCount <> value Then
                Me._RowCount = value
            End If
        End Set
    End Property
End Class


