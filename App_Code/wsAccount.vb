'=====================================================================================
'' Purpose : Common function for menu under "Account"

''   Who                    When                What  
'' ----------            -----------           -------
'' Santhi               08-Oct-2015            Initial
''
'' Karthik              12-Oct-2015            GetParties, GetGlAccounts, GetTreaties, GetQryBills
''
'' Balkis               16-Dec-2015            Modify order by in GetFlxRecQuery and GetCobraRecQuery functions,
''                                             Check not null condition for filter expression value in GetFilterExpression function.
'' Karthik              29-Dec-2015            Modified GetTreaties function.
''
'' karthik              30-Dec-2015            Added GetFeeTypes function.
''
'' Santhi               30-Dec-2015            Modify the query in  GetCheckBatches for Performance enhancement, changed the amount format in 
''                                              GetFlxRecQuery and GetCobraRecQuery functions.
''
'' Santhi               12-Jan-2016            Changed the amount format in GetFlxRecQuery and GetCobraRecQuery functions.
''
'' Karthik              13-Jan-2016            Added GetRepLocList function.
''
'' Balkis               24-Mar-2016            Modified order by in GetCobraRecQuery (bill_period as desc).
''
'' Karthik              25-May-2016            Added NVL for some columns in GetCobraRecQuery.
''
'' Karthik              27-May-2016            Added a condition to format filter date in GetCobraRecQuery to fix issue while filtering.
''
'' Karthik              31-May-2016            Modified order by in GetCobraRecQuery (bill_period as desc) as per Heidi's request.
''
'' Karthik              29-Jun-2016            Added order by in GetGlAccounts, Modified where in GetTreaties.
'' 
'' Santhi               01-Jun-2016            Added NVL for Amount column in GetFlxRecQuery and added session timeout functionality in GetReportingLoc, GetPlans, GetCheckBatches functions. 
'' , Karthik                                   Added session timeout condition in GetQryBills, GetFeeTypes functions.
''
'' Balkis               13-Mar-2017            Modify GetParties webmethod to show parties only based on pty_num (Remove like for name and first_name).
''
'' Karthik              05-May-2017            Modified GetReportingLoc function search criteria.
''
'' RajaGanapathy        07-Sep-2017            Added GetQryBillsList function.
''
'' Priyanka C.S.        21-Aug-2018            Added INTERFACE_PTY_NUM column in GetReportingLoc function.
''
'' Rubina A             16-Dec-2019            Added member_id column in GetCobraRecQuery, GetPartyNames functions- Member ID changes.
'=======================================================================================================

Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Microsoft.VisualBasic
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Linq
Imports System.IO

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsAccount
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString

    <WebMethod(EnableSession:=True)>
    Public Function GetReportingLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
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

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        If context("page_name").ToString = "FLEX_RECEIPTS" Then
            whereCond = "rl.billable_flag='Y'"

        ElseIf context("page_name").ToString = "RECEIPTS" Then
            whereCond = "(rl.billable_flag='Y' AND rl.cobra_flag='N')"

        ElseIf context("page_name").ToString = "COBRA_RECEIPTS" Then
            whereCond = "rl.grp_id=" & context("grpID")
        End If

        If context("matchStr").ToString <> "" And context("page_name").ToString <> "COBRA_RECEIPTS" Then
            EnterKeyCond = String.Format(" ( filterCond LIKE '{0}' )", matchStr)

            query = " SELECT * FROM ( " &
                        " SELECT " &
                             "   rl.rep_loc_id " &
                             " , rl.rep_loc_code " &
                             " , rl.description " &
                             " , rl.interface_pty_num " &
                             " , g.grp_num || ' (' || g.name || ') '  grpName " &
                             " , g.grp_num " &
                             " , g.name " &
                             " , g.name || ' ' || g.grp_num || ' ' || rl.rep_loc_code || ' ' || rl.description  filterCond  " &
                        " FROM " &
                             " reporting_locations rl " &
                             " JOIN groups g ON (g.grp_id=rl.grp_id) " &
                        " WHERE " &
                              whereCond &
                    " ) " &
                    " WHERE " &
                        EnterKeyCond &
                    " ORDER BY " &
                        " name, rep_loc_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daRepLoc As New OracleDataAdapter(cmd)
            Dim dtRepLoc As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daRepLoc.Fill(dtRepLoc)
                For Each dtRow As DataRow In dtRepLoc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("interface_pty_num") = dtRow("interface_pty_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtRepLoc.Dispose()
                daRepLoc.Dispose()
                con.Close()
            End Try

        ElseIf context("page_name").ToString = "COBRA_RECEIPTS" Then

            EnterKeyCond = String.Format(" AND ( rl.rep_loc_code LIKE '{0}' OR rl.description LIKE '{0}' )", matchStr)
            query = " SELECT " &
                          "   rl.rep_loc_id " &
                          " , rl.rep_loc_code " &
                          " , rl.description " &
                   " FROM " &
                          " reporting_locations rl " &
                   " WHERE " &
                           whereCond &
                           EnterKeyCond &
                   " ORDER BY " &
                          " rl.rep_loc_code "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daRepLoc As New OracleDataAdapter(cmd)
            Dim dtRepLoc As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daRepLoc.Fill(dtRepLoc)
                For Each dtRow As DataRow In dtRepLoc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString()
                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtRepLoc.Dispose()
                daRepLoc.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " g.grp_num || ' (' || g.name || ') '  grpName " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                             " , g.grp_id " & _
                    " FROM " & _
                             " groups g " & _
                    " WHERE " & _
                             EnterKeyCond &
                    " ORDER BY " & _
                             " g.name"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daRepLoc As New OracleDataAdapter(cmd)
            Dim dtRepLoc As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daRepLoc.Fill(dtRepLoc)
                For Each dtRow As DataRow In dtRepLoc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("name").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtRepLoc.Dispose()
                daRepLoc.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Added by KArthik on 30-Dec-2015
    <WebMethod(EnableSession:=True)> _
    Public Function GetFeeTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( f.fee_code like '{0}' OR f.description LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " f.fee_typ_id " & _
                             " , f.fee_code " & _
                             " , f.description " & _
                    " FROM " & _
                             " fee_types f " & _
                    " WHERE " & _
                             EnterKeyCond &
                    " ORDER BY " & _
                             " f.fee_code"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daFeeTypes As New OracleDataAdapter(cmd)
            Dim dtFeeTypes As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daFeeTypes.Fill(dtFeeTypes)
                For Each dtRow As DataRow In dtFeeTypes.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fee_code").ToString()
                    itemData.Value = dtRow("fee_typ_id").ToString()
                    itemData.Attributes("desc") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("err_msg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtFeeTypes.Dispose()
                daFeeTypes.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetFlxRecQuery(ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FlxRecQuery)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdFlxQuery As New OracleCommand
        Dim daFlxQuery As New OracleDataAdapter
        Dim dsFlxQuery As New DataSet
        Dim FlxQuery As New FlxRecQuery
        Dim query As String = String.Empty
        Dim totalRecCount, fromRecNo, toRecNo As Integer
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim FlxQueryList As New System.Collections.Generic.List(Of FlxRecQuery)

        If HttpContext.Current.Session("username") Is Nothing Then
            FlxQuery = New FlxRecQuery
            FlxQuery.ErrMsg = "Session Expired"
            FlxQueryList.Add(FlxQuery)
            Return FlxQueryList
        End If

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.ColumnUniqueName = "RecBchDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        'If sortExpressions <> "" Then
        '    l_sortExpressions = " ORDER BY " & sortExpressions & ""
        'End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " RecBchDate ", sortExpression)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        Try
            con.Open()

            query = "SELECT * FROM ( " & _
                                                        "SELECT " & _
                                                                        " q.* " & _
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " & _
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                         " FROM ( " & _
                                                                        " SELECT " & _
                                                                                    " frv.flx_rec_id                            FlxRecID " & _
                                                                                    " ,frv.grp_name                             GrpName " & _
                                                                                    " ,frv.grp_num                              GrpNum " & _
                                                                                    " ,frv.document_num                         DocNum " & _
                                                                                    " , NVL(frv.amount,0)                       Amount " & _
                                                                                    " ,frv.receipt_type                         ReceiptType " & _
                                                                                    " ,frv.memo                                 Memo " & _
                                                                                    " ,frv.rec_bch_date                         RecBchDate " & _
                                                                                    " ,frv.description                          Description " & _
                                                                                    " ,frv.rep_loc_code                         RepLocCode " & _
                                                                                    " ,frv.rep_loc_desc                         Location " & _
                                                                        " FROM " & _
                                                                                    " flex_receipts_view    frv " & _
                                                                        " ORDER BY " & _
                                                                                    " RecBchDate " & _
                                                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                                    " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdFlxQuery = New OracleCommand(query, con)
            daFlxQuery.SelectCommand = cmdFlxQuery
            daFlxQuery.Fill(dsFlxQuery)

            totalRecCount = dsFlxQuery.Tables(0).Rows.Count
            If totalRecCount < toRecNo Then
                toRecNo = totalRecCount - 1
            End If

            For Each drFlxQuery As DataRow In dsFlxQuery.Tables(0).Rows
                FlxQuery = New FlxRecQuery
                FlxQuery.FlxRecID = drFlxQuery("FlxRecID").ToString
                FlxQuery.GrpName = drFlxQuery("GrpName").ToString
                FlxQuery.GrpNum = drFlxQuery("GrpNum").ToString
                FlxQuery.DocNum = drFlxQuery("DocNum").ToString
                FlxQuery.Amount = String.Format("{0:n}", drFlxQuery("Amount"))
                FlxQuery.ReceiptType = drFlxQuery("ReceiptType").ToString
                FlxQuery.Memo = drFlxQuery("Memo").ToString
                FlxQuery.RecBchDate = Format(drFlxQuery("RecBchDate"), "MM-dd-yyyy").ToString
                FlxQuery.Description = drFlxQuery("Description").ToString
                FlxQuery.RepLocCode = drFlxQuery("RepLocCode").ToString
                FlxQuery.Location = drFlxQuery("Location").ToString
                FlxQuery.RowCount = drFlxQuery("rows_count").ToString
                FlxQuery.ErrMsg = "SUCCESS"
                FlxQueryList.Add(FlxQuery)
            Next
        Catch ex As Exception
            FlxQuery = New FlxRecQuery
            FlxQuery.ErrMsg = "Problem in retrieving Flex Receipts. Please contact Administrator"
            FlxQueryList.Add(FlxQuery)
        Finally
            dsFlxQuery.Clear()
            daFlxQuery.Dispose()
            cmdFlxQuery.Dispose()
            con.Close()
        End Try
        Return FlxQueryList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetCobraRecQuery(ByVal pageIndex As String, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CobraRecQuery)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdCbrQuery As New OracleCommand
        Dim daCbrQuery As New OracleDataAdapter
        Dim dsCbrQuery As New DataSet
        Dim CobraRecQuery As New CobraRecQuery
        Dim query As String = String.Empty
        Dim totalRecCount, fromRecNo, toRecNo As Integer
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim CbrQueryList As New System.Collections.Generic.List(Of CobraRecQuery)

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "BillDt" Or expression.FieldName = "GLDate" Or expression.FieldName = "BatchDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " BillPeriod desc, GrpNum, LastName ", sortExpression)
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1
        Try
            con.Open()

            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    " crv.cbr_rec_id                            CbrRecID " &
                                                                                    " , crv.fid_ssn                              SSN " &
                                                                                    " , crv.last_name                            LastName " &
                                                                                    " , crv.first_name                           FirstName " &
                                                                                    " , crv.Document_num                          DocNum " &
                                                                                    " , NVL(crv.amount,0)                         Amount " &
                                                                                    " , NVL(crv.edh_admin_fee_amt,0)              AdminFee " &
                                                                                    " , NVL(crv.grp_disbursement_amt,0)           DisbursedAmt " &
                                                                                    " , crv.bill_period                          BillDt " &
                                                                                    " , crv.gl_date                              GLDate " &
                                                                                    " , crv.batch_date                           BatchDate " &
                                                                                    " , crv.grp_num                              GrpNum " &
                                                                                    " , crv.reconcile_status                     Status " &
                                                                                    " , crv.status_change_memo                   StatusChgMemo " &
                                                                                    " , crv.memo                                 Memo " &
                                                                                    " , crv.description                          BatchDesc " &
                                                                                    " , crv.grp_name                             GrpName " &
                                                                                    " , TRUNC(crv.bill_period)                   BillPeriod " &
                                                                                    " , crv.member_id                            MemberID " &
                                                                        " FROM " &
                                                                                    " cobra_receipts_view    crv " &
                                                                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                    " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdCbrQuery = New OracleCommand(query, con)
            daCbrQuery.SelectCommand = cmdCbrQuery
            daCbrQuery.Fill(dsCbrQuery)

            totalRecCount = dsCbrQuery.Tables(0).Rows.Count
            If totalRecCount < toRecNo Then
                toRecNo = totalRecCount - 1
            End If

            For Each drCbrQuery As DataRow In dsCbrQuery.Tables(0).Rows
                CobraRecQuery = New CobraRecQuery
                CobraRecQuery.CbrRecID = drCbrQuery("CbrRecID").ToString
                CobraRecQuery.SSN = drCbrQuery("SSN").ToString
                CobraRecQuery.LastName = drCbrQuery("LastName").ToString
                CobraRecQuery.FirstName = drCbrQuery("FirstName").ToString
                CobraRecQuery.DocNum = drCbrQuery("DocNum").ToString
                CobraRecQuery.Amount = String.Format("{0:n}", drCbrQuery("Amount"))
                CobraRecQuery.AdminFee = String.Format("{0:n}", drCbrQuery("AdminFee"))
                CobraRecQuery.DisbursedAmt = String.Format("{0:n}", drCbrQuery("DisbursedAmt"))
                CobraRecQuery.BillDt = Format(drCbrQuery("BillDt"), "MM-dd-yyyy").ToString
                CobraRecQuery.GLDate = Format(drCbrQuery("GLDate"), "MM-dd-yyyy").ToString
                CobraRecQuery.BatchDate = Format(drCbrQuery("BatchDate"), "MM-dd-yyyy").ToString
                CobraRecQuery.GrpNum = drCbrQuery("GrpNum").ToString
                CobraRecQuery.Status = drCbrQuery("Status").ToString
                CobraRecQuery.StatusChgMemo = drCbrQuery("StatusChgMemo").ToString
                CobraRecQuery.Memo = drCbrQuery("Memo").ToString
                CobraRecQuery.BatchDesc = drCbrQuery("BatchDesc").ToString
                CobraRecQuery.GrpName = drCbrQuery("GrpName").ToString
                CobraRecQuery.RowCount = drCbrQuery("rows_count").ToString
                CobraRecQuery.MemberID = drCbrQuery("MemberID").ToString
                CobraRecQuery.ErrMsg = "SUCCESS"
                CbrQueryList.Add(CobraRecQuery)
            Next
        Catch ex As Exception
            CobraRecQuery = New CobraRecQuery
            CobraRecQuery.ErrMsg = "Problem in retrieving Cobra Receipts. Please contact Administrator"
            CbrQueryList.Add(CobraRecQuery)
        Finally
            dsCbrQuery.Clear()
            daCbrQuery.Dispose()
            cmdCbrQuery.Dispose()
            con.Close()
        End Try
        Return CbrQueryList
    End Function

    <WebMethod()> _
    Public Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim strExpression() As String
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
    Public Function GetPartyNames(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper
        If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
            EnterKeyCond = String.Format(" ( pnv.pty_name like '{0}%' OR pnv.fid_ssn LIKE '{0}' OR pnv.member_id LIKE '{0}')", matchStr)
        Else
            EnterKeyCond = String.Format(" ( pnv.pty_name like '{0}%' OR pnv.fid_ssn LIKE '%{0}%' OR pnv.member_id LIKE '%{0}%')", matchStr)
        End If

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " pnv.pty_id " &
                             " , pnv.pty_name " &
                             " , pnv.fid_ssn " &
                             " , pnv.member_id " &
                    " FROM " &
                             " party_names_view pnv " &
                    " WHERE " &
                             " pnv.pty_id IN ( SELECT gi.pty_id FROM group_insured gi WHERE gi.grp_id = " & context("grpID").ToString & " AND gi.cobra_flag='Y') AND " &
                              EnterKeyCond &
                    " ORDER BY " &
                             " pnv.pty_name"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daRepLoc As New OracleDataAdapter(cmd)
            Dim dtRepLoc As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daRepLoc.Fill(dtRepLoc)
                For Each dtRow As DataRow In dtRepLoc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("ptyName") = dtRow("pty_name").ToString()
                    itemData.Attributes("fidSSN") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("memberID") = dtRow("member_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtRepLoc.Dispose()
                daRepLoc.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetPlans(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim GrpID As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        GrpID = context("GrpID").ToString

        EnterKeyCond = String.Format(" AND ( p.pln_num like '{0}' OR p.description like '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " p.pln_id " & _
                             " , p.pln_num " & _
                             " , p.effective_date " & _
                             " , p.termination_date " & _
                             " , p.description " & _
                             " , p.grp_id " & _
                             " , p.pln_typ_id " & _
                      " FROM " & _
                             " plans p " & _
                             " JOIN plan_types pt ON (pt.pln_typ_id = p.pln_typ_id) " & _
                      " WHERE " & _
                             " p.grp_id = " & GrpID & _
                             " AND pt.pln_typ_code in ( 'FLEX', 'HRAPLUS') " & _
                             EnterKeyCond &
                      " ORDER BY " & _
                             " p.effective_date desc, p.termination_date desc, p.pln_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPlans As New OracleDataAdapter(cmd)
            Dim dtPlans As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daPlans.Fill(dtPlans)
                For Each dtRow As DataRow In dtPlans.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pln_num").ToString()
                    itemData.Value = dtRow("pln_id").ToString()
                    itemData.Attributes("pln_num") = dtRow("pln_num").ToString()
                    If dtRow("effective_date").ToString <> "" Then
                        itemData.Attributes("effective_date") = Format(dtRow("effective_date"), "dd-MMM-yy").ToUpper
                    End If
                    If dtRow("termination_date").ToString <> "" Then
                        itemData.Attributes("termination_date") = Format(dtRow("termination_date"), "dd-MMM-yy").ToUpper
                    End If
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtPlans.Dispose()
                daPlans.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetCheckBatches(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim GrpID As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        GrpID = context("GrpID").ToString
        EnterKeyCond = String.Format(" ( cb.chk_bat_id like '{0}' OR cb.batch_name like '{0}')", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                            " DISTINCT cb.chk_bat_id " & _
                            " , cb.batch_name " & _
                            " , cb.batch_date " & _
                      " FROM " & _
                             " check_batches cb " & _
                             " JOIN check_register 		cr	ON (cr.chk_bat_id = cb.chk_bat_id) " & _
                             " JOIN check_reg_payment_details 	crpd	ON (crpd.chk_reg_id = cr.chk_reg_id AND crpd.grp_id = " & GrpID & ") " & _
                             " JOIN claim_hdrs 			ch 	ON (ch.clm_hdr_id = crpd.clm_hdr_id) " & _
                             " JOIN claim_form_types 		cft 	ON (cft.frm_typ_id = ch.frm_typ_id AND cft.frm_typ_code IN ( 'FLEX', 'HRAPLUS')) " & _
                      " WHERE " & _
                            EnterKeyCond &
                      " ORDER BY " & _
                             " cb.batch_date desc, cb.chk_bat_id desc "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daChkBat As New OracleDataAdapter(cmd)
            Dim dtChkBat As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daChkBat.Fill(dtChkBat)
                For Each dtRow As DataRow In dtChkBat.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("chk_bat_id").ToString()
                    itemData.Value = dtRow("chk_bat_id").ToString()
                    itemData.Attributes("chk_bat_id") = dtRow("chk_bat_id").ToString()
                    itemData.Attributes("batch_name") = dtRow("batch_name").ToString()
                    If dtRow("batch_date").ToString <> "" Then
                        itemData.Attributes("batch_date") = Format(dtRow("batch_date"), "dd-MMM-yy").ToUpper
                    End If
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtChkBat.Dispose()
                daChkBat.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( p.pty_num like '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " p.pty_num " & _
                             " , p.name " & _
                             " , p.first_name " & _
                             " , p.pty_id " & _
                    " FROM " & _
                             " parties p " & _
                    " WHERE " & _
                             EnterKeyCond &
                    " ORDER BY " & _
                             " p.name"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParties As New OracleDataAdapter(cmd)
            Dim dtParties As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParties.Fill(dtParties)

                If endOffset > dtParties.Rows.Count Then
                    endOffset = dtParties.Rows.Count
                End If

                If endOffset = dtParties.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtParties.Rows(DataItem)("pty_num").ToString()
                    itemData.Value = dtParties.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes("firstName") = dtParties.Rows(DataItem)("first_name").ToString()
                    itemData.Attributes("name") = dtParties.Rows(DataItem)("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtParties.Dispose()
                daParties.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetGlAccounts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( ia.gl_account like '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " ia.gl_account " & _
                             " , ia.int_acc_id " & _
                             " , ia.description " & _
                    " FROM " & _
                             " interface_accounts ia " & _
                    " WHERE " & _
                             EnterKeyCond & _
                    " ORDER BY " & _
                            " ia.gl_account "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGLAcc As New OracleDataAdapter(cmd)
            Dim dtGlAcc As New DataTable()

            Try
                con.Open()
                daGLAcc.Fill(dtGlAcc)
                For Each dtRow As DataRow In dtGlAcc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("gl_account").ToString()
                    itemData.Value = dtRow("int_acc_id").ToString()
                    itemData.Attributes("Desc") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGlAcc.Dispose()
                daGLAcc.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Modified by Karthik on 29-Dec-2015 (Added Containskey)
    <WebMethod(EnableSession:=True)> _
    Public Function GetTreaties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim effDate As String
        Dim termDate As String

        matchStr = context("matchStr").ToString.ToUpper & "%"
        If context.ContainsKey("effDate") Then
            effDate = context("effDate").ToString
        End If
        If context.ContainsKey("termDate") Then
            termDate = context("termDate").ToString
        End If
        If context.ContainsKey("effDate") Then
            EnterKeyCond = String.Format(" ( t.description like '{0}' ) AND '{1}' BETWEEN t.effective_date and t.termination_date OR '{2}' BETWEEN t.effective_date and t.termination_date ", matchStr, effDate, termDate)
        Else
            EnterKeyCond = String.Format(" ( t.description like '{0}') ", matchStr)
        End If
        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " t.description " & _
                             " , TO_CHAR(t.effective_date,'MM-dd-yyyy') effective_date " & _
                             " , TO_CHAR(t.termination_date,'MM-dd-yyyy') termination_date " & _
                             " , t.try_id " & _
                    " FROM " & _
                             " treaties t " & _
                    " WHERE " & _
                             EnterKeyCond & _
                    " ORDER BY " & _
                            " t.description, t.effective_date desc "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daTreaties As New OracleDataAdapter(cmd)
            Dim dtTreaties As New DataTable()

            Try
                con.Open()
                daTreaties.Fill(dtTreaties)
                For Each dtRow As DataRow In dtTreaties.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("description").ToString()
                    itemData.Value = dtRow("try_id").ToString()
                    itemData.Attributes("effDate") = dtRow("effective_date").ToString()
                    itemData.Attributes("termDate") = dtRow("termination_date").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtTreaties.Dispose()
                daTreaties.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetQryBills(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of QryBills)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim QryBillList As New System.Collections.Generic.List(Of QryBills)
        Dim daQryBill As New OracleDataAdapter
        Dim dsQryBill As New DataSet
        Dim l_qry_bill As New QryBills

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_qry_bill = New QryBills
            l_qry_bill.ErrMsg = "Session Expired"
            QryBillList.Add(l_qry_bill)
            Return QryBillList
        End If

        If sortExpression = "" Then
            sortExpression = "bhv.grp_num"
        End If
        Try
            query = " SELECT " & _
                              "   bhv.bil_hdr_id " & _
                              " , bhv.bil_typ_code " & _
                              " , bhv.grp_num " & _
                              " , bhv.rep_loc_code " & _
                              " , bhv.bil_amt " & _
                              " , bhv.bill_date " & _
                              " , bhv.gl_date " & _
                              " , bhv.bil_period_start_date     start_date " & _
                              " , bhv.bil_period_end_date       end_date " & _
                        " FROM " & _
                              " bill_hdrs_view bhv " & _
                        " WHERE " & filterCond & _
                        " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daQryBill.SelectCommand = cmd
            daQryBill.Fill(dsQryBill)
            For Each drQryBill As DataRow In dsQryBill.Tables(0).Rows
                l_qry_bill = New QryBills
                l_qry_bill.BilHdrId = drQryBill("bil_hdr_id").ToString
                l_qry_bill.BilTypCode = drQryBill("bil_typ_code").ToString
                l_qry_bill.GrpNum = drQryBill("grp_num").ToString
                l_qry_bill.RepLocCode = drQryBill("rep_loc_code").ToString
                l_qry_bill.BillAmt = String.Format("{0:n}", drQryBill("bil_amt")).ToString
                l_qry_bill.BillDate = Format(drQryBill("bill_date"), "MM-dd-yyyy").ToString
                l_qry_bill.GlDate = Format(drQryBill("gl_date"), "MM-dd-yyyy").ToString
                l_qry_bill.StartDate = Format(drQryBill("start_date"), "MM-dd-yyyy").ToString
                l_qry_bill.EndDate = Format(drQryBill("end_date"), "MM-dd-yyyy").ToString
                l_qry_bill.ErrMsg = "SUCCESS"
                QryBillList.Add(l_qry_bill)
            Next
        Catch ex As Exception
            l_qry_bill = New QryBills
            l_qry_bill.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QryBillList.Add(l_qry_bill)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return QryBillList
    End Function
    <WebMethod(EnableSession:=True)>
    Public Function GetQryBillsList(ByVal BIL_HDR_ID As String) As Generic.List(Of QryBillsList)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim QryBill As New System.Collections.Generic.List(Of QryBillsList)
        Dim daQryBill As New OracleDataAdapter
        Dim dsQryBill As New DataSet
        Dim l_qry_bill As New QryBillsList

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_qry_bill = New QryBillsList
            l_qry_bill.ErrMsg = "Session Expired"
            QryBill.Add(l_qry_bill)
            Return QryBill
        End If

        Try
            query = " SELECT " & _
                              "   bhv.bil_hdr_id " & _
                              " , bhv.bil_typ_code " & _
                              " , bhv.grp_num " & _
                              " , bhv.rep_loc_code " & _
                              " , bhv.bil_amt " & _
                              " , bhv.bill_date " & _
                              " , bhv.gl_date " & _
                              " , bhv.bil_period_start_date  " & _
                              " , bhv.bil_period_end_date    " & _
                        " FROM " & _
                              " bill_hdrs_view bhv " & _
                         " WHERE " & _
                                         " bhv.bil_hdr_id = " & BIL_HDR_ID

            con.Open()
            cmd = New OracleCommand(query, con)
            daQryBill.SelectCommand = cmd
            daQryBill.Fill(dsQryBill)
            For Each drQryBill As DataRow In dsQryBill.Tables(0).Rows
                l_qry_bill = New QryBillsList
                l_qry_bill.BIL_HDR_ID = drQryBill("bil_hdr_id").ToString
                l_qry_bill.BIL_TYP_CODE = drQryBill("bil_typ_code").ToString
                l_qry_bill.GRP_NUM = drQryBill("grp_num").ToString
                l_qry_bill.REP_LOC_CODE = drQryBill("rep_loc_code").ToString
                l_qry_bill.BIL_AMT = String.Format("{0:n}", drQryBill("bil_amt")).ToString
                l_qry_bill.BILL_DATE = Format(drQryBill("bill_date"), "MM-dd-yyyy").ToString
                l_qry_bill.GL_DATE = Format(drQryBill("gl_date"), "MM-dd-yyyy").ToString
                l_qry_bill.BIL_PERIOD_START_DATE = Format(drQryBill("bil_period_start_date"), "MM-dd-yyyy").ToString
                l_qry_bill.BIL_PERIOD_END_DATE = Format(drQryBill("bil_period_end_date"), "MM-dd-yyyy").ToString
                l_qry_bill.ErrMsg = "SUCCESS"
                QryBill.Add(l_qry_bill)
            Next
        Catch ex As Exception
            l_qry_bill = New QryBillsList
            l_qry_bill.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QryBill.Add(l_qry_bill)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return QryBill
    End Function
    <WebMethod(EnableSession:=True)>
    Public Function GetRepLocList(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of Location)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim LocationList As New System.Collections.Generic.List(Of Location)
        Dim daLocation As New OracleDataAdapter
        Dim dtLocation As New DataTable
        Dim l_location As New Location

        If sortExpression = "" Then
            sortExpression = " rl.rep_loc_code "
        End If
        Try
            query = " SELECT " & _
                             " rl.rep_loc_id " & _
                             " , rl.rep_loc_code " & _
                             " , rl.description " & _
                    " FROM " & _
                             " reporting_locations rl " & _
                    " WHERE " & _
                             filterCond.ToUpper &
                    " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daLocation.SelectCommand = cmd
            daLocation.Fill(dtLocation)
            For Each drLocation As DataRow In dtLocation.Rows
                l_location = New Location
                l_location.rep_loc_id = drLocation("rep_loc_id").ToString
                l_location.rep_loc_code = drLocation("rep_loc_code").ToString
                l_location.desc = drLocation("description").ToString
                l_location.ErrMsg = "SUCCESS"
                LocationList.Add(l_location)
            Next
        Catch ex As Exception
            l_location = New Location
            l_location.ErrMsg = ex.Message.ToString.Replace("""", "'")
            LocationList.Add(l_location)
        Finally
            dtLocation.Dispose()
            daLocation.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return LocationList
    End Function
End Class

Public Class Location
    Private _rep_loc_id As String
    Private _rep_loc_code As String
    Private _desc As String
    Private _ErrMsg As String

    Public Property rep_loc_id As String
        Get
            Return Me._rep_loc_id
        End Get
        Set(ByVal value As String)
            If Me._rep_loc_id <> value Then
                Me._rep_loc_id = value
            End If
        End Set
    End Property

    Public Property rep_loc_code As String
        Get
            Return Me._rep_loc_code
        End Get
        Set(ByVal value As String)
            If Me._rep_loc_code <> value Then
                Me._rep_loc_code = value
            End If
        End Set
    End Property

    Public Property desc As String
        Get
            Return _desc
        End Get
        Set(ByVal value As String)
            If Me._desc <> value Then
                Me._desc = value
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

Public Class FlxRecQuery
    Private _FlxRecID As Int32
    Private _GrpName As String
    Private _GrpNum As String
    Private _DocNum As String
    Private _Amount As String
    Private _ReceiptType As String
    Private _Memo As String
    Private _RecBchDate As String
    Private _Description As String
    Private _RepLocCode As String
    Private _Location As String
    Private _RowCount As String
    Private _ErrMsg As String

    Public Property FlxRecID As Int32
        Get
            Return _FlxRecID
        End Get
        Set(ByVal value As Int32)
            If Me._FlxRecID <> value Then
                Me._FlxRecID = value
            End If
        End Set
    End Property

    Public Property GrpName() As String
        Get
            Return Me._GrpName
        End Get
        Set(ByVal value As String)
            If Me._GrpName <> value Then
                Me._GrpName = value
            End If
        End Set
    End Property

    Public Property GrpNum() As String
        Get
            Return Me._GrpNum
        End Get
        Set(ByVal value As String)
            If Me._GrpNum <> value Then
                Me._GrpNum = value
            End If
        End Set
    End Property

    Public Property DocNum() As String
        Get
            Return Me._DocNum
        End Get
        Set(ByVal value As String)
            If Me._DocNum <> value Then
                Me._DocNum = value
            End If
        End Set
    End Property

    Public Property Amount() As String
        Get
            Return Me._Amount
        End Get
        Set(ByVal value As String)
            If Me._Amount <> value Then
                Me._Amount = value
            End If
        End Set
    End Property

    Public Property ReceiptType() As String
        Get
            Return Me._ReceiptType
        End Get
        Set(ByVal value As String)
            If Me._ReceiptType <> value Then
                Me._ReceiptType = value
            End If
        End Set
    End Property

    Public Property Memo() As String
        Get
            Return Me._Memo
        End Get
        Set(ByVal value As String)
            If Me._Memo <> value Then
                Me._Memo = value
            End If
        End Set
    End Property

    Public Property RecBchDate() As String
        Get
            Return Me._RecBchDate
        End Get
        Set(ByVal value As String)
            If Me._RecBchDate <> value Then
                Me._RecBchDate = value
            End If
        End Set
    End Property

    Public Property Description() As String
        Get
            Return Me._Description
        End Get
        Set(ByVal value As String)
            If Me._Description <> value Then
                Me._Description = value
            End If
        End Set
    End Property

    Public Property RepLocCode() As String
        Get
            Return Me._RepLocCode
        End Get
        Set(ByVal value As String)
            If Me._RepLocCode <> value Then
                Me._RepLocCode = value
            End If
        End Set
    End Property

    Public Property Location() As String
        Get
            Return Me._Location
        End Get
        Set(ByVal value As String)
            If Me._Location <> value Then
                Me._Location = value
            End If
        End Set
    End Property

    Public Property RowCount() As Int32
        Get
            Return Me._RowCount
        End Get
        Set(ByVal value As Int32)
            If Me._RowCount <> value Then
                Me._RowCount = value
            End If
        End Set
    End Property

    Public Property ErrMsg As String
        Get
            Return _ErrMsg
        End Get
        Set(ByVal value As String)
            If Me._ErrMsg <> value Then
                Me._ErrMsg = value
            End If
        End Set
    End Property
End Class

Public Class CobraRecQuery
    Private _CbrRecID As Int32
    Private _SSN As String
    Private _LastName As String
    Private _FirstName As String
    Private _DocNum As String
    Private _Amount As String
    Private _AdminFee As String
    Private _DisbursedAmt As String
    Private _BillDt As String
    Private _GLDate As String
    Private _BatchDate As String
    Private _GrpNum As String
    Private _Status As String
    Private _StatusChgMemo As String
    Private _Memo As String
    Private _BatchDesc As String
    Private _GrpName As String
    Private _RowCount As String
    Private _MemberID As String
    Private _ErrMsg As String

    Public Property CbrRecID As Int32
        Get
            Return _CbrRecID
        End Get
        Set(ByVal value As Int32)
            If Me._CbrRecID <> value Then
                Me._CbrRecID = value
            End If
        End Set
    End Property

    Public Property SSN() As String
        Get
            Return Me._SSN
        End Get
        Set(ByVal value As String)
            If Me._SSN <> value Then
                Me._SSN = value
            End If
        End Set
    End Property

    Public Property LastName() As String
        Get
            Return Me._LastName
        End Get
        Set(ByVal value As String)
            If Me._LastName <> value Then
                Me._LastName = value
            End If
        End Set
    End Property

    Public Property FirstName() As String
        Get
            Return Me._FirstName
        End Get
        Set(ByVal value As String)
            If Me._FirstName <> value Then
                Me._FirstName = value
            End If
        End Set
    End Property

    Public Property DocNum() As String
        Get
            Return Me._DocNum
        End Get
        Set(ByVal value As String)
            If Me._DocNum <> value Then
                Me._DocNum = value
            End If
        End Set
    End Property

    Public Property Amount() As String
        Get
            Return Me._Amount
        End Get
        Set(ByVal value As String)
            If Me._Amount <> value Then
                Me._Amount = value
            End If
        End Set
    End Property

    Public Property AdminFee() As String
        Get
            Return Me._AdminFee
        End Get
        Set(ByVal value As String)
            If Me._AdminFee <> value Then
                Me._AdminFee = value
            End If
        End Set
    End Property

    Public Property DisbursedAmt() As String
        Get
            Return Me._DisbursedAmt
        End Get
        Set(ByVal value As String)
            If Me._DisbursedAmt <> value Then
                Me._DisbursedAmt = value
            End If
        End Set
    End Property

    Public Property BillDt() As String
        Get
            Return Me._BillDt
        End Get
        Set(ByVal value As String)
            If Me._BillDt <> value Then
                Me._BillDt = value
            End If
        End Set
    End Property

    Public Property GLDate() As String
        Get
            Return Me._GLDate
        End Get
        Set(ByVal value As String)
            If Me._GLDate <> value Then
                Me._GLDate = value
            End If
        End Set
    End Property

    Public Property BatchDate() As String
        Get
            Return Me._BatchDate
        End Get
        Set(ByVal value As String)
            If Me._BatchDate <> value Then
                Me._BatchDate = value
            End If
        End Set
    End Property

    Public Property GrpNum() As String
        Get
            Return Me._GrpNum
        End Get
        Set(ByVal value As String)
            If Me._GrpNum <> value Then
                Me._GrpNum = value
            End If
        End Set
    End Property

    Public Property Status() As String
        Get
            Return Me._Status
        End Get
        Set(ByVal value As String)
            If Me._Status <> value Then
                Me._Status = value
            End If
        End Set
    End Property

    Public Property StatusChgMemo() As String
        Get
            Return Me._StatusChgMemo
        End Get
        Set(ByVal value As String)
            If Me._StatusChgMemo <> value Then
                Me._StatusChgMemo = value
            End If
        End Set
    End Property

    Public Property Memo() As String
        Get
            Return Me._Memo
        End Get
        Set(ByVal value As String)
            If Me._Memo <> value Then
                Me._Memo = value
            End If
        End Set
    End Property

    Public Property BatchDesc() As String
        Get
            Return Me._BatchDesc
        End Get
        Set(ByVal value As String)
            If Me._BatchDesc <> value Then
                Me._BatchDesc = value
            End If
        End Set
    End Property

    Public Property GrpName() As String
        Get
            Return Me._GrpName
        End Get
        Set(ByVal value As String)
            If Me._GrpName <> value Then
                Me._GrpName = value
            End If
        End Set
    End Property

    Public Property RowCount() As Int32
        Get
            Return Me._RowCount
        End Get
        Set(ByVal value As Int32)
            If Me._RowCount <> value Then
                Me._RowCount = value
            End If
        End Set
    End Property
    Public Property MemberID() As String
        Get
            Return Me._MemberID
        End Get
        Set(ByVal value As String)
            If Me._MemberID <> value Then
                Me._MemberID = value
            End If
        End Set
    End Property
    Public Property ErrMsg As String
        Get
            Return _ErrMsg
        End Get
        Set(ByVal value As String)
            If Me._ErrMsg <> value Then
                Me._ErrMsg = value
            End If
        End Set
    End Property

End Class
Public Class QryBills
    Private _BilHdrId As String
    Private _BilTypCode As String
    Private _GrpNum As String
    Private _RepLocCode As String
    Private _BillAmt As String
    Private _BillDate As String
    Private _GlDate As String
    Private _StartDate As String
    Private _EndDate As String
    Private _ErrMsg As String

    Public Property BilHdrId As String
        Get
            Return Me._BilHdrId
        End Get
        Set(ByVal value As String)
            If Me._BilHdrId <> value Then
                Me._BilHdrId = value
            End If
        End Set
    End Property

    Public Property BilTypCode As String
        Get
            Return Me._BilTypCode
        End Get
        Set(ByVal value As String)
            If Me._BilTypCode <> value Then
                Me._BilTypCode = value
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

    Public Property RepLocCode As String
        Get
            Return Me._RepLocCode
        End Get
        Set(ByVal value As String)
            If Me._RepLocCode <> value Then
                Me._RepLocCode = value
            End If
        End Set
    End Property

    Public Property BillAmt As String
        Get
            Return Me._BillAmt
        End Get
        Set(ByVal value As String)
            If Me._BillAmt <> value Then
                Me._BillAmt = value
            End If
        End Set
    End Property

    Public Property BillDate As String
        Get
            Return Me._BillDate
        End Get
        Set(ByVal value As String)
            If Me._BillDate <> value Then
                Me._BillDate = value
            End If
        End Set
    End Property

    Public Property GlDate As String
        Get
            Return Me._GlDate
        End Get
        Set(ByVal value As String)
            If Me._GlDate <> value Then
                Me._GlDate = value
            End If
        End Set
    End Property

    Public Property StartDate As String
        Get
            Return Me._StartDate
        End Get
        Set(ByVal value As String)
            If Me._StartDate <> value Then
                Me._StartDate = value
            End If
        End Set
    End Property

    Public Property EndDate As String
        Get
            Return Me._EndDate
        End Get
        Set(ByVal value As String)
            If Me._EndDate <> value Then
                Me._EndDate = value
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
Public Class QryBillsList
    Private _BIL_HDR_ID As String
    Private _BIL_TYP_CODE As String
    Private _GRP_NUM As String
    Private _REP_LOC_CODE As String
    Private _BIL_AMT As String
    Private _BILL_DATE As String
    Private _GL_DATE As String
    Private _BIL_PERIOD_START_DATE As String
    Private _BIL_PERIOD_END_DATE As String
    Private _ErrMsg As String

    Public Property BIL_HDR_ID As String
        Get
            Return Me._BIL_HDR_ID
        End Get
        Set(ByVal value As String)
            If Me._BIL_HDR_ID <> value Then
                Me._BIL_HDR_ID = value
            End If
        End Set
    End Property

    Public Property BIL_TYP_CODE As String
        Get
            Return Me._BIL_TYP_CODE
        End Get
        Set(ByVal value As String)
            If Me._BIL_TYP_CODE <> value Then
                Me._BIL_TYP_CODE = value
            End If
        End Set
    End Property

    Public Property GRP_NUM As String
        Get
            Return _GRP_NUM
        End Get
        Set(ByVal value As String)
            If Me._GRP_NUM <> value Then
                Me._GRP_NUM = value
            End If
        End Set
    End Property

    Public Property REP_LOC_CODE As String
        Get
            Return Me._REP_LOC_CODE
        End Get
        Set(ByVal value As String)
            If Me._REP_LOC_CODE <> value Then
                Me._REP_LOC_CODE = value
            End If
        End Set
    End Property

    Public Property BIL_AMT As String
        Get
            Return Me._BIL_AMT
        End Get
        Set(ByVal value As String)
            If Me._BIL_AMT <> value Then
                Me._BIL_AMT = value
            End If
        End Set
    End Property

    Public Property BILL_DATE As String
        Get
            Return Me._BILL_DATE
        End Get
        Set(ByVal value As String)
            If Me._BILL_DATE <> value Then
                Me._BILL_DATE = value
            End If
        End Set
    End Property

    Public Property GL_DATE As String
        Get
            Return Me._GL_DATE
        End Get
        Set(ByVal value As String)
            If Me._GL_DATE <> value Then
                Me._GL_DATE = value
            End If
        End Set
    End Property

    Public Property BIL_PERIOD_START_DATE As String
        Get
            Return Me._BIL_PERIOD_START_DATE
        End Get
        Set(ByVal value As String)
            If Me._BIL_PERIOD_START_DATE <> value Then
                Me._BIL_PERIOD_START_DATE = value
            End If
        End Set
    End Property

    Public Property BIL_PERIOD_END_DATE As String
        Get
            Return Me._BIL_PERIOD_END_DATE
        End Get
        Set(ByVal value As String)
            If Me._BIL_PERIOD_END_DATE <> value Then
                Me._BIL_PERIOD_END_DATE = value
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