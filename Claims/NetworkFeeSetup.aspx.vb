'=====================================================================================
'' Purpose : View The Payment Details .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   07-Apr-2015           Initial
''
''  Vijayalakshmi         09-May-2016           Initial
''
''  Nandhinidevi          14-sep-2016           Added Stylesheet
''
''  Freeda.S.N            27-Feb-2017         Batch edit and ClientConversion
''
''  Sangeetha M           08-Jan-2020         Added Member ID column
''
''  Sahimeenal K          30-Mar-2020         To change the datatype of oracleParameter VarChar to Char

''  Gayathiri P           07-May-2020         To allow the future date in effective date column
'======================================================================================
Imports System.IO
Imports Telerik.Web.UI
Imports System.Web
Imports System.Web.Services
Imports System.Collections.Generic
Imports System.Data.OracleClient
Imports System.Data

Partial Class Claims_NetworkFeeSetup
    Inherits System.Web.UI.Page
    Dim l_RateId As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNetworkFeeSetup(ByVal cbActive As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As String) As System.Collections.Generic.IList(Of NetworkFee)
        Dim l_constr As New ConnString
        Dim con As New OracleConnection
        Dim Cmd As New OracleCommand
        Dim daNetFee As New OracleDataAdapter
        Dim dsNetFee As New DataSet()
        Dim l_sortExpression As String
        Dim Query As String
        Dim NtwFeeSet As New System.Collections.Generic.List(Of NetworkFee)
        Dim l_NetworkFee As NetworkFee
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_NetworkFee = New NetworkFee
            l_NetworkFee.ErrMsg = "Session Expired"
            NtwFeeSet.Add(l_NetworkFee)
            Return NtwFeeSet
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER By " & sortExpression & " , rate_id "
        Else
            l_sortExpression = " ORDER BY Group_num ,rate_id " & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If filterExpList <> "" Then
            filterExpList = Replace(filterExpList, "Email_PDF", "UPPER(Email_PDF)")
            filterExpList = Replace(filterExpList, "Email_Xls", "UPPER(Email_Xls)")
        End If
        Try
            Query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() NetworkFeeCnt" &
                                                        " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                               "SELECT " &
                                                      " nr.rate_id " &
                                                      " , nr.grp_id " &
                                                      " , g.grp_num                         Group_num " &
                                                      " , pft.pln_fnd_typ_code              Funding_Type " &
                                                      " , nr.network_pty_id " &
                                                      " , pty_net.pty_num                   Pty_Num " &
                                                      " , nr.pln_fnd_id " &
                                                      " , nr.ipa_flag                       IPA_Flag " &
                                                      " , nr.effective_date                 Eff_Date " &
                                                      " , nr.termination_date               Term_Date " &
                                                      " , pty_prv.fid_ssn                   fid_ssn " &
                                                      " , pty_ins.member_id                 member_id   " &
                                                      " , nr.provider_pty_id                Prov_Id " &
                                                      " , nr.create_clm_flag                Claim_Flag " &
                                                      " , nr.retro_enr                      Retro_Enr " &
                                                      " , nr.insured_pty_id " &
                                                      " , pty_ins.fid_ssn                   Insured_party " &
                                                      " , nr.headcount_include_dependent    HeadCount_Incl_dep " &
                                                      " , nr.payment_determination          Payment_Month " &
                                                      " , nr.person_fee_rate                Fee_Rate " &
                                                      " , nr.run_day_of_month               Run_Day " &
                                                      " , nr.email_pdf                      Email_PDF " &
                                                      " , nr.email_xls                      Email_Xls " &
                                                      " , nr.clm_route_examiner_usr_id      clm_route_examiner_usr_id" &
                                                      " , ou.username                       UserName " &
                                                      " , g.name                            GrpName " &
                                                      " , nr.self_funded_over_pay           self_funded_over_pay " &
                                             " FROM " &
                                                      " network_rates nr " &
                                                      " JOIN parties  pty_ins               ON (nr.insured_pty_id = pty_ins.pty_id) " &
                                                      " JOIN parties  pty_net               ON (nr.network_pty_id = pty_net.pty_id) " &
                                                      " JOIN groups   g                     ON (nr.grp_id = g.grp_id) " &
                                                      " JOIN parties  pty_prv               ON (nr.provider_pty_id = pty_prv.pty_id) " &
                                                      " JOIN plan_funding_types pft         ON (nr.pln_fnd_id = pft.pln_fnd_id) " &
                                                      " LEFT JOIN organization_users ou     ON (nr.clm_route_examiner_usr_id = ou.org_usr_id) " &
                                               " WHERE " &
                                                      " ( " &
                                                         " ( " &
                                                              "'" & cbActive & "' = 'Y' " &
                                                        " AND " &
                                                                " ( " &
                                                                     " trunc(sysdate) between nr.effective_date and nvl( nr.termination_date, trunc(sysdate)) " &
                                                                     " OR " &
                                                                     " ( " &
                                                                            " nr.effective_date > TRUNC(SYSDATE) AND (NVL( nr.termination_date, nr.effective_date ) >= nr.effective_date ) " &
                                                                     " ) " &
                                                                   " ) " &
                                                        " ) " &
                                                        " OR " &
                                                              "'" & cbActive & "' = 'N' " &
                                                        " ) " &
                                              " ORDER BY " &
                                                        " g.grp_num " &
                                                        " , nr.termination_date NULLS FIRST " &
                                                        " , nr.effective_date DESC " &
                                                        " , pty_net.pty_num " &
                                " ) q WHERE  1 = 1 " & filterExpList.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            Cmd = New OracleCommand(Query, con)
            daNetFee.SelectCommand = Cmd
            daNetFee.Fill(dsNetFee)

            For Each drNetFee As DataRow In dsNetFee.Tables(0).Rows
                l_NetworkFee = New NetworkFee
                l_NetworkFee.rate_id = drNetFee("rate_id").ToString
                l_NetworkFee.grp_id = drNetFee("grp_id").ToString
                l_NetworkFee.Group_num = drNetFee("Group_num").ToString
                l_NetworkFee.network_pty_id = drNetFee("network_pty_id").ToString
                l_NetworkFee.Funding_Type = drNetFee("Funding_Type").ToString
                l_NetworkFee.Pty_Num = drNetFee("Pty_Num").ToString
                l_NetworkFee.pln_fnd_id = drNetFee("pln_fnd_id").ToString
                l_NetworkFee.IPA_Flag = drNetFee("IPA_Flag").ToString
                If drNetFee("Eff_Date").ToString <> "" Then
                    l_NetworkFee.Eff_Date = Format(drNetFee("Eff_Date"), "MM-dd-yyyy")
                End If
                If drNetFee("Term_Date").ToString <> "" Then
                    l_NetworkFee.Term_Date = Format(drNetFee("Term_Date"), "MM-dd-yyyy")
                Else
                    l_NetworkFee.Term_Date = " "
                End If
                l_NetworkFee.fid_ssn = drNetFee("fid_ssn").ToString

                If drNetFee("member_id").ToString <> "" Then
                    l_NetworkFee.member_id = drNetFee("member_id").ToString
                Else
                    l_NetworkFee.member_id = " "
                End If
                l_NetworkFee.Prov_Id = drNetFee("Prov_Id").ToString
                l_NetworkFee.Claim_Flag = drNetFee("Claim_Flag").ToString
                l_NetworkFee.Retro_Enr = drNetFee("Retro_Enr").ToString
                l_NetworkFee.insured_pty_id = drNetFee("insured_pty_id").ToString
                l_NetworkFee.Insured_party = drNetFee("Insured_party").ToString
                l_NetworkFee.HeadCount_Incl_dep = drNetFee("HeadCount_Incl_dep").ToString
                If drNetFee("Payment_Month").ToString = "C" Then
                    l_NetworkFee.Payment_Month = "CURRENT"
                Else
                    l_NetworkFee.Payment_Month = "LAST"
                End If
                l_NetworkFee.Fee_Rate = String.Format("{0:n2}", drNetFee("Fee_Rate"))
                l_NetworkFee.Run_Day = drNetFee("Run_Day").ToString
                If drNetFee("Email_PDF").ToString <> "" Then
                    l_NetworkFee.Email_PDF = drNetFee("Email_PDF").ToString
                Else
                    l_NetworkFee.Email_PDF = ""
                End If
                If drNetFee("Email_Xls").ToString <> "" Then
                    l_NetworkFee.Email_Xls = drNetFee("Email_Xls").ToString
                Else
                    l_NetworkFee.Email_Xls = ""
                End If
                l_NetworkFee.clm_route_examiner_usr_id = drNetFee("clm_route_examiner_usr_id").ToString
                If drNetFee("UserName").ToString <> "" Then
                    l_NetworkFee.UserName = drNetFee("UserName").ToString
                Else
                    l_NetworkFee.UserName = " "
                End If
                l_NetworkFee.GrpName = drNetFee("GrpName").ToString
                l_NetworkFee.self_funded_over_pay = drNetFee("self_funded_over_pay").ToString
                l_NetworkFee.RowCount = drNetFee("NetworkFeeCnt").ToString
                l_NetworkFee.ErrMsg = "SUCCESS"
                NtwFeeSet.Add(l_NetworkFee)
            Next

        Catch ex As Exception
            l_NetworkFee = New NetworkFee
            l_NetworkFee.ErrMsg = ex.Message.ToString.Replace("""", "'")
            NtwFeeSet.Add(l_NetworkFee)
        Finally
            dsNetFee.Clear()
            daNetFee.Dispose()
            Cmd.Dispose()
            con.Close()
        End Try
        Return NtwFeeSet
    End Function

    Public Class NetworkFee
        Private _rate_id As String
        Private _grp_id As String
        Private _Group_num As String
        Private _network_pty_id As String
        Private _Funding_Type As String
        Private _pln_fnd_id As String
        Private _Pty_Num As String
        Private _IPA_Flag As String
        Private _Eff_Date As String
        Private _Term_Date As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _Prov_Id As String
        Private _Claim_Flag As String
        Private _Retro_Enr As String
        Private _insured_pty_id As String
        Private _Insured_party As String
        Private _HeadCount_Incl_dep As String
        Private _Payment_Month As String
        Private _Fee_Rate As String
        Private _Run_Day As String
        Private _Email_PDF As String
        Private _Email_Xls As String
        Private _clm_route_examiner_usr_id As String
        Private _UserName As String
        Private _GrpName As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _self_funded_over_pay As String

        Public Property rate_id() As String
            Get
                Return Me._rate_id
            End Get
            Set(value As String)
                If Me._rate_id <> value Then
                    Me._rate_id = value
                End If
            End Set
        End Property

        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property Group_num() As String
            Get
                Return Me._Group_num
            End Get
            Set(value As String)
                If Me._Group_num <> value Then
                    Me._Group_num = value
                End If
            End Set
        End Property

        Public Property network_pty_id() As String
            Get
                Return Me._network_pty_id
            End Get
            Set(value As String)
                If Me._network_pty_id <> value Then
                    Me._network_pty_id = value
                End If
            End Set
        End Property

        Public Property Funding_Type() As String
            Get
                Return Me._Funding_Type
            End Get
            Set(value As String)
                If Me._Funding_Type <> value Then
                    Me._Funding_Type = value
                End If
            End Set
        End Property

        Public Property pln_fnd_id() As String
            Get
                Return Me._pln_fnd_id
            End Get
            Set(value As String)
                If Me._pln_fnd_id <> value Then
                    Me._pln_fnd_id = value
                End If
            End Set
        End Property

        Public Property Pty_Num() As String
            Get
                Return Me._Pty_Num
            End Get
            Set(value As String)
                If Me._Pty_Num <> value Then
                    Me._Pty_Num = value
                End If
            End Set
        End Property

        Public Property IPA_Flag() As String
            Get
                Return Me._IPA_Flag
            End Get
            Set(value As String)
                If Me._IPA_Flag <> value Then
                    Me._IPA_Flag = value
                End If
            End Set
        End Property

        Public Property Eff_Date() As String
            Get
                Return Me._Eff_Date
            End Get
            Set(value As String)
                If Me._Eff_Date <> value Then
                    Me._Eff_Date = value
                End If
            End Set
        End Property

        Public Property Term_Date() As String
            Get
                Return Me._Term_Date
            End Get
            Set(value As String)
                If Me._Term_Date <> value Then
                    Me._Term_Date = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property Prov_Id() As String
            Get
                Return Me._Prov_Id
            End Get
            Set(value As String)
                If Me._Prov_Id <> value Then
                    Me._Prov_Id = value
                End If
            End Set
        End Property

        Public Property Claim_Flag() As String
            Get
                Return Me._Claim_Flag
            End Get
            Set(value As String)
                If Me._Claim_Flag <> value Then
                    Me._Claim_Flag = value
                End If
            End Set
        End Property

        Public Property Retro_Enr() As String
            Get
                Return Me._Retro_Enr
            End Get
            Set(value As String)
                If Me._Retro_Enr <> value Then
                    Me._Retro_Enr = value
                End If
            End Set
        End Property

        Public Property insured_pty_id() As String
            Get
                Return Me._insured_pty_id
            End Get
            Set(value As String)
                If Me._insured_pty_id <> value Then
                    Me._insured_pty_id = value
                End If
            End Set
        End Property

        Public Property Insured_party() As String
            Get
                Return Me._Insured_party
            End Get
            Set(value As String)
                If Me._Insured_party <> value Then
                    Me._Insured_party = value
                End If
            End Set
        End Property

        Public Property HeadCount_Incl_dep() As String
            Get
                Return Me._HeadCount_Incl_dep
            End Get
            Set(value As String)
                If Me._HeadCount_Incl_dep <> value Then
                    Me._HeadCount_Incl_dep = value
                End If
            End Set
        End Property

        Public Property Payment_Month() As String
            Get
                Return Me._Payment_Month
            End Get
            Set(value As String)
                If Me._Payment_Month <> value Then
                    Me._Payment_Month = value
                End If
            End Set
        End Property

        Public Property Fee_Rate() As String
            Get
                Return Me._Fee_Rate
            End Get
            Set(value As String)
                If Me._Fee_Rate <> value Then
                    Me._Fee_Rate = value
                End If
            End Set
        End Property

        Public Property Run_Day() As String
            Get
                Return Me._Run_Day
            End Get
            Set(value As String)
                If Me._Run_Day <> value Then
                    Me._Run_Day = value
                End If
            End Set
        End Property

        Public Property Email_PDF() As String
            Get
                Return Me._Email_PDF
            End Get
            Set(value As String)
                If Me._Email_PDF <> value Then
                    Me._Email_PDF = value
                End If
            End Set
        End Property

        Public Property Email_Xls() As String
            Get
                Return Me._Email_Xls
            End Get
            Set(value As String)
                If Me._Email_Xls <> value Then
                    Me._Email_Xls = value
                End If
            End Set
        End Property

        Public Property clm_route_examiner_usr_id() As String
            Get
                Return Me._clm_route_examiner_usr_id
            End Get
            Set(value As String)
                If Me._clm_route_examiner_usr_id <> value Then
                    Me._clm_route_examiner_usr_id = value
                End If
            End Set
        End Property

        Public Property UserName() As String
            Get
                Return Me._UserName
            End Get
            Set(value As String)
                If Me._UserName <> value Then
                    Me._UserName = value
                End If
            End Set
        End Property

        Public Property GrpName() As String
            Get
                Return Me._GrpName
            End Get
            Set(value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
                End If
            End Set
        End Property

        Public Property self_funded_over_pay() As String
            Get
                Return Me._self_funded_over_pay
            End Get
            Set(value As String)
                If Me._self_funded_over_pay <> value Then
                    Me._self_funded_over_pay = value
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
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCountInsuredParty(ByVal grp_id As String, ByVal insured_pty_id As String) As String
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"

        Try
            Dim count As String = " SELECT " & _
                                    " count(*) " & _
                                    " FROM ( " & _
                                        " SELECT * FROM " & _
                                    " parties	pty" & _
                                    " WHERE " & _
                                            " pty.pty_id = " & insured_pty_id &
                                                "AND  EXISTS ( " & _
                                                         "   SELECT " & _
                                                             "       1 " & _
                                                          "  FROM " & _
                                                          "          plan_participants	pp " & _
                                                          "          JOIN plans 		pl	on ( pp.pln_id = pl.pln_id ) " & _
                                                         "   WHERE " & _
                                                         "           pp.pty_id = pty.pty_id AND pl.grp_id = " & grp_id &
                                                     " ) " & _
                                                " ) "

            Con.Open()
            cmd = New OracleCommand(count, Con)
            result = "SUCCESS" + "|" + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimExaminer(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim ComboData As New RadComboBoxData()
        Dim ItemData As RadComboBoxItemData
        Dim l_sqlconnstr As New ConnString
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim Query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            ItemData = New RadComboBoxItemData()
            ItemData.Text = "Session Expired"
            ItemData.Value = "0"
            result.Add(ItemData)
            ComboData.Items = result.ToArray()
            Return ComboData
        End If

        Query = " SELECT " & _
                           " ou.org_usr_id " & _
                           " , ou.username     username " & _
                           " , ou.last_name    lastname " & _
                           " , ou.first_name   firstname " & _
                    " FROM " & _
                           " organization_users ou " & _
                    " ORDER BY " & _
                           " ou.username "

        Dim Con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(Query, Con)
        Dim daTyp As New OracleDataAdapter(cmd)
        Dim dtTyp As New DataTable()

        Try
            Con.Open()
            daTyp.Fill(dtTyp)
            For Each dtRow As DataRow In dtTyp.Rows
                ItemData = New RadComboBoxItemData()
                ItemData.Text = dtRow("username").ToString()
                ItemData.Value = dtRow("org_usr_id").ToString()
                ItemData.Attributes("lastname") = dtRow("lastname").ToString()
                ItemData.Attributes("firstname") = dtRow("firstname").ToString()
                result.Add(ItemData)
            Next
            ComboData.Items = result.ToArray()
        Catch ex As Exception
            ItemData = New RadComboBoxItemData()
            ItemData.Text = "Error"
            ItemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            ItemData.Value = "0"
            result.Add(ItemData)
            ComboData.Items = result.ToArray()
        Finally
            dtTyp.Dispose()
            daTyp.Dispose()
            cmd.Dispose()
            Con.Close()
        End Try
        Return ComboData
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdNetworkFee(ByVal NetworkFeeXML As String) As String
        Dim l_constr As New ConnString
        Dim con As New OracleConnection(l_constr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim InsUpdQuery As String = " DECLARE " & _
                                                "   l_clob		CLOB  ; " & _
                                                "   l_count     number ; " & _
                                            " BEGIN " & _
                                            " DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ;	" & _
                                            " l_clob := :P_NET_RATE_XML ; " & _
                                               " FOR net_rec IN " & _
                                               " ( " & _
                                                  " SELECT " & _
                                                      " TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/net_mode'))			                          net_mode " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/rate_id'))			                          rate_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/ipa_flag'))			                          ipa_flag " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/grp_id'))			                          grp_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/pln_fnd_id'))			                      pln_fnd_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/insured_pty_id'))		                      insured_pty_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/network_pty_id'))		                      network_pty_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/effective_date'))		                      eff_date " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/termination_date'))		                      Term_date " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/provider_pty_id'))		                      Prov_Id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/create_clm_flag'))		                      create_clm_flag " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/retro_enr'))			                      retro_enr " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/headcount_include_dependent'))	              Headcount " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/payment_determination'))	                  payment_determination " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/person_fee_rate'))		                      Fee_Rate " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/run_day_of_month'))		                      Pay_Run " & _
                                                      " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/email_pdf')))  Email_Pdf " & _
                                                      " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/email_xls')))  Email_Xls " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/clm_route_examiner_usr_id'))                  clm_route_examiner_usr_id " & _
                                                      " , TRIM(EXTRACTVALUE(VALUE(X),'/net_rate/self_funded_over_pay'))                       self_funded_over_pay " & _
                                                   " FROM " & _
                                                      " TABLE(XMLSequence(XMLTYPE(l_clob).extract('/net_pay/net_rate'))) X " & _
                                            " ) " & _
                                         " LOOP " & _
                                             " IF net_rec.net_mode = 'INSERT' THEN " & _
                                                    " INSERT INTO " & _
                                                        " network_rates " & _
                                                            " ( " & _
                                                                " ipa_flag " & _
                                                                " , grp_id " & _
                                                                " , pln_fnd_id " & _
                                                                " , insured_pty_id " & _
                                                                " , network_pty_id " & _
                                                                " , effective_date " & _
                                                                " , termination_date " & _
                                                                " , provider_pty_id " & _
                                                                " , create_clm_flag " & _
                                                                " , retro_enr " & _
                                                                " , headcount_include_dependent " & _
                                                                " , payment_determination " & _
                                                                " , person_fee_rate " & _
                                                                " , run_day_of_month " & _
                                                                " , email_pdf " & _
                                                                " , email_xls " & _
                                                                " , clm_route_examiner_usr_id " & _
                                                                " , self_funded_over_pay " & _
                                                            " ) " & _
                                                      " VALUES( " & _
                                                                " net_rec.ipa_flag " & _
                                                                " , net_rec.grp_id " & _
                                                                " , net_rec.pln_fnd_id " & _
                                                                " , net_rec.insured_pty_id " & _
                                                                " , net_rec.network_pty_id " & _
                                                                " , net_rec.eff_date " & _
                                                                " , net_rec.Term_date " & _
                                                                " , net_rec.Prov_Id " & _
                                                                " , net_rec.create_clm_flag " & _
                                                                " , net_rec.retro_enr " & _
                                                                " , net_rec.Headcount " & _
                                                                " , net_rec.payment_determination " & _
                                                                " , net_rec.Fee_Rate " & _
                                                                " , net_rec.Pay_Run " & _
                                                                " , net_rec.Email_Pdf " & _
                                                                " , net_rec.Email_Xls " & _
                                                                " , net_rec.clm_route_examiner_usr_id " & _
                                                                " , net_rec.self_funded_over_pay " & _
                                                                " ) ; " & _
                                     " ELSIF net_rec.net_mode = 'UPDATE' THEN " & _
                                                    " UPDATE " & _
                                                            " network_rates " & _
                                                    " SET " & _
                                                            " ipa_flag                       = net_rec.ipa_flag " & _
                                                            ", insured_pty_id                =	net_rec.insured_pty_id " & _
                                                            ", network_pty_id                =	net_rec.network_pty_id " & _
                                                            " , effective_date               =	net_rec.eff_date " & _
                                                            " , termination_date             =	net_rec.Term_date " & _
                                                            " , provider_pty_id              =	net_rec.Prov_Id " & _
                                                            " , create_clm_flag              =	net_rec.create_clm_flag " & _
                                                            " , retro_enr                    =	net_rec.retro_enr " & _
                                                            " , headcount_include_dependent  =	net_rec.Headcount " & _
                                                            " , payment_determination	     =  net_rec.payment_determination " & _
                                                            " , person_fee_rate              =	net_rec.Fee_Rate " & _
                                                            " , run_day_of_month             =	net_rec.Pay_Run " & _
                                                            " , email_pdf                    =	net_rec.Email_Pdf " & _
                                                            " , email_xls	                 =  net_rec.Email_Xls " & _
                                                            " , clm_route_examiner_usr_id     =  net_rec.clm_route_examiner_usr_id " & _
                                                            " , self_funded_over_pay         =  net_rec.self_funded_over_pay " & _
                                                   " WHERE " & _
                                                            " rate_id                        =   net_rec.rate_id ; " & _
                                     "ELSIF net_rec.net_mode = 'DELETE' THEN " & _
                                         " DELETE FROM network_rates WHERE rate_id = net_rec.rate_id ; " & _
                                     " END IF ; " & _
                               " END LOOP; " & _
                           " :P_MESSAGE := 'SUCCESS' ; " & _
                       " Exception " & _
                           " WHEN OTHERS THEN " & _
                           " :P_MESSAGE := 'ERROR IN NETWORK RATE - '|| SQLERRM ; " & _
                       " ROLLBACK; " & _
                       " END ; "
            cmd = New OracleCommand(InsUpdQuery, con)
            cmd.Parameters.Add("P_NET_RATE_XML", OracleType.Clob).Value = NetworkFeeXML
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
