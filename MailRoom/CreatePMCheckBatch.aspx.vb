'=====================================================================================
'' Purpose : To create checks for DUE_TO PM Invoices.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik               05-Jun-2015           Initial
''  
''  Karthik               24-Aug-2015           Changed MyConnStr in oracle connection.
''
''  Karthik               16-Sep-2015           Added properties to RadComboBox, script for tab key.
''
''  Karthik               12-Jan-2016           Exposed Invoice number, Changed the default bank account from 'VIVMAIN' to 'VIVOPER'. 

''  Karthik               26-Feb-2016           Changed a script for radgrid to utilise full height of the browser window.  

''  Freeda                16-sep-2016           To add StyleSheet
''
''  Vignesh Babu.S.S      21-Nov-2016           To Set DataSource for rgCheckBatch in "rgCheckBatch_ItemCommand"
''                                              To Restrict All Option while updating record in Batch Edit in Print Check Tab
''
''  Monica V K            20-Sep-2019           Added chk_bat_id column and Export to Excel option in rgChecks
''
''  Monica V K            11-Oct-2019           Changed sdsPMInvoice and rbCreateBatch_Click event queries (open_amount column)
''
''  Vinith C              06-Feb-2020           ClientSide Conversion
''  B. Renuka
''
''  Vijaya Vaishnavi J M  31-Mar-2020           Change the datatype of oracleparameter from 'varchar' into 'char'
''                                              To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                              Function Name - ManagePrintChecks, GetrbPrintChecks, GeneraterbCreateBatch

