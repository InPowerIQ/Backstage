' ======================================================================================
''  Who                    When                What  
'' ----------            -----------           -------
''  Sowndarya AN          05-Apr-2017          Initial
''  
''  Ramsekar.K            09-Jan-2019          Restrict F4, F6 for ViewCobraAdjustments and fixed sorting issue in Last Name coulmn.
''
''  Ramsekar.K            20-Jan-2020          For Member ID changes.    
''
''  Remalin               02-Apr-2020          Change the datatype for oracle parameter from varchar to char for oracle migration
'=======================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Web.Services.Protocols
Imports System.Collections.Generic
Imports System.Web.Services


Partial Class Cobra_CobraAdjustment
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim CobraAdjustmentsClientkey As String
    Shared query As Object

    Protected Sub Page_Load(ByVal Sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Request("context") = "View" Then
            hfReqContext.Value = Request("Context")
            rgCobraAdjustmentsClient.MasterTableView.Columns.FindByUniqueName("CobraAdjustClientDelCmdClmn").Visible = False
            rgCobraAdjustmentsClient.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''===================== To Bind the record in Cobra Adjustments - Begin  ======================''
    '' Changed By Ramsekar K on 20-Jan-2020 - For Member ID changes.
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCobraAdjustments(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CobraCoding)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CobraCoding As New System.Collections.Generic.List(Of CobraCoding)
        Dim l_CobraCoding As New CobraCoding
        Dim ErrMsg As New OracleParameter, l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty, filterExpVal As String
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CobraCoding.ErrMsg = "Session Expired"
            CobraCoding.Add(l_CobraCoding)
            Return CobraCoding
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)


        For Each expression As GridFilterExpression In filterExpression
            If expression.FieldName = "bill_period" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "LastName" Then
                expression.FieldName = "name"
            End If

            If expression.FieldName = "memo" Then
                expression.FieldName = "UPPER(" + expression.FieldName + ")"
            End If

            filterExpVal = wsAccount.GetFilterExpression(expression)
            If filterExpVal <> "" Then
                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal.ToUpper
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If

        Next

        If sortExpression <> "" Then
            If sortExpression.Contains("LastName") Then
                sortExpression = sortExpression.Replace("LastName", "name")
            End If
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "fid_ssn", sortExpression) & ", cbr_rec_adj_id "

        Try
            query = " SELECT * " &
                        "  FROM (  " &
                                    "  SELECT    q.*  " &
                                            "  , Count(*) OVER() CobraAdjustmentsClientRowCount   " &
                                            "  , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                    "  FROM (  " &
                                                "  SELECT  " &
                                                        " cbr_rec_adj_id " &
                                                        "  , p.fid_ssn " &
                                                        "  , p.member_id " &
                                                        "  , cra.bill_period " &
                                                        "  , cra.billed_amount " &
                                                        "  , cra.received_amount " &
                                                        "  , p.first_name " &
                                                        "  , p.name " &
                                                        "  , cra.memo " &
                                                        "  , p.pty_id " &
                                                "  FROM  " &
                                                        " COBRA_RECON_ADJUSTMENTS cra" &
                                                        " JOIN parties p ON (p.pty_id = cra.pty_id ) " &
                                        "  ) " &
                                    "  q WHERE 1=1  " & l_filterExp.ToUpper &
                            "  ) " &
                    " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_CobraCoding = New CobraCoding
                l_CobraCoding.cbr_rec_adj_id = dr("cbr_rec_adj_id").ToString
                l_CobraCoding.fid_ssn = dr("fid_ssn").ToString
                If dr("member_id").ToString <> "" Then
                    l_CobraCoding.member_id = dr("member_id").ToString
                Else
                    l_CobraCoding.member_id = " "
                End If
                If dr("bill_period").ToString <> "" Then
                    l_CobraCoding.bill_period = Format(dr("bill_period"), "MM-dd-yyyy")
                End If
                If dr("billed_amount").ToString <> "" Then
                    l_CobraCoding.billed_amount = dr("billed_amount")
                End If
                If dr("received_amount").ToString <> "" Then
                    l_CobraCoding.received_amount = dr("received_amount")
                End If
                l_CobraCoding.first_name = dr("first_name").ToString
                l_CobraCoding.LastName = dr("name").ToString
                l_CobraCoding.memo = dr("memo").ToString
                l_CobraCoding.pty_id = dr("pty_id").ToString
                l_CobraCoding.CobraAdjustmentsClientRowCount = dr("CobraAdjustmentsClientRowCount").ToString
                l_CobraCoding.ErrMsg = "SUCCESS"
                CobraCoding.Add(l_CobraCoding)
            Next

        Catch ex As Exception
            l_CobraCoding = New CobraCoding
            l_CobraCoding.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CobraCoding.Add(l_CobraCoding)

        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CobraCoding

    End Function

    Public Class CobraCoding
        Private _cbr_rec_adj_id As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _bill_period As String
        Private _billed_amount As String
        Private _received_amount As String
        Private _first_name As String
        Private _lastName As String
        Private _memo As String
        Private _pty_id As String
        Private _CobraAdjustmentsClientRowCount As Integer
        Private _ErrMsg As String
        Private _Adjust_Id As String

        Public Property cbr_rec_adj_id As String
            Get
                Return _cbr_rec_adj_id
            End Get
            Set(ByVal value As String)
                If Me._cbr_rec_adj_id <> value Then
                    Me._cbr_rec_adj_id = value
                End If
            End Set
        End Property
        Public Property fid_ssn As String
            Get
                Return _fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id As String
            Get
                Return _member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property bill_period As String
            Get
                Return _bill_period
            End Get
            Set(ByVal value As String)
                If Me._bill_period <> value Then
                    Me._bill_period = value
                End If
            End Set
        End Property

        Public Property billed_amount As String
            Get
                Return _billed_amount
            End Get
            Set(ByVal value As String)
                If Me._billed_amount <> value Then
                    Me._billed_amount = value
                End If
            End Set
        End Property

        Public Property received_amount As String
            Get
                Return _received_amount
            End Get
            Set(ByVal value As String)
                If Me._received_amount <> value Then
                    Me._received_amount = value
                End If
            End Set
        End Property

        Public Property first_name As String
            Get
                Return _first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property LastName As String
            Get
                Return _lastName
            End Get
            Set(ByVal value As String)
                If Me._lastName <> value Then
                    Me._lastName = value
                End If
            End Set
        End Property

        Public Property memo As String
            Get
                Return _memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property pty_id As String
            Get
                Return _pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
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

        Public Property CobraAdjustmentsClientRowCount() As Integer
            Get
                Return Me._CobraAdjustmentsClientRowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._CobraAdjustmentsClientRowCount <> value) Then
                    Me._CobraAdjustmentsClientRowCount = value
                End If
            End Set
        End Property

        Public Property Adjust_Id As String
            Get
                Return Me._Adjust_Id
            End Get
            Set(ByVal value As String)
                If Me._Adjust_Id <> value Then
                    Me._Adjust_Id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageCobraAdjustmentsXML(ByVal CobraAdjustmentsXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim Adjust_Id As New OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS|"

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
            Dim tempbuf As Byte() = encoding.GetBytes(CobraAdjustmentsXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " & _
                     " FOR cobra_adjust IN " & _
                                              " ( " & _
                                                      " SELECT " & _
                                                              " TRIM(EXTRACTVALUE(VALUE(X),'/COBRA_ADJUST/CBR_REC_ADJ_ID'))	                                     cbr_rec_adj_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'/COBRA_ADJUST/PTY_ID'))	                                         pty_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'/COBRA_ADJUST/BILL_PERIOD'))	                                     bill_period " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'/COBRA_ADJUST/BILLED_AMOUNT'))		                             billed_amount" & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'/COBRA_ADJUST/RECEIVED_AMOUNT'))	                                 received_amount " & _
                                                              " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X), '/COBRA_ADJUST/MEMO')))		     memo " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'/COBRA_ADJUST/OP_MODE'))		                                     op_mode " & _
                                                      " FROM " & _
                                                          " TABLE(XMLSequence(XMLTYPE(:P_COBRA_ADJUST_XML).extract('/COBRA_ADJUSTMENTS/COBRA_ADJUST'))) X " & _
                                                  " ) " & _
                                              " LOOP " & _
                                                  " IF cobra_adjust.op_mode = 'INSERT' THEN " & _
                                                          " INSERT INTO  " & _
                                                              " cobra_recon_adjustments " & _
                                                                  " ( " & _
                                                                      "  pty_id " & _
                                                                      " , bill_period " & _
                                                                      " , billed_amount " & _
                                                                      " , received_amount " & _
                                                                      " , memo " & _
                                                                  " ) " & _
                                                           " VALUES ( " & _
                                                                      " cobra_adjust.pty_id " & _
                                                                      " , cobra_adjust.bill_period " & _
                                                                      " , cobra_adjust.billed_amount " & _
                                                                      " , cobra_adjust.received_amount " & _
                                                                      " , cobra_adjust.memo " & _
                                                                  " )  " & _
                                                          " RETURNING " & _
                                                                    " cbr_rec_adj_id " & _
                                                          " INTO " & _
                                                                    " :P_CBR_REC_ADJ_ID ; " & _
                                                  " ELSIF cobra_adjust.op_mode = 'UPDATE' THEN " & _
                                                      " UPDATE " & _
                                                              " cobra_recon_adjustments " & _
                                                      " SET " & _
                                                              " pty_id                     = cobra_adjust.pty_id " & _
                                                              " , bill_period              = cobra_adjust.bill_period " & _
                                                              " , billed_amount            = cobra_adjust.billed_amount " & _
                                                              " , received_amount          = cobra_adjust.received_amount " & _
                                                              " , memo                     = cobra_adjust.memo " & _
                                                      " WHERE " & _
                                                             " cbr_rec_adj_id = cobra_adjust.cbr_rec_adj_id ; " & _
                                                      " :P_CBR_REC_ADJ_ID := cobra_adjust.cbr_rec_adj_id ; " & _
                                                  " ELSIF cobra_adjust.op_mode = 'DELETE' THEN " & _
                                                      " DELETE FROM cobra_recon_adjustments WHERE cbr_rec_adj_id = cobra_adjust.cbr_rec_adj_id ; " & _
                                                       " :P_CBR_REC_ADJ_ID := NULL ; " & _
                                                  " END IF ; " & _
                                              " END LOOP; " & _
                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                      " EXCEPTION " & _
                                          " WHEN OTHERS THEN " & _
                                          " :P_MESSAGE := 'ERROR IN INSERTING/UPDATING/DELETING COBRA_ADJUSTMENTS - '|| SQLERRM ; " & _
                                          " :P_CBR_REC_ADJ_ID := NULL ; " & _
                                          " ROLLBACK; " & _
                                      " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COBRA_ADJUST_XML", OracleType.Clob).Value = templob
            Adjust_Id = New OracleParameter("P_CBR_REC_ADJ_ID", OracleType.Number, 10)
            Adjust_Id.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Adjust_Id)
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
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function DisableButton() As String
        Dim l_count As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim l_OracleConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            query = "SELECT " & _
                            "COUNT(*) " & _
                        " FROM " & _
                             " user_role_privs " & _
                        " WHERE " & _
                            " username = '" & HttpContext.Current.Session("UserName") & "'" & _
                            " AND ( granted_role IN ( 'ECS_COBRA_COUPON_EDIT', 'ECS_SUPER_USER')) "

            cmd = New OracleCommand(query, con)
            l_count = cmd.ExecuteScalar()

            If l_count.ToString > "0" Then
                Return "SUCCESS|ALLOWEDIT"
            Else
                Return "SUCCESS|DONTALLOWEDIT"
            End If

        Catch ex As Exception
            Return "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try


    End Function

    Protected Sub rgCobraAdjustmentsClient_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCobraAdjustmentsClient.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = DirectCast(rgCobraAdjustmentsClient.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("ibaddNewRecordCobraAdjust"), ImageButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lbaddNewRecordCobraAdjust"), LinkButton)
            lnkAddBtn.Text = " "
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("DescSaveChanges"), ImageButton).Visible = False
            Dim lnkSaveBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkDescSaveChanges"), LinkButton)
            lnkSaveBtn.Text = " "
            lnkSaveBtn.OnClientClick = "return false"
            lnkSaveBtn.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("DescCancelChanges"), ImageButton).Visible = False
            Dim lnkCancelBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkDescCancelChanges"), LinkButton)
            lnkCancelBtn.Text = " "
            lnkCancelBtn.OnClientClick = "return false"
            lnkCancelBtn.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False
        End If
    End Sub
End Class

