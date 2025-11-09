'==================================================================================================
''Purpose : Flex Receipt Allocation Client

'' Who                       When                 What
''----------                ----------          ----------
''
'' Shabitha S,
'' Rajaganapathy             13-Jul-2017         Initial
''                                    
'' K. Jusmitha               31-Mar-2020         Cloud Migration - Changed Varchar as char with size 2000 in ManageFlexAllocationXML
''
'' ==================================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.IO
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data

Partial Class Account_FlexReceiptAllocClientSide
    Inherits System.Web.UI.Page


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub
    ''============Flex Receipt Grid-Begin===============
    ''To Bind Record in View Flex Receipts''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecordFlexReceipt(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplisit As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FlexEditCoding)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim FlexEditCoding As New System.Collections.Generic.List(Of FlexEditCoding)
        Dim l_FlexCode As New FlexEditCoding
        Dim fromRecNo, toRecNo As Integer
        Dim sortexpression As String = ""
        Dim whereCond As String = ""
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String = ""
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlexCode = New FlexEditCoding
            l_FlexCode.ErrMsg = "Session Expired"
            FlexEditCoding.Add(l_FlexCode)
            Return FlexEditCoding
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)


        sortexpression = " ORDER BY " & If(sortExp = String.Empty, "GrpNum,RecBchDate DESC", sortExp) & " , FlxRecID "


        For Each expression As GridFilterExpression In filterExplisit
            If expression.FieldName = "RecBchDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = wsAccount.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        Try

            query = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                            " q.* " & _
                                                          " , Count(*) OVER() FlexRecepCnt" & _
                                                          " , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " & _
                                                          " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " & _
                                    " FROM ( " & _
                                            " SELECT " & _
                                                      " frv.flx_rec_id                            FlxRecID " & _
                                                      " ,frv.grp_id                               GrpID  " & _
                                                      " ,frv.grp_name                             GrpName  " & _
                                                      " ,frv.grp_num                              GrpNum  " & _
                                                      " ,frv.document_num                         DocNum  " & _
                                                      " , NVL(frv.amount, 0)                      Amount " & _
                                                      " ,frv.receipt_type                         ReceiptType  " & _
                                                      " ,frv.memo                                 Memo  " & _
                                                      " ,frv.rec_bch_date                         RecBchDate  " & _
                                                      " ,frv.description                          Description  " & _
                                                      " ,frv.rep_loc_code                         RepLocCode  " & _
                                                      " ,frv.rep_loc_desc                         Location  " & _
                                             " FROM " & _
                                                      " flex_receipts_view  frv " & _
                                                " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & _
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_FlexCode = New FlexEditCoding
                l_FlexCode.FlxRecID = dr("FlxRecID").ToString
                l_FlexCode.GrpID = dr("GrpID").ToString
                l_FlexCode.GrpNum = dr("GrpNum").ToString
                l_FlexCode.GrpName = dr("GrpName").ToString
                l_FlexCode.DocNum = dr("DocNum").ToString
                l_FlexCode.Amount = String.Format("{0:n}", dr("Amount"))
                l_FlexCode.ReceiptType = dr("ReceiptType").ToString
                l_FlexCode.Memo = dr("Memo").ToString
                l_FlexCode.RecBchDate = Format(dr("RecBchDate"), "MM-dd-yyyy")
                l_FlexCode.RepLocCode = dr("RepLocCode").ToString
                l_FlexCode.Description = dr("Description").ToString
                l_FlexCode.Location = dr("Location").ToString
                l_FlexCode.RowCount = dr("FlexRecepCnt").ToString
                l_FlexCode.ErrMsg = "SUCCESS"
                FlexEditCoding.Add(l_FlexCode)
            Next
        Catch ex As Exception
            l_FlexCode = New FlexEditCoding
            l_FlexCode.ErrMsg = ex.Message.ToString.Replace("""", "")
            FlexEditCoding.Add(l_FlexCode)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return FlexEditCoding
    End Function
    Public Class FlexEditCoding
        Private _GrpID As String
        Private _GrpName As String
        Private _FlxRecID As String
        Private _GrpNum As String
        Private _DocNum As String
        Private _Amount As String
        Private _ReceiptType As String
        Private _Memo As String
        Private _RecBchDate As String
        Private _Description As String
        Private _RepLocCode As String
        Private _Location As String
        Private _RowCount As Integer
        Private _ErrMsg As String
        Public Property FlxRecID As String
            Get
                Return _FlxRecID
            End Get
            Set(ByVal value As String)
                If Me._FlxRecID <> value Then
                    Me._FlxRecID = value
                End If
            End Set
        End Property

        Public Property GrpID As String
            Get
                Return _GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property
        Public Property GrpName As String
            Get
                Return _GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property
        Public Property DocNum As String
            Get
                Return _DocNum
            End Get
            Set(ByVal value As String)
                If Me._DocNum <> value Then
                    Me._DocNum = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return _Amount
            End Get
            Set(ByVal value As String)
                If Me._Amount <> value Then
                    Me._Amount = value
                End If
            End Set
        End Property
        Public Property GrpNum As String
            Get
                Return _GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property ReceiptType As String
            Get
                Return _ReceiptType
            End Get
            Set(ByVal value As String)
                If Me._ReceiptType <> value Then
                    Me._ReceiptType = value
                End If
            End Set
        End Property
        Public Property Memo As String
            Get
                Return _Memo
            End Get
            Set(ByVal value As String)
                If Me._Memo <> value Then
                    Me._Memo = value
                End If
            End Set
        End Property
        Public Property RecBchDate As String
            Get
                Return _RecBchDate
            End Get
            Set(ByVal value As String)
                If Me._RecBchDate <> value Then
                    Me._RecBchDate = value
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

        Public Property RepLocCode As String
            Get
                Return _RepLocCode
            End Get
            Set(ByVal value As String)
                If Me._RepLocCode <> value Then
                    Me._RepLocCode = value
                End If
            End Set
        End Property
        Public Property Location As String
            Get
                Return _Location
            End Get
            Set(ByVal value As String)
                If Me._Location <> value Then
                    Me._Location = value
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


    '' -----------------------  Flex Receipts Allocation starts  ----------------------------------------------''
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecordFlexAllocation(ByVal FlxRecId As String) As System.Collections.Generic.IList(Of FlexAllocationCoding)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim ErrMsg As New OracleParameter
        Dim query As String = String.Empty
        Dim whereCond As String = ""
        Dim FlexAllocationCoding As New System.Collections.Generic.List(Of FlexAllocationCoding)
        Dim l_FlexAllocation As New FlexAllocationCoding
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlexAllocation = New FlexAllocationCoding
            l_FlexAllocation.ErrMsg = "Session Expired"
            FlexAllocationCoding.Add(l_FlexAllocation)
            Return FlexAllocationCoding
        End If

        Try
            query = " SELECT " & _
                            " fra.flx_rec_all_id        FlxRecAllID " & _
                            " , date_of_service         DOS " & _
                            " , fra.amount              Amount " & _
                            " , pln.pln_num             PlnNum " & _
                            " , fra.pln_id              PlnID " & _
                            " , pln.effective_date      EffDate " & _
                            " , pln.termination_date    TermDate " & _
                            " , fra.flx_rec_id          FlxRecID " & _
                    " FROM " & _
                            " flex_receipt_allocations  fra   " & _
                            " LEFT JOIN plans  pln ON (fra.pln_id = pln.pln_id) " & _
                    " WHERE " & _
                            " fra.flx_rec_id = " & FlxRecId & _
                    " ORDER BY " & _
                            "date_of_service desc, flx_rec_all_id "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_FlexAllocation = New FlexAllocationCoding
                l_FlexAllocation.FlxRecAllID = dr("FlxRecAllID").ToString
                l_FlexAllocation.DOS = Format(dr("DOS"), "MM-dd-yyyy")
                l_FlexAllocation.Amount = String.Format("{0:n}", dr("Amount"))
                If dr("PlnNum").ToString <> "" Then
                    l_FlexAllocation.PlnNum = dr("PlnNum").ToString
                Else
                    l_FlexAllocation.PlnNum = " "
                End If
                If dr("PlnID").ToString <> "" Then
                    l_FlexAllocation.PlnID = dr("PlnID").ToString
                Else
                    l_FlexAllocation.PlnID = DBNull.Value.ToString
                End If
                l_FlexAllocation.FlxRecID = dr("FlxRecID").ToString
                If dr("EffDate").ToString <> "" Then
                    l_FlexAllocation.EffDate = Format(dr("EffDate"), "dd-MMM-yy").ToUpper
                Else
                    l_FlexAllocation.EffDate = " "
                End If
                If dr("TermDate").ToString <> "" Then
                    l_FlexAllocation.TermDate = Format(dr("TermDate"), "dd-MMM-yy").ToUpper
                Else
                    l_FlexAllocation.TermDate = " "
                End If
                l_FlexAllocation.ErrMsg = "SUCCESS"
                FlexAllocationCoding.Add(l_FlexAllocation)
            Next

        Catch ex As Exception
            l_FlexAllocation = New FlexAllocationCoding
            l_FlexAllocation.ErrMsg = ex.Message.ToString.Replace("""", "")
            FlexAllocationCoding.Add(l_FlexAllocation)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return FlexAllocationCoding
    End Function
    Public Class FlexAllocationCoding
        Private _EffDate As String
        Private _TermDate As String
        Private _Amount As String
        Private _ErrMsg As String
        Private _FlxRecAllID As String
        Private _DOS As String
        Private _PlnNum As String
        Private _PlnID As String
        Private _FlxRecID As String

        Public Property FlxRecAllID As String
            Get
                Return _FlxRecAllID
            End Get

            Set(ByVal value As String)
                If Me._FlxRecAllID <> value Then
                    Me._FlxRecAllID = value
                End If
            End Set
        End Property

        Public Property DOS As String
            Get
                Return _DOS
            End Get

            Set(ByVal value As String)
                If Me._DOS <> value Then
                    Me._DOS = value
                End If
            End Set
        End Property
        Public Property PlnNum As String
            Get
                Return _PlnNum
            End Get

            Set(ByVal value As String)
                If Me._PlnNum <> value Then
                    Me._PlnNum = value
                End If
            End Set
        End Property
        Public Property PlnID As String
            Get
                Return _PlnID
            End Get

            Set(ByVal value As String)
                If Me._PlnID <> value Then
                    Me._PlnID = value
                End If
            End Set
        End Property
        Public Property FlxRecID As String
            Get
                Return _FlxRecID
            End Get

            Set(ByVal value As String)
                If Me._FlxRecID <> value Then
                    Me._FlxRecID = value
                End If
            End Set
        End Property

        Public Property EffDate As String
            Get
                Return _EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate As String
            Get
                Return _TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return _Amount
            End Get
            Set(ByVal value As String)
                If Me._Amount <> value Then
                    Me._Amount = value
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

    <WebMethod(enablesession:=True)>
    Public Shared Function ManageFlexAllocationXML(ByVal FlexAllocationXML As String) As String
        Dim cmd As New OracleCommand
        Dim l_OracleConnString As New ConnString
        Dim con As New OracleConnection(l_OracleConnString.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim ErrMsg As New OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(FlexAllocationXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            Dim query As String = " DECLARE " & _
                                    " count 	number ; " & _
                                 " BEGIN " & _
                                      " FOR  flx_alloc IN " & _
                                               " ( " & _
                                                    " SELECT " & _
                                                         "  TRIM(EXTRACTVALUE(VALUE(X), 'flex_rece_alloc/flx_mode'))            flx_mode " & _
                                                         "  ,TRIM(EXTRACTVALUE(VALUE(X), 'flex_rece_alloc/flx_rec_all_id'))     flx_rec_all_id" & _
                                                         "  ,TRIM(EXTRACTVALUE(VALUE(X), 'flex_rece_alloc/flx_rec_id'))         flx_rec_id " & _
                                                         "  ,TRIM(EXTRACTVALUE(VALUE(X), 'flex_rece_alloc/date_of_service'))    date_of_service " & _
                                                         "  ,TRIM(EXTRACTVALUE(VALUE(X), 'flex_rece_alloc/amount'))             amount" & _
                                                         "  ,TRIM(EXTRACTVALUE(VALUE(X), 'flex_rece_alloc/pln_id'))              pln_id " & _
                                                    " FROM " & _
                                                         "  TABLE(XMLSEQUENCE(XMLTYPE(:P_FLEX_ALLOC_XML).extract('/flex_receipt_alloc/flex_rece_alloc')))  X" & _
                                            " ) " & _
                                    " LOOP " & _
                                       " IF flx_alloc.flx_mode = 'INSERT'   THEN " & _
                                               " INSERT INTO " & _
                                                    " flex_receipt_allocations " & _
                                                  " ( " & _
                                                        " flx_rec_id  " & _
                                                        ", date_of_service " & _
                                                        ", amount " & _
                                                        ", pln_id " & _
                                                  " ) " & _
                                                " VALUES ( " & _
                                                        " flx_alloc.flx_rec_id " & _
                                                        ", flx_alloc.date_of_service " & _
                                                        ", flx_alloc.amount " & _
                                                        ", flx_alloc.pln_id " & _
                                                     " ) ; " & _
                                       " ELSIF flx_alloc.flx_mode = 'UPDATE' THEN " & _
                                                " UPDATE " & _
                                                        " flex_receipt_allocations " & _
                                                " SET " & _
                                                        " flx_rec_id = flx_alloc. flx_rec_id  " & _
                                                        ", date_of_service  = flx_alloc.date_of_service  " & _
                                                        ", amount = flx_alloc.amount " & _
                                                        ", pln_id = flx_alloc.pln_id " & _
                                                " WHERE " & _
                                                        " flx_rec_all_id = flx_alloc.flx_rec_all_id ; " & _
                                       " ELSIF flx_alloc.flx_mode = 'DELETE' THEN " & _
                                                        " DELETE FROM flex_receipt_allocations WHERE flx_rec_all_id = flx_alloc.flx_rec_all_id ; " & _
                                       " END IF ; " & _
                            " END LOOP ; " & _
                                    " :P_MESSAGE := 'SUCCESS' ; " & _
                        " EXCEPTION " & _
                            " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := 'ERROR IN FLEX ALLOCATION  - ' || SQLERRM ;  " & _
                    " ROLLBACK; " & _
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_FLEX_ALLOC_XML", OracleType.Clob).Value = templob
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
    Public Shared Function GetCheckBatchSplit(ByVal ChkBatID As String, ByVal GrpID As String, ByVal sortExp As String) As System.Collections.Generic.IList(Of ChkbatchSplit)
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim l_ConnString As New ConnString
        Dim daChkBatch As New OracleDataAdapter
        Dim dsChkBatch As New DataSet
        Dim sortExpression As String = ""
        Dim ChkbatchSplitList As New System.Collections.Generic.List(Of ChkbatchSplit)
        Dim l_ChkBatchSplitlist As New ChkbatchSplit
        con.ConnectionString = l_ConnString.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim ErrMsg As New OracleParameter
        sortExpression = " ORDER BY " & If(sortExp = String.Empty, " EffDate ", sortExp) & ", ChkRegID "

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ChkBatchSplitlist = New ChkbatchSplit
            l_ChkBatchSplitlist.ErrMsg = "Session Expired"
            ChkbatchSplitList.Add(l_ChkBatchSplitlist)
            Return ChkbatchSplitList
        End If




        Try
            Dim query As String = " SELECT " & _
                                        " q.* " & _
                                  " FROM ( " & _
                                            " SELECT " & _
                                                   " cr.chk_reg_id		            ChkRegID " & _
                                                   " , pln.effective_date           EffDate" & _
                                                   " , pln.termination_date         TermDate" & _
                                                   " , SUM(crpd.amount)             Amount " & _
                                           " FROM " & _
                                                   " check_register  cr " & _
                                                   " JOIN check_reg_payment_details          crpd       ON (crpd.chk_reg_id = cr.chk_reg_id) " & _
                                                   " JOIN plan_participants                  pp         ON (pp.pln_prt_id = crpd.pln_prt_id) " & _
                                                   " JOIN plans                              pln        ON (pln.pln_id = pp.pln_id) " & _
                                                   " JOIN plan_types                         pt         ON (pt.pln_typ_id = pln.pln_typ_id ) " & _
                                           " WHERE " & _
                                                   " cr.chk_bat_id = " & ChkBatID & _
                                                   " AND pt.pln_typ_code = 'FLEX' " & _
                                                   " AND crpd.grp_id = " & GrpID & _
                                          " GROUP BY " & _
                                                   " cr.chk_reg_id " & _
                                                   " ,pln.effective_date " & _
                                                   " , pln.termination_date " & _
                            " ) q WHERE 1 = 1 " & sortExpression


            cmd = New OracleCommand(query, con)
            daChkBatch.SelectCommand = cmd
            daChkBatch.Fill(dsChkBatch)
            For Each dr As DataRow In dsChkBatch.Tables(0).Rows
                l_ChkBatchSplitlist = New ChkbatchSplit
                l_ChkBatchSplitlist.EffDate = Format(dr("EffDate"), "MM-dd-yyyy")
                l_ChkBatchSplitlist.TermDate = Format(dr("TermDate"), "MM-dd-yyyy")
                l_ChkBatchSplitlist.Amount = dr("Amount").ToString
                l_ChkBatchSplitlist.ErrMsg = "SUCCESS"
                ChkbatchSplitList.Add(l_ChkBatchSplitlist)
            Next

        Catch ex As Exception
            l_ChkBatchSplitlist = New ChkbatchSplit
            l_ChkBatchSplitlist.ErrMsg = ex.Message.ToString.Replace("""", "")
            ChkbatchSplitList.Add(l_ChkBatchSplitlist)
        Finally
            dsChkBatch.Clear()
            daChkBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ChkbatchSplitList
    End Function

    Public Class ChkbatchSplit
        Private _EffDate As String
        Private _TermDate As String
        Private _Amount As String
        Private _ErrMsg As String

        Public Property EffDate As String
            Get
                Return _EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property

        Public Property TermDate As String
            Get
                Return _TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property


        Public Property Amount As String
            Get
                Return _Amount
            End Get
            Set(ByVal value As String)
                If Me._Amount <> value Then
                    Me._Amount = value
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
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class





