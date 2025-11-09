''  Who                        When            What
''--------------            ------------      ----------------------
'' Manoj R                  16-Aug-2023       Initial
''
'' Manoj R                  05-Oct-2023       To add the Exception Handling

'========================================================================================================================

Imports System.Collections.Generic
Imports System.Data
Imports System.Data.OracleClient
Imports System.Data.SqlClient
Imports System.Web.Services
Imports Telerik.Web.UI
Partial Class MailRoom_ApproveEFTBatch
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim cmd As New OracleCommand
    Dim l_connString As New ConnString
    Dim newDispensedDate As String
    Dim oldDispensedDate As DateTime
    Dim da As New OracleDataAdapter
    Dim InitialDs, ds As New DataSet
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
            GetApproveEFTpayment()
            lbldes.Visible = False
            rtbDesc.Visible = False
            lblApprBatchName.Visible = False
        End If
    End Sub
    Public Sub GetApproveEFTpayment()
        Try
            con.Open()
            Dim retVal As DateTime = DateAndTime.Now
            Dim Query As String = "SELECT																																				" &
                                      "	ear.eft_appr_req_id                         eft_appr_req_id                                                                                     " &
                                      "	, ear.requested_by                          requested_by                                                                                        " &
                                      "	, ear.request_datetime                      request_datetime                                                                                    " &
                                      "	, ear.comments                              comments                                                                                            " &
                                      "	, cr.chk_reg_id                             chk_reg_id                                                                                          " &
                                      " , br.bnk_acc_code		                    bnk_code                                                                                            " &
                                      "	, pym_pkg.get_chk_grp_num(cr.chk_reg_id)    iss_grp_id                                                                                          " &
                                      "	, aa_bank.bank_name                         iss_bnk_name                                                                                        " &
                                      "	, aa_bank.account_number                    iss_acc_num	                                                                                        " &
                                      "	, cr.amount_chk                             prov_amt                                                                                            " &
                                      "	, ip.payee_tin                              prov_tin                                                                                            " &
                                      "	, ip.first_payee_name                       prov_name                                                                                           " &
                                      "	, aa_prov.bank_name                         prov_bnk_name                                                                                       " &
                                      "	, aa_prov.account_number                    prov_acc_num                                                                                        " &
                                      " , aa_bank.contact_person                    contact_person                                                                                      " &
                                      " , aa_bank.contact_email                     contact_email                                                                                       " &
                                      " , aa_bank.contact_phone_num                 contact_phone_num                                                                                   " &
                                      " , br.bnk_acc_id                             bnk_acc_id                                                                                          " &
                                      " , cr.creation_date                          creation_date                                                                                       " &
                                      "FROM                                                                                                                                             " &
                                      "	check_status                    cs                                                                                                              " &
                                      "	JOIN check_register             cr                      ON              ( cs.chk_status_id = cr.chk_status_id AND cr.instrument_type = 'EFT' )  " &
                                      "	JOIN eft_approval_request       ear             ON      ( cr.eft_appr_req_id = ear.eft_appr_req_id )                                            " &
                                      "	JOIN ach_agreements             aa_bank         ON              ( cr.bnk_acc_id = aa_bank.bnk_acc_id )                                          " &
                                      "	JOIN irs_payee_providers        ipp                     ON              ( cr.pty_id = ipp.pty_id )                                              " &
                                      "	JOIN irs_payees                 ip                      ON              ( ipp.irs_payee_id = ip.irs_payee_id AND ip.irs_year=0 )                " &
                                      "	JOIN ach_agreements             aa_prov         ON              ( ip.irs_payee_id = aa_prov.irs_payee_id )                                      " &
                                      "	JOIN bank_accounts              br                      ON              ( aa_bank.bnk_acc_id = br.bnk_acc_id )                                  " &
                                      "WHERE                                                                                                                                              " &
                                      "	cs.chk_status = 'REQUESTED'                                                                                                                     " &
                                      "	AND  TRUNC(SYSDATE) BETWEEN aa_bank.effective_date AND NVL(aa_bank.termination_date, TRUNC(SYSDATE))                                            " &
                                      "	AND  TRUNC(SYSDATE) BETWEEN aa_prov.effective_date AND NVL(aa_prov.termination_date, TRUNC(SYSDATE))                                            " &
                                      "ORDER BY																																			" &
                                      "	iss_grp_id                                                                                                                                      " &
                                      "	, prov_amt DESC                                                                                                                                 " &
                                      "	, chk_reg_id                                                                                                                                    "

            cmd = New OracleCommand(Query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            rgApproveEFTBatch.DataSource = ds
            dt = ds.Tables(0)
            For Each dtRow As DataRow In dt.Rows

                If dt.Rows.Count > 0 Then
                    sum = sum + dtRow("prov_amt").ToString()

                End If
            Next
            lblAllEFTAmount.Text = sum.ToString("C2")
            totalSum = 0
            rgApproveEFTBatch.DataBind()
        Catch ex As Exception
            ramEFTBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Protected Sub btnEFTBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnEFTBatch.Click
        rbApproveConvert.Visible = False
        rbApproveCancel.Visible = False
        rbApproveEFT.Visible = True
        rbConvertCheck.Enabled = True
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = False
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Display = False
        rgApproveEFTBatch.Rebind()
        GetApproveEFTpayment()
    End Sub
    Protected Sub btnEFTUndoBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnEFTUndoBatch.Click
        rbConvertCheck.Enabled = True
        rbApproveEFT.Enabled = True
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = False
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Display = False
        rgApproveEFTBatch.Rebind()
        GetApproveEFTpayment()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetApproveEFTpaymentDetails(ByVal chk_reg_id As String) As Generic.List(Of EFTDetails)
        Dim l_connString As New ConnString
        Dim con As New OracleConnection(l_connString.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim daClmDtl As New OracleDataAdapter
        Dim dsClmDtl As New DataSet()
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
            daClmDtl.Fill(dsClmDtl)
            For Each drClmDtl As DataRow In dsClmDtl.Tables(0).Rows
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

    Protected Sub rbConvertCheck_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbConvertCheck.Click
        rbConvertCheck.Visible = False
        rbConvert.Visible = True
        rbCancel.Visible = True
        lbldes.Visible = True
        rtbDesc.Visible = True
        lblApprBatchName.Visible = True
        rbApproveEFT.Enabled = False
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = True
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Display = True
        rgApproveEFTBatch.Rebind()
        GetApproveEFTpayment()
    End Sub

    Protected Sub rbApprovedEFT_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbApproveEFT.Click
        rbApproveEFT.Visible = False
        rbApproveConvert.Visible = True
        rbApproveCancel.Visible = True
        rbConvertCheck.Enabled = False
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = True
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Display = True
        rgApproveEFTBatch.Rebind()
        GetApproveEFTpayment()
    End Sub
    Protected Sub rbApprovedCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbApproveCancel.Click
        rbApproveConvert.Visible = False
        rbApproveCancel.Visible = False
        rbApproveEFT.Visible = True
        rbConvertCheck.Enabled = True
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = False
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Display = False
        rgApproveEFTBatch.Rebind()
        GetApproveEFTpayment()
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        rbConvert.Visible = False
        rbCancel.Visible = False
        rbConvertCheck.Visible = True
        lbldes.Visible = False
        rtbDesc.Visible = False
        lblApprBatchName.Visible = False
        rbApproveEFT.Enabled = True
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Visible = False
        rgApproveEFTBatch.MasterTableView.Columns.FindByUniqueName("selColumn").Display = False
        rgApproveEFTBatch.Rebind()
        GetApproveEFTpayment()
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
        Dim rgEFT = rgApproveEFTBatch.MasterTableView
        Dim ckrgId As String = ""
        For Each item As GridDataItem In rgApproveEFTBatch.SelectedItems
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
                rgApproveEFTBatch.Rebind()
                GetApproveEFTpayment()
                RadAjaxManager.GetCurrent(Me).Alert("Successfully convert to check payments with the BatchId# " & batch & ".")
            End If
        Else
            GetApproveEFTpayment()
            If ckrgId Is Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert("Please select atleast one EFT Payment.")
            Else
                RadAjaxManager.GetCurrent(Me).Alert("Please enter the Description.")
            End If
        End If
    End Sub

    Protected Sub rgApproveEFTBatch_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgApproveEFTBatch.PreRender
        Dim radGrid As RadGrid = DirectCast(FindControl("rgApproveEFTBatch"), RadGrid)
        Dim filterExpression As String = radGrid.MasterTableView.FilterExpression
        filterExpression += " AND SUM(prov_amt) > 100"
        radGrid.MasterTableView.FilterExpression = filterExpression
        totalSum = 0
        radGrid.MasterTableView.Rebind()
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgApproveEFTBatch.AllowFilteringByColumn Then
                TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgApproveEFTBatch.AllowFilteringByColumn Then
                TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("chk_reg_id").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("chk_reg_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("iss_grp_id").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("iss_grp_id").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("iss_bnk_name").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("iss_bnk_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("iss_acc_num").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("iss_acc_num").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("prov_amt").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("prov_amt").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("prov_tin").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("prov_tin").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("prov_name").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("prov_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("prov_bnk_name").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("prov_bnk_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgApproveEFTBatch.MasterTableView.GetColumn("prov_acc_num").CurrentFilterValue = "" Then
            rgApproveEFTBatch.MasterTableView.GetColumn("prov_acc_num").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub
    Protected Sub rgApproveEFTBatch_ItemDataBound(ByVal sender As Object, ByVal e As GridItemEventArgs) Handles rgApproveEFTBatch.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = CType(e.Item, GridDataItem)
            totalSum += Double.Parse(CType(dataItem.FindControl("lblAmtCharged"), Label).Text)

        End If
        lblamount.Text = totalSum.ToString("C2")
    End Sub
    Protected Sub rgApproveEFTBatch_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgApproveEFTBatch.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgApproveEFTBatch.AllowFilteringByColumn = True
            ClearFilterExpression(rgApproveEFTBatch)
            rgApproveEFTBatch.Rebind()
            GetApproveEFTpayment()
            TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgApproveEFTBatch.AllowFilteringByColumn = False
            rgApproveEFTBatch.Rebind()
            GetApproveEFTpayment()
            TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgApproveEFTBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgApproveEFTBatch.AllowFilteringByColumn = False

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgApproveEFTBatch)
            GetApproveEFTpayment()
            rgApproveEFTBatch.Rebind()

        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Filter" Or e.CommandName = "Sort" Or e.CommandName = "Page" Or e.CommandName = "PageSize" Then
            GetApproveEFTpayment()
            totalSum = 0
            rgApproveEFTBatch.Rebind()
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function SendApproveRequest(ByVal xmlApproveData As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"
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
            Dim tempbuf As Byte() = encoding.GetBytes(xmlApproveData)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            cmd = New OracleCommand("EFT_PKG.MNG_APPROVAL_DETAILS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_APPR_REQ_XML", OracleType.Clob).Value = templob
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function SendUndoRequest(ByVal xmlUndodata As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"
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
            Dim tempbuf As Byte() = encoding.GetBytes(xmlUndodata)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            cmd = New OracleCommand("MNG_UNDO_EFT_REQUEST", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_UNDO_REQ_XML", OracleType.Clob).Value = templob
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
End Class