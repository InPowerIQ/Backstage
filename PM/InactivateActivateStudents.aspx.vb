''==========================================================================
'' Purpose: To Inactivating/Activating student in a school using banner download files.
''
''  Who                     When                        What
''============          ==============          ====================
''  K.Ramsekar              21-Mar-16               Initial
''
''  Vijaya Vaishnavi.J.M    13-Sep-16               Add StyleSheet
''
'' Meenakshi                07-sep-17               Inactivate query fixed for Non-Athlete students only
''
'' Rajaganapathy P          09-sep-18               Modified Query in rbCopyOK_Click function.
''
'' Poorna K                 09-Apr-2020             Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.

Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports Telerik.Web.UI

Partial Class PM_InactivateActivateStudents
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim msg As OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsDetails.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.TabIndex = 1
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_DropDownClosed"
        rcbGrp.OnClientTextChange = "rcbGrp_OnClientTextChange"
        rcbGrp.AutoPostBack = True
        rwInactivationDate.VisibleOnPageLoad = False
    End Sub

    Protected Sub rbInactivate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbInactivate.Click
        rwInactivationDate.VisibleOnPageLoad = True
        rwInactivationDate.Visible = True
        rwInactivationDate.Title = String.Format("Inactivate Students - {0}", rtbName.Text)
    End Sub

    Protected Sub rgInactActivateStu_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInactActivateStu.ItemDataBound
        If TypeOf e.Item Is GridHeaderItem Then
            Dim headerItem As GridHeaderItem = TryCast(e.Item, GridHeaderItem)
            headerItem("SelectColumn").Controls(0).Visible = False
        End If
    End Sub

    Protected Sub rbCopyOK_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCopyOK.Click
        Dim stu_bch_id As String = ""

        For Each item As GridDataItem In rgInactActivateStu.MasterTableView.GetSelectedItems
            If stu_bch_id = "" Then
                stu_bch_id = item.GetDataKeyValue("stu_bch_id")
            Else
                stu_bch_id = stu_bch_id & "," & item.GetDataKeyValue("stu_bch_id")
            End If
        Next

        Try
            Dim InactivateStu As String = " BEGIN " &
                                                  " UPDATE " &
                                                           " group_insured gi " &
                                                  " SET " &
                                                           " gi.termination_date = :P_TERMINATION_DATE " &
                                                  " WHERE " &
                                                           " gi.grp_id = :P_GRP_ID " &
                                                           " AND gi.termination_date IS NULL " &
                                                           " AND gi.pty_id IN (SELECT pty_id from students WHERE grp_id = :P_GRP_ID AND sport_id is NULL)" &
                                                           " AND NOT EXISTS (  " &
                                                           " SELECT 1 " &
                                                           " FROM " &
                                                                " students  s JOIN student_interface si ON (si.pty_id = s.pty_id) " &
                                                           " WHERE " &
                                                                " s.grp_id = :P_GRP_ID " &
                                                                " AND s.pty_id = gi.pty_id " &
                                                                " AND si.stu_bch_id IN ( " & stu_bch_id & " ) " &
                                                            " ) ; " &
                                             " :P_MESSAGE := 'Students successfully Inactivated.' ; " &
                                    " EXCEPTION " &
                                             " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Problem in Inactivating Student - ' || SQLERRM ; " &
                                                    " ROLLBACK ; " &
                                    " END ; "

            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(InactivateStu, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = rdpInactivateDate.DbSelectedDate
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGrpID.Value
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value <> "" Then
                RadAjaxManager.GetCurrent(Me).Alert(msg.Value.ToString.Replace("""", "'"))
                rdpInactivateDate.Clear()
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

    End Sub

    Protected Sub rbActivate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbActivate.Click
        Dim stu_bch_id As String = ""

        For Each item As GridDataItem In rgInactActivateStu.MasterTableView.GetSelectedItems
            If stu_bch_id = "" Then
                stu_bch_id = item.GetDataKeyValue("stu_bch_id")
            Else
                stu_bch_id = stu_bch_id & "," & item.GetDataKeyValue("stu_bch_id")
            End If
        Next

        Try
            Dim ActivateStu As String = " BEGIN " & _
                                                " UPDATE " & _
                                                         " group_insured gi " & _
                                                " SET " & _
                                                         " gi.termination_date = NULL " & _
                                                " WHERE " & _
                                                         " gi.grp_id = :P_GRP_ID " & _
                                                         " AND gi.termination_date IS NOT NULL  " & _
                                                         " AND gi.termination_date < SYSDATE " & _
                                                         " AND EXISTS (  " & _
                                                         " SELECT 1 " & _
                                                         " FROM " & _
                                                                " students  s JOIN student_interface si ON (si.pty_id = s.pty_id) " & _
                                                         " WHERE " & _
                                                                " s.grp_id = :P_GRP_ID " & _
                                                                " AND s.sport_id IS NULL " & _
                                                                " AND s.pty_id = gi.pty_id " & _
                                                                " AND si.stu_bch_id IN ( " & stu_bch_id & " ) " & _
                                                            " ) ; " & _
                                                " :P_MESSAGE := 'Students successfully Activated.' ; " & _
                                        " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                         " :P_MESSAGE := 'Problem in Activating Student - ' || SQLERRM ; " & _
                                                         " ROLLBACK ; " & _
                                        " END ; "

            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(ActivateStu, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGrpID.Value
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()

            msg.Value = msg.Value.ToString().Trim()
            If msg.Value <> "" Then
                RadAjaxManager.GetCurrent(Me).Alert(msg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
