'' Purpose:       To View EFT batch
''  Who               When             What
'' --------          ---------       -------------- 
'' MuthuPandi K      26-Oct-2022     Initial
''
'' Kasi Priyanka V   21-JUN-2023     Changed the query in sdsViewEFTBatch to restrict db_cr_type as 'DB'(Debit).
''==============================================================================================================
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports Telerik.Web.UI

Partial Class MailRoom_QueryEFTBatch
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection(ConfigurationManager.ConnectionStrings("MyConnStr").ConnectionString)
    Dim l_connString As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_connString.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rwDetails.VisibleOnPageLoad = False
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEFTDetails(ByVal chk_reg_id As String) As Generic.List(Of EFTDetails)
        Dim l_connString As New ConnString
        Dim con As New OracleConnection(l_connString.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim daClmDtl As New OracleDataAdapter
        Dim dsClmDtl As New DataSet()
        Dim EFTDetails As New System.Collections.Generic.List(Of EFTDetails)
        Dim l_clm_det As New EFTDetails
        Try
            query = " SELECT                                                                                                                                                   " &
                    "       crpd.chk_reg_id                                                                                                                    chk_reg_id      " &
                    "       , ch.claim_ref                                                                                                                     claim_ref       " &
                    "       , SUM(cd.amount_paid)                                                   	                                                       amount          " &
                    "       , p.first_name || NVL2(p.middle_initial, ' ' || p.middle_initial, NULL) || ' ' || p.name || NVL2(p.suffix, ' ' || p.suffix, NULL)  pat_name        " &
                    "       , p.member_id                                                                                                                      member_id       " &
                    " FROM                                                                                                                                                     " &
                    "       check_reg_payment_details   crpd                                                                                                                   " &
                    "       JOIN claim_details          cd       ON ( cd.clm_det_id = crpd.clm_det_id )                                                                        " &
                    "       JOIN claim_hdrs             ch       ON ( ch.clm_hdr_id = cd.clm_hdr_id )                                                                          " &
                    "       LEFT JOIN parties           p        ON ( p.pty_id = cd.patient_pty_id )                                                                           " &
                    " WHERE                                                                                                                                                    " &
                    "       crpd.chk_reg_id = :P_CHK_REG_ID                                                                                                                    " &
                    " GROUP BY                                                                                                                                                 " &
                    "       crpd.chk_reg_id                                                                                                                                    " &
                    "       , ch.claim_ref                                                                                                                                     " &
                    "       , p.first_name || NVL2(p.middle_initial, ' ' || p.middle_initial, NULL) || ' ' || p.name || NVL2(p.suffix, ' ' || p.suffix, NULL)                  " &
                    "       , p.member_id                                                                                                                                      " &
                    " ORDER BY                                                                                                                                                 " &
                    "       amount DESC                                                                                                                                        " &
                    "       , claim_ref                                                                                                                                        "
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

    Protected Sub rgEFTPayments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEFTPayments.PreRender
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
            rgEFTPayments.MasterTableView.GetColumn("chk_reg_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("bank_name").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("bank_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("bank_acc_num").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("bank_acc_num").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("amt_chk").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("amt_chk").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("tin_num").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("tin_num").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("prov_bank_name").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("prov_bank_name").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("prov_acc_num").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("prov_acc_num").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("status").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("status").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("ref_no").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("ref_no").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("era_date").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("era_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("era_bat_id").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("era_bat_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("print_status").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("print_status").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEFTPayments.MasterTableView.GetColumn("ach_file_bch_id").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("ach_file_bch_id").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgEFTPayments.MasterTableView.GetColumn("ach_file_bch_date").CurrentFilterValue = "" Then
            rgEFTPayments.MasterTableView.GetColumn("ach_file_bch_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rgEFTPayments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEFTPayments.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgEFTPayments.AllowFilteringByColumn = True
            ClearFilterExpression(rgEFTPayments)
            rgEFTPayments.Rebind()
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEFTPayments.AllowFilteringByColumn = False
            rgEFTPayments.Rebind()
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEFTPayments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgEFTPayments.AllowFilteringByColumn = False
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEFTPayments)
            rgEFTPayments.Rebind()
        ElseIf e.CommandName = "RebindGrid" Then
            rgEFTPayments.Rebind()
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
End Class