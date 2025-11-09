'================================================================================================================================
' Purpose : To show the Errors in Download Tab in SetupPMGrouplists.aspx
''
''  This user control is being called from the following page:
'' 
'' Page Name                         Menu Name
'' -------------------------------------------------------------------------------------------
'' SetupPMGrouplists.aspx               PM

'      Who                  When           What
''   --------              -------         -------
''    Yogesh              11-June-15        Intial

''    Yogesh              01-Sep-15        Fixed the Ajax and alignment issue

''    Yogesh              01-Sep-15        Fixed the page load issue

''    Yogesh              23-Dec-15        Fixed the Filter lower case issue.
''                                         Modification history Reviewed by Prasanna. 
''
'' Mohanapriya            10-Apr-20        Changed to Char datatype from Varchar in output oracle parameter for cloud migration
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Partial Class Tools_ucDownloadControl
    Inherits System.Web.UI.UserControl
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim msg As OracleParameter

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsStuBatchErrors.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupDownloadModel")
        edsStuIntError.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMGroupDownloadModel")
    End Sub
    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgStuIntErrors.MasterTableView.GetColumn("STUDENT_ID").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("MIDDLE_INITIAL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("BIRTH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgStuIntErrors.MasterTableView.GetColumn("GENDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("MARITAL_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("ENROLLMENT_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgStuIntErrors.MasterTableView.GetColumn("ENROLLMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("EMAIL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("CELL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("CLASS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("SCHOOL_OF_STUDY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("ON_CAMPUS_HOUSING").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("SPORT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("SPORT_POSITION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("INTERNATIONAL_STUDENT_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("ADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("ADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PRI_EMERGENCY_CONTACT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PRI_CONTACT_RELATIONSHIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PRI_CONTACT_CELL_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PRI_CONTACT_WORK_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PRI_CONTACT_HOME_PHONE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PAR_GUARD_FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PAR_GUARD_LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PAR_GUARD_RELATIONSHIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PAR_GUARD_GENDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PAR_GUARD_MARITAL_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PERMANENT_ADDRESS1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PERMANENT_ADDRESS2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PERMANENT_CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PERMANENT_STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PERMANENT_ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgStuIntErrors.MasterTableView.GetColumn("PERMANENT_COUNTRY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsStuIntError_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStuIntError.Selecting
        Dim rgBatchID As RadGrid = TryCast(Me.Page.FindControl("rgBatches"), RadGrid)
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgStuIntErrors.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgStuIntErrors, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += " EXISTS (SELECT 1 FROM student_batch_errors AS sbe WHERE sbe.STU_BCH_ID = " & If(rgBatchID.SelectedValue Is Nothing, "0", rgBatchID.SelectedValue) & " AND  sbe.stu_int_id = it.stu_int_id)"

    End Sub
    Protected Sub edsStuBatchErrors_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStuBatchErrors.Selecting
        Dim rgBatchID As RadGrid = TryCast(Me.Page.FindControl("rgBatches"), RadGrid)
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += "it.stu_bch_id = " & If(rgBatchID.SelectedValue Is Nothing, "0", rgBatchID.SelectedValue) & " AND it.stu_int_id= " & If(rgStuIntErrors.SelectedValue Is Nothing, "0", rgStuIntErrors.SelectedValue)
    End Sub
    Protected Sub rgStuIntErrors_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgStuIntErrors.ItemCommand
        rgStuIntErrors.ClientSettings.Selecting.AllowRowSelect = True
        rgStuIntErrors.ClientSettings.EnablePostBackOnRowClick = True

        If e.CommandName = "RowClick" Then
            TryCast(Me.Page.FindControl("rwBatchErrors"), RadWindow).VisibleOnPageLoad = True
            rgBatchErrors.Rebind()
        End If
    End Sub

    Protected Sub rgStuIntErrors_PreRender(sender As Object, e As System.EventArgs) Handles rgStuIntErrors.PreRender
        If rgStuIntErrors.MasterTableView.Items.Count <> 0 And rgStuIntErrors.SelectedIndexes.Count = 0 And Not rgStuIntErrors.MasterTableView.IsItemInserted Then
            rgStuIntErrors.SelectedIndexes.Add(0)
            rgStuIntErrors.MasterTableView.Items(0).Selected = True
            rgStuIntErrors.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgStuIntErrors.SelectedIndexes.Count = 0 Then
            rgBatchErrors.Rebind()
        End If
    End Sub

    Protected Sub rbExpErrRecords_Click(sender As Object, e As System.EventArgs) Handles rbExpErrRecords.Click
        Dim rgBatchID As RadGrid = TryCast(Me.Page.FindControl("rgBatches"), RadGrid)
        Dim rpbGroups As RadPanelBar = DirectCast(Me.Page.FindControl("rpbGroups"), RadPanelBar)
        Dim rcbGrpNum As RadComboBox = DirectCast(rpbGroups.Items(0).FindControl("ucGroupForGrid1").FindControl("rcbGroup"), RadComboBox)
        Try
            Dim Query As String = " DECLARE " &
                                       " l_text          VARCHAR2(4000) ; " &
                                       " l_hdr           VARCHAR2(4000); " &
                                       " l_tab           VARCHAR2(1) := CHR(9) ; " &
                                       " l_emer_contact_fname VARCHAR2(60) ; " &
                                       " l_emer_contact_lname VARCHAR2(60) ; " &
                                       " file_location   VARCHAR2(256) := ecs_pkg.get_blob_dir('DB') ; " &
                                       " l_filename      VARCHAR2(128) ; " &
                                       " file_id         UTL_FILE.file_type; " &
                           " BEGIN " &
                           " BEGIN " &
                                   " /*file_location := SUBSTR(file_location, 1, length(file_location)-1) ;*/ " &
                                   " l_filename := 'load_errors_' || :P_GRP_NUM || TO_CHAR(sysdate, 'MMDDRRRRHHMISSAM') || '.txt' ; " &
                                   " file_id := UTL_FILE.fopen(file_location, l_filename, 'W');  " &
                                   " l_hdr := ' Student Id  First Name  Middle Initial  Last Name	Birthdate	Gender	Marital Status	Email	Home Phone '" &
                                           " || 'Cell Phone	Local Address Line 1	Local Address Line 2	Local City	Local State	Local Zip	Class	' " &
                                           " || 'Social Security Number	International	Enrollment Type	Enrollment date	Sport	School	On campus housing	' " &
                                           " || 'Emergency Contact First Name	Emergency Contact Last Name	Emergency Contact Relationship	Emergency Home Phone	' " &
                                           " || 'Emergency Work Phone	Emergency Cell Phone	Parent Guardian Last Name	Parent Guardian First Name	' " &
                                           " || 'Parent Guardian Relationship	Parent Guardian Gender	Parent Guardian Marital Status	Permanent Address Line 1	' " &
                                           " || 'Permanent Address Line 2	Permanent City	Permanent State	Permanent Zip	Permanent Country' ; " &
                       " UTL_FILE.put_line(file_id, l_hdr); " &
                                   " FOR rec IN (  " &
                                                       " SELECT  " &
                                                                " * " &
                                                          " FROM  " &
                                                                   " student_interface si " &
                                                         " WHERE  " &
                                                                    " EXISTS (SELECT	 1  " &
                                                                            " FROM  " &
                                                                                " student_batch_errors  sbe " &
                                                                            " WHERE  " &
                                                                               " sbe.STU_BCH_ID = :P_STU_BCH_ID " &
                                                                               " AND  sbe.stu_int_id = si.stu_int_id ) " &
                                                " ) " &
                   " LOOP " &
                            " IF rec.pri_emergency_contact IS NOT NULL THEN " &
                                           " l_emer_contact_fname := SUBSTR(rec.pri_emergency_contact, 1, " &
                                           " INSTR(rec.pri_emergency_contact, ' ')-1) ; " &
                                           " l_emer_contact_lname := SUBSTR(rec.pri_emergency_contact, " &
                                            " INSTR(rec.pri_emergency_contact, ' ') - " &
                                            " LENGTH(rec.pri_emergency_contact)) ; " &
                            " END IF ; " &
                 " l_text := rec.student_id                    || l_tab || " &
                 " rec.first_name                              || l_tab || " &
                 " rec.middle_initial                          || l_tab || " &
                 " rec.last_name                               || l_tab || " &
                 " TO_CHAR(rec.birth_date, 'MM-DD-RRRR')       || l_tab || " &
                 " rec.gender                                  || l_tab || " &
                 " rec.marital_status                          || l_tab || " &
                 " rec.email                                   || l_tab || " &
                 " rec.phone                                   || l_tab || " &
                 " rec.cell                                    || l_tab || " &
                 " rec.address1                                || l_tab || " &
                 " rec.address2                                || l_tab || " &
                 " rec.city                                    || l_tab || " &
                 " rec.state                                   || l_tab || " &
                 " rec.zip                                     || l_tab || " &
                 " rec.class                                   || l_tab || " &
                 " rec.ssn                                     || l_tab || " &
                 " rec.international_student_flag              || l_tab || " &
                 " rec.enrollment_type                         || l_tab || " &
                 " TO_CHAR(rec.enrollment_date, 'MM-DD-RRRR')  || l_tab || " &
                 " rec.sport                                   || l_tab || " &
                 " rec.school_of_study                         || l_tab || " &
                 " rec.on_campus_housing                       || l_tab || " &
                 " l_emer_contact_fname                        || l_tab || " &
                 " l_emer_contact_lname                        || l_tab || " &
                 " rec.pri_contact_relationship                || l_tab || " &
                 " rec.pri_contact_home_phone                  || l_tab || " &
                 " rec.pri_contact_work_phone                  || l_tab || " &
                 " rec.pri_contact_cell_phone                  || l_tab || " &
                 " rec.par_guard_last_name                     || l_tab || " &
                 " rec.par_guard_first_name                    || l_tab || " &
                 " rec.par_guard_relationship                  || l_tab || " &
                 " rec.par_guard_gender                        || l_tab || " &
                 " rec.par_guard_marital_status                || l_tab || " &
                 " rec.permanent_address1                      || l_tab || " &
                 " rec.permanent_address2                      || l_tab || " &
                 " rec.permanent_city                          || l_tab || " &
                 " rec.permanent_state                         || l_tab || " &
                 " rec.permanent_zip                           || l_tab || " &
                 " rec.permanent_country ; " &
               " UTL_FILE.put_line(file_id, l_text); " &
           " END LOOP; " &
           " UTL_FILE.fclose(file_id);   " &
          " END; " &
          " :P_OUT_FILE := l_filename ; " &
       " END; "

            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_STU_BCH_ID", OracleType.Number, 10).Value = rgBatchID.SelectedValue
            cmd.Parameters.Add("P_GRP_NUM", OracleType.VarChar, 10).Value = rcbGrpNum.Text
            msg = New OracleParameter("P_OUT_FILE", OracleType.Char, 120)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            Dim errFile As String = Session("blob_dir") & msg.Value.ToString

            Dim _FileName As String


            If File.Exists(errFile) Then
                _FileName = msg.Value.ToString
            Else
                _FileName = Server.MapPath("EmptyFile.txt")
            End If

            Response.Clear()
            Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
            If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".txt" Then
                Response.ContentType = "application/pdf"
            Else
                Response.ContentType = "application/octet-stream"

            End If
            If File.Exists(errFile) Then
                Response.TransmitFile(errFile)
            End If
            Response.End()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in exporting errors")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    
End Class
