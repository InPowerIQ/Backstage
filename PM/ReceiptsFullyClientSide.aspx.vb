'=====================================================================================
'' Purpose : PM Receipts

''   Who                    When                What  
'' ----------            -----------           -------
'' Balkis               20-Mar-2017             Initial
'' ,Karthik
'' ,Nandhini         
''
'' Karthik              14-Nov-2017             Changed GetChkNumAmt method call to GetCheckNumAmt.
''
'' Karthik              15-Nov-2017             Posting window cleared existing info when tab click, posting tab - right click to edit memo.
''
'' Karthik              16-Nov-2017             Fixed issue with filtering with IsNull function.
''
'' Karthik              17-Nov-2017             Fixed issue with tab index and exposed total amount, open amount in query grid.
''
'' Karthik              21-Nov-2017             Fixed issue with memo in rgNotPostedClaimDetails, Preview ERA, Posting window close.
''
'' Karthik              27-Nov-2017             Changed user interface with panel for Unposted, Reverse claims.
''
'' Karthik              30-Nov-2017             Fixed issue with new user interface implementation, Increased page size to 300 in query grid.
''
'' Karthik              18-Dec-2017             Fixed issue with claim # search option in posting window, alloc code while posting, reverse window header info., after reverse post option amount not refreshing issue.
''
'' Rajaganapathy        27-Dec-2017             Fixed issue in Filter Records.
''
'' Rajaganapathy        29-Dec-2017             Fixed calculation issue in Unposted Claims and Reverse Claims Tab.Restrict Journal click if Batch Edit is in open.
''
'' Rajaganapathy        09-Jan-2018             Fixed Calculation Issue in Unposted Claims and Reverse Claims Tab and Implements Paging in Post ERA Claims Tab.
''
'' Priyanka C.S.        15-Jan-2018             Fixed issue in updating Allocation Codes.
''
'' Priyanka C.S.        17-Jan-2018             Fixed issue while adding Allocation Codes.
''
'' Rajaganapathy        09-Jan-2018             Fixed issue in rgReceipts- Billing Memo Column null value update.

''Nathiya               22-Mar-2018             Added new Payment Type (CREDITCARD).
''
'' Saranya.A            10-May-2018             Replace and remove ,(comma) in rntAmount(radnumerictextbox)
''
''Sushmitha.S.R.        14-Jun-2018             Added Where condition in 'BindNotPostedClaims'
''
''Nandhinidevi          21-Jun-2018             Added Penalty/interest Posted Amount column added Reverse Claims tab.
''
''Balkis                21-Nov-2018             Restrict to post the claims in 'CANCEL' status.
'' 
''Priyanka C.S.         04-Jan-2019             Changed report calling path via new webservice.
''
''K. Jusmitha           27-Feb-2019             To add alert message when group number is not matching.
''
''K. Jusmitha           19-Mar-2019             To add alert message when receipt group is not matching with claim group.
''
''K. Jusmitha           20-Mar-2019             To add RestrictEnterKey event in rgRevAllocationCodes and rgAllocationCodes grids.
''
''K. Jusmitha           11-Jun-2019             Restricted batch edit opening in rgReceipts_OnBatchEditOpening.
''
''Rubina A,             18-Nov-2019             Rdf to trdx conversion and TRDX Report calling via new Webservice call - PMReceiptPostingReport & PMReceiptsList.
''Bilal J 
''
'' KKSri                25-Mar-2020             Change datatype from 'varchar' to char for oracleparameters with OUTPUT
''
''Mahalakshmi C         13-Sep-2022             Set selected studentid in rcbStudents combobox.
''
''Roselin Monica J      08-Aug-2023             To add Generate Excel button in Query tab.
''
''Jagatish M            11-DEC-2023             To fix the grid loading issue.
'====================================================================================================================

Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports ReportsWS

