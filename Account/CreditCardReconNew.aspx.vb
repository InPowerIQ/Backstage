'================================================================================================================================
' Purpose : To reconcile credit card payments.

'   Who             When           What
'' --------        -------        -------
''  Karthik         04-Nov-15       Intial
''
''  Karthik         05-Jul-16       Revisit.
''
''  Priyanka        30-Aug-17       Client Side Conversion.
''
'' GnanaJothi S     26-Dec-19       Rdf to Telerik Report Conversion. Changed report calling path via new web service.
''
'' K. Jusmitha      31-Mar-20       Cloud Migration - Changed Varchar as char with size 2000 in ManageChkRegister
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports ReportsWS
Partial Class Account_CreditCardReconNew
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientBlur = "rcbBankAcc_OnClientBlur"
        rcbBankAcc.OnClientDropDownOpening = "rcbBankAcc_OnClientDropDownOpening"
        rcbBankAcc.TabIndex = 1
        Dim hfReconFlag As HiddenField = TryCast(ucBankAccForGrid.FindControl("hfReconFlag"), HiddenField)
        Dim hfAccType As HiddenField = TryCast(ucBankAccForGrid.FindControl("hfAccType"), HiddenField)
        hfReconFlag.Value = "Y"
        hfAccType.Value = "CREDIT_CARD"
        If Not Page.IsPostBack Then
            rdpDateFrom.SelectedDate = Date.Today
            rdpDateTo.SelectedDate = Date.Today
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetChkRegister(ByVal hfBnkAccId As String, ByVal rdpDateFrom As String, ByVal rdpDateTo As String, ByVal rcbReconType As String, ByVal PageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CreditCardRecon)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim where As String = ""
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CreditCardRecon As New System.Collections.Generic.List(Of CreditCardRecon)
        Dim l_CreditCardRecon As New CreditCardRecon
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CreditCardRecon.ErrMsg = "Session Expired"
            CreditCardRecon.Add(l_CreditCardRecon)
            Return CreditCardRecon
        End If

        fromRecNo = (PageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "chk_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "reconciliation_date" Then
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

        l_sortExpression = "ORDER BY " & If(sortExp = String.Empty, "q.chk_number", sortExp) & ", q.chk_reg_id "

        If hfBnkAccId <> "" And rdpDateFrom.ToString <> "" And rdpDateTo.ToString <> "" And rcbReconType.ToString <> "" Then
            If rcbReconType = "CLEARED" Then
                where = " AND cr.reconciliation_date IS NOT NULL " &
                        " AND cr.reconciliation_date BETWEEN '" & rdpDateFrom & "' AND '" & rdpDateTo & "'"
            ElseIf rcbReconType = "OUTSTANDING" Then
                where = " AND cr.reconciliation_date IS NULL " &
                        " AND cr.chk_date BETWEEN '" & rdpDateFrom & "' AND '" & rdpDateTo & "'"
            ElseIf rcbReconType = "VOID" Then
                where = " AND cr.chk_void_date IS NOT NULL " &
                        " AND cr.chk_void_date BETWEEN '" & rdpDateFrom & "' AND '" & rdpDateTo & "'"
            Else
                where = " AND cr.chk_date BETWEEN '" & rdpDateFrom & "' AND '" & rdpDateTo & "'"
            End If
        End If

        Try
            query = " SELECT * FROM ( " &
                                " SELECT " &
                                  " q.* " &
                                  " , Count(*) OVER() ClientRowCount  " &
                                  "  , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                       " FROM ( " &
                                                " SELECT " &
                                                                " cr.chk_reg_id " &
                                                                " ,cr.chk_date " &
                                                                " ,NVL(cr.amount_chk, 0)  check_amount " &
                                                                " ,cr.memo " &
                                                                " ,cr.reconciliation_date " &
                                                                " ,cr.chk_number " &
                                                                " ,p.fid_ssn " &
                                                                " ,p.name " &
                                                                " ,p.first_name " &
                                                    " FROM " &
                                                                " check_register cr " &
                                                                " JOIN parties p ON(p.pty_id=cr.pty_id) " &
                                                                " JOIN check_status cs ON (cs.chk_status_id=cr.chk_status_id AND cs.chk_status='PRINTED' ) " &
                                                    " WHERE " &
                                                                " cr.bnk_acc_id = " & hfBnkAccId &
                                                                " AND cr.chk_reg_type = 'PAYMENT'" & where &
                                                    " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                                    "  ) " &
                                                " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_CreditCardRecon = New CreditCardRecon
                l_CreditCardRecon.chk_reg_id = dr("chk_reg_id").ToString
                l_CreditCardRecon.chk_date = Format(dr("chk_date"), "MM-dd-yyyy")
                l_CreditCardRecon.check_amount = String.Format("{0:n2}", dr("check_amount"))
                l_CreditCardRecon.memo = dr("memo").ToString
                If dr("reconciliation_date").ToString <> "" Then
                    l_CreditCardRecon.reconciliation_date = Format(dr("reconciliation_date"), "MM-dd-yyyy")
                Else
                    l_CreditCardRecon.reconciliation_date = " "
                End If
                l_CreditCardRecon.fid_ssn = dr("fid_ssn").ToString
                l_CreditCardRecon.name = dr("name").ToString
                l_CreditCardRecon.first_name = dr("first_name").ToString
                l_CreditCardRecon.ClientRowCount = dr("ClientRowCount").ToString
                l_CreditCardRecon.ErrMsg = "SUCCESS"
                CreditCardRecon.Add(l_CreditCardRecon)
            Next
        Catch ex As Exception
            l_CreditCardRecon = New CreditCardRecon
            l_CreditCardRecon.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CreditCardRecon.Add(l_CreditCardRecon)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CreditCardRecon
    End Function
    Public Class CreditCardRecon
        Private _chk_reg_id As String
        Private _chk_date As String
        Private _check_amount As String
        Private _memo As String
        Private _reconciliation_date As String
        Private _fid_ssn As String
        Private _name As String
        Private _first_name As String
        Private _ErrMsg As String
        Private _ClientRowCount As String

        Public Property chk_reg_id As String
            Get
                Return Me._chk_reg_id
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_id <> value Then
                    Me._chk_reg_id = value
                End If
            End Set
        End Property
        Public Property check_amount As String
            Get
                Return Me._check_amount
            End Get
            Set(ByVal value As String)
                If Me._check_amount <> value Then
                    Me._check_amount = value
                End If
            End Set
        End Property
        Public Property chk_date As String
            Get
                Return Me._chk_date
            End Get
            Set(ByVal value As String)
                If Me._chk_date <> value Then
                    Me._chk_date = value
                End If
            End Set
        End Property
        Public Property memo As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property
        Public Property reconciliation_date As String
            Get
                Return Me._reconciliation_date
            End Get
            Set(ByVal value As String)
                If Me._reconciliation_date <> value Then
                    Me._reconciliation_date = value
                End If
            End Set
        End Property
        Public Property fid_ssn As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property first_name As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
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

        Public Property ClientRowCount As String
            Get
                Return Me._ClientRowCount
            End Get
            Set(ByVal value As String)
                If Me._ClientRowCount <> value Then
                    Me._ClientRowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageChkRegister(ByVal ChkRegisterXML As String) As String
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
            Dim tempbuf As Byte() = encoding.GetBytes(ChkRegisterXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " &
                             " FOR rec IN ( " &
                                              " SELECT " &
                                                       " TRIM(EXTRACTVALUE(VALUE(X), 'chk_rec/chk_reg_id'))		            chk_reg_id " &
                                                       ", TRIM(EXTRACTVALUE(VALUE(X), 'chk_rec/reconciliation_date'))	    reconciliation_date " &
                                                " FROM " &
                                                        " TABLE(XMLSEQUENCE(XMLTYPE(:P_CHK_REG_XML).EXTRACT('chk_reg/chk_rec'))) X " &
                                            " ) " &
                                                 " LOOP " &
                                                        " UPDATE " &
                                                                        " check_register " &
                                                        " SET " &
                                                                        " reconciliation_date = rec.reconciliation_date " &
                                                        " WHERE " &
                                                                        " chk_reg_id = rec.chk_reg_id ; " &
                                                 " END LOOP ; " &
                                                         " :P_MESSAGE := 'SUCCESS' ; " &
                                                 " Exception " &
                                                         " WHEN OTHERS THEN " &
                                                              " :P_MESSAGE := 'ERROR IN CHECK REGISTER ' || SQLERRM ; " &
                                                              " ROLLBACK ;" &
                                                " END ;"
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CHK_REG_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
    ''Added by GnanaJothi S on 26-Dec-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCreditCardReconReport(ByVal ParamList As String, ByVal reportformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CreditCardReconciliation", ParamList, reportformat)
        Return OutFileName
    End Function
End Class
