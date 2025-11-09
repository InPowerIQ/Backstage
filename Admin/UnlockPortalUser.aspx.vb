'=====================================================================================
'' Purpose : To Activate or Inactivate the User and also can reset the No. of wrong
''           attempts in logging to zero
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Revathi,               15-Dec-2014          Initial
''  Ashok
''  Palani R               28-Jun-2016          Revisit and Changed Model Name AdminPortalModel instead of AdminModel.
''
'' Dhamu                25-Aug-2016         Added option for TFA no of attempts
''
'' Bala N               05-Jul-2019         Changed column header 'Attempts' to 'Login Status'. And changed 'Reset' link button as 'Unlock'; made visible for locked users only,
'' , Sathish kumar S R                      Added an image button 'imgResetUser' to show the reason for locked account.
''                                          Changed column header 'No of Attempts' to 'PW Attempts' and 'No of TFA Attempts' to 'TFA Attempts'.
''
'' Divya S.R              27-Mar-2020       Change the datatype of OracleParameter from 'Varchar' into 'Char' for OracleMigration.
''=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Admin_UnlockPortalUser
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim PortUserId As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsUnLockPortalUser.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
    End Sub

    Protected Sub rgUnlockPortalUser_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUnlockPortalUser.ItemCommand
        ' If Activate link is clicked, then update the ACTIVE_FLAG to Y if it is N or update it to N if it is Y in PORTAL_USERS table for given PORT_USER_ID
        Dim ErrMsg As OracleParameter
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim gvrCurrentRow As GridDataItem = TryCast(e.Item, GridDataItem)

        If e.CommandName = "RowClick" Then
            PortUserId = ""
        End If

        If e.CommandName = "RebindGrid" Then
            PortUserId = ""
        End If

        If e.CommandName = "ACTIVATE_USER" Then
            Dim index As Integer = gvrCurrentRow.ItemIndex
            PortUserId = e.Item.OwnerTableView.DataKeyValues(index)("PORT_USER_ID")
            Dim Row As GridDataItem = rgUnlockPortalUser.MasterTableView.Items(index)
            Dim cbActive As CheckBox = Row.FindControl("cbActive")
            con = New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            Dim plsql_str As String = " BEGIN " & _
                                                " UPDATE portal_users SET active_flag = :P_ACTIVE_FLAG WHERE port_user_id = :P_PORT_USER_ID; " & _
                                                " :P_MESSAGE :='SUCCESS'; " & _
                                            " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ;  " & _
                                                " ROLLBACK ; " & _
                                        " END ; "

            Try
                con.Open()
                cmd = New OracleCommand(plsql_str, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar, 1).Value = IIf(cbActive.Checked = True, "N", "Y")
                cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = PortUserId
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()

                If ErrMsg.Value <> "SUCCESS" Then
                    ramPortalUser.Alert(ErrMsg.Value.replace("""", "'"))
                End If
            Catch ex As Exception
                ramPortalUser.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        ' If Reset Link is clicked, reset the NO_OF_ATTEMPTS to 0 in PORTAL_USERS table for given PORT_USER_ID
        If e.CommandName = "RESET_USER" Then
            Dim index As Integer = gvrCurrentRow.ItemIndex
            PortUserId = e.Item.OwnerTableView.DataKeyValues(index)("PORT_USER_ID")
            con = New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim plsql_str As String = " BEGIN " & _
                                            " UPDATE portal_users SET no_of_attempts = 0, tfa_grid_no_of_attempts = 0  WHERE port_user_id = :P_PORT_USER_ID; " & _
                                                " :P_MESSAGE :='SUCCESS'; " & _
                                                " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ;  " & _
                                                " ROLLBACK ; " & _
                                        " END ; "

            Try
                con.Open()
                cmd = New OracleCommand(plsql_str, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_PORT_USER_ID", OracleType.Number, 10).Value = PortUserId
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()

                If ErrMsg.Value <> "SUCCESS" Then
                    ramPortalUser.Alert(ErrMsg.Value.replace("""", "'"))
                End If
            Catch ex As Exception
                ramPortalUser.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
     
        'Rebind the Grid to reflect the changed values of ACTIVE_FLAG and NO_OF_ATTEMPTS
        rgUnlockPortalUser.Rebind()
    End Sub

    Protected Sub rgUnlockPortalUser_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgUnlockPortalUser.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            If e.Item.ItemIndex >= 0 Then
                Dim lnkActivate As LinkButton = TryCast(dataItem.FindControl("lnkActivate"), LinkButton)
                Dim lnkReset As LinkButton = TryCast(dataItem.FindControl("lnkReset"), LinkButton)
                lnkActivate.OnClientClick = String.Format("return lnkActiv_OnClientClick(this,'{0}')", e.Item.ItemIndex)
                lnkReset.OnClientClick = String.Format("return lnkReset_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            End If
        End If
    End Sub

    Protected Sub rgUnlockPortalUser_PreRender(sender As Object, e As System.EventArgs) Handles rgUnlockPortalUser.PreRender
        If PortUserId = "" Then
            If rgUnlockPortalUser.MasterTableView.Items.Count <> 0 And rgUnlockPortalUser.SelectedIndexes.Count = 0 And Not rgUnlockPortalUser.MasterTableView.IsItemInserted And rgUnlockPortalUser.EditIndexes.Count = 0 Then
                rgUnlockPortalUser.SelectedIndexes.Add(0)
                rgUnlockPortalUser.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgUnlockPortalUser.MasterTableView.FindItemByKeyValue("PORT_USER_ID", Convert.ToInt32(PortUserId)) IsNot Nothing Then
                rgUnlockPortalUser.MasterTableView.FindItemByKeyValue("PORT_USER_ID", Convert.ToInt32(PortUserId)).Selected = True
            End If
        End If

    End Sub

    Protected Sub edsUnLockPortalUser_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsUnLockPortalUser.Selecting
        ' Exclude records from PORTAL_USERS for which the role is EMPLOYEE and Groups with Group number FG1209, MB154, MB154V, EBEN, DME, SOS
        ' Order by User name
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgUnlockPortalUser.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgUnlockPortalUser, e.DataSource.Where).ToUpper
            End If
        End If

        e.DataSource.Where += " NOT EXISTS " & _
                                          " ( " & _
                                                " SELECT  " & _
                                                      " 1 " & _
                                                " FROM " & _
                                                      " portal_user_roles AS pur " & _
                                                      " JOIN portal_roles AS pr    ON    ( pr.port_role_id = pur.port_role_id ) " & _
                                                " WHERE " & _
                                                      " pur.port_user_id = it.port_user_id " & _
                                                      " AND pr.port_role = 'EMPLOYEE' " & _
                                          " ) " & _
                                " AND NOT EXISTS " & _
                                      " ( " & _
                                            " SELECT " & _
                                                  " 1 " & _
                                            " FROM " & _
                                                  " portal_user_locations       AS  pul " & _
                                                  " JOIN reporting_locations    AS  rl    ON    ( rl.rep_loc_id = pul.rep_loc_id ) " & _
                                                  " JOIN view_rules             AS  vr    ON    ( vr.grp_id = rl.grp_id ) " & _
                                            " WHERE " & _
                                                  " pul.port_user_id = it.port_user_id " & _
                                      " ) "

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgUnlockPortalUser.MasterTableView.GetColumn("USERNAME").CurrentFilterValue = "" Then
            rgUnlockPortalUser.MasterTableView.GetColumn("USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnlockPortalUser.MasterTableView.GetColumn("PARTIES.NAME").CurrentFilterValue = "" Then
            rgUnlockPortalUser.MasterTableView.GetColumn("PARTIES.NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnlockPortalUser.MasterTableView.GetColumn("PARTIES.FIRST_NAME").CurrentFilterValue = "" Then
            rgUnlockPortalUser.MasterTableView.GetColumn("PARTIES.FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnlockPortalUser.MasterTableView.GetColumn("NO_OF_ATTEMPTS").CurrentFilterValue = "" Then
            rgUnlockPortalUser.MasterTableView.GetColumn("NO_OF_ATTEMPTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
