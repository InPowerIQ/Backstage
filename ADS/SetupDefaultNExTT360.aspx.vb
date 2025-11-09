''================================================================================================================================
'' Purpose : To set the Default color,siren,delay image in NExTT360 Screen

''   Who                      When           What
'' --------                 ---------      ---------
'' Vijaya Vaishnavi.J.M     27-Sep-17       Initial
'' Vijaya Vaishnavi.J.M     15-Feb-18       rcbWeightDisplay is display off, SaveDefaultRecord function - P_WEIGHT_DISPLAY 
'' Vijaya Vaishnavi.J.M     12-Mar-18       Added NXT_360_LOGO_FILE_NAME, NXT_360_LOGO in Getcolors and MNG_NXT360_GRP_SETUP Procedure
'' Vijaya Vaishnavi.J.M     21-Mar-18       Change the MaxFileSize to 1024000 in rauNExTT360Logo, Added Peak,Average for Default force/velocity display
'' Vijaya Vaishnavi.J.M     30-Mar-18       Added two separate tab for NExTT360 setup and Group setup, squat type option group level.
'' Vijaya Vaishnavi.J.M     01-Jun-18       Added Allow App View Flag in Group Setup tab.
'' Sangeetha.M              29-Nov-18       Changed the NExTT360 Screen Setup tab name to KONGiQ Setup.
'' Saranya. A               04-Jan-19       Fixed the Group Combo Box value change production issue.
'' Bilal. J                 29-Jan-19       Added the rcbTeamEventCalenderTimes in Group Setup tab
''                                          changed the checkBox - cbAppViewFlag and chkRobotFlag captions.
'' Monica.V.K,              22-Feb-19       Added a Checkbox for Rack Wallpaper.
'' Yogesh Kumar.K.G
'' Ramsekar. K              26-Feb-19       Caption changes for Wallpaper.
'' ArunPrasad               05-Mar-19       Added "Parental approval required?" Flag in Setup Default KONGiQ Screen - Group Setup
'' Saranya. A               15-Mar-19       Changed the group combo box into search groups.
'' Saranya. A               18-Mar-19       Revert back search groups changes and fixed the grp_id problem(production issue).
'' Muthukaalai G            07-Jun-19       Changes made for Speed Label.
'' Ramsekar K               19-Jun-19       Changed oracle connenction.
'' Nandhinidevi             29-Jul-19       Added Unit of Measurements in Group setup tab for Imperial vs Metric Changes .
'' Rubina A                 08-Nov-19       Added P_PRF_DESKTOP_IMAGE_FLAG, P_PRF_LOGO_FILE_NAME, P_PRF_DESKTOP_IMAGE_NAME parameters in SaveDefaultRecord() and rbSaveWorkout_Click().
'' Abinaya B                26-Nov-2019     changed the fields(Barbell Weight and Load Increment Weight) to mandatory.
'' Vinith C                 18-Nov-19       Changes made for KIOSK Wellness Survey. 
'' Nandhinidevi             13-Mar-2020     Added Username, Password for Kinetisense 
'' Sruthi G                 27-Mar-2020     Cloud migration

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Drawing.Color
Imports System.IO
Imports System.Drawing
Imports System.Data
Imports System.Threading
Imports System.Web.Services

