'===============================================================
'' Purpose : Consists of both  Tests and test for the respective sports

''=======================================================================
''    Who                           When                        What
'' -----------                  -----------                  ----------------------
''  Meenakshi                    14-Dec-17                    IntiaL
''  
'' Muralidharan                  01-Aug-19                    Changes done for Imperial/Metric Units.
''
'' Sruthi V                      12-Aug-19                    Imperial/Metric Changes 
'' 
'' Sruthi G                        27-Mar-2020                     cloud migration


Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Partial Class ADS_TestGeneralList
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsTest.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rbTestCancel.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        Session("Browser_Name") = UCase(Request.Browser.Browser)
        If Session("Browser_Name") = "CHROME" Then
            tdCode.Style.Add("width", "140px")
            tdmetric.Style.Add("width", "132px")
            tdImperial.Style.Add("width", "132px")
            tdImpIntensityWeight.Style.Add("width", "115px")
            tdMetIntensityWeight.Style.Add("width", "115px")
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTestCategory() As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connStr As New ConnString
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                        "    description " &
                        "   , test_cat_id " &
                " FROM " &
                        " test_categories  " &
                " ORDER BY " &
                        " display_seq,  description"

        Dim con As New OracleConnection
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("description").ToString
                itemData.Value = dtRow("test_cat_id").ToString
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetParentTest() As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connStr As New ConnString
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                        "    ct.cond_test_id " &
                        "   , ct.description             Test_Description" &
                " FROM " &
                        " conditioning_tests ct  " &
                " WHERE " &
                        " ct.dtl_exists_flag = 'Y'"

        Dim con As New OracleConnection
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("Test_Description").ToString
                itemData.Value = dtRow("cond_test_id").ToString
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSports(ByVal testID As String) As System.Collections.Generic.IList(Of Sports)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSports As New OracleDataAdapter
        Dim dsSports As New DataSet
        Dim SportsList As New System.Collections.Generic.List(Of Sports)
        Dim l_Sports As New Sports
        Dim ErrMsg As New OracleParameter

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Sports = New Sports
            l_Sports.ErrMsg = "Session Expired"
            SportsList.Add(l_Sports)
            Return SportsList
        End If

        Try
            con.Open()

            Dim query As String = " SELECT " &
                                    " ss.sport_id " &
                                    " , ss.description  Sport_Desc" &
                                    " , NVL2((SELECT cst.sport_id FROM camp_sport_tests cst WHERE cst.sport_id = ss.sport_id AND cst.cond_test_id = " & testID & "  ), 'True', 'False')  SelSport" &
                    " FROM " &
                                    " student_sports ss  " &
                    " ORDER BY " &
                                    " SelSport DESC, ss.description "

            cmd = New OracleCommand(query, con)
            daSports.SelectCommand = cmd
            daSports.Fill(dsSports)

            For Each drTest As DataRow In dsSports.Tables(0).Rows
                l_Sports = New Sports
                l_Sports.sport_id = drTest("sport_id").ToString
                l_Sports.Sport_Desc = drTest("Sport_Desc").ToString
                l_Sports.SelSport = drTest("SelSport").ToString
                l_Sports.ErrMsg = "SUCCESS"
                SportsList.Add(l_Sports)
            Next

        Catch ex As Exception
            l_Sports = New Sports
            l_Sports.ErrMsg = ex.Message.Replace("""", "'")
            SportsList.Add(l_Sports)
        Finally
            dsSports.Dispose()
            daSports.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try
        Return SportsList
    End Function

    Public Class Sports
        Private _sport_id As Int64
        Private _Sport_Desc As String
        Private _SelSport As String
        Private _ErrMsg As String

        Public Property sport_id As Int64
            Get
                Return _sport_id
            End Get
            Set(ByVal value As Int64)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property

        Public Property SelSport As String
            Get
                Return _SelSport
            End Get
            Set(ByVal value As String)
                If Me._SelSport <> value Then
                    Me._SelSport = value
                End If
            End Set
        End Property

        Public Property Sport_Desc As String
            Get
                Return _Sport_Desc
            End Get
            Set(ByVal value As String)
                If Me._Sport_Desc <> value Then
                    Me._Sport_Desc = value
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
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ModifySports(ByVal l_SportListXML As String, ByVal TestID As String) As String
        Dim ErrMsg As OracleParameter
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim Result As String = ""

        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            Dim query As String = " DECLARE " &
                                        " l_err_point       NUMBER := 0 ;  " &
                                        " l_cnt             NUMBER ; " &
                                        " l_sport           XMLTYPE := xmltype.createxml(:P_SPORT_XML) ; " &
                                 " BEGIN " &
                                            " l_err_point := 1 ;  " &
                                            " SELECT COUNT(*) INTO l_cnt FROM camp_sport_tests WHERE cond_test_id = :P_COND_TEST_ID ; " &
                                            " l_err_point := 2 ;  " &
                                            " IF l_cnt > 0 THEN  " &
                                                " DELETE FROM camp_sport_tests WHERE cond_test_id = :P_COND_TEST_ID ; " &
                                            " END IF ; " &
                                            " l_err_point := 3 ;  " &
                                            " INSERT  INTO " &
                                            "   camp_sport_tests ( " &
                                            "		sport_id " &
                                            "	    , cond_test_id " &
                                            "   ) " &
                                            " SELECT " &
                                            "   TRIM(EXTRACTVALUE(VALUE(X), '/sport_id'))  sport_id " &
                                            "   , :P_COND_TEST_ID " &
                                            " FROM " &
                                            "   TABLE(XMLSEQUENCE(l_sport.EXTRACT('/Sports/sport_id'))) X  ; " &
                                            " :P_MESSAGE := 'SUCCESS'; " &
                                " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING - MNG_CAMP_SPORT_TESTS' || SQLERRM ;  " &
                                        " ROLLBACK ; " &
                                " END ;  "
            Cmd = New OracleCommand(query, Con)
            Cmd.CommandType = Data.CommandType.Text
            Cmd.Parameters.Add("P_SPORT_XML", OracleType.Clob).Value = IIf(l_SportListXML <> "", l_SportListXML, DBNull.Value)
            Cmd.Parameters.Add("P_COND_TEST_ID", OracleType.Number, 10).Value = TestID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS"
            Else
                Result = "ERROR" + "|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")

        Finally
            Con.Close()
            Cmd.Dispose()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function Insert_Update_Delete_Test(ByVal Testmode As String, ByVal TestID As String, ByVal Test_code As String, ByVal Test_Desc As String, ByVal trackable_Source As String, ByVal Category As String, ByVal Unit_Of_Measurement As String, ByVal ImpIntenWeight As String, ByVal MetricUOM As String, ByVal ResultMetricUOM As String, ByVal MetIntenWeight As String, ByVal CalibUOM As String, ByVal CalDistance As String, ByVal SysFlag As String, ByVal Result_Format_Decimal As String, ByVal Result_RoundOff_Type As String, ByVal Result_Format_UOM As String, ByVal display_seq As String, ByVal sets_reps_needed_flag As String, ByVal measure_maximum_flag As String, ByVal multi_reps_flag As String, ByVal dtl_exists_flag As String, ByVal parent_cond_test As String, ByVal Requires_weight_flag As String, ByVal video_allowed_flag As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, Test_ID As OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " DECLARE " &
                    "          l_err_point   NUMBER := 0 ; " &
                    " BEGIN " &
                    "          l_err_point := 1; " &
                    "          IF :P_TESTMODE = 'INSERT'  THEN " &
                    "              INSERT INTO " &
                    "                    conditioning_tests( " &
                    "                                               test_code " &
                    " 						                        , description " &
                    " 						                        , trackable_source " &
                    " 						                        , unit_of_measurement " &
                    " 						                        , result_format_decimals " &
                    " 						                        , result_roundoff_type " &
                    " 						                        , result_format_uom " &
                    " 						                        , intensity_weight_lbs " &
                    "                                               , intensity_weight_kgs " &
                    "                                               , display_seq" &
                    "                                               , test_cat_id" &
                    "                                               , sets_reps_needed_flag" &
                    "                                               , measure_maximum_flag" &
                    "                                               , multi_reps_flag" &
                    "                                               , dtl_exists_flag" &
                    "                                               , parent_cond_test_id" &
                    "                                               , requires_weight_flag" &
                    "                                               , video_allowed_flag" &
                    "                                               , sys_default_flag" &
                    "                                               , acc_calib_uom" &
                    "                                               , acc_calib_distance" &
                    "                                               , metric_uom" &
                    "                                               , metric_result_format_uom" &
                    "                                       ) " &
                    "                               VALUES ( " &
                    "                                               :P_TEST_CODE  " &
                    "                                               , :P_DESCRIPTION " &
                    "                                               , :P_TRACKABLE_SOURCE " &
                    "                                               , :P_UNIT_OF_MEASUREMENT " &
                    " 						                        , :P_RESULT_FORMAT_DECIMALS " &
                    " 						                        , :P_RESULT_ROUNDOFF_TYPE " &
                    " 						                        , :P_RESULT_FORMAT_UOM " &
                    " 						                        , :P_INTENSITY_WEIGHT_LBS " &
                    "                                               , :P_INTENSITY_WEIGHT_KGS " &
                    "                                               , :P_DISPLAY_SEQ" &
                    "                                               , :P_TEST_CAT_ID" &
                    "                                               , :P_SETS_REPS_NEEDED_FLAG" &
                    "                                               , :P_MEASURE_MAXIMUM_FLAG" &
                    "                                               , :P_MULTI_REPS_FLAG" &
                    "                                               , :P_DTL_EXISTS_FLAG" &
                    "                                               , :P_PARENT_COND_TEST_ID" &
                    "                                               , :P_REQUIRES_WEIGHT_FLAG" &
                    "                                               , :P_VIDEO_ALLOWED_FLAG" &
                    "                                               , :P_SYS_DEFAULT_FLAG" &
                    "                                               , :P_ACC_CALIB_UOM" &
                    "                                               , :P_ACC_CALIB_DISTANCE" &
                    "                                               , :P_METRIC_UOM" &
                    "                                               , :P_METRIC_RESULT_FORMAT_UOM" &
                    "                                       ) " &
                    "                 RETURNING " &
                    "                                   cond_test_id " &
                    "                 INTO " &
                    "                                   :P_COND_TEST_ID ; " &
                    "            l_err_point := 2; " &
                    "   ELSIF :P_TESTMODE = 'UPDATE' THEN " &
                    "                        UPDATE  " &
                    "                              conditioning_tests " &
                    "                       SET " &
                    "                               test_code               = :P_TEST_CODE " &
                    "                              , description            = : P_DESCRIPTION " &
                    "                              , trackable_source       = :P_TRACKABLE_SOURCE " &
                    "                              , unit_of_measurement    = :P_UNIT_OF_MEASUREMENT " &
                    " 						       , result_format_decimals = :P_RESULT_FORMAT_DECIMALS  " &
                    " 						       , result_roundoff_type   = :P_RESULT_ROUNDOFF_TYPE  " &
                    " 						       , result_format_uom      = :P_RESULT_FORMAT_UOM " &
                    " 						       , intensity_weight_lbs   = :P_INTENSITY_WEIGHT_LBS  " &
                    "                              , intensity_weight_kgs   = :P_INTENSITY_WEIGHT_KGS  " &
                    "                              , display_seq            = :P_DISPLAY_SEQ" &
                    "                              , sets_reps_needed_flag  = :P_SETS_REPS_NEEDED_FLAG" &
                    "                              , measure_maximum_flag   = :P_MEASURE_MAXIMUM_FLAG" &
                    "                              , multi_reps_flag        = :P_MULTI_REPS_FLAG" &
                    "                              , dtl_exists_flag        = :P_DTL_EXISTS_FLAG" &
                    "                              , parent_cond_test_id    = :P_PARENT_COND_TEST_ID" &
                    "                              , requires_weight_flag   = :P_REQUIRES_WEIGHT_FLAG" &
                    "                              , video_allowed_flag     = :P_VIDEO_ALLOWED_FLAG" &
                    "                              , sys_default_flag	    = :P_SYS_DEFAULT_FLAG" &
                    "                              , acc_calib_uom	        = :P_ACC_CALIB_UOM" &
                    "                              , acc_calib_distance	    = :P_ACC_CALIB_DISTANCE" &
                    "                              , metric_uom		        = :P_METRIC_UOM" &
                    "                              , metric_result_format_uom = :P_METRIC_RESULT_FORMAT_UOM" &
                    "                        WHERE  " &
                    "                           COND_TEST_ID = :P_COND_TEST_ID ; " &
                    "            l_err_point := 3; " &
                    "      ELSIF   :P_TESTMODE = 'DELETE' THEN " &
                    "             DELETE  FROM  conditioning_tests WHERE   cond_test_id = :P_COND_TEST_ID ; " &
                    "    END IF ; " &
                    "       :P_MESSAGE := 'SUCCESS' ; " &
                    "    EXCEPTION " &
                    "        WHEN OTHERS THEN  " &
                    "             :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING CONDITIONING_TESTS - '   ||  SQLERRM  ; " &
                    "               ROLLBACK; " &
                    "  END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            Test_ID = New OracleParameter("P_COND_TEST_ID", OracleType.Number, 10)
            Test_ID.Direction = ParameterDirection.InputOutput
            Test_ID.Value = IIf(TestID <> "", TestID, DBNull.Value)
            cmd.Parameters.Add(Test_ID)
            cmd.Parameters.Add("P_TEST_CODE", OracleType.VarChar, 20).Value = IIf(Test_code = "", DBNull.Value, Test_code.ToUpper)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = IIf(Test_Desc = "", DBNull.Value, Test_Desc.ToUpper)
            cmd.Parameters.Add("P_TRACKABLE_SOURCE", OracleType.VarChar, 20).Value = IIf(trackable_Source = "", DBNull.Value, trackable_Source)
            cmd.Parameters.Add("P_UNIT_OF_MEASUREMENT", OracleType.VarChar, 10).Value = IIf(Unit_Of_Measurement = "", DBNull.Value, Unit_Of_Measurement)
            cmd.Parameters.Add("P_TESTMODE", OracleType.VarChar, 20).Value = Testmode
            cmd.Parameters.Add("P_RESULT_FORMAT_DECIMALS", OracleType.Number, 1).Value = IIf(Result_Format_Decimal = "", DBNull.Value, Result_Format_Decimal)
            cmd.Parameters.Add("P_RESULT_ROUNDOFF_TYPE", OracleType.VarChar, 5).Value = IIf(Result_RoundOff_Type = "", DBNull.Value, Result_RoundOff_Type)
            cmd.Parameters.Add("P_RESULT_FORMAT_UOM", OracleType.VarChar, 15).Value = IIf(Result_Format_UOM = "", DBNull.Value, Result_Format_UOM)
            cmd.Parameters.Add("P_INTENSITY_WEIGHT_LBS", OracleType.Number).Value = IIf(ImpIntenWeight = "", DBNull.Value, ImpIntenWeight)
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(display_seq = "", DBNull.Value, display_seq)
            cmd.Parameters.Add("P_TEST_CAT_ID", OracleType.Number, 10).Value = IIf(Category = "", DBNull.Value, Category)
            cmd.Parameters.Add("P_SETS_REPS_NEEDED_FLAG", OracleType.VarChar, 1).Value = IIf(sets_reps_needed_flag = "", DBNull.Value, sets_reps_needed_flag)
            cmd.Parameters.Add("P_MEASURE_MAXIMUM_FLAG", OracleType.VarChar, 1).Value = IIf(measure_maximum_flag = "", DBNull.Value, measure_maximum_flag)
            cmd.Parameters.Add("P_MULTI_REPS_FLAG", OracleType.VarChar, 1).Value = IIf(multi_reps_flag = "", DBNull.Value, multi_reps_flag)
            cmd.Parameters.Add("P_DTL_EXISTS_FLAG", OracleType.VarChar, 1).Value = IIf(dtl_exists_flag = "", DBNull.Value, dtl_exists_flag)
            cmd.Parameters.Add("P_PARENT_COND_TEST_ID", OracleType.Number, 10).Value = IIf(parent_cond_test = "", DBNull.Value, parent_cond_test)
            cmd.Parameters.Add("P_REQUIRES_WEIGHT_FLAG", OracleType.VarChar, 1).Value = IIf(Requires_weight_flag = "", DBNull.Value, Requires_weight_flag)
            cmd.Parameters.Add("P_VIDEO_ALLOWED_FLAG", OracleType.VarChar, 1).Value = IIf(video_allowed_flag = "", DBNull.Value, video_allowed_flag)
            cmd.Parameters.Add("P_INTENSITY_WEIGHT_KGS", OracleType.Number).Value = IIf(MetIntenWeight = "", DBNull.Value, MetIntenWeight)
            cmd.Parameters.Add("P_SYS_DEFAULT_FLAG", OracleType.VarChar, 1).Value = IIf(SysFlag = "", DBNull.Value, SysFlag)
            cmd.Parameters.Add("P_ACC_CALIB_UOM", OracleType.VarChar, 30).Value = IIf(CalibUOM = "", DBNull.Value, CalibUOM)
            cmd.Parameters.Add("P_ACC_CALIB_DISTANCE", OracleType.Number, 10).Value = IIf(CalDistance = "", DBNull.Value, CalDistance)
            cmd.Parameters.Add("P_METRIC_UOM", OracleType.VarChar, 30).Value = IIf(MetricUOM = "", DBNull.Value, MetricUOM)
            cmd.Parameters.Add("P_METRIC_RESULT_FORMAT_UOM", OracleType.VarChar, 30).Value = IIf(ResultMetricUOM = "", DBNull.Value, ResultMetricUOM)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If Testmode <> "DELETE" Then
                    result = "SUCCESS|" + Test_ID.Value.ToString
                Else
                    result = "SUCCESS|" + ""
                End If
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSportTest(ByVal SportID As Int64, ByVal pageIndex As String, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of SportTest)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSportTest As New OracleDataAdapter
        Dim dsSportTest As New DataSet
        Dim SportTestList As New System.Collections.Generic.List(Of SportTest)
        Dim l_SportTest As New SportTest
        Dim ErrMsg As New OracleParameter
        Dim filterExpressionval As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_SportTest = New SportTest
            l_SportTest.ErrMsg = "Session Expired"
            SportTestList.Add(l_SportTest)
            Return SportTestList
        End If

        For Each expression As GridFilterExpression In filterExpression
            expression.FieldName = "UPPER(" + expression.FieldName + ")"
            If expression.FieldValue <> "" Then
                expression.FieldValue = expression.FieldValue.ToUpper
            End If
            filterExpressionval = wsBackStage.GetFilterExpression(expression)
            If filterExpressionval <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionval.ToUpper
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        l_sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " Test_Description, trackable_Source ", sortExpression) & "  ,   camp_sport_test_id "

        Try
            con.Open()

            Dim query As String = " SELECT * FROM ( " &
                                            " SELECT " &
                                                         " q.*  " &
                                                         " , Count(*) OVER()                                  RowCount " &
                                                         " , ROW_NUMBER() OVER ( " & l_sortExpression & " )   rnum " &
                                             " FROM  " &
                                                                "  (  SELECT " &
                                                                                    " csp.camp_sport_test_id " &
                                                                                    " , csp.sport_id " &
                                                                                    " , ct.cond_test_id " &
                                                                                    " , ct.test_code                Code " &
                                                                                    " , ct.description              Test_Description " &
                                                                                    " , ct.trackable_source " &
                                                                                    " , ct.unit_of_measurement         unit_of_measurement " &
                                                                                    " , ct.result_format_uom           result_format_uom " &
                                                                                    " , ct.metric_uom                  metric_uom " &
                                                                                    " , ct.metric_result_format_uom    metric_result_format_uom " &
                                                                                    " , ct.acc_calib_uom               acc_calib_uom " &
                                                                                    " , ct.acc_calib_distance          acc_calib_distance " &
                                                                     " FROM " &
                                                                                    " camp_sport_tests	csp " &
                                                                                    " JOIN conditioning_tests	ct	ON	( ct.cond_test_id = csp.cond_test_id ) " &
                                                                    " WHERE " &
                                                                                    " csp.sport_id = " & SportID &
                                         " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                    " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daSportTest.SelectCommand = cmd
            daSportTest.Fill(dsSportTest)

            For Each drSportTest As DataRow In dsSportTest.Tables(0).Rows
                l_SportTest = New SportTest
                l_SportTest.camp_sport_test_id = drSportTest("camp_sport_test_id").ToString
                l_SportTest.sport_id = drSportTest("sport_id").ToString
                l_SportTest.cond_test_id = drSportTest("cond_test_id").ToString
                l_SportTest.Code = drSportTest("Code").ToString
                l_SportTest.Test_Description = drSportTest("Test_Description").ToString
                l_SportTest.trackable_source = drSportTest("trackable_source").ToString
                l_SportTest.unit_of_measurement = drSportTest("unit_of_measurement").ToString
                l_SportTest.result_format_uom = drSportTest("result_format_uom").ToString
                l_SportTest.metric_uom = drSportTest("metric_uom").ToString
                l_SportTest.metric_result_format_uom = drSportTest("metric_result_format_uom").ToString
                l_SportTest.acc_calib_uom = drSportTest("acc_calib_uom").ToString
                l_SportTest.acc_calib_distance = drSportTest("acc_calib_distance").ToString
                l_SportTest.RowCount = drSportTest("RowCount").ToString
                l_SportTest.ErrMsg = "SUCCESS"
                SportTestList.Add(l_SportTest)
            Next
        Catch ex As Exception
            l_SportTest = New SportTest
            l_SportTest.ErrMsg = ex.Message.Replace("""", "'")
            SportTestList.Add(l_SportTest)
        Finally
            dsSportTest.Clear()
            daSportTest.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SportTestList
    End Function

    Public Class SportTest
        Private _camp_sport_test_id As Int64
        Private _sport_id As Int64
        Private _cond_test_id As Int64
        Private _Code As String
        Private _Test_Description As String
        Private _trackable_source As String
        Private _unit_of_measurement As String
        Private _result_format_uom As String
        Private _metric_uom As String
        Private _metric_result_format_uom As String
        Private _acc_calib_uom As String
        Private _acc_calib_distance As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property camp_sport_test_id As Int64
            Get
                Return _camp_sport_test_id
            End Get
            Set(ByVal value As Int64)
                If Me._camp_sport_test_id <> value Then
                    Me._camp_sport_test_id = value
                End If
            End Set
        End Property

        Public Property sport_id As Int64
            Get
                Return _sport_id
            End Get
            Set(ByVal value As Int64)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property

        Public Property cond_test_id As Int64
            Get
                Return _cond_test_id
            End Get
            Set(ByVal value As Int64)
                If Me._cond_test_id <> value Then
                    Me._cond_test_id = value
                End If
            End Set
        End Property

        Public Property Code As String
            Get
                Return _Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property Test_Description As String
            Get
                Return _Test_Description
            End Get
            Set(ByVal value As String)
                If Me._Test_Description <> value Then
                    Me._Test_Description = value
                End If
            End Set
        End Property

        Public Property trackable_source As String
            Get
                Return _trackable_source
            End Get
            Set(ByVal value As String)
                If Me._trackable_source <> value Then
                    Me._trackable_source = value
                End If
            End Set
        End Property
        Public Property unit_of_measurement As String
            Get
                Return _unit_of_measurement
            End Get
            Set(ByVal value As String)
                If Me._unit_of_measurement <> value Then
                    Me._unit_of_measurement = value
                End If
            End Set
        End Property

        Public Property result_format_uom As String
            Get
                Return _result_format_uom
            End Get
            Set(ByVal value As String)
                If Me._result_format_uom <> value Then
                    Me._result_format_uom = value
                End If
            End Set
        End Property

        Public Property metric_uom As String
            Get
                Return _metric_uom
            End Get
            Set(ByVal value As String)
                If Me._metric_uom <> value Then
                    Me._metric_uom = value
                End If
            End Set
        End Property

        Public Property metric_result_format_uom As String
            Get
                Return _metric_result_format_uom
            End Get
            Set(ByVal value As String)
                If Me._metric_result_format_uom <> value Then
                    Me._metric_result_format_uom = value
                End If
            End Set
        End Property

        Public Property acc_calib_uom As String
            Get
                Return _acc_calib_uom
            End Get
            Set(ByVal value As String)
                If Me._acc_calib_uom <> value Then
                    Me._acc_calib_uom = value
                End If
            End Set
        End Property

        Public Property acc_calib_distance As String
            Get
                Return _acc_calib_distance
            End Get
            Set(ByVal value As String)
                If Me._acc_calib_distance <> value Then
                    Me._acc_calib_distance = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTestForSport(ByVal SportID As String, ByVal sort_order As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of TestForSport)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTestforSport As New OracleDataAdapter
        Dim dsTestforSport As New DataSet
        Dim TestList As New System.Collections.Generic.List(Of TestForSport)
        Dim l_Test As New TestForSport

        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Test = New TestForSport
            l_Test.ErrMsg = "Session Expired"
            TestList.Add(l_Test)
            Return TestList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " sort_order, trackable_Source, Test_Description ", sortExpression)

        Try
            con.Open()

            Dim query As String = " SELECT * FROM ( " &
                                            " SELECT " &
                                                         " q.*  " &
                                                         " , MAX(ROWNUM)   OVER ( PARTITION BY 1 )                                  RowCount " &
                                                         " , ROW_NUMBER() OVER ( " & sortExpression & " )   rnum " &
                                             " FROM  " &
                                                                "  (  SELECT " &
                                                                                    " cst.camp_sport_test_id " &
                                                                                    " , cst.sport_id " &
                                                                                    " , ct.cond_test_id " &
                                                                                    " , ct.test_code                                    Code " &
                                                                                    " , ct.description                                  Test_Description " &
                                                                                    " , ct.trackable_source                             " &
                                                                                    " , ct.unit_of_measurement                           unit_of_measurement " &
                                                                                    " , ct.result_format_uom                             result_format_uom " &
                                                                                    " , ct.metric_uom                                    metric_uom " &
                                                                                    " , ct.metric_result_format_uom                      metric_result_format_uom " &
                                                                                    " , ct.acc_calib_uom                                 acc_calib_uom " &
                                                                                    " , ct.acc_calib_distance                            acc_calib_distance " &
                                                                                    " , NVL2(cst.camp_sport_test_id, 1, 2)              sort_order " &
                                                                     " FROM " &
                                                                                    " conditioning_tests			ct " &
                                                                                    " LEFT JOIN camp_sport_tests	cst	ON	( cst.cond_test_id = ct.cond_test_id AND cst.sport_id = " & SportID & ") " &
                                                                    " WHERE " &
                                                                                    " ct.parent_cond_test_id IS NULL " &
                                                        " ) q " &
                                    " )"

            cmd = New OracleCommand(query, con)
            daTestforSport.SelectCommand = cmd
            daTestforSport.Fill(dsTestforSport)

            For Each drSportTest As DataRow In dsTestforSport.Tables(0).Rows
                l_Test = New TestForSport
                l_Test.camp_sport_test_id = drSportTest("camp_sport_test_id").ToString
                l_Test.sport_id = drSportTest("sport_id").ToString
                l_Test.cond_test_id = drSportTest("cond_test_id").ToString
                l_Test.Code = drSportTest("Code").ToString
                l_Test.Test_Description = drSportTest("Test_Description").ToString
                l_Test.trackable_source = drSportTest("trackable_source").ToString
                l_Test.unit_of_measurement = drSportTest("unit_of_measurement").ToString
                l_Test.result_format_uom = drSportTest("result_format_uom").ToString
                l_Test.metric_uom = drSportTest("metric_uom").ToString
                l_Test.metric_result_format_uom = drSportTest("metric_result_format_uom").ToString
                l_Test.acc_calib_uom = drSportTest("acc_calib_uom").ToString
                l_Test.acc_calib_distance = drSportTest("acc_calib_distance").ToString
                l_Test.sort_order = drSportTest("sort_order").ToString
                l_Test.RowCount = drSportTest("RowCount").ToString
                l_Test.ErrMsg = "SUCCESS"
                TestList.Add(l_Test)
            Next
        Catch ex As Exception
            l_Test = New TestForSport
            l_Test.ErrMsg = ex.Message.Replace("""", "'")
            TestList.Add(l_Test)
        Finally
            dsTestforSport.Clear()
            daTestforSport.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TestList
    End Function

    Public Class TestForSport
        Private _camp_sport_test_id As String
        Private _sport_id As String
        Private _cond_test_id As String
        Private _Code As String
        Private _Test_Description As String
        Private _trackable_source As String
        Private _unit_of_measurement As String
        Private _result_format_uom As String
        Private _metric_uom As String
        Private _metric_result_format_uom As String
        Private _acc_calib_uom As String
        Private _acc_calib_distance As String
        Private _sort_order As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property camp_sport_test_id As String
            Get
                Return _camp_sport_test_id
            End Get
            Set(ByVal value As String)
                If Me._camp_sport_test_id <> value Then
                    Me._camp_sport_test_id = value
                End If
            End Set
        End Property

        Public Property sport_id As String
            Get
                Return _sport_id
            End Get
            Set(ByVal value As String)
                If Me._sport_id <> value Then
                    Me._sport_id = value
                End If
            End Set
        End Property

        Public Property cond_test_id As String
            Get
                Return _cond_test_id
            End Get
            Set(ByVal value As String)
                If Me._cond_test_id <> value Then
                    Me._cond_test_id = value
                End If
            End Set
        End Property

        Public Property Code As String
            Get
                Return _Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property Test_Description As String
            Get
                Return _Test_Description
            End Get
            Set(ByVal value As String)
                If Me._Test_Description <> value Then
                    Me._Test_Description = value
                End If
            End Set
        End Property

        Public Property sort_order As String
            Get
                Return _sort_order
            End Get
            Set(ByVal value As String)
                If Me._sort_order <> value Then
                    Me._sort_order = value
                End If
            End Set
        End Property

        Public Property trackable_source As String
            Get
                Return _trackable_source
            End Get
            Set(ByVal value As String)
                If Me._trackable_source <> value Then
                    Me._trackable_source = value
                End If
            End Set
        End Property
        Public Property unit_of_measurement As String
            Get
                Return _unit_of_measurement
            End Get
            Set(ByVal value As String)
                If Me._unit_of_measurement <> value Then
                    Me._unit_of_measurement = value
                End If
            End Set
        End Property

        Public Property result_format_uom As String
            Get
                Return _result_format_uom
            End Get
            Set(ByVal value As String)
                If Me._result_format_uom <> value Then
                    Me._result_format_uom = value
                End If
            End Set
        End Property

        Public Property metric_uom As String
            Get
                Return _metric_uom
            End Get
            Set(ByVal value As String)
                If Me._metric_uom <> value Then
                    Me._metric_uom = value
                End If
            End Set
        End Property

        Public Property metric_result_format_uom As String
            Get
                Return _metric_result_format_uom
            End Get
            Set(ByVal value As String)
                If Me._metric_result_format_uom <> value Then
                    Me._metric_result_format_uom = value
                End If
            End Set
        End Property

        Public Property acc_calib_uom As String
            Get
                Return _acc_calib_uom
            End Get
            Set(ByVal value As String)
                If Me._acc_calib_uom <> value Then
                    Me._acc_calib_uom = value
                End If
            End Set
        End Property

        Public Property acc_calib_distance As String
            Get
                Return _acc_calib_distance
            End Get
            Set(ByVal value As String)
                If Me._acc_calib_distance <> value Then
                    Me._acc_calib_distance = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetSportList(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " &
                                                " sport_id " &
                                                " ,description  Sport_Desc" &
                                " FROM " &
                                                " student_sports  " &
                                " ORDER BY " &
                                                " description "

        Dim cmd As New OracleCommand(query, con)
        Dim daSportList As New OracleDataAdapter(cmd)
        Dim dtSportList As New DataTable
        Try
            con.Open()
            daSportList.Fill(dtSportList)
            For Each dtRow As DataRow In dtSportList.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("Sport_Desc").ToString()
                itemData.Value = dtRow("sport_id").ToString()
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
            dtSportList.Dispose()
            daSportList.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ModifyTests(ByVal TestXmlString As String, ByVal SportID As String) As String
        Dim ErrMsg As OracleParameter
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Dim Result As String = ""

        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            Dim query As String = " DECLARE " &
                                  "     l_err_point       NUMBER := 0 ;  " &
                                  "     l_cnt             NUMBER ; " &
                                  " BEGIN " &
                                  "     l_err_point := 1 ;  " &
                                  "     SELECT COUNT(*) INTO l_cnt FROM camp_sport_tests WHERE sport_id = :P_SPORT_ID ; " &
                                  "     l_err_point := 2 ;  " &
                                  "     IF l_cnt > 0 THEN  " &
                                  "         DELETE FROM camp_sport_tests WHERE sport_id = :P_SPORT_ID ; " &
                                  "     END IF ; " &
                                  "     l_err_point := 3 ;  " &
                                  "     INSERT  INTO " &
                                  "         camp_sport_tests ( " &
                                  "	            cond_test_id " &
                                  "		        , sport_id " &
                                  "         ) " &
                                  "     SELECT " &
                                  "         TRIM(EXTRACTVALUE(VALUE(X), '/cond_test_id'))  cond_test_id " &
                                  "         , :P_SPORT_ID " &
                                  "     FROM " &
                                  "         TABLE(XMLSEQUENCE(XMLTYPE(:P_COND_TEST_XML).EXTRACT('/CondTest/cond_test_id'))) X  ; " &
                                  " :P_MESSAGE := 'SUCCESS'; " &
                                  " EXCEPTION " &
                                  "     WHEN OTHERS THEN " &
                                  "     :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SAVING - MNG_CAMP_SPORT_TESTS' || SQLERRM ;  " &
                                  "     ROLLBACK ; " &
                                  " END ;  "
            Cmd = New OracleCommand(query, Con)
            Cmd.CommandType = Data.CommandType.Text
            Cmd.Parameters.Add("P_COND_TEST_XML", OracleType.Clob).Value = IIf(TestXmlString <> "", TestXmlString, DBNull.Value)
            Cmd.Parameters.Add("P_SPORT_ID", OracleType.Number, 10).Value = SportID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                Result = "SUCCESS"
            Else
                Result = "ERROR" + "|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")

        Finally
            Con.Close()
            Cmd.Dispose()
        End Try
        Return Result
    End Function

    Protected Sub RowDropped(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDragDropEventArgs)

        Dim rgTest As RadGrid = TryCast(sender, RadGrid)
        Dim ErrMsg As OracleParameter
        Dim l_sqlConnstr As New ConnString
        Dim Cmd As New OracleCommand
        Dim Con As New OracleConnection
        Try
            Con.ConnectionString = l_sqlConnstr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Con.Open()
            Dim query As String = " DECLARE " &
                                        " l_dest_display_seq	NUMBER(5) := 0 ; " &
                                        " l_revised_display_seq	NUMBER(5) := 0 ; " &
                                        " l_disp_seq			NUMBER(5) := 0 ; " &
                                        " l_inc_disp_seq		NUMBER(5) := 0 ; " &
                                 " BEGIN " &
                                        " IF :P_SOURCE_ID = :P_DEST_ID THEN " &
                                        "   RETURN ;" &
                                        " END IF ; " &
                                        " SELECT display_seq INTO l_dest_display_seq FROM conditioning_tests WHERE cond_test_id = :P_DEST_ID ;" &
                                        " l_revised_display_seq := l_dest_display_seq + 2 ; " &
                                        " IF l_revised_display_seq > 999 THEN" &
                                        "   l_revised_display_seq := 999 ;" &
                                        " END IF ;" &
                                        " UPDATE conditioning_tests  SET display_seq = l_revised_display_seq WHERE cond_test_id = :P_SOURCE_ID ;" &
                                        " FOR rec IN (" &
                                        "           SELECT " &
                                        "                       ct.cond_test_id " &
                                        "           FROM" &
                                        "                       conditioning_tests ct" &
                                        "           WHERE " &
                                        "                       ct.display_seq > l_dest_display_seq" &
                                        "                       AND ct.cond_test_id <> :P_SOURCE_ID" &
                                        "           ORDER BY " &
                                        "                       ct.display_seq" &
                                        " )  LOOP " &
                                        "   l_revised_display_seq := l_revised_display_seq + 2 ;" &
                                        "   IF l_revised_display_seq > 999 THEN " &
                                        "       l_revised_display_seq := 999 ;" &
                                        "   END IF ;" &
                                        "   UPDATE conditioning_tests  SET display_seq = l_revised_display_seq WHERE cond_test_id = rec.cond_test_id ;" &
                                        " END LOOP ;" &
                                        "   :P_MESSAGE := 'SUCCESS'; " &
                                        " EXCEPTION " &
                                        "   WHEN OTHERS THEN " &
                                        "       :P_MESSAGE := ' UNKNOWN ERROR - PLEASE CONTACT ADMINISTRATOR' || SQLERRM ;  " &
                                        "       ROLLBACK ; " &
                                        " END ;  "

            Cmd = New OracleCommand(query, Con)
            Cmd.CommandType = Data.CommandType.Text
            Cmd.Parameters.Add("P_SOURCE_ID", OracleType.Number, 10).Value = e.DraggedItems(0).GetDataKeyValue("cond_test_id").ToString
            Cmd.Parameters.Add("P_DEST_ID", OracleType.Number, 10).Value = e.DestDataItem.GetDataKeyValue("cond_test_id").ToString
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.InputOutput
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                rgTest.Rebind()
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            Con.Close()
            Cmd.Dispose()
        End Try
    End Sub

    Protected Sub rgTest_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTest.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgTest.AllowFilteringByColumn = True
            ClearFilterExpression(rgTest)
            rgTest.Rebind()
            TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestClearFilter"), LinkButton).Visible = True
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTest.AllowFilteringByColumn = False
            rgTest.Rebind()
            TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTest)
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Testcol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Testcol Is GridBoundColumn Then
                Dim Testclm As GridBoundColumn = TryCast(Testcol, GridBoundColumn)
                Testclm.CurrentFilterValue = String.Empty
            ElseIf TypeOf Testcol Is GridTemplateColumn Then
                Dim Testclm As GridTemplateColumn = TryCast(Testcol, GridTemplateColumn)
                Testclm.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgTest_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgTest.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgSport As ImageButton = TryCast(dataitem.FindControl("imgSportIcon"), ImageButton)
            If e.Item.ItemIndex >= 0 Then
                imgSport.OnClientClick = String.Format("return imgSportIcon_OnClientClick(this, {0});", e.Item.ItemIndex)
            End If

            If e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("parent_cond_test_id").ToString <> "" Then
                imgSport.Visible = False
            Else
                imgSport.Visible = True
            End If
        End If

    End Sub

    Protected Sub rgTest_PreRender(sender As Object, e As System.EventArgs) Handles rgTest.PreRender
        Dim SelTest As String = hfSelTestID.Value
        If SelTest = "" Then
            If rgTest.MasterTableView.Items.Count <> 0 Then
                If rgTest.SelectedIndexes.Count = 0 Then
                    rgTest.SelectedIndexes.Add(0)
                    rgTest.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgTest.MasterTableView.FindItemByKeyValue("cond_test_id", Convert.ToDecimal(SelTest)) IsNot Nothing Then
                rgTest.MasterTableView.FindItemByKeyValue("cond_test_id", Convert.ToDecimal(SelTest)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTest.AllowFilteringByColumn Then
                TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTest.AllowFilteringByColumn Then
                TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTest.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkTestClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetImperialUOM(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " &
                                                " uom_id " &
                                                ", uom_code " &
                                                " , uom_description " &
                              " FROM " &
                                             " unit_of_measurements " &
                              " WHERE " &
                                             " uom_type <> 'METRIC' " &
                                             " AND  result_uom_id IS NULL " &
                               "ORDER BY" &
                                            " uom_code "

        Dim cmd As New OracleCommand(query, con)
        Dim daImperialUOM As New OracleDataAdapter(cmd)
        Dim dtImperialUOM As New DataTable
        Try
            con.Open()
            daImperialUOM.Fill(dtImperialUOM)
            For Each dtRow As DataRow In dtImperialUOM.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("uom_code").ToString()
                itemData.Attributes("uom_description") = dtRow("uom_description").ToString()
                itemData.Value = dtRow("uom_id").ToString()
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
            dtImperialUOM.Dispose()
            daImperialUOM.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetResultImperialUOM(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim uom As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context.ContainsKey("uom_id") Then
            uom = context("uom_id").ToString
        End If
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim query As String = " SELECT " &
                                        " uom_id " &
                                        " ,uom_code " &
                                        " , uom_description " &
                              " FROM " &
                                        " unit_of_measurements " &
                              " WHERE " &
                                        " result_uom_id =:P_UOM_ID " &
                                        " OR " &
                                        " uom_id = :P_UOM_ID " &
                              " ORDER BY " &
                                        " uom_code "
        Dim cmd As New OracleCommand(query, con)

        If uom <> "" Then
            cmd.Parameters.Add("P_UOM_ID", OracleType.Number, 10).Value = uom
        Else
            cmd.Parameters.Add("P_UOM_ID", OracleType.Number, 10).Value = DBNull.Value
        End If

        Dim daResultImperialUOM As New OracleDataAdapter(cmd)
        Dim dtResultImperialUOM As New DataTable
        Try
            con.Open()
            daResultImperialUOM.Fill(dtResultImperialUOM)
            For Each dtRow As DataRow In dtResultImperialUOM.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("uom_code").ToString()
                itemData.Attributes("uom_description") = dtRow("uom_description").ToString()
                itemData.Value = dtRow("uom_id").ToString()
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
            dtResultImperialUOM.Dispose()
            daResultImperialUOM.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetMetricUOM(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        Dim query As String = " SELECT " &
                                        " uom_id " &
                                        " ,uom_code " &
                                        " , uom_description " &
                              " FROM " &
                                        " unit_of_measurements " &
                              " WHERE " &
                                         " uom_type <> 'IMPERIAL' " &
                              " AND " &
                                        " result_uom_id IS NULL " &
                              " ORDER BY " &
                                     " uom_code "

        Dim cmd As New OracleCommand(query, con)
        Dim daMetricUOM As New OracleDataAdapter(cmd)
        Dim dtMetricUOM As New DataTable
        Try
            con.Open()
            daMetricUOM.Fill(dtMetricUOM)
            For Each dtRow As DataRow In dtMetricUOM.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("uom_code").ToString()
                itemData.Attributes("uom_description") = dtRow("uom_description").ToString()
                itemData.Value = dtRow("uom_id").ToString()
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
            dtMetricUOM.Dispose()
            daMetricUOM.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetResultMetricUOM(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData()
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim comboData As New RadComboBoxData
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim MetricUOM As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context.ContainsKey("uom_id") Then
            MetricUOM = context("uom_id").ToString
        End If

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim query As String = " SELECT " &
                                        " uom_id " &
                                        " ,uom_code " &
                                        " , uom_description " &
                              " FROM " &
                                        " unit_of_measurements " &
                              " WHERE " &
                                        " result_uom_id =:P_UOM_ID " &
                                        " OR " &
                                        " uom_id = :P_UOM_ID " &
                              " ORDER BY " &
                                        " uom_code "


        Dim cmd As New OracleCommand(query, con)

        If MetricUOM <> "" Then
            cmd.Parameters.Add("P_UOM_ID", OracleType.Number, 10).Value = MetricUOM
        Else
            cmd.Parameters.Add("P_UOM_ID", OracleType.Number, 10).Value = DBNull.Value
        End If

        Dim daResultMetricUOM As New OracleDataAdapter(cmd)
        Dim dtResultMetricUOM As New DataTable
        Try
            con.Open()
            daResultMetricUOM.Fill(dtResultMetricUOM)
            For Each dtRow As DataRow In dtResultMetricUOM.Rows
                itemData = New RadComboBoxItemData
                itemData.Text = dtRow("uom_code").ToString()
                itemData.Attributes("uom_description") = dtRow("uom_description").ToString()
                itemData.Value = dtRow("uom_id").ToString()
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
            dtResultMetricUOM.Dispose()
            daResultMetricUOM.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function
End Class
