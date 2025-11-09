'================================================================================================================================
' Purpose : To Bill Generate Bill.

'   Who             When             What
'' --------        -------          -------
''  Bala            25-Aug-15        Intial
''  Ramsekar.K      03-Nov-15        Filter Changes - All Cases. 
''  Revathy.P       23-Nov-15        Sorting Changes.
''  Manimaran.M     07-Dec-15        To fix alert message in all buttons. While page load billhdrs grid cannot retrive base on reploc grid
''  Ushanandhini.M  26-Sep-16        Revisit
''  Santhi          03-Mar-17        Added Not Page.IsPostBack condition in Page_Load for setting Month and Year Values.
''  M.Ushanandhini  13-Mar-17        Change Group Num filter into DropDown in rgGenBillingLoc Grid
''  M.Ushanandhini  16-Mar-17        Show GetRecord (Button) in Radgrid Header and changed Period Start Date and Period End Date Column as 'GridDateTimeColumn'
''  K.Jusmitha      27-Apr-17        ClientSide Conversion
''  K.Jusmitha      10-Aug-17        Enabled the checkbox in rgGenerateBill Grid.
''  K.Jusmitha      14-Sep-17        Removed the Invert Selection button and added paging,select all option for rgGenBillingLoc grid.
''  K.Jusmitha      10-Nov-17        Fixed CheckBox not created issue.
''  Divya S.R       02-Aug-19        Rdf to Trdx Conversion and TrdxReport calling via New Webservice call.
''  Rajesh P        25-Oct-19        Column added to Expose Company Name in rgGenBillingLoc
''  Pavithra D,     12-Nov-19        Rdf to Trdx Conversion.
''  Bilal J
''  B.Renuka        04-Dec-19        To fix the cancelled bill issue while downloading excel and alignment changes in rgGenBillingLoc Grid.
''  Bilal J         30-Dec-19        Fixed Report calling error in - BalFwdDetailsForBill Report.
''  Sangeetha M     01-Apr-2020      Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                   , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''  Sruthi V        08-Jan-2020      Changed Report path calling via new web service in rbAllocation for BillFundAllocationsReport.
''
''  Yohapriya S     19-Jun-2020      Changed Report path calling via new web service in rbAllocation for EmployeeCensus and EmployeeCensusLandscape Reports.
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Imports ReportsWS
Imports System.IO

