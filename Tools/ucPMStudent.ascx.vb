'========================================================================
' Purpose : To update student information

'    Who           When          Purpose
''--------        -------        -------
'' Jaiyanthi    28-Apr-2016      Initial
''
'' Prasanna     25-May-2016      Functionality changed to Client Side.
''                               Unwanted lines are commented.
'' Sangeetha    04-Jan-2019      If the context is "View" make Student Information details as readonly or disable in Claim Inbox.
''============================================================================
'' This user control is being called from the following page:
'' 
'' Page Name                                        Created by

'' ClaimInbox.aspx                                  Prasanna
''
''==============================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Web.Configuration
Imports System.Drawing


Partial Class ucPMStudent
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    'Dim addEmpCon, con As New OracleConnection
    'Dim addEmpCmd, cmd As New OracleCommand
    'Dim da As New OracleDataAdapter
    'Dim errMessage, PORT_PTY_ID, GRP_INS_ID, PTY_ID, ADD_ID, STU_ID As New OracleParameter
    'Dim birthDate As Date
    'Dim l_pty_id, l_grp_ins_id As Integer
    'Dim l_address_1, l_address_2, l_City, l_State, l_Zip_Code, l_Email_Address, l_Home_Phone, l_Mobile_Phone, l_stu_id As String
    'Dim l_enrollment_type, l_school_of_study, l_on_campus_housing, l_hc_chart_number, l_hc_notes As String
    'Dim l_Student_Id As String = ""
    'Dim dsStud As New DataSet


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))
        '  sdsClassification.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        ' sdsOnCampusHousing.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        ' sdsPreferredProvider.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '  sdsSchoolofStudy.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsState.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        '  HttpContext.Current.Server.ScriptTimeout = 10000

        'Dim drStudents As OracleDataReader
        'Try
        '    con = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
        '    con.Open()
        '    Dim query As String = " SELECT " & _
        '                                "  s.stu_id " & _
        '                                " , p.pty_id" & _
        '                                " , gi.grp_ins_id " & _
        '                                " , s.grp_id " & _
        '                             " FROM " & _
        '                                " students              s  " & _
        '                                " JOIN parties          p   ON  ( s.pty_id = p.pty_id ) " & _
        '                                " JOIN group_insured    gi  ON  ( gi.pty_id = p.pty_id AND gi.grp_id = s.grp_id ) " & _
        '                            " WHERE " & _
        '                                " s.stu_id =  " & hfStuID.Value
        '    cmd = con.CreateCommand
        '    cmd.CommandText = query
        '    drStudents = cmd.ExecuteReader()
        '    If drStudents.HasRows Then
        '        drStudents.Read()
        '        l_pty_id = drStudents("pty_id").ToString
        '        l_grp_ins_id = drStudents("grp_ins_id").ToString
        '        hfGrpID.Value = drStudents("grp_id").ToString
        '        drStudents.Close()
        '    End If
        '    drStudents.Dispose()

        'Catch ex As Exception
        '    lblErrMsg.Text = "Problem in getting Record. Please contact Administrator"
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try

        'If Page.IsPostBack Then
        '    If hfGrpID.Value <> "" Then
        '        GetClassType(hfGrpID.Value)
        '    End If

        '    If l_pty_id <> 0 Then
        '        If Request.Params("__EVENTTARGET") IsNot Nothing Then
        '            If Not Request.Params("__EVENTTARGET").Contains("rbSave") Then
        '                StuGetdata()
        '                setTempValues()
        '                setEmpValues()
        '            End If
        '        Else
        '            StuGetdata()
        '            setTempValues()
        '            setEmpValues()
        '        End If

        '        rmtbMaskSSN.Enabled = True
        '        rbSave.Visible = True

        '    Else
        '        rmtbMaskSSN.Enabled = True
        '        rbSave.Visible = True

        '    End If

        'End If
        'rtbStudentId.Focus()
    End Sub

    'Private Sub GetClassType(ByVal grpID As String)
    '    Dim k_12_classes As String = ""

    '    Try
    '        con.Open()
    '        Dim query As String = " SELECT " & _
    '                                      " ov.obj_cls_value " & _
    '                         " FROM " & _
    '                                      " groups grp " & _
    '                                      " JOIN reporting_locations          rl ON ( grp.grp_id = rl.grp_id ) " & _
    '                                      " JOIN object_class_instances       oi ON ( rl.rep_loc_id = oi.rep_loc_id ) " & _
    '                                      " JOIN object_class_values          ov ON ( oi.obj_val_id = ov.obj_val_id ) " & _
    '                                      " JOIN object_classifications       oc ON ( ov.obj_cls_id = oc.obj_cls_id ) " & _
    '                                      " JOIN object_types                 ot ON ( oc.obj_typ_id = ot.obj_typ_id ) " & _
    '                          " WHERE " & _
    '                                      " rl.grp_id = " & grpID & _
    '                                      " AND oc.name = 'K_12_CLASSES' " & _
    '                                      " AND TRUNC(sysdate) BETWEEN oi.effective_date AND NVL(oi.termination_date, TRUNC(sysdate)) "

    '        cmd = New OracleCommand(query, con)
    '        k_12_classes = cmd.ExecuteScalar

    '        hfClassType.Value = "UNIVERSITY"

    '        If k_12_classes IsNot Nothing Then
    '            If k_12_classes = "YES" Then
    '                hfClassType.Value = "SCHOOL"
    '            End If
    '        End If

    '    Catch ex As Exception
    '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    'End Sub

    'Private Sub StuGetdata()
    '    Try
    '        Dim employeequery As String
    '        employeequery = " SELECT " & _
    '                                 " s.student_id " & _
    '                                 " , portal_pkg.get_pty_cont_info( p.pty_id ,'EMAIL')	emp_email " & _
    '                                 " , p.first_name " & _
    '                                 " , p.middle_initial " & _
    '                                 " , p.name " & _
    '                                 " , p.suffix " & _
    '                                 " , p.birth_date " & _
    '                                 " , p.fid_ssn " & _
    '                                 " , p.gender " & _
    '                                 " , p.marital_status " & _
    '                                 " , gi.hire_date " & _
    '                                 " , s.enrollment_type " & _
    '                                 " , s.sch_of_stu_id " & _
    '                                 " , (SELECT sos.description FROM school_of_study sos WHERE sos.sch_of_stu_id = s.sch_of_stu_id) SchOfStudy " & _
    '                                 " , (SELECT och.description FROM on_campus_housing och WHERE och.on_camp_hou_id = s.on_camp_hou_id) OnCampHouse " & _
    '                                 " , (SELECT sc.description FROM student_classifications sc WHERE sc.stu_class_id = s.stu_class_id ) StuClass" & _
    '                                 " , s.international_student_flag " & _
    '                                 " , s.on_camp_hou_id " & _
    '                                 " , s.stu_class_id " & _
    '                                 " , s.hc_chart_number " & _
    '                                 " , s.hc_notes " & _
    '                                 " , s.pm_res_id " & _
    '                                 " , s.EDH_ADMINISTRATED_TPA_FLAG" & _
    '                                 " , portal_pkg.get_pty_cont_info( p.pty_id ,'CELL')	cell " & _
    '                                 " , portal_pkg.get_pty_cont_info( p.pty_id ,'HOME_PHONE')	home_phone " & _
    '                                 " , a.add_id                                                                                            emp_curr_add_id " & _
    '                                 " , a.address_1 " & _
    '                                 " , a.address_2 " & _
    '                                 " , a.city " & _
    '                                 " , a.state " & _
    '                                 " , a.zip " & _
    '                                 " , ps.payroll_state_id " & _
    '                     " FROM " & _
    '                                 " parties p " & _
    '                                 " JOIN students 		    s	ON	( s.pty_id = p.pty_id ) " & _
    '                                 " JOIN group_insured	    gi	ON	( gi.pty_id = p.pty_id ) " & _
    '                                 " LEFT JOIN addresses      a   ON  ( a.add_id = portal_payroll_pkg.get_emp_curr_add_id (p.pty_id) ) " & _
    '                                 " LEFT JOIN payroll_states ps ON ( ps.state_code = a.state ) " & _
    '                    " WHERE " & _
    '                                 " p.pty_id=" & l_pty_id


    '        con.Open()
    '        cmd = New OracleCommand(employeequery, con)
    '        da.SelectCommand = cmd
    '        da.Fill(dsStud)
    '        cmd.Dispose()
    '        con.Close()
    '    Catch ex As Exception

    '        lblErrMsg.Text = "Problem in getting Record. Please Contact Administrator"
    '    Finally

    '        If CBool(con.State) Then
    '            cmd.Dispose()
    '            con.Close()
    '        End If

    '    End Try
    'End Sub

    'Protected Sub setEmpValues()

    '    Try
    '        rtbStudentId.Text = dsStud.Tables(0).Rows(0)("student_id").ToString()
    '        ' rdpDOB.SelectedDate = Format(dsStud.Tables(0).Rows(0)("birth_date"), "MM-dd-yyyy")
    '        rtbDOB.Text = Format(dsStud.Tables(0).Rows(0)("birth_date"), "MM-dd-yyyy")
    '        rtbFirstName.Text = dsStud.Tables(0).Rows(0)("first_name").ToString()
    '        rtbMiddleName.Text = dsStud.Tables(0).Rows(0)("middle_initial").ToString()
    '        rtbLastName.Text = dsStud.Tables(0).Rows(0)("name").ToString()
    '        rtbSuffix.Text = dsStud.Tables(0).Rows(0)("suffix").ToString()
    '        '  If dsStud.Tables(0).Rows(0)("suffix").ToString() <> "" Then
    '        '  rcbSuffix.SelectedValue = dsStud.Tables(0).Rows(0)("suffix").ToString().ToUpper()
    '        '  Else
    '        '  rcbSuffix.SelectedIndex = -1
    '        ' End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0).Item("gender")) Then
    '            rtbGender.Text = ""
    '        ElseIf dsStud.Tables(0).Rows(0).Item("gender").ToString() = "M" Then
    '            rtbGender.Text = "MALE"
    '        Else
    '            rtbGender.Text = "FEMALE"
    '        End If

    '        rtbMaritalStatus.Text = dsStud.Tables(0).Rows(0)("marital_status").ToString().ToUpper()
    '        ' rcbMaritalStatus.SelectedValue = dsStud.Tables(0).Rows(0)("marital_status").ToString().ToUpper()
    '        rtbAddress1.Text = dsStud.Tables(0).Rows(0)("address_1").ToString()
    '        rtbAddress2.Text = dsStud.Tables(0).Rows(0)("address_2").ToString()
    '        rtbCity.Text = dsStud.Tables(0).Rows(0)("city").ToString()
    '        rcbState.SelectedValue = dsStud.Tables(0).Rows(0)("payroll_state_id").ToString()
    '        rtbZipCode.Text = dsStud.Tables(0).Rows(0)("zip").ToString()
    '        rtbEmail.Text = dsStud.Tables(0).Rows(0)("emp_email").ToString()
    '        rtbHomePhoneNo.Text = dsStud.Tables(0).Rows(0)("home_phone").ToString()
    '        rtbMobilePhoneNo.Text = dsStud.Tables(0).Rows(0)("cell").ToString()
    '        rtbClass.Text = dsStud.Tables(0).Rows(0)("StuClass").ToString()
    '        '  hfStuClass.Value = dsStud.Tables(0).Rows(0)("stu_class_id").ToString()
    '        rtbEnrollmentDate.Text = Format(dsStud.Tables(0).Rows(0)("hire_date"), "MM-dd-yyyy")
    '        '  rcbClass.DataBind()
    '        '  rcbClass.SelectedValue = dsStud.Tables(0).Rows(0)("stu_class_id").ToString()
    '        '  rdpEnrollmentDate.SelectedDate = Format(dsStud.Tables(0).Rows(0)("hire_date"), "MM-dd-yyyy")

    '        If dsStud.Tables(0).Rows(0)("fid_ssn").ToString() = "999999999" Then
    '            rmtbMaskSSN.Text = ""
    '        Else
    '            rmtbMaskSSN.Text = dsStud.Tables(0).Rows(0)("fid_ssn").ToString()
    '        End If

    '        If dsStud.Tables(0).Rows(0)("international_student_flag").ToString() = "Y" Then
    '            chkInterFlag.Checked = "True"
    '        Else
    '            chkInterFlag.Checked = "False"
    '        End If

    '        If dsStud.Tables(0).Rows(0)("EDH_ADMINISTRATED_TPA_FLAG").ToString() = "Y" Then
    '            rtbAdminTPAFlag.Text = "Yes"
    '        Else
    '            rtbAdminTPAFlag.Text = "No"
    '        End If

    '        rtbEnrollmentType.Text = dsStud.Tables(0).Rows(0)("enrollment_type").ToString().ToUpper()
    '        'If dsStud.Tables(0).Rows(0)("enrollment_type").ToString() <> "" Then
    '        '    rcbEnrollmentType.SelectedValue = dsStud.Tables(0).Rows(0)("enrollment_type").ToString().ToUpper()
    '        'Else
    '        '    rcbEnrollmentType.SelectedIndex = -1
    '        'End If
    '        'rcbSchoolofStudy.DataBind()

    '        rtbSchoolofStudy.Text = dsStud.Tables(0).Rows(0)("SchOfStudy").ToString()
    '        ' hfSchOfStudy.Value = dsStud.Tables(0).Rows(0)("sch_of_stu_id").ToString()
    '        'If dsStud.Tables(0).Rows(0)("sch_of_stu_id").ToString() <> "" Then
    '        '    rcbSchoolofStudy.SelectedValue = dsStud.Tables(0).Rows(0)("sch_of_stu_id").ToString()
    '        'Else
    '        '    rcbSchoolofStudy.SelectedIndex = -1
    '        'End If

    '        rtbOnCampusHousing.Text = dsStud.Tables(0).Rows(0)("OnCampHouse").ToString()
    '        '  hfOnCampHousing.Value = dsStud.Tables(0).Rows(0)("on_camp_hou_id").ToString()
    '        'rcbOnCampusHousing.DataBind()
    '        'If dsStud.Tables(0).Rows(0)("on_camp_hou_id").ToString() <> "" Then
    '        '    rcbOnCampusHousing.SelectedValue = dsStud.Tables(0).Rows(0)("on_camp_hou_id").ToString()
    '        'Else
    '        '    rcbOnCampusHousing.SelectedIndex = -1
    '        'End If

    '        rcbPreferredProvider.DataBind()
    '        If dsStud.Tables(0).Rows(0)("pm_res_id").ToString() <> "" Then
    '            rcbPreferredProvider.SelectedValue = dsStud.Tables(0).Rows(0)("pm_res_id").ToString()
    '        Else
    '            rcbPreferredProvider.SelectedIndex = -1
    '        End If

    '        rtbHCChartNumber.Text = dsStud.Tables(0).Rows(0)("hc_chart_number").ToString()
    '        rtbHCNotes.Text = dsStud.Tables(0).Rows(0)("hc_notes").ToString()
    '    Catch
    '        ' rcbMaritalStatus.SelectedValue = ""
    '        rtbAddress1.Text = ""
    '        rtbAddress2.Text = ""
    '        rtbCity.Text = ""
    '        rcbState.SelectedValue = ""
    '        rtbZipCode.Text = ""
    '        rtbEmail.Text = ""
    '        rtbHomePhoneNo.Text = ""
    '        rtbMobilePhoneNo.Text = ""
    '        '  rcbClass.SelectedValue = ""
    '        rtbHCChartNumber.Text = ""
    '        rtbHCNotes.Text = ""
    '        rmtbMaskSSN.Text = ""
    '        chkInterFlag.Checked = "False"
    '        rtbStudentId.Text = ""
    '        rtbFirstName.Text = ""
    '        rtbMiddleName.Text = ""
    '        rtbLastName.Text = ""
    '        'rdpDOB.SelectedDate = Nothing
    '        'rdpEnrollmentDate.SelectedDate = Nothing
    '        'rcbGender.SelectedValue = ""
    '        lblErrMsg.Text = "Error in loading Student Details. Please contact Administrator"
    '    End Try
    '    lblErrMsg.Text = ""


    'End Sub

    'Protected Sub setTempValues()

    '    Try

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("emp_curr_add_id")) Then
    '            hfAddID.Value = ""
    '        Else
    '            hfAddID.Value = dsStud.Tables(0).Rows(0)("emp_curr_add_id")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("address_1")) Then
    '            l_address_1 = ""
    '        Else
    '            l_address_1 = dsStud.Tables(0).Rows(0)("address_1")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("address_2")) Then
    '            l_address_2 = ""
    '        Else
    '            l_address_2 = dsStud.Tables(0).Rows(0)("address_2")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("city")) Then
    '            l_City = ""
    '        Else
    '            l_City = dsStud.Tables(0).Rows(0)("city")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("payroll_state_id")) Then
    '            l_State = ""
    '        Else
    '            l_State = dsStud.Tables(0).Rows(0)("payroll_state_id")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("zip")) Then
    '            l_Zip_Code = ""
    '        Else
    '            l_Zip_Code = dsStud.Tables(0).Rows(0)("zip")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("emp_email")) Then
    '            l_Email_Address = ""
    '        Else
    '            l_Email_Address = dsStud.Tables(0).Rows(0)("emp_email")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("home_phone")) Then
    '            l_Home_Phone = ""
    '        Else
    '            l_Home_Phone = dsStud.Tables(0).Rows(0)("home_phone")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("cell")) Then
    '            l_Mobile_Phone = ""
    '        Else
    '            l_Mobile_Phone = dsStud.Tables(0).Rows(0)("cell")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("student_id")) Then
    '            l_Student_Id = ""
    '        Else
    '            l_Student_Id = dsStud.Tables(0).Rows(0)("student_id")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("enrollment_type")) Then
    '            l_enrollment_type = ""
    '        Else
    '            l_enrollment_type = dsStud.Tables(0).Rows(0)("enrollment_type")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("sch_of_stu_id")) Then
    '            l_school_of_study = ""
    '        Else
    '            l_school_of_study = dsStud.Tables(0).Rows(0)("sch_of_stu_id")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("on_camp_hou_id")) Then
    '            l_on_campus_housing = ""
    '        Else
    '            l_on_campus_housing = dsStud.Tables(0).Rows(0)("on_camp_hou_id")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("hc_chart_number")) Then
    '            l_hc_chart_number = ""
    '        Else
    '            l_hc_chart_number = dsStud.Tables(0).Rows(0)("hc_chart_number")
    '        End If

    '        If IsDBNull(dsStud.Tables(0).Rows(0)("hc_notes")) Then
    '            l_hc_notes = ""
    '        Else
    '            l_hc_notes = dsStud.Tables(0).Rows(0)("hc_notes")
    '        End If

    '    Catch
    '        lblErrMsg.Text = "Error in loading Student Details. Please contact Administrator"
    '    End Try

    'End Sub

    'Private Sub insert_emp()

    '    Try
    '        addEmpCon = New OracleConnection(l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
    '        addEmpCon.Open()
    '        addEmpCmd = New OracleCommand("stu_pkg.port_mng_student", addEmpCon)
    '        addEmpCmd.CommandType = Data.CommandType.StoredProcedure
    '        addEmpCmd.Parameters.Add("P_MODULE_NAME", OracleType.VarChar, 10).Value = "PM"

    '        If Trim(rmtbMaskSSN.Text) <> "" Then
    '            addEmpCmd.Parameters.Add("P_FID_SSN", OracleType.VarChar, 12).Value = rmtbMaskSSN.Text
    '        Else
    '            addEmpCmd.Parameters.Add("P_FID_SSN", OracleType.VarChar, 12).Value = "999999999"
    '        End If

    '        addEmpCmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = rtbFirstName.Text
    '        addEmpCmd.Parameters.Add("P_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = rtbMiddleName.Text
    '        addEmpCmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = rtbLastName.Text
    '        addEmpCmd.Parameters.Add("P_SUFFIX", OracleType.VarChar, 4).Value = rtbSuffix.Text
    '        addEmpCmd.Parameters.Add("P_BIRTH_DATE", OracleType.DateTime).Value = CDate(rtbDOB.Text).ToString("dd-MMM-yyyy")
    '        addEmpCmd.Parameters.Add("P_GENDER", OracleType.VarChar, 6).Value = ""
    '        addEmpCmd.Parameters.Add("P_ADDRESS1", OracleType.VarChar, 60).Value = rtbAddress1.Text
    '        addEmpCmd.Parameters.Add("P_ADDRESS2", OracleType.VarChar, 60).Value = rtbAddress2.Text
    '        addEmpCmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = rtbCity.Text
    '        addEmpCmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = rtbZipCode.Text
    '        addEmpCmd.Parameters.Add("P_HOME_PHONE", OracleType.VarChar, 60).Value = rtbHomePhoneNo.Text
    '        addEmpCmd.Parameters.Add("P_CELL_PHONE", OracleType.VarChar, 60).Value = rtbMobilePhoneNo.Text
    '        addEmpCmd.Parameters.Add("P_EMAIL", OracleType.VarChar, 60).Value = rtbEmail.Text

    '        If (rtbEnrollmentDate.Text <> "") Then
    '            addEmpCmd.Parameters.Add("P_ENROLLMENT_DATE", OracleType.DateTime).Value = CDate(rtbEnrollmentDate.Text).ToString("dd-MMM-yyyy")
    '        Else
    '            addEmpCmd.Parameters.Add("P_ENROLLMENT_DATE", OracleType.VarChar).Value = DBNull.Value
    '        End If

    '        addEmpCmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 10).Value = hfGrpID.Value
    '        addEmpCmd.Parameters.Add("P_MARITAL_STATUS", OracleType.VarChar, 12).Value = rtbMaritalStatus.Text
    '        addEmpCmd.Parameters.Add("P_PAYROLL_STATE_ID", OracleType.VarChar, 2).Value = rcbState.SelectedValue
    '        addEmpCmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.VarChar, 10).Value = DBNull.Value
    '        '   addEmpCmd.Parameters.Add("P_STU_CLASS_ID", OracleType.VarChar, 10).Value = hfStuClass.Value

    '        If chkInterFlag.Checked = "True" Then
    '            addEmpCmd.Parameters.Add("P_INTERNATIONAL_STUDENT_FLAG", OracleType.VarChar, 1).Value = "Y"
    '        Else
    '            addEmpCmd.Parameters.Add("P_INTERNATIONAL_STUDENT_FLAG", OracleType.VarChar, 1).Value = "N"
    '        End If

    '        addEmpCmd.Parameters.Add("P_STUDENT_ID", OracleType.VarChar, 20).Value = rtbStudentId.Text.Trim

    '        'If rcbSchoolofStudy.SelectedValue = "Select" Then
    '        '    addEmpCmd.Parameters.Add("P_SCH_OF_STU_ID", OracleType.VarChar, 10).Value = ""
    '        'Else
    '        addEmpCmd.Parameters.Add("P_SCH_OF_STU_ID", OracleType.VarChar, 10).Value = hfSchOfStudy.Value
    '        'End If

    '        'If rcbOnCampusHousing.SelectedValue = "Select" Then
    '        '    addEmpCmd.Parameters.Add("P_ON_CAMP_HOU_ID", OracleType.VarChar, 10).Value = ""
    '        'Else
    '        addEmpCmd.Parameters.Add("P_ON_CAMP_HOU_ID", OracleType.VarChar, 10).Value = hfOnCampHousing.Value
    '        '  End If


    '        addEmpCmd.Parameters.Add("P_HC_CHART_NUMBER", OracleType.VarChar, 30).Value = rtbHCChartNumber.Text

    '        If rcbPreferredProvider.SelectedValue = "Select" Then
    '            addEmpCmd.Parameters.Add("P_PM_RES_ID", OracleType.VarChar, 240).Value = DBNull.Value
    '        Else
    '            addEmpCmd.Parameters.Add("P_PM_RES_ID", OracleType.VarChar, 240).Value = rcbPreferredProvider.SelectedValue
    '        End If

    '        addEmpCmd.Parameters.Add("P_HC_NOTES", OracleType.VarChar, 4000).Value = rtbHCNotes.Text

    '        'If rcbEnrollmentType.SelectedValue = "Select" Then
    '        '    addEmpCmd.Parameters.Add("P_ENROLLMENT_TYPE", OracleType.VarChar, 20).Value = ""
    '        'Else
    '        addEmpCmd.Parameters.Add("P_ENROLLMENT_TYPE", OracleType.VarChar, 20).Value = rtbEnrollmentType.Text
    '        ' End If

    '        addEmpCmd.Parameters.Add("P_SPORT_ID", OracleType.VarChar, 10).Value = ""
    '        addEmpCmd.Parameters.Add("P_HEIGHT_FT", OracleType.VarChar, 1).Value = ""
    '        addEmpCmd.Parameters.Add("P_HEIGHT_INCHES", OracleType.VarChar, 2).Value = ""
    '        addEmpCmd.Parameters.Add("P_WEIGHT_LBS", OracleType.VarChar, 3).Value = ""
    '        addEmpCmd.Parameters.Add("P_PLAY_HEIGHT_FT", OracleType.VarChar, 1).Value = ""
    '        addEmpCmd.Parameters.Add("P_PLAY_HEIGHT_INCHES", OracleType.VarChar, 2).Value = ""
    '        addEmpCmd.Parameters.Add("P_PLAY_WEIGHT", OracleType.VarChar, 3).Value = ""
    '        addEmpCmd.Parameters.Add("P_JERSEY_NUMBER", OracleType.VarChar, 20).Value = ""
    '        addEmpCmd.Parameters.Add("P_SPORT_POS_ID", OracleType.VarChar, 10).Value = ""
    '        addEmpCmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = ""
    '        addEmpCmd.Parameters.Add("P_ADD_STU_PAGE_FLAG", OracleType.VarChar, 1).Value = "Y"
    '        STU_ID = New OracleParameter("P_STU_ID", OracleType.Number, 10)
    '        STU_ID.Direction = Data.ParameterDirection.InputOutput


    '        If hfStuID.Value = Nothing Then
    '            STU_ID.Value = OracleNumber.Null

    '        Else
    '            STU_ID.Value = Convert.ToInt32(hfStuID.Value)

    '        End If

    '        addEmpCmd.Parameters.Add(STU_ID)
    '        PTY_ID = New OracleParameter("P_PTY_ID", OracleType.Number, 10)
    '        PTY_ID.Direction = Data.ParameterDirection.InputOutput

    '        If l_pty_id <> 0 Then
    '            PTY_ID.Value = l_pty_id
    '        Else
    '            PTY_ID.Value = OracleNumber.Null
    '        End If

    '        addEmpCmd.Parameters.Add(PTY_ID)
    '        ADD_ID = New OracleParameter("P_ADD_ID", OracleType.Number, 10)
    '        ADD_ID.Direction = Data.ParameterDirection.InputOutput

    '        If hfAddID.Value <> 0 Then
    '            ADD_ID.Value = hfAddID.Value
    '        Else
    '            ADD_ID.Value = OracleNumber.Null
    '        End If

    '        addEmpCmd.Parameters.Add(ADD_ID)
    '        GRP_INS_ID = New OracleParameter("P_GRP_INS_ID", OracleType.Number, 10)
    '        GRP_INS_ID.Direction = Data.ParameterDirection.InputOutput

    '        If l_grp_ins_id <> 0 Then
    '            GRP_INS_ID.Value = l_grp_ins_id
    '        Else
    '            GRP_INS_ID.Value = OracleNumber.Null
    '        End If

    '        addEmpCmd.Parameters.Add(GRP_INS_ID)
    '        errMessage = New OracleParameter("P_MESSAGE", OracleType.VarChar, 500)
    '        errMessage.Direction = Data.ParameterDirection.Output
    '        addEmpCmd.Parameters.Add(errMessage)
    '        addEmpCmd.ExecuteNonQuery()
    '        addEmpCmd.Dispose()
    '        addEmpCon.Close()
    '        lblErrMsg.Text = errMessage.Value
    '    Catch ex As Exception
    '        lblErrMsg.Text = ex.Message.ToString()
    '    Finally
    '        '   Checking with connection. If it is open the close the connection.
    '        If CBool(addEmpCon.State) Then
    '            addEmpCmd.Dispose()
    '            addEmpCon.Close()
    '        End If
    '    End Try

    '    If errMessage.Value.ToString <> "SUCCESS" Then
    '        lblErrMsg.Text = "Problem in Saving Student Details, Please contact Administrator."
    '    Else
    '        l_stu_id = STU_ID.Value.ToString
    '    End If

    '    If errMessage.Value.ToString = "RECORD FOR THE SAME SSN ALREADY EXISTS" Then
    '        lblErrMsg.Text = "A person already exists in Blueocean with this SSN, please contact Customer Service to add this person to your company."
    '    ElseIf errMessage.Value.ToString = "SUCCESS" Then
    '        lblErrMsg.Visible = False
    '        Session("grp_ins_id") = GRP_INS_ID.Value.ToString()
    '        Session("emp_pty_id") = PTY_ID.Value.ToString()
    '        Session("p_add_id") = ADD_ID.Value.ToString()

    '        Try
    '            con.Open()
    '            Dim cmd As New OracleCommand("SELECT stu_id FROM students WHERE pty_id=" & PTY_ID.Value.ToString(), con)
    '            hfStuID.Value = cmd.ExecuteScalar.ToString()
    '            cmd.Dispose()
    '            con.Close()
    '        Catch ex As Exception
    '            lblErrMsg.Text = "Problem in getting Student Record. Please contact Administrator"
    '        Finally

    '            If CBool(con.State) Then
    '                cmd.Dispose()
    '                con.Close()
    '            End If

    '        End Try


    '    End If
    ' ''End Sub

    'Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click
    '    Try

    '        l_stu_id = hfStuID.Value

    '        'birthDate = Convert.ToDateTime(rdpDOB.SelectedDate).ToShortDateString()

    '        'If Now.Date < birthDate Then
    '        '    lblErrMsg.Text = "Please enter Birth Date"
    '        'ElseIf CDate(rdpDOB.SelectedDate) >= CDate(rdpEnrollmentDate.SelectedDate) Then
    '        '    lblErrMsg.Text = "Enrollment Date must be greater than DOB"
    '        'Else
    '        '  insert_emp()
    '        'End If

    '    Catch ex As Exception
    '        ' lblErrMsg.Text = "Problem in Saving Student Details, Please contact Administrator."
    '    End Try
    'End Sub

    'Protected Sub rcbClass_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbClass.ItemDataBound
    '    e.Item.Attributes.Add("gray_flag", e.Item.DataItem("gray_flag").ToString)
    'End Sub

    'Protected Sub rcbClass_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rcbClass.PreRender
    '    Dim rcbClass As RadComboBox = TryCast(sender, RadComboBox)
    '    For Each item As RadComboBoxItem In rcbClass.Items
    '        item.Enabled = True
    '        If item.Attributes("gray_flag") = "Y" And item.Value <> "Select" Then
    '            item.Enabled = False
    '            Exit For
    '        End If
    '    Next
    'End Sub

End Class

