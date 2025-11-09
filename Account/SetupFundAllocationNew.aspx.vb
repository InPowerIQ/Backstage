'===============================================================================================================================
'' Purpose : To Setup Fund Allocation.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              12-Oct-2015          Initial
'' 
''  Santhi               03-Nov-2015          Added Page_Unload event
''
''  Karthik              23-Nov-2015          Restricted backspace, enterkey. Restricted add/edit templates without selecting plans.
''
''  Karthik              20-Jun-2016          Fixed access issue in Treaties grid (Enabled add option for non 'ECS_SUPER_USER' role).
''
''  Karthik              29-Jun-2016          Revist.
''
''  Karthik              27-Mar-2017          Fixed issue with percentage format mask in rgFeeAllocation.
''  
''  Priyanka C.S.        07-Aug-2017          Added  edsFeeAllocation_Updating for rgFeeAllocation
''
''  RajaGanapathy,       14-Aug-2017          Client Side Conversion.
''  Priyanka C.S. 
''
'' RajaGanapathy,        21-Dec-2018          Fixed saving issue, Restrict f4,f6 for ViewFundAllocationNew.
''  Priyanka C.S. 
''
'' Divya S.R            11-Jul-2019           Added new function GetFeeTransCount - To get FeeTypCode count.
''
'' RajaGanapathy P      15-Jul-2019           Changed query in GetFeeTransCount - To get FeeTypCode count.
''
'' Naveen K             18-Jul-2019           Checked Datalength for rgFeeAllocation in rbCopyFrom_OnClientClicking event.
''
'' Anisha A             09-Dec-2019           Restricted the null values in rcbParties, rcbGlAcc.
''
'' K. Jusmitha         01-Apr-2020            Cloud Migration - Changed Varchar as char with size 2000
'=====================================================================================================================================
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class Account_SetupFundAllocationNew
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            CheckSuperUser()
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("../wsBackStage.asmx"))
        If Request("Context") = "View" Then
            hfReqContext.Value = Request("Context")
            TryCast(tblFundAllocation.FindControl("trCopyFrom"), HtmlTableRow).Style.Add("display", "none")
            rgTreaties.MasterTableView.Columns.FindByUniqueName("DeleteTreaty").Visible = False
            rgFeeAllocation.MasterTableView.Columns.FindByUniqueName("DelCmdClmn").Visible = False
            rgFeeAllocation.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub
    Protected Sub CheckSuperUser()
        Dim l_OracleConnStr As New ConnString
        Dim query As String = ""
        Dim cmd As New OracleCommand
        Dim count As Int32
        Dim con As New OracleConnection

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        Try
            query = " SELECT " &
                        " count(*) " &
                    " FROM " &
                        " user_role_privs urp " &
                    " WHERE " &
                        " urp.username='" & Session("username") & "'" &
                        " AND urp.granted_role = 'ECS_SUPER_USER' "

            con.Open()
            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar
            If count > 0 Then
                hfSuperUserFlag.Value = "Y"
            Else
                hfSuperUserFlag.Value = "N"
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub

    ''=============================== Plans ==================================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRecordPlans(ByVal hfGrpID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PlanEditCoding)

        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim PlanEditCoding As New System.Collections.Generic.List(Of PlanEditCoding)
        Dim l_PlanCode As New PlanEditCoding
        Dim fromRecNo, toRecNo As Integer
        Dim sortexpression As String = ""
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        If HttpContext.Current.Session("username") Is Nothing Then
            l_PlanCode.ErrMsg = "Session Expired"
            PlanEditCoding.Add(l_PlanCode)
            Return PlanEditCoding
        End If


        For Each expression As GridFilterExpression In filterExpList

            If expression.FieldName = "EFF_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "TERM_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next


        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        sortexpression = " ORDER BY " & If(sortExp = String.Empty, "q.EFF_DATE DESC,q.TERM_DATE DESC,q.pln_num", sortExp)


        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                            " q.* " &
                                                          " , Count(*) OVER() PlansCnt" &
                                                          " , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " &
                                                          " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " &
                                    " FROM ( " &
                                                " SELECT " &
                                                           "   p.pln_num              PLN_NUM" &
                                                           "  ,p.pln_id               PLN_ID" &
                                                           "  ,p.description          DESCRIPTION" &
                                                           "  ,p.effective_date       EFF_DATE " &
                                                           "  ,p.termination_date     TERM_DATE " &
                                                           "  ,pft.pln_fnd_typ_code   PLN_FND_TYP_CODE " &
                                                           "  ,pt.pln_typ_code        PLN_TYP_CODE" &
                                                "  FROM " &
                                                            " plans p " &
                                                            " JOIN plan_funding_types pft ON(pft.pln_fnd_id=p.pln_fnd_id) " &
                                                            " JOIN plan_types pt ON(pt.pln_typ_id=p.pln_typ_id) " &
                                               " WHERE " &
                                                           "  p.grp_id=" & hfGrpID &
                                                            " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                            sortexpression &
                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_PlanCode = New PlanEditCoding
                l_PlanCode.PLN_NUM = dr("PLN_NUM").ToString
                l_PlanCode.DESCRIPTION = dr("DESCRIPTION").ToString
                l_PlanCode.EFF_DATE = Format(dr("EFF_DATE"), "MM-dd-yyyy").ToString
                l_PlanCode.TERM_DATE = Format(dr("TERM_DATE"), "MM-dd-yyyy").ToString
                l_PlanCode.PLN_FND_TYP_CODE = dr("PLN_FND_TYP_CODE").ToString
                l_PlanCode.PLN_TYP_CODE = dr("PLN_TYP_CODE").ToString
                l_PlanCode.PLN_ID = dr("PLN_ID").ToString
                l_PlanCode.RowCount = dr("PlansCnt").ToString
                l_PlanCode.ErrMsg = "SUCCESS"
                PlanEditCoding.Add(l_PlanCode)

            Next
        Catch ex As Exception
            l_PlanCode = New PlanEditCoding
            l_PlanCode.ErrMsg = ex.Message.ToString.Replace("""", "")
            PlanEditCoding.Add(l_PlanCode)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PlanEditCoding
    End Function
    Public Class PlanEditCoding
        Private _PLN_ID As String
        Private _PLN_NUM As String
        Private _DESCRIPTION As String
        Private _EFF_DATE As String
        Private _TERM_DATE As String
        Private _PLN_FND_TYP_CODE As String
        Private _PLN_TYP_CODE As String
        Private _ErrMsg As String
        Private _RowCount As Integer
        Public Property PLN_ID As String
            Get
                Return _PLN_ID
            End Get
            Set(ByVal value As String)
                If Me._PLN_ID <> value Then
                    Me._PLN_ID = value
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

        Public Property PLN_NUM As String
            Get
                Return _PLN_NUM
            End Get
            Set(ByVal value As String)
                If Me._PLN_NUM <> value Then
                    Me._PLN_NUM = value
                End If
            End Set
        End Property

        Public Property DESCRIPTION As String
            Get
                Return _DESCRIPTION
            End Get
            Set(ByVal value As String)
                If Me._DESCRIPTION <> value Then
                    Me._DESCRIPTION = value
                End If
            End Set
        End Property

        Public Property EFF_DATE As String
            Get
                Return _EFF_DATE
            End Get
            Set(ByVal value As String)
                If Me._EFF_DATE <> value Then
                    Me._EFF_DATE = value
                End If
            End Set
        End Property

        Public Property TERM_DATE As String
            Get
                Return _TERM_DATE
            End Get
            Set(ByVal value As String)
                If Me._TERM_DATE <> value Then
                    Me._TERM_DATE = value
                End If
            End Set
        End Property

        Public Property PLN_FND_TYP_CODE As String
            Get
                Return _PLN_FND_TYP_CODE
            End Get
            Set(ByVal value As String)
                If Me._PLN_FND_TYP_CODE <> value Then
                    Me._PLN_FND_TYP_CODE = value
                End If
            End Set
        End Property

        Public Property PLN_TYP_CODE As String
            Get
                Return _PLN_TYP_CODE
            End Get
            Set(ByVal value As String)
                If Me._PLN_TYP_CODE <> value Then
                    Me._PLN_TYP_CODE = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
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
    ''============================ Treaties ======================================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTreaties(ByVal plnid As String, ByVal sortExp As String) As System.Collections.Generic.IList(Of Treaties)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim Treaties As New System.Collections.Generic.List(Of Treaties)
        Dim l_Treaties As New Treaties
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim sortexpression As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Treaties = New Treaties
            l_Treaties.ErrMsg = "Session Expired"
            Treaties.Add(l_Treaties)
            Return Treaties
        End If

        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "description", sortExp)

        Try
            query = "SELECT" &
                            " try.description   " &
                            " ,try.try_id   try_id" &
                            " ,pfa.fnd_all_id  FND_ALL_ID" &
                    " FROM " &
                            " plan_fund_allocations pfa" &
                            " JOIN treaties         try on( try.try_id = pfa.try_id )" &
                    "WHERE " &
                            " pfa.pln_id =" & plnid &
                            " AND pfa.fnd_all_type= 'TRY ALL'" & sortexpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Treaties = New Treaties
                l_Treaties.DESCRIPTION = dr("DESCRIPTION").ToString
                l_Treaties.TRY_ID = dr("TRY_ID").ToString
                l_Treaties.FND_ALL_ID = dr("FND_ALL_ID").ToString
                l_Treaties.ErrMsg = "SUCCESS"
                Treaties.Add(l_Treaties)
            Next

        Catch ex As Exception
            l_Treaties = New Treaties
            l_Treaties.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Treaties.Add(l_Treaties)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return Treaties
    End Function

    Public Class Treaties
        Private _ErrMsg As String
        Private _DESCRIPTION As String
        Private _TRY_ID As String
        Private _FND_ALL_ID As String

        Public Property DESCRIPTION As String
            Get
                Return Me._DESCRIPTION
            End Get
            Set(ByVal value As String)
                If Me._DESCRIPTION <> value Then
                    Me._DESCRIPTION = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property TRY_ID As String
            Get
                Return Me._TRY_ID
            End Get
            Set(ByVal value As String)
                If Me._TRY_ID <> value Then
                    Me._TRY_ID = value
                End If
            End Set
        End Property
        Public Property FND_ALL_ID As String
            Get
                Return Me._FND_ALL_ID
            End Get
            Set(ByVal value As String)
                If Me._FND_ALL_ID <> value Then
                    Me._FND_ALL_ID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageTreatiesXML(ByVal TreatiesXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter

        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        Try

            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(TreatiesXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " &
                        " FOR rec IN ( " &
                            " SELECT " &
                                " EXTRACTVALUE(VALUE(X), '/FND_ALL_REC/TRY_ID') TRY_ID " &
                                " , EXTRACTVALUE(VALUE(X), '/FND_ALL_REC/FND_ALL_ID') FND_ALL_ID " &
                                " , EXTRACTVALUE(VALUE(X), '/FND_ALL_REC/PLN_ID') PLN_ID " &
                            " FROM " &
                                " TABLE(XMLSEQUENCE(XMLTYPE(:P_XML).EXTRACT('/FUND_ALLOC/FND_ALL_REC'))) X " &
                        " ) LOOP " &
                            " IF rec.fnd_all_id IS NULL THEN " &
                                " INSERT INTO plan_fund_allocations (" &
                                    " pln_id " &
                                    " , disburse_flag " &
                                    " , alloc_adj_flag " &
                                    " , fnd_all_type " &
                                    " , try_id " &
                                " ) " &
                                " VALUES ( " &
                                    " rec.pln_id " &
                                    " , 'Y' " &
                                    " , 'N' " &
                                    " , 'TRY ALL' " &
                                    " , rec.try_id " &
                                " ) ; " &
                            " ELSE " &
                                " DELETE FROM plan_fund_allocations WHERE FND_ALL_ID = rec.fnd_all_id ; " &
                            " END IF; " &
                        " END LOOP ;" &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                            " WHEN OTHERS THEN" &
                            " :P_MESSAGE := 'ERROR IN SAVING TREATIES - ' || SQLERRM ;" &
                            " ROLLBACK ; " &
                        " END; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    ''============================ Percentage ======================================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRecordPercentage(ByVal try_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Percentage)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim Percentage As New System.Collections.Generic.List(Of Percentage)
        Dim l_Percentage As New Percentage
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim sortexpression As String = ""
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        If HttpContext.Current.Session("username") Is Nothing Then
            l_Percentage = New Percentage
            l_Percentage.ErrMsg = "Session Expired"
            Percentage.Add(l_Percentage)
            Return Percentage
        End If


        sortexpression = " ORDER BY " & If(sortExp = String.Empty, "ttd.EFFECTIVE_DATE desc,p.pty_num", sortExp)

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT " &
                        "  p.pty_num     				                    PTY_NUM " &
                        " , TO_CHAR(ttd.percentage,'999D00') || '%'    		PERCENTAGE " &
                        " , ia.gl_account   				                GL_ACCOUNT  " &
                        " , ttd.effective_date                           	EFFECTIVE_DATE " &
                        " , ttd.termination_date                          	TERMINATION_DATE " &
                     " FROM " &
                        " treaty_tier_details  		ttd " &
                        " JOIN parties  		    p  	ON ( p.pty_id = ttd.pty_id)" &
                        " JOIN interface_accounts 	ia 	ON ( ia.int_acc_id = ttd.int_acc_id )" &
                        " JOIN treaty_tiers 		tt 	ON ( tt.try_tir_id = ttd.try_tir_id)" &
                     " WHERE " &
                        "  try_id = " & try_id & l_filterExpression.ToUpper & sortexpression


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Percentage = New Percentage
                l_Percentage.PTY_NUM = dr("PTY_NUM").ToString
                l_Percentage.PERCENTAGE = dr("PERCENTAGE").ToString
                l_Percentage.GL_ACCOUNT = dr("GL_ACCOUNT").ToString

                If dr("EFFECTIVE_DATE").ToString <> "" Then
                    l_Percentage.EFFECTIVE_DATE = Format(dr("EFFECTIVE_DATE"), "MM-dd-yyyy")
                Else
                    l_Percentage.EFFECTIVE_DATE = " "
                End If
                If dr("TERMINATION_DATE").ToString <> "" Then
                    l_Percentage.TERMINATION_DATE = Format(dr("TERMINATION_DATE"), "MM-dd-yyyy")
                Else
                    l_Percentage.TERMINATION_DATE = " "
                End If
                l_Percentage.ErrMsg = "SUCCESS"
                Percentage.Add(l_Percentage)
            Next

        Catch ex As Exception
            l_Percentage = New Percentage
            l_Percentage.ErrMsg = ex.Message.ToString.Replace("""", "'")
            Percentage.Add(l_Percentage)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return Percentage
    End Function

    Public Class Percentage
        Private _PTY_NUM As String
        Private _PERCENTAGE As String
        Private _GL_ACCOUNT As String
        Private _EFFECTIVE_DATE As String
        Private _TERMINATION_DATE As String
        Private _TRY_ID As String
        Private _ErrMsg As String

        Public Property PTY_NUM As String
            Get
                Return Me._PTY_NUM
            End Get
            Set(ByVal value As String)
                If Me._PTY_NUM <> value Then
                    Me._PTY_NUM = value
                End If
            End Set
        End Property

        Public Property PERCENTAGE As String
            Get
                Return Me._PERCENTAGE
            End Get
            Set(ByVal value As String)
                If Me._PERCENTAGE <> value Then
                    Me._PERCENTAGE = value
                End If
            End Set
        End Property

        Public Property GL_ACCOUNT As String
            Get
                Return Me._GL_ACCOUNT
            End Get
            Set(ByVal value As String)
                If Me._GL_ACCOUNT <> value Then
                    Me._GL_ACCOUNT = value
                End If
            End Set
        End Property
        Public Property EFFECTIVE_DATE As String
            Get
                Return _EFFECTIVE_DATE
            End Get
            Set(ByVal value As String)
                If Me._EFFECTIVE_DATE <> value Then
                    Me._EFFECTIVE_DATE = value
                End If
            End Set
        End Property

        Public Property TERMINATION_DATE As String
            Get
                Return _TERMINATION_DATE
            End Get
            Set(ByVal value As String)
                If Me._TERMINATION_DATE <> value Then
                    Me._TERMINATION_DATE = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property TRY_ID As String
            Get
                Return Me._TRY_ID
            End Get
            Set(ByVal value As String)
                If Me._TRY_ID <> value Then
                    Me._TRY_ID = value
                End If
            End Set
        End Property
    End Class

    ''======================== Copy From ==========================================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function Copyfrom(ByVal GrpID As String, ByVal Plnid As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS"

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            query = " BEGIN " &
                                 " copy_pkg.copy_fund_allocation(:P_SOURCE_PLN_ID,:P_DEST_PLN_ID) ; " &
                         " COMMIT ; " &
                                 " :P_MESSAGE := 'SUCCESS' ; " &
                         " EXCEPTION " &
                                 " WHEN OTHERS THEN " &
                                 " :P_MESSAGE := SQLERRM ; " &
                                 " ROLLBACK ; " &
                         " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_SOURCE_PLN_ID", OracleType.Number, 10).Value = GrpID
            cmd.Parameters.Add("P_DEST_PLN_ID", OracleType.Number, 10).Value = Plnid
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        End Try
        Return result
    End Function

    ''============================ Fee Types ======================================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFeeTypes(ByVal plnid As String, ByVal sortExp As String) As System.Collections.Generic.IList(Of FeeTypes)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim FeeTypes As New System.Collections.Generic.List(Of FeeTypes)
        Dim l_FeeTypes As New FeeTypes
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim sortexpression As String


        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FeeTypes = New FeeTypes
            l_FeeTypes.ErrMsg = "Session Expired"
            FeeTypes.Add(l_FeeTypes)
            Return FeeTypes
        End If

        sortexpression = "ORDER BY " & If(sortExp = String.Empty, "fee_code", sortExp)

        Try
            query = " SELECT " &
                                " fee_typ_id " &
                                ", fee_code " &
                                " , ( " &
                                        " SELECT " &
                                            " count(*) " &
                                        " FROM " &
                                            " bill_details bd " &
                                            " JOIN fund_allocation_trns fat ON(fat.bil_dtl_id=bd.bil_dtl_id) " &
                                        " WHERE " &
                                            " bd.pln_id= " & plnid &
                                    " ) transcount " &
                   " FROM " &
                            " fee_types ft " &
                    " WHERE " &
                             " exists (select 1 from plan_fee_types where pln_id =" & plnid & " AND fee_typ_id = ft.fee_typ_id) " & sortexpression


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_FeeTypes = New FeeTypes
                l_FeeTypes.fee_typ_id = dr("fee_typ_id").ToString
                l_FeeTypes.fee_code = dr("fee_code").ToString
                l_FeeTypes.TransCount = dr("transcount").ToString
                l_FeeTypes.ErrMsg = "SUCCESS"
                FeeTypes.Add(l_FeeTypes)
            Next

        Catch ex As Exception
            l_FeeTypes = New FeeTypes
            l_FeeTypes.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FeeTypes.Add(l_FeeTypes)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FeeTypes
    End Function

    Public Class FeeTypes
        Private _ErrMsg As String
        Private _fee_typ_id As String
        Private _fee_code As String
        Private _TransCount As String

        Public Property TransCount() As String
            Get
                Return _TransCount
            End Get
            Set(ByVal value As String)
                If Me._TransCount <> value Then
                    Me._TransCount = value
                End If
            End Set
        End Property

        Public Property fee_typ_id As String
            Get
                Return Me._fee_typ_id
            End Get
            Set(ByVal value As String)
                If Me._fee_typ_id <> value Then
                    Me._fee_typ_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property fee_code As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property
    End Class
    ''============================ Fee Allocation ======================================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFeeAllocation(ByVal plnid As String, ByVal feetypid As String, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FeeAllocation)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim FeeAllocation As New System.Collections.Generic.List(Of FeeAllocation)
        Dim l_FeeAllocation As New FeeAllocation
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            l_FeeAllocation = New FeeAllocation
            l_FeeAllocation.ErrMsg = "Session Expired"
            FeeAllocation.Add(l_FeeAllocation)
            Return FeeAllocation
        End If


        l_sortExpression = "ORDER BY " & If(sortExp = String.Empty, "PTY_NUM", sortExp)

        For Each expression As GridFilterExpression In filterExpList

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        Try
            query = " SELECT " &
                                  " pfa.fnd_all_id " &
                                  ", TO_CHAR(pfa.percentage,'999D999') || '%'   percentage" &
                                  " , ia.description " &
                                  " , ia.gl_account " &
                                  " , pa.pty_num " &
                                  " , pfa.pty_id " &
                                  " , ia.int_acc_id " &
                        " FROM " &
                                    " plan_fund_allocations pfa " &
                                    " LEFT JOIN interface_accounts ia ON (ia.int_acc_id = pfa.int_acc_id ) " &
                                    " LEFT JOIN  parties pa ON (pa.pty_id = pfa.pty_id) " &
                         " WHERE " &
                                    " pfa.fnd_all_type='LOC' " &
                                    " AND pfa.fee_typ_id = " & feetypid &
                                    " AND pfa.pln_id = " & plnid & l_filterExpression.ToUpper & l_sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_FeeAllocation = New FeeAllocation
                l_FeeAllocation.fnd_all_id = dr("fnd_all_id").ToString
                l_FeeAllocation.percentage = dr("percentage").ToString
                l_FeeAllocation.description = dr("description").ToString
                l_FeeAllocation.gl_account = dr("gl_account").ToString
                l_FeeAllocation.pty_num = dr("pty_num").ToString
                l_FeeAllocation.pty_id = dr("pty_id").ToString
                l_FeeAllocation.int_acc_id = dr("int_acc_id").ToString
                l_FeeAllocation.ErrMsg = "SUCCESS"
                FeeAllocation.Add(l_FeeAllocation)
            Next
        Catch ex As Exception
            l_FeeAllocation = New FeeAllocation
            l_FeeAllocation.ErrMsg = ex.Message.ToString.Replace("""", "'")
            FeeAllocation.Add(l_FeeAllocation)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FeeAllocation
    End Function
    Public Class FeeAllocation
        Private _fnd_all_id As String
        Private _percentage As String
        Private _description As String
        Private _gl_account As String
        Private _pty_num As String
        Private _pty_id As String
        Private _ErrMsg As String
        Private _int_acc_id As String
        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property int_acc_id As String
            Get
                Return Me._int_acc_id
            End Get
            Set(ByVal value As String)
                If Me._int_acc_id <> value Then
                    Me._int_acc_id = value
                End If
            End Set
        End Property
        Public Property fnd_all_id As String
            Get
                Return Me._fnd_all_id
            End Get
            Set(ByVal value As String)
                If Me._fnd_all_id <> value Then
                    Me._fnd_all_id = value
                End If
            End Set
        End Property
        Public Property percentage As String
            Get
                Return Me._percentage
            End Get
            Set(ByVal value As String)
                If Me._percentage <> value Then
                    Me._percentage = value
                End If
            End Set
        End Property
        Public Property description As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property gl_account As String
            Get
                Return Me._gl_account
            End Get
            Set(ByVal value As String)
                If Me._gl_account <> value Then
                    Me._gl_account = value
                End If
            End Set
        End Property
        Public Property pty_num As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property

        Public Property pty_id As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageFundFeeAllXML(ByVal FundFeeAllXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(FundFeeAllXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " &
                                " FOR fund_alloc IN( " &
                                                        " SELECT " &
                                                                    " TRIM(EXTRACTVALUE(VALUE(X),'fund_rec/fnd_all_id'))            	  	    fnd_all_id " &
                                                                    ", TRIM(EXTRACTVALUE(VALUE(X),'fund_rec/fee_typ_id'))            	        fee_typ_id " &
                                                                    ", TRIM(EXTRACTVALUE(VALUE(X),'fund_rec/pty_id'))           		        pty_id " &
                                                                    ",TRIM(EXTRACTVALUE(VALUE(X),'fund_rec/percentage'))            	        percentage " &
                                                                    ", TRIM(EXTRACTVALUE(VALUE(X),'fund_rec/int_acc_id'))             	        int_acc_id " &
                                                                    ", TRIM(EXTRACTVALUE(VALUE(X),'fund_rec/pln_id'))             		        pln_id " &
                                                                    ", TRIM(EXTRACTVALUE(VALUE(X),'fund_rec/opmode'))             		        opmode " &
                                                        " FROM " &
                                                                    " TABLE(XMLSEQUENCE(XMLTYPE(:P_FUND_ALLOC_XML).EXTRACT('pln_fnd_alloc/fund_rec'))) x " &
                                                    " ) " &
                                                        " LOOP " &
                                                                 " IF  fund_alloc.opmode = 'INSERT' THEN " &
                                                         " INSERT INTO " &
                                                                            " plan_fund_allocations " &
                                                                        " ( " &
                                                                                         " percentage " &
                                                                                         ", disburse_flag " &
                                                                                         ", alloc_adj_flag " &
                                                                                         ", fnd_all_type " &
                                                                                         ", pln_id " &
                                                                                         ", fee_typ_id " &
                                                                                         ", pty_id " &
                                                                                         ", int_acc_id " &
                                                                            " ) " &
                                                         " VALUES " &
                                                                        " ( " &
                                                                                        " fund_alloc.percentage " &
                                                                                        ", 'Y' " &
                                                                                        ", 'N' " &
                                                                                        ", 'LOC' " &
                                                                                        ", fund_alloc.pln_id " &
                                                                                        ", fund_alloc.fee_typ_id " &
                                                                                        ", fund_alloc.pty_id " &
                                                                                        ", fund_alloc.int_acc_id " &
                                                                            " ) ; " &
                                                     " ELSIF  fund_alloc.opmode = 'UPDATE' THEN " &
                                                     " UPDATE " &
                                                                    " plan_fund_allocations " &
                                                     " SET " &
                                                                " percentage			=  fund_alloc.percentage " &
                                                                ", pty_id			=  fund_alloc.pty_id " &
                                                                ", int_acc_id  		        =  fund_alloc.int_acc_id " &
                                                    " WHERE " &
                                                                " fnd_all_id = fund_alloc.fnd_all_id ; " &
                                                    " ELSIF  fund_alloc.opmode =  'DELETE' THEN " &
                                                                    " DELETE FROM plan_fund_allocations WHERE  fnd_all_id = fund_alloc.fnd_all_id ; " &
                                                    " END IF ;" &
                                                    " END LOOP ; " &
                                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                                    " EXCEPTION " &
                                                                " WHEN OTHERS THEN " &
                                                                    " :P_MESSAGE := 'ERROR IN MNG_PLAN_FUND_ALL_PTY' || SQLERRM ; " &
                                                                    " ROLLBACK; " &
                                                                    " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_FUND_ALLOC_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub rgFeeAllocation_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFeeAllocation.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = DirectCast(rgFeeAllocation.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("inkAddRec"), ImageButton).Visible = False
            Dim lnkAddRec As LinkButton = DirectCast(cmdItem.FindControl("lnkAddRec"), LinkButton)
            lnkAddRec.Text = "Fee Allocation"
            lnkAddRec.OnClientClick = "return false"
            lnkAddRec.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
            Dim lbSaveChanges As LinkButton = DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton)
            lbSaveChanges.Text = " "
            lbSaveChanges.OnClientClick = "return false"
            lbSaveChanges.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibFeeAllCancelChanges"), ImageButton).Visible = False
            Dim lbFeeAllCancelChanges As LinkButton = DirectCast(cmdItem.FindControl("lbFeeAllCancelChanges"), LinkButton)
            lbFeeAllCancelChanges.Text = " "
            lbFeeAllCancelChanges.OnClientClick = "return false"
            lbFeeAllCancelChanges.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
        End If
    End Sub

    Protected Sub rgTreaties_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTreaties.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = DirectCast(rgTreaties.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("ibAddTreaty"), ImageButton).Visible = False
            Dim lbAddTreaty As LinkButton = DirectCast(cmdItem.FindControl("lbAddTreaty"), LinkButton)
            lbAddTreaty.Text = "Treaty"
            lbAddTreaty.OnClientClick = "return false"
            lbAddTreaty.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
            Dim lbSaveChanges As LinkButton = DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton)
            lbSaveChanges.Text = " "
            lbSaveChanges.OnClientClick = "return false"
            lbSaveChanges.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
            Dim lbCancelChanges As LinkButton = DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton)
            lbCancelChanges.Text = " "
            lbCancelChanges.OnClientClick = "return false"
            lbCancelChanges.Style.Add("Cursor", "default")
        End If
    End Sub


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFeeTransCount(ByVal fndallid As String) As String
        Dim con As New OracleConnection
        Dim l_SqlConnstr As New ConnString
        con.ConnectionString = l_SqlConnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim FeeCountQuery As String
        Dim FeeCount As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            FeeCountQuery = " SELECT " &
                                  " count(*) FeeTransCount " &
                           " FROM " &
                                 " fund_allocation_trns fat  " &
                         "  WHERE " &
                                 " fat.fnd_all_id =" & fndallid

            cmd = New OracleCommand(FeeCountQuery, con)
            FeeCount = FeeCount + cmd.ExecuteScalar.ToString()

        Catch ex As Exception
            FeeCount = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return FeeCount
    End Function

End Class
