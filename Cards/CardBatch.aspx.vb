'========================================================================
' Purpose : To CardsModel in the CardBatch
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar      12 -Oct-2015    Initial 
'' Manimaran. M        13-Jan-2016      To testing and implement update and Tabindex
'' Palani R            04-May-2016      To write the OnClientKeyPressing event, filter-startwith in rcbEmpAddress. 
'' Ramsekar.K          23-May-2016      Implement Over all Select Option.
'' Ramsekar.K          24-May-2016      For Over all select option. 
'' Vignesh             12-Sep-2016      Added Stylesheet Link.  
'' Divya V             31-Mar-2020      Cloud Migration - Changed Varchar as char with size 2000
''=======================================================================
''Grid Used
'' 1. rgcardBatch  - EntityDataSource - edsCardbatch
'' 2.sqlrep_loc_code -sqldatasource -location
''======================================================================= 
'' Saranya R          13-Jan-2017       Changed rgcardBatch - EntityDataSource(edsCardsBatch) into SqlDataSource(sdsCardsBatchTxn)
''                                      and removed getLocations function.
''
'' Saranya R          25-Jan-2017       Removed EXISTS condition in the sdsCardsBatchTxn query.  
''
'' Poorna K           24-Feb-2017       Modified "rbCreateBatch_Click" event to get grid check box selected items and Added Select All check box.
''
'' Poorna K           06-Mar-2017       Client conversion
''
'' Poorna K           22-Mar-2017       Changed checkbox size to small and show alert message if no records are selected to create batch.
''
'' Poorna K           21-Apr-2017       Increased width of Comments column.
''
'' Dhivyalakshmi S    31-Dec-2019       Added a new column MemberID in GetCardBatch and remove the Cards Column .
''
'' =========================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Collections.Generic
Imports System.Web.Services