Partial Class ADS_SetupDefaultNExTT360
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg As New OracleParameter
    Dim l_OracleConnStr As New ConnString


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If Page.IsPostBack = False Then
            GetColors()
        End If
        If Session("blobDirectory") Is Nothing Then
            Session("blobDirectory") = GetBlobDirectory()
        End If
        Dim item As RadPageView = DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView)

        If TryCast(item.FindControl("rcbWeightDisplay"), RadComboBox).SelectedValue = "ONE_SIDE_WGT" Then
            TryCast(item.FindControl("tbload"), TextBox).Text = "Bar Load (Each Side)"
            TryCast(item.FindControl("tbweight"), TextBox).Text = "30 lbs"
        Else
            TryCast(item.FindControl("tbload"), TextBox).Text = "Bar Load"
            TryCast(item.FindControl("tbweight"), TextBox).Text = "105 lbs"
        End If
        If hfTimeoutSireFile.Value = "" Then
            TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).Localization.Select = "Add Siren"
        End If
        If hfTimeoutImgFileName.Value = "" Then
            TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).Localization.Select = "Add Timeout Picture"
        End If
        If hfNExTT360Logo.Value = "" Then
            TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).Localization.Select = "Add Logo"
        End If
        'show school only
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y" ' Added by Nandhinidevi on 08-Aug-2019 - For Showing School Only
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.Focus()
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroupNum_SelectedIndexChanged"
        rcbGroup.OnClientDropDownClosed = "rcbGroupNum_OnClientDropDownClosed"
        rcbGroup.OnClientKeyPressing = "rcbGroupNum_OnClientKeyPressing"
        rcbGroup.TabIndex = "1"

        'Added by Nandhinidevi on 08-Aug-2019 for Imperial vs Metric Changes
        If Not Page.IsPostBack Then
            Dim l_constr As New ConnString
            Dim da As New OracleDataAdapter
            Dim ds As New DataSet()
            Dim result As String = "SUCCESS"
            Try
                con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                con.Open()
                Dim Query As String = "SELECT " &
                                          " test_code " &
                                          " , result_format_uom " &
                                  " FROM " &
                                          " conditioning_tests " &
                                  " WHERE " &
                                          " test_code IN ('BOD_WT','BOD_HT','WS') " &
                                  " ORDER BY " &
                                          " test_code "

                cmd = New OracleCommand(Query, con)
                da.SelectCommand = cmd
                da.Fill(ds)

                For Each dr As DataRow In ds.Tables(0).Rows
                    result = result + "|" + dr("result_format_uom")
                Next

                If result.Split("|")(1) = "FEET_INCHES" Then
                    lblUOMHeightValue.Text = "Feet and Inches"
                ElseIf result.Split("|")(1) = "FEET" Then
                    lblUOMHeightValue.Text = "Feet"
                ElseIf result.Split("|")(1) = "INCHES" Then
                    lblUOMHeightValue.Text = "Inches"
                End If

                If result.Split("|")(2) = "LBS" Then
                    lblUOMWeightValue.Text = "Pounds"
                    lblBarbellUnits.Text = "lbs"
                    lblIncrementUnits.Text = "lbs"
                End If

                If result.Split("|")(3) = "INCHES" Then
                    lblUOMWingspanValue.Text = "Inches"
                End If

                hfHeightUOM.Value = result.Split("|")(1)
                hfWeightUOM.Value = result.Split("|")(2)
                hfWingspanUOM.Value = result.Split("|")(3)

            Catch ex As Exception
                result = ex.Message.ToString.Replace("""", "'")
            Finally
                da.Dispose()
                cmd.Dispose()
                con.Close()
                ds.Dispose()
                ds.Clear()
            End Try
        End If
        rtbPassword.TextMode = TextBoxMode.Password
        imgShowHidePwd.ImageUrl = "~/Picture/ShowPwd.png"
        rbCancelWorkout.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Private Sub GetColors()
        Dim dr As OracleDataReader
        Dim blobDir As String = GetBlobDirectory()
        Dim item As RadPageView = DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView)
        Try
            con.Open()
            'Query change - UOM columns Added by Nandhinidevi on 08-Aug-2019 for Imperial vs Metric Changes
            Dim Query As String = " SELECT " &
                                          " ns.nxt_360_grp_set_id" &
                                          " , ns.robot_flag " &
                                          " , ns.mandate_exe_order_flag " &
                                          " , ns.default_color_flag " &
                                          " , ns.name_bg_color " &
                                          " , ns.name_fore_color " &
                                          " , ns.exercise_bg_color " &
                                          " , ns.exercise_fore_color " &
                                          " , ns.work_bg_color " &
                                          " , ns.work_fore_color " &
                                          " , ns.set_rep_bg_color " &
                                          " , ns.set_rep_fore_color " &
                                          " , ns.curr_weight_bg_color " &
                                          " , ns.curr_weight_fore_color " &
                                          " , ns.timeout_image_flag " &
                                          " , ns.timeout_siren_flag " &
                                          " , ns.weight_display " &
                                          " , NVL2(ns.timeout_image_file_name, nxt_360_pkg.get_nxt_timeout_file(NULL, 'IMAGE'), NULL)  timeout_image_file_name " &
                                          " , NVL2(ns.timeout_siren_file_name, nxt_360_pkg.get_nxt_timeout_file(NULL, 'SIREN'), NULL)  timeout_siren_file_name " &
                                          " , ns.timeout_image " &
                                          " , ns.timeout_siren " &
                                          " , NVL2(ns.nxt_360_logo_file_name, nxt_360_pkg.get_nxt_timeout_file(NULL, 'LOGO'), NULL)    nxt_360_logo_file_name " &
                                          " , ns.nxt_360_logo " &
                                          " , ns.dflt_vel_for_disp" &
                                          " , ns.Squat_type" &
                                          " , ns.allow_app_view_flag" &
                                          " , ns.rack_desktop_image_flag " &
                                          " , ns.parent_approval_req_flag" &
                                          " , ns.unit_of_measurement " &
                                          " , ns.weight_uom " &
                                          " , ns.height_uom " &
                                          " , ns.wingspan_uom " &
                                          " , ns.barbell_weight " &
                                          " , ns.load_increment_wt " &
                                " FROM " &
                                        " nextt_360_group_setup ns" &
                                " WHERE " &
                                        " default_color_flag = 'Y' "

            cmd = New OracleCommand(Query, con)
            dr = cmd.ExecuteReader
            dr.Read()

            If dr("timeout_image_flag").ToString = "Y" Then
                TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = True
            Else
                TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = False
            End If

            If dr("timeout_image").ToString <> "" Then
                TryCast(item.FindControl("rbiImgTimeoutImage"), RadBinaryImage).DataValue = dr("timeout_image")
            End If

            hfTimeoutImgFileName.Value = dr("timeout_image_file_name").ToString

            If hfTimeoutImgFileName.Value <> "" Then
                TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).Localization.Select = "Change Timeout Picture"
            Else
                TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).Localization.Select = "Add Timeout Picture"
            End If

            If dr("timeout_siren_flag").ToString = "Y" Then
                TryCast(item.FindControl("cbSirenFlag"), CheckBox).Checked = True
            Else
                TryCast(item.FindControl("cbSirenFlag"), CheckBox).Checked = False
            End If

            If dr("rack_desktop_image_flag").ToString = "Y" Then
                TryCast(item.FindControl("cbDesktopFlag"), CheckBox).Checked = True
            Else
                TryCast(item.FindControl("cbDesktopFlag"), CheckBox).Checked = False
            End If

            hfTimeoutSireFile.Value = dr("timeout_siren_file_name").ToString
            If dr("timeout_siren").ToString <> "" Then
                If dr("timeout_siren").Length > 0 Then
                    TryCast(item.FindControl("ImgPlay"), ImageButton).Style("display") = ""
                End If
            End If

            If hfTimeoutSireFile.Value <> "" Then
                TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).Localization.Select = "Change Siren"
            Else
                TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).Localization.Select = "Add Siren"
            End If

            If dr("nxt_360_logo").ToString <> "" Then
                TryCast(item.FindControl("rbiNExTT360Logo"), RadBinaryImage).DataValue = dr("nxt_360_logo")
            End If

            hfNExTT360Logo.Value = dr("nxt_360_logo_file_name").ToString

            If hfNExTT360Logo.Value <> "" Then
                TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).Localization.Select = "Change Logo"
            Else
                TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).Localization.Select = "Add Logo"
            End If

            TryCast(item.FindControl("rcbForeVelocity"), RadComboBox).SelectedValue = dr("dflt_vel_for_disp").ToString
            If dr("dflt_vel_for_disp").ToString = "PEAK" Then
                TryCast(item.FindControl("rcbForeVelocity"), RadComboBox).Text = "Peak"
            Else
                TryCast(item.FindControl("rcbForeVelocity"), RadComboBox).Text = "Average"
            End If

            '' Athlete Name Section
            TryCast(item.FindControl("rcpAthNameBackCol"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("name_bg_color").ToString)
            TryCast(item.FindControl("tbAthName"), TextBox).BackColor = TryCast(item.FindControl("rcpAthNameBackCol"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("rcpAthNameForeCol"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("name_fore_color").ToString)
            TryCast(item.FindControl("tbAthName"), TextBox).ForeColor = rcpAthNameForeCol.SelectedColor

            '' Exercise Section
            TryCast(item.FindControl("rcpTrainingBackClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("exercise_bg_color").ToString)
            TryCast(item.FindControl("tbExercise"), TextBox).BackColor = TryCast(item.FindControl("rcpTrainingBackClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("tbmaxcurrent"), TextBox).BackColor = TryCast(item.FindControl("rcpTrainingBackClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("rcpTrainingForeClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("exercise_fore_color").ToString)
            TryCast(item.FindControl("tbExercise"), TextBox).ForeColor = TryCast(item.FindControl("rcpTrainingForeClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("tbmaxcurrent"), TextBox).ForeColor = TryCast(item.FindControl("rcpTrainingForeClr"), RadColorPicker).SelectedColor

            '' Work and Power Section   
            TryCast(item.FindControl("rcpVelForceBackClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("work_bg_color").ToString)
            TryCast(item.FindControl("tbworkpwr"), TextBox).BackColor = TryCast(item.FindControl("rcpVelForceBackClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("rcpVelForceForeClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("work_fore_color").ToString)
            TryCast(item.FindControl("tbworkpwr"), TextBox).ForeColor = rcpVelForceForeClr.SelectedColor

            '' Set and Rep Section 
            TryCast(item.FindControl("rcpsetsBackClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("set_rep_bg_color").ToString)
            TryCast(item.FindControl("tbsetsreps"), TextBox).BackColor = TryCast(item.FindControl("rcpsetsBackClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("tbsetrepcount"), TextBox).BackColor = TryCast(item.FindControl("rcpsetsBackClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("set_rep_fore_color").ToString)
            TryCast(item.FindControl("tbsetsreps"), TextBox).ForeColor = TryCast(item.FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("tbsetrepcount"), TextBox).ForeColor = TryCast(item.FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor

            '' Current Wt Section 
            TryCast(item.FindControl("rcpLoadWeightBackClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("curr_weight_bg_color").ToString)
            TryCast(item.FindControl("tbweight"), TextBox).BackColor = TryCast(item.FindControl("rcpLoadWeightBackClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("tbload"), TextBox).BackColor = TryCast(item.FindControl("rcpLoadWeightBackClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("rcpLoadWeightForeClr"), RadColorPicker).SelectedColor = ColorTranslator.FromHtml("#" + dr("curr_weight_fore_color").ToString)
            TryCast(item.FindControl("tbweight"), TextBox).ForeColor = TryCast(item.FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor
            TryCast(item.FindControl("tbload"), TextBox).ForeColor = TryCast(item.FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor

            If dr("weight_display").ToString = "ONE_SIDE_WGT" Then
                TryCast(item.FindControl("rcbWeightDisplay"), RadComboBox).SelectedValue = "ONE_SIDE_WGT"
                TryCast(item.FindControl("tbload"), TextBox).Text = "Bar Load (Each Side)"
                TryCast(item.FindControl("tbweight"), TextBox).Text = "30 lbs"
            Else
                TryCast(item.FindControl("rcbWeightDisplay"), RadComboBox).SelectedValue = "TOTAL_WGT"
                TryCast(item.FindControl("tbload"), TextBox).Text = "Bar Load"
                TryCast(item.FindControl("tbweight"), TextBox).Text = "105 lbs"
            End If
            TryCast(item.FindControl("lblnxt_360_grp_set_id"), Label).Text = dr("nxt_360_grp_set_id").ToString
            TryCast(item.FindControl("lblnxt_360_grp_set_id"), Label).Style("display") = "none"

            'Added by Nandhinidevi on 22-Aug-2019 - For MetricVsImperial Changes
            TryCast(item.FindControl("rcbUOMSetup"), RadComboBox).SelectedValue = dr("unit_of_measurement")
            TryCast(item.FindControl("hfHeightUOM"), HiddenField).Value = dr("height_uom")
            TryCast(item.FindControl("hfWeightUOM"), HiddenField).Value = dr("weight_uom")
            TryCast(item.FindControl("hfWingspanUOM"), HiddenField).Value = dr("wingspan_uom")
            TryCast(item.FindControl("rntbBarbell"), RadNumericTextBox).Text = dr("barbell_weight")
            TryCast(item.FindControl("rntbLoadWeight"), RadNumericTextBox).Text = dr("load_increment_wt")

            dr.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Private Function GetBlobDirectory() As String
        Dim dt As New Data.DataTable
        Dim blobPath As String = ""
        Try
            con.Open()
            cmd = New OracleCommand("select ECS_PKG.GET_BLOB_DIR('PORTAL') BlobPath from dual", con)
            dt.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()
            For rowIndex As Integer = 1 To dt.Rows.Count
                blobPath = dt.Rows(rowIndex - 1)("BlobPath")
            Next
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return blobPath
    End Function

    Protected Sub SaveDefaultRecord(ByVal filename As String, ByVal sirensound As String, ByVal LogoFileName As String)
        Dim TimeoutImgFileName, TimeoutSireFile, NExTTLogoFileName, RackDesktopImgFileName As New OracleParameter
        Dim cmd As New OracleCommand
        Dim msg As New OracleParameter
        Dim item As RadPageView = DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            RadAjaxManager.GetCurrent(Me.Page).Alert("Session Expired")
        End If

        If TryCast(item.FindControl("cbSirenFlag"), CheckBox).Checked = True And TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = True Then
            If hfTimeoutSireFile.Value = "" And hfTimeoutImgFileName.Value = "" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Please select siren and picture")
            End If
        ElseIf TryCast(item.FindControl("cbSirenFlag"), CheckBox).Checked = True Then
            If hfTimeoutSireFile.Value = "" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Please select siren")
            End If
        ElseIf TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = True Then
            If hfTimeoutImgFileName.Value = "" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Please select picture")
            End If
        End If

        Try
            con.Open()
            cmd = New OracleCommand("NXT_360_PKG.MNG_NXT360_GRP_SETUP", con)
            cmd.CommandType = CommandType.StoredProcedure

            cmd.Parameters.Add("P_MANDATE_EXE_ORDER_FLAG", OracleType.VarChar, 1).Value = "N"
            cmd.Parameters.Add("P_ROBOT_FLAG", OracleType.VarChar, 1).Value = "Y"
            cmd.Parameters.Add("P_NAME_BG_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpAthNameBackCol"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_NAME_FORE_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpAthNameForeCol"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_EXERCISE_BG_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpTrainingBackClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_EXERCISE_FORE_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpTrainingForeClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_WORK_BG_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpVelForceBackClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_WORK_FORE_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpVelForceForeClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_SET_REP_BG_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpsetsBackClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_SET_REP_FORE_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_CURR_WEIGHT_BG_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpLoadWeightBackClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_CURR_WEIGHT_FORE_COLOR", OracleType.VarChar, 10).Value = TryCast(item.FindControl("rcpLoadWeightForeClr"), RadColorPicker).SelectedColor.Name.ToString
            cmd.Parameters.Add("P_WEIGHT_DISPLAY", OracleType.VarChar, 20).Value = "TOTAL_WGT"
            cmd.Parameters.Add("P_TIMEOUT_IMAGE_FLAG", OracleType.VarChar, 1).Value = IIf(TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = True And filename <> "", "Y", "N")
            cmd.Parameters.Add("P_TIMEOUT_SIREN_FLAG", OracleType.VarChar, 1).Value = IIf(TryCast(item.FindControl("cbSirenFlag"), CheckBox).Checked = True And sirensound <> "", "Y", "N")
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.VarChar, 1).Value = DBNull.Value
            cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 1).Value = DBNull.Value
            cmd.Parameters.Add("P_DFLT_VEL_FOR_DISP", OracleType.VarChar, 20).Value = TryCast(item.FindControl("rcbForeVelocity"), RadComboBox).SelectedValue
            cmd.Parameters.Add("P_PRF_DESKTOP_IMAGE_FLAG", OracleType.VarChar, 1).Value = ""
            cmd.Parameters.Add("P_PRF_LOGO_FILE_NAME", OracleType.VarChar, 60).Value = ""
            cmd.Parameters.Add("P_PRF_DESKTOP_IMAGE_NAME", OracleType.VarChar, 60).Value = ""

            TimeoutImgFileName = New OracleParameter("P_TIMEOUT_IMAGE_FILE_NAME", OracleType.Char, 120)
            TimeoutImgFileName.Direction = ParameterDirection.InputOutput
            If filename <> "" Then
                TimeoutImgFileName.Value = filename
            Else
                TimeoutImgFileName.Value = DBNull.Value
            End If
            cmd.Parameters.Add(TimeoutImgFileName)

            TimeoutSireFile = New OracleParameter("P_TIMEOUT_SIREN_FILE_NAME", OracleType.Char, 120)
            TimeoutSireFile.Direction = ParameterDirection.InputOutput
            If sirensound <> "" Then
                TimeoutSireFile.Value = sirensound
            Else
                TimeoutSireFile.Value = DBNull.Value
            End If
            cmd.Parameters.Add(TimeoutSireFile)

            NExTTLogoFileName = New OracleParameter("P_NXT_360_LOGO_FILE_NAME", OracleType.VarChar, 60)
            NExTTLogoFileName.Direction = ParameterDirection.Input
            If LogoFileName <> "" Then
                NExTTLogoFileName.Value = LogoFileName
            Else
                NExTTLogoFileName.Value = DBNull.Value
            End If
            cmd.Parameters.Add(NExTTLogoFileName)

            cmd.Parameters.Add("P_SQUAT_TYPE", OracleType.VarChar, 20).Value = "NORMAL"
            cmd.Parameters.Add("P_ALLOW_APP_VIEW_FLAG", OracleType.VarChar, 1).Value = "N"
            cmd.Parameters.Add("P_DEFAULT_FLAG", OracleType.VarChar, 1).Value = "Y"

            cmd.Parameters.Add("P_RACK_DESKTOP_IMAGE_FLAG", OracleType.VarChar, 1).Value = IIf(TryCast(item.FindControl("cbDesktopFlag"), CheckBox).Checked = True, "Y", "N")
            cmd.Parameters.Add("P_SPEED_LABEL", OracleType.VarChar, 20).Value = "VELOCITY"
            RackDesktopImgFileName = New OracleParameter("P_RACK_DESKTOP_IMAGE_NAME", OracleType.Char, 120)
            RackDesktopImgFileName.Direction = ParameterDirection.InputOutput
            RackDesktopImgFileName.Value = DBNull.Value
            cmd.Parameters.Add(RackDesktopImgFileName)
            cmd.Parameters.Add("P_PARENT_APPROVAL_REQ_FLAG", OracleType.VarChar, 1).Value = "N"             ' Added by ArunPrasad on 05 Mar 2019
            'Added by Nandhinidevi on 05-Aug-2019 - For MetricVsImperial Changes
            cmd.Parameters.Add("P_UNIT_OF_MEASUREMENT", OracleType.VarChar, 30).Value = TryCast(item.FindControl("rcbUOMSetup"), RadComboBox).SelectedValue
            cmd.Parameters.Add("P_WEIGHT_UOM", OracleType.VarChar, 30).Value = TryCast(item.FindControl("hfWeightUOM"), HiddenField).Value
            cmd.Parameters.Add("P_HEIGHT_UOM", OracleType.VarChar, 30).Value = TryCast(item.FindControl("hfHeightUOM"), HiddenField).Value
            cmd.Parameters.Add("P_WINGSPAN_UOM", OracleType.VarChar, 30).Value = TryCast(item.FindControl("hfWingspanUOM"), HiddenField).Value
            cmd.Parameters.Add("P_BARBELL_WEIGHT", OracleType.Number, 6).Value = TryCast(item.FindControl("rntbBarbell"), RadNumericTextBox).Text
            cmd.Parameters.Add("P_LOAD_INCREMENT_WT", OracleType.Number, 6).Value = TryCast(item.FindControl("rntbLoadWeight"), RadNumericTextBox).Text

            'Added by Nandhinidevi on 16-Mar-2020 for Kinetisense Username and Password 
            cmd.Parameters.Add("P_KINETISENSE_USERNAME", OracleType.VarChar, 20).Value = ""
            cmd.Parameters.Add("P_KINETISENSE_PASSWORD", OracleType.VarChar, 20).Value = ""

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(msg)
            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            RackDesktopImgFileName.Value = RackDesktopImgFileName.Value.ToString().Trim()
            TimeoutSireFile.Value = TimeoutSireFile.ToString().Trim()
            TimeoutImgFileName.Value = TimeoutImgFileName.Value.ToString().Trim()

            If msg.Value.ToString = "SUCCESS" Then
                hfTimeoutImgFileName.Value = TimeoutImgFileName.Value.ToString
                hfTimeoutSireFile.Value = TimeoutSireFile.Value.ToString
                hfNExTT360Logo.Value = NExTTLogoFileName.Value.ToString

                If sirensound <> "" Then
                    TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).Localization.Select = "Change Siren"
                    lblsiren.Text = ""
                ElseIf TryCast(item.FindControl("cbSirenFlag"), CheckBox).Checked = True Then
                    lblsiren.Text = "Please select siren."
                Else
                    TryCast(item.FindControl("ImgPlay"), ImageButton).Style("display") = "none"
                    TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).Localization.Select = "Add Siren"
                    TryCast(item.FindControl("cbSirenFlag"), CheckBox).Checked = False
                End If
                If filename <> "" Then
                    TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).Localization.Select = "Change Timeout Picture"
                    lblUploadErr.Text = ""
                ElseIf TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = True Then
                    lblUploadErr.Text = "Please select picture."
                    TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = True
                Else
                    TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).Localization.Select = "Add Timeout Picture"
                    TryCast(item.FindControl("cbTimeoutFlag"), CheckBox).Checked = False
                End If

                If LogoFileName <> "" Then
                    TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).Localization.Select = "Change Logo"
                Else
                    TryCast(item.FindControl("ImgPlay"), ImageButton).Style("display") = "none"
                    TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).Localization.Select = "Add Logo"
                End If

                If TryCast(item.FindControl("rcbWeightDisplay"), RadComboBox).SelectedValue = "ONE_SIDE_WGT" Then
                    TryCast(item.FindControl("tbload"), TextBox).Text = "Bar Load (Each Side)"
                    TryCast(item.FindControl("tbweight"), TextBox).Text = "30 lbs"
                Else
                    TryCast(item.FindControl("tbload"), TextBox).Text = "Bar Load"
                    TryCast(item.FindControl("tbweight"), TextBox).Text = "105 lbs"
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.ToString)
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click
        SaveDefaultRecord(hfTimeoutImgFileName.Value, hfTimeoutSireFile.Value, hfNExTT360Logo.Value)
    End Sub

    Protected Sub rbCancel_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        GetColors()
    End Sub

    Protected Sub rcpAthNameForeCol_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbAthName"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpAthNameForeCol"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpAthNameBackCol_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbAthName"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpAthNameBackCol"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpTrainingForeClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbExercise"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpTrainingForeClr"), RadColorPicker).SelectedColor
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbmaxcurrent"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpTrainingForeClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpTrainingBackClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbExercise"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpTrainingBackClr"), RadColorPicker).SelectedColor
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbmaxcurrent"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpTrainingBackClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpVelForceForeClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbworkpwr"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpVelForceForeClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpVelForceBackClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbworkpwr"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpVelForceBackClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpsetsforeClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbsetsreps"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbsetrepcount"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpsetsforeClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpsetsBackClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbsetsreps"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpsetsBackClr"), RadColorPicker).SelectedColor
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbsetrepcount"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpsetsBackClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpLoadWeightForeClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbweight"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpLoadWeightForeClr"), RadColorPicker).SelectedColor
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbload"), TextBox).ForeColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpLoadWeightForeClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub rcpLoadWeightBackClr_ColorChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbweight"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpLoadWeightBackClr"), RadColorPicker).SelectedColor
        TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("tbload"), TextBox).BackColor = TryCast(DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView).FindControl("rcpLoadWeightBackClr"), RadColorPicker).SelectedColor
    End Sub

    Protected Sub imgSirenbtn_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        Dim sirenfilename As String = ""
        Dim sirenFilePath As String = ""
        Dim item As RadPageView = DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView)
        If TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).UploadedFiles.Count > 0 Then
            Dim fName As String = TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).UploadedFiles.Item(0).FileName
            Dim filname() As String = fName.Split("\")
            sirenfilename = filname(filname.Length - 1)
            Dim extFilename() As String = sirenfilename.Split(".")
            Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
            sirenfilename = "NExTT360siren_" + nRandom.Next.ToString + "." + extFilename(extFilename.Length - 1).ToString
            Dim uploadAttachFile As UploadedFile = TryCast(item.FindControl("rauSirenFile"), RadAsyncUpload).UploadedFiles.Item(0)
            sirenFilePath = Session("blobDirectory") + sirenfilename
            uploadAttachFile.SaveAs(sirenFilePath)
        End If
        SaveDefaultRecord(hfTimeoutImgFileName.Value, sirenfilename, hfNExTT360Logo.Value)
        GetColors()
    End Sub

    Protected Sub imgBtn_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)

        'Resizing and compressing the attached image
        Const bmpWidth = 150
        Const bmpHeight = 150
        Dim item As RadPageView = DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView)

        If (TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).UploadedFiles.Count > 0) Then
            Dim length As String = TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).UploadedFiles(0).InputStream.Length
            If length < 512000 Then
                Dim newWidth As Integer = bmpWidth
                Dim newHeight As Integer = bmpHeight

                Dim filName As String() = TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).UploadedFiles(0).FileName.Split("\")

                Dim upBmp As Bitmap = Bitmap.FromStream(TryCast(item.FindControl("rauTimeoutImage"), RadAsyncUpload).UploadedFiles(0).InputStream)
                Dim newBmp As Bitmap = New Bitmap(newWidth, newHeight, Imaging.PixelFormat.Format24bppRgb)
                newBmp.SetResolution(upBmp.HorizontalResolution, upBmp.VerticalResolution)

                Dim upWidth As Integer = upBmp.Width
                Dim upHeight As Integer = upBmp.Height

                Dim newX As Integer = 0
                Dim newY As Integer = 0

                Dim reduce As Decimal

                If upWidth > upHeight Then
                    reduce = newWidth / upWidth

                    newHeight = Int(upHeight * reduce)
                    newY = Int((bmpHeight - newHeight) / 2)

                ElseIf upWidth < upHeight Then
                    reduce = newHeight / upHeight

                    newWidth = Int(upWidth * reduce)
                    newX = Int((bmpWidth - newWidth) / 2)
                ElseIf upWidth = upHeight Then
                    reduce = newHeight / upHeight

                    newWidth = Int(upWidth * reduce)
                    newX = Int((bmpWidth - newWidth) / 2)
                    newY = Int((bmpHeight - newHeight) / 2)
                End If

                Dim newGraphic As Graphics = Graphics.FromImage(newBmp)

                Try
                    newGraphic.Clear(Color.Transparent)
                    newGraphic.SmoothingMode = Drawing2D.SmoothingMode.AntiAlias
                    newGraphic.InterpolationMode = Drawing2D.InterpolationMode.HighQualityBicubic
                    newGraphic.DrawImage(upBmp, newX, newY, newWidth, newHeight)
                    Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
                    Dim file_name As String = "NExTT360Jackass_" & nRandom.Next & ".jpeg"
                    Dim strFilePath As String = Session("blobDirectory") & file_name
                    newBmp.Save(strFilePath, Imaging.ImageFormat.Jpeg)
                    SaveDefaultRecord(file_name, hfTimeoutSireFile.Value, hfNExTT360Logo.Value)
                    GetColors()
                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    upBmp.Dispose()
                    newBmp.Dispose()
                    newGraphic.Dispose()
                End Try
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Maximum file size: 500KB")
            End If
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert("File not found")
        End If
    End Sub

    Protected Sub btnHiddenBtn_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnHiddenBtn.Click
        Dim sirenFile As New OracleParameter
        Dim BlobPath As String = ""
        Dim SirenFileNmae As String = ""
        Dim SrcSirenFilePath As String = ""
        Try
            con.Open()
            Dim query As String = "SELECT ecs_pkg.get_blob_dir('PORTAL') blobPath FROM dual "
            cmd = New OracleCommand(query, con)
            BlobPath = cmd.ExecuteScalar.ToString
            SrcSirenFilePath = BlobPath + hfTimeoutSireFile.Value
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Context.Response.Clear()
        Context.Response.ContentType = "audio/wav"
        Context.Response.AppendHeader("Content-Disposition", "attachment; filename=" + hfTimeoutSireFile.Value)
        Context.Response.TransmitFile(SrcSirenFilePath)
        Context.Response.End()
    End Sub

    Protected Sub imgLogo_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)

        'Resizing and compressing the attached image
        Dim item As RadPageView = DirectCast(rtsNExTT360.FindTabByValue("NExTT360Setup").PageView, RadPageView)

        If (TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).UploadedFiles.Count > 0) Then
            Dim length As String = TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).UploadedFiles(0).InputStream.Length
            If length < 1024000 Then
                Dim newWidth As Integer
                Dim newHeight As Integer

                Dim filName As String() = TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).UploadedFiles(0).FileName.Split("\")

                Dim upBmp As Bitmap = Bitmap.FromStream(TryCast(item.FindControl("rauNExTT360Logo"), RadAsyncUpload).UploadedFiles(0).InputStream)
                newWidth = upBmp.Width
                newHeight = upBmp.Height
                Dim newBmp As Bitmap = New Bitmap(newWidth, newHeight, Imaging.PixelFormat.Format24bppRgb)
                newBmp.SetResolution(upBmp.HorizontalResolution, upBmp.VerticalResolution)

                Dim upWidth As Integer = upBmp.Width
                Dim upHeight As Integer = upBmp.Height

                Dim newX As Integer = 0
                Dim newY As Integer = 0
                Dim newGraphic As Graphics = Graphics.FromImage(newBmp)

                Try
                    newGraphic.Clear(Color.Transparent)
                    newGraphic.SmoothingMode = Drawing2D.SmoothingMode.AntiAlias
                    newGraphic.InterpolationMode = Drawing2D.InterpolationMode.HighQualityBicubic
                    newGraphic.DrawImage(upBmp, newX, newY, newWidth, newHeight)
                    Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
                    Dim LogoFileName As String = "NExTT360Logo_" & nRandom.Next & ".jpeg"
                    Dim strFilePath As String = Session("blobDirectory") & LogoFileName
                    newBmp.Save(strFilePath, Imaging.ImageFormat.Jpeg)
                    SaveDefaultRecord(hfTimeoutImgFileName.Value, hfTimeoutSireFile.Value, LogoFileName)
                    GetColors()
                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    upBmp.Dispose()
                    newBmp.Dispose()
                    newGraphic.Dispose()
                End Try
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Maximum file size: 1MB")
            End If
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert("File not found")
        End If
    End Sub

    Protected Sub rtsNExTT360_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsNExTT360.TabClick
        If rtsNExTT360.SelectedTab.Value = "NExTT360Setup" Then
            GetColors()
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroupDetails(ByVal GrpId As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_constr As New ConnString
        Dim GroupDtls As OracleDataReader
        Dim result As String = ""
        Dim l_where As String = ""
        l_where = " ns.grp_id = " & GrpId & " OR ( NOT EXISTS ( SELECT 1 FROM nextt_360_group_setup WHERE grp_id = " & GrpId & ") " &
                                  " AND default_color_flag = 'Y' ) "

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            'Query change - UOM columns Added by Nandhinidevi on 08-Aug-2019 for Imperial vs Metric Changes
            'Query change - Kinetisense Username and Password columns added by Nandhinidevi on 13-Mar-2020
            Dim Query As String = " SELECT " &
                                          " ns.robot_flag " &
                                          " , ns.mandate_exe_order_flag " &
                                          " , ns.default_color_flag " &
                                          " , ns.name_bg_color " &
                                          " , ns.name_fore_color " &
                                          " , ns.exercise_bg_color " &
                                          " , ns.exercise_fore_color " &
                                          " , ns.work_bg_color " &
                                          " , ns.work_fore_color " &
                                          " , ns.set_rep_bg_color " &
                                          " , ns.set_rep_fore_color " &
                                          " , ns.curr_weight_bg_color " &
                                          " , ns.curr_weight_fore_color " &
                                          " , ns.timeout_image_flag " &
                                          " , ns.timeout_siren_flag " &
                                          " , ns.log_file_flag" &
                                          " , ns.weight_display " &
                                          " , NVL2(ns.timeout_image_file_name, nxt_360_pkg.get_nxt_timeout_file(ns.grp_id, 'IMAGE'), NULL) timeout_image_file_name " &
                                          " , NVL2(ns.timeout_siren_file_name, nxt_360_pkg.get_nxt_timeout_file(ns.grp_id, 'SIREN'), NULL) timeout_siren_file_name " &
                                          " , NVL2(ns.nxt_360_logo_file_name, nxt_360_pkg.get_nxt_timeout_file(ns.grp_id, 'LOGO'), NULL) nxt_360_logo_file_name " &
                                          " , NVL2(ns.rack_desktop_image_name, nxt_360_pkg.get_nxt_timeout_file(ns.grp_id, 'RACK_DESKTOP_IMG'), NULL) rack_desktop_image_name " &
                                          " , ns.dflt_vel_for_disp " &
                                          " , ns.squat_type" &
                                          " , ns.allow_app_view_flag" &
                                          " , ns.EVENT_CAL_START_TIME" &
                                          " , ns.rack_desktop_image_flag " &
                                          " , ns.parent_approval_req_flag" &
                                          " , ns.speed_label" &
                                          " , ns.unit_of_measurement " &
                                          " , DECODE(ns.unit_of_measurement " &
                                          "         , 'IMPERIAL', 'Imperial' " &
                                          "         , 'METRIC', 'Metric')   unit_of_measurement_disp " &
                                          " , ns.weight_uom " &
                                          " , DECODE(ns.weight_uom " &
                                          "         , 'LBS', 'Pounds' " &
                                          "         , 'KGS', 'Kilograms')     weight_uom_disp " &
                                          " , ns.height_uom " &
                                          " , DECODE(ns.height_uom " &
                                          "         , 'FEET_INCHES', 'Feet and Inches' " &
                                          "         , 'CENTIMETRES', 'Centimetres' )     height_uom_disp " &
                                          " , ns.wingspan_uom " &
                                          " , DECODE(ns.wingspan_uom " &
                                          "         , 'INCHES', 'Inches' " &
                                          "         , 'CENTIMETRES', 'Centimetres' ) wingspan_uom_disp " &
                                          " , ns.grp_id " &
                                          " , ns.barbell_weight " &
                                          " , ns.load_increment_wt " &
                                          " , ns.wellness_survey " &
                                          " , DECODE(ns.wellness_survey " &
                                          "         , 'APP_ONLY', 'App Only' " &
                                          "         , 'KIOSK_ONLY', 'Kiosk Only')   wellness_survey_disp " &
                                          " , ns.kinetisense_username " &
                                          " , ns.kinetisense_password " &
                              " FROM " &
                                  " nextt_360_group_setup ns" &
                              " WHERE " &
                                    l_where
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd = con.CreateCommand
            cmd.CommandText = Query
            GroupDtls = cmd.ExecuteReader

            If GroupDtls.HasRows Then
                GroupDtls.Read()
                result = String.Format("{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}|{9}|{10}|{11}|{12}|{13}|{14}|{15}|{16}|{17}|{18}|{19}|{20}|{21}|{22}|{23}|{24}|{25}|{26}|{27}|{28}|{29}|{30}|{31}|{32}|{33}|{34}|{35}|{36}|{37}|{38}|{39}|{40}|{41}|{42}",
                                       "SUCCESS", GroupDtls("robot_flag"), GroupDtls("mandate_exe_order_flag"), GroupDtls("default_color_flag"), GroupDtls("name_bg_color"), GroupDtls("name_fore_color"),
                                       GroupDtls("exercise_bg_color"), GroupDtls("exercise_fore_color"), GroupDtls("work_bg_color"), GroupDtls("work_fore_color"), GroupDtls("set_rep_bg_color"),
                                       GroupDtls("set_rep_fore_color"), GroupDtls("curr_weight_bg_color"), GroupDtls("curr_weight_fore_color"), GroupDtls("timeout_image_flag"), GroupDtls("timeout_siren_flag"),
                                       GroupDtls("log_file_flag"), GroupDtls("weight_display"), GroupDtls("timeout_image_file_name"), GroupDtls("timeout_siren_file_name"), GroupDtls("nxt_360_logo_file_name"),
                                       GroupDtls("dflt_vel_for_disp"), GroupDtls("squat_type"), GroupDtls("allow_app_view_flag"), GroupDtls("EVENT_CAL_START_TIME"), GroupDtls("rack_desktop_image_flag"),
                                       GroupDtls("rack_desktop_image_name"), GroupDtls("parent_approval_req_flag"), GroupDtls("speed_label"), GroupDtls("unit_of_measurement"), GroupDtls("weight_uom"),
                                       GroupDtls("height_uom"), GroupDtls("wingspan_uom"), GroupDtls("weight_uom_disp"), GroupDtls("height_uom_disp"), GroupDtls("wingspan_uom_disp"), GroupDtls("unit_of_measurement_disp"),
                                       GroupDtls("barbell_weight"), GroupDtls("load_increment_wt"), GroupDtls("wellness_survey"), GroupDtls("wellness_survey_disp"), GroupDtls("kinetisense_username"), GroupDtls("kinetisense_password")
)

            End If

            GroupDtls.Close()
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rbSaveWorkout_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSaveWorkout.Click
        Dim cmd As New OracleCommand

        If HttpContext.Current.Session("UserName") Is Nothing Then
            RadAjaxManager.GetCurrent(Me.Page).Alert("Session Expired")
        End If

        Try
            con.Open()
            cmd = New OracleCommand("NXT_360_PKG.MNG_NXT360_GRP_SETUP", con)
            cmd.CommandType = CommandType.StoredProcedure

            cmd.Parameters.Add("P_ROBOT_FLAG", OracleType.VarChar, 1).Value = IIf(chkRobotFlag.Checked = True, "Y", "N")
            cmd.Parameters.Add("P_MANDATE_EXE_ORDER_FLAG", OracleType.VarChar, 1).Value = rlbGrpDetails.Items(2).Text.ToString
            cmd.Parameters.Add("P_NAME_BG_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(4).Text.ToString
            cmd.Parameters.Add("P_NAME_FORE_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(5).Text.ToString
            cmd.Parameters.Add("P_EXERCISE_BG_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(6).Text.ToString
            cmd.Parameters.Add("P_EXERCISE_FORE_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(7).Text.ToString
            cmd.Parameters.Add("P_WORK_BG_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(8).Text.ToString
            cmd.Parameters.Add("P_WORK_FORE_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(9).Text.ToString
            cmd.Parameters.Add("P_SET_REP_BG_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(10).Text.ToString
            cmd.Parameters.Add("P_SET_REP_FORE_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(11).Text.ToString
            cmd.Parameters.Add("P_CURR_WEIGHT_BG_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(12).Text.ToString
            cmd.Parameters.Add("P_CURR_WEIGHT_FORE_COLOR", OracleType.VarChar, 10).Value = rlbGrpDetails.Items(13).Text.ToString
            cmd.Parameters.Add("P_PORT_SESSION_ID", OracleType.Number, 10).Value = DBNull.Value
            cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 10).Value = hfGroupId.Value
            cmd.Parameters.Add("P_WEIGHT_DISPLAY", OracleType.VarChar, 20).Value = rlbGrpDetails.Items(17).Text.ToString
            cmd.Parameters.Add("P_DFLT_VEL_FOR_DISP", OracleType.VarChar, 5).Value = rlbGrpDetails.Items(21).Text.ToString
            cmd.Parameters.Add("P_TIMEOUT_IMAGE_FLAG", OracleType.VarChar, 1).Value = rlbGrpDetails.Items(14).Text.ToString
            cmd.Parameters.Add("P_TIMEOUT_SIREN_FLAG", OracleType.VarChar, 1).Value = rlbGrpDetails.Items(15).Text.ToString
            cmd.Parameters.Add("P_TIMEOUT_IMAGE_FILE_NAME", OracleType.VarChar, 60).Value = rlbGrpDetails.Items(18).Text.ToString
            cmd.Parameters.Add("P_NXT_360_LOGO_FILE_NAME", OracleType.VarChar, 60).Value = rlbGrpDetails.Items(20).Text.ToString
            cmd.Parameters.Add("P_TIMEOUT_SIREN_FILE_NAME", OracleType.VarChar, 60).Value = rlbGrpDetails.Items(19).Text.ToString
            cmd.Parameters.Add("P_SQUAT_TYPE", OracleType.VarChar, 20).Value = rcbSquatType.SelectedValue
            cmd.Parameters.Add("P_ALLOW_APP_VIEW_FLAG", OracleType.VarChar, 1).Value = IIf(cbAppViewFlag.Checked = True, "Y", "N")
            cmd.Parameters.Add("P_EVENT_CAL_START_TIME", OracleType.VarChar, 2).Value = rcbTeamEventCalenderTimes.SelectedValue
            cmd.Parameters.Add("P_DEFAULT_FLAG", OracleType.VarChar, 1).Value = "N"
            cmd.Parameters.Add("P_RACK_DESKTOP_IMAGE_FLAG", OracleType.VarChar, 1).Value = rlbGrpDetails.Items(25).Text.ToString
            cmd.Parameters.Add("P_RACK_DESKTOP_IMAGE_NAME", OracleType.VarChar, 60).Value = rlbGrpDetails.Items(26).Text.ToString
            cmd.Parameters.Add("P_PARENT_APPROVAL_REQ_FLAG", OracleType.VarChar, 1).Value = IIf(chkParentalApprovalFlag.Checked = True, "Y", "N")    ' Added by ArunPrasad on 05 Mar 2019
            cmd.Parameters.Add("P_SPEED_LABEL", OracleType.VarChar, 20).Value = rcbSpeedLabel.SelectedValue  'Added by Muthukaalai G on 07 Jun 2019
            cmd.Parameters.Add("P_PRF_DESKTOP_IMAGE_FLAG", OracleType.VarChar, 1).Value = ""
            cmd.Parameters.Add("P_PRF_LOGO_FILE_NAME", OracleType.VarChar, 60).Value = ""
            cmd.Parameters.Add("P_PRF_DESKTOP_IMAGE_NAME", OracleType.VarChar, 60).Value = ""
            cmd.Parameters.Add("P_WELLNESS_SURVEY", OracleType.VarChar, 30).Value = rcbWellnessSurvey.SelectedValue   ' Added by Vinith C on 12/06/2019 - For App_Only, Kiosk_Only changes in wellness survey
            'Added by Nandhinidevi on 05-Aug-2019 - For MetricVsImperial Changes
            If hfDefaultFlag.Value = "N" Then
                cmd.Parameters.Add("P_UNIT_OF_MEASUREMENT", OracleType.VarChar, 30).Value = hfUOM.Value
            ElseIf hfDefaultFlag.Value = "Y" Then
                cmd.Parameters.Add("P_UNIT_OF_MEASUREMENT", OracleType.VarChar, 30).Value = rcbUOMSetup.SelectedValue
            End If
            cmd.Parameters.Add("P_WEIGHT_UOM", OracleType.VarChar, 30).Value = hfWeightUOM.Value
            cmd.Parameters.Add("P_HEIGHT_UOM", OracleType.VarChar, 30).Value = hfHeightUOM.Value
            cmd.Parameters.Add("P_WINGSPAN_UOM", OracleType.VarChar, 30).Value = hfWingspanUOM.Value
            cmd.Parameters.Add("P_BARBELL_WEIGHT", OracleType.Number, 6).Value = rntbBarbell.Value
            cmd.Parameters.Add("P_LOAD_INCREMENT_WT", OracleType.Number, 6).Value = rntbLoadWeight.Value

            'Added by Nandhinidevi on 13-Mar-2020 for Kinetisense Username and Password 
            cmd.Parameters.Add("P_KINETISENSE_USERNAME", OracleType.VarChar, 20).Value = rtbUserName.Text
            cmd.Parameters.Add("P_KINETISENSE_PASSWORD", OracleType.VarChar, 20).Value = rtbPassword.Text

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Saved Successfully.")
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in saving NExTT360 Group Setup.")
            End If

            rtbPassword.TextMode = TextBoxMode.Password
            imgShowHidePwd.ImageUrl = "~/Picture/ShowPwd.png"

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    'Added by Nandhinidevi on 05-Aug-2019 - For MetricVsImperial Changes
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUOM(ByVal UOM As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_constr As New ConnString
        Dim result As String = "SUCCESS"
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            Dim Query As String = "SELECT " &
                                          " test_code " &
                                          " , result_format_uom " &
                                          " , metric_result_format_uom " &
                                  " FROM " &
                                          " conditioning_tests " &
                                  " WHERE " &
                                          " test_code IN ('BOD_WT','BOD_HT','WS') " &
                                  " ORDER BY " &
                                          " test_code "

            cmd = New OracleCommand(Query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                If UOM = "IMPERIAL" Then
                    result = result + "|" + dr("result_format_uom")
                ElseIf UOM = "METRIC" Then
                    result = result + "|" + dr("metric_result_format_uom")
                End If
            Next
            result = result + "|" + UOM

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            da.Dispose()
            cmd.Dispose()
            con.Close()
            ds.Dispose()
            ds.Clear()
        End Try
        Return result
    End Function

End Class
