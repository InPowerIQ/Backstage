'===============================================================
'' Purpose :To Copy the Wellness Surveys from One Group to Another

''  Who                    When                What  
'' ----------            -----------           -------
'' Surya K               04-Jun-2020           Initial
''
'' =================================================================================================================
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports ReportsWS
Partial Class PM_CopyWellnessSurveys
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

    <WebMethod(EnableSession:=True)>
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
            EnterKeyCond = String.Format("AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

            query = " SELECT " &
                              " g.grp_num " &
                              " ,g.name " &
                              " ,g.grp_id " &
                              " ,g.school_flag " &
                              " ,g.corporate_flag " &
                         " FROM " &
                              " groups g" &
                              " JOIN health_centers hc ON (hc.grp_id = g.grp_id AND hc.athletic_billing_center_flag = 'Y')" &
                         " WHERE " &
                              "g.school_flag ='Y'" &
                             EnterKeyCond &
                         " ORDER BY " &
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetDestGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String
        Dim l_connstr As New ConnString
        Dim ComboData As New RadComboBoxData()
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



            EnterKeyCond = String.Format(" AND ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

            Query = " SELECT " &
                        " g.grp_num " &
                        " , g.name " &
                        " , g.grp_id " &
                        " , g.school_flag " &
                        " , g.corporate_flag " &
                    " FROM " &
                        " groups  g " &
                        " JOIN health_centers hc ON (hc.grp_id = g.grp_id AND hc.athletic_billing_center_flag = 'Y')" &
                    " WHERE " &
                        "g.school_flag = 'Y'" &
                           EnterKeyCond &
                    " ORDER BY " &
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
                    itemData.Attributes("school_flag") = drDestGroup("school_flag").ToString()
                    itemData.Attributes("corporate_flag") = drDestGroup("corporate_flag").ToString()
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

    <WebMethod(EnableSession:=True)>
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

        Try

            query = " SELECT * FROM ( " &
                         " SELECT " &
                                 " q.* " &
                                 " , Count(*) OVER() FormsCnt" &
                                 " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                 " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                         " FROM ( " &
                                " SELECT " &
                                    " cust_form_id " &
                                    " , description " &
                                    " , application_name " &
                                " FROM " &
                                    " custom_forms " &
                                " WHERE " &
                                    " grp_id = " & grp_id &
                                    " AND form_type ='WELLNESS_SURVEY'" &
                                    " AND application_name =  '" & view & "' " &
                                    " AND display_flag = 'Y' " &
                                    " ) q WHERE 1=1 " & l_filterExpression.ToUpper &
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function CopyFormButton(ByVal CustFormID As String, ByVal cbSelectAll As Boolean, ByVal DestinationGrpID As String, ByVal SourceGrpID As String) As String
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

        If cbSelectAll = True Then
            SelectQuery = " SELECT " &
                                    " cust_form_id " &
                                " FROM " &
                                    " custom_forms " &
                                " WHERE " &
                                    " grp_id = " & SourceGrpID &
                                    " AND form_type = 'WELLNESS_SURVEY'" &
                                    " AND display_flag = 'Y' " &
                                    " AND application_name = 'ADS'"
        Else
            SelectQuery = CustFormID
        End If



        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            Dim query As String = " DECLARE " &
                                        " l_cursor                        SYS_REFCURSOR; " &
                                        " l_cnt                           NUMBER ; " &
                                        " l_description                   VARCHAR2(60); " &
                                        " l_disp_flag                     VARCHAR2(1); " &
                                        " l_dest_grp_name                 VARCHAR2(20); " &
                                        " l_dup_cust_form_name            VARCHAR2(4000) ; " &
                                        " l_dup_cust_form_exists_flag     VARCHAR2(1)       := 'N' ; " &
                                        " l_source_cust_form_id           NUMBER ; " &
                                        " l_dest_cust_form_id             NUMBER ; " &
                                        " l_dest_cust_form_sec_id         NUMBER ; " &
                                        " l_dest_cust_form_ques_id        NUMBER ; " &
                                        " l_err_point                     NUMBER            := 0 ; " &
                                        " l_number                        NUMBER            := 0 ; " &
                                        " l_form_type                     VARCHAR2(20);" &
                                    " BEGIN " &
                                        " OPEN l_cursor FOR " &
                                           " SELECT " &
                                                " cust_form_id " &
                                                " , description " &
                                                " , display_flag " &
                                                " , form_type " &
                                           " FROM " &
                                                " custom_forms " &
                                            " WHERE " &
                                                " cust_form_id IN (" & SelectQuery & ")" &
                                            " ORDER BY description ;" &
                                        " LOOP " &
                                            " FETCH l_cursor " &
                                        " INTO " &
                                            " l_source_cust_form_id " &
                                            " , l_description " &
                                            " , l_disp_flag " &
                                            " , l_form_type ;" &
                                    " EXIT WHEN l_cursor%NOTFOUND ; " &
                                    " l_err_point := 1 ;" &
                                    " /* CHECK FORM NAME EXIST IN THE DESTINATION GROUP */ " &
                                    " SELECT " &
                                        " COUNT(*) " &
                                    " INTO " &
                                        " l_cnt " &
                                    " FROM " &
                                        " custom_forms " &
                                    " WHERE " &
                                        " grp_id = :P_DEST_GRP_ID " &
                                        " AND application_name = :P_DEST_APP_NAME " &
                                        " AND TRIM(UPPER(description)) = TRIM(UPPER(l_description)) ; " &
                                    " l_err_point := 2 ;" &
                                    " IF l_cnt > 0 THEN " &
                                        " l_number := l_number + 1 ; " &
                                        " IF l_dup_cust_form_name IS NULL THEN " &
                                            " l_err_point := 2.1 ;" &
                                            " l_dup_cust_form_name := LPAD(l_number, 2, ' ') || '. ' || TRIM(UPPER(l_description)) ;" &
                                        " ELSE " &
                                            " l_err_point := 2.2 ;" &
                                            " l_dup_cust_form_name := l_dup_cust_form_name || CHR(10) || LPAD(l_number, 2, ' ') || '. ' || TRIM(UPPER(l_description)) ;" &
                                        " END IF ; " &
                                        " l_dup_cust_form_exists_flag := 'Y' ; " &
                                        " GOTO next_record ; " &
                                    " END IF; " &
                                    " l_err_point := 3 ;" &
                                    " l_dest_cust_form_id := NULL ; " &
                                    " /* -- Get Sequence */ " &
                                        " SELECT cla_cust_form_seq.NEXTVAL INTO l_dest_cust_form_id FROM DUAL ; " &
                                    " /* -- Insert Custom Form */" &
                                      " l_err_point := 4 ;" &
                                    " INSERT INTO " &
                                            " custom_forms ( " &
                                            " cust_form_id " &
                                            " , description " &
                                            " , display_flag " &
                                            " , grp_id " &
                                            " , application_name " &
                                            " , form_type" &
                                            " ) " &
                                    " VALUES ( " &
                                            " l_dest_cust_form_id " &
                                            " , l_description " &
                                            " , l_disp_flag " &
                                            " , :P_DEST_GRP_ID " &
                                            " , :P_DEST_APP_NAME " &
                                            " , l_form_type" &
                                            " ) ; " &
                                            " l_err_point := 5 ;" &
                                            " /* --Insert sections */ " &
                                                    " FOR sec_rec IN ( " &
                                                        " SELECT " &
                                                                " cust_form_sec_id " &
                                                                " , description " &
                                                                " , display_flag " &
                                                                " , display_seq " &
                                                                " , cust_form_panel_id " &
                                                                " , hint_text " &
                                                        " FROM " &
                                                            " custom_form_sections " &
                                                        " WHERE " &
                                                           "  cust_form_id = l_source_cust_form_id " &
                                                    " ) " &
                                                    " LOOP " &
                                                      " l_err_point := 9 ;" &
                                                      " l_dest_cust_form_sec_id := NULL ;" &
                                                        " SELECT cla_cust_form_sec_seq.NEXTVAL INTO l_dest_cust_form_sec_id FROM dual; " &
                                                        " /*-- Insert section forms */" &
                                                           " l_err_point := 10 ;" &
                                                        " INSERT INTO " &
                                                            " custom_form_sections ( " &
                                                            "  cust_form_sec_id " &
                                                            " , description " &
                                                            " , display_flag " &
                                                            " , display_seq " &
                                                            " , hint_text " &
                                                            " , cust_form_id " &
                                                            " ) " &
                                                        " VALUES ( " &
                                                            " l_dest_cust_form_sec_id " &
                                                            " , sec_rec.description " &
                                                            " , sec_rec.display_flag " &
                                                            " , sec_rec.display_seq " &
                                                            " , sec_rec.hint_text " &
                                                            " ,l_dest_cust_form_id " &
                                                            " ) ; " &
                                                            " l_err_point := 11 ;" &
                                                        " FOR ques_rec IN ( " &
                                                        " SELECT " &
                                                            " cust_form_ques_id " &
                                                            " , question_text " &
                                                            " , answer_type " &
                                                            " , gather_detail_ans_flag " &
                                                            " , display_flag " &
                                                            " , display_seq " &
                                                            " , required_flag " &
                                                            " , validation_range_from " &
                                                            " , validation_range_to " &
                                                            " , gather_detail_ans_req_flag " &
                                                            " , help_text " &
                                                            " , hint_text " &
                                                            " , question_number " &
                                                            " , decimals " &
                                                            " , leave_line_before_flag " &
                                                      " FROM " &
                                                            " custom_form_questions " &
                                                     " WHERE " &
                                                            " cust_form_sec_id = sec_rec.cust_form_sec_id " &
                                                            " ) LOOP " &
                                                               " l_err_point := 12 ;" &
                                                               " l_dest_cust_form_ques_id := NULL ; " &
                                                                " SELECT cla_cust_form_ques_seq.NEXTVAL INTO l_dest_cust_form_ques_id FROM dual; " &
                                                                " /*-- Insert questions */ " &
                                                                   " l_err_point := 13 ;" &
                                                                " INSERT INTO " &
                                                                    " custom_form_questions ( " &
                                                                    "  cust_form_ques_id " &
                                                                    " , question_text " &
                                                                    " , answer_type " &
                                                                    " , gather_detail_ans_flag " &
                                                                    " , display_flag " &
                                                                    " , display_seq " &
                                                                    " , required_flag " &
                                                                    " , validation_range_from " &
                                                                    " , validation_range_to " &
                                                                    " , gather_detail_ans_req_flag " &
                                                                    " , help_text " &
                                                                    " , hint_text " &
                                                                    " , question_number " &
                                                                    " , decimals " &
                                                                    " , leave_line_before_flag " &
                                                                    " , cust_form_sec_id " &
                                                                    " ) " &
                                                                " VALUES ( " &
                                                                        " l_dest_cust_form_ques_id " &
                                                                        " , ques_rec.question_text " &
                                                                        " , ques_rec.answer_type " &
                                                                        " , ques_rec.gather_detail_ans_flag " &
                                                                        " , ques_rec.display_flag " &
                                                                        " , ques_rec.display_seq " &
                                                                        " , ques_rec.required_flag " &
                                                                        " , ques_rec.validation_range_from " &
                                                                        " , ques_rec.validation_range_to " &
                                                                        " , ques_rec.gather_detail_ans_req_flag " &
                                                                        " , ques_rec.help_text " &
                                                                        " , ques_rec.hint_text " &
                                                                        " , ques_rec.question_number " &
                                                                        " , ques_rec.decimals " &
                                                                        " , ques_rec.leave_line_before_flag " &
                                                                        " , l_dest_cust_form_sec_id " &
                                                                        " ) ; " &
                                                                          " l_err_point := 14 ;" &
                                                                    " FOR ans_rec IN ( " &
                                                                            " SELECT " &
                                                                                " description " &
                                                                                " , display_flag " &
                                                                                " , display_seq " &
                                                                                " , gather_detail_ans_req_flag " &
                                                                                " , alert_flag " &
                                                                            " FROM " &
                                                                                " custom_potential_answers " &
                                                                            " WHERE " &
                                                                                " cust_form_ques_id = ques_rec.cust_form_ques_id " &
                                                                                " ) " &
                                                                            " LOOP " &
                                                                            " l_err_point := 15 ;" &
                                                                            " INSERT INTO " &
                                                                                    " custom_potential_answers ( " &
                                                                                    "  description " &
                                                                                    " , display_flag " &
                                                                                    " , display_seq " &
                                                                                    " , gather_detail_ans_req_flag " &
                                                                                    " , alert_flag " &
                                                                                    " , cust_form_ques_id " &
                                                                                    " ) " &
                                                                            " VALUES ( " &
                                                                                    " ans_rec.description " &
                                                                                    " , ans_rec.display_flag " &
                                                                                    " , ans_rec.display_seq " &
                                                                                    " , ans_rec.gather_detail_ans_req_flag " &
                                                                                    " , ans_rec.alert_flag " &
                                                                                    " , l_dest_cust_form_ques_id " &
                                                                            " ) ; " &
                                                                        " END LOOP ; " &
                                                                    " END LOOP ; " &
                                                                " END LOOP ; " &
                                                            " <<next_record>> " &
                                                            " NULL ; " &
                                                        " END LOOP; " &
                                                        " CLOSE l_cursor ; " &
                                                        " l_err_point := 16 ;" &
                                                        " IF l_dup_cust_form_exists_flag = 'Y' THEN " &
                                                            " l_err_point := 16.1 ;" &
                                                            " :P_MESSAGE := 'Cannot copy following ' || l_number || ' wellness survey(s), since destination group is having survey(s) of same name:' || CHR(10) || l_dup_cust_form_name ; " &
                                                        " ELSE " &
                                                            " l_err_point := 16.2 ;" &
                                                            " :P_MESSAGE := 'SUCCESS'; " &
                                                         " END IF ; " &
                                                        " EXCEPTION " &
                                                            " WHEN OTHERS THEN " &
                                                                " IF l_cursor%ISOPEN THEN " &
                                                                    " CLOSE l_cursor ; " &
                                                                " END IF; " &
                                                                " :P_MESSAGE := 'ERROR -  ' || l_err_point  || 'IN COPYING WELLNESS SURVEYS - '  || SQLERRM ; " &
                                                            " ROLLBACK ; " &
                                                    " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = DestinationGrpID
            cmd.Parameters.Add("P_DEST_APP_NAME", OracleType.VarChar, 20).Value = "ADS"
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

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

    ' Added by Surya K on 10-June-2020
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunWellnessSurveyReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "ViewWellnessSurvey", paramlist, "pdf")
        Return OutFileName
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
