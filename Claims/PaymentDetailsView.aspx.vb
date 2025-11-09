'=====================================================================================
'' Purpose : View The Payment Details .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   07-May-2015           Initial
''
''  Vijayalakshmi         10-May-2016           Initial
''
''  Nandhinidevi          13-sep-2016           Added stylesheet
''
''  Freeda.S.N            05-oct-2016           To add AjaxLoading Panel
''
''  Suganya R             06-June-2019          Client side conversion
''
'' Uma Maheswari K        31-Dec-2019           Added Member ID column in rgPaymentDetailsView.
''
'' Anusha S               10-Jan-2020           Changed Report calling path via ReportsWS webservice.
''
'' Anusha S               14-July-2020          Added P_MASK_SSN value for RDF-TRDX Conversion
'======================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Claims_PaymentDetailsView
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub
    ''Added by Anusha on 10-Jan-2020 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunPaymentDetailsViewReport(ByVal Param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "NetPymClaimDetail", Param, "pdf")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPaymentDetailsView(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionsAsSQL As String) As System.Collections.Generic.IList(Of PaymentDetailsView)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query, l_sortExpressions As String
        Dim l_PaymentDetailsView As PaymentDetailsView
        Dim PaymentDetailsViewList As New System.Collections.Generic.List(Of PaymentDetailsView)
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer
        ''Dim l_filterExpression As String = " "

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PaymentDetailsView = New PaymentDetailsView
            l_PaymentDetailsView.ErrMsg = "Session Expired"
            PaymentDetailsViewList.Add(l_PaymentDetailsView)
            Return PaymentDetailsViewList
        End If

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()

        
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        l_sortExpressions = " ORDER BY " & If(sortExpression = String.Empty, " headcount_period_from DESC, headcount_period_to DESC, headcount_date, grp_num, pln_fnd_typ_code, net_pty_num  ", sortExpression)
        Try

            query = " SELECT " &
                             " * " &
                    " FROM " &
                            " ( " &
                                " SELECT " &
                                        " q.* " &
                                         " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM " &
                                        " ( " &
                     " SELECT " &
                            " hh.headcount_period_from                                                                        headcount_period_from " &
                            " , hh.headcount_period_to                                                                           headcount_period_to " &
                            " , hh.headcount_date                                                                                 headcount_date " &
                            " , hh.ipa_flag                                                                                       ipa_flag " &
                            " , hh.payment_amount " &
                            " , hh.clm_hdr_id                                                                                     clm_hdr_id " &
                            " , hh.grp_id                                                                                         grp_id " &
                            " , hh.headcount_hdr_id                                                                               headcount_hdr_id " &
                            " , hh.insured_pty_id                                                                                 insured_pty_id " &
                            " , hh.network_pty_id                                                                                 network_pty_id " &
                            " , hh.pln_fnd_id                                                                                     pln_fnd_id " &
                            " , hh.provider_pty_id                                                                                provider_pty_id " &
                            " , hh.headcount_include_dependent                                                                    headcount_include_dependent " &
                            " , hh.email_pdf                                                                                      email_pdf " &
                            " , hh.email_pdf_sent_on                                                                              email_pdf_sent_on " &
                            " , hh.email_xls                                                                                      email_xls " &
                            " , hh.email_xls_sent_on                                                                              email_xls_sent_on " &
                            " , hh.total_headcount " &
                            " , net_pty.pty_num                                                                                   net_pty_num " &
                            " , net_pty.name                                                                                      net_pty_name " &
                            " , grp.grp_num                                                                                       grp_num " &
                            " , grp.name                                                                                          grp_name " &
                            " , (SELECT ch.claim_ref FROM claim_hdrs ch WHERE ch.clm_hdr_id = hh.clm_hdr_id)                      claim_ref " &
                            " , (SELECT nps.net_sta_code FROM network_payment_status nps WHERE nps.net_sta_id = hh.net_sta_id)    net_sta_code " &
                            " , pro_pty.fid_ssn                                                                                   pro_fid_ssn " &
                            " , pro_pty.name                                                                                      pro_pty_name " &
                            " , pft.pln_fnd_typ_code                                                                              pln_fnd_typ_code " &
                            " , ins_pty.fid_ssn                                                                                   ins_fid_ssn " &
                            " , ins_pty.name                                                                                      ins_pty_name " &
                            " ,   CASE WHEN hh.total_headcount = 0 Or hh.total_headcount Is NULL THEN " &
                                            " network_pym_pkg.get_net_hdr_count(hh.headcount_hdr_id) " &
                            " Else " &
                                            " hh.total_headcount " &
                            " End                                                                                             total_headcnt  " &
                            " ,   CASE WHEN hh.payment_amount = 0 Or hh.payment_amount Is NULL THEN " &
                                            " network_pym_pkg.get_network_hdr_amt(hh.headcount_hdr_id) " &
                            " Else " &
                                            " hh.payment_amount " &
                            " End                                                                                             payment_amnt " &
                            " , pty_pkg.get_pty_name(hh.network_pty_id)  " &
                            " , pty_pkg.get_pty_name(hh.provider_pty_id)  " &
                            " , pty_pkg.get_pty_name(hh.insured_pty_id) " &
                            " , ins_pty.member_id                                                               member_id" &
                " FROM " &
                            " headcount_hdrs                                      hh " &
                            " Join parties                                        net_pty     ON ( net_pty.pty_id = hh.network_pty_id ) " &
                            " Join groups                                         grp         ON ( grp.grp_id = hh.grp_id ) " &
                            " Join parties                                        pro_pty     ON ( pro_pty.pty_id = hh.provider_pty_id ) " &
                            " Join plan_funding_types                             pft         ON ( pft.pln_fnd_id = hh.pln_fnd_id ) " &
                            " Join parties                                        ins_pty     ON ( ins_pty.pty_id = hh.insured_pty_id )  " &
                 l_sortExpressions &
                 " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_PaymentDetailsView = New PaymentDetailsView
                l_PaymentDetailsView.headcount_period_from = String.Format("{0:MM-dd-yyyy}", dr("headcount_period_from")).ToString
                l_PaymentDetailsView.headcount_period_to = String.Format("{0:MM-dd-yyyy}", dr("headcount_period_to")).ToString
                l_PaymentDetailsView.grp_num = dr("grp_num").ToString
                l_PaymentDetailsView.pln_fnd_typ_code = dr("pln_fnd_typ_code").ToString
                l_PaymentDetailsView.net_pty_num = dr("net_pty_num").ToString
                l_PaymentDetailsView.ipa_flag = dr("ipa_flag").ToString
                l_PaymentDetailsView.claim_ref = dr("claim_ref").ToString
                l_PaymentDetailsView.total_headcount = dr("total_headcount").ToString
                l_PaymentDetailsView.payment_amount = String.Format("{0:F2}", dr("payment_amount")).ToString
                l_PaymentDetailsView.pro_fid_ssn = dr("pro_fid_ssn").ToString
                l_PaymentDetailsView.ins_fid_ssn = dr("ins_fid_ssn").ToString
                l_PaymentDetailsView.headcount_include_dependent = dr("headcount_include_dependent").ToString
                l_PaymentDetailsView.net_sta_code = dr("net_sta_code").ToString
                l_PaymentDetailsView.email_pdf = dr("email_pdf").ToString
                l_PaymentDetailsView.email_pdf_sent_on = dr("email_pdf_sent_on").ToString
                l_PaymentDetailsView.email_xls = dr("email_xls").ToString
                l_PaymentDetailsView.email_xls_sent_on = dr("email_xls_sent_on").ToString
                l_PaymentDetailsView.grp_name = dr("grp_name").ToString
                l_PaymentDetailsView.pro_pty_name = dr("pro_pty_name").ToString
                l_PaymentDetailsView.ins_pty_name = dr("ins_pty_name").ToString
                l_PaymentDetailsView.net_pty_name = dr("net_pty_name").ToString
                l_PaymentDetailsView.headcount_hdr_id = dr("headcount_hdr_id").ToString
                l_PaymentDetailsView.grp_id = dr("grp_id").ToString
                l_PaymentDetailsView.network_pty_id = dr("network_pty_id").ToString
                l_PaymentDetailsView.member_id = dr("member_id").ToString
                l_PaymentDetailsView.RowCount = dr("rows_count")
                l_PaymentDetailsView.ErrMsg = "SUCCESS"
                PaymentDetailsViewList.Add(l_PaymentDetailsView)
            Next
        Catch ex As Exception
            l_PaymentDetailsView = New PaymentDetailsView
            l_PaymentDetailsView.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PaymentDetailsViewList.Add(l_PaymentDetailsView)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PaymentDetailsViewList
    End Function

    Public Class PaymentDetailsView
        Private _headcount_period_from As String
        Private _headcount_period_to As String
        Private _grp_num As String
        Private _pln_fnd_typ_code As String
        Private _net_pty_num As String
        Private _ipa_flag As String
        Private _claim_ref As String
        Private _total_headcount As String
        Private _payment_amount As String
        Private _pro_fid_ssn As String
        Private _ins_fid_ssn As String
        Private _headcount_include_dependent As String
        Private _net_sta_code As String
        Private _email_pdf As String
        Private _email_pdf_sent_on As String
        Private _email_xls As String
        Private _email_xls_sent_on As String
        Private _grp_name As String
        Private _pro_pty_name As String
        Private _ins_pty_name As String
        Private _net_pty_name As String
        Private _headcount_hdr_id As String
        Private _grp_id As String
        Private _network_pty_id As String
        Private _member_id As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property headcount_period_from() As String
            Get
                Return Me._headcount_period_from
            End Get
            Set(ByVal value As String)
                If Me._headcount_period_from <> value Then
                    Me._headcount_period_from = value
                End If
            End Set
        End Property

        Public Property headcount_period_to() As String
            Get
                Return Me._headcount_period_to
            End Get
            Set(ByVal value As String)
                If Me._headcount_period_to <> value Then
                    Me._headcount_period_to = value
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

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property pln_fnd_typ_code() As String
            Get
                Return Me._pln_fnd_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_typ_code <> value Then
                    Me._pln_fnd_typ_code = value
                End If
            End Set
        End Property

        Public Property net_pty_num() As String
            Get
                Return Me._net_pty_num
            End Get
            Set(ByVal value As String)
                If Me._net_pty_num <> value Then
                    Me._net_pty_num = value
                End If
            End Set
        End Property

        Public Property ipa_flag() As String
            Get
                Return Me._ipa_flag
            End Get
            Set(ByVal value As String)
                If Me._ipa_flag <> value Then
                    Me._ipa_flag = value
                End If
            End Set
        End Property

        Public Property claim_ref() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property total_headcount() As String
            Get
                Return Me._total_headcount
            End Get
            Set(ByVal value As String)
                If Me._total_headcount <> value Then
                    Me._total_headcount = value
                End If
            End Set
        End Property

        Public Property payment_amount() As String
            Get
                Return Me._payment_amount
            End Get
            Set(ByVal value As String)
                If Me._payment_amount <> value Then
                    Me._payment_amount = value
                End If
            End Set
        End Property

        Public Property pro_fid_ssn() As String
            Get
                Return Me._pro_fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._pro_fid_ssn <> value Then
                    Me._pro_fid_ssn = value
                End If
            End Set
        End Property

        Public Property ins_fid_ssn() As String
            Get
                Return Me._ins_fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._ins_fid_ssn <> value Then
                    Me._ins_fid_ssn = value
                End If
            End Set
        End Property

        Public Property headcount_include_dependent() As String
            Get
                Return Me._headcount_include_dependent
            End Get
            Set(ByVal value As String)
                If Me._headcount_include_dependent <> value Then
                    Me._headcount_include_dependent = value
                End If
            End Set
        End Property

        Public Property net_sta_code() As String
            Get
                Return Me._net_sta_code
            End Get
            Set(ByVal value As String)
                If Me._net_sta_code <> value Then
                    Me._net_sta_code = value
                End If
            End Set
        End Property

        Public Property email_pdf() As String
            Get
                Return Me._email_pdf
            End Get
            Set(ByVal value As String)
                If Me._email_pdf <> value Then
                    Me._email_pdf = value
                End If
            End Set
        End Property

        Public Property email_pdf_sent_on() As String
            Get
                Return Me._email_pdf_sent_on
            End Get
            Set(ByVal value As String)
                If Me._email_pdf_sent_on <> value Then
                    Me._email_pdf_sent_on = value
                End If
            End Set
        End Property

        Public Property email_xls() As String
            Get
                Return Me._email_xls
            End Get
            Set(ByVal value As String)
                If Me._email_xls <> value Then
                    Me._email_xls = value
                End If
            End Set
        End Property

        Public Property email_xls_sent_on() As String
            Get
                Return Me._email_xls_sent_on
            End Get
            Set(ByVal value As String)
                If Me._email_xls_sent_on <> value Then
                    Me._email_xls_sent_on = value
                End If
            End Set
        End Property

        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property

        Public Property pro_pty_name() As String
            Get
                Return Me._pro_pty_name
            End Get
            Set(ByVal value As String)
                If Me._pro_pty_name <> value Then
                    Me._pro_pty_name = value
                End If
            End Set
        End Property

        Public Property ins_pty_name() As String
            Get
                Return Me._ins_pty_name
            End Get
            Set(ByVal value As String)
                If Me._ins_pty_name <> value Then
                    Me._ins_pty_name = value
                End If
            End Set
        End Property

        Public Property net_pty_name() As String
            Get
                Return Me._net_pty_name
            End Get
            Set(ByVal value As String)
                If Me._net_pty_name <> value Then
                    Me._net_pty_name = value
                End If
            End Set
        End Property
        Public Property headcount_hdr_id() As String
            Get
                Return Me._headcount_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._headcount_hdr_id <> value Then
                    Me._headcount_hdr_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property network_pty_id() As String
            Get
                Return Me._network_pty_id
            End Get
            Set(ByVal value As String)
                If Me._network_pty_id <> value Then
                    Me._network_pty_id = value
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
      

        Public Property ErrMsg() As String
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
End Class
