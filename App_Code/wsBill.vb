''   Who                    When                What  
'' ----------            -----------           -------
'' Uma,Manimaran          23-Oct-2015       Added Get memo details for ucDebitMemo user control
''
'' Surendar               12-Oct-2016       Changed the Date Format in GetMemoDetails function.
''
'' Santhi                 20-Oct-2016       Added GetCopyRenewPlan, GetSourceDestCodes function.
''
'' Santhi                 24-Mar-2017       Added billhdrid as OrderBy in GetMemoDetails funciton.
''
'' Santhi                 20-Apr-2017       Added description filter Condition in GetMemoDetails function.
''
'' Santhi                 24-Apr-2017       Added Alias Name for Description as 'BillDescription' in GetMemoDetails function.
''
'' Jusmitha               09-May-2017       Added Session Expired in GetFilterExpression function.
''
'' Jusmitha               28-Feb-2018       Included "p.effective_date desc" as order by the in GetCopyRenewPlan.
''=======================================================================================================
Imports Microsoft.VisualBasic
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.Services
Imports System.IO

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsBill
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    'Modified the Date Format by Surendar on 12-Oct-2016 
    <WebMethod(EnableSession:=True)> _
    Public Function GetMemoDetails(ByVal pageIndex As String, ByVal sortExpression As String, ByVal cred As String, ByVal filterExpressionlist As List(Of GridFilterExpression), ByVal filterCond As String) As System.Collections.Generic.IList(Of DebitMemo)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daDebitMemo As New OracleDataAdapter
        Dim dsDebitMemo As New DataSet()
        Dim MemoDetails As New System.Collections.Generic.List(Of DebitMemo)
        Dim l_details As New DebitMemo
        Dim ErrMsg As New OracleParameter
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty
        Dim whereCond As String = ""
        Dim whereStaCond As String = ""
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        sortExpression = "ORDER BY " & If(sortExpression = String.Empty, " billhdrid, grp_num, bill_num, BillDescription", sortExpression)

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_details = New DebitMemo
            l_details.ErrMsg = "Session Expired"
            MemoDetails.Add(l_details)
            Return MemoDetails
        End If

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.ColumnUniqueName = "grp_num" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = expression.FieldValue.Replace("\'", "''")
                End If
            End If

            If expression.ColumnUniqueName = "bill_date" Or expression.ColumnUniqueName = "bil_period_start_date" Or expression.ColumnUniqueName = "bil_period_end_date" Or expression.ColumnUniqueName = "gl_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                    expression.FieldName = expression.ColumnUniqueName
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If cred = "Y" Then
            whereCond = "bh.bil_typ_id = (select bil_typ_id from bill_types where bil_typ_code = 'CREDIT') "
        ElseIf cred = "N" Then
            whereCond = "bh.bil_typ_id = bil_pkg.get_dm_bill_typ_id "

        End If


        If filterCond <> "" Then
            whereStaCond = filterCond
        End If

        Try
            con.Open()

            query = "SELECT * FROM ( " & _
                                            "SELECT " & _
                                            " q.* " & _
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                " FROM ( " & _
                                      "SELECT" & _
                                          " bh.bil_hdr_id billhdrid" & _
                                          " , bh.bill_num " & _
                                          " , bh.bil_sta_id  Status_id" & _
                                          " , g.grp_num " & _
                                          " , rl.rep_loc_code " & _
                                          " , bt.bil_typ_code " & _
                                          " , bh.bill_date " & _
                                          " , bh.bil_period_start_date    " & _
                                          " , bh.bil_period_end_date " & _
                                          " , bh.gl_date " & _
                                          " , bh.description        BillDescription " & _
                                          " , bh.bil_typ_id " & _
                                          " , bh.cr_for_bil_hdr_id " & _
                                          " , bh.rep_loc_id " & _
                                          " ,(SELECT bill_status_code FROM bill_status_types WHERE bil_sta_id = bh.bil_sta_id )  StatusCode " & _
                                      " FROM " & _
                                          " bill_hdrs bh " & _
                                          " JOIN reporting_locations	rl ON (rl.rep_loc_id = bh.rep_loc_id) " & _
                                          " JOIN groups					g  ON (g.grp_id = rl.grp_id)	" & _
                                          " JOIN bill_types				bt ON (bt.bil_typ_id = bh.bil_typ_id)	 " & _
                                      " WHERE " & _
                                            whereCond & _
                                            whereStaCond & _
                                      " ORDER BY " & _
                                              " billhdrid, grp_num, bill_num, BillDescription" & _
                                            " ) q WHERE 1=1 " & _
                                            l_filterExpression.ToUpper & _
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daDebitMemo.SelectCommand = cmd
            daDebitMemo.Fill(dsDebitMemo)

            For Each drDebitMemo As DataRow In dsDebitMemo.Tables(0).Rows
                l_details = New DebitMemo
                l_details.grp_num = drDebitMemo("grp_num").ToString
                l_details.rep_loc_code = drDebitMemo("rep_loc_code").ToString
                l_details.rep_loc_id = drDebitMemo("rep_loc_id").ToString
                l_details.billhdrid = drDebitMemo("billhdrid").ToString
                l_details.bill_num = drDebitMemo("bill_num").ToString
                l_details.Status_id = drDebitMemo("Status_id").ToString
                l_details.StatusCode = drDebitMemo("StatusCode").ToString
                l_details.cr_for_bil_hdr_id = drDebitMemo("cr_for_bil_hdr_id").ToString
                l_details.bil_typ_id = drDebitMemo("bil_typ_id").ToString
                If drDebitMemo("bill_date").ToString <> "" Then
                    l_details.bill_date = Format(drDebitMemo("bill_date"), "dd-MMM-yy").ToUpper
                End If
                If drDebitMemo("bil_period_start_date").ToString <> "" Then
                    l_details.bil_period_start_date = Format(drDebitMemo("bil_period_start_date"), "dd-MMM-yy").ToUpper
                End If
                If drDebitMemo("bil_period_end_date").ToString <> "" Then
                    l_details.bil_period_end_date = Format(drDebitMemo("bil_period_end_date"), "dd-MMM-yy").ToUpper
                End If
                If drDebitMemo("gl_date").ToString <> "" Then
                    l_details.gl_date = Format(drDebitMemo("gl_date"), "dd-MMM-yy").ToUpper
                End If
                l_details.BillDescription = drDebitMemo("BillDescription").ToString
                l_details.RowCount = drDebitMemo("rows_count").ToString
                l_details.ErrMsg = "SUCCESS"
                MemoDetails.Add(l_details)
            Next
        Catch ex As Exception
            l_details = New DebitMemo
            l_details.ErrMsg = ex.Message.ToString.Replace("""", "'")
            MemoDetails.Add(l_details)
        Finally
            dsDebitMemo.Clear()
            daDebitMemo.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return MemoDetails
    End Function
    Public Class DebitMemo
        Private _Status_id As String
        Private _StatusCode As String
        Private _cr_for_bil_hdr_id As String
        Private _grp_num As String
        Private _rep_loc_code As String
        Private _billhdrid As String
        Private _bill_num As String
        Private _bill_date As String
        Private _bil_period_start_date As String
        Private _bil_period_end_date As String
        Private _gl_date As String
        Private _BillDescription As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _bil_typ_id As String
        Private _rep_loc_id As String

        Public Property rep_loc_id() As String
            Get
                Return Me._rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_id <> value Then
                    Me._rep_loc_id = value
                End If
            End Set
        End Property
        Public Property StatusCode() As String
            Get
                Return Me._StatusCode
            End Get
            Set(ByVal value As String)
                If Me._StatusCode <> value Then
                    Me._StatusCode = value
                End If
            End Set
        End Property
        Public Property bil_typ_id() As String
            Get
                Return Me._bil_typ_id
            End Get
            Set(ByVal value As String)
                If Me._bil_typ_id <> value Then
                    Me._bil_typ_id = value
                End If
            End Set
        End Property
        Public Property cr_for_bil_hdr_id() As String
            Get
                Return Me._cr_for_bil_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._cr_for_bil_hdr_id <> value Then
                    Me._cr_for_bil_hdr_id = value
                End If
            End Set
        End Property
        Public Property Status_id() As String
            Get
                Return Me._Status_id
            End Get
            Set(ByVal value As String)
                If Me._Status_id <> value Then
                    Me._Status_id = value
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
        Public Property rep_loc_code() As String
            Get
                Return Me._rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_code <> value Then
                    Me._rep_loc_code = value
                End If
            End Set
        End Property
        Public Property billhdrid() As String
            Get
                Return Me._billhdrid
            End Get
            Set(ByVal value As String)
                If Me._billhdrid <> value Then
                    Me._billhdrid = value
                End If
            End Set
        End Property
        Public Property bill_num() As String
            Get
                Return Me._bill_num
            End Get
            Set(ByVal value As String)
                If Me._bill_num <> value Then
                    Me._bill_num = value
                End If
            End Set
        End Property
        Public Property bill_date() As String
            Get
                Return Me._bill_date
            End Get
            Set(ByVal value As String)
                If Me._bill_date <> value Then
                    Me._bill_date = value
                End If
            End Set
        End Property
        Public Property bil_period_start_date() As String
            Get
                Return Me._bil_period_start_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_start_date <> value Then
                    Me._bil_period_start_date = value
                End If
            End Set
        End Property
        Public Property bil_period_end_date() As String
            Get
                Return Me._bil_period_end_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_end_date <> value Then
                    Me._bil_period_end_date = value
                End If
            End Set
        End Property
        Public Property gl_date() As String
            Get
                Return Me._gl_date
            End Get
            Set(ByVal value As String)
                If Me._gl_date <> value Then
                    Me._gl_date = value
                End If
            End Set
        End Property
        Public Property BillDescription() As String
            Get
                Return Me._BillDescription
            End Get
            Set(ByVal value As String)
                If Me._BillDescription <> value Then
                    Me._BillDescription = value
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

    ' Added by Santhi On 10-20-16
    <WebMethod(EnableSession:=True)> _
    Public Function GetCopyRenewPlan(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)

        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                                             " g.grp_num     GroupNum " &
                                                " , g.name      Name " &
                                                " , p.pln_num   PlanNum " &
                                                " , p.description  Description " &
                                                " , p.effective_date   EffDate " &
                                                " , p.termination_date TermDate " &
                                                " , p.status        Status " &
                                                " , p.pln_id         PlnID " &
                                                " , g.grp_id         GrpID " &
                                            " FROM " &
                                                " plans p " &
                                                " JOIN groups g	ON (g.grp_id = p.grp_id) " &
                                            " WHERE " &
                                                "  g.grp_num LIKE '" & matchStr & "'" &
                                                " OR g.name LIKE '" & matchStr & "'" &
                                            " ORDER BY " &
                                                  "p.effective_date desc,  g.grp_num, p.pln_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()
            Try
                con.Open()
                daStud.Fill(dtStud)
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("GroupNum").ToString()
                    itemData.Value = dtRow("PlnID").ToString()
                    itemData.Attributes("GrpId") = dtRow("GrpID").ToString()
                    itemData.Attributes("PlnId") = dtRow("PlnID").ToString()
                    itemData.Attributes("GrpNum") = dtRow("GroupNum").ToString()
                    itemData.Attributes("Name") = dtRow("Name").ToString()
                    itemData.Attributes("Plan") = dtRow("PlanNum").ToString()
                    itemData.Attributes("Desc") = dtRow("Description").ToString()
                    itemData.Attributes("EffDte") = Format(dtRow("EffDate"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("TrmDte") = Format(dtRow("TermDate"), "dd-MMM-yy").ToUpper
                    itemData.Attributes("Status") = dtRow("Status").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    ' Added by Santhi On 10-20-16
    <WebMethod(EnableSession:=True)> _
    Public Function GetSourceDestCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString
        Dim l_SortExpression As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("matchStr") <> "" Then
            l_SortExpression = context("matchStr").ToString.ToUpper & "%"

        Else
            l_SortExpression = "%"
        End If

        query = " SELECT " & _
                    " rl.rep_loc_id " & _
                    " , rl.rep_loc_code " & _
                    " , rl.description " & _
                " FROM " & _
                    " reporting_locations rl " & _
                " WHERE " & _
                    " rl.grp_id = " & context("grp_id") & _
                    " AND (rl.billable_flag = 'Y' OR rl.cobra_flag = 'Y') " & _
                    " AND rl.rep_loc_code LIKE '" & l_SortExpression & "'" & _
                " ORDER BY " & _
                    " rl.rep_loc_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim dabilCycle As New OracleDataAdapter(cmd)
        Dim dtbilCycle As New DataTable()

        Try
            con.Open()
            dabilCycle.Fill(dtbilCycle)
            For Each dtRow As DataRow In dtbilCycle.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("rep_loc_code").ToString()
                itemData.Value = dtRow("rep_loc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtbilCycle.Dispose()
            dabilCycle.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property

        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)> _
    Public Function CopyBillingRates(ByVal p_string As String, ByVal src_grp_id As String, ByVal dest_grp_id As String, ByVal src_pln_id As String, ByVal dest_pln_id As String, ByVal rte_as_date As String, ByVal eff_date As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            query = " DECLARE " & _
                                    " var1               		NUMBER ; " & _
                                    " var2              		NUMBER 		        := 1; " & _
                                    " src_rep_loc_id        	NUMBER ; " & _
                                    " dest_rep_loc_id   		NUMBER ; " & _
                                    " rate_fac          		NUMBER ; " & _
                                    " l_occ             		NUMBER 		        := 1 ; " & _
                                    " l_pos            		    NUMBER 		        := 1 ; " & _
                                    " l_len_str          		NUMBER		        := 0 ; " & _
                                    " l_str             		VARCHAR2(60) ; " & _
                                    " l_cnt               		NUMBER  	        :=  0 ; " & _
                                    " l_tmp_cnt           		NUMBER  	        :=  0 ; " & _
                                    " l_start_char              NUMBER              := 0 ; " & _
                                    " l_end_char                NUMBER              := 1 ; " & _
                                    " l_string                     VARCHAR2(255) ; " & _
                                    " l_combo                   VARCHAR2(255) ; " & _
                                " BEGIN " & _
                                    " LOOP " & _
                                     " l_len_str := INSTR(:P_STRING,',', l_pos ) ; " & _
                                           " IF l_len_str <> 0 Then " & _
                                                 " l_str		    := SUBSTR(:P_STRING,l_pos,(l_len_str - l_pos )) ; " & _
                                                 " var1	 	        := INSTR(l_str,'^', 1, 1 ) ; " & _
                                                 " var2 		    := INSTR(l_str,'^', 1, 2); " & _
                                                 " src_rep_loc_id 	:= SUBSTR(l_str, 1, (var1- 1)); " & _
                                                 " dest_rep_loc_id 	:= SUBSTR(l_str, (var1+1) , (var2-var1-1)) ; " & _
                                                 " rate_fac 		:= SUBSTR(l_str, var2+1); " & _
                                           " ELSE " & _
                                                 " l_str 		    := SUBSTR(:P_STRING,l_pos); " & _
                                                 " var1 		    := INSTR(l_str,'^', 1, 1 ) ; " & _
                                                 " var2 		    := INSTR(l_str,'^', 1, 2); " & _
                                                 " src_rep_loc_id 	:= SUBSTR(l_str, 1, (var1- 1)); " & _
                                                 " dest_rep_loc_id 	:= SUBSTR(l_str, (var1+1) , (var2-var1-1)) ; " & _
                                                 " rate_fac 		:= SUBSTR(l_str, var2+1); " & _
                                           " END IF; " & _
                                     " /* --Check for valid source rep location */ " & _
                                     " SELECT " & _
                                           " COUNT(*) " & _
                                     " INTO " & _
                                           " l_tmp_cnt " & _
                                     " FROM " & _
                                           " reporting_locations " & _
                                     " WHERE " & _
                                           " grp_id         = :P_SOURCE_GRP_ID " & _
                                           " AND rep_loc_id =  src_rep_loc_id  ; " & _
                                     " IF l_tmp_cnt = 0 THEN " & _
                                        " :P_MESSAGE :=  'Please Select A Valid Source Reporting Location' ; " & _
                                        " RETURN ; " & _
                                     " END IF; " & _
                                     " /* -- Check for valid source rep location */ " & _
                                    " SELECT " & _
                                        " COUNT(*) " & _
                                    " INTO " & _
                                        " l_tmp_cnt " & _
                                    " FROM " & _
                                        " reporting_locations " & _
                                    " WHERE " & _
                                        " grp_id         = :P_DEST_GRP_ID " & _
                                        " AND rep_loc_id = dest_rep_loc_id  ; " & _
                                    " IF l_tmp_cnt = 0 THEN " & _
                                        " :P_MESSAGE := 'Please Select A Valid Destination Reporting Location' ; " & _
                                        " RETURN ; " & _
                                    " END IF; " & _
                                    " BEGIN " & _
                                        " FOR i IN 1..LENGTH(:P_STRING) " & _
                                        " LOOP " & _
                                            " l_end_char := INSTR(:P_STRING, ',', 1, i) ; " & _
                                                " IF l_end_char = 0 THEN " & _
                                                    " l_end_char := LENGTH(:P_STRING) ; " & _
                                                " END IF ; " & _
                                                " l_string := SUBSTR(:P_STRING, l_start_char + 1, l_end_char - 1) ; " & _
                                                " l_start_char := l_end_char ; " & _
                                                " IF l_string Is NULL Then " & _
                                                   " EXIT ; " & _
                                                " END IF ; " & _
                                                " l_combo := SUBSTR(l_string, 1, INSTR(:P_STRING, '^', 1, 2) - 1) ; " & _
                                                " IF INSTR(:P_STRING, l_combo, 1, 2) > 0 Then " & _
                                                   " :P_MESSAGE := 'Combination Already Exists. Please delete one of this combination' ; " & _
                                                    " RETURN ; " & _
                                                " END IF ; " & _
                                        " END LOOP ; " & _
                                    " END ; " & _
                                    " copy_pkg.copy_plan ( P_SOURCE_PLN_ID                      => :P_SOURCE_PLAN_ID " & _
                                                           " , P_SOURCE_REP_LOC_ID              => src_rep_loc_id  " & _
                                                           " , P_DEST_PLN_ID                    => :P_DEST_PLN_ID " & _
                                                           " , P_DEST_REP_LOC_ID                => dest_rep_loc_id   " & _
                                                           " , P_RATE_FACTOR                    => rate_fac   " & _
                                                           " , P_SOURCE_RTE_EFF_AS_OF_DATE      => :P_SOURCE_EFF_RTE_AS_DTE  " & _
                                                           " , P_DEST_RTE_EFF_FROM_DATE         => :P_DEST_RTE_EFF_FROM " & _
                                                 " ) ;   " & _
                                    " EXIT WHEN l_len_str = 0 ; " & _
                                    " l_pos := l_len_str+1; " & _
                            " END LOOP; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                     " :P_MESSAGE :=  'Contact Administrator : ' || SQLERRM ; " & _
                                     " ROLLBACK ; " & _
                            " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_STRING", OracleType.VarChar, 4000).Value = p_string
            cmd.Parameters.Add("P_SOURCE_GRP_ID", OracleType.Number, 10).Value = src_grp_id
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = dest_grp_id
            cmd.Parameters.Add("P_SOURCE_PLAN_ID", OracleType.Number, 10).Value = src_pln_id
            cmd.Parameters.Add("P_DEST_PLN_ID", OracleType.Number, 10).Value = dest_pln_id
            cmd.Parameters.Add("P_SOURCE_EFF_RTE_AS_DTE", OracleType.DateTime).Value = rte_as_date
            cmd.Parameters.Add("P_DEST_RTE_EFF_FROM", OracleType.DateTime).Value = eff_date
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result
    End Function


    <WebMethod()> _
    Public Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select

        Return New String(filterExpressionVal)
    End Function
End Class