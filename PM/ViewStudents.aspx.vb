''   Who                     When                What  
'' ---------------          -----------         ------------
'' Uma Maheswari K          16-Dec-2020         Initial
''
'' Uma Maheswari K          13-Jan-2021         Added School Name.

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class PM_ViewStudents
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        TryCast(ucSelectStudent.FindControl("hfCellSearch"), HiddenField).Value = "Yes"
    End Sub

    Protected Sub btnSelStudent_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnSelStudent.Click
        Dim l_ConnStr As New ConnString
        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As OracleCommand
        Try
            Dim drStudent As OracleDataReader
            Dim query As String = " SELECT " &
                                     " s.student_id " &
                                     " , portal_pkg.get_pty_cont_info( p.pty_id ,'EMAIL')	emp_email " &
                                     " , p.first_name " &
                                     " , p.middle_initial " &
                                     " , p.name " &
                                     " , p.suffix " &
                                     " , p.birth_date " &
                                     " , p.fid_ssn " &
                                     " , p.gender " &
                                     " , p.marital_status " &
                                     " , gi.hire_date " &
                                     " , s.enrollment_type " &
                                     " , s.sch_of_stu_id " &
                                     " , (SELECT sos.description FROM school_of_study sos WHERE sos.sch_of_stu_id = s.sch_of_stu_id) SchOfStudy " &
                                     " , (SELECT och.description FROM on_campus_housing och WHERE och.on_camp_hou_id = s.on_camp_hou_id) OnCampHouse " &
                                     " , (SELECT sc.description FROM student_classifications sc WHERE sc.stu_class_id = s.stu_class_id ) StuClass" &
                                     " , pm_pkg.get_resource_name(s.pm_res_id) Provider" &
                                     " , DECODE (s.international_student_flag, 'Y', 'TRUE', 'N', 'FALSE') international_student_flag " &
                                     " , s.on_camp_hou_id " &
                                     " , s.stu_class_id " &
                                     " , s.hc_chart_number " &
                                     " , s.hc_notes " &
                                     " , s.pm_res_id " &
                                     " , s.EDH_ADMINISTRATED_TPA_FLAG" &
                                     " , portal_pkg.get_pty_cont_info( p.pty_id ,'CELL')	cell " &
                                     " , portal_pkg.get_pty_cont_info( p.pty_id ,'HOME_PHONE')	home_phone " &
                                     " , a.add_id                                                                                            emp_curr_add_id " &
                                     " , a.address_1 " &
                                     " , a.address_2 " &
                                     " , a.city " &
                                     " , a.state " &
                                     " , a.zip " &
                                     " , ps.payroll_state_id " &
                                     " , gi.grp_id " &
                                     " , p.pty_id " &
                                     " ,(select g.name from groups g where g.grp_id = gi.grp_id)      grp_name " &
                         " FROM " &
                                     " parties p " &
                                     " JOIN students 		    s	ON	( s.pty_id = p.pty_id ) " &
                                     " JOIN group_insured	    gi	ON	( gi.pty_id = p.pty_id ) " &
                                     " LEFT JOIN addresses      a   ON  ( a.add_id = portal_payroll_pkg.get_emp_curr_add_id (p.pty_id) ) " &
                                     " LEFT JOIN payroll_states ps ON ( ps.state_code = a.state ) " &
                        " WHERE " &
                                     " s.stu_id =" & hfSelStuID.Value
            con.Open()
            cmd = New OracleCommand(query, con)
            drStudent = cmd.ExecuteReader()

            If drStudent.HasRows Then
                drStudent.Read()
                rtbStudentID.Text = drStudent("student_id").ToString
                rtbEmail.Text = drStudent("emp_email").ToString
                rtbFirstName.Text = drStudent("first_name").ToString
                rtbMiddleInitial.Text = drStudent("middle_initial").ToString
                rtbLastName.Text = drStudent("name").ToString
                rtbDOB.Text = Format(drStudent("birth_date"), "MM-dd-yyyy")
                rtbSSN.Text = drStudent("fid_ssn").ToString
                rtbGender.Text = IIf(drStudent("gender").ToString = "M", "MALE", "FEMALE")
                rtbMaritalStatus.Text = drStudent("marital_status").ToString
                rtbEnrollDate.Text = If(drStudent("hire_date").ToString <> "", Format(drStudent("hire_date"), "MM-dd-yyyy"), "")
                rtbEnrollType.Text = drStudent("enrollment_type").ToString
                rtbSchoolofStudy.Text = drStudent("SchOfStudy").ToString
                rtbOnCampusHousing.Text = drStudent("OnCampHouse").ToString
                chkInterFlag.Checked = drStudent("international_student_flag").ToString
                rtbClass.Text = drStudent("StuClass").ToString
                rtbAddress1.Text = drStudent("address_1").ToString
                rtbAddress2.Text = drStudent("address_2").ToString
                rtbCity.Text = drStudent("city").ToString
                rtbState.Text = drStudent("state").ToString
                rtbZipCode.Text = drStudent("zip").ToString
                rtbHomePhoneNo.Text = drStudent("home_phone").ToString
                rtbMobilePhoneNo.Text = drStudent("cell").ToString
                rtbPreferredProvider.Text = drStudent("Provider").ToString
                rtbHCNotes.Text = drStudent("hc_notes").ToString
                rtbEnrollType.Text = drStudent("enrollment_type").ToString
                rtbHCChartNumber.Text = drStudent("hc_chart_number").ToString
                chkInterFlag.Checked = drStudent("international_student_flag")
                rtbGrpName.Text = drStudent("grp_name").ToString
                hfSelGrpID.Value = drStudent("grp_id").ToString
                drStudent.Close()

            End If
            drStudent.Dispose()

        Catch ex As Exception
            lblErrMsg.Text = "Problem in gettting Student Details. Please Contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        OracleConnection.ClearAllPools()
    End Sub
End Class