Partial Class Card_CardBatch
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCardBatch(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CardBatch)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCardBatch As New OracleDataAdapter
        Dim dsCardBatch As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim CardBatchList As New System.Collections.Generic.List(Of CardBatch)
        Dim l_CardBatch As New CardBatch
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CardBatch = New CardBatch
            l_CardBatch.ErrMsg = "Session Expired"
            CardBatchList.Add(l_CardBatch)
            Return CardBatchList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ",crd_txn_id"
        Else
            l_sortExpression = " ORDER BY Group_Name,last_name,first_name,crd_txn_id" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "Card_Eff_Dt" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            If expression.FieldName = "Plan_Type" Then
                If expression.FieldValue = "M" Then
                    expression.FieldValue = "Medical"
                ElseIf expression.FieldValue = "D" Then
                    expression.FieldValue = "Dental"
                ElseIf expression.FieldValue = "B" Then
                    expression.FieldValue = "Both"
                End If

            ElseIf expression.FieldName = "grp_emp_address" Then
                If expression.FieldValue = "G" Then
                    expression.FieldValue = "Group"
                ElseIf expression.FieldValue = "E" Then
                    expression.FieldValue = "Employee"
                End If

            ElseIf expression.FieldName = "Txn_From" Then
                If expression.FieldValue = "E" Then
                    expression.FieldValue = "Enroll"
                ElseIf expression.FieldValue = "M" Then
                    expression.FieldValue = "Manual"
                ElseIf expression.FieldValue = "P" Then
                    expression.FieldValue = "Portal"
                ElseIf expression.FieldValue = "R" Then
                    expression.FieldValue = "Reprint"
                End If
            Else
                expression.FieldValue = expression.FieldValue.ToUpper
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If

            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "Comments", "UPPER(Comments)")
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() CardBatchCnt" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                " SELECT " &
                                                                    " ct.crd_txn_id " &
                                                                    " , DECODE(comments, NULL, 'N', 'Y')	has_comment " &
                                                                    " , g.grp_num             		        Group_Name " &
                                                                    " , p.pln_num             		        Plan_Num " &
                                                                    " , DECODE(plan_types,'M','Medical','D','Dental','B','Both')   		                Plan_Type " &
                                                                    " , emp.fid_ssn       		            SSN " &
                                                                    " , emp.member_id                       member_id  " &
                                                                    " , pty.dep_id        		            DEP " &
                                                                    " , pty.name          		            last_name " &
                                                                    " , pty.first_name    		            first_name " &
                                                                    " , net.pty_num       		            Network " &
                                                                    " , card_eff_date     		            Card_Eff_Dt " &
                                                                    " , emp.name          		            Emp_Name " &
                                                                    " , emp.first_name    		            Emp_First_Name " &
                                                                    " , DECODE(grp_emp_address,'G','Group','E','Employee')    		                    grp_emp_address " &
                                                                    " , DECODE(txn_source_type,'E','Enroll','M','Manual','P','Portal','R','Reprint')    Txn_From " &
                                                                    " , ct.comments       		            Comments " &
                                                " FROM " &
                                                                    " card_txns                 ct " &
                                                                    " JOIN groups               g     ON ( ct.grp_id = g.grp_id ) " &
                                                                    " JOIN plans                p     ON ( ct.pln_id = p.pln_id ) " &
                                                                    " JOIN parties              pty   ON ( ct.related_pty_id = pty.pty_id ) " &
                                                                    " JOIN parties              emp   ON ( ct.principal_pty_id = emp.pty_id ) " &
                                                                    " LEFT JOIN parties         net   ON ( ct.network_pty_id = net.pty_id ) " &
                                                " WHERE " &
                                                                    " ct.crd_bat_id IS NULL " &
                                        " ) q WHERE  1 = 1 " & l_filterExpression &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daCardBatch.SelectCommand = cmd
            daCardBatch.Fill(dsCardBatch)

            For Each drCardBatch As DataRow In dsCardBatch.Tables(0).Rows
                l_CardBatch = New CardBatch
                l_CardBatch.crd_txn_id = drCardBatch("crd_txn_id").ToString
                l_CardBatch.has_comment = drCardBatch("has_comment").ToString
                l_CardBatch.Group_Name = drCardBatch("Group_Name").ToString
                l_CardBatch.Plan_Num = drCardBatch("Plan_Num").ToString
                l_CardBatch.Plan_Type = drCardBatch("Plan_Type").ToString
                l_CardBatch.SSN = drCardBatch("SSN").ToString
                l_CardBatch.member_id = drCardBatch("member_id").ToString
                l_CardBatch.DEP = drCardBatch("DEP").ToString
                l_CardBatch.last_name = drCardBatch("last_name").ToString
                l_CardBatch.first_name = drCardBatch("first_name").ToString
                l_CardBatch.Network = drCardBatch("Network").ToString
                If drCardBatch("Card_Eff_Dt").ToString() <> "" Then
                    l_CardBatch.Card_Eff_Dt = Format(drCardBatch("Card_Eff_Dt"), "MM-dd-yyyy")
                End If
                l_CardBatch.Emp_Name = drCardBatch("Emp_Name").ToString
                l_CardBatch.Emp_First_Name = drCardBatch("Emp_First_Name").ToString
                l_CardBatch.grp_emp_address = drCardBatch("grp_emp_address").ToString
                l_CardBatch.Txn_From = drCardBatch("Txn_From").ToString
                l_CardBatch.Comments = drCardBatch("Comments").ToString
                l_CardBatch.RowCount = drCardBatch("CardBatchCnt").ToString
                l_CardBatch.ErrMsg = "SUCCESS"
                CardBatchList.Add(l_CardBatch)
            Next

        Catch ex As Exception
            l_CardBatch = New CardBatch
            l_CardBatch.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CardBatchList.Add(l_CardBatch)
        Finally
            dsCardBatch.Clear()
            daCardBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CardBatchList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCardBatch(ByVal CardBatchXML As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
        End If

        Try

            Dim query = " BEGIN " &
                        " FOR crd_rec IN " &
                                " ( " &
                                        " SELECT " &
                                                " TRIM(EXTRACTVALUE(VALUE(X), '/crd_txn/crd_txn_id '))		                                crd_txn_id " &
                                                " , TRIM(EXTRACTVALUE(VALUE(X), '/crd_txn/grp_emp_address'))	grp_emp_address " &
                                        " FROM " &
                                                " TABLE(XMLSEQUENCE(XMLTYPE(:P_CRD_TXNS_XML).extract('/crd_batch/crd_txn'))) X " &
                                " ) " &
                                " LOOP " &
                                        " UPDATE " &
                                                " card_txns " &
                                        " SET " &
                                                " grp_emp_address	=  crd_rec.grp_emp_address " &
                                        " WHERE " &
                                                " crd_txn_id	=  crd_rec.crd_txn_id ; " &
                                " END LOOP; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                " :P_MESSAGE := 'ERROR IN CARD_TXNS -'|| SQLERRM ; " &
                                " ROLLBACK ; " &
                        " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CRD_TXNS_XML", OracleType.Clob).Value = IIf(CardBatchXML <> "", CardBatchXML, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString()
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function DeleteBatch(ByVal crdtxnid As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            Dim query = " BEGIN " & _
                                " DELETE FROM card_txns WHERE crd_txn_id = :P_CRD_TXN_ID ; " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                        " 	:P_MESSAGE := SQLERRM ; " & _
                                        " ROLLBACK ; " & _
                        " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CRD_TXN_ID", OracleType.Number, 10).Value = crdtxnid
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function CreateBatch(ByVal CrdTxnID As String, ByVal filterExpList As List(Of GridFilterExpression), ByVal description As String, ByVal selFlag As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_crdtxnID As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        If filterExpList.Count = 0 Then
            l_filterExpression = "1 = 1"
        Else

        End If
        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "Card_Eff_Dt" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            If expression.FieldName = "Plan_Type" Then
                If expression.FieldValue = "M" Then
                    expression.FieldValue = "Medical"
                ElseIf expression.FieldValue = "D" Then
                    expression.FieldValue = "Dental"
                ElseIf expression.FieldValue = "B" Then
                    expression.FieldValue = "Both"
                End If

            ElseIf expression.FieldName = "grp_emp_address" Then
                If expression.FieldValue = "G" Then
                    expression.FieldValue = "Group"
                ElseIf expression.FieldValue = "E" Then
                    expression.FieldValue = "Employee"
                End If

            ElseIf expression.FieldName = "Txn_From" Then
                If expression.FieldValue = "E" Then
                    expression.FieldValue = "Enroll"
                ElseIf expression.FieldValue = "M" Then
                    expression.FieldValue = "Manual"
                ElseIf expression.FieldValue = "P" Then
                    expression.FieldValue = "Portal"
                ElseIf expression.FieldValue = "R" Then
                    expression.FieldValue = "Reprint"
                End If
            Else
                expression.FieldValue = expression.FieldValue.ToUpper
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = filterExpressionVal
                    End If
                End If
            End If
            If l_filterExpression <> "" Then
                l_filterExpression = Replace(l_filterExpression, "Comments", "UPPER(Comments)")
            End If
        Next
        Try

            con.Open()
            Dim CreatBatch As String = " DECLARE " &
                                            " l_crd_bat_id    NUMBER; " &
                                        " BEGIN  " &
                                             " /*-- Get the Card Batch Id to assign in the Selected Card Txns */ " &
                                             " SELECT cla_crd_bat_seq.nextval INTO l_crd_bat_id FROM DUAL; " &
                                             " /*-- Create Card Batch */ " &
                                              " INSERT INTO " &
                                                " card_batches ( " &
                                                                " CRD_BAT_ID " &
                                                                " , CRD_BAT_TYPE " &
                                                                " , ACTION_TIME " &
                                                                " , DESCRIPTION " &
                                                                " ) " &
                                                " VALUES ( " &
                                                                " l_crd_bat_id " &
                                                                " , 'CARD_PRINT' " &
                                                                " , SYSDATE " &
                                                                " , :P_DESCRIPTION " &
                                                    " ); " &
                                                     " FOR rec IN " &
                                                            " ( " &
                                                               " SELECT " &
                                                                " ct.crd_txn_id " &
                                                                  " FROM " &
                                                                    " card_txns ct " &
                                                               " WHERE " &
                                                                    " ct.crd_txn_id IN (" & IIf(CrdTxnID = "", "NULL", CrdTxnID) & " )  " &
                                                                    " AND :P_SEL_FLAG = 'N' " &
                                                                " UNION ALL " &
                                                                " SELECT " &
                                                                        " crd_txn_id " &
                                                                " FROM ( " &
                                                                            " SELECT " &
                                                                                    " ct.crd_txn_id " &
                                                                                    " , DECODE(comments, NULL, 'N', 'Y')	has_comment " &
                                                                                    " , g.grp_num             		        Group_Name " &
                                                                                    " , p.pln_num             		        Plan_Num " &
                                                                                    " , DECODE(plan_types,'M','Medical','D','Dental','B','Both')   		                Plan_Type " &
                                                                                    " , emp.fid_ssn       		              SSN " &
                                                                                    " , pty.dep_id        		            DEP " &
                                                                                    " , pty.name          		            last_name " &
                                                                                    " , pty.first_name    		            first_name " &
                                                                                    " , net.pty_num       		            Network " &
                                                                                    " , card_eff_date     		            Card_Eff_Dt " &
                                                                                    " , emp.name          		            Emp_Name " &
                                                                                    " , emp.first_name    		            Emp_First_Name " &
                                                                                    " , DECODE(grp_emp_address,'G','Group','E','Employee')    		                    grp_emp_address " &
                                                                                    " , DECODE(txn_source_type,'E','Enroll','M','Manual','P','Portal','R','Reprint')    Txn_From " &
                                                                                    " , ct.comments       		            Comments " &
                                                                            " FROM " &
                                                                                    " card_txns                 ct " &
                                                                                    " JOIN groups               g     ON ( ct.grp_id = g.grp_id ) " &
                                                                                    " JOIN plans                p     ON ( ct.pln_id = p.pln_id ) " &
                                                                                    " JOIN parties              pty   ON ( ct.related_pty_id = pty.pty_id ) " &
                                                                                    " JOIN parties              emp   ON ( ct.principal_pty_id = emp.pty_id ) " &
                                                                                    " LEFT JOIN parties         net   ON ( ct.network_pty_id = net.pty_id ) " &
                                                                            " WHERE " &
                                                                                    " ct.crd_bat_id IS NULL " &
                                                                            " ) " &
                                                                    " WHERE " &
                                                                        " 1 = 1 " &
                                                                        " AND " & l_filterExpression &
                                                                        " AND :P_SEL_FLAG = 'Y' " &
                                                                ") " &
                                                         " LOOP " &
                                                                   " UPDATE card_txns SET crd_bat_id = l_crd_bat_id WHERE crd_txn_id = rec.crd_txn_id; " &
                                                         " END LOOP; " &
                                                                     " :P_MESSAGE := 'SUCCESS' ; " &
                                                                     ":P_CRD_BAT_ID := l_crd_bat_id ; " &
                                                             " EXCEPTION " &
                                                                 " WHEN OTHERS THEN  " &
                                                                         " :P_MESSAGE := 'Contact Administrator ===='|| SQLERRM ;  " &
                                                                           "ROLLBACK ;" &
                                                    " END; "

            cmd = New OracleCommand(CreatBatch, con)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 250).Value = description
            cmd.Parameters.Add("P_SEL_FLAG", OracleType.VarChar, 1).Value = selFlag
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            l_crdtxnID = New OracleParameter("P_CRD_BAT_ID", OracleType.Char, 2000)
            l_crdtxnID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_crdtxnID)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_crdtxnID.Value = l_crdtxnID.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                result = result + "|" + l_crdtxnID.Value.ToString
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

    Public Class CardBatch
        Private _crd_txn_id As String
        Private _has_comment As String
        Private _Group_Name As String
        Private _Plan_Num As String
        Private _Plan_Type As String
        Private _SSN As String
        Private _member_id As String
        Private _DEP As String
        Private _last_name As String
        Private _first_name As String
        Private _Network As String
        Private _Card_Eff_Dt As String
        Private _Emp_Name As String
        Private _Emp_First_Name As String
        Private _grp_emp_address As String
        Private _Txn_From As String
        Private _Comments As String
        Private _RowCount As String
        Private _errMsg As String

        Public Property crd_txn_id() As String
            Get
                Return Me._crd_txn_id
            End Get
            Set(ByVal value As String)
                If Me._crd_txn_id <> value Then
                    Me._crd_txn_id = value
                End If
            End Set
        End Property

        Public Property has_comment() As String
            Get
                Return Me._has_comment
            End Get
            Set(ByVal value As String)
                If Me._has_comment <> value Then
                    Me._has_comment = value
                End If
            End Set
        End Property

        Public Property Group_Name() As String
            Get
                Return Me._Group_Name
            End Get
            Set(ByVal value As String)
                If Me._Group_Name <> value Then
                    Me._Group_Name = value
                End If
            End Set
        End Property

        Public Property Plan_Num() As String
            Get
                Return Me._Plan_Num
            End Get
            Set(ByVal value As String)
                If Me._Plan_Num <> value Then
                    Me._Plan_Num = value
                End If
            End Set
        End Property

        Public Property Plan_Type() As String
            Get
                Return Me._Plan_Type
            End Get
            Set(ByVal value As String)
                If Me._Plan_Type <> value Then
                    Me._Plan_Type = value
                End If
            End Set
        End Property

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property DEP() As String
            Get
                Return Me._DEP
            End Get
            Set(ByVal value As String)
                If Me._DEP <> value Then
                    Me._DEP = value
                End If
            End Set
        End Property

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property


        Public Property Network() As String
            Get
                Return Me._Network
            End Get
            Set(ByVal value As String)
                If Me._Network <> value Then
                    Me._Network = value
                End If
            End Set
        End Property

        Public Property Card_Eff_Dt() As String
            Get
                Return Me._Card_Eff_Dt
            End Get
            Set(ByVal value As String)
                If Me._Card_Eff_Dt <> value Then
                    Me._Card_Eff_Dt = value
                End If
            End Set
        End Property

        Public Property Emp_Name() As String
            Get
                Return Me._Emp_Name
            End Get
            Set(ByVal value As String)
                If Me._Emp_Name <> value Then
                    Me._Emp_Name = value
                End If
            End Set
        End Property

        Public Property Emp_First_Name() As String
            Get
                Return Me._Emp_First_Name
            End Get
            Set(ByVal value As String)
                If Me._Emp_First_Name <> value Then
                    Me._Emp_First_Name = value
                End If
            End Set
        End Property

        Public Property grp_emp_address() As String
            Get
                Return Me._grp_emp_address
            End Get
            Set(ByVal value As String)
                If Me._grp_emp_address <> value Then
                    Me._grp_emp_address = value
                End If
            End Set
        End Property

        Public Property Txn_From() As String
            Get
                Return Me._Txn_From
            End Get
            Set(ByVal value As String)
                If Me._Txn_From <> value Then
                    Me._Txn_From = value
                End If
            End Set
        End Property

        Public Property Comments() As String
            Get
                Return Me._Comments
            End Get
            Set(ByVal value As String)
                If Me._Comments <> value Then
                    Me._Comments = value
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
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

