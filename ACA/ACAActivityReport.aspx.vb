''==============================================================================
'' Purpose : To check ACA Activity Report based on reporting year
''
''   Who                         When              Purpose
'' ---------                 -----------       ---------------
'' Dhamu                    14-Feb-2018        Initial 
'' Nishanthi.D              26-Feb-2018        To Add Export to Excel Button
'' Nishanthi.D              27-Feb-2018        To Add a Report year in Filename
'' Nishanthi.D              01-Mar-2018        To Add a Status ComboBox
'' Divya V                  03-Mar-2020        Cloud Migration - Changed Varchar as char with size 2000
'' Priyadharshini P         15-Jan-2021        Changed char size as 400 for Cloud Migration
''==============================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class ACA_ACAActivityReport
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As OracleCommand
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsYear.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsActivity.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsCobra.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRetiree.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub
    Protected Sub rcbYear_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        sdsActivity.SelectParameters("P_ACA_REP_YEAR_ID").DefaultValue = e.Value
        sdsCobra.SelectParameters("P_ACA_REP_YEAR_ID").DefaultValue = e.Value
        sdsRetiree.SelectParameters("P_ACA_REP_YEAR_ID").DefaultValue = e.Value
        rgActivity.Rebind()
        rgCobra.Rebind()
        rgRetiree.Rebind()
    End Sub
    Protected Sub rcbActive_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        sdsActivity.SelectParameters("P_ACTIVE").DefaultValue = e.Value
        sdsCobra.SelectParameters("P_ACTIVE").DefaultValue = e.Value
        sdsRetiree.SelectParameters("P_ACTIVE").DefaultValue = e.Value
        rgActivity.Rebind()
        rgCobra.Rebind()
        rgRetiree.Rebind()
    End Sub

    Private Sub rgActivity_PreRender(ByVal sender As Object, ByVal e As EventArgs) Handles rgActivity.PreRender
        Dim rcbYear As RadComboBox = sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("rcbYear")
        Dim rcbActive As RadComboBox = sender.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("rcbActive")
        If sdsActivity.SelectParameters("P_ACA_REP_YEAR_ID").DefaultValue <> "0" Then
            rcbYear.SelectedValue = sdsActivity.SelectParameters("P_ACA_REP_YEAR_ID").DefaultValue
        End If
        If sdsActivity.SelectParameters("P_ACTIVE").DefaultValue <> "0" Then
            rcbActive.SelectedValue = sdsActivity.SelectParameters("P_ACTIVE").DefaultValue
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetActivityReport(ByVal SelectYear As String, ByVal ActiveFlag As String, ByVal SelectYearID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim report_filname, ErrMsg As New OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                                        " l_hdr_text 		VARCHAR2(1000) ; " &
                                        " l_file_name	    VARCHAR2(100) 		:= 'ACTIVITY_REPORT_' ||  " & SelectYear & " || '_' || TO_CHAR(SYSDATE, 'MMDDYYYYHHMISS') || '.xls'; " &
                                        " l_file_path		VARCHAR2(100) 		:= ECS_PKG.GET_BLOB_DIR('DB'); " &
                                        " l_in_file		    UTL_FILE.FILE_TYPE ; " &
                                        " l_hdr_exists	    VARCHAR2(1)		    := 'N' ; " &
                                        " l_dtl_text		VARCHAR2(4000) ; " &
                                        " l_err_point		NUMBER			    := 0 ; " &
                                " BEGIN  " &
                                        " l_err_point	 := 1 ; " &
                                        " l_in_file := UTL_FILE.FOPEN(l_file_path, l_file_name, 'W'); " &
                                        " l_hdr_text := 'GROUP NUM' || CHR(9) || 'GROUP NAME' || CHR(9) || 'EMPLOYER_NAME' || CHR(9) || 'EIN' || CHR(9) || 'VAL REQ STATUS' || CHR(9) || 'STATUS DATE' || CHR(9) ||" &
                                        " 'VAL REQ USER' || CHR(9) || 'REPORT' || CHR(9) || '1094 STATUS' || CHR(9) || 'NO OF FORMS' || CHR(9) || 'PRINT STATUS' || CHR(9) || 'PRINT STATUS DATE' || CHR(9) || " &
                                        " 'PRINT STATUS USER' ; " &
                                " FOR rec IN ( " &
                                " SELECT  " &
                                        "  tt.grp_num  " &
                                        "  , tt.group_name  " &
                                        "  , tt.employer_name  " &
                                        " , tt.ein  " &
                                        " , avrh.status                               val_req_status  " &
                                        " , TO_CHAR(avrh.status_date, 'MM-DD-RRRR')   val_req_status_date  " &
                                        " , avrh.processed_user                       val_req_user  " &
                                        " , anr.report  " &
                                        " , DECODE(anr.report  " &
                                        "	, '1095B', ( SELECT status FROM aca_1094b WHERE aca_rep_info_id = anr.aca_rep_info_id AND aca_rep_year_id = anr.aca_rep_year_id )  " &
                                        "	, '1095C', ( SELECT status FROM aca_1094c_part1_2 WHERE aca_rep_info_id = anr.aca_rep_info_id AND aca_rep_year_id = anr.aca_rep_year_id)  " &
                                        "	) form_1094_status  " &
                                        " , DECODE(anr.report  " &
                                        "	, '1095B', ( SELECT COUNT(*) FROM aca_1095b_part1_2_3 WHERE aca_ann_rep_id = anr.aca_ann_rep_id )  " &
                                        "	, '1095C', ( SELECT COUNT(*) FROM aca_1095c_part1 WHERE aca_ann_rep_id = anr.aca_ann_rep_id )  " &
                                        "	) no_of_forms  " &
                                        "   , CASE WHEN anr.aca_ann_rep_id IS NOT NULL THEN NVL(apsh.status, 'NEW') ELSE apsh.status END print_status  " &
                                        "   , TO_CHAR(apsh.status_date, 'MM-DD-RRRR')   print_status_date  " &
                                        "  , apsh.status_user                          print_status_user  " &
                                " FROM  " &
                                "  (  " &
                                    "       SELECT  " &
                                        "         grp.grp_num  " &
                                        "        , grp.name                  group_name  " &
                                        "        , ari.employer_name  " &
                                        "        , ari.ein  " &
                                        "        , ari.aca_rep_info_id  " &
                                        "        , ary.aca_rep_year_id  " &
                                        "        , (  " &
                                        "        SELECT  " &
                                        "           MAX(aca_val_req_his_id)  " &
                                        "       FROM  " &
                                        "           aca_val_requests avr  " &
                                        "        JOIN aca_val_req_history avh ON (avh.aca_val_req_id = avr.aca_val_req_id)  " &
                                        "      WHERE  " &
                                        "           avr.grp_id =  grp.grp_id  " &
                                        "           AND avr.aca_rep_year_id = ary.aca_rep_year_id  " &
                                        "       ) val_req_his_id  " &
                                        "   , (  " &
                                        "       SELECT  " &
                                        "           MAX(aca_print_sta_his_id)  " &
                                        "     FROM  " &
                                            "        aca_annual_reports aar  " &
                                            "       JOIN aca_print_status_history aph ON (aph.aca_ann_rep_id = aar.aca_ann_rep_id)  " &
                                        "     WHERE  " &
                                            "      aar.aca_rep_info_id =  ari.aca_rep_info_id  " &
                                            "      AND aar.aca_rep_year_id = ary.aca_rep_year_id  " &
                                            "      AND aar.report IN ('1095C', '1095B')  " &
                                            "    ) print_sta_his_id  " &
                                        "    FROM  " &
                                            "       groups grp  " &
                                            "       JOIN aca_reporting_info ari ON (ari.grp_id = grp.grp_id)  " &
                                            "       JOIN aca_reporting_year ary ON (ary.aca_rep_year_id = :P_ACA_REP_YEAR_ID)  " &
                                        "    WHERE  " &
                                                " ( :P_ACTIVE = 'ACTIVE' AND ari.active_flag = 'Y'  " &
                                                " OR " &
                                              "  :P_ACTIVE = 'SHOW ALL') " &
                                    "  ) tt  " &
                    "   LEFT JOIN aca_val_req_history avrh ON (avrh.aca_val_req_his_id = tt.val_req_his_id)  " &
                    "   LEFT JOIN aca_print_status_history apsh ON (apsh.aca_print_sta_his_id = tt.print_sta_his_id)  " &
                    "   LEFT JOIN aca_annual_reports anr  ON ( anr.aca_rep_info_id = tt.aca_rep_info_id AND anr.aca_rep_year_id = tt.aca_rep_year_id AND anr.report IN ('1095C', '1095B'))  " &
                    "   ORDER BY  " &
                    "   tt.grp_num  " &
                    "  , tt.ein   " &
                    " )LOOP " &
                                    " /* Write the Hdr Text */ " &
                                    " l_err_point	 := 3 ; " &
                                    " IF l_hdr_exists = 'N'  THEN " &
                                        " UTL_FILE.PUT_LINE(l_in_file, l_hdr_text); " &
                                        " l_hdr_exists := 'Y' ; " &
                                    " END IF; " &
                                    " l_err_point	 := 4 ; " &
                                    " l_dtl_text := rec.grp_num || CHR(9) || rec.group_name || CHR(9) || rec.employer_name || CHR(9) || rec.ein || CHR(9) || rec.val_req_status || CHR(9) || " &
                                    " rec.val_req_status_date || CHR(9) || rec.val_req_user || CHR(9) || rec.report || CHR(9) || rec.form_1094_status || CHR(9) || rec.no_of_forms || CHR(9) || " &
                                    " rec.print_status || CHR(9) || rec.print_status_date || CHR(9) || rec.print_status_user  ; " &
                                    " l_err_point	 := 5 ; " &
                                    " UTL_FILE.PUT_LINE(l_in_file, l_dtl_text); " &
                                " END LOOP ;" &
                                " l_err_point	 := 6 ; " &
                                " UTL_FILE.FCLOSE(l_in_file) ; " &
                                " :P_FILE_NAME := l_file_name ; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                            " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'ERROR ' || l_err_point ||  ' IN GENERATING ACTIVITY REPORT - ' || SQLERRM ; " &
                                    " UTL_FILE.FCLOSE(l_in_file) ; " &
                            " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number, 4).Value = SelectYearID
            cmd.Parameters.Add("P_ACTIVE", OracleType.VarChar, 20).Value = ActiveFlag
            report_filname = New OracleParameter("P_FILE_NAME", OracleType.Char, 400)
            report_filname.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(report_filname)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            report_filname.Value = report_filname.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = result + "|" + report_filname.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraReport(ByVal SelectYear As String, ByVal ActiveFlag As String, ByVal SelectYearID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim report_filname, ErrMsg As New OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                                        " l_hdr_text 		VARCHAR2(1000) ; " &
                                        " l_file_name	    VARCHAR2(100) 		:= 'COBRA_' ||  " & SelectYear & " || '_' || TO_CHAR(SYSDATE, 'MMDDYYYYHHMISS') || '.xls'; " &
                                        " l_file_path		VARCHAR2(100) 		:= ECS_PKG.GET_BLOB_DIR('DB'); " &
                                        " l_in_file		UTL_FILE.FILE_TYPE ; " &
                                        " l_hdr_exists	    VARCHAR2(1)		    := 'N' ; " &
                                        " l_dtl_text		VARCHAR2(4000) ; " &
                                        " l_err_point		NUMBER			    := 0 ; " &
                                " BEGIN  " &
                                        " l_err_point	 := 1 ; " &
                                        " l_in_file := UTL_FILE.FOPEN(l_file_path, l_file_name, 'W'); " &
                                        " l_hdr_text := 'GROUP NUM' || CHR(9) || 'GROUP NAME' || CHR(9) ||  'VAL REQ STATUS' ; " &
                                " FOR rec IN ( " &
                                            " SELECT " &
                                                    "  g.name " &
                                                   "   , g.grp_num " &
                                                    "  , avr.status " &
                                            " FROM " &
                                                   "   aca_val_requests avr " &
                                                   "     JOIN aca_reporting_info ari ON (avr.grp_id = ari.grp_id) " &
                                                  "    JOIN aca_val_benefits avb ON (avr.aca_val_req_id = avb.aca_val_req_id) " &
                                                   "   JOIN groups g ON (avr.grp_id = g.grp_id) " &
                                            " WHERE " &
                                                   "   avr.aca_rep_year_id = :P_ACA_REP_YEAR_ID " &
                                                   "   AND avb.cobra_retiree_type = 'COBRA' " &
                                                    "    AND (" &
                                                        " :P_ACTIVE = 'ACTIVE' AND ari.active_flag = 'Y'  " &
                                                        "  OR  " &
                                                        "  :P_ACTIVE = 'SHOW ALL' " &
                                            "  ) " &
                                            " GROUP BY " &
                                                  "    g.name " &
                                                   "   , g.grp_num " &
                                                   "   , avr.status " &
                                 "            ORDER BY " &
                                                    "  g.name " &
                                " )LOOP " &
                                                " /* Write the Hdr Text */ " &
                                                " l_err_point	 := 3 ; " &
                                                " IF l_hdr_exists = 'N'  THEN " &
                                                    " UTL_FILE.PUT_LINE(l_in_file, l_hdr_text); " &
                                                    " l_hdr_exists := 'Y' ; " &
                                                " END IF; " &
                                                " l_err_point	 := 4 ; " &
                                                " l_dtl_text := rec.grp_num || CHR(9) || rec.name  || CHR(9) || rec.status ; " &
                                                " l_err_point	 := 5 ; " &
                                                " UTL_FILE.PUT_LINE(l_in_file, l_dtl_text); " &
                                            " END LOOP ;" &
                                            " l_err_point	 := 6 ; " &
                                            " UTL_FILE.FCLOSE(l_in_file) ; " &
                                            " :P_FILE_NAME := l_file_name ; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'ERROR ' || l_err_point ||  ' IN GENERATING COBRA - ' || SQLERRM ; " &
                                                " UTL_FILE.FCLOSE(l_in_file) ; " &
                                        " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number, 4).Value = SelectYearID
            cmd.Parameters.Add("P_ACTIVE", OracleType.VarChar, 20).Value = ActiveFlag
            report_filname = New OracleParameter("P_FILE_NAME", OracleType.Char, 400)
            report_filname.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(report_filname)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            report_filname.Value = report_filname.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = result + "|" + report_filname.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRetireeReport(ByVal SelectYear As String, ByVal ActiveFlag As String, ByVal SelectYearID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim report_filname, ErrMsg As New OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                                        " l_hdr_text 		VARCHAR2(1000) ; " &
                                        " l_file_name	    VARCHAR2(100) 		:= 'RETIREE_' || " & SelectYear & " || '_' || TO_CHAR(SYSDATE, 'MMDDYYYYHHMISS') || '.xls'; " &
                                        " l_file_path		VARCHAR2(100) 		:= ECS_PKG.GET_BLOB_DIR('DB'); " &
                                        " l_in_file		UTL_FILE.FILE_TYPE ; " &
                                        " l_hdr_exists	    VARCHAR2(1)		    := 'N' ; " &
                                        " l_dtl_text		VARCHAR2(4000) ; " &
                                        " l_err_point		NUMBER			    := 0 ; " &
                                " BEGIN  " &
                                        " l_err_point	 := 1 ; " &
                                        " l_in_file := UTL_FILE.FOPEN(l_file_path, l_file_name, 'W'); " &
                                        " l_hdr_text := 'GROUP NUM' || CHR(9) || 'GROUP NAME' || CHR(9) ||  'VAL REQ STATUS' ; " &
                                " FOR rec IN ( " &
                                           "SELECT " &
                                            "    g.name " &
                                            "    , g.grp_num  " &
                                             "   , avr.status " &
                                            " FROM " &
                                             "   aca_val_requests avr " &
                                             "    JOIN aca_reporting_info ari ON (avr.grp_id = ari.grp_id) " &
                                             "   JOIN aca_val_benefits avb ON (avr.aca_val_req_id = avb.aca_val_req_id) " &
                                             "   JOIN groups g ON (avr.grp_id = g.grp_id) " &
                                            " WHERE " &
                                              "  avr.aca_rep_year_id = :P_ACA_REP_YEAR_ID " &
                                            "    AND avb.cobra_retiree_type = 'RETIREE' " &
                                            "    AND ( " &
                                                        " :P_ACTIVE = 'ACTIVE' AND ari.active_flag = 'Y'  " &
                                                        "  OR  " &
                                                        "  :P_ACTIVE = 'SHOW ALL' " &
                                            "  ) " &
                                            "GROUP BY " &
                                            "    g.name " &
                                            "    , g.grp_num " &
                                            "    , avr.status " &
                                            " ORDER BY " &
                                            "      g.name " &
                                " )LOOP " &
                                                " /* Write the Hdr Text */ " &
                                                " l_err_point	 := 3 ; " &
                                                " IF l_hdr_exists = 'N'  THEN " &
                                                    " UTL_FILE.PUT_LINE(l_in_file, l_hdr_text); " &
                                                    " l_hdr_exists := 'Y' ; " &
                                                " END IF; " &
                                                " l_err_point	 := 4 ; " &
                                                " l_dtl_text := rec.grp_num || CHR(9) || rec.name  || CHR(9) || rec.status ; " &
                                                " l_err_point	 := 5 ; " &
                                                " UTL_FILE.PUT_LINE(l_in_file, l_dtl_text); " &
                                            " END LOOP ;" &
                                            " l_err_point	 := 6 ; " &
                                            " UTL_FILE.FCLOSE(l_in_file) ; " &
                                            " :P_FILE_NAME := l_file_name ; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'ERROR ' || l_err_point ||  ' IN GENERATING RETIREE - ' || SQLERRM ; " &
                                                " UTL_FILE.FCLOSE(l_in_file) ; " &
                                        " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number, 4).Value = SelectYearID
            cmd.Parameters.Add("P_ACTIVE", OracleType.VarChar, 20).Value = ActiveFlag
            report_filname = New OracleParameter("P_FILE_NAME", OracleType.Char, 400)
            report_filname.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(report_filname)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            report_filname.Value = report_filname.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = result + "|" + report_filname.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Parameters.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim report As New wsBackStage
        report.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