''  Sahimeenal K          14-Apr-2020           To fix the issue while create the batch for all the check
''
''  Karthick R M          03-Nov-2020           RDF to Trdx conversion and Report calling path via ReportsWS webservice for CheckInvoice.
''======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic
Imports ReportsWS
Partial Class MailRoom_CreatePMCheckBatch
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim GetLogoPath As New ReportsWS.wsTelerikReport
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        hfLogoPath.Value = GetLogoPath.GetServerPath()
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        '' To restrict Reprint Checks button for users who dont have access
        Dim query As String
        Dim user_can_reprint As Boolean
        query = "SELECT chk_pkg.user_can_reprint('" & Session("username").ToString.ToUpper & "') FROM DUAL"
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            user_can_reprint = cmd.ExecuteScalar
            If user_can_reprint = False Then
                rbRePrintChecks.Visible = False
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPMInvoice(ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PMInvoice)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPMInv As New OracleDataAdapter
        Dim dsPMInv As New DataSet()
        Dim PMInvoiceList As New System.Collections.Generic.List(Of PMInvoice)
        Dim l_PMInvoice As New PMInvoice
        Dim ErrMsg As New OracleParameter
        Dim query, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_sortExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If sortExpression = "" Then
            sortExpression = "inv.open_amount   Asc,grp.name"
        End If
        If HttpContext.Current.Session("username") Is Nothing Then
            l_PMInvoice = New PMInvoice
            l_PMInvoice.ErrMsg = "Session Expired"
            PMInvoiceList.Add(l_PMInvoice)
            Return PMInvoiceList
        End If
        For Each expression As GridFilterExpression In filterExpression
            If expression.ColumnUniqueName = "INVOICE_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.ColumnUniqueName = "PAYEE_NAME" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(PAYEE_NAME)"
                End If
            End If
            If expression.ColumnUniqueName = "PAYEE_ADDRESS" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(PAYEE_ADDRESS)"
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        Try
            con.Open()
            query = " SELECT " &
                       " q.* " &
                    " FROM ( " &
                             " SELECT " &
                            " inv.pm_inv_id " &
                            " ,inv.invoice_date        invoice_date " &
                            " ,inv.open_amount + NVL(( " &
                                       " SELECT " &
                                                " SUM(pid.amount) " &
                                        " FROM " &
                                                " pm_invoice_details         pid " &
                                                " JOIN pm_hc_misc_charges	phmc	ON ( pid.pm_hc_misc_charge_id = phmc.pm_hc_misc_charge_id ) " &
                                                " JOIN pm_misc_charges		pmc	    ON ( pmc.pm_misc_charge_id = phmc.pm_misc_charge_id ) " &
                                                " JOIN pm_misc_charge_types	pmct	ON ( pmc.pm_misc_chrg_typ_id = pmct.pm_misc_chrg_typ_id ) " &
                                        " WHERE " &
                                                " pid.pm_inv_id = inv.pm_inv_id " &
                                                " And pmct.exclude_flag = 'Y' " &
                                                " ), 0)	open_amount " &
                            " ,grp.name" &
                            " ,hc.hc_name" &
                            " ,grp.grp_num" &
                            " ,pc.payee_name" &
                            " ,pc.payee_address" &
                    " FROM " &
                           " pm_invoices   inv " &
                           " JOIN pm_contracts pc ON(pc.hc_id = inv.hc_id " &
                                                 " AND " &
                                                      " (" &
                                                            " inv.period_from BETWEEN pc.effective_date AND pc.termination_date " &
                                                            " OR " &
                                                            " inv.period_to BETWEEN pc.effective_date AND pc.termination_date " &
                                                      " ) " &
                                                " ) " &
                          " JOIN health_centers  hc  ON ( inv.hc_id=hc.hc_id ) " &
                          " JOIN groups          grp ON ( hc.grp_id=grp.grp_id )" &
                    " WHERE " &
                            " inv.invoicing_type = 'DUE_TO' " &
                            " AND inv.status = 'APPROVED' " &
                            " AND inv.open_amount > 0 " &
                            " AND NOT EXISTS ( " &
                                                 " SELECT " &
                                                          " 1 " &
                                                 " FROM " &
                                                          " pm_invoice_check_register    picr " &
                                                 " WHERE " &
                                                          " picr.pm_inv_id = inv.pm_inv_id " &
                                             " ) " &
                            " ORDER BY " & sortExpression &
                   " ) q WHERE 1=1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daPMInv.SelectCommand = cmd
            daPMInv.Fill(dsPMInv)

            For Each drPMInv As DataRow In dsPMInv.Tables(0).Rows
                l_PMInvoice = New PMInvoice
                l_PMInvoice.pm_inv_id = drPMInv("pm_inv_id").ToString
                l_PMInvoice.invoice_date = Format(drPMInv("invoice_date"), "MM-dd-yyyy")
                l_PMInvoice.open_amount = String.Format("{0:0.00}", drPMInv("open_amount"))
                l_PMInvoice.name = drPMInv("name").ToString
                l_PMInvoice.hc_name = drPMInv("hc_name").ToString
                l_PMInvoice.grp_num = drPMInv("grp_num").ToString
                If drPMInv("payee_name") Is DBNull.Value Then
                    l_PMInvoice.payee_name = ""
                Else
                    l_PMInvoice.payee_name = drPMInv("payee_name").ToString
                End If
                If drPMInv("payee_address") Is DBNull.Value Then
                    l_PMInvoice.payee_address = ""
                Else
                    l_PMInvoice.payee_address = drPMInv("payee_address").ToString
                End If
                l_PMInvoice.ErrMsg = "SUCCESS"
                PMInvoiceList.Add(l_PMInvoice)
            Next
        Catch ex As Exception
            l_PMInvoice = New PMInvoice
            l_PMInvoice.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PMInvoiceList.Add(l_PMInvoice)
        Finally
            dsPMInv.Clear()
            daPMInv.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PMInvoiceList
    End Function

    Public Class PMInvoice
        Private _pm_inv_id As Int64
        Private _invoice_date As String
        Private _open_amount As String
        Private _name As String
        Private _hc_name As String
        Private _grp_num As String
        Private _payee_name As String
        Private _payee_address As String
        Private _ErrMsg As String
        Public Property pm_inv_id() As String
            Get
                Return Me._pm_inv_id
            End Get
            Set(ByVal value As String)
                If Me._pm_inv_id <> value Then
                    Me._pm_inv_id = value
                End If
            End Set
        End Property
        Public Property invoice_date() As String
            Get
                Return Me._invoice_date
            End Get
            Set(ByVal value As String)
                If Me._invoice_date <> value Then
                    Me._invoice_date = value
                End If
            End Set
        End Property

        Public Property open_amount() As String
            Get
                Return Me._open_amount
            End Get
            Set(ByVal value As String)
                If Me._open_amount <> value Then
                    Me._open_amount = value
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

        Public Property hc_name() As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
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

        Public Property payee_name() As String
            Get
                Return Me._payee_name
            End Get
            Set(ByVal value As String)
                If Me._payee_name <> value Then
                    Me._payee_name = value
                End If
            End Set
        End Property

        Public Property payee_address() As String
            Get
                Return Me._payee_address
            End Get
            Set(ByVal value As String)
                If Me._payee_address <> value Then
                    Me._payee_address = value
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
    Public Shared Function GetCheckBatches(ByVal sortExpression As String, ByVal filterExpression As String, ByVal ShowAll As String) As System.Collections.Generic.IList(Of CheckBatches)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim daChkBatch As New OracleDataAdapter
        Dim dsChkBatch As New DataSet()
        Dim chkBatList As New System.Collections.Generic.List(Of CheckBatches)
        Dim l_chk_batches As New CheckBatches
        Dim l_ConnStr As New ConnString
        Dim whereCond As String
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If sortExpression = "" Then
            sortExpression = "batch_date desc,batch_name"
        End If
        If ShowAll = "False" Then
            whereCond = "AND cbs.chk_bat_status<>'PROCESSED'"
        Else
            whereCond = ""
        End If
        Try
            con.Open()
            query = "SELECT " &
                            " cb.chk_bat_id " &
                            " ,cb.batch_name " &
                            " ,cb.batch_date           batch_date " &
                            " ,cbs.chk_bat_status " &
                        " from " &
                            " check_batches cb " &
                            " JOIN check_batch_status cbs ON(cbs.chk_bat_status_id=cb.chk_bat_status_id) " &
                        " WHERE " &
                            " EXISTS ( " &
                                    " SELECT " &
                                        " 1 " &
                                    " FROM " &
                                        " check_register                    cr " &
                                        " JOIN pm_invoice_check_register   picr ON ( picr.chk_reg_id = cr.chk_reg_id ) " &
                                    " WHERE " &
                                        " cr.chk_bat_id = cb.chk_bat_id " &
                                " ) " & filterExpression.ToUpper & whereCond &
                        " ORDER BY " & sortExpression

            cmd = New OracleCommand(query, con)
            daChkBatch.SelectCommand = cmd
            daChkBatch.Fill(dsChkBatch)

            For Each drChkBatch As DataRow In dsChkBatch.Tables(0).Rows
                l_chk_batches = New CheckBatches
                l_chk_batches.ChkBatID = drChkBatch("chk_bat_id").ToString
                l_chk_batches.BatName = drChkBatch("batch_name").ToString
                l_chk_batches.BatchDate = Format(Convert.ToDateTime(drChkBatch("batch_date").ToString), "MM-dd-yyyy")
                l_chk_batches.Status = drChkBatch("chk_bat_status").ToString
                l_chk_batches.ErrMsg = "SUCCESS"
                chkBatList.Add(l_chk_batches)
            Next
        Catch ex As Exception
            l_chk_batches = New CheckBatches
            l_chk_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
            chkBatList.Add(l_chk_batches)
        Finally
            dsChkBatch.Dispose()
            daChkBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return chkBatList
    End Function
    Public Class CheckBatches
        Private _ChkBatID As String
        Private _BatName As String
        Private _Status As String
        Private _BatchDate As String
        Private _ProcThruDate As String
        Private _ErrMsg As String

        Public Property ChkBatID As String
            Get
                Return Me._ChkBatID
            End Get
            Set(ByVal value As String)
                If Me._ChkBatID <> value Then
                    Me._ChkBatID = value
                End If
            End Set
        End Property

        Public Property BatName As String
            Get
                Return _BatName
            End Get
            Set(ByVal value As String)
                If Me._BatName <> value Then
                    Me._BatName = value
                End If
            End Set
        End Property

        Public Property Status As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property

        Public Property BatchDate As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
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
    Public Shared Function GetBatchStatus(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT                " &
                    " chk_status_id     " &
                    " ,chk_status       " &
                  " FROM                    " &
                    "    check_status        " &
                  " WHERE                   " &
                        " chk_status IN ('NEW','PRINTED','VOID','RE-ISSUE')"

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daChecks As New OracleDataAdapter(cmd)
        Dim dtChecks As New DataTable()

        Try
            con.Open()
            daChecks.Fill(dtChecks)
            For Each dtRow As DataRow In dtChecks.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("chk_status").ToString()
                itemData.Value = dtRow("chk_status_id").ToString()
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
            dtChecks.Dispose()
            daChecks.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBatchList(ByVal hfBatchID As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim result As String = "SUCCESS"
        Dim drBatch As OracleDataReader
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Try
            con.Open()
            query = " SELECT                                                     " &
                        " cb.chk_bat_id                                         " &
                        " ,cb.batch_name                                        " &
                        " ,cb.batch_date                                        " &
                        " ,chk_bat_status                                       " &
                        " ,cb.process_through_date                              " &
                        " ,(select TO_CHAR(SUM(cr.amount_chk),'99,999,999.99') from check_register cr where cr.chk_bat_id=cb.chk_bat_id)    total   " &
                        " ,(select count(*) from check_register cr where cr.chk_bat_id=cb.chk_bat_id)   check_count     " &
                    " FROM                                                      " &
                        " check_batches cb                                      " &
                    " JOIN check_batch_status cbs ON(cb.chk_bat_status_id=cbs.chk_bat_status_id)            " &
                    " WHERE                                                     " &
                        " cb.chk_bat_id= " & hfBatchID

            cmd = New OracleCommand(query, con)
            drBatch = cmd.ExecuteReader

            If drBatch.HasRows Then
                drBatch.Read()
                result = result + "|" + drBatch("chk_bat_id").ToString + "|" + drBatch("batch_name").ToString + "|" + drBatch("batch_date").ToString + "|" + drBatch("chk_bat_status").ToString + "|" + drBatch("check_count").ToString + "|" + drBatch("total").ToString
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
    Public Shared Function GetChecks(ByVal hfBatchID As String, ByVal hfChkStatus As String, ByVal hfChkStatusID As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of PrintBatches)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim daPrintBatch As New OracleDataAdapter
        Dim dsPrintBatch As New DataSet()
        Dim PrintBatList As New System.Collections.Generic.List(Of PrintBatches)
        Dim l_sortExpression, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_print_batches As New PrintBatches
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            l_print_batches = New PrintBatches
            l_print_batches.ErrMsg = "Session Expired"
            PrintBatList.Add(l_print_batches)
            Return PrintBatList
        End If
        If sortExpression <> "" Then
            l_sortExpression = sortExpression
        Else
            l_sortExpression = "amount_chk asc, name "
        End If
        For Each expression As GridFilterExpression In filterExpression
            If expression.ColumnUniqueName = "chk_date" Or expression.ColumnUniqueName = "chk_void_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.ColumnUniqueName = "PAYEE_NAME" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(PAYEE_NAME)"
                End If
            End If
            If expression.ColumnUniqueName = "payee_address" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(payee_address)"
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If expression.ColumnUniqueName = "pm_inv_id" Then
                    l_filterExpression = "AND INV.PM_INV_ID = " + expression.FieldValue
                Else
                    l_filterExpression = l_filterExpression.ToUpper + " AND " + filterExpressionVal.ToUpper
                End If
            End If
        Next

        Try
            con.Open()
            query = "SELECT                                 " &
                                " cr.chk_reg_id                                     " &
                                " ,cr.chk_number                                    " &
                                " ,cr.chk_date     chk_date                         " &
                                " ,cr.amount_chk                                    " &
                                " ,cr.chk_void_date                                 " &
                                " ,cs.chk_status                                    " &
                                " ,cr.amount_void                                   " &
                                " ,chk_pkg.get_reprint_count(cr.chk_reg_id) reprint_count       " &
                                " ,cr.memo                                          " &
                                " ,hc.hc_name                                       " &
                                " ,grp.name                                         " &
                                " ,ba.bnk_acc_code                                  " &
                                " ,ba.description                                   " &
                                " ,pc.payee_name                                    " &
                                " ,pc.payee_address                                 " &
                                " ,inv.pm_inv_id                                    " &
                                " ,cr.chk_bat_id                                    " &
               " FROM                                                               " &
                                " check_register cr                                 " &
                                " JOIN bank_accounts ba ON (ba.bnk_acc_id=cr.bnk_acc_id)                    " &
                                " JOIN pm_invoice_check_register pmicr ON(pmicr.chk_reg_id=cr.chk_reg_id)   " &
                                " JOIN pm_invoices inv ON(inv.pm_inv_id=pmicr.pm_inv_id)                    " &
                                " JOIN health_centers hc ON(inv.hc_id=hc.hc_id)                             " &
                                " JOIN pm_contracts pc ON(pc.hc_id=hc.hc_id                                 " &
                                                         " AND                                                                       " &
                                                            " (                                                                     " &
                                                                " inv.period_from BETWEEN pc.effective_date AND pc.termination_date     " &
                                                                " OR                                                                     " &
                                                                " inv.period_to BETWEEN pc.effective_date AND pc.termination_date        " &
                                                          " )                                                                            " &
                                                        " )                                                                              " &
                               " JOIN groups grp ON(hc.grp_id=grp.grp_id)                                                                " &
                               " JOIN check_status cs ON(cs.chk_status_id=cr.chk_status_id)                                              " &
               " WHERE                                                                                  " &
                               " cr.chk_bat_id= " & hfBatchID &
                               " And (                                                                  " &
                                       " ( '" & hfChkStatus & "' <> 'All' AND cr.chk_status_id =" & hfChkStatusID & ")                            " &
                                      " OR                                                              " &
                                       " ( '" & hfChkStatus & "'  = 'All' AND 1=1)                                " &
                                   " ) " & l_filterExpression.ToUpper &
               " ORDER BY  " & l_sortExpression

            cmd = New OracleCommand(query, con)
            daPrintBatch.SelectCommand = cmd
            daPrintBatch.Fill(dsPrintBatch)
            For Each drPrintBatch As DataRow In dsPrintBatch.Tables(0).Rows
                l_print_batches = New PrintBatches
                l_print_batches.chk_reg_id = drPrintBatch("chk_reg_id").ToString
                l_print_batches.chk_number = drPrintBatch("chk_number").ToString
                l_print_batches.chk_date = Format(Convert.ToDateTime(drPrintBatch("chk_date").ToString), "MM-dd-yyyy")
                l_print_batches.amount_chk = String.Format("{0:0.00}", drPrintBatch("amount_chk"))
                If drPrintBatch("chk_void_date").ToString <> "" Then
                    l_print_batches.chk_void_date = Format(Convert.ToDateTime(drPrintBatch("chk_void_date").ToString), "MM-dd-yyyy")
                Else
                    l_print_batches.chk_void_date = " "
                End If
                l_print_batches.chk_status = drPrintBatch("chk_status").ToString
                If drPrintBatch("amount_void").ToString <> "" Then
                    l_print_batches.amount_void = String.Format("{0:0.00}", drPrintBatch("amount_void"))
                Else
                    l_print_batches.amount_void = " "
                End If
                l_print_batches.reprint_count = drPrintBatch("reprint_count").ToString
                If drPrintBatch("MEMO").ToString <> "" Then
                    l_print_batches.MEMO = drPrintBatch("MEMO").ToString
                Else
                    l_print_batches.MEMO = " "
                End If
                l_print_batches.hc_name = drPrintBatch("hc_name").ToString
                l_print_batches.Name = drPrintBatch("name").ToString
                l_print_batches.bnk_acc_code = drPrintBatch("bnk_acc_code").ToString
                l_print_batches.Description = drPrintBatch("description").ToString
                l_print_batches.payee_name = drPrintBatch("payee_name").ToString
                l_print_batches.payee_address = drPrintBatch("payee_address").ToString
                l_print_batches.pm_inv_id = drPrintBatch("pm_inv_id").ToString
                l_print_batches.chk_bat_id = drPrintBatch("chk_bat_id").ToString
                l_print_batches.ErrMsg = "SUCCESS"
                PrintBatList.Add(l_print_batches)
            Next
        Catch ex As Exception
            l_print_batches = New PrintBatches
            l_print_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PrintBatList.Add(l_print_batches)
        Finally
            dsPrintBatch.Dispose()
            daPrintBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PrintBatList
    End Function
    Public Class PrintBatches
        Private _chk_reg_id As String
        Private _chk_number As String
        Private _chk_date As String
        Private _amount_chk As String
        Private _chk_void_date As String
        Private _chk_status As String
        Private _amount_void As String
        Private _reprint_count As String
        Private _MEMO As String
        Private _hc_name As String
        Private _Name As String
        Private _bnk_acc_code As String
        Private _Description As String
        Private _payee_name As String
        Private _payee_address As String
        Private _pm_inv_id As String
        Private _chk_bat_id As String
        Private _ErrMsg As String
        Public Property chk_reg_id As String
            Get
                Return Me._chk_reg_id
            End Get
            Set(ByVal value As String)
                If Me._chk_reg_id <> value Then
                    Me._chk_reg_id = value
                End If
            End Set
        End Property
        Public Property chk_number As String
            Get
                Return Me._chk_number
            End Get
            Set(ByVal value As String)
                If Me._chk_number <> value Then
                    Me._chk_number = value
                End If
            End Set
        End Property
        Public Property chk_date As String
            Get
                Return Me._chk_date
            End Get
            Set(ByVal value As String)
                If Me._chk_date <> value Then
                    Me._chk_date = value
                End If
            End Set
        End Property
        Public Property amount_chk As String
            Get
                Return Me._amount_chk
            End Get
            Set(ByVal value As String)
                If Me._amount_chk <> value Then
                    Me._amount_chk = value
                End If
            End Set
        End Property
        Public Property chk_void_date As String
            Get
                Return Me._chk_void_date
            End Get
            Set(ByVal value As String)
                If Me._chk_void_date <> value Then
                    Me._chk_void_date = value
                End If
            End Set
        End Property
        Public Property chk_status As String
            Get
                Return Me._chk_status
            End Get
            Set(ByVal value As String)
                If Me._chk_status <> value Then
                    Me._chk_status = value
                End If
            End Set
        End Property
        Public Property amount_void As String
            Get
                Return Me._amount_void
            End Get
            Set(ByVal value As String)
                If Me._amount_void <> value Then
                    Me._amount_void = value
                End If
            End Set
        End Property
        Public Property reprint_count As String
            Get
                Return Me._reprint_count
            End Get
            Set(ByVal value As String)
                If Me._reprint_count <> value Then
                    Me._reprint_count = value
                End If
            End Set
        End Property
        Public Property MEMO As String
            Get
                Return Me._MEMO
            End Get
            Set(ByVal value As String)
                If Me._MEMO <> value Then
                    Me._MEMO = value
                End If
            End Set
        End Property
        Public Property hc_name As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
                End If
            End Set
        End Property
        Public Property Name As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property bnk_acc_code As String
            Get
                Return Me._bnk_acc_code
            End Get
            Set(ByVal value As String)
                If Me._bnk_acc_code <> value Then
                    Me._bnk_acc_code = value
                End If
            End Set
        End Property
        Public Property Description As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property
        Public Property payee_name As String
            Get
                Return Me._payee_name
            End Get
            Set(ByVal value As String)
                If Me._payee_name <> value Then
                    Me._payee_name = value
                End If
            End Set
        End Property
        Public Property payee_address As String
            Get
                Return Me._payee_address
            End Get
            Set(ByVal value As String)
                If Me._payee_address <> value Then
                    Me._payee_address = value
                End If
            End Set
        End Property
        Public Property pm_inv_id As String
            Get
                Return Me._pm_inv_id
            End Get
            Set(ByVal value As String)
                If Me._pm_inv_id <> value Then
                    Me._pm_inv_id = value
                End If
            End Set
        End Property
        Public Property chk_bat_id As String
            Get
                Return Me._chk_bat_id
            End Get
            Set(ByVal value As String)
                If Me._chk_bat_id <> value Then
                    Me._chk_bat_id = value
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
    Public Shared Function ManagePrintChecks(ByVal MemoXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim result As String = "SUCCESS"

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
            Dim tempbuf As Byte() = encoding.GetBytes(MemoXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " &
                             " FOR rec IN ( " &
                                              " SELECT " &
                                                       " TRIM(EXTRACTVALUE(VALUE(X), 'chk_rec/chk_reg_id'))		            chk_reg_id " &
                                                       ", TRIM(EXTRACTVALUE(VALUE(X), 'chk_rec/memo'))	                    memo " &
                                                " FROM " &
                                                        " TABLE(XMLSEQUENCE(XMLTYPE(:P_CHK_REG_XML).EXTRACT('chk_reg/chk_rec'))) X " &
                                            " ) " &
                                                 " LOOP " &
                                                        " UPDATE " &
                                                                        " check_register " &
                                                        " SET " &
                                                                        " memo = rec.memo " &
                                                        " WHERE " &
                                                                        " chk_reg_id = rec.chk_reg_id ; " &
                                                 " END LOOP ; " &
                                                         " :P_MESSAGE := 'SUCCESS' ; " &
                                                 " Exception " &
                                                         " WHEN OTHERS THEN " &
                                                              " :P_MESSAGE := 'ERROR' || SQLERRM ; " &
                                                              " ROLLBACK ;" &
                                                " END ;"
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CHK_REG_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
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
    Public Shared Function GetrbPrintChecks(ByVal printCheckId As String, ByVal CheckXML As String, ByVal hfBatchID As String) As String
        Dim query As String = ""
        Dim l_OracleConnStr As New ConnString
        Dim ErrMsg As OracleParameter
        Dim PrntBatId As OracleParameter
        Dim con As New OracleConnection
        Dim result As String = "SUCCESS|"
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Try
            con.Open()
            cmd = New OracleCommand("pm_inv_pkg.pm_inv_print_check", con)
            cmd.CommandType = CommandType.StoredProcedure

            If printCheckId = "rbRePrintChecks" Then
                cmd.Parameters.Add("P_CHK_REG_XML", OracleType.VarChar).Value = CheckXML
                cmd.Parameters.Add("P_ACTION", OracleType.VarChar).Value = "REPRINT"
                cmd.Parameters.Add("P_CHK_BAT_ID", OracleType.Number).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CHK_BAT_ID", OracleType.Number).Value = hfBatchID
                cmd.Parameters.Add("P_ACTION", OracleType.VarChar).Value = "CHECK"
            End If
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            PrntBatId = New OracleParameter("P_PRT_BAT_ID", OracleType.Number)
            PrntBatId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(PrntBatId)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                If ErrMsg.Value = "NO_BANK_ACC_FOUND" Then
                    result = "ERROR" + "|" + "No Bank Address found."
                ElseIf ErrMsg.Value = "NO_HC_ADDRESS_FOUND" Then
                    result = "ERROR" + "|" + "No Health Center Address found."
                ElseIf ErrMsg.Value = "HOLD_EXISTS_FOR_GROUP" Then
                    result = "ERROR" + "|" + "Hold Note exists for the group."
                Else
                    result = "ERROR" + "|" + ErrMsg.Value.ToString.Replace("""", "'")
                End If
            Else
                result = result + PrntBatId.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub btnDummyPrintchecks_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnDummyPrintchecks.Click
        Dim param As String
        param = "+p_chk_bat_id=" & hfBatchID.Value
        If hfChkRegID.Value <> "" Then
            If hfChkRegID.Value.Contains("prt_bat_id") Then
                param = param + "+p_sel_chk=" & hfChkRegID.Value.Split("|")(0)
            Else
                param = param + "+p_chk_reg_id=" & hfChkRegID.Value.Split("|")(0)
            End If
        End If
        wsBackStage.RunReport("check_invoice", "PDF", param)
    End Sub
    '' Added by Karthick R M on 03-Nov-2020 for Report calling using New Technology
    Protected Sub btnTrdxPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnTrdxPrint.Click
        Dim trdxparam As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        trdxparam = "+P_CHK_BAT_ID=" & hfBatchID.Value + "+P_LOGO_PATH=" & hfLogoPath.Value
        If hfChkRegID.Value <> "" Then
            If hfChkRegID.Value.Contains("prt_bat_id") Then
                trdxparam = trdxparam + "+P_SEL_CHK=" & hfChkRegID.Value.Split("|")(0)
            Else
                trdxparam = trdxparam + "+P_CHK_REG_ID=" & hfChkRegID.Value.Split("|")(0)
            End If
        End If
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CheckInvoice", trdxparam, "PDF")
        If OutFileName.Split("|")(0) = "SUCCESS" Then
            wsBackStage.ShowBlobDirFile(OutFileName.Split("|")(1))
        Else
            RadAjaxManager.GetCurrent(Me).Alert(OutFileName.Split("|")(1))
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GeneraterbCreateBatch(ByVal pm_inv_id As String, ByVal description As String) As String
        Dim query As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim BatId As OracleParameter
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim result As String = "SUCCESS|"

        Try
            query = " DECLARE " &
                        " l_chk_bat_status_id   NUMBER ; " &
                        " l_chk_bat_id          NUMBER ; " &
                        " l_chk_status_id       NUMBER ; " &
                        " l_chk_reg_id          NUMBER ; " &
                        " l_chk_bat_typ_id      NUMBER ; " &
                        " l_bnk_acc_id          NUMBER ; " &
                    " BEGIN " &
                        " /* Default Chk_bat_status_id to NEW */ " &
                        " SELECT chk_bat_status_id INTO l_chk_bat_status_id FROM check_batch_status WHERE chk_bat_status = 'NEW'; " &
                        " /*  Default Chk_Bat_Typ_ID to ALL */ " &
                        " SELECT chk_bat_typ_id INTO l_chk_bat_typ_id FROM check_batch_types WHERE chk_bat_typ_code = 'UNIV_PAY'; " &
                        " /* Default Chk_bat_status_id to NEW */ " &
                        " SELECT chk_status_id INTO l_chk_status_id FROM check_status WHERE description = 'NEW'; " &
                        " /* Default Bank Account for PM Invoice */ " &
                        " BEGIN " &
                            " SELECT bnk_acc_id INTO l_bnk_acc_id FROM bank_accounts WHERE bnk_acc_code = 'VIVOPER'; " &
                        " EXCEPTION " &
                            " WHEN NO_DATA_FOUND THEN " &
                                " :P_MESSAGE := 'BNK_ACC_NOT_FOUND' ; " &
                                " :P_BAT_ID := NULL ; " &
                                " RETURN ; " &
                        " END ; " &
                        " /* Create Check Batch */ " &
                        " INSERT INTO " &
                            " check_batches ( " &
                                    " chk_bat_status_id " &
                                    ", batch_name " &
                                    ", batch_date " &
                                    ", process_through_date " &
                                    ", recipient_type " &
                                    ", chk_bat_typ_id " &
                                    ")" &
                                " VALUES ( " &
                                    " l_chk_bat_status_id " &
                                    ", :P_BAT_NAME " &
                                    ", TRUNC(SYSDATE) " &
                                    ", TRUNC(SYSDATE) " &
                                    ", 'UNIVERSITY' " &
                                    ", l_chk_bat_typ_id " &
                                " ) " &
                        " RETURNING " &
                                " chk_bat_id " &
                        " INTO " &
                                " l_chk_bat_id ; " &
                        " /* Fetching PM invoices for which we need to create checks */ " &
                        " FOR pm_inv_rec IN ( " &
                            " SELECT " &
                                    " pi.pm_inv_id " &
                                    ", pi.open_amount + NVL(( " &
                                                    " SELECT " &
                                                           " SUM(pid.amount) " &
                                                    " FROM " &
                                                            " pm_invoice_details		pid " &
                                                            " JOIN pm_hc_misc_charges	phmc	ON ( pid.pm_hc_misc_charge_id = phmc.pm_hc_misc_charge_id ) " &
                                                            " JOIN pm_misc_charges		pmc	    ON ( pmc.pm_misc_charge_id = phmc.pm_misc_charge_id ) " &
                                                            " JOIN pm_misc_charge_types	pmct	ON ( pmc.pm_misc_chrg_typ_id = pmct.pm_misc_chrg_typ_id ) " &
                                                    " WHERE " &
                                                            " pid.pm_inv_id = pi.pm_inv_id " &
                                                            " AND pmct.exclude_flag = 'Y' " &
                                                    " ), 0)	open_amount " &
                                " FROM " &
                                    " pm_invoices pi " &
                                " WHERE " &
                                    " pi.pm_inv_id IN (" & pm_inv_id & ") " &
                                    " AND pi.status = 'APPROVED' " &
                            " ) " &
                        " LOOP " &
                            " /* Create Check Register */ " &
                            " INSERT INTO " &
                                " check_register ( " &
                                        " chk_reg_type " &
                                        ", amount_chk " &
                                        ", chk_date " &
                                        ", bnk_acc_id " &
                                        ", chk_bat_id " &
                                        ", chk_status_id " &
                                    " ) " &
                                " VALUES ( " &
                                        " 'PAYMENT' " &
                                        " , pm_inv_rec.open_amount " &
                                        " , TRUNC(SYSDATE) " &
                                        " , l_bnk_acc_id " &
                                        " , l_chk_bat_id " &
                                        " , l_chk_status_id " &
                                    " ) " &
                                " RETURNING " &
                                        " chk_reg_id " &
                                " INTO " &
                                        " l_chk_reg_id ; " &
                            " /* Create PM Invoice Check Register Record */ " &
                                " INSERT INTO " &
                                    " pm_invoice_check_register ( " &
                                        " pm_inv_id " &
                                        " , chk_reg_id " &
                                    " ) " &
                                    " VALUES ( " &
                                        " pm_inv_rec.pm_inv_id " &
                                        ", l_chk_reg_id " &
                                    " ); " &
                            " END LOOP ; " &
                            " :P_BAT_ID := l_chk_bat_id ; " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " :P_MESSAGE := SQLERRM ; " &
                                " ROLLBACK ; " &
                    " END ; "


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_BAT_NAME", OracleType.VarChar).Value = description
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            BatId = New OracleParameter("P_BAT_ID", OracleType.Number)
            BatId.Direction = ParameterDirection.Output
            cmd.Parameters.Add(BatId)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                If ErrMsg.Value = "BNK_ACC_NOT_FOUND" Then
                    result = "ERROR" + "|" + "Bank Account 'VIVOPER' not found."
                Else
                    result = "ERROR" + "|" + ErrMsg.Value.ToString.Replace("""", "'")
                End If
            Else
                result = result + BatId.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub rbHiddenExportExcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenExportExcel.Click
        ExportToExcel()
    End Sub
    Private Sub ExportToExcel()
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim dtExportToExcel As New DataTable
        Dim style As String = "<style>.text {mso-number-format:\-; } </style>"

        Try
            con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()

            Dim query As String = " SELECT " &
                                        " cr.amount_chk                                 amt_chk " &
                                        " , cr.chk_number                               chk_num" &
                                        " , TO_CHAR(cr.chk_date,'MM-dd-yyyy')           chk_date " &
                                        " , cs.chk_status                               chk_status " &
                                        " , inv.pm_inv_id                               pm_inv_id " &
                                        " , grp.name                                    name " &
                                        " , hc.hc_name                                  hc_name " &
                                        " , ba.bnk_acc_code                             bnk_acc_code " &
                                        " , ba.description                              description " &
                                        " , pc.payee_name                               payee_name" &
                                        " , pc.payee_address                            payee_address " &
                                        " , chk_pkg.get_reprint_count(cr.chk_reg_id)    reprints_count " &
                                        " , cr.amount_void                              amt_void " &
                                        " , cr.chk_void_date                            chk_void_date " &
                                        " , cr.memo                                     memo " &
                                        " , cr.chk_bat_id                               chk_bat_id " &
                                 " FROM " &
                                        " check_register                    cr " &
                                        " JOIN bank_accounts                ba      ON (ba.bnk_acc_id=cr.bnk_acc_id) " &
                                        " JOIN pm_invoice_check_register    pmicr   ON(pmicr.chk_reg_id=cr.chk_reg_id) " &
                                        " JOIN pm_invoices                  inv     ON(inv.pm_inv_id=pmicr.pm_inv_id) " &
                                        " JOIN health_centers               hc      ON(inv.hc_id=hc.hc_id) " &
                                        " JOIN pm_contracts                 pc      ON(pc.hc_id=hc.hc_id " &
                                                                                         " AND " &
                                                                                              " ( " &
                                                                                                  " inv.period_from BETWEEN pc.effective_date AND pc.termination_date " &
                                                                                                  " OR " &
                                                                                                  " inv.period_to BETWEEN pc.effective_date AND pc.termination_date " &
                                                                                              " ) " &
                                                                                      " ) " &
                                        " JOIN groups                       grp     ON(hc.grp_id=grp.grp_id) " &
                                        " JOIN check_status                 cs      ON(cs.chk_status_id=cr.chk_status_id) " &
                                 " WHERE " &
                                        " cr.chk_bat_id= " & hfBatchID.Value &
                                        " AND ( " &
                                                    " ( '" & hfChkStatus.Value & "' <> 'All' AND cr.chk_status_id=" & hfChkStatusID.Value & ") " &
                                                " OR " &
                                                    " ( '" & hfChkStatus.Value & "' = 'All' AND 1=1) " &
                                            " ) " &
                                 " ORDER BY " &
                                        " cr.amount_chk asc " &
                                        " , grp.name "

            cmd = New OracleCommand(query, con)
            dtExportToExcel.Load(cmd.ExecuteReader, LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            Dim dgExcelGrid As New DataGrid()
            dgExcelGrid.DataSource = dtExportToExcel
            dtExportToExcel.Columns("amt_chk").ColumnName = "Check Amount"
            dtExportToExcel.Columns("chk_num").ColumnName = "Check Number"
            dtExportToExcel.Columns("chk_date").ColumnName = "Check Date"
            dtExportToExcel.Columns("chk_status").ColumnName = "Status"
            dtExportToExcel.Columns("pm_inv_id").ColumnName = "Invoice #"
            dtExportToExcel.Columns("name").ColumnName = "Group Name"
            dtExportToExcel.Columns("hc_name").ColumnName = "Health Center Name"
            dtExportToExcel.Columns("bnk_acc_code").ColumnName = "Bank Code"
            dtExportToExcel.Columns("description").ColumnName = "Bank"
            dtExportToExcel.Columns("payee_name").ColumnName = "Payee Name"
            dtExportToExcel.Columns("payee_address").ColumnName = "Payee Address"
            dtExportToExcel.Columns("reprints_count").ColumnName = "Reprints"
            dtExportToExcel.Columns("amt_void").ColumnName = "Amount Voided"
            dtExportToExcel.Columns("chk_void_date").ColumnName = "Voided Date"
            dtExportToExcel.Columns("memo").ColumnName = "Memo"
            dtExportToExcel.Columns("chk_bat_id").ColumnName = "Check Batch #"
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()
            dgExcelGrid.RenderControl(hw)

            Response.AddHeader("content-disposition", "attachment; filename=PM_Check_Batch_" + hfBatchID.Value + ".xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString)
            Response.Write(tw.ToString())
            Response.End()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dtExportToExcel.Clear()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Private Sub rgChecks_InfrastructureExporting(sender As Object, e As GridInfrastructureExportingEventArgs) Handles rgChecks.InfrastructureExporting
        If e.ExportFormat = ExportType.ExcelXlsx Then
            For Each cell As Telerik.Web.UI.ExportInfrastructure.Cell In e.ExportStructure.Tables(0).Cells
                cell.Style.BorderBottomColor = Drawing.Color.LightGray
                cell.Style.BorderRightColor = Drawing.Color.LightGray
            Next
        End If
    End Sub
End Class

