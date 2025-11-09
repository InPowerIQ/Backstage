''Purpose : Create EFT Batch

''  Who                        When            What
''--------------            ------------      ----------------------
'' MuthuPandi K             26-Oct-2022       Initial
'' 
'' Manoj R                  13-July-2023      Add Total Amount ,Current Listed Amount and Preview Summary    .
''
'' Manoj R                  01-Sep-2023       Add Undo Approval Button and Remove the Preview Summary Button .  
''
'' Manoj R                  28-Nov-2023       Query Changes in GetEFTpayment() .   
'========================================================================================================================
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class MailRoom_CreateEFTBatch
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As New OracleCommand
    Dim l_connString As New ConnString
    Dim newDispensedDate As String
    Dim oldDispensedDate As DateTime
    Dim da As New OracleDataAdapter
    Dim ds As New DataSet
    Dim dt As New DataTable
    Private sum As Double = 0
    Dim totalSum As Double = 0
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Not Page.IsPostBack Then
            GetDate()
            GetEFTpayment()
        End If
        If hfDate.Value = "True" Then
            hfDate.Value = ""
            GetEFTpayment()
        End If
    End Sub
    Public Sub GetDate()
        Try
            con.Open()
            Dim retVal As DateTime = DateAndTime.Now
            Dim Query As String = "SELECT gen_pkg.get_nth_bus_day(TRUNC(SYSDATE),5) FROM DUAL"
            cmd = New OracleCommand(Query, con)
            retVal = cmd.ExecuteScalar
            rdpPaymentDate.SelectedDate = Convert.ToDateTime(retVal)
            rdpPaymentDate.MinDate = Convert.ToDateTime(retVal)
            hfSelDate.Value = Convert.ToDateTime(retVal)
        Catch ex As Exception
            ramEFTBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Public Sub GetEFTpayment()
        Try
            con.Open()
            Dim retVal As DateTime = DateAndTime.Now
            Dim Query As String = "SELECT																																														" &
                                  "	    ip.payee_tin   			                    prov_tin																			" &
                                  "	    , ip.first_payee_name 			            prov_name																			" &
                                  "	    , aa_prov.bank_name                         prov_bnk_name																		" &
                                  "	    , aa_prov.account_number                    prov_acc_num																		" &
                                  "	    , cr.amount_chk                             prov_amt																			" &
                                  "	    , pym_pkg.get_chk_grp_num(cr.chk_reg_id)    iss_grp_id																			" &
                                  "	    , aa_bank.bank_name                         iss_bnk_name																		" &
                                  "     , aa_bank.account_number                    iss_acc_num																			" &
                                  "	    , cr.chk_reg_id				                chk_reg_id																			" &
                                  "     , br.bnk_acc_id                             bnk_acc_id                                                                          " &
                                  "     , ear.appr_req_dtls_id                       appr_req_dtls_id                                                                   " &
                                  "     , ear.approved_date                          approved_date                                                                      " &
                                  "     , ear.approved_by                            approved_by                                                                        " &
                                  "     , cr.creation_date                          creation_date                                                                       " &
                                  "FROM																																    " &
                                  "	    check_status                         cs				    																			" &
                                  "	    JOIN check_register                  cr             ON         ( cs.chk_status_id = cr.chk_status_id AND cr.instrument_type = 'EFT' )	" &
                                  "     LEFT JOIN approved_request_details   ear            ON         ( cr.appr_req_dtls_id = ear.appr_req_dtls_id )                            " &
                                  "	    JOIN ach_agreements                  aa_bank        ON         ( cr.bnk_acc_id = aa_bank.bnk_acc_id )									" &
                                  "	    JOIN irs_payee_providers             ipp            ON         ( cr.pty_id = ipp.pty_id )												" &
                                  "     JOIN irs_payees                      ip             ON         ( ipp.irs_payee_id = ip.irs_payee_id AND ip.irs_year=0 )					" &
                                  "	    JOIN ach_agreements                  aa_prov        ON         ( ip.irs_payee_id = aa_prov.irs_payee_id )                				" &
                                  "	    JOIN bank_accounts                   br             ON         ( aa_bank.bnk_acc_id = br.bnk_acc_id )                                    " &
                                  "WHERE																																" &
                                  "     cs.chk_status = 'APPROVED'																									    " &
                                  "     AND  TRUNC(SYSDATE) BETWEEN aa_bank.effective_date AND NVL(aa_bank.termination_date, TRUNC(SYSDATE))							" &
                                  "     AND  TRUNC(SYSDATE) BETWEEN aa_prov.effective_date AND NVL(aa_prov.termination_date, TRUNC(SYSDATE))							" &
                                  "ORDER BY																															    " &
                                  "	    iss_grp_id																														" &
                                  "	    , prov_amt DESC																													" &
                                  "	    , chk_reg_id																													"
            cmd = New OracleCommand(Query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            rgEFTPayments.DataSource = ds
            dt = ds.Tables(0)
            For Each dtRow As DataRow In dt.Rows

                If dt.Rows.Count > 0 Then
                    sum = sum + dtRow("prov_amt").ToString()

                End If
            Next
            lblAllEFTAmount.Text = sum.ToString("C2")
            totalSum = 0
            rgEFTPayments.DataBind()
        Catch ex As Exception
            ramEFTBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub rdpPaymentDate_SelectedDateChanged(sender As Object, e As Telerik.Web.UI.Calendar.SelectedDateChangedEventArgs)
        Dim Query As String = ""
        Dim oldSelectDate As String = e.OldDate.ToString
        Dim validDate As String = rdpPaymentDate.SelectedDate.ToString
        Dim NewDate As DateTime = DateAndTime.Now
        Dim fmt As String = "dd-MMM-yyyy"
        Dim workDay As String = ""

        If (validDate <> "") Then
            If (oldSelectDate <> "") Then
                oldDispensedDate = Format(e.OldDate, "MM-dd-yyyy")
            Else
                oldDispensedDate = Format(e.NewDate, "MM-dd-yyyy")
            End If
            NewDate = e.NewDate
            newDispensedDate = NewDate.ToString(fmt)
            Try
                con.Open()
                Query = "SELECT flex_pkg.is_business_day('" & newDispensedDate & "') FROM DUAL"
                cmd = New OracleCommand(Query, con)
                workDay = cmd.ExecuteScalar
                If (workDay = "FALSE") Then
                    RadAjaxManager.GetCurrent(Me).Alert("Please select a business day.")
                    rdpPaymentDate.SelectedDate = Convert.ToDateTime(oldDispensedDate)
                    con.Close()
                    GetDate()
                End If
            Catch ex As Exception
                ramEFTBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                If CBool(con.State) Then
                    cmd.Dispose()
                    con.Close()
                End If
            End Try
        End If
        GetEFTpayment()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEFTPaymentDetails(ByVal chk_reg_id As String) As Generic.List(Of EFTDetails)
        Dim l_connString As New ConnString
        Dim con As New OracleConnection(l_connString.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim daClmDtl As New OracleDataAdapter
        Dim dscheckrgdetail As New DataSet()
        Dim EFTDetails As New System.Collections.Generic.List(Of EFTDetails)
        Dim l_clm_det As New EFTDetails
        Try
            query = " SELECT                                                                                                                                                 " &
                    "       crpd.chk_reg_id                                                                                                                     chk_reg_id   " &
                    "       , ch.claim_ref                                                                                                                      claim_ref    " &
                    "       , SUM(cd.amount_paid)                                                   	                                                        amount       " &
                    "       , p.first_name || NVL2(p.middle_initial, ' ' || p.middle_initial, NULL) || ' ' || p.name || NVL2(p.suffix, ' ' || p.suffix, NULL)   pat_name     " &
                    "       , p.member_id                                                                                                                       member_id    " &
                    " FROM                                                                                                                                                   " &
                    "       check_reg_payment_details crpd                                                                                                                   " &
                    "       JOIN claim_details        cd    ON ( cd.clm_det_id = crpd.clm_det_id )                                                                           " &
                    "       JOIN claim_hdrs           ch    ON ( ch.clm_hdr_id = cd.clm_hdr_id )                                                                             " &
                    "       LEFT JOIN parties         p     ON ( p.pty_id = cd.patient_pty_id )                                                                              " &
                    " WHERE                                                                                                                                                  " &
                    "       crpd.chk_reg_id = :P_CHK_REG_ID                                                                                                                  " &
                    " GROUP BY                                                                                                                                               " &
                    "       crpd.chk_reg_id                                                                                                                                  " &
                    "       , ch.claim_ref                                                                                                                                   " &
                    "       , p.first_name || NVL2(p.middle_initial, ' ' || p.middle_initial, NULL) || ' ' || p.name || NVL2(p.suffix, ' ' || p.suffix, NULL)                " &
                    "       , p.member_id                                                                                                                                    " &
                    " ORDER BY                                                                                                                                               " &
                    "       amount DESC                                                                                                                                      " &
                    "       , claim_ref                                                                                                                                      "

            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If HttpContext.Current.Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                        cmd = New OracleCommand(query, HttpContext.Current.Session("ConnCreatePaymentBatch"))
                        cmd.Transaction = HttpContext.Current.Session("TransCreatePaymentBatch")
                    Else
                        con.Open()
                        cmd = New OracleCommand(query, con)
                    End If
                End If
            Else
                con.Open()
                cmd = New OracleCommand(query, con)
            End If
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.Number, 10).Value = IIf(chk_reg_id = "", DBNull.Value, chk_reg_id)
            daClmDtl.SelectCommand = cmd
            daClmDtl.Fill(dscheckrgdetail)
            For Each drClmDtl As DataRow In dscheckrgdetail.Tables(0).Rows
                l_clm_det = New EFTDetails
                l_clm_det.ChkRegId = drClmDtl("chk_reg_id").ToString
                l_clm_det.ClaimRef = drClmDtl("claim_ref").ToString
                l_clm_det.AmountPaid = String.Format("{0:n2}", drClmDtl("amount"))
                l_clm_det.PatName = drClmDtl("pat_name").ToString
                l_clm_det.MemberId = drClmDtl("member_id").ToString
                l_clm_det.ErrMsg = "SUCCESS"
                EFTDetails.Add(l_clm_det)
            Next
            If EFTDetails.Count = 0 Then
                l_clm_det = New EFTDetails
                l_clm_det.ErrMsg = "NO RECORD"
                EFTDetails.Add(l_clm_det)
            End If
        Catch ex As Exception
            l_clm_det = New EFTDetails
            l_clm_det.ErrMsg = ex.Message.ToString.Replace("""", "'")
            EFTDetails.Add(l_clm_det)
            If Not HttpContext.Current.Session("ConnCreatePaymentBatch") Is Nothing Then
                If HttpContext.Current.Session("ConnCreatePaymentBatch").ToString = "System.Data.OracleClient.OracleConnection" Then
                    If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                        HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                    End If
                    HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                End If
            End If
        Finally
            cmd.Dispose()
            If con.State = ConnectionState.Open Then
                con.Close()
            End If
        End Try
        Return EFTDetails
    End Function
    Public Class SendEmail
        Private _sender As String
        Private _recipient As String
        Private _subject As String
        Private _msg As String
        Private _errMsg As String
        Public Property sender() As String
            Get
                Return Me._sender
            End Get
            Set(ByVal value As String)
                If Me._sender <> value Then
                    Me._sender = value
                End If
            End Set
        End Property
        Public Property recipient() As String
            Get
                Return Me._recipient
            End Get
            Set(ByVal value As String)
                If Me._recipient <> value Then
                    Me._recipient = value
                End If
            End Set
        End Property
        Public Property subject() As String
            Get
                Return Me._subject
            End Get
            Set(ByVal value As String)
                If Me._subject <> value Then
                    Me._subject = value
                End If
            End Set
        End Property
        Public Property msg() As String
            Get
                Return Me._msg
            End Get
            Set(ByVal value As String)
                If Me._msg <> value Then
                    Me._msg = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class EFTDetails
        Private _chk_reg_id As String
        Private _claim_ref As String
        Private _amount As String
        Private _fid_ssn As String
        Private _dos As String
        Private _pat_name As String
        Private _member_id As String
        Private _errMsg As String

        Public Property ChkRegId() As String
            Get
                Return Me._chk_reg_id
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_id <> value Then
                    Me._chk_reg_id = value
                End If
            End Set
        End Property

        Public Property ClaimRef() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property AmountPaid() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property FidSSN() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If (Me._fid_ssn <> value) Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property


        Public Property Dos() As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If (Me._dos <> value) Then
                    Me._dos = value
                End If
            End Set
        End Property

        Public Property PatName() As String
            Get
                Return Me._pat_name
            End Get
            Set(ByVal value As String)
                If (Me._pat_name <> value) Then
                    Me._pat_name = value
                End If
            End Set
        End Property

        Public Property MemberId() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If (Me._member_id <> value) Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Protected Sub rbUndoRequest_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUndoApprove.Click
        rbUndoApprove.Visible = False
        rbUndo.Visible = True
        rbUndoCancel.Visible = True
        rbCreateEFTBatch.Enabled = False
        rbConvertCheck.Enabled = False
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = True
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Display = True
        rgEFTPayments.Rebind()
        GetEFTpayment()
    End Sub
    Protected Sub rbUndoCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUndoCancel.Click
        rbUndo.Visible = False
        rbUndoCancel.Visible = False
        rbUndoApprove.Visible = True
        rbConvertCheck.Enabled = True
        rbCreateEFTBatch.Enabled = True
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = False
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Display = False
        rgEFTPayments.Rebind()
        GetEFTpayment()
    End Sub
    Protected Sub rbConvertCheck_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbConvertCheck.Click
        rbConvertCheck.Visible = False
        rbConvert.Visible = True
        rbCancel.Visible = True
        rbCreateEFTBatch.Enabled = False
        rbUndoApprove.Enabled = False
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = True
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Display = True
        rgEFTPayments.Rebind()
        GetEFTpayment()
    End Sub
    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        rbConvert.Visible = False
        rbCancel.Visible = False
        rbConvertCheck.Visible = True
        rbCreateEFTBatch.Enabled = True
        rbUndoApprove.Enabled = True
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = False
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Display = False
        rgEFTPayments.Rebind()
        GetEFTpayment()
    End Sub
    Protected Sub rbConvert_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbConvert.Click
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim BatchidMsg As OracleParameter
        Dim result As String = "SUCCESS"
        Dim batch As String = ""
        Dim rgEFT = rgEFTPayments.MasterTableView
        Dim ckrgId As String = ""
        For Each item As GridDataItem In rgEFTPayments.SelectedItems
            If ckrgId = "" Then
                ckrgId = item.GetDataKeyValue("chk_reg_id")
            Else
                ckrgId = ckrgId & "," & item.GetDataKeyValue("chk_reg_id")
            End If

        Next
        If ckrgId <> "" And rtbDesc.Text <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("EFT_PKG.RELEASE_EFT_TO_CHECK", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_CHK_REG_ID_LIST", OracleType.Clob).Value = ckrgId
                cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = rtbDesc.Text
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                BatchidMsg = New OracleParameter("P_CHK_BATCH_ID", OracleType.Number, 10)
                BatchidMsg.Direction = Data.ParameterDirection.InputOutput
                cmd.Parameters.Add(ErrMsg)
                cmd.Parameters.Add(BatchidMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                result = String.Format(ErrMsg.Value)
                BatchidMsg.Value = BatchidMsg.Value.ToString().Trim()
                batch = String.Format(BatchidMsg.Value)
            Catch ex As Exception
                result = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            If result = "SUCCESS" Then
                rtbDesc.Text = ""
                rgEFTPayments.Rebind()
                GetEFTpayment()
                RadAjaxManager.GetCurrent(Me).Alert("Successfully convert to check payments with the BatchId# " & batch & ".")
            End If
        Else
            GetEFTpayment()
            If ckrgId Is Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert("Please select atleast one EFT Payment.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert("Please enter the Description.")
            End If
        End If

    End Sub

    Protected Sub rbCreateEFTBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateEFTBatch.Click
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim BatchidMsg As OracleParameter
        Dim result As String = "SUCCESS"
        Dim batch As String = ""

        If rgEFTPayments.MasterTableView.Items.Count > 0 Then
            Try
                con.Open()
                cmd = New OracleCommand("eft_pkg.CREATE_EFT_BATCH", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_PAID_DATE", OracleType.DateTime).Value = Format(rdpPaymentDate.SelectedDate, "dd-MMM-yyyy")
                cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = rtbDesc.Text
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                BatchidMsg = New OracleParameter("P_ERA_BAT_ID", OracleType.Number, 10)
                BatchidMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.Parameters.Add(BatchidMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                result = String.Format(ErrMsg.Value)
                BatchidMsg.Value = BatchidMsg.Value.ToString().Trim()
                batch = String.Format(BatchidMsg.Value)
                GetEFTpayment()
            Catch ex As Exception
                result = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            If result = "SUCCESS" Then
                hfBatID.Value = batch
                rtbDesc.Text = ""
                rgEFTPayments.Rebind()
                RadAjaxManager.GetCurrent(Me).Alert("SUCCESSFULLY CREATED A BATCH#" & batch & ".")
                ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "Redirect Script", "OpenWindow();", True)
            End If
        End If
    End Sub

    Protected Sub rgEFTPayments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEFTPayments.PreRender
        Dim radGrid As RadGrid = DirectCast(FindControl("rgEFTPayments"), RadGrid)
        Dim filterExpression As String = radGrid.MasterTableView.FilterExpression
        radGrid.MasterTableView.FilterExpression = filterExpression
        totalSum = 0
        radGrid.MasterTableView.Rebind()
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgEFTPayments.AllowFilteringByColumn Then
                TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgEFTPayments.AllowFilteringByColumn Then
                TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        If rgEFTPayments.MasterTableView.GetColumn("chk_reg_id").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("chk_reg_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("iss_grp_id").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("iss_grp_id").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("iss_bnk_name").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("iss_bnk_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("iss_acc_num").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("iss_acc_num").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("prov_amt").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("prov_amt").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("prov_tin").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("prov_tin").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("prov_name").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("prov_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("prov_bnk_name").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("prov_bnk_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("prov_acc_num").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("prov_acc_num").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub
    Protected Sub rgEFTPayments_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgEFTPayments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = CType(e.Item, GridDataItem)
            totalSum += Double.Parse(CType(dataItem.FindControl("lblAmtCharged"), Label).Text)
        End If
        lblAmount.Text = totalSum.ToString("C2")
    End Sub
    Protected Sub rgEFTPayments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEFTPayments.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgEFTPayments.AllowFilteringByColumn = True
            ClearFilterExpression(rgEFTPayments)
            rgEFTPayments.Rebind()
            GetEFTpayment()
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgEFTPayments.AllowFilteringByColumn = False
            rgEFTPayments.Rebind()
            GetEFTpayment()
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgEFTPayments.AllowFilteringByColumn = False

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEFTPayments)
            rgEFTPayments.Rebind()
            GetEFTpayment()

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Or e.CommandName = "Page" Or e.CommandName = "PageSize" Then
            totalSum = 0
            rgEFTPayments.Rebind()
            GetEFTpayment()
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RoutingCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RoutingCol Is GridTemplateColumn Then
                Dim RoutingTemp As GridTemplateColumn = TryCast(RoutingCol, GridTemplateColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
            If TypeOf RoutingCol Is GridBoundColumn Then
                Dim RoutingTemp As GridBoundColumn = TryCast(RoutingCol, GridBoundColumn)
                RoutingTemp.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub rbUndo_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUndo.Click
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim BatchidMsg As OracleParameter
        Dim result As String = "SUCCESS"
        Dim rgEFT = rgEFTPayments.MasterTableView
        Dim ckrgId As String = ""
        For Each item As GridDataItem In rgEFTPayments.SelectedItems
            If ckrgId = "" Then
                ckrgId = item.GetDataKeyValue("chk_reg_id")
            Else
                ckrgId = ckrgId & "," & item.GetDataKeyValue("chk_reg_id")
            End If

        Next
        If ckrgId <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("EFT_PKG.MNG_UNDO_APPROVED", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_CHK_REG_ID_LIST", OracleType.Clob).Value = ckrgId
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                result = String.Format(ErrMsg.Value)
            Catch ex As Exception
                result = ex.Message.ToString.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            RadAjaxManager.GetCurrent(Me).Alert("Undo Successfully.")
        Else
            If ckrgId Is Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert("Please select atleast one EFT Payment.")
            End If
        End If
        rbUndo.Visible = False
        rbUndoCancel.Visible = False
        rbUndoApprove.Visible = True
        rbConvertCheck.Enabled = True
        rbCreateEFTBatch.Enabled = True
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = False
        rgEFTPayments.MasterTableView.Columns.FindByUniqueName("selColumn").Display = False
        rgEFTPayments.Rebind()
        GetEFTpayment()
    End Sub
End Class
