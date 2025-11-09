'================================================================================================================================
' Purpose : To move students from one class to another class.

'   Who             When           What
'' --------        -------        -------
''  Manimaran      23-Mar-16       Initial
''
'' Surendar.R      13-Sep-16       To add style sheet 
''
'' Sruthi G         27-Mar-2020     cloud migration
'================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class ADS_MoveStudentsClasses
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_OnClientSelectedIndexChanged"
        rcbGrp.OnClientTextChange = "rcbGrp_OnClientTextChange"
        rcbGrp.TabIndex = "1"
        If rcbClass.SelectedValue <> "" Then
            rbMovetheAthlete.Focus()
        Else
            rcbGrp.Focus()
        End If
        rbMovetheAthlete.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbMovetheAthlete_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbMovetheAthlete.Click
        Dim rcbGrpNum As RadComboBox = DirectCast(tblMoveStudentCls.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
        Dim rtbGrpName As RadTextBox = DirectCast(tblMoveStudentCls.FindControl("rtbGrpName"), RadTextBox)
        Dim msg As OracleParameter
        Try
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()
            Dim UpdateClass As String = "BEGIN " &
                                            "UPDATE  " &
                                                    " students s " &
                                            "SET " &
                                                    " stu_class_id = (SELECT next_stu_class_id FROM student_classifications where stu_class_id = s.stu_class_id and next_stu_class_id is not null)" &
                                            " WHERE " &
                                                    " grp_id = :P_GRP_ID " &
                                                    " AND stu_class_id IN (SELECT stu_class_id FROM student_classifications WHERE next_stu_class_id IS NOT NULL)" &
                                                    " AND (stu_class_id = (SELECT stu_class_id FROM student_classifications where DESCRIPTION = :P_DESCRIPTION) " &
                                                          " OR :P_DESCRIPTION = 'ALL')" &
                                                    " AND sport_id IS NOT NULL " &
                                                    " AND EXISTS " &
                                                            " ( " &
                                                                " SELECT " &
                                                                    " 1 " &
                                                                " FROM " &
                                                                    " group_insured    gi " &
                                                                " WHERE " &
                                                                    " gi.grp_id = s.grp_id " &
                                                                    " AND gi.pty_id = s.pty_id " &
                                                                    " AND SYSDATE BETWEEN hire_date AND NVL(termination_date, SYSDATE) " &
                                                                    " AND NVL(termination_date, hire_date) >= hire_date " &
                                                            " ) ; " &
                                            " : P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                             " WHEN OTHERS THEN " &
                                             " :P_MESSAGE := 'Problem in moving students to the another class -' || SQLERRM  ; " &
                                             " ROLLBACK ; " &
                                        " END ;"
            cmd = New OracleCommand(UpdateClass, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = hfGroupId.Value
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = rcbClass.SelectedValue
            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()

            If msg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(msg.Value.ToString.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert("The Athletic students are moved successfully to another class.")
                rcbGrpNum.Text = ""
                rcbGrpNum.SelectedValue = ""
                rtbGrpName.Text = ""
                hfGroupId.Value = ""
                rcbClass.Text = ""
                rcbClass.SelectedValue = ""
                fsAll.Visible = False
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rcbClass_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbClass.SelectedIndexChanged
        If rcbClass.SelectedValue = "FRESHMAN" Then
            fsAll.Visible = True
            Header.Visible = True
            Freshman.Visible = True
            Sophomore.Visible = False
            Junior.Visible = False
            FirstYear.Visible = False
            SecondYear.Visible = False
            ThirdYear.Visible = False
            FourthYear.Visible = False
        ElseIf rcbClass.SelectedValue = "SOPHOMORE" Then
            fsAll.Visible = True
            Header.Visible = True
            Sophomore.Visible = True
            Freshman.Visible = False
            Junior.Visible = False
            FirstYear.Visible = False
            SecondYear.Visible = False
            ThirdYear.Visible = False
            FourthYear.Visible = False
        ElseIf rcbClass.SelectedValue = "JUNIOR" Then
            fsAll.Visible = True
            Header.Visible = True
            Junior.Visible = True
            Freshman.Visible = False
            Sophomore.Visible = False
            FirstYear.Visible = False
            SecondYear.Visible = False
            ThirdYear.Visible = False
            FourthYear.Visible = False
        ElseIf rcbClass.SelectedValue = "FIRST YEAR" Then
            fsAll.Visible = True
            Header.Visible = True
            FirstYear.Visible = True
            Freshman.Visible = False
            Sophomore.Visible = False
            Junior.Visible = False
            SecondYear.Visible = False
            ThirdYear.Visible = False
            FourthYear.Visible = False
        ElseIf rcbClass.SelectedValue = "SECOND YEAR" Then
            fsAll.Visible = True
            Header.Visible = True
            SecondYear.Visible = True
            Freshman.Visible = False
            Sophomore.Visible = False
            Junior.Visible = False
            FirstYear.Visible = False
            ThirdYear.Visible = False
            FourthYear.Visible = False
        ElseIf rcbClass.SelectedValue = "THIRD YEAR" Then
            fsAll.Visible = True
            Header.Visible = True
            ThirdYear.Visible = True
            Freshman.Visible = False
            Sophomore.Visible = False
            Junior.Visible = False
            FirstYear.Visible = False
            SecondYear.Visible = False
            FourthYear.Visible = False
        ElseIf rcbClass.SelectedValue = "FOURTH YEAR" Then
            fsAll.Visible = True
            Header.Visible = True
            FourthYear.Visible = True
            Freshman.Visible = False
            Sophomore.Visible = False
            Junior.Visible = False
            FirstYear.Visible = False
            SecondYear.Visible = False
            ThirdYear.Visible = False
        ElseIf rcbClass.SelectedValue = "ALL" Then
            fsAll.Visible = True
            Header.Visible = True
            Freshman.Visible = True
            Sophomore.Visible = True
            Junior.Visible = True
            FirstYear.Visible = True
            SecondYear.Visible = True
            ThirdYear.Visible = True
            FourthYear.Visible = True
        Else
            fsAll.Visible = False
            Header.Visible = False
            Freshman.Visible = False
            Sophomore.Visible = False
            Junior.Visible = False
            FirstYear.Visible = False
            SecondYear.Visible = False
            ThirdYear.Visible = False
            FourthYear.Visible = False
        End If
    End Sub
End Class
