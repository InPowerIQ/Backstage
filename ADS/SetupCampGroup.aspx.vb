'===============================================================
'' Purpose :To Creat Student ID prefix for a gropu and for copying Forms for camp within the groups

''=======================================================================
''    Who                When                        What
'' -----------         -----------                  ----------------------
''  Meenakshi           14-Dec-2017                    Intial
''
''  Meenakshi           21-jun-2018                    Changed nameroutine to package in ManageCampGroupInfo
''
'' Abishek S            23-JUL-2019                    Added form type in query
''
'' Sruthi G             27-Mar-2020                     cloud migration
'' =================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class ADS_SetupCampGroup
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_connStr As New ConnString
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT  " & _
                            " g.grp_id " & _
                                " , g.grp_num " & _
                                " , g.name " & _
                        " FROM " & _
                                " groups g " & _
                        " WHERE" & _
                                EnterKeyCond &
                                " AND ( g.school_flag = 'Y' OR g.k_12_flag = 'Y' )  " & _
                        " ORDER BY  " & _
                                " g.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try
                con.Open()
                daGrp.Fill(dtGrp)

                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrp.Dispose()
                daGrp.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStudentIDPrefix(ByVal GrpID As Integer) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = ""
        Dim l_connStr As New ConnString
        Dim StuIDPreVal As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            Dim query As String = " SELECT " & _
                                                "  cgi.grp_id " & _
                                                "  , cgi.camp_grp_info_id " & _
                                                "  , cgi.student_id_prefix " & _
                                    " FROM " & _
                                                " camp_group_info cgi" & _
                                    " WHERE " & _
                                                "  cgi.grp_id = " & GrpID & _
                                    " ORDER BY  " & _
                                                " camp_grp_info_id "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd = con.CreateCommand
            cmd.CommandText = query
            StuIDPreVal = cmd.ExecuteReader

            If StuIDPreVal.HasRows Then
                StuIDPreVal.Read()
                result = String.Format("{0}|{1}|{2}|{3}", "SUCCESS", StuIDPreVal("grp_id"), StuIDPreVal("camp_grp_info_id"),
                                                                        StuIDPreVal("student_id_prefix"))
            Else
                result = "NO_RECORD"
            End If

            StuIDPreVal.Close()

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageCampGroupInfo(ByVal GrpID As String, ByVal StudentIDPrefix As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("ADS_CAMP_PKG.MNG_CAMP_GROUP_INFO", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpID
            cmd.Parameters.Add("P_STUDENT_ID_PREFIX", OracleType.VarChar, 20).Value = IIf(StudentIDPrefix = "", DBNull.Value, StudentIDPrefix.ToUpper)
            cmd.Parameters.Add("P_TYPE", OracleType.VarChar, 20).Value = "STUDENT_ID_PREFIX"
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCamp(ByVal GrpID As String, ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Camp)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCamp As New OracleDataAdapter
        Dim dsCamp As New DataSet
        Dim CampList As New System.Collections.Generic.List(Of Camp)
        Dim l_Camp As New Camp
        Dim filterExpressionval As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Camp = New Camp
            l_Camp.ErrMsg = "Session Expired"
            CampList.Add(l_Camp)
            Return CampList
        End If

        For Each expression As GridFilterExpression In filterExpression

            filterExpressionval = wsBackStage.GetFilterExpression(expression)
            If filterExpressionval <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionval.ToUpper
                l_filterExpression = Replace(l_filterExpression, "CAMP_DESCRIPTION", "UPPER(CAMP_DESCRIPTION)")
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " camp_description, eff_date desc ", sortExpression)

        Try
            con.Open()

            Dim query As String = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                        " q.*  " & _
                                        " , Count(*) OVER()                                  RowCount " & _
                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " )   rnum " & _
                                    " FROM ( " & _
                                        "  SELECT " & _
                                            " g.grp_id " & _
                                            " , cf.camp_id " & _
                                            " , cf.camp_code " & _
                                            " , cf.camp_description " & _
                                            " , cf.effective_date                           eff_date " & _
                                            " , TO_CHAR( cf.effective_date, 'MM-DD-YYYY')   effective_date " & _
                                            " , TO_CHAR( cf.termination_date, 'MM-DD-YYYY') termination_date " & _
                                            " , ss.description sport_description" & _
                                        " FROM " & _
                                            " camp_info             cf " & _
                                            " JOIN groups           g   ON ( g.grp_id = cf.grp_id )" & _
                                            " JOIN student_sports   ss  ON ( ss.sport_id = cf.sport_id ) " & _
                                        " WHERE " & _
                                            " g.grp_id = " & GrpID & _
                                    " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                                    " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daCamp.SelectCommand = cmd
            daCamp.Fill(dsCamp)

            For Each drCamp As DataRow In dsCamp.Tables(0).Rows
                l_Camp = New Camp
                l_Camp.grp_id = drCamp("grp_id").ToString
                l_Camp.camp_id = drCamp("camp_id").ToString
                l_Camp.camp_code = drCamp("camp_code").ToString
                l_Camp.camp_description = drCamp("camp_description").ToString
                l_Camp.effective_date = drCamp("effective_date").ToString
                l_Camp.termination_date = drCamp("termination_date").ToString
                l_Camp.sport_description = drCamp("sport_description").ToString
                l_Camp.RowCount = drCamp("RowCount").ToString
                l_Camp.ErrMsg = "SUCCESS"
                CampList.Add(l_Camp)
            Next
        Catch ex As Exception
            l_Camp = New Camp
            l_Camp.ErrMsg = ex.Message.Replace("""", "'")
            CampList.Add(l_Camp)
        Finally
            dsCamp.Clear()
            daCamp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CampList
    End Function

    Public Class Camp
        Private _grp_id As String
        Private _camp_id As String
        Private _camp_code As String
        Private _camp_description As String
        Private _effective_date As String
        Private _termination_date As String
        Private _sport_description As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property grp_id As Int64
            Get
                Return _grp_id
            End Get
            Set(ByVal value As Int64)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property camp_id As Int64
            Get
                Return _camp_id
            End Get
            Set(ByVal value As Int64)
                If Me._camp_id <> value Then
                    Me._camp_id = value
                End If
            End Set
        End Property

        Public Property camp_code As String
            Get
                Return _camp_code
            End Get
            Set(ByVal value As String)
                If Me._camp_code <> value Then
                    Me._camp_code = value
                End If
            End Set
        End Property

        Public Property camp_description As String
            Get
                Return _camp_description
            End Get
            Set(ByVal value As String)
                If Me._camp_description <> value Then
                    Me._camp_description = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return _effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property termination_date As String
            Get
                Return _termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property

        Public Property sport_description As String
            Get
                Return _sport_description
            End Get
            Set(ByVal value As String)
                If Me._sport_description <> value Then
                    Me._sport_description = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetDestCamp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim query As String = " SELECT " & _
                                             " ci.camp_id " & _
                                             " , ci.camp_code " & _
                                             " , ci.camp_description " & _
                                " FROM " & _
                                            " camp_info ci" & _
                                " WHERE " & _
                                            " ci.grp_id = " & context("GrpID") & _
                                            " AND ci.camp_id NOT IN ( " & context("CampID") & ")" & _
                                            " AND  ci.status = 'NEW' " & _
                                " ORDER BY " & _
                                            " ci.camp_description "

        Dim cmd As New OracleCommand(query, con)
        Dim daCamp As New OracleDataAdapter(cmd)
        Dim dtCamp As New DataTable
        Try
            con.Open()
            daCamp.Fill(dtCamp)
            For Each dtRow As DataRow In dtCamp.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("camp_code").ToString()
                itemData.Value = dtRow("camp_id").ToString()
                itemData.Attributes("camp_code") = dtRow("camp_code").ToString()
                itemData.Attributes("camp_description") = dtRow("camp_description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtCamp.Dispose()
            daCamp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCopyForms(ByVal CampID As String, ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CopyForms)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCopyForms As New OracleDataAdapter
        Dim dsCopyForms As New DataSet
        Dim CopyFormsList As New System.Collections.Generic.List(Of CopyForms)
        Dim l_CopyForms As New CopyForms
        Dim filterExpressionval As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CopyForms = New CopyForms
            l_CopyForms.ErrMsg = "Session Expired"
            CopyFormsList.Add(l_CopyForms)
            Return CopyFormsList
        End If

        For Each expression As GridFilterExpression In filterExpression
            filterExpressionval = wsBackStage.GetFilterExpression(expression)
            If filterExpressionval <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionval.ToUpper
                l_filterExpression = Replace(l_filterExpression, "DESCRIPTION", "UPPER(DESCRIPTION)")
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " Description ", sortExpression)

        'Added form type in query' - Abishek S (23-JUL-2019)

        Try
            con.Open()

            Dim query As String = " SELECT * FROM ( " & _
                                            " SELECT " & _
                                                         " q.*  " & _
                                                         " , Count(*) OVER()                                  RowCount " & _
                                                         " , ROW_NUMBER() OVER ( " & l_sortExpression & " )   rnum " & _
                                             " FROM  " & _
                                                                "  ( SELECT " & _
                                                                                    " cf.cust_form_id  " & _
                                                                                    " , cf.description         Description" & _
                                                                                    " , ci.camp_id" & _
                                                                    " FROM " & _
                                                                                    " custom_forms cf " & _
                                                                                    " JOIN camp_info ci ON (ci.camp_id = cf.camp_id) " & _
                                                                    " WHERE " & _
                                                                                 "cf.form_type='CUSTOM_FORM'" & _
                                                                                 " AND ci.camp_id = " & CampID & _
                                         " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                                    " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daCopyForms.SelectCommand = cmd
            daCopyForms.Fill(dsCopyForms)

            For Each drCopyForms As DataRow In dsCopyForms.Tables(0).Rows
                l_CopyForms = New CopyForms
                l_CopyForms.cust_form_id = drCopyForms("cust_form_id").ToString
                l_CopyForms.Description = drCopyForms("Description").ToString
                l_CopyForms.camp_id = drCopyForms("camp_id").ToString
                l_CopyForms.RowCount = drCopyForms("RowCount").ToString
                l_CopyForms.ErrMsg = "SUCCESS"
                CopyFormsList.Add(l_CopyForms)
            Next
        Catch ex As Exception
            l_CopyForms = New CopyForms
            l_CopyForms.ErrMsg = ex.Message.Replace("""", "'")
            CopyFormsList.Add(l_CopyForms)
        Finally
            dsCopyForms.Clear()
            daCopyForms.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CopyFormsList
    End Function

    Public Class CopyForms
        Private _cust_form_id As String
        Private _Description As String
        Private _camp_id As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property cust_form_id As Int64
            Get
                Return _cust_form_id
            End Get
            Set(ByVal value As Int64)
                If Me._cust_form_id <> value Then
                    Me._cust_form_id = value
                End If
            End Set
        End Property

        Public Property Description As String
            Get
                Return _Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property

        Public Property camp_id As Int64
            Get
                Return _camp_id
            End Get
            Set(ByVal value As Int64)
                If Me._camp_id <> value Then
                    Me._camp_id = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCopyForm(ByVal SelCampForms As String, ByVal cbSelectAll As Boolean, ByVal SourceCampID As String, ByVal DestCampID As String) As String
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
                                    "form_type='CUSTOM_FORM'" & _
                                    " AND camp_id = " & SourceCampID
        Else
            SelectQuery = SelCampForms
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
                                            " , l_panel_req_flag " & _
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
                                        " camp_id = :P_DEST_CAMP_ID " & _
                                        " AND application_name = 'ADS' " & _
                                        " AND TRIM(UPPER(description)) = TRIM(UPPER(l_description)) ; " & _
                                    " l_err_point := 2 ;" & _
                                    " IF l_cnt > 0 THEN " & _
                                        " l_description := l_description ||'_'|| TO_CHAR (SYSDATE, 'YYYYMMDDHH24MISS') ; " & _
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
                                            " , camp_id  " & _
                                            " , application_name " & _
                                            " , form_type " & _
                                            " ) " & _
                                    " VALUES ( " & _
                                            " l_dest_cust_form_id " & _
                                            " , l_description " & _
                                            " , l_disp_flag " & _
                                            " , l_panel_req_flag " & _
                                            " , :P_DEST_CAMP_ID " & _
                                            " , 'ADS' " & _
                                            " , l_form_type " & _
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
                                                "       NULL                cust_form_panel_id" & _
                                                "       , cust_form_id " & _
                                                "       , NULL              description " & _
                                                "       , NULL              display_flag " & _
                                                "       , NULL              display_seq" & _
                                                "       , NULL              hint_text" & _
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
                                                        " END LOOP; " & _
                                                        " CLOSE l_cursor ; " & _
                                                        " l_err_point := 16 ;" & _
                                                        " :P_MESSAGE := 'SUCCESS'; " & _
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
            cmd.Parameters.Add("P_DEST_CAMP_ID", OracleType.Number, 10).Value = DestCampID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function
End Class
