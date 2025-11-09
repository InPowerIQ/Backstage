'=============================================================================================
'' Purpose : To view Setup AR Grading 
''
''============================================================================================
'' Modification History :
''
''   Who                               When                What  
'' -------------------------------------------------------------------------------------------
''
'' Shabitha.S                          24-Apr-2017         Initial.
'' 
''========================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services


Partial Class PM_SetupARGrading
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    '' ========================== AR Category Goals Tab Begin ============================================''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetARCategoryGoals(ByVal pageIndex As String, ByVal pagesize As String, ByVal sortExp As String, ByVal filterExplist As String) As System.Collections.Generic.List(Of ARCategoryGoals)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daARCategoryGoals As New OracleDataAdapter
        Dim dsARCategoryGoals As New DataSet
        Dim ARCategoryGoalsList As New System.Collections.Generic.List(Of ARCategoryGoals)
        Dim l_ARCategoryGoals As New ARCategoryGoals
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = ""
        Dim sortExpression As String


        If HttpContext.Current.Session("username") Is Nothing Then
            l_ARCategoryGoals = New ARCategoryGoals
            l_ARCategoryGoals.ErrMsg = "Session Expired"
            ARCategoryGoalsList.Add(l_ARCategoryGoals)
            Return ARCategoryGoalsList
        End If

        If filterExplist <> "" Then
            filterExplist = Replace(filterExplist, "description", "UPPER(description)")
        End If

        If filterExplist <> "" Then
            filterExplist = Replace(filterExplist, "category_code", "UPPER(category_code)")
        End If

        fromRecNo = (pageIndex * pagesize) + 1
        toRecNo = fromRecNo + pagesize - 1

        sortExpression = " ORDER BY " & If(sortExp = String.Empty, " description ", sortExp)
        Try
            con.Open()
            query = " SELECT * FROM ( " & _
                              " SELECT " & _
                                            " q.* " & _
                                                " , Count(*) OVER() ReceiptsCnt" & _
                                                " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " & _
                              " FROM ( " & _
                                            " SELECT " & _
                                                " pac.pm_ar_cat_id " & _
                                                " ,pac.category_code " & _
                                                " ,pac.description " & _
                                                " ,pac.ar_rpt_daily_wrk_goal " & _
                                                " ,pac.ar_rpt_goal_age " & _
                                            " FROM " & _
                                                " pm_ar_categories pac " & _
                                        " ) q WHERE 1 = 1 " & filterExplist.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daARCategoryGoals.SelectCommand = cmd
            daARCategoryGoals.Fill(dsARCategoryGoals)

            For Each drARCategory As DataRow In dsARCategoryGoals.Tables(0).Rows
                l_ARCategoryGoals = New ARCategoryGoals
                l_ARCategoryGoals.pm_ar_cat_id = drARCategory("pm_ar_cat_id").ToString
                l_ARCategoryGoals.category_code = drARCategory("category_code").ToString
                l_ARCategoryGoals.description = drARCategory("description").ToString
                l_ARCategoryGoals.ar_rpt_daily_wrk_goal = drARCategory("ar_rpt_daily_wrk_goal").ToString
                l_ARCategoryGoals.ar_rpt_goal_age = drARCategory("ar_rpt_goal_age").ToString
                l_ARCategoryGoals.RowCount = drARCategory("ReceiptsCnt").ToString
                l_ARCategoryGoals.ErrMsg = "SUCCESS"
                ARCategoryGoalsList.Add(l_ARCategoryGoals)
            Next


        Catch ex As Exception
            l_ARCategoryGoals = New ARCategoryGoals
            l_ARCategoryGoals.ErrMsg = ex.Message.Replace("""", "'")
            ARCategoryGoalsList.Add(l_ARCategoryGoals)

        Finally
            dsARCategoryGoals.Clear()
            daARCategoryGoals.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ARCategoryGoalsList
    End Function
    Public Class ARCategoryGoals
        Private _ErrMsg As String
        Private _pm_ar_cat_id As String
        Private _category_code As String
        Private _description As String
        Private _ar_rpt_daily_wrk_goal As String
        Private _ar_rpt_goal_age As String
        Private _RowCount As String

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

        Public Property pm_ar_cat_id As String
            Get
                Return _pm_ar_cat_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ar_cat_id <> value Then
                    Me._pm_ar_cat_id = value
                End If
            End Set
        End Property

        Public Property category_code As String
            Get
                Return _category_code
            End Get
            Set(ByVal value As String)
                If Me._category_code <> value Then
                    Me._category_code = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property ar_rpt_daily_wrk_goal As String
            Get
                Return _ar_rpt_daily_wrk_goal
            End Get
            Set(ByVal value As String)
                If Me._ar_rpt_daily_wrk_goal <> value Then
                    Me._ar_rpt_daily_wrk_goal = value
                End If
            End Set
        End Property

        Public Property ar_rpt_goal_age As String
            Get
                Return _ar_rpt_goal_age
            End Get
            Set(ByVal value As String)
                If Me._ar_rpt_goal_age <> value Then
                    Me._ar_rpt_goal_age = value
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
    Public Shared Function ManageARCategories(ByVal ARCategoriesXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
        End If

        Try
            Dim query = " BEGIN " & _
                        " FOR ar_rec IN " & _
                                " ( " & _
                                        " SELECT " & _
                                                " TRIM(EXTRACTVALUE(VALUE(X), '/ar_cat_rec/pm_ar_cat_id')) 		            pm_ar_cat_id " & _
                                                " , TRIM(EXTRACTVALUE(VALUE(X), '/ar_cat_rec/ar_rpt_daily_wrk_goal')) 		ar_rpt_daily_wrk_goal " & _
                                                " , TRIM(EXTRACTVALUE(VALUE(X), '/ar_cat_rec/ar_rpt_goal_age')) 	        ar_rpt_goal_age " & _
                                        " FROM " & _
                                                " TABLE(XMLSEQUENCE(XMLTYPE(:P_AR_CAT_XML).EXTRACT('/ar_category/ar_cat_rec'))) X " & _
                                " ) " & _
                                " LOOP " & _
                                    " IF ar_rec.pm_ar_cat_id IS NOT NULL THEN " & _
                                        " UPDATE " & _
                                                " pm_ar_categories " & _
                                        " SET " & _
                                                " ar_rpt_daily_wrk_goal = ar_rec.ar_rpt_daily_wrk_goal " & _
                                                " , ar_rpt_goal_age = ar_rec.ar_rpt_goal_age " & _
                                        " WHERE " & _
                                                " pm_ar_cat_id = ar_rec.pm_ar_cat_id ; " & _
                                    " END IF; " & _
                                " END LOOP ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'ERROR IN SAVING PM_AR_CATEGORIES - ' || SQLERRM ; " & _
                        " ROLLBACK ; " & _
                        " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_AR_CAT_XML", OracleType.Clob).Value = IIf(ARCategoriesXML <> "", ARCategoriesXML, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        End Try
        Return result
    End Function

    '' ========================== AR Category Goals Tab End ============================================''
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetARResponseWeight(ByVal pageIndex As String, ByVal pagesize As String, ByVal sortExp As String, ByVal filterExplist As String) As System.Collections.Generic.List(Of ARResponseWeight)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daARRespnseWeight As New OracleDataAdapter
        Dim dsARResponseWeight As New DataSet
        Dim ARResponseWeightList As New System.Collections.Generic.List(Of ARResponseWeight)
        Dim l_ARResponseWeight As New ARResponseWeight
        Dim fromRecordNo, toRecordNo As String
        Dim query As String = ""
        Dim sortExpression As String

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ARResponseWeight = New ARResponseWeight
            l_ARResponseWeight.ErrMsgARRes = "Session Expired"
            ARResponseWeightList.Add(l_ARResponseWeight)
            Return ARResponseWeightList
        End If



        If filterExplist <> "" Then
            filterExplist = Replace(filterExplist, "ar_category", "UPPER(ar_category)")
        End If

        If filterExplist <> "" Then
            filterExplist = Replace(filterExplist, "response", "UPPER(response)")
        End If

        fromRecordNo = (pageIndex * pagesize) + 1
        toRecordNo = fromRecordNo + (pagesize - 1)

        sortExpression = " ORDER BY " & If(sortExp = String.Empty, "ar_category, response", sortExp)

        Try
            con.Open()
            query = " SELECT * FROM ( " & _
                                     " SELECT " & _
                                   " q.* " & _
                                   " , Count(*) OVER() ARResponseCnt" & _
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " & _
                                     " FROM ( " & _
                                              " SELECT " & _
                                                   " pac.pm_ar_cat_id " & _
                                                   " , ar.ar_resp_id " & _
                                                   " , pac.DESCRIPTION             ar_category " & _
                                                   " , ar.description              response " & _
                                                   " , ar.ar_rpt_resp_weight " & _
                                                   " , ar.ar_rpt_neg_resp " & _
                                              " FROM " & _
                                                   " ar_responses ar " & _
                                                   " JOIN pm_ar_categories pac ON ( pac.pm_ar_cat_id = ar.pm_ar_cat_id ) " & _
                                                " ) q WHERE 1=1 " & filterExplist.ToUpper & _
                                        " ) WHERE rnum BETWEEN " & fromRecordNo & " AND " & toRecordNo
            cmd = New OracleCommand(query, con)
            daARRespnseWeight.SelectCommand = cmd
            daARRespnseWeight.Fill(dsARResponseWeight)

            For Each drARResponseWeight As DataRow In dsARResponseWeight.Tables(0).Rows
                l_ARResponseWeight = New ARResponseWeight
                l_ARResponseWeight.pm_ar_cat_id = drARResponseWeight("pm_ar_cat_id").ToString
                l_ARResponseWeight.ar_resp_id = drARResponseWeight("ar_resp_id").ToString
                l_ARResponseWeight.ar_category = drARResponseWeight("ar_category").ToString
                l_ARResponseWeight.response = drARResponseWeight("response").ToString
                l_ARResponseWeight.ar_rpt_resp_weight = drARResponseWeight("ar_rpt_resp_weight").ToString
                l_ARResponseWeight.ar_rpt_neg_resp = drARResponseWeight("ar_rpt_neg_resp").ToString
                l_ARResponseWeight.RowCountARRes = drARResponseWeight("ARResponseCnt").ToString
                l_ARResponseWeight.ErrMsgARRes = "SUCCESS"
                ARResponseWeightList.Add(l_ARResponseWeight)
            Next

        Catch ex As Exception
            l_ARResponseWeight = New ARResponseWeight
            l_ARResponseWeight.ErrMsgARRes = ex.Message.Replace("""", "'")
            ARResponseWeightList.Add(l_ARResponseWeight)
        Finally
            dsARResponseWeight.Clear()
            daARRespnseWeight.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ARResponseWeightList
    End Function

    Public Class ARResponseWeight
        Private _pm_ar_cat_id As String
        Private _ar_resp_id As String
        Private _ar_category As String
        Private _response As String
        Private _ar_rpt_resp_weight As String
        Private _ar_rpt_neg_resp As String
        Private _RowCountARRes As String
        Private _ErrMsgARRes As String
        Public Property pm_ar_cat_id As String
            Get
                Return _pm_ar_cat_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ar_cat_id <> value Then
                    Me._pm_ar_cat_id = value
                End If
            End Set
        End Property
        Public Property ar_resp_id As String
            Get
                Return _ar_resp_id
            End Get
            Set(ByVal value As String)
                If Me._ar_resp_id <> value Then
                    Me._ar_resp_id = value
                End If
            End Set
        End Property
        Public Property ar_category As String
            Get
                Return _ar_category
            End Get
            Set(ByVal value As String)
                If Me._ar_category <> value Then
                    Me._ar_category = value
                End If
            End Set
        End Property
        Public Property response As String
            Get
                Return _response
            End Get
            Set(ByVal value As String)
                If Me._response <> value Then
                    Me._response = value
                End If
            End Set
        End Property
        Public Property ar_rpt_resp_weight As String
            Get
                Return _ar_rpt_resp_weight
            End Get
            Set(ByVal value As String)
                If Me._ar_rpt_resp_weight <> value Then
                    Me._ar_rpt_resp_weight = value
                End If
            End Set
        End Property
        Public Property ar_rpt_neg_resp As String
            Get
                Return _ar_rpt_neg_resp
            End Get
            Set(ByVal value As String)
                If Me._ar_rpt_neg_resp <> value Then
                    Me._ar_rpt_neg_resp = value
                End If
            End Set
        End Property
       
        Public Property ErrMsgARRes As String
            Get
                Return _ErrMsgARRes
            End Get
            Set(ByVal value As String)
                If Me._ErrMsgARRes <> value Then
                    Me._ErrMsgARRes = value
                End If
            End Set
        End Property
        Public Property RowCountARRes As String
            Get
                Return _RowCountARRes
            End Get
            Set(ByVal value As String)
                If Me._RowCountARRes <> value Then
                    Me._RowCountARRes = value
                End If
            End Set
        End Property


    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageARResponseWeightXML(ByVal ARResponseWeightXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
        End If


        Try
            Dim query = " BEGIN " & _
                     " FOR rec IN " & _
                          " ( " & _
                               " SELECT " & _
                                    " TRIM(EXTRACTVALUE(VALUE(X),'/resp_wgt/ar_resp_id')) 	ar_resp_id " & _
                                    " ,TRIM(EXTRACTVALUE(VALUE(X),'/resp_wgt/ar_rpt_resp_weight'))   ar_rpt_resp_weight " & _
                                    " ,TRIM(EXTRACTVALUE(VALUE(X),'/resp_wgt/ar_rpt_neg_resp'))   ar_rpt_neg_resp " & _
                               " FROM " & _
                                    " TABLE(XMLSequence(XMLTYPE(:P_AR_RESP_WGT_XML).EXTRACT('/ar_grade/resp_wgt'))) X " & _
                          " ) " & _
                  " LOOP " & _
                             " IF rec.ar_resp_id IS NOT NULL THEN " & _
                               " UPDATE " & _
                                    " ar_responses " & _
                               " SET " & _
                                    " ar_rpt_resp_weight = rec.ar_rpt_resp_weight " & _
                                    " , ar_rpt_neg_resp     = rec.ar_rpt_neg_resp " & _
                               " WHERE " & _
                                    " ar_resp_id = rec.ar_resp_id ; " & _
                               " END IF ; " & _
                  " END LOOP ; " & _
                               " :P_MESSAGE := 'SUCCESS' ; " & _
                 " EXCEPTION " & _
                      " WHEN OTHERS THEN " & _
                       " :P_MESSAGE := 'Error in updating AR Response weight - ' || SQLERRM ; " & _
                 " ROLLBACK ; " & _
                 " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_AR_RESP_WGT_XML", OracleType.Clob).Value = IIf(ARResponseWeightXML <> "", ARResponseWeightXML, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function
    '' ========================== AR Responce Weight Tab End ============================================''
    '' ========================== Allocation Code Weight Tab Starts ================================================''
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAllocationCodeWeight(ByVal pageIndex As Int32, ByVal pagesize As Int32, ByVal sortExp As String, ByVal filterExplist As String) As System.Collections.Generic.List(Of AllocationCodeWeight)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAllocationCodeWeight As New OracleDataAdapter
        Dim dsAllocationCodeWeight As New DataSet
        Dim AllocationCodeWeightList As New System.Collections.Generic.List(Of AllocationCodeWeight)
        Dim l_AllocationCodeWeight As New AllocationCodeWeight
        Dim fromRecordNo, toRecordNo As String
        Dim query As String = ""
        Dim sortExpression As String

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AllocationCodeWeight = New AllocationCodeWeight
            l_AllocationCodeWeight.ErrMsgAlloc = "Session Expired"
            AllocationCodeWeightList.Add(l_AllocationCodeWeight)
            Return AllocationCodeWeightList
        End If



        If filterExplist <> "" Then
            filterExplist = Replace(filterExplist, "Claim_Alloc_Desc", "UPPER(Claim_Alloc_Desc)")
        End If

        If filterExplist <> "" Then
            filterExplist = Replace(filterExplist, "allocation_code", "UPPER(allocation_code)")
        End If

        fromRecordNo = (pageIndex * pagesize) + 1
        toRecordNo = fromRecordNo + (pagesize - 1)

        sortExpression = " ORDER BY " & If(sortExp = String.Empty, "clm_alloc_id", sortExp)

        Try
            con.Open()
            query = " SELECT * FROM ( " & _
                                     " SELECT " & _
                                                    " q.* " & _
                                                            " , Count(*) OVER() AllocCodesCnt" & _
                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " & _
                                     " FROM ( " & _
                                                " SELECT " & _
                                                            " cac.clm_alloc_id " & _
                                                            " , cac.allocation_code " & _
                                                            " , cac.ar_rpt_alloc_weight " & _
                                                            " , cac.description  Claim_Alloc_Desc " & _
                                                " FROM " & _
                                                            " claim_allocation_codes  cac " & _
                                                " WHERE " & _
                                                        " allocation_type <> 'ALLOWED' AND allocation_code NOT IN ('45','SELF_PAY','UNCOL','NO_BILL','INS_EXCL','CPT_EXCL','NO_TRMT','DUP_SVC') " & _
                                                " ) q WHERE 1=1 " & filterExplist.ToUpper & _
                                      " ) WHERE rnum BETWEEN " & fromRecordNo & " AND " & toRecordNo
            cmd = New OracleCommand(query, con)
            daAllocationCodeWeight.SelectCommand = cmd
            daAllocationCodeWeight.Fill(dsAllocationCodeWeight)

            For Each drAllocationCodeWeight As DataRow In dsAllocationCodeWeight.Tables(0).Rows
                l_AllocationCodeWeight = New AllocationCodeWeight
                l_AllocationCodeWeight.Claim_Alloc_Desc = drAllocationCodeWeight("Claim_Alloc_Desc").ToString
                l_AllocationCodeWeight.clm_alloc_id = drAllocationCodeWeight("clm_alloc_id").ToString
                l_AllocationCodeWeight.allocation_code = drAllocationCodeWeight("allocation_code").ToString
                l_AllocationCodeWeight.ar_rpt_alloc_weight = drAllocationCodeWeight("ar_rpt_alloc_weight").ToString
                l_AllocationCodeWeight.RowCountAlloc = drAllocationCodeWeight("AllocCodesCnt").ToString
                l_AllocationCodeWeight.ErrMsgAlloc = "SUCCESS"
                AllocationCodeWeightList.Add(l_AllocationCodeWeight)
            Next

        Catch ex As Exception
            l_AllocationCodeWeight = New AllocationCodeWeight
            l_AllocationCodeWeight.ErrMsgAlloc = ex.Message.Replace("""", "'")
            AllocationCodeWeightList.Add(l_AllocationCodeWeight)
        Finally
            dsAllocationCodeWeight.Clear()
            daAllocationCodeWeight.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AllocationCodeWeightList
    End Function

    Public Class AllocationCodeWeight
        Private _clm_alloc_id As String
        Private _allocation_code As String
        Private _ar_rpt_alloc_weight As String
        Private _Claim_Alloc_Desc As String
        Private _RowCountAlloc As String
        Private _ErrMsgAlloc As String
        Public Property clm_alloc_id As String
            Get
                Return _clm_alloc_id
            End Get
            Set(ByVal value As String)
                If Me._clm_alloc_id <> value Then
                    Me._clm_alloc_id = value
                End If
            End Set
        End Property
        Public Property allocation_code As String
            Get
                Return _allocation_code
            End Get
            Set(ByVal value As String)
                If Me._allocation_code <> value Then
                    Me._allocation_code = value
                End If
            End Set
        End Property

        Public Property ar_rpt_alloc_weight As String
            Get
                Return _ar_rpt_alloc_weight
            End Get
            Set(ByVal value As String)
                If Me._ar_rpt_alloc_weight <> value Then
                    Me._ar_rpt_alloc_weight = value
                End If
            End Set
        End Property
        Public Property Claim_Alloc_Desc As String
            Get
                Return _Claim_Alloc_Desc
            End Get
            Set(ByVal value As String)
                If Me._Claim_Alloc_Desc <> value Then
                    Me._Claim_Alloc_Desc = value
                End If
            End Set
        End Property
        Public Property RowCountAlloc As String
            Get
                Return _RowCountAlloc
            End Get
            Set(ByVal value As String)
                If Me._RowCountAlloc <> value Then
                    Me._RowCountAlloc = value
                End If
            End Set
        End Property
        Public Property ErrMsgAlloc As String
            Get
                Return _ErrMsgAlloc
            End Get
            Set(ByVal value As String)
                If Me._ErrMsgAlloc <> value Then
                    Me._ErrMsgAlloc = value
                End If
            End Set
        End Property
    End Class
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageAllocationCodeWeight(ByVal AllocationCodeWeightXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
        End If


        Try
            Dim query = " BEGIN " & _
                                " FOR alloc IN " & _
                                    " ( " & _
                                                " SELECT " & _
                                                        " TRIM(EXTRACTVALUE(VALUE(X),'/alloc_wgt/clm_alloc_id')) 	clm_alloc_id " & _
                                                        " ,TRIM(EXTRACTVALUE(VALUE(X),'/alloc_wgt/ar_rpt_alloc_weight')) ar_rpt_alloc_weight " & _
                                                " FROM " & _
                                                        " TABLE(XMLSEQUENCE(XMLTYPE(:P_ALLOC_CODE_XML).EXTRACT('/alloc_code/alloc_wgt'))) X " & _
                                        " ) " & _
                                " LOOP " & _
                                        " IF alloc.clm_alloc_id IS NOT NULL THEN " & _
                                                " UPDATE  " & _
                                                        " claim_allocation_codes " & _
                                                " SET  " & _
                                                        " ar_rpt_alloc_weight = alloc.ar_rpt_alloc_weight " & _
                                                " WHERE " & _
                                                        " clm_alloc_id = alloc.clm_alloc_id ; " & _
                                        " END IF; " & _
                                " END LOOP ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                        " :P_MESSAGE := 'ERROR IN SAVING PM_AR_CATEGORIES - ' || SQLERRM ; " & _
                        " ROLLBACK ; " & _
                        " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ALLOC_CODE_XML", OracleType.Clob).Value = IIf(AllocationCodeWeightXML <> "", AllocationCodeWeightXML, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    '' ========================== Allocation Code Weight Tab Ends ================================================''
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