Partial Class Bill_GenerateBill
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim BillKey, ActivityKey As String
    Dim report As New wsBackStage


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsTelerikReport.asmx"))
        If Not Page.IsPostBack Then
            rtbYear.Text = DateTime.Now.Year.ToString()
            rcbMonth.SelectedValue = Format(DateTime.Now, "MM")
        End If
        DisableButton()
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    ''To bind rgGenBillingLoc
    <WebMethod(EnableSession:=True)>
    Public Shared Function BillGenLoc(ByVal cbInactive As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of GenerateBill)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGeneratingLoc As New OracleDataAdapter
        Dim dsGeneratingLoc As New DataSet()
        Dim GenerateBillList As New System.Collections.Generic.List(Of GenerateBill)
        Dim query As String
        Dim l_GeneratingLoc As New GenerateBill
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GeneratingLoc = New GenerateBill
            l_GeneratingLoc.ErrMsg = "Session Expired"
            GenerateBillList.Add(l_GeneratingLoc)
            Return GenerateBillList
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " grp_num,rep_loc_code ", sortExpression)

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = "SELECT * FROM ( " &
                                        " SELECT " &
                                                " q.* " &
                                                " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM " &
                                                " (SELECT " &
                                                        " rp.rep_loc_id " &
                                                        " , g.grp_id            grp_id " &
                                                        " , rp.description	    description " &
                                                        " , rp.rep_loc_code	    rep_loc_code " &
                                                        " , g.grp_num		    grp_num " &
                                                        " , g.name		        name " &
                                                        " , aic.adh_inv_comp_id " &
                                                        " , aic.company_name " &
                                                    " FROM " &
                                                        " reporting_locations rp " &
                                                        " JOIN groups g ON (g.grp_id = rp.grp_id) " &
                                                        " LEFT JOIN adhoc_invoice_companies    aic   ON (aic.adh_inv_comp_id= rp.adh_inv_comp_id) " &
                                                    " WHERE " &
                                                        " ( rp.billable_flag = 'Y' OR rp.cobra_flag  = 'Y' ) " &
                                                        " AND  ( '" & cbInactive & "'  = 'Y' OR EXISTS " &
                                                        " ( " &
                                                            " SELECT " &
                                                                " 1 " &
                                                            " FROM " &
                                                                " plans		            p " &
                                                                " , plan_billing_info	pbi " &
                                                            " WHERE " &
                                                                " p.grp_id = rp.grp_id " &
                                                                " AND p.pln_id = pbi.pln_id " &
                                                                " AND TRUNC(SYSDATE) BETWEEN p.effective_date AND p.termination_date " &
                                                            " ) " &
                                                    " )" &
                                                        " ) q WHERE 1 = 1 " & filterExpression.ToUpper &
                                 " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daGeneratingLoc.SelectCommand = cmd
            daGeneratingLoc.Fill(dsGeneratingLoc)

            For Each drGeneratingLoc As DataRow In dsGeneratingLoc.Tables(0).Rows
                l_GeneratingLoc = New GenerateBill
                l_GeneratingLoc.rep_loc_id = drGeneratingLoc("rep_loc_id").ToString
                l_GeneratingLoc.rep_loc_code = drGeneratingLoc("rep_loc_code").ToString
                l_GeneratingLoc.grp_id = drGeneratingLoc("grp_id").ToString
                l_GeneratingLoc.description = drGeneratingLoc("description").ToString
                l_GeneratingLoc.grp_num = drGeneratingLoc("grp_num").ToString
                l_GeneratingLoc.name = drGeneratingLoc("name").ToString
                l_GeneratingLoc.company_name = drGeneratingLoc("company_name").ToString
                l_GeneratingLoc.RowCount = drGeneratingLoc("rows_count").ToString
                l_GeneratingLoc.ErrMsg = "SUCCESS"
                GenerateBillList.Add(l_GeneratingLoc)
            Next

        Catch ex As Exception
            l_GeneratingLoc = New GenerateBill
            l_GeneratingLoc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GenerateBillList.Add(l_GeneratingLoc)
        Finally
            dsGeneratingLoc.Clear()
            daGeneratingLoc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GenerateBillList
    End Function

    '' To bind rgGenerateBill
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGenerateBill(ByVal RepLocId As String, ByVal Cancelled As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetBill)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daBillHdrs As New OracleDataAdapter
        Dim dsBillHdrs As New DataSet()
        Dim l_sortExpression As String
        Dim query, filterExpressionVal As String
        Dim BillHdrsList As New System.Collections.Generic.List(Of GetBill)
        Dim l_BillHdrs As New GetBill
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillHdrs = New GetBill
            l_BillHdrs.ErrMsg = "Session Expired"
            BillHdrsList.Add(l_BillHdrs)
            Return BillHdrsList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY bil_period_start_date desc,bil_period_end_date desc" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.ColumnUniqueName = "bil_period_start_date" Or expression.ColumnUniqueName = "bil_period_end_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            filterExpressionVal = wsBill.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + "AND" + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        Try
            con.Open()

            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                " SELECT " &
                                                    " bh.bil_hdr_id " &
                                                    " , rp.bil_rate_break " &
                                                    " , rp.bil_census_break " &
                                                    " , rp.rep_loc_summary_flag " &
                                                    " , bh.bil_period_start_date  " &
                                                    " , bh.bil_period_end_date " &
                                                    " , bh.bill_num " &
                                                    " , bst.bill_status_code " &
                                                    " , bh.memo " &
                                                    " , bh.void_reason " &
                                                " FROM " &
                                                    " bill_hdrs                 bh " &
                                                    " JOIN bill_status_types    bst ON ( bh.bil_sta_id = bst.bil_sta_id ) " &
                                                    " JOIN reporting_locations  rp ON (bh.rep_loc_id  = rp.rep_loc_id) " &
                                                " WHERE " &
                                                    " bh.rep_loc_id = " & RepLocId & " " &
                                                    " AND BIL_TYP_ID=bil_pkg.get_bill_bill_typ_id " &
                                                    " AND ( '" & Cancelled & "' = 'Y' " &
                                                            " OR " &
                                                    " ('" & Cancelled & "' = 'N' and bill_status_code IN ('NEW', 'APPROVED') ) ) " &
                                                " ORDER BY " &
                                                    " bh.bil_period_start_date desc " &
                                                    " , bh.bil_period_end_date desc " &
                                                            " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daBillHdrs.SelectCommand = cmd
            daBillHdrs.Fill(dsBillHdrs)

            For Each drBillHdrs As DataRow In dsBillHdrs.Tables(0).Rows
                l_BillHdrs = New GetBill
                l_BillHdrs.bil_hdr_id = drBillHdrs("bil_hdr_id").ToString
                l_BillHdrs.bil_rate_break = drBillHdrs("bil_rate_break").ToString
                l_BillHdrs.bil_census_break = drBillHdrs("bil_census_break").ToString
                l_BillHdrs.rep_loc_summary_flag = drBillHdrs("rep_loc_summary_flag").ToString
                If drBillHdrs("bil_period_start_date").ToString <> "" Then
                    l_BillHdrs.bil_period_start_date = Format(Convert.ToDateTime(drBillHdrs("bil_period_start_date").ToString), "MM-dd-yyyy")
                Else
                    l_BillHdrs.bil_period_start_date = drBillHdrs("bil_period_start_date").ToString
                End If
                If drBillHdrs("bil_period_end_date").ToString <> "" Then
                    l_BillHdrs.bil_period_end_date = Format(Convert.ToDateTime(drBillHdrs("bil_period_end_date").ToString), "MM-dd-yyyy")
                Else
                    l_BillHdrs.bil_period_end_date = drBillHdrs("bil_period_end_date").ToString
                End If
                l_BillHdrs.bill_num = drBillHdrs("bill_num").ToString
                l_BillHdrs.bill_status_code = drBillHdrs("bill_status_code").ToString
                l_BillHdrs.memo = drBillHdrs("memo").ToString
                l_BillHdrs.void_reason = drBillHdrs("void_reason").ToString
                l_BillHdrs.RowCount = drBillHdrs("rows_count").ToString
                l_BillHdrs.ErrMsg = "SUCCESS"
                BillHdrsList.Add(l_BillHdrs)
            Next
        Catch ex As Exception
            l_BillHdrs = New GetBill
            l_BillHdrs.ErrMsg = ex.Message.ToString.Replace("""", " ' ")
            BillHdrsList.Add(l_BillHdrs)
        Finally
            dsBillHdrs.Clear()
            daBillHdrs.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BillHdrsList
    End Function

    '' To update record for memo and voidreason
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageGenerateBill(ByVal bil_hdr_id As String, ByVal memo As String, ByVal void_reason As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim bilhdrid As New OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try

            query = " BEGIN " &
                            " IF :P_BIL_HDR_ID IS NOT NULL THEN " &
                                    " UPDATE " &
                                            " bill_hdrs " &
                                    " SET " &
                                            " memo = :P_MEMO " &
                                            " , void_reason = :P_VOID_REASON " &
                                    " WHERE " &
                                            " bil_hdr_id = :P_BIL_HDR_ID ; " &
                         " END IF ; " &
                                    " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                     " WHEN OTHERS THEN " &
                      " :P_MESSAGE := 'Error in updating bill_hdrs - ' || SQLERRM ; " &
                      " ROLLBACK ; " &
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            bilhdrid = New OracleParameter("P_BIL_HDR_ID", OracleType.Number, 10)
            bilhdrid.Direction = ParameterDirection.InputOutput

            If bil_hdr_id = "" Then
                bilhdrid.Value = DBNull.Value
            Else
                bilhdrid.Value = bil_hdr_id
            End If
            cmd.Parameters.Add(bilhdrid)
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 255).Value = memo
            cmd.Parameters.Add("P_VOID_REASON", OracleType.VarChar, 255).Value = void_reason

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = "SUCCESS|" + bilhdrid.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    '' To Bind record for Activity Grid
    <WebMethod(EnableSession:=True)>
    Public Shared Function Activity(ByVal BilHdrId As String) As System.Collections.Generic.IList(Of GetActivity)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daActivity As New OracleDataAdapter
        Dim dsActivity As New DataSet()
        Dim ActivityList As New System.Collections.Generic.List(Of GetActivity)
        Dim query As String
        Dim l_Activity As New GetActivity

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Activity = New GetActivity
            l_Activity.ErrMsg = "Session Expired"
            ActivityList.Add(l_Activity)
            Return ActivityList
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " SELECT " &
                                    " q.* " &
                    " FROM " &
                                " ( SELECT " &
                                        " action " &
                                        " , script " &
                                        " , print_flag " &
                                        " , bil_act_id " &
                                " FROM " &
                                        " bill_activities " &
                                " WHERE " &
                                        " bil_hdr_id = " & BilHdrId & " " &
                                " ORDER BY " &
                                        " action ) q WHERE 1 = 1 "
            con.Open()
            cmd = New OracleCommand(query, con)
            daActivity.SelectCommand = cmd
            daActivity.Fill(dsActivity)

            For Each drActivity As DataRow In dsActivity.Tables(0).Rows
                l_Activity = New GetActivity
                l_Activity.action = drActivity("action").ToString
                l_Activity.script = drActivity("script").ToString
                l_Activity.print_flag = drActivity("print_flag").ToString
                l_Activity.bil_act_id = drActivity("bil_act_id").ToString
                l_Activity.ErrMsg = "SUCCESS"
                ActivityList.Add(l_Activity)

            Next

        Catch ex As Exception
            l_Activity = New GetActivity
            l_Activity.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ActivityList.Add(l_Activity)
        Finally
            dsActivity.Clear()
            daActivity.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ActivityList
    End Function

    ''To update record for print and script in Activity grid
    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageActivities(ByVal bil_act_id As String, ByVal print_flag As String, ByVal script As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim bilactid As New OracleParameter
        Dim query As String
        Dim result As String = "SUCCESS|"
        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            query = " BEGIN " &
                            " IF :P_BIL_ACT_ID IS NOT NULL THEN " &
                                " UPDATE " &
                                        " bill_activities " &
                                " SET " &
                                        " print_flag  = :P_PRINT_FLAG " &
                                        " , script    = :P_SCRIPT " &
                                " WHERE " &
                                        " bil_act_id = :P_BIL_ACT_ID ; " &
                        " END IF; " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                                    " Exception " &
                                " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'Error in updating bill_activities - ' || SQLERRM ; " &
                            " ROLLBACK ; " &
                        " End; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PRINT_FLAG", OracleType.VarChar, 1).Value = print_flag
            cmd.Parameters.Add("P_SCRIPT", OracleType.VarChar, 255).Value = script
            bilactid = New OracleParameter("P_BIL_ACT_ID", OracleType.Number, 10)
            bilactid.Direction = ParameterDirection.InputOutput

            If bil_act_id = "" Then
                bilactid.Value = DBNull.Value
            Else
                bilactid.Value = bil_act_id
            End If
            cmd.Parameters.Add(bilactid)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = "SUCCESS|" + bilactid.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    ''Generate Button
    <WebMethod(EnableSession:=True)>
    Public Shared Function GenerateButton(ByVal mode As String, ByVal cbInactive As String, ByVal RepLocId As String, ByVal filterExpression As String, ByVal rcbMonth As String, ByVal rtbYear As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        Try
            query = " DECLARE " &
                                " l_bill_end_date       DATE := SYSDATE;" &
                                " l_bill_start_date     DATE := SYSDATE;" &
                                " l_pos                 NUMBER := 1 ; " &
                                " l_len_str             NUMBER :=0 ; " &
                                " P_MESSAGE             VARCHAR2(4000); " &
                                " P_MODE                VARCHAR2(5); " &
                            " BEGIN " &
                                    " l_bill_start_date := TO_DATE('" & rcbMonth & "' || '-01-' || to_char(" & rtbYear & "), 'MM-DD-RRRR'); " &
                                    " SELECT last_day(l_bill_start_date) INTO l_bill_end_date FROM DUAL;   " &
                            " FOR rec IN ( " &
                                    " SELECT " &
                                        " rp.rep_loc_id " &
                                        " , g.grp_id            grp_id  " &
                                        " , rp.description	    description  " &
                                        " , rp.rep_loc_code	    rep_loc_code  " &
                                        " , g.grp_num		    grp_num  " &
                                        " , g.name		        name  " &
                                        " , aic.company_name    company_name" &
                                " FROM " &
                                        " reporting_locations                rp  " &
                                        " JOIN groups                        g   ON (g.grp_id = rp.grp_id)  " &
                                        " LEFT JOIN adhoc_invoice_companies  aic ON (rp.adh_inv_comp_id = aic.adh_inv_comp_id)" &
                                " WHERE " &
                                  " ( rp.billable_flag = 'Y' OR rp.cobra_flag  = 'Y' ) " &
                                            " AND  ( '" & cbInactive & "' = 'Y' OR EXISTS " &
                                                    " ( " &
                                                            " SELECT " &
                                                                " 1 " &
                                                            " FROM " &
                                                                 " plans		            p " &
                                                                " , plan_billing_info	pbi " &
                                                            " WHERE " &
                                                                " p.grp_id = rp.grp_id " &
                                                                " AND p.pln_id = pbi.pln_id " &
                                                                " AND TRUNC(SYSDATE) BETWEEN p.effective_date AND p.termination_date ) " &
                                            " AND :P_MODE = 'ALL' ) " &
                                        filterExpression.ToUpper &
                                    " UNION ALL " &
                                        " SELECT " &
                                                " rp.rep_loc_id " &
                                                " , g.grp_id            grp_id  " &
                                                " , rp.description	    description  " &
                                                " , rp.rep_loc_code	    rep_loc_code  " &
                                                " , g.grp_num		    grp_num  " &
                                                " , g.name		        name  " &
                                                " , aic.company_name    company_name" &
                                        " FROM " &
                                                " reporting_locations                 rp  " &
                                                " JOIN groups                         g    ON (g.grp_id = rp.grp_id)  " &
                                                " LEFT JOIN adhoc_invoice_companies   aic  ON (rp.adh_inv_comp_id = aic.adh_inv_comp_id)" &
                                        " WHERE " &
                                              " :P_MODE <> 'ALL' " &
                                              " AND rep_loc_id IN ( SELECT rep_loc_id FROM reporting_locations WHERE rep_loc_id = regexp_substr(rep_loc_id, :P_REP_LOC_ID)) " &
                                     " ) LOOP " &
                                           " bil_pkg.create_bill (  " &
                                                " rec.grp_id " &
                                                " , rec.rep_loc_id " &
                                                " , l_bill_start_date " &
                                                " , l_bill_end_date ); " &
                                                " l_pos := l_len_str+1;     " &
                                         " END LOOP;           " &
                                   "  :P_MESSAGE := 'SUCCESS';  " &
                             " EXCEPTION  " &
                            " WHEN OTHERS THEN " &
                        "  :P_MESSAGE := 'CONTACT ADMINISTRATOR-'|| SQLERRM; " &
                     " ROLLBACK; " &
               " END; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar, 4000).Value = IIf(RepLocId <> "", RepLocId, DBNull.Value)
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

    ''View (In XLS)
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetExcelFileName(ByVal bil_hdr_id As String) As String
        Dim cmd As New OracleCommand
        Dim msg As OracleParameter
        Dim file_name As OracleParameter
        Dim l_sqlConnStr As New ConnString
        Dim Result As String = "SUCCESS"
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim Query As String = " DECLARE " &
                                        " l_port_att_id     NUMBER ; " &
                                        " l_file_name       VARCHAR2(100) ; " &
                                        " l_count	    NUMBER;" &
                                        " BEGIN " &
                                              "SELECT count(*) " &
                                              "INTO l_count      " &
                                              "FROM portal_attachments " &
                                              "WHERE bil_hdr_id = :P_BIL_HDR_ID AND FILE_NAME LIKE '%.XLS';" &
                                              " IF l_count >0 THEN " &
                                                        " BEGIN " &
                                                                " SELECT port_att_id " &
                                                                " INTO l_port_att_id " &
                                                                " FROM portal_attachments " &
                                                                " WHERE bil_hdr_id = :P_BIL_HDR_ID " &
                                                                " AND FILE_NAME LIKE '%.XLS';" &
                                                        " EXCEPTION " &
                                                                " WHEN OTHERS THEN " &
                                                                        " l_port_att_id := NULL ; " &
                                                        " END ; " &
                                                        " /* Show the attachment */ " &
                                                        " IF l_port_att_id IS NOT NULL THEN " &
                                                                " portal_pkg.exp_port_attachment(l_port_att_id, l_file_name) ; " &
                                                                " :P_FILE_NAME := l_file_name ; " &
                                                        " END IF ; " &
                                                        " END IF; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                 " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                            " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)

            file_name = New OracleParameter("P_FILE_NAME", OracleType.Char, 80)
            file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(file_name)

            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            file_name.Value = file_name.Value.ToString().Trim()
            If msg.Value <> "SUCCESS" Then
                Result = "ERROR|" + msg.Value.ToString.Replace("""", "'")
            Else
                If file_name.Value <> "" Then
                    Result = "SUCCESS|" + "FILE_NAME|" + file_name.Value
                End If
            End If

        Catch ex As Exception
            Result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function

    ''VoidFormat
    <WebMethod(EnableSession:=True)>
    Public Shared Function VoidFormat(ByVal bil_hdr_id As String) As String
        Dim cmd As New OracleCommand
        Dim l_sqlConnStr As New ConnString
        Dim Result As String = "SUCCESS"
        Dim l_format As String = ""
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim Query As String = " SELECT bil_pkg.bil_can_cancel( " & bil_hdr_id & ") FROM DUAL "
            con.Open()
            cmd = New OracleCommand(Query, con)
            l_format = cmd.ExecuteScalar()
            Result = "SUCCESS|" + l_format
        Catch ex As Exception
            Result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function

    ''Void(cancel)
    <WebMethod(EnableSession:=True)>
    Public Shared Function VoidCancel(ByVal bil_hdr_id As String) As String
        Dim cmd As New OracleCommand
        Dim l_sqlConnStr As New ConnString
        Dim Result As String = "SUCCESS"
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            con.Open()
            cmd = New OracleCommand("bil_pkg.cancel_bill", con)                                    '
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("p_bil_hdr_id", OracleType.VarChar, 20).Value = bil_hdr_id
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            Result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function

    ''Bal Fwd Details
    <WebMethod(EnableSession:=True)>
    Public Shared Function BalFwd(ByVal bil_hdr_id As String) As String
        Dim cmd As New OracleCommand
        Dim msg As OracleParameter
        Dim l_count As OracleParameter
        Dim l_sqlConnStr As New ConnString
        Dim Result As String = "SUCCESS"
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim Query As String =
                                        " BEGIN " &
                                              " SELECT count(*) " &
                                              " INTO :P_COUNT " &
                                              " FROM bill_bal_fwd_amt_details " &
                                              " WHERE bil_hdr_id = :P_BIL_HDR_ID ;" &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                 " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                            " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)

            l_count = New OracleParameter("P_COUNT", OracleType.Char, 20)
            l_count.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_count)

            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            l_count.Value = l_count.Value.ToString().Trim()
            If msg.Value <> "SUCCESS" Then
                Result = "ERROR|" + msg.Value.ToString.Replace("""", "'")
            Else
                Result = "SUCCESS|" + l_count.Value
            End If

        Catch ex As Exception
            Result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function

    ''View(In PDF)
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPDFFileName(ByVal bil_hdr_id As String) As String
        Dim cmd As New OracleCommand
        Dim msg As OracleParameter
        Dim file_format As OracleParameter
        Dim file_name As OracleParameter
        Dim l_sqlConnStr As New ConnString
        Dim Result As String = "SUCCESS"
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim Query As String = " DECLARE " &
                                        " l_port_att_id     NUMBER ; " &
                                        " l_file_name       VARCHAR2(100) ; " &
                                        " l_count	    NUMBER;" &
                                        " BEGIN " &
                                              "SELECT count(*) " &
                                              "INTO l_count      " &
                                              "FROM portal_attachments " &
                                              "WHERE bil_hdr_id = :P_BIL_HDR_ID AND FILE_NAME LIKE '%.PDF';" &
                                              " IF l_count >0 THEN " &
                                                        " BEGIN " &
                                                                " SELECT port_att_id " &
                                                                " INTO l_port_att_id " &
                                                                " FROM portal_attachments " &
                                                                " WHERE bil_hdr_id = :P_BIL_HDR_ID " &
                                                                " AND FILE_NAME LIKE '%.PDF';" &
                                                        " EXCEPTION " &
                                                                " WHEN OTHERS THEN " &
                                                                        " l_port_att_id := NULL ; " &
                                                        " END ; " &
                                                        " /* Show the attachment */ " &
                                                        " IF l_port_att_id IS NOT NULL THEN " &
                                                                " portal_pkg.exp_port_attachment(l_port_att_id, l_file_name) ; " &
                                                                " :P_FILE_NAME := l_file_name ; " &
                                                        " END IF ; " &
                                            " ELSE " &
                                                    "SELECT bil_pkg.find_bill_format ( :P_BIL_HDR_ID, 'N' ) INTO :P_BILL_FORMAT FROM DUAL ;" &
                                            " END IF; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                            " EXCEPTION " &
                                                 " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                                    " ROLLBACK; " &
                                            " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_HDR_ID", OracleType.Number, 10).Value = bil_hdr_id

            msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(msg)

            file_format = New OracleParameter("P_BILL_FORMAT", OracleType.Char, 40)
            file_format.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(file_format)

            file_name = New OracleParameter("P_FILE_NAME", OracleType.Char, 80)
            file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(file_name)

            cmd.ExecuteNonQuery()
            msg.Value = msg.Value.ToString().Trim()
            file_format.Value = file_format.Value.ToString().Trim()
            file_name.Value = file_name.Value.ToString().Trim()
            If msg.Value <> "SUCCESS" Then
                Result = "ERROR|" + msg.Value.ToString.Replace("""", "'")
            Else
                If file_format.Value <> "" Then
                    Result = "SUCCESS|" + "FILE_FORMAT|" + file_format.Value
                ElseIf file_name.Value <> "" Then
                    Result = "SUCCESS|" + "FILE_NAME|" + file_name.Value
                End If
            End If

        Catch ex As Exception
            Result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return Result
    End Function

    ''Disable Button(View)
    Protected Sub DisableButton()
        Dim l_true_false As String = ""
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim DisbleBtn As String = " SELECT bil_pkg.user_bill_view_only ( USER ) FROM DUAL "
        Try
            con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand(DisbleBtn, con)
            l_true_false = cmd.ExecuteScalar()
        Catch ex As Exception
            ramGenBilling.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        If l_true_false = "TRUE" Then
            rbGenerate.Visible = False
            rbActivities.Visible = False
            rbVoid.Visible = False
            rbAllocation.Visible = False
            rgGenBillingLoc.MasterTableView.Columns.FindByUniqueName("Selectbill").Visible = False
            rgGenerateBill.MasterTableView.Columns.FindByUniqueName("GenBillEditCmdClmn").Visible = False
        Else
        End If
    End Sub

    Public Class GenerateBill
        Private _rep_loc_id As String
        Private _grp_id As String
        Private _description As String
        Private _rep_loc_code As String
        Private _grp_num As String
        Private _name As String
        Private _company_name As String
        Private _RowCount As String
        Private _ErrMsg As String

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

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property company_name() As String
            Get
                Return Me._company_name
            End Get
            Set(ByVal value As String)
                If Me._company_name <> value Then
                    Me._company_name = value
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

    Public Class GetBill
        Private _bil_hdr_id As String
        Private _bil_rate_break As String
        Private _bil_census_break As String
        Private _rep_loc_summary_flag As String
        Private _bil_period_start_date As String
        Private _bil_period_end_date As String
        Private _bill_num As String
        Private _bill_status_code As String
        Private _memo As String
        Private _void_reason As String
        Private _errMsg As String
        Private _RowCount As String

        Public Property bil_hdr_id() As String
            Get
                Return Me._bil_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_hdr_id <> value Then
                    Me._bil_hdr_id = value
                End If
            End Set
        End Property

        Public Property bil_rate_break() As String
            Get
                Return Me._bil_rate_break
            End Get
            Set(ByVal value As String)
                If Me._bil_rate_break <> value Then
                    Me._bil_rate_break = value
                End If
            End Set
        End Property

        Public Property bil_census_break() As String
            Get
                Return Me._bil_census_break
            End Get
            Set(ByVal value As String)
                If Me._bil_census_break <> value Then
                    Me._bil_census_break = value
                End If
            End Set
        End Property

        Public Property rep_loc_summary_flag() As String
            Get
                Return Me._rep_loc_summary_flag
            End Get
            Set(ByVal value As String)
                If Me._rep_loc_summary_flag <> value Then
                    Me._rep_loc_summary_flag = value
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

        Public Property bill_status_code() As String
            Get
                Return Me._bill_status_code
            End Get
            Set(ByVal value As String)
                If Me._bill_status_code <> value Then
                    Me._bill_status_code = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property void_reason() As String
            Get
                Return Me._void_reason
            End Get
            Set(ByVal value As String)
                If Me._void_reason <> value Then
                    Me._void_reason = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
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

    End Class

    Public Class GetActivity
        Private _action As String
        Private _script As String
        Private _print_flag As String
        Private _bil_act_id As String
        Private _ErrMsg As String

        Public Property action() As String
            Get
                Return Me._action
            End Get
            Set(ByVal value As String)
                If Me._action <> value Then
                    Me._action = value
                End If
            End Set
        End Property

        Public Property script() As String
            Get
                Return Me._script
            End Get
            Set(ByVal value As String)
                If Me._script <> value Then
                    Me._script = value
                End If
            End Set
        End Property

        Public Property print_flag() As String
            Get
                Return Me._print_flag
            End Get
            Set(ByVal value As String)
                If Me._print_flag <> value Then
                    Me._print_flag = value
                End If
            End Set
        End Property

        Public Property bil_act_id() As String
            Get
                Return Me._bil_act_id
            End Get
            Set(ByVal value As String)
                If Me._bil_act_id <> value Then
                    Me._bil_act_id = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunBillReports(ByVal paramlist As String, ByVal reportname As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramlist, destformat)
        Return OutFileName
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function BillSummary(ByVal bil_hdr_id As String, ByVal census_breakup_flag As String) As System.Collections.Generic.IList(Of BillSummaryQuery)
        Dim bill_summary As New System.Collections.Generic.List(Of BillSummaryQuery)
        Dim l_bill_summary As New BillSummaryQuery
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim ErrMsg As New OracleParameter
        Dim Query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()

        If HttpContext.Current.Session("username") Is Nothing Then
            l_bill_summary = New BillSummaryQuery
            l_bill_summary.ErrMsg = "Session Expired"
            bill_summary.Add(l_bill_summary)
            Return bill_summary
        End If

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            Query = " SELECT " &
                            " , rl.rep_loc_id								bs_rep_loc_id	" &
                         " FROM " &
                            " bill_hdrs				bh	" &
                            " Join bill_details 			bd 	On 	( bd.bil_hdr_id = bh.bil_hdr_id ) " &
                            "JOIN part_reporting_locations		prl	ON	( bd.prt_loc_id = prl.prt_loc_id ) " &
                            "Join reporting_locations		rl	ON	( prl.rep_loc_id = rl.rep_loc_id ) " &
                            "JOIN groups				g	ON	( g.grp_id = rl.grp_id )	" &
                            "Join( SELECT " &
                                        " bh.bil_hdr_id " &
                                   " FROM " &
                                        "  bill_hdrs			bh " &
                                        " JOIN reporting_locations	rl	USING  ( rep_loc_id ) " &
                                        " JOIN groups			g	USING	 ( grp_id ) " &
                                        " Join addresses			a	USING	 ( rep_loc_id ) " &
                                        " JOIN address_types		at	USING	 ( add_type_id ) " &
                                  " WHERE " &
                                       " bh.bil_hdr_id = DECODE(" & bil_hdr_id & ", NULL, bh.bil_hdr_id, " & bil_hdr_id & " )  " &
                                       "  AND at.add_type_code = 'BILLTO' " &
                                       " AND a.active_flag = 'Y' " &
                            " ) q ON (1=1) " &
                         " WHERE " &
                            " bh.bil_hdr_id = DECODE( " & bil_hdr_id & ", NULL, bh.bil_hdr_id, " & bil_hdr_id & " ) " &
                        " ORDER BY" &
                            " g.name " &
                            " , rl.description "

            cmd = New OracleCommand(Query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_bill_summary = New BillSummaryQuery
                l_bill_summary.bs_bil_hdr_id = dr("bs_bil_hdr_id").ToString
                l_bill_summary.bs_rep_loc_code = dr("bs_rep_loc_code1").ToString
                l_bill_summary.bs_rep_loc_id = dr("bs_rep_loc_id").ToString
                ''l_Counties.RowCount = dr("rows_count").ToString
                l_bill_summary.ErrMsg = "SUCCESS"
                bill_summary.Add(l_bill_summary)
            Next
        Catch ex As Exception
            l_bill_summary = New BillSummaryQuery
            l_bill_summary.ErrMsg = ex.Message.ToString.Replace("""", "'")
            bill_summary.Add(l_bill_summary)
        Finally
            ds.Clear()
            ds.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return bill_summary
    End Function
    Public Class BillSummaryQuery
        Private _bs_bil_hdr_id As String
        Private _bs_rep_loc_code As String
        Private _bs_rep_loc_id As String
        Private _ErrMsg As String
        Public Property bs_bil_hdr_id() As String
            Get
                Return Me._bs_bil_hdr_id
            End Get
            Set(ByVal value As String)
                If Me.bs_bil_hdr_id <> value Then
                    Me._bs_bil_hdr_id = value
                End If
            End Set
        End Property
        Public Property bs_rep_loc_code() As String
            Get
                Return Me._bs_rep_loc_code
            End Get
            Set(ByVal value As String)
                If Me.bs_rep_loc_code <> value Then
                    Me._bs_rep_loc_code = value
                End If
            End Set
        End Property
        Public Property bs_rep_loc_id() As String
            Get
                Return Me._bs_rep_loc_id
            End Get
            Set(ByVal value As String)
                If Me.bs_rep_loc_id <> value Then
                    Me._bs_rep_loc_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me.ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    Public Shared Function DeserializeReport(ByVal uriReportSource As Telerik.Reporting.UriReportSource) As Telerik.Reporting.Report
        Dim settings = New System.Xml.XmlReaderSettings()
        settings.IgnoreWhitespace = True
        Using xmlReader = System.Xml.XmlReader.Create(uriReportSource.Uri, settings)
            Dim xmlSerializer = New Telerik.Reporting.XmlSerialization.ReportXmlSerializer()
            Dim report = DirectCast(xmlSerializer.Deserialize(xmlReader), Telerik.Reporting.Report)
            Return report
        End Using
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEmployeeCensusLandscapeRpt(ByVal BIL_HDR_ID As String, ByVal SHOW_RATE_BREAKUP As String, ByVal CENSUS_BREAKUP As String, ByVal SHOW_REP_LOC_DUE_BREAKUP As String) As String
        Dim fileName As String = ""
        Dim EmpCensus As New Telerik.Reporting.ReportBook()
        Dim EmployeeCensus As New Telerik.Reporting.Report()
        Dim EmployeeCensusSubReport As New Telerik.Reporting.Report()
        Dim l_reportSource As New Telerik.Reporting.UriReportSource()

        l_reportSource.Uri = HttpContext.Current.Server.MapPath("~/Reports/EmployeeCensusLandscape.trdx")
        EmployeeCensus = DeserializeReport(l_reportSource)
        EmpCensus.Reports.Add(EmployeeCensus)
        EmployeeCensus.ReportParameters("P_BIL_HDR_ID").Value = BIL_HDR_ID
        EmployeeCensus.ReportParameters("P_SHOW_RATE_BREAKUP").Value = SHOW_RATE_BREAKUP
        ''EmployeeCensus.ReportParameters("P_CENSUS_BREAKUP").Value = CENSUS_BREAKUP
        EmployeeCensus.ReportParameters("P_SHOW_REP_LOC_DUE_BREAKUP").Value = SHOW_REP_LOC_DUE_BREAKUP

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim Query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Query = " SELECT  DISTINCT bs_rep_loc_id FROM ( " &
                        " SELECT " &
                           " bh.bill_date								bs_bill_date " &
                           "  , bh.bil_hdr_id								bs_bil_hdr_id " &
                           "  , bh.inv_date								bs_inv_date	 " &
                           "  , g.grp_num 	 							bs_grp_num	 " &
                            " , g.name 								bs_grp_name	" &
                           "  , g.grp_num || ' - ' || g.name 						bs_grp_num_name		" &
                           "  , rl.description 							bs_rep_loc_code " &
                           "  , rl.rep_loc_code 							bs_rep_loc_code1 " &
                           "  , rl.rep_loc_id								bs_rep_loc_id	" &
                           "  , DECODE( '" & CENSUS_BREAKUP & "' , NULL, ( SELECT " &
                                                                  "   rl.bil_census_break " &
                                                                " FROM " &
                                                                    " reporting_locations rl " &
                                                                    "  Join bill_hdrs bh ON ( rl.rep_loc_id = bh.rep_loc_id ) " &
                                                                "  WHERE " &
                                                                    "  bh.bil_hdr_id = " & BIL_HDR_ID & " )	" &
                                                                    ", '" & CENSUS_BREAKUP & "' )		bs_bil_census_break " &
                         " FROM " &
                            " bill_hdrs				bh	" &
                            " Join bill_details 			bd 	On 	( bd.bil_hdr_id = bh.bil_hdr_id ) " &
                            "JOIN part_reporting_locations		prl	ON	( bd.prt_loc_id = prl.prt_loc_id ) " &
                            "Join reporting_locations		rl	ON	( prl.rep_loc_id = rl.rep_loc_id ) " &
                            "JOIN groups				g	ON	( g.grp_id = rl.grp_id )	" &
                            "Join( SELECT " &
                                        " bh.bil_hdr_id " &
                                   " FROM " &
                                        "  bill_hdrs			bh " &
                                        " JOIN reporting_locations	rl	USING  ( rep_loc_id ) " &
                                        " JOIN groups			g	USING	 ( grp_id ) " &
                                        " Join addresses			a	USING	 ( rep_loc_id ) " &
                                        " JOIN address_types		at	USING	 ( add_type_id ) " &
                                  " WHERE " &
                                       " bh.bil_hdr_id = DECODE(" & BIL_HDR_ID & ", NULL, bh.bil_hdr_id, " & BIL_HDR_ID & " )  " &
                                       "  AND at.add_type_code = 'BILLTO' " &
                                       " AND a.active_flag = 'Y' " &
                            " ) q ON (1=1) " &
                         " WHERE " &
                            " bh.bil_hdr_id = DECODE( " & BIL_HDR_ID & ", NULL, bh.bil_hdr_id, " & BIL_HDR_ID & " ) " &
                        " ORDER BY" &
                            " g.name " &
                            " , rl.description " &
                   " ) "

            cmd = New OracleCommand(Query, con)
            da.SelectCommand = cmd
            ds.Clear()
            da.Fill(ds)
            For i = 0 To ds.Tables(0).Rows.Count - 1
                ''For i As Integer = 0 To rep_loc_id.Split(",").Length - 1
                Dim replocid As String = ds.Tables(0).Rows(i)("bs_rep_loc_id")
                l_reportSource.Uri = HttpContext.Current.Server.MapPath("~/Reports/EmployeeCensusLandscape1.trdx")
                EmployeeCensusSubReport = DeserializeReport(l_reportSource)
                EmpCensus.Reports.Add(EmployeeCensusSubReport)
                EmployeeCensusSubReport.ReportParameters("P_BIL_HDR_ID").Value = BIL_HDR_ID
                EmployeeCensusSubReport.ReportParameters("P_CENSUS_BREAKUP").Value = CENSUS_BREAKUP
                EmployeeCensusSubReport.ReportParameters("P_REP_LOC_ID").Value = replocid
            Next
        Catch ex As Exception
            ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Dim InstRpt As New Telerik.Reporting.InstanceReportSource
        InstRpt.ReportDocument = EmpCensus

        Dim nRandom As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        fileName = String.Format("EmployeeCensusLandscape_{0}.pdf", nRandom.ToString())
        Dim reportProcessor As New Telerik.Reporting.Processing.ReportProcessor()
        Dim result As Telerik.Reporting.Processing.RenderingResult = reportProcessor.RenderReport("PDF", InstRpt, Nothing)

        Using fs As New FileStream(String.Format("{0}{1}", HttpContext.Current.Session("blob_dir"), fileName), FileMode.Create)
            fs.Write(result.DocumentBytes, 0, result.DocumentBytes.Length)
        End Using

        Return "SUCCESS" & "|" & fileName
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunEmployeeCensusRpt(ByVal BIL_HDR_ID As String, ByVal SHOW_RATE_BREAKUP As String, ByVal CENSUS_BREAKUP As String, ByVal SHOW_REP_LOC_DUE_BREAKUP As String) As String
        Dim fileName As String = ""
        Dim EmpCensus As New Telerik.Reporting.ReportBook()
        Dim EmployeeCensus As New Telerik.Reporting.Report()
        Dim EmployeeCensusSubReport As New Telerik.Reporting.Report()
        Dim l_reportSource As New Telerik.Reporting.UriReportSource()

        l_reportSource.Uri = HttpContext.Current.Server.MapPath("~/Reports/BillingStatementSummary.trdx")
        EmployeeCensus = DeserializeReport(l_reportSource)
        EmpCensus.Reports.Add(EmployeeCensus)
        EmployeeCensus.ReportParameters("P_BIL_HDR_ID").Value = BIL_HDR_ID
        EmployeeCensus.ReportParameters("P_SHOW_RATE_BREAKUP").Value = SHOW_RATE_BREAKUP
        ''EmployeeCensus.ReportParameters("P_CENSUS_BREAKUP").Value = CENSUS_BREAKUP
        EmployeeCensus.ReportParameters("P_SHOW_REP_LOC_DUE_BREAKUP").Value = SHOW_REP_LOC_DUE_BREAKUP

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim Query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try
            con.Open()
            Query = " SELECT DISTINCT prl.rep_loc_id bs_rep_loc_id FROM bill_details bd JOIN part_reporting_locations prl ON ( bd.prt_loc_id = prl.prt_loc_id ) WHERE ( bd.bil_amt <> 0 OR bd.bil_benefit_amt <> 0 ) AND bd.bil_hdr_id =  " & BIL_HDR_ID

            cmd = New OracleCommand(Query, con)
            da.SelectCommand = cmd
            ds.Clear()
            da.Fill(ds)
            For i = 0 To ds.Tables(0).Rows.Count - 1
                ''For i As Integer = 0 To rep_loc_id.Split(",").Length - 1
                Dim replocid As String = ds.Tables(0).Rows(i)("bs_rep_loc_id")
                l_reportSource.Uri = HttpContext.Current.Server.MapPath("~/Reports/BillingStatementDetails.trdx")
                EmployeeCensusSubReport = DeserializeReport(l_reportSource)
                EmpCensus.Reports.Add(EmployeeCensusSubReport)
                EmployeeCensusSubReport.ReportParameters("P_BIL_HDR_ID").Value = BIL_HDR_ID
                EmployeeCensusSubReport.ReportParameters("P_CENSUS_BREAKUP").Value = CENSUS_BREAKUP
                EmployeeCensusSubReport.ReportParameters("P_REP_LOC_ID").Value = replocid
            Next
        Catch ex As Exception
            ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Dim InstRpt As New Telerik.Reporting.InstanceReportSource
        InstRpt.ReportDocument = EmpCensus

        Dim nRandom As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        fileName = String.Format("EmployeeCensus_{0}.pdf", nRandom.ToString())
        Dim reportProcessor As New Telerik.Reporting.Processing.ReportProcessor()
        Dim result As Telerik.Reporting.Processing.RenderingResult = reportProcessor.RenderReport("PDF", InstRpt, Nothing)

        Using fs As New FileStream(String.Format("{0}{1}", HttpContext.Current.Session("blob_dir"), fileName), FileMode.Create)
            fs.Write(result.DocumentBytes, 0, result.DocumentBytes.Length)
        End Using

        Return "SUCCESS" & "|" & fileName
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunMergeBillRpts(ByVal reportname As String, ByVal paramlist As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramlist, destformat)
        Return OutFileName
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfparam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
