'===============================================================
'' Purpose :To Copy the Custom Form from One Group to Another

''   Who                    When                What  
'' ----------            -----------           -------
'' Mohanapriya          21-Aug-2017             Initial
''
'' Mohanapriya          25-Sep-2017             Fixed Alignment Issue
''
'' Mohanapriya          29-Sep-2017             Added Destination Application name Combo box and allow them to copy the form to other application
''
'' Abinaya B            16-Nov-2018            Calling  ViewCustForm report from ReportsWS
''
'' Abinaya B            27-Feb-2019            Changed alert message for image button (ibAttach)
''
'' Abinaya B            14-Mar-2019            Added a New Parameter (P_CAMP_ID) for ViewCustForm report
'' 
'' Abishek S            23-JUL-2019            Added form type in query
''
'' Sridevi K R          25-Mar-2020            Changed OracleOutputParameter datatype from Varchar To Char For Cloud migration
'' =================================================================================================================

Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports ReportsWS
Partial Class Admin_CopyCustomForms
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me).Services.Add(New ServiceReference("~/wsTelerikReport.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim ComboData As New RadComboBoxData()
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray
            Return ComboData
        End If

        If context("matchStr").ToString.ToUpper <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

            query = " SELECT " & _
                              " g.grp_num " & _
                              " ,g.name " & _
                              " ,g.grp_id " & _
                              " ,g.school_flag " & _
                              " ,g.corporate_flag " & _
                         " FROM " & _
                              " groups g" & _
                         " WHERE " & _
                              EnterKeyCond &
                         " ORDER BY " & _
                               " g.name "

            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGroup As New OracleDataAdapter(cmd)
            Dim dtGroup As New DataTable
            Try
                con.Open()
                daGroup.Fill(dtGroup)
                For Each drGroup As DataRow In dtGroup.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Text = drGroup("grp_num").ToString()
                    itemData.Value = drGroup("grp_id").ToString()
                    itemData.Attributes("name") = drGroup("name").ToString()
                    itemData.Attributes("school_flag") = drGroup("school_flag").ToString()
                    itemData.Attributes("corporate_flag") = drGroup("corporate_flag").ToString()
                    result.Add(itemData)
                Next
                ComboData.Items = result.ToArray
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                ComboData.Items = result.ToArray()
            Finally
                dtGroup.Dispose()
                daGroup.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return ComboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDestGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim l_connstr As New ConnString
        Dim ComboData As New RadComboBoxData()
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray
            Return ComboData
        End If
        If context("matchStr").ToString.ToUpper <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

            If context("grpUniversity").ToString = "Y" Then
                whereCond = " g.school_flag = 'Y' "
            ElseIf context("Corporate").ToString = "Y" Then
                whereCond = " g.corporate_flag='Y' "
            End If

            EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

            Query = " SELECT " & _
                        " g.grp_num " & _
                        " , g.name " & _
                        " , g.grp_id " & _
                    " FROM " & _
                        " groups  g " & _
                    " WHERE " & _
                         whereCond &
                         EnterKeyCond &
                    " ORDER BY " & _
                        " g.name "


            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(Query, con)
            Dim daDestGroup As New OracleDataAdapter(cmd)
            Dim dtDestGroup As New DataTable

            Try
                con.Open()
                daDestGroup.Fill(dtDestGroup)
                For Each drDestGroup As DataRow In dtDestGroup.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Text = drDestGroup("grp_num").ToString()
                    itemData.Value = drDestGroup("grp_id").ToString
                    itemData.Attributes("name") = drDestGroup("name").ToString()
                    result.Add(itemData)
                Next
                ComboData.Items = result.ToArray
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                ComboData.Items = result.ToArray()
            Finally
                dtDestGroup.Dispose()
                daDestGroup.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return ComboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecordForms(ByVal grp_id As String, ByVal view As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CopyForms)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daForms As New OracleDataAdapter
        Dim dsForms As New DataSet()
        Dim l_connstr As New ConnString
        Dim l_Forms As New CopyForms
        Dim query As String = String.Empty
        Dim result As New System.Collections.Generic.List(Of CopyForms)
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Forms = New CopyForms
            l_Forms.ErrMsg = "Session Expired"
            result.Add(l_Forms)
        End If

        For Each expression As GridFilterExpression In filterExpression
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper

            End If

            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
            End If
        Next


        If sortExpression <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpression & ", cust_form_id DESC "
        Else
            l_sortExpressions = " ORDER BY description , cust_form_id DESC"
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        ''Abishek S  Added form type in query on  23-JUL-2019      

        Try

            query = " SELECT * FROM ( " & _
                         " SELECT " & _
                                 " q.* " & _
                                 " , Count(*) OVER() FormsCnt" & _
                                 " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                         " FROM ( " & _
                                " SELECT " & _
                                    " cust_form_id " & _
                                    " , description " & _
                                    " , application_name " & _
                                " FROM " & _
                                    " custom_forms " & _
                                " WHERE " & _
                                    " grp_id = " & grp_id & _
                                    " AND form_type ='CUSTOM_FORM'" & 
                                    " AND application_name =  '" & view & "' " & _
                                    " AND display_flag = 'Y' " & _
                                    " ) q WHERE 1=1 " & l_filterExpression.ToUpper & _
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daForms.SelectCommand = cmd
            daForms.Fill(dsForms)

            For Each drForms As DataRow In dsForms.Tables(0).Rows
                l_Forms = New CopyForms
                l_Forms.cust_form_id = drForms("cust_form_id").ToString
                l_Forms.description = drForms("description").ToString
                l_Forms.RowCount = drForms("FormsCnt").ToString
                l_Forms.ErrMsg = "SUCCESS"
                result.Add(l_Forms)
            Next
        Catch ex As Exception
            l_Forms = New CopyForms
            l_Forms.ErrMsg = ex.Message.Replace("""", "'")
            result.Add(l_Forms)
        Finally
            dsForms.Clear()
            daForms.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CopyFormButton(ByVal CustFormID As String, ByVal cbSelectAll As Boolean, ByVal DestinationGrpID As String, ByVal DestAppName As String, ByVal SourceGrpID As String, ByVal SourceAppName As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim SelectQuery As String
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"


        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        'Added form type in query' - Abishek S (23-JUL-2019)
        If cbSelectAll = True Then
            SelectQuery = " SELECT " & _
                                    " cust_form_id " & _
                                " FROM " & _
                                    " custom_forms " & _
                                " WHERE " & _
                                    " grp_id = " & SourceGrpID & _
                                    " AND form_type = 'CUSTOM_FORM'" & _
                                    " AND display_flag = 'Y' " & _
                                    " AND application_name = '" & SourceAppName & "'"
        Else
            SelectQuery = CustFormID
        End If

        'Added form type in query' - Abishek S (23-JUL-2019)

        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim query As String = " DECLARE " & _
                                        " l_cursor                        SYS_REFCURSOR; " & _
                                        " l_cnt                           NUMBER ; " & _
                                        " l_description                   VARCHAR2(60); " & _
                                        " l_disp_flag                     VARCHAR2(1); " & _
                                        " l_panel_req_flag                VARCHAR2(1); " & _
                                        " l_dest_grp_name                 VARCHAR2(20); " & _
                                        " l_dup_cust_form_name            VARCHAR2(4000) ; " & _
                                        " l_dup_cust_form_exists_flag     VARCHAR2(1)       := 'N' ; " & _
                                        " l_source_cust_form_id           NUMBER ; " & _
                                        " l_dest_cust_form_id             NUMBER ; " & _
                                        " l_dest_cust_form_panel_id       NUMBER ; " & _
                                        " l_dest_cust_form_sec_id         NUMBER ; " & _
                                        " l_dest_cust_form_ques_id        NUMBER ; " & _
                                        " l_err_point                     NUMBER            := 0 ; " & _
                                        " l_number                        NUMBER            := 0 ; " & _
                                        " l_form_type                     VARCHAR2(20);" &
                                    " BEGIN " & _
                                        " OPEN l_cursor FOR " & _
                                           " SELECT " & _
                                                " cust_form_id " & _
                                                " , description " & _
                                                " , display_flag " & _
                                                " , panel_req_flag " & _
                                                " , form_type " & _
                                           " FROM " & _
                                                " custom_forms " & _
                                            " WHERE " & _
                                                " cust_form_id IN (" & SelectQuery & ")" & _
                                            " ORDER BY description ;" & _
                                        " LOOP " & _
                                            " FETCH l_cursor " & _
                                        " INTO " & _
                                            " l_source_cust_form_id " & _
                                            " , l_description " & _
                                            " , l_disp_flag " & _
                                            " , l_panel_req_flag  " & _
                                            " , l_form_type ;" & _
                                    " EXIT WHEN l_cursor%NOTFOUND ; " & _
                                    " l_err_point := 1 ;" & _
                                    " /* CHECK FORM NAME EXIST IN THE DESTINATION GROUP */ " & _
                                    " SELECT " & _
                                        " COUNT(*) " & _
                                    " INTO " & _
                                        " l_cnt " & _
                                    " FROM " & _
                                        " custom_forms " & _
                                    " WHERE " & _
                                        " grp_id = :P_DEST_GRP_ID " & _
                                        " AND application_name = :P_DEST_APP_NAME " & _
                                        " AND TRIM(UPPER(description)) = TRIM(UPPER(l_description)) ; " & _
                                    " l_err_point := 2 ;" & _
                                    " IF l_cnt > 0 THEN " & _
                                        " l_number := l_number + 1 ; " & _
                                        " IF l_dup_cust_form_name IS NULL THEN " & _
                                            " l_err_point := 2.1 ;" & _
                                            " l_dup_cust_form_name := LPAD(l_number, 2, ' ') || '. ' || TRIM(UPPER(l_description)) ;" & _
                                        " ELSE " & _
                                            " l_err_point := 2.2 ;" & _
                                            " l_dup_cust_form_name := l_dup_cust_form_name || CHR(10) || LPAD(l_number, 2, ' ') || '. ' || TRIM(UPPER(l_description)) ;" & _
                                        " END IF ; " & _
                                        " l_dup_cust_form_exists_flag := 'Y' ; " & _
                                        " GOTO next_record ; " & _
                                    " END IF; " & _
                                    " l_err_point := 3 ;" & _
                                    " l_dest_cust_form_id := NULL ; " & _
                                    " /* -- Get Sequence */ " & _
                                        " SELECT cla_cust_form_seq.NEXTVAL INTO l_dest_cust_form_id FROM DUAL ; " & _
                                    " /* -- Insert Custom Form */" & _
                                      " l_err_point := 4 ;" & _
                                    " INSERT INTO " & _
                                            " custom_forms ( " & _
                                            " cust_form_id " & _
                                            " , description " & _
                                            " , display_flag " & _
                                            " , panel_req_flag " & _
                                            " , grp_id " & _
                                            " , application_name " & _
                                            " , form_type" &
                                            " ) " & _
                                    " VALUES ( " & _
                                            " l_dest_cust_form_id " & _
                                            " , l_description " & _
                                            " , l_disp_flag " & _
                                            " , l_panel_req_flag " & _
                                            " , :P_DEST_GRP_ID " & _
                                            " , :P_DEST_APP_NAME " & _
                                            " , l_form_type" & _
                                            " ) ; " & _
                                            " l_err_point := 5 ;" & _
                                            " /* Get custom form panels */ " & _
                                            " FOR panel_rec IN ( " & _
                                                " SELECT " & _
                                                    " cust_form_panel_id " & _
                                                    " , cust_form_id " & _
                                                    " , description " & _
                                                    " , display_flag " & _
                                                    " , display_seq " & _
                                                    " , hint_text " & _
                                                " FROM " & _
                                                    " custom_form_panels " & _
                                                " WHERE " & _
                                                    " cust_form_id = l_source_cust_form_id " & _
                                                    " AND l_panel_req_flag  = 'Y' " & _
                                                " UNION ALL " & _
                                                " SELECT " & _
                                                "       NULL        cust_form_panel_id" & _
                                                "       , cust_form_id " & _
                                                "       , NULL description " & _
                                                "       , NULL display_flag " & _
                                                "       , NULL display_seq" & _
                                                "       , NULL hint_text" & _
                                                " FROM " & _
                                                "   custom_forms " & _
                                                " WHERE " & _
                                                "   cust_form_id = l_source_cust_form_id " & _
                                                " AND l_panel_req_flag  = 'N' " & _
                                            " ) LOOP " & _
                                            " l_err_point := 6 ;" & _
                                                    " l_dest_cust_form_panel_id := NULL ;" & _
                                                    " IF panel_rec.cust_form_panel_id IS NOT NULL THEN " & _
                                                        " SELECT cla_cust_form_panel_seq.NEXTVAL INTO l_dest_cust_form_panel_id FROM dual; " & _
                                                        " /* -- insert into custom form panels */ " & _
                                                         " l_err_point := 7 ;" & _
                                                         " INSERT INTO " & _
                                                            " custom_form_panels ( " & _
                                                            "  cust_form_panel_id " & _
                                                            " , cust_form_id " & _
                                                            " , description " & _
                                                            " , display_flag " & _
                                                            " , display_seq " & _
                                                            " , hint_text " & _
                                                            " ) " & _
                                                        " VALUES ( " & _
                                                            " l_dest_cust_form_panel_id " & _
                                                            " , l_dest_cust_form_id" & _
                                                            " , panel_rec.description " & _
                                                            " , panel_rec.display_flag " & _
                                                            " , panel_rec.display_seq " & _
                                                            " , panel_rec.hint_text " & _
                                                            " ) ; " & _
                                                    " END IF ;" & _
                                                      " l_err_point := 8 ;" & _
                                                    " /* --Insert sections */ " & _
                                                    " FOR sec_rec IN ( " & _
                                                        " SELECT " & _
                                                                " cust_form_sec_id " & _
                                                                " , description " & _
                                                                " , display_flag " & _
                                                                " , display_seq " & _
                                                                " , cust_form_panel_id " & _
                                                                " , hint_text " & _
                                                        " FROM " & _
                                                            " custom_form_sections " & _
                                                        " WHERE " & _
                                                            " ( panel_rec.cust_form_panel_id IS NOT NULL AND cust_form_panel_id = panel_rec.cust_form_panel_id ) " & _
                                                            "  OR ( panel_rec.cust_form_panel_id IS NULL AND cust_form_id = panel_rec.cust_form_id ) " & _
                                                    " ) " & _
                                                    " LOOP " & _
                                                      " l_err_point := 9 ;" & _
                                                      " l_dest_cust_form_sec_id := NULL ;" & _
                                                        " SELECT cla_cust_form_sec_seq.NEXTVAL INTO l_dest_cust_form_sec_id FROM dual; " & _
                                                        " /*-- Insert section forms */" & _
                                                           " l_err_point := 10 ;" & _
                                                        " INSERT INTO " & _
                                                            " custom_form_sections ( " & _
                                                            "  cust_form_sec_id " & _
                                                            " , description " & _
                                                            " , display_flag " & _
                                                            " , display_seq " & _
                                                            " , hint_text " & _
                                                            " , cust_form_id " & _
                                                            " , cust_form_panel_id " & _
                                                            " ) " & _
                                                        " VALUES ( " & _
                                                            " l_dest_cust_form_sec_id " & _
                                                            " , sec_rec.description " & _
                                                            " , sec_rec.display_flag " & _
                                                            " , sec_rec.display_seq " & _
                                                            " , sec_rec.hint_text " & _
                                                            " , NVL2(l_dest_cust_form_panel_id, NULL, l_dest_cust_form_id) " & _
                                                            " , l_dest_cust_form_panel_id " & _
                                                            " ) ; " & _
                                                               " l_err_point := 11 ;" & _
                                                        " FOR ques_rec IN ( " & _
                                                        " SELECT " & _
                                                            " cust_form_ques_id " & _
                                                            " , question_text " & _
                                                            " , answer_type " & _
                                                            " , gather_detail_ans_flag " & _
                                                            " , display_flag " & _
                                                            " , display_seq " & _
                                                            " , required_flag " & _
                                                            " , validation_range_from " & _
                                                            " , validation_range_to " & _
                                                            " , gather_detail_ans_req_flag " & _
                                                            " , help_text " & _
                                                            " , hint_text " & _
                                                            " , question_number " & _
                                                            " , decimals " & _
                                                            " , leave_line_before_flag " & _
                                                      " FROM " & _
                                                            " custom_form_questions " & _
                                                     " WHERE " & _
                                                            " cust_form_sec_id = sec_rec.cust_form_sec_id " & _
                                                            " ) LOOP " & _
                                                               " l_err_point := 12 ;" & _
                                                               " l_dest_cust_form_ques_id := NULL ; " & _
                                                                " SELECT cla_cust_form_ques_seq.NEXTVAL INTO l_dest_cust_form_ques_id FROM dual; " & _
                                                                " /*-- Insert questions */ " & _
                                                                   " l_err_point := 13 ;" & _
                                                                " INSERT INTO " & _
                                                                    " custom_form_questions ( " & _
                                                                    "  cust_form_ques_id " & _
                                                                    " , question_text " & _
                                                                    " , answer_type " & _
                                                                    " , gather_detail_ans_flag " & _
                                                                    " , display_flag " & _
                                                                    " , display_seq " & _
                                                                    " , required_flag " & _
                                                                    " , validation_range_from " & _
                                                                    " , validation_range_to " & _
                                                                    " , gather_detail_ans_req_flag " & _
                                                                    " , help_text " & _
                                                                    " , hint_text " & _
                                                                    " , question_number " & _
                                                                    " , decimals " & _
                                                                    " , leave_line_before_flag " & _
                                                                    " , cust_form_sec_id " & _
                                                                    " ) " & _
                                                                " VALUES ( " & _
                                                                        " l_dest_cust_form_ques_id " & _
                                                                        " , ques_rec.question_text " & _
                                                                        " , ques_rec.answer_type " & _
                                                                        " , ques_rec.gather_detail_ans_flag " & _
                                                                        " , ques_rec.display_flag " & _
                                                                        " , ques_rec.display_seq " & _
                                                                        " , ques_rec.required_flag " & _
                                                                        " , ques_rec.validation_range_from " & _
                                                                        " , ques_rec.validation_range_to " & _
                                                                        " , ques_rec.gather_detail_ans_req_flag " & _
                                                                        " , ques_rec.help_text " & _
                                                                        " , ques_rec.hint_text " & _
                                                                        " , ques_rec.question_number " & _
                                                                        " , ques_rec.decimals " & _
                                                                        " , ques_rec.leave_line_before_flag " & _
                                                                        " , l_dest_cust_form_sec_id " & _
                                                                        " ) ; " & _
                                                                          " l_err_point := 14 ;" & _
                                                                    " FOR ans_rec IN ( " & _
                                                                            " SELECT " & _
                                                                                " description " & _
                                                                                " , display_flag " & _
                                                                                " , display_seq " & _
                                                                                " , gather_detail_ans_req_flag " & _
                                                                                " , alert_flag " & _
                                                                            " FROM " & _
                                                                                " custom_potential_answers " & _
                                                                            " WHERE " & _
                                                                                " cust_form_ques_id = ques_rec.cust_form_ques_id " & _
                                                                                " ) " & _
                                                                            " LOOP " & _
                                                                            " l_err_point := 15 ;" & _
                                                                            " INSERT INTO " & _
                                                                                    " custom_potential_answers ( " & _
                                                                                    "  description " & _
                                                                                    " , display_flag " & _
                                                                                    " , display_seq " & _
                                                                                    " , gather_detail_ans_req_flag " & _
                                                                                    " , alert_flag " & _
                                                                                    " , cust_form_ques_id " & _
                                                                                    " ) " & _
                                                                            " VALUES ( " & _
                                                                                    " ans_rec.description " & _
                                                                                    " , ans_rec.display_flag " & _
                                                                                    " , ans_rec.display_seq " & _
                                                                                    " , ans_rec.gather_detail_ans_req_flag " & _
                                                                                    " , ans_rec.alert_flag " & _
                                                                                    " , l_dest_cust_form_ques_id " & _
                                                                            " ) ; " & _
                                                                        " END LOOP ; " & _
                                                                    " END LOOP ; " & _
                                                                " END LOOP ; " & _
                                                            " END LOOP ; " & _
                                                            " <<next_record>> " & _
                                                            " NULL ; " & _
                                                        " END LOOP; " & _
                                                        " CLOSE l_cursor ; " & _
                                                        " l_err_point := 16 ;" & _
                                                        " IF l_dup_cust_form_exists_flag = 'Y' THEN " & _
                                                            " l_err_point := 16.1 ;" & _
                                                            " :P_MESSAGE := 'Cannot copy following ' || l_number || ' custom form(s), since destination group is having form(s) of same name:' || CHR(10) || l_dup_cust_form_name ; " & _
                                                        " ELSE " & _
                                                            " l_err_point := 16.2 ;" & _
                                                            " :P_MESSAGE := 'SUCCESS'; " & _
                                                         " END IF ; " & _
                                                        " EXCEPTION " & _
                                                            " WHEN OTHERS THEN " & _
                                                                " IF l_cursor%ISOPEN THEN " & _
                                                                    " CLOSE l_cursor ; " & _
                                                                " END IF; " & _
                                                                " :P_MESSAGE := 'ERROR -  ' || l_err_point  || 'IN COPYING CUSTOM FORMS - '  || SQLERRM ; " & _
                                                            " ROLLBACK ; " & _
                                                    " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = DestinationGrpID
            cmd.Parameters.Add("P_DEST_APP_NAME", OracleType.VarChar, 20).Value = DestAppName
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            '' Added by Sridevi On 03-25-2020
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = "SUCCESS"
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Public Class CopyForms
        Private _cust_form_id As String
        Private _description As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property cust_form_id() As String
            Get
                Return Me._cust_form_id
            End Get
            Set(ByVal value As String)
                If Me._cust_form_id <> value Then
                    Me._cust_form_id = value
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
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

    End Class

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub

    'Added - Calling TelerikReport (ViewCustForm) From ReportsWS 16-Nov-2018 Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunViewCustFormReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ViewCustForm", paramlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