Partial Class PM_ReceiptsFullyClientSide
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        TryCast(ucReceiptBatch.FindControl("hfMode"), HiddenField).Value = "Claim"
        If Not Page.IsPostBack Then
            rdpDate.SelectedDate = Date.Today
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfViewContext.Value = Request("Context")
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    ' Receipt Batch Tab Start - Karthik
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceipts(ByVal rec_bch_id As String, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression), ByVal pageIndex As String, ByVal pageSize As Int32) As Generic.List(Of Receipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim RecList As New System.Collections.Generic.List(Of Receipts)
        Dim daReceipts As New OracleDataAdapter
        Dim dtReceipts As New DataTable
        Dim l_rec As New Receipts
        Dim l_filterExpression As String = ""
        Dim wherCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rec = New Receipts
            l_rec.ErrMsg = "Session Expired"
            RecList.Add(l_rec)
            Return RecList
        End If

        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression & " , pm_rec_id DESC "
        Else
            sortExpression = " ORDER BY pm_rec_id DESC "
        End If

        If rec_bch_id <> "" Then
            wherCond = " vpr.pm_rec_bch_id = " & rec_bch_id
        Else
            wherCond = " 1 = 1 "
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "acc_memo" Then
                expression.FieldName = "vpr.accounting_memo"
            End If
            If expression.FieldName = "NAME" Or expression.FieldName = "name" Then
                expression.FieldName = "vpr.grp_name"
            End If
            If expression.FieldName = "pm_rec_bch_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "ins_carr_city" Then
                expression.FieldName = "UPPER(" & expression.FieldName & ")"
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    l_filterExpression = " AND " + filterExpressionVal.ToUpper
                End If
            End If
        Next

        Dim fromRecNo, toRecNo As Integer
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        Try
            query = " SELECT a.*, SUM(a.amount) OVER() sum_amount, SUM(a.open_amount) OVER() sum_open_amount, count(*) OVER() PageRecCount FROM ( " & _
                                                          " SELECT " & _
                                                                  " q.* " & _
                                                                  " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                                  " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                          " FROM ( " & " SELECT " & _
                                                                                "   vpr.pm_rec_id " & _
                                                                                " , vpr.payment_type " & _
                                                                                " , vpr.era_flag " & _
                                                                                " , vpr.document_num " & _
                                                                                " , vpr.amount " & _
                                                                                " , vpr.status " & _
                                                                                " , vpr.ins_car_id " & _
                                                                                " , vpr.pm_ins_car_id " & _
                                                                                " , vpr.billing_memo " & _
                                                                                " , vpr.grp_id " & _
                                                                                " , vpr.grp_name                name " & _
                                                                                " , vpr.grp_num " & _
                                                                                " , vpr.bill_through_amd_flag   bill_through_amd " & _
                                                                                " , vpr.pm_rec_bch_date " & _
                                                                                " , vpr.pm_rec_bch_desc " & _
                                                                                " , vpr.accounting_memo " & _
                                                                                " , vpr.ins_carr_name " & _
                                                                                " , vpr.ins_carr_address_1 " & _
                                                                                " , vpr.ins_carr_address_2 " & _
                                                                                " , vpr.ins_carr_state " & _
                                                                                " , vpr.ins_carr_city " & _
                                                                                " , vpr.ins_carr_zip " & _
                                                                                " , vpr.open_amount " & _
                                                                                " , SUM(vpr.amount) OVER()      total_amt " & _
                                                                                " , SUM(vpr.open_amount) OVER() total_open_amt " & _
                                                                                " , vpr.edi_era_id " & _
                                                                           " FROM " & _
                                                                                  " vw_pm_receipts  vpr " & _
                                                                          " WHERE " & _
                                                                                      wherCond & l_filterExpression & " " & _
                                                                                      "  ) q   WHERE  1 = 1 " & _
                                  " ) a WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daReceipts.SelectCommand = cmd
            daReceipts.Fill(dtReceipts)

            For Each drRec As DataRow In dtReceipts.Rows
                l_rec = New Receipts
                l_rec.pm_rec_id = drRec("pm_rec_id").ToString
                l_rec.payment_type = drRec("payment_type").ToString
                l_rec.era_flag = drRec("era_flag").ToString = "Y"
                l_rec.document_num = drRec("document_num").ToString
                l_rec.Amount = FormatNumber(drRec("amount").ToString, 2)
                l_rec.SumAmount = FormatNumber(drRec("sum_amount").ToString, 2)
                l_rec.TotAmount = FormatNumber(drRec("total_amt").ToString, 2)
                l_rec.status = drRec("status").ToString
                l_rec.ins_car_id = drRec("ins_car_id").ToString
                l_rec.pm_ins_car_id = drRec("pm_ins_car_id").ToString
                l_rec.grp_id = drRec("grp_id").ToString
                l_rec.bill_thru_amd = drRec("bill_through_amd").ToString
                l_rec.open_amount = FormatNumber(drRec("open_amount").ToString, 2)
                l_rec.sum_open_amount = FormatNumber(drRec("sum_open_amount").ToString, 2)
                l_rec.tot_open_amount = FormatNumber(drRec("total_open_amt").ToString, 2)
                l_rec.edi_era_id = drRec("edi_era_id").ToString
                l_rec.pm_rec_bch_date = Format(drRec("pm_rec_bch_date"), "MM-dd-yyyy")
                l_rec.pm_rec_bch_desc = drRec("pm_rec_bch_desc").ToString
                If drRec("billing_memo").ToString = "" Then
                    l_rec.billing_memo = " "
                Else
                    l_rec.billing_memo = drRec("billing_memo").ToString
                End If
                If drRec("accounting_memo").ToString = "" Then
                    l_rec.acc_memo = " "
                Else
                    l_rec.acc_memo = drRec("accounting_memo").ToString
                End If
                If drRec("name").ToString = "" Then
                    l_rec.name = " "
                Else
                    l_rec.name = drRec("name").ToString
                End If
                l_rec.grp_num = drRec("grp_num").ToString
                If drRec("ins_carr_name").ToString = "" Then
                    l_rec.ins_carr_name = " "
                Else
                    l_rec.ins_carr_name = drRec("ins_carr_name").ToString
                End If
                If drRec("ins_carr_address_1").ToString = "" Then
                    l_rec.ins_carr_address_1 = " "
                Else
                    l_rec.ins_carr_address_1 = drRec("ins_carr_address_1").ToString
                End If
                If drRec("ins_carr_address_2").ToString = "" Then
                    l_rec.ins_carr_address_2 = " "
                Else
                    l_rec.ins_carr_address_2 = drRec("ins_carr_address_2").ToString
                End If
                If drRec("ins_carr_state").ToString = "" Then
                    l_rec.ins_carr_state = " "
                Else
                    l_rec.ins_carr_state = drRec("ins_carr_state").ToString
                End If
                If drRec("ins_carr_city").ToString = "" Then
                    l_rec.ins_carr_city = " "
                Else
                    l_rec.ins_carr_city = drRec("ins_carr_city").ToString
                End If
                If drRec("ins_carr_zip").ToString = "" Then
                    l_rec.ins_carr_zip = " "
                Else
                    l_rec.ins_carr_zip = drRec("ins_carr_zip").ToString
                End If
                l_rec.RowCount = drRec("rows_count")
                l_rec.PageRecCount = drRec("PageRecCount")
                l_rec.ErrMsg = "SUCCESS"
                RecList.Add(l_rec)
            Next
        Catch ex As Exception
            l_rec = New Receipts
            l_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RecList.Add(l_rec)
        Finally
            daReceipts.Dispose()
            dtReceipts.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return RecList
    End Function

    Public Class Receipts
        Private _pm_rec_id As String
        Private _payment_type As String
        Private _era_flag As String
        Private _document_num As String
        Private _Amount As String
        Private _SumAmount As String
        Private _TotAmount As String
        Private _status As String
        Private _ins_car_id As String
        Private _pm_ins_car_id As String
        Private _billing_memo As String
        Private _acc_memo As String
        Private _grp_id As String
        Private _name As String
        Private _grp_num As String
        Private _bill_thru_amd As String
        Private _ins_carr_name As String
        Private _ins_carr_address_1 As String
        Private _ins_carr_address_2 As String
        Private _ins_carr_state As String
        Private _ins_carr_city As String
        Private _ins_carr_zip As String
        Private _pm_rec_bch_date As String
        Private _pm_rec_bch_desc As String
        Private _edi_era_id As String
        Private _open_amount As String
        Private _sum_open_amount As String
        Private _tot_open_amount As String
        Private _RowCount As Int32
        Private _PageRecCount As Int32
        Private _ErrMsg As String

        Public Property pm_rec_id As String
            Get
                Return Me._pm_rec_id
            End Get
            Set(ByVal value As String)
                If Me._pm_rec_id <> value Then
                    Me._pm_rec_id = value
                End If
            End Set
        End Property

        Public Property payment_type As String
            Get
                Return _payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
                End If
            End Set
        End Property

        Public Property era_flag As String
            Get
                Return Me._era_flag
            End Get
            Set(ByVal value As String)
                If Me._era_flag <> value Then
                    Me._era_flag = value
                End If
            End Set
        End Property

        Public Property document_num As String
            Get
                Return Me._document_num
            End Get
            Set(ByVal value As String)
                If Me._document_num <> value Then
                    Me._document_num = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return Me._Amount
            End Get
            Set(ByVal value As String)
                If Me._Amount <> value Then
                    Me._Amount = value
                End If
            End Set
        End Property

        Public Property SumAmount As String
            Get
                Return Me._SumAmount
            End Get
            Set(ByVal value As String)
                If Me._SumAmount <> value Then
                    Me._SumAmount = value
                End If
            End Set
        End Property

        Public Property TotAmount As String
            Get
                Return Me._TotAmount
            End Get
            Set(ByVal value As String)
                If Me._TotAmount <> value Then
                    Me._TotAmount = value
                End If
            End Set
        End Property

        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property ins_car_id As String
            Get
                Return Me._ins_car_id
            End Get
            Set(ByVal value As String)
                If Me._ins_car_id <> value Then
                    Me._ins_car_id = value
                End If
            End Set
        End Property

        Public Property pm_ins_car_id As String
            Get
                Return Me._pm_ins_car_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ins_car_id <> value Then
                    Me._pm_ins_car_id = value
                End If
            End Set
        End Property

        Public Property billing_memo As String
            Get
                Return Me._billing_memo
            End Get
            Set(ByVal value As String)
                If Me._billing_memo <> value Then
                    Me._billing_memo = value
                End If
            End Set
        End Property

        Public Property acc_memo As String
            Get
                Return Me._acc_memo
            End Get
            Set(ByVal value As String)
                If Me._acc_memo <> value Then
                    Me._acc_memo = value
                End If
            End Set
        End Property

        Public Property grp_id As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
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

        Public Property grp_num As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property bill_thru_amd As String
            Get
                Return Me._bill_thru_amd
            End Get
            Set(ByVal value As String)
                If Me._bill_thru_amd <> value Then
                    Me._bill_thru_amd = value
                End If
            End Set
        End Property

        Public Property ins_carr_name As String
            Get
                Return Me._ins_carr_name
            End Get
            Set(ByVal value As String)
                If Me._ins_carr_name <> value Then
                    Me._ins_carr_name = value
                End If
            End Set
        End Property

        Public Property ins_carr_address_1 As String
            Get
                Return Me._ins_carr_address_1
            End Get
            Set(ByVal value As String)
                If Me._ins_carr_address_1 <> value Then
                    Me._ins_carr_address_1 = value
                End If
            End Set
        End Property

        Public Property ins_carr_address_2 As String
            Get
                Return Me._ins_carr_address_2
            End Get
            Set(ByVal value As String)
                If Me._ins_carr_address_2 <> value Then
                    Me._ins_carr_address_2 = value
                End If
            End Set
        End Property

        Public Property ins_carr_state As String
            Get
                Return Me._ins_carr_state
            End Get
            Set(ByVal value As String)
                If Me._ins_carr_state <> value Then
                    Me._ins_carr_state = value
                End If
            End Set
        End Property

        Public Property ins_carr_city As String
            Get
                Return Me._ins_carr_city
            End Get
            Set(ByVal value As String)
                If Me._ins_carr_city <> value Then
                    Me._ins_carr_city = value
                End If
            End Set
        End Property

        Public Property ins_carr_zip As String
            Get
                Return Me._ins_carr_zip
            End Get
            Set(ByVal value As String)
                If Me._ins_carr_zip <> value Then
                    Me._ins_carr_zip = value
                End If
            End Set
        End Property

        Public Property pm_rec_bch_date As String
            Get
                Return Me._pm_rec_bch_date
            End Get
            Set(ByVal value As String)
                If Me._pm_rec_bch_date <> value Then
                    Me._pm_rec_bch_date = value
                End If
            End Set
        End Property

        Public Property pm_rec_bch_desc As String
            Get
                Return Me._pm_rec_bch_desc
            End Get
            Set(ByVal value As String)
                If Me._pm_rec_bch_desc <> value Then
                    Me._pm_rec_bch_desc = value
                End If
            End Set
        End Property

        Public Property edi_era_id As String
            Get
                Return Me._edi_era_id
            End Get
            Set(ByVal value As String)
                If Me._edi_era_id <> value Then
                    Me._edi_era_id = value
                End If
            End Set
        End Property

        Public Property open_amount As String
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
                End If
            End Set
        End Property

        Public Property sum_open_amount As String
            Get
                Return Me._sum_open_amount
            End Get
            Set(ByVal value As String)
                If Me._sum_open_amount <> value Then
                    Me._sum_open_amount = value
                End If
            End Set
        End Property

        Public Property tot_open_amount As String
            Get
                Return Me._tot_open_amount
            End Get
            Set(ByVal value As String)
                If Me._tot_open_amount <> value Then
                    Me._tot_open_amount = value
                End If
            End Set
        End Property

        Public Property RowCount As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property PageRecCount As Int32
            Get
                Return Me._PageRecCount
            End Get
            Set(ByVal value As Int32)
                If Me._PageRecCount <> value Then
                    Me._PageRecCount = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageReceiptBatch(ByVal rec_bat_id As String, ByVal bch_date As String, ByVal desc As String, ByVal mode As String) As String
        Dim result As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim RecBchID, ErrMsg As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            result = "ERROR|Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backst_pm_pkg.mng_pm_rec_batch", con)
            cmd.CommandType = CommandType.StoredProcedure
            RecBchID = New OracleParameter("P_REC_BAT_ID", OracleType.Number, 10)
            RecBchID.Direction = Data.ParameterDirection.InputOutput
            If rec_bat_id = "" Then
                RecBchID.Value = DBNull.Value
            Else
                RecBchID.Value = rec_bat_id
            End If
            cmd.Parameters.Add(RecBchID)
            If mode = "DELETE" Then
                cmd.Parameters.Add("P_REC_BCH_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_REC_BCH_DATE", OracleType.DateTime).Value = bch_date
            End If
            cmd.Parameters.Add("P_DESC", OracleType.VarChar, 60).Value = desc
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 6).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                If mode = "DELETE" Then
                    result = "SUCCESS|"
                Else
                    result = "SUCCESS|" + RecBchID.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageReceipts(ByVal rec_xml As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backst_pm_pkg.mng_pm_receipts", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_RECEIPTS_XML", OracleType.Clob).Value = IIf(rec_xml = "", DBNull.Value, rec_xml)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                retVal = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return retVal
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim wsBackStage As New wsBackStage
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageReceiptPosting(ByVal rec_xml As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backst_pm_pkg.upd_pm_rec_memo", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_PM_RCPT_XML", OracleType.Clob).Value = IIf(rec_xml = "", DBNull.Value, rec_xml)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                retVal = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return retVal
    End Function

    ' Receipt Batch Tab End - Karthik

    ' Imaging Tab start - Karthik
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceiptsForImaging(ByVal showAll As String, ByVal batch_date As String, ByVal grp_id As String, ByVal amount As String, ByVal pym_type As String, ByVal sortExpression As String, ByVal filterExp As String, ByVal filterExplist As List(Of GridFilterExpression), ByVal pageIndex As String, ByVal pageSize As Int32) As Generic.List(Of Receipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, wherCond As String
        Dim RecList As New System.Collections.Generic.List(Of Receipts)
        Dim daReceipts As New OracleDataAdapter
        Dim dtReceipts As New DataTable
        Dim l_rec As New Receipts
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rec = New Receipts
            l_rec.ErrMsg = "Session Expired"
            RecList.Add(l_rec)
            Return RecList
        End If

        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression & " , pm_rec_id DESC "
        Else
            sortExpression = " ORDER BY pm_rec_bch_date, name, pm_rec_id DESC "
        End If

        If grp_id = "No" Then
            wherCond = " ( " & _
                                                                                " :P_SHOW_ALL = 'Y' " & _
                                                                                " OR " & _
                                                                            " ( " & _
                                                                                " :P_SHOW_ALL = 'N' " & _
                                                                                    " AND " & _
                                                                                " NOT EXISTS (SELECT 1 FROM attachments att WHERE att.pm_rec_id = vpr.pm_rec_id) " & _
                                                                                    " AND " & _
                                                                                " NOT EXISTS (SELECT 1 FROM edi_eras ee WHERE ee.pm_rec_id = vpr.pm_rec_id) " & _
                                                                            " ) " & _
                                                                        " ) "
        Else
            wherCond = " vpr.grp_id IS NOT NULL " & _
                        " AND vpr.status = 'VERIFIED' " & _
                        " AND " & _
                        " ( " & _
                                                            " ( " & _
                                                                    " vpr.era_flag = 'Y' " & _
                                                                    " AND " & _
                                                                    " vpr.EDI_ERA_ID IS NOT NULL " & _
                                                            " ) " & _
                                                            " OR " & _
                                                            " ( " & _
                                                                " vpr.era_flag = 'N' " & _
                                                                " AND " & _
                                                                " EXISTS (SELECT 1 FROM attachments att WHERE att.pm_rec_id = vpr.pm_rec_id) " & _
                                                            " ) " & _
                                                        " ) "
            If showAll = False Then
                If batch_date <> "" Then
                    wherCond = wherCond + String.Format("AND vpr.pm_rec_bch_date = '{0}'", batch_date)
                End If
                If grp_id <> "" Then
                    wherCond = wherCond + String.Format("AND vpr.grp_id = {0}", grp_id)
                End If
                If amount <> "" Then
                    wherCond = wherCond + String.Format("AND vpr.amount = {0}", amount)
                End If
                If pym_type <> "" Then
                    wherCond = wherCond + String.Format("AND vpr.payment_type = '{0}'", pym_type)
                End If
            End If
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "pm_rec_bch_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            If expression.FieldName = "name" Then
                expression.FieldName = "grp_name"
            End If
            If expression.FieldName = "ins_carr_city" Or expression.FieldName = "ins_carr_address_1" Then
                expression.FieldName = "UPPER(" & expression.FieldName & ")"
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
            End If
        Next

        Dim fromRecNo, toRecNo As Integer
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)


        Try
            query = " SELECT * FROM ( " & _
                                                          " SELECT " & _
                                                                  " q.* " & _
                                                                  " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                                                                  " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                                          " FROM ( " & " SELECT " & _
                                                                            " vpr.pm_rec_bch_date " & _
                                                                            " , vpr.amount " & _
                                                                            " , vpr.ins_carr_name " & _
                                                                            " , vpr.grp_name        name " & _
                                                                            " , vpr.payment_type " & _
                                                                            " , vpr.era_flag " & _
                                                                            " , vpr.document_num " & _
                                                                            " , vpr.grp_num " & _
                                                                            " , vpr.billing_memo " & _
                                                                            " , vpr.pm_rec_bch_desc " & _
                                                                            " , vpr.pm_rec_id " & _
                                                                            " , vpr.grp_id " & _
                                                                            " , vpr.ins_car_id " & _
                                                                            " , vpr.pm_ins_car_id " & _
                                                                            " , vpr.status " & _
                                                                            " , vpr.bill_through_amd_flag " & _
                                                                            " , vpr.edi_era_id " & _
                                                                            " , vpr.ins_carr_address_1 " & _
                                                                            " , vpr.ins_carr_address_2 " & _
                                                                            " , vpr.ins_carr_city " & _
                                                                            " , vpr.ins_carr_state " & _
                                                                            " , vpr.ins_carr_zip " & _
                                                                            " , vpr.open_amount " & _
                                                                        " FROM " & _
                                                                            " vw_pm_receipts vpr " & _
                                                                        " WHERE " & wherCond & l_filterExpression.ToUpper & _
                                                                                      "  ) q   WHERE  1 = 1 " & _
                                  " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            If grp_id = "No" Then
                cmd.Parameters.Add("P_SHOW_ALL", OracleType.VarChar, 1).Value = IIf(showAll = True, "Y", "N")
            End If
            daReceipts.SelectCommand = cmd
            daReceipts.Fill(dtReceipts)

            For Each drRec As DataRow In dtReceipts.Rows
                l_rec = New Receipts
                l_rec.pm_rec_id = drRec("pm_rec_id").ToString
                l_rec.payment_type = drRec("payment_type").ToString
                l_rec.era_flag = drRec("era_flag").ToString = "Y"
                l_rec.document_num = drRec("document_num").ToString
                l_rec.Amount = FormatNumber(drRec("amount").ToString, 2)
                l_rec.status = drRec("status").ToString
                l_rec.ins_car_id = drRec("ins_car_id").ToString
                l_rec.pm_ins_car_id = drRec("pm_ins_car_id").ToString
                l_rec.grp_id = drRec("grp_id").ToString
                l_rec.bill_thru_amd = drRec("bill_through_amd_flag").ToString
                l_rec.pm_rec_bch_date = Format(drRec("pm_rec_bch_date"), "MM-dd-yyyy")
                l_rec.pm_rec_bch_desc = drRec("pm_rec_bch_desc").ToString
                l_rec.edi_era_id = drRec("edi_era_id").ToString
                If drRec("open_amount").ToString = "" Then
                    l_rec.open_amount = ""
                Else
                    l_rec.open_amount = FormatNumber(drRec("open_amount").ToString, 2)
                End If
                If drRec("billing_memo").ToString = "" Then
                    l_rec.billing_memo = " "
                Else
                    l_rec.billing_memo = drRec("billing_memo").ToString
                End If
                l_rec.name = drRec("name").ToString
                l_rec.grp_num = drRec("grp_num").ToString
                If drRec("ins_carr_name").ToString = "" Then
                    l_rec.ins_carr_name = " "
                Else
                    l_rec.ins_carr_name = drRec("ins_carr_name").ToString
                End If
                If drRec("ins_carr_address_1").ToString = "" Then
                    l_rec.ins_carr_address_1 = " "
                Else
                    l_rec.ins_carr_address_1 = drRec("ins_carr_address_1").ToString
                End If
                If drRec("ins_carr_address_2").ToString = "" Then
                    l_rec.ins_carr_address_2 = " "
                Else
                    l_rec.ins_carr_address_2 = drRec("ins_carr_address_2").ToString
                End If
                If drRec("ins_carr_state").ToString = "" Then
                    l_rec.ins_carr_state = " "
                Else
                    l_rec.ins_carr_state = drRec("ins_carr_state").ToString
                End If
                If drRec("ins_carr_city").ToString = "" Then
                    l_rec.ins_carr_city = " "
                Else
                    l_rec.ins_carr_city = drRec("ins_carr_city").ToString
                End If
                If drRec("ins_carr_zip").ToString = "" Then
                    l_rec.ins_carr_zip = " "
                Else
                    l_rec.ins_carr_zip = drRec("ins_carr_zip").ToString
                End If
                l_rec.RowCount = drRec("rows_count")
                l_rec.ErrMsg = "SUCCESS"
                RecList.Add(l_rec)
            Next
        Catch ex As Exception
            l_rec = New Receipts
            l_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RecList.Add(l_rec)
        Finally
            daReceipts.Dispose()
            dtReceipts.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return RecList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function AttachERA(ByVal era_id As String, ByVal pm_rec_id As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            query = " UPDATE edi_eras ee  " & _
                        " SET ee.pm_rec_id = " & pm_rec_id & _
                    " WHERE " & _
                        " ee.edi_era_id = " & era_id

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function EditImagingReceipt(ByVal pm_rec_id As String, ByVal amount As String, ByVal grp_id As String, ByVal ins_car_id As String, ByVal pm_ins_car_id As String, ByVal era_flag As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"
        Dim query As String
        Dim ErrMsg As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            query = " BEGIN " & _
                                            " IF :P_PM_INS_CAR_ID IS NOT NULL THEN " & _
                                                " UPDATE pm_receipts pr " & _
                                                " SET " & _
                                                "       amount = :P_AMOUNT " & _
                                                "       , grp_id = :P_GRP_ID " & _
                                                "       , pm_ins_car_id = :P_PM_INS_CAR_ID " & _
                                                "       , era_flag = :P_ERA_FLAG " & _
                                                " WHERE " & _
                                                "       pm_rec_id = :P_PM_REC_ID ; " & _
                                            " ELSIF :P_INS_CAR_ID IS NOT NULL THEN " & _
                                                " UPDATE pm_receipts pr " & _
                                                " SET " & _
                                                "       amount = :P_AMOUNT " & _
                                                "       , grp_id = :P_GRP_ID " & _
                                                "       , ins_car_id = :P_INS_CAR_ID " & _
                                                "       , era_flag = :P_ERA_FLAG " & _
                                                " WHERE " & _
                                                "       pm_rec_id = :P_PM_REC_ID ; " & _
                                            " END IF ; " & _
                                            " :P_MESSAGE := 'SUCCESS'; " & _
                                        " EXCEPTION " & _
                                        "       WHEN OTHERS THEN " & _
                                        "           :P_MESSAGE := 'PROBLEM IN UPDATING RECEIPT INFORMATION - ' || SQLERRM ; " & _
                                        " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_AMOUNT", OracleType.Double, 10).Value = amount
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grp_id
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = pm_rec_id
            If pm_ins_car_id = "" Then
                cmd.Parameters.Add("P_INS_CAR_ID", OracleType.Number, 10).Value = ins_car_id
                cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = pm_ins_car_id
                cmd.Parameters.Add("P_INS_CAR_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            cmd.Parameters.Add("P_ERA_FLAG", OracleType.VarChar, 1).Value = era_flag
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            If ErrMsg.Value <> "SUCCESS" Then
                retVal = ErrMsg.Value
            End If
        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return retVal
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getPolicyNumDetails(ByVal l_policyNum As String) As Generic.List(Of PolicyNumDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim policyNumList As New System.Collections.Generic.List(Of PolicyNumDetails)
        Dim daPolicyNum As New OracleDataAdapter
        Dim dsPolicyNum As New DataSet
        Dim l_PolicyNumDetails As New PolicyNumDetails

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PolicyNumDetails = New PolicyNumDetails
            l_PolicyNumDetails.ErrMsg = "Session Expired"
            policyNumList.Add(l_PolicyNumDetails)
            Return policyNumList
        End If

        Try
            query = " SELECT " & _
                                     " vpss.stud_last_name " & _
                                     " ,vpss.stud_first_name " & _
                                     " , sii.policy_number " & _
                                     " , TO_CHAR(sii.effective_date, 'MM-DD-YYYY') effective_date " & _
                                     " , TO_CHAR(sii.expiration_date, 'MM-DD-YYYY') expiration_date " & _
                                     " , g.name " & _
                            " FROM " & _
                                     " student_insurance_info sii " & _
                                     " JOIN vw_portal_select_stu vpss ON (vpss.stu_id = sii.stu_id) " & _
                                     " JOIN groups g	ON (g.grp_id = vpss.grp_id) " & _
                            " WHERE " & _
                                     " sii.policy_number like '%" & l_policyNum & "%' "
            con.Open()
            cmd = New OracleCommand(query, con)
            daPolicyNum.SelectCommand = cmd
            daPolicyNum.Fill(dsPolicyNum)
            For Each drclmList As DataRow In dsPolicyNum.Tables(0).Rows
                l_PolicyNumDetails = New PolicyNumDetails
                l_PolicyNumDetails.stud_last_name = drclmList("stud_last_name").ToString
                l_PolicyNumDetails.stud_first_name = drclmList("stud_first_name").ToString
                l_PolicyNumDetails.policy_number = drclmList("policy_number").ToString
                l_PolicyNumDetails.effective_date = drclmList("effective_date").ToString
                l_PolicyNumDetails.expiration_date = drclmList("expiration_date").ToString
                l_PolicyNumDetails.name = drclmList("name").ToString
                l_PolicyNumDetails.ErrMsg = "SUCCESS"
                policyNumList.Add(l_PolicyNumDetails)
            Next
        Catch ex As Exception
            l_PolicyNumDetails = New PolicyNumDetails
            l_PolicyNumDetails.ErrMsg = ex.Message.ToString.Replace("""", "'")
            policyNumList.Add(l_PolicyNumDetails)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return policyNumList
    End Function

    Public Class PolicyNumDetails
        Private _stud_last_name, _stud_first_name, _policy_number, _effective_date, _expiration_date, _name, _errMsg As String

        Public Property stud_last_name() As String
            Get
                Return Me._stud_last_name
            End Get
            Set(ByVal value As String)
                If Me._stud_last_name <> value Then
                    Me._stud_last_name = value
                End If
            End Set
        End Property

        Public Property stud_first_name() As String
            Get
                Return Me._stud_first_name
            End Get
            Set(ByVal value As String)
                If Me._stud_first_name <> value Then
                    Me._stud_first_name = value
                End If
            End Set
        End Property

        Public Property policy_number() As String
            Get
                Return Me._policy_number
            End Get
            Set(ByVal value As String)
                If Me._policy_number <> value Then
                    Me._policy_number = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property expiration_date As String
            Get
                Return Me._expiration_date
            End Get
            Set(ByVal value As String)
                If Me._expiration_date <> value Then
                    Me._expiration_date = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return _name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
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

    ''For Getting Attachment ID
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAttachmentIDs(ByVal PMRecID As String) As String
        Dim l_attIDs As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim dtAttach As New DataTable
        Dim daAttach As New OracleDataAdapter

        con = New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim query As String = " SELECT " & _
                                            " att_id " & _
                                  " FROM " & _
                                            " attachments " & _
                                   " WHERE " & _
                                            " pm_rec_id =" & PMRecID
            con.Open()
            cmd = New OracleCommand(query, con)
            daAttach.SelectCommand = cmd
            daAttach.Fill(dtAttach)

            For Each row As DataRow In dtAttach.Rows
                If l_attIDs = "" Then
                    l_attIDs = row("att_id")
                Else
                    l_attIDs = String.Format("{0}|{1}", l_attIDs, row("att_id"))
                End If
            Next
        Catch ex As Exception
            l_attIDs = "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            dtAttach.Dispose()
            daAttach.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return l_attIDs
    End Function

    ' UnPosted Claims - Begin - Balkis

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindNotPostedClaims(ByVal claimNo As String, ByVal stuID As String, ByVal grpID As String, ByVal showAll As Boolean, ByVal sortExpression As String, ByVal filterExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of NotPostedClaims)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim ClaimList As New System.Collections.Generic.List(Of NotPostedClaims)
        Dim daClaims As New OracleDataAdapter
        Dim dtClaims As New DataTable
        Dim l_clm As New NotPostedClaims
        Dim l_filterExpression As String = ""
        Dim whereCond As String = ""
        Dim showCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_clm = New NotPostedClaims
            l_clm.ErrMsg = "Session Expired"
            ClaimList.Add(l_clm)
            Return ClaimList
        End If

        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression & " , claimNo "
        Else
            sortExpression = " ORDER BY dos, claimNo "
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "provName" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(provName)"
                End If
            End If

            If expression.FieldName = "dos" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal.ToUpper
                    End If
                End If
            End If
        Next

        If Not showAll Then
            showCond = " AND ( pm_inv_pkg.get_clm_open_amt(ach.amd_clm_hdr_id) <> 0 ) "
        End If

        If claimNo <> "" Then
            whereCond = " AND " & _
                        " ( " & _
                        "   ach.amd_visit_id = '" & claimNo.Trim & "'" & _
                        "   OR EXISTS ( SELECT 1 FROM edi_billing_claim_hdrs ebch WHERE ebch.amd_clm_hdr_id = ach.amd_clm_hdr_id AND ebch.clm_pat_acct_num = '" & claimNo.Trim & "' ) " & _
                        "   OR ach.amd_clm_hdr_id =" & claimNo.Trim & _
                     " ) "
        End If

        If stuID <> "" Then
            If claimNo <> "" Then
                whereCond = whereCond + " AND ach.stu_id = " & stuID
            Else
                whereCond = " AND ach.stu_id = " & stuID
            End If
        End If

        Try
            query = " SELECT * FROM " &
                    "(SELECT" &
                                " ach.amd_clm_hdr_id                                    claimNo " &
                                " , ach.dos                                             dos " &
                                " , acr.charged                                         amtCharged " &
                                " , acr.billed                                          amtBilled " &
                                " , pm_inv_pkg.get_clm_open_amt(ach.amd_clm_hdr_id)     clmOpenAmt " &
                                " , pm_inv_pkg.get_clm_posted_amt(ach.amd_clm_hdr_id)   clmPostedAmt " &
                                " , pm_pkg.get_student_name(ach.stu_id)	                studName " &
                                " , pm_pkg.get_resource_name(ach.orig_pm_res_id)        provName " &
                                " , pm_inv_pkg.get_carrier_name(ach.last_sent_ins_car_id, ach.last_sent_pm_ins_car_id,ach.grp_id)  carrierName " &
                                " , ach.clm_payer_ctrl_num                              payerCtrlNum " &
                                " , (SELECT SUM(acep.excess_amount) FROM amd_clm_excess_pymts acep WHERE acep.amd_clm_hdr_id = ach.amd_clm_hdr_id) postedPenIntrAmt " &
                                " , DECODE( " &
                                                     "      ( SELECT COUNT(*) FROM amd_claim_details acd WHERE acd.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " &
                                                     "      , 0 " &
                                                     "          , 'DONT_SHOW' " &
                                                     "      , 'SHOW' ) show_reverse_button " &
                                " , ach.grp_id " &
                                " , g.name " &
                      " FROM " &
                                " amd_claim_hdrs ach " &
                                " JOIN amd_claim_recons acr ON (acr.amd_clm_hdr_id = ach.amd_clm_hdr_id) " &
                                " JOIN groups           g   ON (g.grp_id = ach.grp_id)" &
                      " WHERE " &
                                " ach.grp_id = " & grpID &
                                " AND ach.status <> 'CANCEL'" &
                                whereCond &
                                showCond &
                        " ) " &
                        " WHERE 1 = 1 " & l_filterExpression & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daClaims.SelectCommand = cmd
            daClaims.Fill(dtClaims)

            For Each drClm As DataRow In dtClaims.Rows
                l_clm = New NotPostedClaims
                l_clm.claimNo = drClm("claimNo").ToString
                l_clm.dos = Format(drClm("dos"), "MM-dd-yyyy")
                l_clm.amtCharged = FormatNumber(drClm("amtCharged").ToString, 2)
                l_clm.amtBilled = FormatNumber(drClm("amtBilled").ToString, 2)
                l_clm.clmOpenAmt = FormatNumber(drClm("clmOpenAmt").ToString, 2)
                l_clm.clmPostedAmt = FormatNumber(drClm("clmPostedAmt").ToString, 2)
                l_clm.studName = drClm("studName").ToString
                l_clm.provName = drClm("provName").ToString
                l_clm.carrierName = drClm("carrierName").ToString
                l_clm.payerCtrlNum = drClm("payerCtrlNum").ToString
                l_clm.showReverseButton = drClm("show_reverse_button").ToString
                If drClm("postedPenIntrAmt").ToString <> Nothing Then
                    l_clm.postedPenIntrAmt = FormatNumber(drClm("postedPenIntrAmt").ToString, 2)
                Else
                    l_clm.postedPenIntrAmt = "0.00"
                End If
                l_clm.grpId = drClm("grp_id").ToString
                l_clm.grpName = drClm("name").ToString
                l_clm.ErrMsg = "SUCCESS"
                ClaimList.Add(l_clm)
            Next
        Catch ex As Exception
            l_clm = New NotPostedClaims
            l_clm.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ClaimList.Add(l_clm)
        Finally
            daClaims.Dispose()
            dtClaims.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return ClaimList
    End Function

    Public Class NotPostedClaims
        Private _claimNo As String
        Private _dos As String
        Private _amtCharged As String
        Private _amtBilled As String
        Private _clmOpenAmt As String
        Private _studName As String
        Private _provName As String
        Private _carrierName As String
        Private _payerCtrlNum As String
        Private _clmPostedAmt As String
        Private _showReverseButton As String
        Private _RowCount As Int32
        Private _postedPenIntrAmt As String
        Private _grpId As String
        Private _grpName As String
        Private _ErrMsg As String

        Public Property claimNo As String
            Get
                Return Me._claimNo
            End Get
            Set(ByVal value As String)
                If Me._claimNo <> value Then
                    Me._claimNo = value
                End If
            End Set
        End Property

        Public Property dos As String
            Get
                Return _dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property

        Public Property amtCharged As String
            Get
                Return Me._amtCharged
            End Get
            Set(ByVal value As String)
                If Me._amtCharged <> value Then
                    Me._amtCharged = value
                End If
            End Set
        End Property

        Public Property amtBilled As String
            Get
                Return Me._amtBilled
            End Get
            Set(ByVal value As String)
                If Me._amtBilled <> value Then
                    Me._amtBilled = value
                End If
            End Set
        End Property

        Public Property clmOpenAmt As String
            Get
                Return Me._clmOpenAmt
            End Get
            Set(ByVal value As String)
                If Me._clmOpenAmt <> value Then
                    Me._clmOpenAmt = value
                End If
            End Set
        End Property

        Public Property studName As String
            Get
                Return Me._studName
            End Get
            Set(ByVal value As String)
                If Me._studName <> value Then
                    Me._studName = value
                End If
            End Set
        End Property

        Public Property provName As String
            Get
                Return Me._provName
            End Get
            Set(ByVal value As String)
                If Me._provName <> value Then
                    Me._provName = value
                End If
            End Set
        End Property

        Public Property carrierName As String
            Get
                Return Me._carrierName
            End Get
            Set(ByVal value As String)
                If Me._carrierName <> value Then
                    Me._carrierName = value
                End If
            End Set
        End Property

        Public Property clmPostedAmt As String
            Get
                Return Me._clmPostedAmt
            End Get
            Set(ByVal value As String)
                If Me._clmPostedAmt <> value Then
                    Me._clmPostedAmt = value
                End If
            End Set
        End Property

        Public Property payerCtrlNum As String
            Get
                Return Me._payerCtrlNum
            End Get
            Set(ByVal value As String)
                If Me._payerCtrlNum <> value Then
                    Me._payerCtrlNum = value
                End If
            End Set
        End Property

        Public Property showReverseButton As String
            Get
                Return Me._showReverseButton
            End Get
            Set(ByVal value As String)
                If Me._showReverseButton <> value Then
                    Me._showReverseButton = value
                End If
            End Set
        End Property

        Public Property RowCount As Int32
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Int32)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property postedPenIntrAmt As String
            Get
                Return Me._postedPenIntrAmt
            End Get
            Set(ByVal value As String)
                If Me._postedPenIntrAmt <> value Then
                    Me._postedPenIntrAmt = value
                End If
            End Set
        End Property

        Public Property grpId As String
            Get
                Return Me._grpId
            End Get
            Set(ByVal value As String)
                If Me._grpId <> value Then
                    Me._grpId = value
                End If
            End Set
        End Property
        Public Property grpName As String
            Get
                Return Me._grpName
            End Get
            Set(ByVal value As String)
                If Me._grpName <> value Then
                    Me._grpName = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindNotPostedClaimDetails(ByVal claimNo As String) As Generic.List(Of NotPostedClaimDetails)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ClaimDetList As New System.Collections.Generic.List(Of NotPostedClaimDetails)
        Dim daClaimDetails As New OracleDataAdapter
        Dim dtClaimDetails As New DataTable
        Dim l_clmDt As New NotPostedClaimDetails

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_clmDt = New NotPostedClaimDetails
            l_clmDt.ErrMsg = "Session Expired"
            ClaimDetList.Add(l_clmDt)
            Return ClaimDetList
        End If

        Try
            query = " SELECT " & _
                                                    " acd.amd_clm_det_id                                    amdClmDetID " & _
                                                    " , acd.entered_prc_code                                procCode " & _
                                                    " , (acd.amount_charged * acd.units)                    amtCharged " & _
                                                    " , acd.posting_status " & _
                                                    " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                    " , acd.bill_method                                      billMethod " & _
                                                    " , ach.clm_payer_ctrl_num                              clmPayerCtrlNum " & _
                                                    " , pm_inv_pkg.get_clm_open_amt(ach.amd_clm_hdr_id)     clmOpenAmt " & _
                                            " FROM " & _
                                                    " amd_claim_details 		acd " & _
                                                    " JOIN amd_claim_hdrs ach ON (acd.amd_clm_hdr_id = ach.amd_clm_hdr_id) " & _
                                            " WHERE " & _
                                                    " acd.amd_clm_hdr_id = " & claimNo & _
                                            " ORDER BY " & _
                                                    " DECODE(acd.bill_method, 'I', '1', acd.bill_method), acd.amd_clm_det_id "

            con.Open()
            cmd = New OracleCommand(query, con)
            daClaimDetails.SelectCommand = cmd
            daClaimDetails.Fill(dtClaimDetails)

            For Each drClm As DataRow In dtClaimDetails.Rows
                l_clmDt = New NotPostedClaimDetails
                l_clmDt.amdClmDetID = drClm("amdClmDetID").ToString
                l_clmDt.procCode = drClm("procCode").ToString
                l_clmDt.amtCharged = FormatNumber(drClm("amtCharged").ToString, 2)
                l_clmDt.allowedAmt = FormatNumber(0, 2)
                l_clmDt.provAdjDisc = FormatNumber(0, 2)
                l_clmDt.insPaid = FormatNumber(0, 2)
                l_clmDt.Copay = FormatNumber(0, 2)
                l_clmDt.Deductibles = FormatNumber(0, 2)
                l_clmDt.coIns = FormatNumber(0, 2)
                l_clmDt.postingStatus = drClm("posting_status").ToString
                l_clmDt.billMethod = drClm("billMethod").ToString
                l_clmDt.clmDetOpenAmt = FormatNumber(drClm("clmDetOpenAmt").ToString, 2)
                l_clmDt.insPaidMemo = " "
                l_clmDt.copayMemo = " "
                l_clmDt.dedMemo = " "
                l_clmDt.CoInsMemo = " "
                l_clmDt.clmPayerCtrlNum = drClm("clmPayerCtrlNum").ToString
                l_clmDt.clmOpenAmt = drClm("clmOpenAmt").ToString
                l_clmDt.ErrMsg = "SUCCESS"
                ClaimDetList.Add(l_clmDt)
            Next
        Catch ex As Exception
            l_clmDt = New NotPostedClaimDetails
            l_clmDt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ClaimDetList.Add(l_clmDt)
        Finally
            daClaimDetails.Dispose()
            dtClaimDetails.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return ClaimDetList
    End Function

    Public Class NotPostedClaimDetails
        Private _amdClmDetID As String
        Private _procCode As String
        Private _amtCharged As String
        Private _allowedAmt As String
        Private _provAdjDisc As String
        Private _insPaid As String
        Private _Copay As String
        Private _Deductibles As String
        Private _coIns As String
        Private _postingStatus As String
        Private _clmDetOpenAmt As String
        Private _insPaidMemo As String
        Private _copayMemo As String
        Private _dedMemo As String
        Private _CoInsMemo As String
        Private _billMethod As String
        Private _clmPayerCtrlNum As String
        Private _clmOpenAmt As String
        Private _ErrMsg As String

        Public Property amdClmDetID As String
            Get
                Return Me._amdClmDetID
            End Get
            Set(ByVal value As String)
                If Me._amdClmDetID <> value Then
                    Me._amdClmDetID = value
                End If
            End Set
        End Property

        Public Property procCode As String
            Get
                Return _procCode
            End Get
            Set(ByVal value As String)
                If Me._procCode <> value Then
                    Me._procCode = value
                End If
            End Set
        End Property

        Public Property amtCharged As String
            Get
                Return Me._amtCharged
            End Get
            Set(ByVal value As String)
                If Me._amtCharged <> value Then
                    Me._amtCharged = value
                End If
            End Set
        End Property

        Public Property allowedAmt As String
            Get
                Return Me._allowedAmt
            End Get
            Set(ByVal value As String)
                If Me._allowedAmt <> value Then
                    Me._allowedAmt = value
                End If
            End Set
        End Property

        Public Property provAdjDisc As String
            Get
                Return Me._provAdjDisc
            End Get
            Set(ByVal value As String)
                If Me._provAdjDisc <> value Then
                    Me._provAdjDisc = value
                End If
            End Set
        End Property

        Public Property insPaid As String
            Get
                Return Me._insPaid
            End Get
            Set(ByVal value As String)
                If Me._insPaid <> value Then
                    Me._insPaid = value
                End If
            End Set
        End Property

        Public Property Copay As String
            Get
                Return Me._Copay
            End Get
            Set(ByVal value As String)
                If Me._Copay <> value Then
                    Me._Copay = value
                End If
            End Set
        End Property

        Public Property Deductibles As String
            Get
                Return Me._Deductibles
            End Get
            Set(ByVal value As String)
                If Me._Deductibles <> value Then
                    Me._Deductibles = value
                End If
            End Set
        End Property

        Public Property coIns As String
            Get
                Return Me._coIns
            End Get
            Set(ByVal value As String)
                If Me._coIns <> value Then
                    Me._coIns = value
                End If
            End Set
        End Property

        Public Property postingStatus As String
            Get
                Return Me._postingStatus
            End Get
            Set(ByVal value As String)
                If Me._postingStatus <> value Then
                    Me._postingStatus = value
                End If
            End Set
        End Property

        Public Property clmDetOpenAmt As String
            Get
                Return Me._clmDetOpenAmt
            End Get
            Set(ByVal value As String)
                If Me._clmDetOpenAmt <> value Then
                    Me._clmDetOpenAmt = value
                End If
            End Set
        End Property

        Public Property insPaidMemo As String
            Get
                Return Me._insPaidMemo
            End Get
            Set(ByVal value As String)
                If Me._insPaidMemo <> value Then
                    Me._insPaidMemo = value
                End If
            End Set
        End Property

        Public Property copayMemo As String
            Get
                Return Me._copayMemo
            End Get
            Set(ByVal value As String)
                If Me._copayMemo <> value Then
                    Me._copayMemo = value
                End If
            End Set
        End Property

        Public Property dedMemo As String
            Get
                Return Me._dedMemo
            End Get
            Set(ByVal value As String)
                If Me._dedMemo <> value Then
                    Me._dedMemo = value
                End If
            End Set
        End Property

        Public Property CoInsMemo As String
            Get
                Return Me._CoInsMemo
            End Get
            Set(ByVal value As String)
                If Me._CoInsMemo <> value Then
                    Me._CoInsMemo = value
                End If
            End Set
        End Property

        Public Property billMethod As String
            Get
                Return Me._billMethod
            End Get
            Set(ByVal value As String)
                If Me._billMethod <> value Then
                    Me._billMethod = value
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

        Public Property clmPayerCtrlNum As String
            Get
                Return Me._clmPayerCtrlNum
            End Get
            Set(ByVal value As String)
                If Me._clmPayerCtrlNum <> value Then
                    Me._clmPayerCtrlNum = value
                End If
            End Set
        End Property

        Public Property clmOpenAmt As String
            Get
                Return Me._clmOpenAmt
            End Get
            Set(ByVal value As String)
                If Me._clmOpenAmt <> value Then
                    Me._clmOpenAmt = value
                End If
            End Set
        End Property
    End Class


    <WebMethod()>
    Public Shared Function UnpostedVoid(ByVal AMDRecClmDetID As String, ByVal RecptID As String, ByVal VoidNotes As String, ByVal AMDClmHdrID As String) As String
        Dim result As String = "SUCCESS"

        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.VOID_AMD_REC_CLM_DET", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_AMD_REC_CLM_DET_ID", OracleType.Number, 10).Value = AMDRecClmDetID
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = RecptID
            cmd.Parameters.Add("P_VOID_NOTE", OracleType.VarChar, 255).Value = VoidNotes
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = ErrMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                Try
                    con.Open()
                    cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", con)
                    cmd.CommandType = Data.CommandType.StoredProcedure
                    cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = AMDClmHdrID
                    ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
                    ErrMsg.Direction = Data.ParameterDirection.Output
                    cmd.Parameters.Add(ErrMsg)
                    cmd.ExecuteNonQuery()
                    ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
                    If ErrMsg.Value.ToString <> "SUCCESS" Then
                        result = ErrMsg.Value.ToString.Replace("""", "'")
                    End If

                Catch ex As Exception
                    result = ErrMsg.Value.ToString.Replace("""", "'")
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
        End Try

        Return result
    End Function
    ' UnPosted Claims - End - Balkis

    ' PostERAClaims tab - Begin - Nandhini
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPostERAClaims(ByVal edi_era_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PostERAClaims)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim PostERAClaims As New PostERAClaims
        Dim query As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim sortExpressions As String = ""
        Dim PostERAClaimsList As New System.Collections.Generic.List(Of PostERAClaims)

        If HttpContext.Current.Session("username") Is Nothing Then
            PostERAClaims = New PostERAClaims
            PostERAClaims.ErrMsg = "Session Expired"
            PostERAClaimsList.Add(PostERAClaims)
            Return PostERAClaimsList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "dos" Or expression.FieldName = "allocDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
                If expression.FieldName = "allocDate" Then
                    expression.FieldName = "TRUNC(ALLOCDATE)"
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression
        Else
            sortExpression = " ORDER BY claimNo "
        End If

        Dim fromRecNo, toRecNo As Integer
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        Try
            query = " SELECT * FROM ( " & _
                                " SELECT " & _
                                     " q.* " & _
                                           " , Count(*) OVER() postERAClaimsCnt" & _
                                           " , ROW_NUMBER() OVER (" & sortExpression & ")  rnum " & _
                                           " , MAX(ROWNUM)  OVER ( PARTITION BY 1 ) rows_count " & _
                    " FROM ( " & _
                                " SELECT " & _
                                                " eech.edi_era_clm_hdr_id       edi_era_clm_hdr_id " & _
                                                " , NVL(to_char(ach.amd_clm_hdr_id), eech.ctrl_num)               claimNo  " & _
                                                " , pm_inv_pkg.get_era_claim_status( eech.edi_era_clm_hdr_id )             status  " & _
                                                " , nvl(ach.dos,  NULL)                                                                  dos " & _
                                                " , pm_pkg.get_resource_name(ach.orig_pm_res_id)                                      provName  " & _
                                                " , pm_inv_pkg.get_clm_posted_amt(ach.amd_clm_hdr_id)                         clmPostedAmt  " & _
                                                " , pm_pkg.get_student_name(ach.stu_id)                                            studName  " & _
                                                " , eech.charge_amount                                                                  amtCharge  " & _
                                                " , eech.payment_amount " & _
                                                " , eech.pr_amount  " & _
                                                " , ( SELECT MAX(arcd.allocation_date) FROM amd_claim_details acd JOIN amd_receipt_claim_details arcd ON (arcd.amd_clm_det_id = acd.amd_clm_det_id) WHERE acd.amd_clm_hdr_id = ach.amd_clm_hdr_id )  allocDate  " & _
                                                " , NVL(ach.amd_clm_hdr_id,NULL)  amd_clm_hdr_id " & _
                                                " , ebch.edi_clm_hdr_id " & _
                                            " FROM " & _
                                                " edi_eras  ee " & _
                                                " JOIN edi_era_claim_hdrs                                             eech      ON ( eech.edi_era_id = ee.edi_era_id ) " & _
                                                " LEFT JOIN edi_billing_claim_hdrs              ebch      ON ( ebch.edi_clm_hdr_id = eech.edi_clm_hdr_id )  " & _
                                                " LEFT JOIN amd_claim_hdrs                          ach         ON ( ach.amd_clm_hdr_id = NVL(ebch.amd_clm_hdr_id, eech.amd_clm_hdr_id) OR (ach.grp_id = ee.grp_id AND ach.amd_visit_id = TRIM(REGEXP_REPLACE(eech.ctrl_num,'\D+')))) " & _
                                        " WHERE " & _
                                                " ee.edi_era_id = " & edi_era_id & _
                                        " ORDER BY " & _
                                                " eech.amd_clm_hdr_id " & _
                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                PostERAClaims = New PostERAClaims
                PostERAClaims.status = dr("status").ToString()
                PostERAClaims.claimNo = dr("claimNo").ToString()
                If dr("dos").ToString <> "" Then
                    PostERAClaims.dos = Format(dr("dos"), "MM-dd-yyyy").ToString()
                Else
                    PostERAClaims.dos = dr("dos").ToString
                End If

                PostERAClaims.amtCharge = String.Format("{0:n2}", dr("amtCharge"))
                PostERAClaims.payment_amount = String.Format("{0:n2}", dr("payment_amount"))
                PostERAClaims.clmPostedAmt = String.Format("{0:n2}", dr("clmPostedAmt"))
                PostERAClaims.pr_amount = String.Format("{0:n2}", dr("pr_amount"))
                If dr("allocDate") Is DBNull.Value Then
                    PostERAClaims.allocDate = ""
                Else
                    PostERAClaims.allocDate = Format(dr("allocDate"), "MM-dd-yyyy HH:mm tt")
                End If
                PostERAClaims.provName = dr("provName").ToString()
                PostERAClaims.studName = dr("studName").ToString()
                PostERAClaims.amd_clm_hdr_id = dr("amd_clm_hdr_id").ToString()
                PostERAClaims.edi_era_clm_hdr_id = dr("edi_era_clm_hdr_id").ToString()
                PostERAClaims.RowCount = dr("postERAClaimsCnt").ToString
                PostERAClaims.ErrMsg = "SUCCESS"
                PostERAClaimsList.Add(PostERAClaims)
            Next

        Catch ex As Exception
            PostERAClaims = New PostERAClaims
            PostERAClaims.ErrMsg = ex.Message.Replace("""", "'")
            PostERAClaimsList.Clear()
            PostERAClaimsList.Add(PostERAClaims)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try
        Return PostERAClaimsList
    End Function

    Public Class PostERAClaims
        Private _status As String
        Private _claimNo As String
        Private _dos As String
        Private _amtCharge As String
        Private _payment_amount As String
        Private _clmPostedAmt As String
        Private _pr_amount As String
        Private _allocDate As String
        Private _provName As String
        Private _studName As String
        Private _RowCount As Integer
        Private _ErrMsg As String
        Private _edi_era_clm_hdr_id As String
        Private _amd_clm_hdr_id As String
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
        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property claimNo As String
            Get
                Return Me._claimNo
            End Get
            Set(ByVal value As String)
                If Me._claimNo <> value Then
                    Me._claimNo = value
                End If
            End Set
        End Property
        Public Property dos As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property
        Public Property amtCharge As String
            Get
                Return Me._amtCharge
            End Get
            Set(ByVal value As String)
                If Me._amtCharge <> value Then
                    Me._amtCharge = value
                End If
            End Set
        End Property
        Public Property payment_amount As String
            Get
                Return Me._payment_amount
            End Get
            Set(ByVal value As String)
                If Me._payment_amount <> value Then
                    Me._payment_amount = value
                End If
            End Set
        End Property
        Public Property clmPostedAmt As String
            Get
                Return Me._clmPostedAmt
            End Get
            Set(ByVal value As String)
                If Me._clmPostedAmt <> value Then
                    Me._clmPostedAmt = value
                End If
            End Set
        End Property
        Public Property pr_amount As String
            Get
                Return Me._pr_amount
            End Get
            Set(ByVal value As String)
                If Me._pr_amount <> value Then
                    Me._pr_amount = value
                End If
            End Set
        End Property
        Public Property allocDate As String
            Get
                Return Me._allocDate
            End Get
            Set(ByVal value As String)
                If Me._allocDate <> value Then
                    Me._allocDate = value
                End If
            End Set
        End Property
        Public Property provName As String
            Get
                Return Me._provName
            End Get
            Set(ByVal value As String)
                If Me._provName <> value Then
                    Me._provName = value
                End If
            End Set
        End Property
        Public Property studName As String
            Get
                Return Me._studName
            End Get
            Set(ByVal value As String)
                If Me._studName <> value Then
                    Me._studName = value
                End If
            End Set
        End Property
        Public Property edi_era_clm_hdr_id As String
            Get
                Return Me._edi_era_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._edi_era_clm_hdr_id <> value Then
                    Me._edi_era_clm_hdr_id = value
                End If
            End Set
        End Property
        Public Property amd_clm_hdr_id As String
            Get
                Return Me._amd_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._amd_clm_hdr_id <> value Then
                    Me._amd_clm_hdr_id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetProcedureCode(ByVal edi_era_clm_hdr_id As String) As System.Collections.Generic.IList(Of Procedureocdes)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Procedureocdes As New Procedureocdes
        Dim query As String = String.Empty
        Dim ProcedureocdesList As New System.Collections.Generic.List(Of Procedureocdes)
        If HttpContext.Current.Session("username") Is Nothing Then
            Procedureocdes = New Procedureocdes
            Procedureocdes.ErrMsg = "Session Expired"
            ProcedureocdesList.Add(Procedureocdes)
            Return ProcedureocdesList
        End If
        Try
            query = " SELECT " & _
                                                         " eecd.edi_era_clm_det_id " & _
                                                         " , eecd.proc_code        proc_code " & _
                                                         " , NVL(eecd.dos, (SELECT ebcd.dos FROM edi_billing_claim_details ebcd WHERE ebcd.edi_clm_det_id = eecd.edi_clm_det_id))              dos " & _
                                                         " , eecd.charged_amount   amtcharge " & _
                                                         " , eecd.payment_amount   payamt " & _
                                                         " , eecd.allowed_amount   allowedamt " & _
                                                         " , eecd.edi_era_clm_hdr_id " & _
                                                " FROM " & _
                                                         " edi_era_claim_dtls   eecd " & _
                                                " WHERE " & _
                                                      " eecd.edi_era_clm_hdr_id =  " & edi_era_clm_hdr_id & _
                                                " ORDER BY " & _
                                                      " amtcharge desc "
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                Procedureocdes = New Procedureocdes
                Procedureocdes.edi_era_clm_hdr_id = dr("edi_era_clm_hdr_id").ToString()
                Procedureocdes.proc_code = dr("proc_code").ToString()
                Procedureocdes.dos = Format(dr("dos"), "MM-dd-yyyy")
                Procedureocdes.amtcharge = String.Format("{0:n2}", dr("amtcharge"))
                Procedureocdes.payamt = String.Format("{0:n2}", dr("payamt"))
                Procedureocdes.allowedamt = String.Format("{0:n2}", dr("allowedamt"))
                Procedureocdes.edi_era_clm_det_id = dr("edi_era_clm_det_id").ToString()
                Procedureocdes.ErrMsg = "SUCCESS"
                ProcedureocdesList.Add(Procedureocdes)
            Next

        Catch ex As Exception
            Procedureocdes = New Procedureocdes
            Procedureocdes.ErrMsg = ex.Message.Replace("""", "'")
            ProcedureocdesList.Add(Procedureocdes)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try

        Return ProcedureocdesList
    End Function

    Public Class Procedureocdes
        Private _proc_code As String
        Private _ErrMsg As String
        Private _dos As String
        Private _amtcharge As String
        Private _payamt As String
        Private _allowedamt As String
        Private _edi_era_clm_hdr_id As String
        Private _edi_era_clm_det_id As String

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
        Public Property proc_code As String
            Get
                Return Me._proc_code
            End Get
            Set(ByVal value As String)
                If Me._proc_code <> value Then
                    Me._proc_code = value
                End If
            End Set
        End Property
        Public Property dos As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property
        Public Property amtcharge As String
            Get
                Return Me._amtcharge
            End Get
            Set(ByVal value As String)
                If Me._amtcharge <> value Then
                    Me._amtcharge = value
                End If
            End Set
        End Property
        Public Property payamt As String
            Get
                Return Me._payamt
            End Get
            Set(ByVal value As String)
                If Me._payamt <> value Then
                    Me._payamt = value
                End If
            End Set
        End Property
        Public Property allowedamt As String
            Get
                Return Me._allowedamt
            End Get
            Set(ByVal value As String)
                If Me._allowedamt <> value Then
                    Me._allowedamt = value
                End If
            End Set
        End Property
        Public Property edi_era_clm_hdr_id As String
            Get
                Return Me._edi_era_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._edi_era_clm_hdr_id <> value Then
                    Me._edi_era_clm_hdr_id = value
                End If
            End Set
        End Property
        Public Property edi_era_clm_det_id As String
            Get
                Return Me._edi_era_clm_det_id
            End Get
            Set(ByVal value As String)
                If Me._edi_era_clm_det_id <> value Then
                    Me._edi_era_clm_det_id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroupcode(ByVal edi_era_clm_det_id As String) As System.Collections.Generic.IList(Of GroupCodes)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim GroupCodes As New GroupCodes
        Dim query As String = String.Empty
        Dim GroupCodesList As New System.Collections.Generic.List(Of GroupCodes)
        If HttpContext.Current.Session("username") Is Nothing Then
            GroupCodes = New GroupCodes
            GroupCodes.ErrMsg = "Session Expired"
            GroupCodesList.Add(GroupCodes)
            Return GroupCodesList
        End If
        Try
            query = " SELECT " & _
                                                     " eecda.edi_era_clm_dtl_adj_id " & _
                                                     " , eecda.adj_grp_code            adj_grp_code " & _
                                                     " , eecda.adj_reason_code     adj_reason_code " & _
                                                     " , eecda.adj_amount          adj_amount " & _
                                                     " , eecda.edi_era_clm_det_id " & _
                                            " FROM " & _
                                                    " edi_era_clm_dtl_adjustments   eecda " & _
                                            " WHERE " & _
                                                    " eecda.edi_era_clm_det_id = " & edi_era_clm_det_id & _
                                            " ORDER BY " & _
                                                    " eecda.edi_era_clm_dtl_adj_id "
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                GroupCodes = New GroupCodes
                GroupCodes.adj_grp_code = dr("adj_grp_code").ToString()
                GroupCodes.adj_reason_code = dr("adj_reason_code").ToString()
                GroupCodes.adj_amount = String.Format("{0:n2}", dr("adj_amount"))
                GroupCodes.edi_era_clm_det_id = dr("edi_era_clm_det_id").ToString()
                GroupCodes.ErrMsg = "SUCCESS"
                GroupCodesList.Add(GroupCodes)
            Next

        Catch ex As Exception
            GroupCodes = New GroupCodes
            GroupCodes.ErrMsg = ex.Message.Replace("""", "'")
            GroupCodesList.Add(GroupCodes)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try

        Return GroupCodesList
    End Function

    Public Class GroupCodes
        Private _adj_grp_code As String
        Private _adj_reason_code As String
        Private _adj_amount As String
        Private _ErrMsg As String
        Private _edi_era_clm_det_id As String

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
        Public Property adj_grp_code As String
            Get
                Return Me._adj_grp_code
            End Get
            Set(ByVal value As String)
                If Me._adj_grp_code <> value Then
                    Me._adj_grp_code = value
                End If
            End Set
        End Property
        Public Property adj_reason_code As String
            Get
                Return Me._adj_reason_code
            End Get
            Set(ByVal value As String)
                If Me._adj_reason_code <> value Then
                    Me._adj_reason_code = value
                End If
            End Set
        End Property
        Public Property adj_amount As String
            Get
                Return Me._adj_amount
            End Get
            Set(ByVal value As String)
                If Me._adj_amount <> value Then
                    Me._adj_amount = value
                End If
            End Set
        End Property
        Public Property edi_era_clm_det_id As String
            Get
                Return Me._edi_era_clm_det_id
            End Get
            Set(ByVal value As String)
                If Me._edi_era_clm_det_id <> value Then
                    Me._edi_era_clm_det_id = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPostERABtn(ByVal edi_era_clm_hdr_id As String, ByVal edi_era_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim retval As String
        Dim ErrMsg As New OracleParameter
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("PM_INV_PKG.POST_ERA_DATA", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_EDI_ERA_ID", OracleType.Number, 10).Value = edi_era_id
            cmd.Parameters.Add("P_EDI_ERA_CLM_HDR_ID", OracleType.VarChar, 1000).Value = edi_era_clm_hdr_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020
            retval = "SUCCESS"

            If ErrMsg.Value <> "SUCCESS" Then
                retval = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            retval = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retval
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPostedClaims(ByVal pm_rec_id As String, ByVal sortExpression As String, ByVal filterExp As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PostedClaims)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String
        Dim PostedClaims As New PostedClaims
        Dim PostedClaimsList As New System.Collections.Generic.List(Of PostedClaims)
        Dim filterExpressionVal As String = ""
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            PostedClaims = New PostedClaims
            PostedClaims.ErrMsg = "Session Expired"
            PostedClaimsList.Add(PostedClaims)
            Return PostedClaimsList
        End If

        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression
        Else
            sortExpression = " ORDER BY claimNo "
        End If

        For Each expression As GridFilterExpression In filterExp
            If expression.FieldName = "provName" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(provName)"
                End If
            End If

            If expression.FieldName = "dos" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal.ToUpper
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                                " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER (" & sortExpression & ")  rnum " &
                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                 " FROM ( SELECT " &
                                                     " ach.amd_clm_hdr_id                                   claimNo " &
                                                     " , acr.charged                                        amtCharged " &
                                                     " , acr.billed                                         amtBilled " &
                                                     " , ( SELECT NVL(SUM(arcd_p.amount),0) FROM amd_claim_details acd_p JOIN amd_receipt_claim_details arcd_p ON (arcd_p.amd_clm_det_id = acd_p.amd_clm_det_id) WHERE acd_p.amd_clm_hdr_id = ach.amd_clm_hdr_id AND arcd_p.pm_rec_id = " & pm_rec_id & " AND arcd_p.allocation_type = 'PAYMENT')	payment_posted " &
                                                     " , ( SELECT NVL(SUM(arcd_a.amount),0) FROM amd_claim_details acd_a JOIN amd_receipt_claim_details arcd_a ON (arcd_a.amd_clm_det_id = acd_a.amd_clm_det_id) WHERE acd_a.amd_clm_hdr_id = ach.amd_clm_hdr_id AND arcd_a.pm_rec_id = " & pm_rec_id & " AND arcd_a.allocation_type = 'WRITEOFF')	adjustment_posted " &
                                                     " , ( SELECT NVL(SUM(acep.excess_amount),0) FROM amd_clm_excess_pymts acep WHERE acep.amd_clm_hdr_id = ach.amd_clm_hdr_id AND acep.pm_rec_id = " & pm_rec_id & " )   excess_amount " &
                                                     " , pm_inv_pkg.get_clm_open_amt( ach.amd_clm_hdr_id )	clm_open_amt " &
                                                     " , pm_pkg.get_student_name( ach.stu_id )		        studName " &
                                                     " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	    provName " &
                                                     " , ach.dos " &
                                                     " , ach.clm_payer_ctrl_num                             payerCtrlNum " &
                                                     " , ach.grp_id " &
                                                     " , grp.name " &
                                            " FROM " &
                                                     " amd_claim_hdrs           ach " &
                                                     " JOIN amd_claim_recons    acr ON (acr.amd_clm_hdr_id = ach.amd_clm_hdr_id) " &
                                                     " JOIN groups              grp ON (grp.grp_id = ach.grp_id) " &
                                            " WHERE " &
                                                     " EXISTS ( " &
                                                                      " SELECT " &
                                                                                    " 1 " &
                                                                      " FROM " &
                                                                           " amd_claim_details		acd " &
                                                                           " JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " &
                                                                      "WHERE " &
                                                                            " acd.amd_clm_hdr_id = ach.amd_clm_hdr_id " &
                                                                            " AND arcd.pm_rec_id = " & pm_rec_id &
                                                                 " )" &
                                            " UNION ALL " &
                                            " SELECT " &
                                            "       acep.amd_clm_hdr_id     claimNo " &
                                            "       , acr.charged           amtCharged " &
                                            "       , acr.billed            amtBilled " &
                                            "       , 0     payment_posted " &
                                            "       , 0     adjustment_posted " &
                                            "       , acep.excess_amount " &
                                            "       , pm_inv_pkg.get_clm_open_amt( acep.amd_clm_hdr_id )	clm_open_amt " &
                                            "       , pm_pkg.get_student_name( ach.stu_id )		            studName " &
                                            "       , pm_pkg.get_resource_name( ach.orig_pm_res_id )        provName " &
                                            "       , ach.dos " &
                                            "       , ach.clm_payer_ctrl_num                                payerCtrlNum " &
                                            "       , ach.grp_id " &
                                            "       , grp.name " &
                                            " FROM " &
                                            "       amd_clm_excess_pymts    acep " &
                                            "       JOIN amd_claim_hdrs     ach ON ( ach.amd_clm_hdr_id = acep.amd_clm_hdr_id ) " &
                                            "       JOIN amd_claim_recons   acr ON (acr.amd_clm_hdr_id = ach.amd_clm_hdr_id) " &
                                            "       JOIN groups             grp ON (grp.grp_id = ach.grp_id) " &
                                            " WHERE " &
                                            "       acep.pm_rec_id = " & pm_rec_id &
                                            "       AND NOT EXISTS ( " &
                                            "           SELECT " &
                                            "               1 " &
                                            "           FROM " &
                                            "               amd_claim_details		acd " &
                                            "               JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " &
                                            "           WHERE " &
                                            "               acd.amd_clm_hdr_id = ach.amd_clm_hdr_id " &
                                            "               AND arcd.pm_rec_id = " & pm_rec_id &
                                            "       )" &
                                            "  ) q " &
                                  " ) WHERE 1 = 1 " & l_filterExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                PostedClaims = New PostedClaims
                PostedClaims.claimNo = dr("claimNo").ToString()
                PostedClaims.payerCtrlNum = dr("payerCtrlNum").ToString()
                PostedClaims.dos = Format(dr("dos"), "MM-dd-yyyy")
                PostedClaims.amtCharged = String.Format("{0:n2}", dr("amtCharged"))
                PostedClaims.amtBilled = String.Format("{0:n2}", dr("amtBilled"))
                PostedClaims.payment_posted = String.Format("{0:n2}", dr("payment_posted"))
                PostedClaims.adjustment_posted = String.Format("{0:n2}", dr("adjustment_posted"))
                PostedClaims.clm_open_amt = String.Format("{0:n2}", dr("clm_open_amt"))
                PostedClaims.excess_amount = String.Format("{0:n2}", dr("excess_amount"))
                PostedClaims.provName = dr("provName").ToString()
                PostedClaims.studName = dr("studName").ToString()
                PostedClaims.grp_id = dr("grp_id").ToString()
                PostedClaims.name = dr("name").ToString()
                PostedClaims.rowCount = dr("rows_count").ToString()
                PostedClaims.ErrMsg = "SUCCESS"
                PostedClaimsList.Add(PostedClaims)
            Next

        Catch ex As Exception
            PostedClaims = New PostedClaims
            PostedClaims.ErrMsg = ex.Message.Replace("""", "'")
            PostedClaimsList.Add(PostedClaims)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try
        Return PostedClaimsList
    End Function

    Public Class PostedClaims
        Private _claimNo As String
        Private _payerCtrlNum As String
        Private _dos As String
        Private _amtCharged As String
        Private _amtBilled As String
        Private _payment_posted As String
        Private _adjustment_posted As String
        Private _clm_open_amt As String
        Private _excess_amount As String
        Private _provName As String
        Private _ErrMsg As String
        Private _studName As String
        Private _grp_id As String
        Private _name As String
        Private _rowCount As Int32
        Private _pm_rec_id As String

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
        Public Property claimNo As String
            Get
                Return Me._claimNo
            End Get
            Set(ByVal value As String)
                If Me._claimNo <> value Then
                    Me._claimNo = value
                End If
            End Set
        End Property
        Public Property payerCtrlNum As String
            Get
                Return Me._payerCtrlNum
            End Get
            Set(ByVal value As String)
                If Me._payerCtrlNum <> value Then
                    Me._payerCtrlNum = value
                End If
            End Set
        End Property
        Public Property dos As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property
        Public Property amtCharged As String
            Get
                Return Me._amtCharged
            End Get
            Set(ByVal value As String)
                If Me._amtCharged <> value Then
                    Me._amtCharged = value
                End If
            End Set
        End Property
        Public Property amtBilled As String
            Get
                Return Me._amtBilled
            End Get
            Set(ByVal value As String)
                If Me._amtBilled <> value Then
                    Me._amtBilled = value
                End If
            End Set
        End Property
        Public Property payment_posted As String
            Get
                Return Me._payment_posted
            End Get
            Set(ByVal value As String)
                If Me._payment_posted <> value Then
                    Me._payment_posted = value
                End If
            End Set
        End Property
        Public Property adjustment_posted As String
            Get
                Return Me._adjustment_posted
            End Get
            Set(ByVal value As String)
                If Me._adjustment_posted <> value Then
                    Me._adjustment_posted = value
                End If
            End Set
        End Property
        Public Property clm_open_amt As String
            Get
                Return Me._clm_open_amt
            End Get
            Set(ByVal value As String)
                If Me._clm_open_amt <> value Then
                    Me._clm_open_amt = value
                End If
            End Set
        End Property
        Public Property excess_amount As String
            Get
                Return Me._excess_amount
            End Get
            Set(ByVal value As String)
                If Me._excess_amount <> value Then
                    Me._excess_amount = value
                End If
            End Set
        End Property
        Public Property provName As String
            Get
                Return Me._provName
            End Get
            Set(ByVal value As String)
                If Me._provName <> value Then
                    Me._provName = value
                End If
            End Set
        End Property
        Public Property studName As String
            Get
                Return Me._studName
            End Get
            Set(ByVal value As String)
                If Me._studName <> value Then
                    Me._studName = value
                End If
            End Set
        End Property
        Public Property pm_rec_id As String
            Get
                Return Me._pm_rec_id
            End Get
            Set(ByVal value As String)
                If Me._pm_rec_id <> value Then
                    Me._pm_rec_id = value
                End If
            End Set
        End Property
        Public Property grp_id As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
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
        Public Property rowCount As String
            Get
                Return Me._rowCount
            End Get
            Set(ByVal value As String)
                If Me._rowCount <> value Then
                    Me._rowCount = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCPTcodePostedclaim(ByVal claimNo As String, ByVal pm_rec_id As String, ByVal itemID As String) As System.Collections.Generic.IList(Of PostedCPTCode)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String
        Dim PostedCPTCode As New PostedCPTCode
        Dim PostedCPTCodeList As New System.Collections.Generic.List(Of PostedCPTCode)

        If HttpContext.Current.Session("username") Is Nothing Then
            PostedCPTCode = New PostedCPTCode
            PostedCPTCode.ErrMsg = "Session Expired"
            PostedCPTCodeList.Add(PostedCPTCode)
            Return PostedCPTCodeList
        End If

        Try
            query = " SELECT " & _
                                                    "  acd.amd_clm_det_id                                  claimdetno " & _
                                                    " , ach.dos                                             dos " & _
                                                    " , (acd.amount_charged * acd.units)                    amtCharge " & _
                                                    " , acd.entered_prc_code                                procCode " & _
                                                    " , ( SELECT NVL(SUM(arcd_p.amount), 0) FROM amd_receipt_claim_details arcd_p WHERE arcd_p.amd_clm_det_id = acd.amd_clm_det_id AND arcd_p.pm_rec_id = " & pm_rec_id & " AND arcd_p.allocation_type='PAYMENT')  paid_amt " & _
                                                    " , ( SELECT NVL(SUM(arcd_a.amount), 0) FROM amd_receipt_claim_details arcd_a WHERE arcd_a.amd_clm_det_id = acd.amd_clm_det_id AND arcd_a.pm_rec_id = " & pm_rec_id & " AND arcd_a.allocation_type='WRITEOFF')  adj_amt " & _
                                                    " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                    " , acd.posting_status " & _
                                                    " , ach.amd_clm_hdr_id " & _
                                                    " , acd.bill_method                                     billMethod " & _
                                          " FROM " & _
                                                   " amd_claim_hdrs ach " & _
                                                   " JOIN amd_claim_details acd ON (acd.amd_clm_hdr_id=ach.amd_clm_hdr_id) " & _
                                      " WHERE " & _
                                                   " ach.amd_clm_hdr_id = " & claimNo & _
                                        " ORDER BY " & _
                                                    " DECODE(acd.bill_method, 'I', '1', acd.bill_method), amtCharge desc"

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                PostedCPTCode = New PostedCPTCode
                PostedCPTCode.procCode = dr("procCode").ToString()
                PostedCPTCode.dos = Format(dr("dos"), "MM-dd-yyyy")
                PostedCPTCode.amtCharge = String.Format("{0:n2}", dr("amtCharge"))
                PostedCPTCode.paid_amt = String.Format("{0:n2}", dr("paid_amt"))
                PostedCPTCode.adj_amt = String.Format("{0:n2}", dr("adj_amt"))
                PostedCPTCode.clmDetOpenAmt = String.Format("{0:n2}", dr("clmDetOpenAmt"))
                PostedCPTCode.claimdetno = dr("claimdetno").ToString()
                PostedCPTCode.billMethod = dr("billMethod").ToString()
                PostedCPTCode.itemID = itemID
                PostedCPTCode.ErrMsg = "SUCCESS"
                PostedCPTCodeList.Add(PostedCPTCode)
            Next

        Catch ex As Exception
            PostedCPTCode = New PostedCPTCode
            PostedCPTCode.ErrMsg = ex.Message.Replace("""", "'")
            PostedCPTCodeList.Add(PostedCPTCode)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PostedCPTCodeList
    End Function

    Public Class PostedCPTCode
        Private _procCode As String
        Private _dos As String
        Private _amtCharge As String
        Private _paid_amt As String
        Private _adj_amt As String
        Private _clmDetOpenAmt As String
        Private _claimdetno As String
        Private _billMethod As String
        Private _itemID As String
        Private _ErrMsg As String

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
        Public Property procCode As String
            Get
                Return Me._procCode
            End Get
            Set(ByVal value As String)
                If Me._procCode <> value Then
                    Me._procCode = value
                End If
            End Set
        End Property
        Public Property dos As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property
        Public Property amtCharge As String
            Get
                Return Me._amtCharge
            End Get
            Set(ByVal value As String)
                If Me._amtCharge <> value Then
                    Me._amtCharge = value
                End If
            End Set
        End Property
        Public Property paid_amt As String
            Get
                Return Me._paid_amt
            End Get
            Set(ByVal value As String)
                If Me._paid_amt <> value Then
                    Me._paid_amt = value
                End If
            End Set
        End Property
        Public Property adj_amt As String
            Get
                Return Me._adj_amt
            End Get
            Set(ByVal value As String)
                If Me._adj_amt <> value Then
                    Me._adj_amt = value
                End If
            End Set
        End Property
        Public Property clmDetOpenAmt As String
            Get
                Return Me._clmDetOpenAmt
            End Get
            Set(ByVal value As String)
                If Me._clmDetOpenAmt <> value Then
                    Me._clmDetOpenAmt = value
                End If
            End Set
        End Property
        Public Property claimdetno As String
            Get
                Return Me._claimdetno
            End Get
            Set(ByVal value As String)
                If Me._claimdetno <> value Then
                    Me._claimdetno = value
                End If
            End Set
        End Property
        Public Property billMethod As String
            Get
                Return Me._billMethod
            End Get
            Set(ByVal value As String)
                If Me._billMethod <> value Then
                    Me._billMethod = value
                End If
            End Set
        End Property
        Public Property itemID As String
            Get
                Return Me._itemID
            End Get
            Set(ByVal value As String)
                If Me._itemID <> value Then
                    Me._itemID = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetallocationCodes(ByVal claimdetno As String, ByVal pm_rec_id As String, ByVal itemID As String) As System.Collections.Generic.IList(Of PostedAllocationCodes)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String
        Dim PostedAllocationCodes As New PostedAllocationCodes
        Dim PostedAllocationCodesList As New System.Collections.Generic.List(Of PostedAllocationCodes)

        If HttpContext.Current.Session("username") Is Nothing Then
            PostedAllocationCodes = New PostedAllocationCodes
            PostedAllocationCodes.ErrMsg = "Session Expired"
            PostedAllocationCodesList.Add(PostedAllocationCodes)
            Return PostedAllocationCodesList
        End If

        Try
            query = "    SELECT " & _
                                                          " arcd.amd_rec_clm_det_id " & _
                                                          " , arcd.allocation_code    allocation_code" & _
                                                          " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY HH:MI:SS AM') allocation_date " & _
                                                          " , arcd.allocation_type " & _
                                                          " , arcd.amount " & _
                                                          " , arcd.txn_type " & _
                                                          " , arcd.orig_amd_rec_clm_det_id " & _
                                                          " , arcd.memo " & _
                                                          " , acd.amd_clm_det_id " & _
                                                          " , DECODE(" & _
                                                          "     arcd.txn_type" & _
                                                          "         , 'VOID'" & _
                                                          "             , 'DONT_SHOW' " & _
                                                          "         , DECODE(" & _
                                                          "             (SELECT COUNT(*) FROM amd_receipt_claim_details arcd_v WHERE arcd_v.orig_amd_rec_clm_det_id = arcd.amd_rec_clm_det_id)" & _
                                                          "                 , 0" & _
                                                          "                 ,'SHOW'" & _
                                                          "                 , 'DONT_SHOW'" & _
                                                          "     ))  showVoidBtn " & _
                                                          " , arcd.last_updated_by " & _
                                           " FROM " & _
                                                          " amd_claim_details acd " & _
                                                          " JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                          " JOIN pm_receipts pr ON ( pr.pm_rec_id = arcd.pm_rec_id ) " & _
                                         " WHERE " & _
                                                         " acd.amd_clm_det_id = " & claimdetno & _
                                                         " AND arcd.pm_rec_id = " & pm_rec_id & _
                                                         " AND arcd.allocation_Type IN ('PAYMENT','WRITEOFF') " & _
                                         " ORDER BY " & _
                                                         "allocation_date, allocation_type, txn_type "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                PostedAllocationCodes = New PostedAllocationCodes
                PostedAllocationCodes.allocation_code = dr("allocation_code").ToString()
                PostedAllocationCodes.allocation_date = dr("allocation_date").ToString()
                PostedAllocationCodes.amount = String.Format("{0:n2}", dr("amount"))
                If dr("txn_type").ToString <> "" Then
                    PostedAllocationCodes.txn_type = dr("txn_type").ToString()
                End If
                PostedAllocationCodes.allocation_type = dr("allocation_type").ToString()
                PostedAllocationCodes.amd_rec_clm_det_id = dr("amd_rec_clm_det_id").ToString()
                If dr("orig_amd_rec_clm_det_id").ToString <> "" Then
                    PostedAllocationCodes.orig_amd_rec_clm_det_id = dr("orig_amd_rec_clm_det_id").ToString()
                End If
                PostedAllocationCodes.last_updated_by = dr("last_updated_by").ToString()
                If dr("memo").ToString <> "" Then
                    PostedAllocationCodes.memo = dr("memo").ToString()
                End If
                PostedAllocationCodes.itemID = itemID
                PostedAllocationCodes.show_void_button = dr("showVoidBtn").ToString()
                PostedAllocationCodes.ErrMsg = "SUCCESS"
                PostedAllocationCodesList.Add(PostedAllocationCodes)
            Next

        Catch ex As Exception
            PostedAllocationCodes = New PostedAllocationCodes
            PostedAllocationCodes.ErrMsg = ex.Message.Replace("""", "'")
            PostedAllocationCodesList.Add(PostedAllocationCodes)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PostedAllocationCodesList
    End Function

    Public Class PostedAllocationCodes
        Private _allocation_code As String
        Private _allocation_date As String
        Private _amount As String
        Private _txn_type As String
        Private _allocation_type As String
        Private _amd_rec_clm_det_id As String
        Private _orig_amd_rec_clm_det_id As String
        Private _last_updated_by As String
        Private _memo As String
        Private _itemID As String
        Private _show_void_button As String
        Private _ErrMsg As String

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
        Public Property allocation_code As String
            Get
                Return Me._allocation_code
            End Get
            Set(ByVal value As String)
                If Me._allocation_code <> value Then
                    Me._allocation_code = value
                End If
            End Set
        End Property
        Public Property allocation_date As String
            Get
                Return Me._allocation_date
            End Get
            Set(ByVal value As String)
                If Me._allocation_date <> value Then
                    Me._allocation_date = value
                End If
            End Set
        End Property
        Public Property amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property
        Public Property txn_type As String
            Get
                Return Me._txn_type
            End Get
            Set(ByVal value As String)
                If Me._txn_type <> value Then
                    Me._txn_type = value
                End If
            End Set
        End Property
        Public Property amd_rec_clm_det_id As String
            Get
                Return Me._amd_rec_clm_det_id
            End Get
            Set(ByVal value As String)
                If Me._amd_rec_clm_det_id <> value Then
                    Me._amd_rec_clm_det_id = value
                End If
            End Set
        End Property
        Public Property allocation_type As String
            Get
                Return Me._allocation_type
            End Get
            Set(ByVal value As String)
                If Me._allocation_type <> value Then
                    Me._allocation_type = value
                End If
            End Set
        End Property
        Public Property last_updated_by As String
            Get
                Return Me._last_updated_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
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
        Public Property itemID As String
            Get
                Return Me._itemID
            End Get
            Set(ByVal value As String)
                If Me._itemID <> value Then
                    Me._itemID = value
                End If
            End Set
        End Property
        Public Property orig_amd_rec_clm_det_id As String
            Get
                Return Me._orig_amd_rec_clm_det_id
            End Get
            Set(ByVal value As String)
                If Me._orig_amd_rec_clm_det_id <> value Then
                    Me._orig_amd_rec_clm_det_id = value
                End If
            End Set
        End Property
        Public Property show_void_button As String
            Get
                Return Me._show_void_button
            End Get
            Set(ByVal value As String)
                If Me._show_void_button <> value Then
                    Me._show_void_button = value
                End If
            End Set
        End Property
    End Class

    ' PostERAClaims tab - End - Nandhini

    ' Report Tab - Karthik - Begin
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBankAccnts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = "Session Expired"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String
        If (context("GroupID") = "") Then
            query = " SELECT " & _
                           " pm_grp_bnk_acc_id " & _
                           " , bank_name " & _
                           " , bank_acc_num " & _
                           " , account_holder " & _
                           " , from_date " & _
                           " , to_date " & _
                " FROM " & _
                            " pm_group_bank_accounts pgba " & _
                " WHERE " & _
                            " ((pgba.to_date IS NOT NULL AND TRUNC(SYSDATE) BETWEEN pgba.from_date AND pgba.to_date) " & _
                            " OR (pgba.to_date IS NULL AND TRUNC(SYSDATE) BETWEEN pgba.from_date AND TRUNC(SYSDATE) )) " & _
                " ORDER BY " & _
                            " from_date,bank_name "
        Else
            query = " SELECT " & _
                           " pgba.pm_grp_bnk_acc_id " & _
                           " , pgba.bank_name " & _
                           " , pgba.bank_acc_num " & _
                           " , pgba.account_holder " & _
                           " , pgba.from_date " & _
                           " , pgba.to_date " & _
                " FROM " & _
                            " pm_group_bank_accounts pgba " & _
                            " JOIN group_amd_billing_info gabi ON (pgba.grp_amd_bil_info_id = gabi.grp_amd_bil_info_id) " & _
                " WHERE " & _
                            " gabi.grp_id = " & context("GroupID") & _
                            " AND ((pgba.to_date IS NOT NULL AND TRUNC(SYSDATE) BETWEEN pgba.from_date AND pgba.to_date) " & _
                            " OR (pgba.to_date IS NULL AND TRUNC(SYSDATE) BETWEEN pgba.from_date AND TRUNC(SYSDATE) )) " & _
                " ORDER BY " & _
                            " from_date,bank_name "
        End If


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            con.Open()
            daStud.Fill(dtStud)
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()

                itemData.Text = dtRow("bank_name").ToString()
                itemData.Value = dtRow("pm_grp_bnk_acc_id").ToString()
                itemData.Attributes("Accnum") = dtRow("bank_acc_num").ToString()
                itemData.Attributes("AccHolder") = dtRow("account_holder").ToString()
                itemData.Attributes("EffDate") = Format(dtRow("from_date"), "MM-dd-yyyy")
                If dtRow("to_date").ToString() <> "" Then
                    itemData.Attributes("TermDate") = Format(dtRow("to_date"), "MM-dd-yyyy")
                Else
                    itemData.Attributes("TermDate") = ""
                End If
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReportGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = "Session Expired"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""
        Dim grpWhere As String = ""
        Dim bnkWhere As String = ""

        If context("matchStr") <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            grpWhere = " ( g.grp_num LIKE '" & matchStr & "' OR g.name LIKE '" & matchStr & "' )" & _
                        " AND "
        End If

        If context("BankID") <> "" Then
            bnkWhere = " AND pgba.pm_grp_bnk_acc_id = " & context("BankID")
        End If

        If context("BankID") <> "" Or context("matchStr") <> "" Then
            query = " SELECT " & _
                                " g.grp_num || ' (' || g.name || ') '  grpName " & _
                                " , g.grp_id " & _
                                " , g.grp_num " & _
                                " , g.name " & _
                                " , gabi.bill_through_amd_flag " & _
                    " FROM " & _
                                " groups g " & _
                                " JOIN group_amd_billing_info  gabi ON (g.grp_id=gabi.grp_id)" & _
                    " WHERE " & _
                                grpWhere & _
                                "   ( " & _
                                "   gabi.ads_billing_method <>  'NONE' " & _
                                "   OR" & _
                                "   gabi.medical_billing_method <> 'NONE' " & _
                                "   OR " & _
                                "   gabi.counsel_billing_method <> 'NONE' " & _
                                "   )" & _
                                "   AND EXISTS ( " & _
                                "       SELECT " & _
                                "           1 " & _
                                "       FROM " & _
                                "           pm_group_bank_accounts pgba " & _
                                "       WHERE " & _
                                "           gabi.grp_amd_bil_info_id = pgba.grp_amd_bil_info_id " & _
                                            bnkWhere & _
                                "   ) " & _
                    " ORDER BY " & _
                                " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                con.Open()
                daStud.Fill(dtStud)

                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("bill_through_amd_flag") = dtRow("bill_through_amd_flag").ToString()
                    itemData.Attributes("grpID") = dtRow("grp_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function
    ' Report Tab - Karthik - End

    ' Query Tab - Karthik - Begin
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetRecApp(ByVal pm_rec_id As String) As System.Collections.Generic.IList(Of RecApp)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daRecApp As New OracleDataAdapter
        Dim dsRepApp As New DataSet()
        Dim RecApp As New RecApp
        Dim query As String = String.Empty
        Dim RecAppList As New System.Collections.Generic.List(Of RecApp)
        If HttpContext.Current.Session("username") Is Nothing Then
            RecApp = New RecApp
            RecApp.ErrMsg = "Session Expired"
            RecAppList.Add(RecApp)
            Return RecAppList
        End If
        Try
            query = " SELECT " & _
                                                         " pra.pm_rec_applied_amount " & _
                                                         " , pra.amd_batch_number " & _
                                                         " , pra.amd_batch_date " & _
                                                         " , pra.applied_to " & _
                                                " FROM " & _
                                                         " pm_receipt_applications   pra " & _
                                                " WHERE " & _
                                                      " pra.pm_rec_id =  " & pm_rec_id & _
                                                " ORDER BY " & _
                                                      " pra.amd_batch_date "
            cmd = New OracleCommand(query, con)
            daRecApp.SelectCommand = cmd
            daRecApp.Fill(dsRepApp)

            For Each dr As DataRow In dsRepApp.Tables(0).Rows
                RecApp = New RecApp
                RecApp.amount = dr("pm_rec_applied_amount").ToString()
                RecApp.amd_batch = dr("amd_batch_number").ToString()
                RecApp.amd_date = Format(dr("amd_batch_date"), "MM-dd-yyyy").ToString
                RecApp.applied_to = dr("applied_to").ToString()
                RecApp.ErrMsg = "SUCCESS"
                RecAppList.Add(RecApp)
            Next

        Catch ex As Exception
            RecApp = New RecApp
            RecApp.ErrMsg = ex.Message.Replace("""", "'")
            RecAppList.Add(RecApp)
        Finally
            dsRepApp.Clear()
            daRecApp.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try

        Return RecAppList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ShowAmdOrSoftcare(ByVal PmRecID As Int32) As String
        Dim Con As OracleConnection
        Dim Cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result = "SUCCESS|"

        Con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Con.Open()
            Dim query As String = " SELECT " & _
                                         " DECODE( " & _
                                              " ( SELECT COUNT(*) FROM amd_receipt_claim_details WHERE pm_rec_id = " & PmRecID & " ) " & _
                                              " , 0 " & _
                                              " , DECODE ( " & _
                                                              " ( SELECT COUNT(*) FROM pm_receipt_applications WHERE pm_rec_id = " & PmRecID & " ) " & _
                                                              " , 0 " & _
                                                              " , 'AMD_RECEIPT_CLAIM_DETAILS' " & _
                                                              " , 'PM_RECEIPT_APPLICATIONS' " & _
                                                              " ) " & _
                                               " , 'AMD_RECEIPT_CLAIM_DETAILS' " & _
                                               " ) " & _
                                    " FROM " & _
                                            " DUAL "

            Cmd = New OracleCommand(query, Con)
            result = result + Cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            Cmd.Dispose()
            Con.Close()
        End Try

        Return result
    End Function

    Public Class RecApp
        Private _amount As String
        Private _amd_batch As String
        Private _amd_date As String
        Private _applied_to As String
        Private _ErrMsg As String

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
        Public Property amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property
        Public Property amd_batch As String
            Get
                Return Me._amd_batch
            End Get
            Set(ByVal value As String)
                If Me._amd_batch <> value Then
                    Me._amd_batch = value
                End If
            End Set
        End Property
        Public Property amd_date As String
            Get
                Return Me._amd_date
            End Get
            Set(ByVal value As String)
                If Me._amd_date <> value Then
                    Me._amd_date = value
                End If
            End Set
        End Property
        Public Property applied_to As String
            Get
                Return Me._applied_to
            End Get
            Set(ByVal value As String)
                If Me._applied_to <> value Then
                    Me._applied_to = value
                End If
            End Set
        End Property
    End Class
    ' Query Tab - Karthik - End

    ' Reverse Claims - Karthik - Begin 
    <WebMethod(EnableSession:=True)>
    Public Shared Function BindReverseClaimDetails(ByVal claimNo As String) As Generic.List(Of NotPostedClaimDetails)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ClaimDetList As New System.Collections.Generic.List(Of NotPostedClaimDetails)
        Dim daClaimDetails As New OracleDataAdapter
        Dim dtClaimDetails As New DataTable
        Dim l_clmDt As New NotPostedClaimDetails

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_clmDt = New NotPostedClaimDetails
            l_clmDt.ErrMsg = "Session Expired"
            ClaimDetList.Add(l_clmDt)
            Return ClaimDetList
        End If

        Try
            query = " SELECT " & _
                                                       " * " & _
                                               " FROM " & _
                                                   " ( " & _
                                                        " SELECT " & _
                                                                   " acd.amd_clm_det_id                            amdClmDetID " & _
                                                                   " , acd.entered_prc_code                        procCode " & _
                                                                   " , (acd.amount_charged * acd.units)            amtCharged " & _
                                                                   " , acd.posting_status " & _
                                                                   " , arcd.allocation_code " & _
                                                                   " , SUM(arcd.amount)                            amount  " & _
                                                                   " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                                   " , acd.bill_method                              billMethod " & _
                                                         " FROM " & _
                                                                   " amd_claim_details 		acd " & _
                                                                   " LEFT JOIN amd_receipt_claim_details	arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                         " WHERE " & _
                                                                   " acd.amd_clm_hdr_id = " & claimNo & _
                                                         " GROUP BY " & _
                                                                    " acd.amd_clm_det_id, acd.dos_from, acd.entered_prc_code, acd.amount_charged, acd.units, acd.posting_status, acd.bill_method, arcd.allocation_code " & _
                                                       " ) " & _
                                                       " PIVOT ( " & _
                                                                   " max(amount) " & _
                                                       " FOR " & _
                                                                " allocation_code IN ('ALLOW' ALLOWED, '45' DISCOUNT, 'PI' INS_PAID, '3' CO_PAY, '1' DEDUCTIBLE, '2' CO_INS)) " & _
                                                        " ORDER BY " & _
                                                            " DECODE(billMethod, 'I', '1', billMethod), amdClmDetID "

            con.Open()
            cmd = New OracleCommand(query, con)
            daClaimDetails.SelectCommand = cmd
            daClaimDetails.Fill(dtClaimDetails)

            For Each drClm As DataRow In dtClaimDetails.Rows
                l_clmDt = New NotPostedClaimDetails
                l_clmDt.amdClmDetID = drClm("amdClmDetID").ToString
                l_clmDt.procCode = drClm("procCode").ToString
                l_clmDt.amtCharged = FormatNumber(drClm("amtCharged").ToString, 2)
                If drClm("ALLOWED") Is DBNull.Value Then
                    l_clmDt.allowedAmt = " "
                Else
                    l_clmDt.allowedAmt = FormatNumber(drClm("ALLOWED"), 2)
                End If
                If drClm("DISCOUNT") Is DBNull.Value Then
                    l_clmDt.provAdjDisc = " "
                Else
                    l_clmDt.provAdjDisc = FormatNumber(drClm("DISCOUNT"), 2)
                End If
                If drClm("INS_PAID") Is DBNull.Value Then
                    l_clmDt.insPaid = " "
                Else
                    l_clmDt.insPaid = FormatNumber(drClm("INS_PAID"), 2)
                End If
                If drClm("CO_PAY") Is DBNull.Value Then
                    l_clmDt.Copay = " "
                Else
                    l_clmDt.Copay = FormatNumber(drClm("CO_PAY"), 2)
                End If
                If drClm("DEDUCTIBLE") Is DBNull.Value Then
                    l_clmDt.Deductibles = " "
                Else
                    l_clmDt.Deductibles = FormatNumber(drClm("DEDUCTIBLE"), 2)
                End If
                If drClm("CO_INS") Is DBNull.Value Then
                    l_clmDt.coIns = " "
                Else
                    l_clmDt.coIns = FormatNumber(drClm("CO_INS"), 2)
                End If
                l_clmDt.postingStatus = drClm("posting_status").ToString
                l_clmDt.billMethod = drClm("billMethod").ToString
                l_clmDt.clmDetOpenAmt = FormatNumber(drClm("clmDetOpenAmt").ToString, 2)
                l_clmDt.ErrMsg = "SUCCESS"
                ClaimDetList.Add(l_clmDt)
            Next
        Catch ex As Exception
            l_clmDt = New NotPostedClaimDetails
            l_clmDt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ClaimDetList.Add(l_clmDt)
        Finally
            daClaimDetails.Dispose()
            dtClaimDetails.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return ClaimDetList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReversedPymts(ByVal clm_det_id As String, ByVal pm_rec_id As String) As System.Collections.Generic.IList(Of RevPymts)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daRevPymts As New OracleDataAdapter
        Dim dsRevPymts As New DataSet()
        Dim RevPymts As New RevPymts
        Dim query As String = String.Empty
        Dim RevPymtList As New System.Collections.Generic.List(Of RevPymts)
        If HttpContext.Current.Session("username") Is Nothing Then
            RevPymts = New RevPymts
            RevPymts.ErrMsg = "Session Expired"
            RevPymtList.Add(RevPymts)
            Return RevPymtList
        End If
        Try
            query = " SELECT " & _
                                                       " arcd.allocation_code " & _
                                                       " , arcd.amount " & _
                                                       " , TO_CHAR(arcd.allocation_date,'MM-DD-YYYY HH:MI:SS AM') allocation_date " & _
                                             " FROM " & _
                                                       " amd_receipt_claim_details arcd " & _
                                             " WHERE " & _
                                                       " arcd.amd_clm_det_id = " & clm_det_id & _
                                                       " AND arcd.pm_rec_id = " & pm_rec_id & _
                                                       " AND arcd.txn_type = 'REVERSE'" & _
                                            " ORDER BY arcd.allocation_date DESC "

            cmd = New OracleCommand(query, con)
            daRevPymts.SelectCommand = cmd
            daRevPymts.Fill(dsRevPymts)

            For Each dr As DataRow In dsRevPymts.Tables(0).Rows
                RevPymts = New RevPymts
                RevPymts.amount = dr("amount").ToString()
                RevPymts.allocCode = dr("allocation_code").ToString()
                RevPymts.allocDate = dr("allocation_date").ToString()
                RevPymts.ErrMsg = "SUCCESS"
                RevPymtList.Add(RevPymts)
            Next

        Catch ex As Exception
            RevPymts = New RevPymts
            RevPymts.ErrMsg = ex.Message.Replace("""", "'")
            RevPymtList.Add(RevPymts)
        Finally
            dsRevPymts.Clear()
            daRevPymts.Dispose()
            cmd.Dispose()
            con.Dispose()
        End Try

        Return RevPymtList
    End Function

    Public Class RevPymts
        Private _amount As String
        Private _allocDate As String
        Private _allocCode As String
        Private _ErrMsg As String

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
        Public Property amount As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property
        Public Property allocDate As String
            Get
                Return Me._allocDate
            End Get
            Set(ByVal value As String)
                If Me._allocDate <> value Then
                    Me._allocDate = value
                End If
            End Set
        End Property
        Public Property allocCode As String
            Get
                Return Me._allocCode
            End Get
            Set(ByVal value As String)
                If Me._allocCode <> value Then
                    Me._allocCode = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ReverseClaimDetail(ByVal clmDetID As Int32, ByVal clmHdrID As Int32, ByVal pm_rec_id As Int32, ByVal note As String) As String
        Dim Con As OracleConnection
        Dim Cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim ErrMsg As New OracleParameter

        Con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Con.Open()
            Cmd = New OracleCommand("PM_INV_PKG.REVERSE_AMD_CLM_DET", Con)
            Cmd.CommandType = Data.CommandType.StoredProcedure
            Cmd.Parameters.Add("P_AMD_CLM_DET_ID", OracleType.Number, 10).Value = clmDetID
            Cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = pm_rec_id
            Cmd.Parameters.Add("P_REVERSE_NOTE", OracleType.VarChar, 255).Value = note
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                Return "ERROR|" & ErrMsg.Value
            End If
        Catch ex As Exception
            Return "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            Cmd.Dispose()
            Con.Close()
        End Try

        If ErrMsg.Value.ToString = "SUCCESS" Then
            Try
                Con.Open()
                Cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", Con)
                Cmd.CommandType = Data.CommandType.StoredProcedure
                Cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrID
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
                ErrMsg.Direction = Data.ParameterDirection.Output
                Cmd.Parameters.Add(ErrMsg)
                Cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    Return "ERROR|" & ErrMsg.Value
                End If
            Catch ex As Exception
                Return "ERROR|" & ex.Message.ToString.Replace("""", "'")
            Finally
                Cmd.Dispose()
                Con.Close()
            End Try
        End If
        Return "SUCCESS"
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ReverseClaim(ByVal clmHdrID As Int32, ByVal pm_rec_id As Int32, ByVal note As String) As String
        Dim Con As OracleConnection
        Dim Cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim ErrMsg As New OracleParameter

        Con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Con.Open()
            Cmd = New OracleCommand("PM_INV_PKG.REVERSE_AMD_CLAIM", Con)
            Cmd.CommandType = Data.CommandType.StoredProcedure
            Cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrID
            Cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = pm_rec_id
            Cmd.Parameters.Add("P_REVERSE_NOTE", OracleType.VarChar, 255).Value = note
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                Return "ERROR|" & ErrMsg.Value
            End If
        Catch ex As Exception
            Return "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            Cmd.Dispose()
            Con.Close()
        End Try

        If ErrMsg.Value.ToString = "SUCCESS" Then
            Try
                Con.Open()
                Cmd = New OracleCommand("PM_AR_PKG.MNG_AR_CLAIM", Con)
                Cmd.CommandType = Data.CommandType.StoredProcedure
                Cmd.Parameters.Add("P_AMD_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrID
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)     ' kksri modified on 3/25/2020
                ErrMsg.Direction = Data.ParameterDirection.Output
                Cmd.Parameters.Add(ErrMsg)
                Cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    Return "ERROR|" & ErrMsg.Value
                End If
            Catch ex As Exception
                Return "ERROR|" & ex.Message.ToString.Replace("""", "'")
            Finally
                Cmd.Dispose()
                Con.Close()
            End Try
        End If
        Return "SUCCESS"
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetRevClaimDetails(ByVal clm_det_id As String) As Generic.List(Of NotPostedClaimDetails)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ClaimDetList As New System.Collections.Generic.List(Of NotPostedClaimDetails)
        Dim daClaimDetails As New OracleDataAdapter
        Dim dtClaimDetails As New DataTable
        Dim l_clmDt As New NotPostedClaimDetails

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_clmDt = New NotPostedClaimDetails
            l_clmDt.ErrMsg = "Session Expired"
            ClaimDetList.Add(l_clmDt)
            Return ClaimDetList
        End If

        Try
            query = " SELECT " &
                                                    " acd.amd_clm_det_id                                    amdClmDetID " &
                                                    " , acd.entered_prc_code                                procCode " &
                                                    " , (acd.amount_charged * acd.units)                    amtCharged " &
                                                    " , acd.posting_status " &
                                                    " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " &
                                                    " , acd.bill_method                                      billMethod " &
                                            " FROM " &
                                                    " amd_claim_details 		acd " &
                                            " WHERE " &
                                                    " acd.amd_clm_det_id = " & clm_det_id &
                                            " ORDER BY " &
                                                    " DECODE(acd.bill_method, 'I', '1', acd.bill_method), acd.amd_clm_det_id "

            con.Open()
            cmd = New OracleCommand(query, con)
            daClaimDetails.SelectCommand = cmd
            daClaimDetails.Fill(dtClaimDetails)

            For Each drClm As DataRow In dtClaimDetails.Rows
                l_clmDt = New NotPostedClaimDetails
                l_clmDt.amdClmDetID = drClm("amdClmDetID").ToString
                l_clmDt.procCode = drClm("procCode").ToString
                l_clmDt.amtCharged = FormatNumber(drClm("amtCharged").ToString, 2)
                l_clmDt.allowedAmt = FormatNumber(0, 2)
                l_clmDt.provAdjDisc = FormatNumber(0, 2)
                l_clmDt.insPaid = FormatNumber(0, 2)
                l_clmDt.Copay = FormatNumber(0, 2)
                l_clmDt.Deductibles = FormatNumber(0, 2)
                l_clmDt.coIns = FormatNumber(0, 2)
                l_clmDt.postingStatus = drClm("posting_status").ToString
                l_clmDt.billMethod = drClm("billMethod").ToString
                l_clmDt.clmDetOpenAmt = FormatNumber(drClm("clmDetOpenAmt").ToString, 2)
                l_clmDt.insPaidMemo = ""
                l_clmDt.copayMemo = ""
                l_clmDt.dedMemo = ""
                l_clmDt.CoInsMemo = ""
                l_clmDt.ErrMsg = "SUCCESS"
                ClaimDetList.Add(l_clmDt)
            Next
        Catch ex As Exception
            l_clmDt = New NotPostedClaimDetails
            l_clmDt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ClaimDetList.Add(l_clmDt)
        Finally
            daClaimDetails.Dispose()
            dtClaimDetails.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return ClaimDetList
    End Function
    Protected Sub rgReceiptQuery_ExportCellFormatting(ByVal sender As Object, ByVal e As Telerik.Web.UI.ExportCellFormattingEventArgs) Handles rgReceiptQuery.ExportCellFormatting
        e.Cell.BorderWidth = "1"
    End Sub

    ' Reverse Claims - Karthik - End
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If Request("Context") = "View" Then
            tdAddRec.Style.Add("display", "none")
            tdBatSave.Style.Add("display", "none")
            tdBatCancel.Style.Add("display", "none")
            tdBatDel.Style.Add("display", "none")

            rgReceipts.MasterTableView.GetColumn("DelCmdClmn").Display = False
            rgReceipts.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            Dim cmdItem As GridCommandItem = TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lbAddNewRecordLink"), LinkButton)
            DirectCast(cmdItem.FindControl("ibRecAddNewRecord"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
            lnkinsBtn.Text = "Receipts"
            lnkinsBtn.OnClientClick = "return false"
            lnkinsBtn.Style.Add("Cursor", "default")

            rgReceiptImaging.MasterTableView.GetColumn("EditCmdClmn").Display = False
            Dim rgImagingEra As RadGrid = TryCast(ucImagingEra.FindControl("rwImagingEra").Controls(0).FindControl("rgImagingEra"), RadGrid)
            Dim rgDelinkEra As RadGrid = TryCast(ucImagingEra.FindControl("rwImagingEra").Controls(0).FindControl("rgDelinkERA"), RadGrid)
            rgImagingEra.MasterTableView.GetColumn("SelectColumn").Display = False
            rgDelinkEra.MasterTableView.GetColumn("Delink").Display = False

            rgReceiptPosting.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            Dim cmdPostingItem As GridCommandItem = TryCast(rgReceiptPosting.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdPostingItem.FindControl("ibPostSaveChanges"), ImageButton).Style.Add("display", "none")
            DirectCast(cmdPostingItem.FindControl("lbPostSaveChanges"), LinkButton).Style.Add("display", "none")
            DirectCast(cmdPostingItem.FindControl("ibPostCancelChanges"), ImageButton).Style.Add("display", "none")
            DirectCast(cmdPostingItem.FindControl("lbPostCancelChanges"), LinkButton).Style.Add("display", "none")
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunTelerikReport(ByVal paramlist As String, ByVal destFileFormat As String, ByVal destFileName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", destFileName, paramlist, destFileFormat)
        Return OutFileName
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub dgExcelGrid_ItemDataBound(ByVal sender As Object, ByVal e As DataGridItemEventArgs)
        If e.Item.ItemType = ListItemType.Item Or e.Item.ItemType = ListItemType.AlternatingItem Then
            e.Item.Cells(0).Style("mso-number-format") = "0.00"
            e.Item.Cells(1).Style("mso-number-format") = "0.00"
        End If
    End Sub


    Protected Sub imgExportToExcelButton_Click(sender As Object, e As ImageClickEventArgs)
        Dim con, conReceipts As New OracleConnection
        Dim cmd, cmdReceipts As New OracleCommand
        Dim caption As String
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim datecaption As String
        Dim dtExcelBill As New Data.DataTable
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim style As String = "<style>.text {mso-number-format:\@; } .td {mso-number-format:\#\,\#\#0\.00;} </style>"

        If rgReceiptQuery.Items.Count > 0 Then
            Try
                con.Open()
                Dim receiptssquery As String = "SELECT 														                                " &
                                            "       vpr.amount								                        ""Amount"" 				" &
                                            "       , vpr.open_amount						                        ""Open Amount"" 		" &
                                            "       , TO_CHAR(vpr.pm_rec_bch_date,'MM-DD-YYYY') 					""Batch Date"" 			" &
                                            "       , vpr.ins_carr_name 					                        ""Carrier"" 			" &
                                            "       , vpr.grp_name                         	                        ""School"" 				" &
                                            "       , vpr.payment_type						                        ""Payment Type"" 		" &
                                            "       , vpr.document_num						                        ""Doc Num"" 			" &
                                            "       , vpr.status 							                        ""Status"" 				" &
                                            "       , vpr.accounting_memo 					                        ""Accounting Memo"" 	" &
                                            "       , vpr.billing_memo						                        ""Billing Memo"" 		" &
                                            "       , vpr.grp_num							                        ""Group Num"" 			" &
                                            "       , vpr.pm_rec_bch_desc					                        ""Batch Description"" 	" &
                                            "       , vpr.ins_carr_address_1 				                        ""Carrier Address 1"" 	" &
                                            "       , vpr.ins_carr_address_2 				                        ""Carrier Address 2"" 	" &
                                            "       , vpr.ins_carr_city				                                ""Carrier City"" 		" &
                                            "       , vpr.ins_carr_state					                        ""Carrier State"" 		" &
                                            "       , vpr.ins_carr_zip						                        ""Carrier Zip"" 		" &
                                            "FROM                                                                            		        " &
                                            "	    vw_pm_receipts  vpr                                                         		    " &
                                            "WHERE                                                                           		        " &
                                            "	    vpr.pm_rec_bch_id = " & hfQueryRcptBatID.Value

                cmdReceipts = New OracleCommand(receiptssquery, con)
                dtExcelBill.Load(cmdReceipts.ExecuteReader, Data.LoadOption.OverwriteChanges)

                Dim dgExcelGrid As New DataGrid()
                AddHandler dgExcelGrid.ItemDataBound, AddressOf dgExcelGrid_ItemDataBound
                dgExcelGrid.DataSource = dtExcelBill

                '   Get the HTML for the control.
                dgExcelGrid.HeaderStyle.Font.Bold = True
                dgExcelGrid.BackColor = Drawing.Color.White
                dgExcelGrid.Font.Size = 10

                dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center

                dgExcelGrid.DataBind()

                dgExcelGrid.RenderControl(hw)

                '   Write the HTML back to the browser.
                Response.AddHeader("content-disposition", "attachment; filename= Receipts_Report.xls")
                Response.ContentType = "application/excel"
                Me.EnableViewState = False
                Response.Write(style.ToString)
                Response.Write(tw.ToString())
                Response.End()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            Finally
                cmdReceipts.Dispose()
                con.Close()
                dtExcelBill.Dispose()
            End Try
        End If

    End Sub
End Class

