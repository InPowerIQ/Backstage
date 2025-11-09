''========================================================================
' Purpose : To Process the Reconcile Bill.
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Palani. R            15-Dec-15        Initial 
'' Palani R             19-Sep-16        Revisit
'' Palani R             20-Oct-16        Fixed alignment issue.
'' Palani R             07-Nov-16        Added Batch Edit option.
'' Palani R             28-Dec-16        implemented F3 option while update and open the next row after entered recon comment using Tab Key.
'' Palani R             09-Jan-17        Added Loading panel for save button in Page method
'' Palani R             17-Jan-17        Check selectedItems count in rgBilRecDetails_OnBatchEditOpening event for lblTotRec count.
'' Palani R             10-Jan-17        Added paging for details grid.
'' Palani R             25-Jan-17        Clear the Hdrs values during Group combobox.
'' Palani R             16-Jan-17        Change page into client side.
'' Palani R             17-Feb-17        Fixed Carrier Ref no oracle type parameter as varchar.
'' Palani R             22-Feb-17        Increased page size to 100, Carrier bill date change automatically when change ECS Bill Date, Color code change.
'' Palani R             23-Feb-17        Row select option implemented in saved records and fixed color code appearing problem.
'' Ramsekar.K           07-Mar-17        Fixed while Adding a new line it jumps to the beginning even if we are on another page. (Rachael Mail on 06-Mar-17)
'' Ramsekar.K           22-Mar-17        Added scrollTop in rgBilRecDetails_OnGridCreated.
'' Ramsekar.K           27-Mar-17        Restrict pass null value to chg reason and change comment column while click save changes.
'' Ramsekar.K           28-Mar-17        Call ClearBatchEditingChanges() in BindBillDetails() and EmptyDetailGrid().
'' Vijaya Vaishnavi.J.M 07-Apr-17        Added alert message if Reconciliation Hdrs has changes
'' Ramsekar.K           24-May-17        Implemented Temp Clob variable in InsUpdDelDetails page method.
'' Ramsekar.K           16-Nov-17        Replace special character while update details.   
'' Madan                31-Mar-2020      Data type changed from varchar to char - Cloud Migration

Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Reconciliation_ReconcileBillNew
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg As New OracleParameter
    Dim BilRecDtlID As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsChgReason.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        rwBillReconHistory.VisibleOnPageLoad = False
        rwVoluntaryProduct.VisibleOnPageLoad = False
        rwTotalbyPlan.VisibleOnPageLoad = False
        rwDivisionBreakup.VisibleOnPageLoad = False

        If Not IsPostBack Then
            Dim rcbGroup As RadComboBox = TryCast(ucReconciliationGroup.FindControl("rcbGroup"), RadComboBox)
            rcbGroup.TabIndex = 1
            rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
            rcbGroup.OnClientDropDownClosed = "rcbGroup_OnClientDropDownClosed"
            rcbGroup.Enabled = False
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelHdrs(ByVal BilRecHdrID As String, ByVal CarBillDate As String, ByVal CarBilNum As String, ByVal CarPolNum As String, ByVal EcsBillDate As String, ByVal HdrStaus As String, ByVal HdrGrpId As String, ByVal HdrCarPtyId As String, ByVal HdrCarPayId As String, ByVal CarBillAmt As String, ByVal CarBilDueDate As String, ByVal CarRefNo As String, ByVal HdrAddId As String, ByVal AudFlag As String, ByVal Mode As String) As String
        Dim Result As String = "SUCCESS"
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter
        Dim BilRecHdrIdKey As OracleParameter
        Dim l_error_msg As String = ""

        Try
            con.Open()
            cmd = New OracleCommand("BACKST_RECON_PKG.MNG_BILL_RECON_HDRS", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            If CarBillDate = "" Then
                cmd.Parameters.Add("P_CARRIER_BILL_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CARRIER_BILL_DATE", OracleType.DateTime).Value = CDate(CarBillDate)
            End If
            cmd.Parameters.Add("P_CARRIER_BILL_NUM", OracleType.VarChar, 30).Value = IIf(CarBilNum = "", DBNull.Value, CarBilNum)
            cmd.Parameters.Add("P_CARRIER_POLICY_NUM", OracleType.VarChar, 60).Value = IIf(CarPolNum = "", DBNull.Value, CarPolNum)
            If EcsBillDate = "" Then
                cmd.Parameters.Add("P_ECS_BILL_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ECS_BILL_DATE", OracleType.DateTime).Value = CDate(EcsBillDate)
            End If
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = IIf(HdrStaus = "", DBNull.Value, HdrStaus)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(HdrGrpId = "", DBNull.Value, HdrGrpId)
            cmd.Parameters.Add("P_CARRIER_PTY_ID", OracleType.Number, 10).Value = IIf(HdrCarPtyId = "", DBNull.Value, HdrCarPtyId)
            cmd.Parameters.Add("P_CAR_PAY_ID", OracleType.Number, 10).Value = IIf(HdrCarPayId = "", DBNull.Value, HdrCarPayId)
            cmd.Parameters.Add("P_CARRIER_BILLED_AMT", OracleType.Number, 15).Value = IIf(CarBillAmt = "", DBNull.Value, CarBillAmt)

            If CarBilDueDate = "" Then
                cmd.Parameters.Add("P_CARRIER_BILL_DUE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_CARRIER_BILL_DUE_DATE", OracleType.DateTime).Value = CDate(CarBilDueDate)
            End If

            cmd.Parameters.Add("P_CARRIER_REF_NUMBER", OracleType.VarChar, 40).Value = IIf(CarRefNo = "", DBNull.Value, CarRefNo)
            cmd.Parameters.Add("P_ADD_ID", OracleType.Number, 10).Value = IIf(HdrAddId = "", DBNull.Value, HdrAddId)
            cmd.Parameters.Add("P_AUDIT_FLAG", OracleType.VarChar, 1).Value = IIf(AudFlag = "True", "Y", "N")
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            BilRecHdrIdKey = New OracleParameter("P_BIL_REC_HDR_ID", OracleType.Number, 10)
            BilRecHdrIdKey.Direction = Data.ParameterDirection.InputOutput
            BilRecHdrIdKey.Value = IIf(BilRecHdrID = "", DBNull.Value, BilRecHdrID)
            cmd.Parameters.Add(BilRecHdrIdKey)

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            Result = ErrorMsg.Value.ToString + "|" + BilRecHdrIdKey.Value.ToString


        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function InsUpdDelDetails(ByVal BilRecHdrId As String, ByVal BilRecDtlId As String, ByVal DelFlag As String, ByVal DetailXml As String) As String
        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim BillRecDtlId As OracleParameter
        Dim result As String = "SUCCESS|"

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
            Dim tempbuf As Byte() = encoding.GetBytes(DetailXml)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            cmd = New OracleCommand("backst_recon_pkg.mng_bill_recon_dtls", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_BIL_REC_HDR_ID", OracleType.Number, 10).Value = BilRecHdrId

            'If BilRecDtlId = "" Then
            '    cmd.Parameters.Add("P_BIL_REC_DTL_ID", OracleType.Number, 10).Value = DBNull.Value
            'Else
            '    cmd.Parameters.Add("P_BIL_REC_DTL_ID", OracleType.Number, 10).Value = BilRecDtlId
            'End If

            BillRecDtlId = New OracleParameter("P_BIL_REC_DTL_ID", OracleType.Number, 10)
            BillRecDtlId.Direction = ParameterDirection.InputOutput
            BillRecDtlId.Value = IIf(BilRecDtlId <> "", BilRecDtlId, DBNull.Value)
            cmd.Parameters.Add(BillRecDtlId)

            cmd.Parameters.Add("P_DELETE_FLAG", OracleType.VarChar).Value = DelFlag
            cmd.Parameters.Add("P_BILL_REC_DTLS_XML", OracleType.Clob).Value = IIf(templob Is Nothing, DBNull.Value, templob)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            'If ErrMsg.Value <> "SUCCESS" Then
            '    Return ErrMsg.Value.ToString.Replace("""", "'")
            'End If

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}|{1}", ErrMsg.Value, BillRecDtlId.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function PopDetails(ByVal BillHdrsID As String) As String
        Dim Result As String = "SUCCESS"
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter

        Try
            Dim ReconQuery As String = " BEGIN " & _
                                                    " bil_rec_pkg.pop_recon_bill_txn(:P_BIL_REC_HDR_ID) ; " & _
                                            " :P_MESSAGE :='SUCCESS'; " & _
                                            " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ;  " & _
                                                        " ROLLBACK; " & _
                                            " END; "
            con.Open()
            cmd = New OracleCommand(ReconQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BIL_REC_HDR_ID", OracleType.Number).Value = BillHdrsID
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                Result = ErrorMsg.Value
            End If

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBillReconValues(ByVal GrpID As String, ByVal CarPtyID As String, ByVal ECSBildate As Date) As String
        Dim Result As String = "SUCCESS"
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As OracleParameter

        Try
            Dim ValBillRecon As String = " BEGIN " & _
                                                " /* -- Validate */ " & _
                                                " bil_rec_pkg.validate_bil_recon(:P_GRP_ID " & _
                                                                             " , :P_CAR_PTY_ID " & _
                                                                             " , :P_ECS_BILL_DATE) ; " & _
                                                " :P_MESSAGE :='SUCCESS'; " & _
                                        " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := SQLERRM ;  " & _
                                                    " ROLLBACK; " & _
                                        " END;"
            con.Open()
            cmd = New OracleCommand(ValBillRecon, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpID
            cmd.Parameters.Add("P_CAR_PTY_ID", OracleType.Number, 10).Value = CarPtyID
            cmd.Parameters.Add("P_ECS_BILL_DATE", OracleType.DateTime).Value = ECSBildate

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value <> "SUCCESS" Then
                Result = ErrorMsg.Value
            End If

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddresses(ByVal AddID As String, ByVal CarPtyID As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim drAddress As OracleDataReader
        Dim l_add_id As String = ""
        Dim l_address As String = ""
        Dim l_err_msg As String = ""

        Try
            Dim ValBillRecon As String = " SELECT " & _
                                                " add1.add_id " & _
                                                " , add1.address_1 || DECODE(address_2, NULL, NULL, ' | ' || address_2) || DECODE(address_3, NULL, NULL, ' | ' || address_3) || ' | ' || city || ', ' || state || ' - ' || zip address  " & _
                                                " , 2 sort_order " & _
                                        " FROM " & _
                                                " addresses add1 " & _
                                        " WHERE " & _
                                                " add1.pty_id = " & CarPtyID & _
                                                " AND TRUNC(sysdate) BETWEEN add1.effective_date  " & _
                                                " AND NVL(add1.termination_date, TRUNC(sysdate)) " & _
                                                " AND add1.add_id <> " & AddID & _
                                        " UNION ALL " & _
                                                " SELECT " & _
                                                        " ad.add_id " & _
                                                        " , ad.address_1 || DECODE(address_2, NULL, NULL, ' | ' || address_2) || DECODE(address_3, NULL, NULL, ' | ' || address_3) || ' | ' || city || ', ' || state || ' - ' || zip address " & _
                                                        " , 1	sort_order " & _
                                                " FROM " & _
                                                        " addresses ad " & _
                                                " WHERE " & _
                                                        " ad.add_id = " & AddID & _
                                                " ORDER BY " & _
                                                        " sort_order "
            con.Open()
            cmd = New OracleCommand(ValBillRecon, con)
            drAddress = cmd.ExecuteReader()

            If drAddress.HasRows Then
                drAddress.Read()
                l_add_id = drAddress("add_id").ToString
                l_address = drAddress("address").ToString
                l_err_msg = "SUCCESS"
                drAddress.Close()
            End If
            drAddress.Dispose()
            Result = l_err_msg + "~" + l_add_id + "~" + l_address

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetPayAmtType(ByVal GrpID As String, ByVal CarPtyID As String, ByVal ECSBildate As Date) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim drBillRecon As OracleDataReader
        Dim l_car_pay_id As String = ""
        Dim l_pay_amt_type As String = ""
        Dim l_err_msg As String = ""

        Try
            Dim ValBillRecon As String = " SELECT " & _
                                                " car_pay_id" & _
                                                " , payable_amt_type " & _
                                         " FROM " & _
                                                " carrier_premium_payments " & _
                                         " WHERE " & _
                                                " grp_id = " & GrpID & _
                                                " AND carrier_pty_id = " & CarPtyID & _
                                                " AND '" & Format(ECSBildate, "dd-MMM-yyyy") & "' BETWEEN effective_date " & _
                                                    " AND NVL(termination_date, '" & Format(ECSBildate, "dd-MMM-yyyy") & "') "
            con.Open()
            cmd = New OracleCommand(ValBillRecon, con)
            drBillRecon = cmd.ExecuteReader()

            If drBillRecon.HasRows Then
                drBillRecon.Read()
                l_car_pay_id = drBillRecon("car_pay_id").ToString
                l_pay_amt_type = drBillRecon("payable_amt_type").ToString
                l_err_msg = "SUCCESS"
                drBillRecon.Close()
            End If
            drBillRecon.Dispose()
            Result = l_err_msg + "|" + l_car_pay_id + "|" + l_pay_amt_type

        Catch ex As Exception
            Result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function UpdRecAmtDetails(ByVal BilRecHdrID As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg As New OracleParameter
        Dim drBillRecon As OracleDataReader
        Dim l_car_pay_id As String = ""
        Dim l_pay_amt_type As String = ""
        Dim l_err_msg As String = ""

        Try
            Dim updateAmtDet As String = " BEGIN " & _
                                                " bil_rec_pkg.upd_recd_amt_details( " & BilRecHdrID & " ); " & _
                                                    " :P_MESSAGE :='SUCCESS'; " & _
                                        " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                    " ROLLBACK ; " & _
                                        " END ;  "
            ' --------- Update received amount in details End -----------'
            con.Open()
            cmd = New OracleCommand(updateAmtDet, con)
            cmd.CommandType = Data.CommandType.Text

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|"
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return Result
    End Function

    Protected Sub ReconBillClearFilter(ByVal filtergrid As RadGrid)
        For Each AdjCol As GridColumn In filtergrid.MasterTableView.Columns
            AdjCol.CurrentFilterValue = String.Empty
        Next
    End Sub

    'Protected Sub rgBilRecDetails_BatchEditCommand(sender As Object, e As Telerik.Web.UI.GridBatchEditingEventArgs) Handles rgBilRecDetails.BatchEditCommand
    '    Dim l_detXML As String = ""
    '    Dim DetMsg As OracleParameter

    '    For Each Command As GridBatchEditingCommand In e.Commands
    '        Dim newValues As Hashtable = Command.NewValues
    '        Dim oldValues As Hashtable = Command.OldValues
    '        Dim rtbPlanType = newValues("ECS_PLAN_TYPE").ToString
    '        Dim rtbSSN = newValues("SSN").ToString
    '        Dim rtbLastName = newValues("LAST_NAME").ToString
    '        Dim rtbFName = newValues("FIRST_NAME").ToString
    '        Dim rtbECSCoverage = newValues("ECS_COVERAGE").ToString
    '        Dim rntPayAmt = newValues("CARRIER_PAYABLE_AMT").ToString
    '        Dim lblRecType = newValues("USER_RECORD_ACTION").ToString
    '        Dim rcbActionStatus = newValues("USER_ACTION_STATUS").ToString
    '        Dim rtbReconComment = newValues("RECON_COMMENT").ToString
    '        Dim rcbChgReason = newValues("bil_rec_chg_code").ToString

    '        l_detXML = String.Format("<bil_recon><bil_rec_dtl><dtl_mode>{0}</dtl_mode><bil_rec_dtl_id>{1}</bil_rec_dtl_id><ecs_plan_type>{2}</ecs_plan_type><ssn>{3}</ssn><last_name>{4}</last_name><first_name>{5}</first_name><ecs_coverage>{6}</ecs_coverage><carrier_payable_amt>{7}</carrier_payable_amt><user_record_action>{8}</user_record_action><user_action_status>{9}</user_action_status><recon_comment>{10}</recon_comment><bil_rec_chg_id>{11}</bil_rec_chg_id></bil_rec_dtl></bil_recon>", l_detXML, rtbPlanType, rtbSSN, rtbLastName, rtbFName, rtbECSCoverage, rntPayAmt, lblRecType, rcbActionStatus, rtbReconComment, rcbChgReason)
    '    Next

    'End Sub

    'Protected Sub rgBilRecDetails_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBilRecDetails.ItemDeleted
    '    If e.Exception IsNot Nothing Then
    '        e.ExceptionHandled = True
    '        If e.Exception.InnerException IsNot Nothing Then
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    '        Else
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    '        End If
    '    End If
    'End Sub

    'Protected Sub rgBilRecDetails_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBilRecDetails.ItemInserted
    '    If e.Exception IsNot Nothing Then
    '        e.ExceptionHandled = True
    '        e.KeepInInsertMode = True
    '        If e.Exception.InnerException IsNot Nothing Then
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    '        Else
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    '        End If
    '    End If
    'End Sub

    'Protected Sub rgBilRecDetails_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBilRecDetails.ItemUpdated
    '    If e.Exception IsNot Nothing Then
    '        e.ExceptionHandled = True
    '        e.KeepInEditMode = True
    '        If e.Exception.InnerException IsNot Nothing Then
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
    '        Else
    '            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
    '        End If
    '    End If
    'End Sub

    'Protected Sub rgBilRecDetails_ItemEvent(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgBilRecDetails.ItemEvent
    '    If TypeOf e.EventInfo Is GridInitializePagerItem Then
    '        Dim rowCount As Integer = TryCast(e.EventInfo, GridInitializePagerItem).PagingManager.DataSourceCount
    '        hfBilDetailCount.Value = rowCount
    '    End If
    'End Sub

    Protected Sub rgBilRecDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBilRecDetails.PreRender
        'hfBilDetailCount.Value = rgBilRecDetails.MasterTableView.Items.Count
        'If BilRecDtlID = "" Then
        '    If rgBilRecDetails.Items.Count > 0 And rgBilRecDetails.EditItems.Count = 0 And rgBilRecDetails.SelectedIndexes.Count = 0 And Not rgBilRecDetails.MasterTableView.IsItemInserted Then
        '        rgBilRecDetails.SelectedIndexes.Add(0)
        '        rgBilRecDetails.Items(0).Selected = True
        '        rgBilRecDetails.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        '        lblTotRec.Text = "Record: " + (Convert.ToInt32(rgBilRecDetails.MasterTableView.GetSelectedItems(0).ItemIndex) + 1).ToString + "/" + hfBilDetailCount.Value
        '    End If
        'Else
        '    If rgBilRecDetails.MasterTableView.FindItemByKeyValue("BIL_REC_DTL_ID", Convert.ToInt32(BilRecDtlID)) IsNot Nothing Then
        '        rgBilRecDetails.MasterTableView.FindItemByKeyValue("BIL_REC_DTL_ID", Convert.ToInt32(BilRecDtlID)).Selected = True
        '        lblTotRec.Text = "Record: " + (Convert.ToInt32(rgBilRecDetails.MasterTableView.GetSelectedItems(0).ItemIndex) + 1).ToString + "/" + hfBilDetailCount.Value
        '    End If
        'End If

        ' ----- Manage edit Start ------------'
        'If rcbStatusED.SelectedValue <> "NEW" Then
        '    rgBilRecDetails.MasterTableView.GetColumn("Delete").Visible = False
        '    rgBilRecDetails.MasterTableView.CommandItemSettings.ShowSaveChangesButton = False
        '    rgBilRecDetails.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = False
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ibSaveChanges"), ImageButton).Visible = False
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbSaveChanges"), LinkButton).Visible = False
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ibCancelChanges"), ImageButton).Visible = False
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbCancelChanges"), LinkButton).Visible = False
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lblF4"), Label).Text = ""
        '    Dim lnkAddBtn As LinkButton = TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("InitInsertButton"), LinkButton)
        '    lnkAddBtn.Text = "Details"
        '    lnkAddBtn.OnClientClick = "return false"
        '    lnkAddBtn.Style.Add("Cursor", "default")
        'Else
        '    rgBilRecDetails.MasterTableView.GetColumn("Delete").Visible = True
        '    rgBilRecDetails.MasterTableView.CommandItemSettings.ShowCancelChangesButton = True
        '    rgBilRecDetails.MasterTableView.CommandItemSettings.ShowSaveChangesButton = True
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("AddNewRecordButton"), ImageButton).Visible = True
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lblF4"), Label).Text = "Press F4 = Copy the highlighted Employee Details"
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ibSaveChanges"), ImageButton).Visible = True
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbSaveChanges"), LinkButton).Visible = True
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ibCancelChanges"), ImageButton).Visible = True
        '    TryCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbCancelChanges"), LinkButton).Visible = True
        '    rgBilRecDetails.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.MouseUp
        'End If
        '  -------- Manage edit End -----------
        'End If
    End Sub

    'Protected Sub rgBilRecDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBilRecDetails.ItemCommand
    '    If e.CommandName = "Update" Then
    '        Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
    '        Dim joinValues As Hashtable = argument.NewValues
    '        joinValues.Remove("BILL_RECON_CHANGE_CODES.BIL_REC_CHG_CODE")
    '        joinValues("USER_ACTION_STATUS") = joinValues("USER_ACTION_STATUS_HIDDEN")
    '        joinValues("USER_RECORD_ACTION") = joinValues("USER_RECORD_ACTION_HIDDEN")
    '        joinValues.Remove("USER_ACTION_STATUS_HIDDEN")
    '        joinValues.Remove("USER_RECORD_ACTION_HIDDEN")
    '    End If

    '    If e.CommandName = "InitInsert" Then
    '        Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
    '        Dim joinValues As Hashtable = argument.NewValues
    '        joinValues.Remove("BILL_RECON_CHANGE_CODES.BIL_REC_CHG_CODE")
    '        joinValues.Remove("USER_ACTION_STATUS_HIDDEN")
    '        joinValues.Remove("USER_RECORD_ACTION_HIDDEN")
    '        ReconBillClearFilter(rgBilRecDetails)
    '        rgBilRecDetails.AllowFilteringByColumn = False
    '        rgBilRecDetails.MasterTableView.ClearSelectedItems()
    '        rgBilRecDetails.Rebind()
    '    End If

    '    If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
    '        BilRecDtlID = ""
    '    End If

    'End Sub

    'Protected Sub rgBilRecDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBilRecDetails.ItemDataBound
    '    If TypeOf e.Item Is GridDataItem Then
    '        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
    '        Dim cmdItem As GridCommandItem = DirectCast(rgBilRecDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
    '        Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

    '        'TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Last Name - {0}?');", TryCast(dataItem.FindControl("lblLName"), Label).Text)

    '        ' ----- Color code Start  ----- '
    '        'If DataBinder.Eval(e.Item.DataItem, "user_record_action").ToString = "MODIFIED" Then
    '        '    dataItem("last_name").Style.Add("background-color", "#FFC0FF")                  '' LightMagenta
    '        '    dataItem("first_name").Style.Add("background-color", "#FFC0FF")                 '' LightMagenta
    '        'ElseIf DataBinder.Eval(e.Item.DataItem, "user_record_action").ToString = "ADDED" Then
    '        '    dataItem("last_name").Style.Add("background-color", "#FFFF80")                  '' LightYellow
    '        '    dataItem("first_name").Style.Add("background-color", "#FFFF80")                 '' LightYellow           
    '        'End If
    '        'If DataBinder.Eval(e.Item.DataItem, "ecs_cobra_flag").ToString = "Y" Then
    '        '    dataItem("ECS_BILL_AMT").BackColor = Drawing.Color.LightGreen
    '        'End If
    '        ' ----- Color code End  ----- '

    '        If Not e.Item.IsInEditMode Then
    '            Dim lblChangeCom As Label = TryCast(e.Item.FindControl("lblChangeCom"), Label)
    '            Dim lnkChangeComment As LinkButton = TryCast(e.Item.FindControl("lnkChangeComment"), LinkButton)
    '            If lnkChangeComment.Text <> "" Then
    '                Dim ChangeComment As String = DataBinder.Eval(e.Item.DataItem, "recon_comment").ToString
    '                If ChangeComment.Length > 40 Then
    '                    lblChangeCom.Visible = False
    '                    lnkChangeComment.Visible = True
    '                Else
    '                    lnkChangeComment.Visible = False
    '                    lblChangeCom.Visible = True
    '                End If
    '            End If
    '        End If

    '    End If
    'End Sub

    'Protected Sub rbTotals_OnClick(ByVal sender As Object, ByVal args As Object)
    '    rwTotalbyPlan.Title = "Total by Plan"
    '    rwTotalbyPlan.VisibleOnPageLoad = True
    '    rwTotalbyPlan.Visible = True
    '    BilRecDtlID = rgBilRecDetails.SelectedValue
    'End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetInsCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim match As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match") <> "" Then
            match = context("match").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" AND (pty.pty_num LIKE '{0}' OR pty.first_name LIKE '{0}' OR pty.name LIKE '{0}')", match)
        End If

        query = " SELECT " & _
                     " pty.pty_id " & _
                     " , pty.pty_num " & _
                     " , pty.first_name " & _
                     " , pty.name " & _
                " FROM " & _
                     " parties pty " & _
                " WHERE " & _
                     " pty.pty_id IN " & _
                              " ( " & _
                               " SELECT " & _
                                    " carrier_pty_id " & _
                               " FROM " & _
                                    " carrier_premium_payments " & _
                               " WHERE " & _
                                    " grp_id = " & context("GrpID") & _
                                 " ) " & _
                    EnterKeyCond & _
                " ORDER BY " & _
                         " pty.pty_num "

        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daCarrier As New OracleDataAdapter(cmd)
        Dim dtCarrier As New DataTable()

        Try

            con.Open()
            daCarrier.Fill(dtCarrier)

            For Each dtRow In dtCarrier.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pty_num").ToString
                itemData.Value = dtRow("pty_id").ToString
                itemData.Attributes("pty_num") = dtRow("pty_num").ToString
                itemData.Attributes("first_name") = dtRow("first_name").ToString
                itemData.Attributes("name") = dtRow("name").ToString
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
            cmd.Dispose()
            dtCarrier.Dispose()
            daCarrier.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddress(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        'Dim EnterKeyCondition As String = ""
        Dim AddrQuery As String
        Dim matchStr As String = ""
        Dim l_connstr As New ConnString

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        'If context("matchStr") <> "" Then
        'matchStr = context("matchStr").ToString.ToUpper & "%"
        'EnterKeyCondition = String.Format(" WHERE (pty_address  LIKE '{0}')", matchStr)
        'End If

        If context("CarPtyID") <> "" Then

            AddrQuery = " SELECT " & _
                                " add_id, pty_address  " & _
                        " FROM " & _
                                " ( " & _
                                    " SELECT " & _
                                            " add1.add_id   " & _
                                            " , add1.address_1  " & _
                                           " || DECODE(address_2, NULL, NULL, ' | '  " & _
                                           " || address_2) ||   DECODE(address_3, NULL, NULL, ' | '  " & _
                                           " || address_3)  " & _
                                           " || ' | ' || city  " & _
                                           " || ', ' || state  " & _
                                           " || ' - ' || zip  pty_address " & _
                                    " FROM " & _
                                            " addresses add1   " & _
                                    " WHERE " & _
                                            " add1.pty_id = " & context("CarPtyID") & _
                                            " AND TRUNC(sysdate) BETWEEN add1.effective_date   AND NVL(add1.termination_date, TRUNC(sysdate))   " & _
                                " ) "
            'EnterKeyCondition


            Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(AddrQuery, con)
            Dim daAddress As New OracleDataAdapter(cmd)
            Dim dtAddress As New DataTable()

            Try

                con.Open()
                daAddress.Fill(dtAddress)

                For Each dtRow In dtAddress.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_address").ToString
                    itemData.Value = dtRow("add_id").ToString
                    itemData.Attributes("pty_address") = dtRow("pty_address").ToString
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
                cmd.Dispose()
                dtAddress.Dispose()
                daAddress.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetParties(ByVal ssn As String) As String
        Dim l_query As String = ""
        Dim GetPtyId As String = "SUCCESS"
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim chkempty As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            GetPtyId = "ERROR|Session Expired"
            Return GetPtyId
        End If

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            l_query = " SELECT " & _
                            "pty_id " & _
                      " FROM " & _
                            "parties " & _
                      " WHERE" & _
                            " fid_ssn = '" & ssn & "'" & _
                            " AND dep_id = '00' "

            cmd = New OracleCommand(l_query, con)
            chkempty = cmd.ExecuteScalar
            If chkempty <> "" Then
                GetPtyId = GetPtyId + "|" + chkempty.ToString
            Else
                GetPtyId = GetPtyId + "|"
            End If

        Catch ex As Exception
            GetPtyId = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return GetPtyId
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function DetTotals(ByVal BilRecHdrId As String) As System.Collections.Generic.IList(Of ShowDetTotalInfo)
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim daDetTotal As New OracleDataAdapter
        Dim dsDetTotal As New DataSet
        Dim ShowDetTotInfoList As New System.Collections.Generic.List(Of ShowDetTotalInfo)
        Dim l_ShowDetTotInfo As New ShowDetTotalInfo
        Dim con As New OracleConnection
        con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ShowDetTotInfo = New ShowDetTotalInfo
            l_ShowDetTotInfo.ErrMsg = "Session Expired"
            ShowDetTotInfoList.Add(l_ShowDetTotInfo)
        End If

        Try
            con.Open()
            Dim DetTotQuery As String = " SELECT " & _
                                                " brtbpv.bil_rec_hdr_id " & _
                                                " , brtbpv.pln_num " & _
                                                " , brtbpv.ecs_cobra_flag " & _
                                                " , TO_CHAR(brtbpv.ecs_bill_amt, '99,999,999.99') ecs_bill_amt " & _
                                                " , TO_CHAR(brtbpv.carrier_payable_amt, '99,999,999.99')  carrier_payable_amt " & _
                                        " FROM " & _
                                                " bill_recon_total_by_plan_view brtbpv " & _
                                        " WHERE " & _
                                                " brtbpv.bil_rec_hdr_id = :P_BILL_REC_HDR_ID " & _
                                        " ORDER BY " & _
                                                " brtbpv.pln_num "


            cmd = New OracleCommand(DetTotQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_BILL_REC_HDR_ID", OracleType.Number).Value = BilRecHdrId

            daDetTotal.SelectCommand = cmd
            daDetTotal.Fill(dsDetTotal)

            For Each drDetTotal As DataRow In dsDetTotal.Tables(0).Rows
                l_ShowDetTotInfo = New ShowDetTotalInfo
                l_ShowDetTotInfo.bil_rec_hdr_id = String.Format("{0:n}", drDetTotal("bil_rec_hdr_id"))
                l_ShowDetTotInfo.pln_num = drDetTotal("pln_num").ToString
                l_ShowDetTotInfo.ecs_cobra_flag = drDetTotal("ecs_cobra_flag")
                l_ShowDetTotInfo.ecs_bill_amt = String.Format("{0:n3}", drDetTotal("ecs_bill_amt"))
                l_ShowDetTotInfo.carrier_payable_amt = String.Format("{0:n3}", drDetTotal("carrier_payable_amt"))
                l_ShowDetTotInfo.ErrMsg = "SUCCESS"
                ShowDetTotInfoList.Add(l_ShowDetTotInfo)
            Next

        Catch ex As Exception
            l_ShowDetTotInfo = New ShowDetTotalInfo
            l_ShowDetTotInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ShowDetTotInfoList.Add(l_ShowDetTotInfo)
        Finally
            dsDetTotal.Clear()
            daDetTotal.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ShowDetTotInfoList
    End Function

    Public Class ShowDetTotalInfo
        Private _bil_rec_hdr_id As String
        Private _pln_num As String
        Private _ecs_cobra_flag As String
        Private _ecs_bill_amt As String
        Private _carrier_payable_amt As String
        Private _errMsg As String

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property

        Public Property ecs_cobra_flag() As String
            Get
                Return Me._ecs_cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._ecs_cobra_flag <> value Then
                    Me._ecs_cobra_flag = value
                End If
            End Set
        End Property

        Public Property ecs_bill_amt() As String
            Get
                Return Me._ecs_bill_amt
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_amt <> value Then
                    Me._ecs_bill_amt = value
                End If
            End Set
        End Property

        Public Property carrier_payable_amt() As String
            Get
                Return Me._carrier_payable_amt
            End Get
            Set(ByVal value As String)
                If Me._carrier_payable_amt <> value Then
                    Me._carrier_payable_amt = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function SaveF4Record(ByVal rtbPlanTyp As String, ByVal rtbSSNN As String, ByVal rtbLName As String, ByVal rtbFirstName As String, ByVal rtbECSCvg As String, ByVal rntECSBillAmount As String, ByVal rntRecAmount As String, ByVal rntPayAmount As String, ByVal SysGenFlag As String, ByVal rtbRecTyp As String, ByVal rtbActStatus As String, ByVal rtbReconComments As String, ByVal BilRecHdrId As String, ByVal rcbChgReas As String, ByVal EcsBillType As String, ByVal BillPerFrom As String, ByVal BillPerUpto As String, ByVal EcsCobraFlag As String, ByVal ResolvComm As String, ByVal rntVolume As String, ByVal rntECSSalary As String, ByVal ResolvName As String, ByVal ResolvDate As String) As String
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        Dim ErrorMsg As New OracleParameter
        Dim BilRecDetailID As OracleParameter

        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            Dim DetSaveQuery As String = " BEGIN " & _
                                            " INSERT INTO " & _
                                                " bill_reconciliation_details ( " & _
                                                    " ecs_plan_type " & _
                                                    " , ssn " & _
                                                    " , last_name " & _
                                                    " , first_name " & _
                                                    " , ecs_coverage " & _
                                                    " , ecs_bill_amt " & _
                                                    " , ecs_received_amt " & _
                                                    " , carrier_payable_amt " & _
                                                    " , system_gen_flag " & _
                                                    " , user_record_action " & _
                                                    " , user_action_status " & _
                                                    " , recon_comment " & _
                                                    " , bil_rec_hdr_id " & _
                                                    " , bil_rec_chg_id " & _
                                                    " , ecs_bill_type " & _
                                                    " , ecs_bill_period_from " & _
                                                    " , ecs_bill_period_upto " & _
                                                    " , ecs_cobra_flag " & _
                                                    " , action_resolver_comment " & _
                                                    " , ecs_benefit_volume " & _
                                                    " , ecs_salary " & _
                                                    " , resolver_name " & _
                                                    " , resolved_date " & _
                                                    " ) " & _
                                                " VALUES ( " & _
                                                    " :P_ECS_PLAN_TYPE " & _
                                                    " , :P_SSN " & _
                                                    " , :P_LAST_NAME " & _
                                                    " , :P_FIRST_NAME " & _
                                                    " , :P_ECS_COVERAGE " & _
                                                    " , :P_ECS_BILL_AMT " & _
                                                    " , :P_ECS_RECEIVED_AMT " & _
                                                    " , :P_CARRIER_PAYABLE_AMT " & _
                                                    " , :P_SYSTEM_GEN_FLAG " & _
                                                    " , :P_USER_RECORD_ACTION " & _
                                                    " , :P_USER_ACTION_STATUS " & _
                                                    " , :P_RECON_COMMENT " & _
                                                    " , :P_BIL_REC_HDR_ID " & _
                                                    " , :P_BIL_REC_CHG_ID " & _
                                                    " , :P_ECS_BILL_TYPE " & _
                                                    " , :P_ECS_BILL_PERIOD_FROM  " & _
                                                    " , :P_ECS_BILL_PERIOD_UPTO " & _
                                                    " , :P_ECS_COBRA_FLAG  " & _
                                                    " , :P_ACTION_RESOLVER_COMMENT " & _
                                                    " , :P_ECS_BENEFIT_VOLUME " & _
                                                    " , :P_ECS_SALARY " & _
                                                    " , :P_RESOLVER_NAME " & _
                                                    " , :P_RESOLVED_DATE " & _
                                                    " ) " & _
                                                " RETURNING " & _
                                                    " bil_rec_dtl_id " & _
                                                " INTO " & _
                                                    " :P_BIL_REC_DTL_ID ; " & _
                                            " :P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                            "WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                        " END; "

            cmd = New OracleCommand(DetSaveQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_ECS_PLAN_TYPE", OracleType.VarChar, 10).Value = rtbPlanTyp
            cmd.Parameters.Add("P_SSN", OracleType.VarChar, 12).Value = rtbSSNN
            cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = rtbLName
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = rtbFirstName
            cmd.Parameters.Add("P_ECS_COVERAGE", OracleType.VarChar, 10).Value = rtbECSCvg
            cmd.Parameters.Add("P_ECS_BILL_AMT", OracleType.Number).Value = rntECSBillAmount
            cmd.Parameters.Add("P_ECS_RECEIVED_AMT", OracleType.Number).Value = rntRecAmount
            cmd.Parameters.Add("P_CARRIER_PAYABLE_AMT", OracleType.Number).Value = rntPayAmount
            cmd.Parameters.Add("P_SYSTEM_GEN_FLAG", OracleType.VarChar, 1).Value = SysGenFlag
            cmd.Parameters.Add("P_USER_RECORD_ACTION", OracleType.VarChar, 10).Value = rtbRecTyp
            cmd.Parameters.Add("P_USER_ACTION_STATUS", OracleType.VarChar, 10).Value = rtbActStatus
            cmd.Parameters.Add("P_RECON_COMMENT", OracleType.VarChar, 4000).Value = rtbReconComments
            cmd.Parameters.Add("P_BIL_REC_HDR_ID", OracleType.Number).Value = BilRecHdrId
            cmd.Parameters.Add("P_BIL_REC_CHG_ID", OracleType.Number).Value = rcbChgReas
            cmd.Parameters.Add("P_ECS_BILL_TYPE", OracleType.VarChar, 10).Value = EcsBillType
            cmd.Parameters.Add("P_ECS_BILL_PERIOD_FROM", OracleType.DateTime).Value = DBNull.Value
            cmd.Parameters.Add("P_ECS_BILL_PERIOD_UPTO", OracleType.DateTime).Value = DBNull.Value
            cmd.Parameters.Add("P_ECS_COBRA_FLAG", OracleType.VarChar, 1).Value = EcsCobraFlag
            cmd.Parameters.Add("P_ACTION_RESOLVER_COMMENT", OracleType.VarChar, 4000).Value = ResolvComm
            cmd.Parameters.Add("P_ECS_BENEFIT_VOLUME", OracleType.Number).Value = rntVolume
            cmd.Parameters.Add("P_ECS_SALARY", OracleType.Number).Value = rntECSSalary
            cmd.Parameters.Add("P_RESOLVER_NAME", OracleType.VarChar, 30).Value = ResolvName
            cmd.Parameters.Add("P_RESOLVED_DATE", OracleType.DateTime).Value = DBNull.Value

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)

            BilRecDetailID = New OracleParameter("P_BIL_REC_DTL_ID", OracleType.Number)
            BilRecDetailID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(BilRecDetailID)

            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
            If ErrorMsg.Value = "SUCCESS" Then
                Result = "SUCCESS" + "|" + BilRecDetailID.Value.ToString
            End If

        Catch ex As Exception
            Result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return Result
    End Function

    'Protected Sub btnSave_Click(sender As Object, e As System.EventArgs) Handles btnSave.Click
    '    Dim ErrorMsg As OracleParameter
    '    Dim l_sqlconnstr As New ConnString
    '    Dim BilRecDetailID As OracleParameter
    '    Try
    '        con.Open()
    '        Dim DetailQuery As String = " BEGIN " & _
    '                                        " INSERT INTO " & _
    '                                            " bill_reconciliation_details ( " & _
    '                                                " ecs_plan_type " & _
    '                                                " , ssn " & _
    '                                                " , last_name " & _
    '                                                " , first_name " & _
    '                                                " , ecs_coverage " & _
    '                                                " , ecs_bill_amt " & _
    '                                                " , ecs_received_amt " & _
    '                                                " , carrier_payable_amt " & _
    '                                                " , system_gen_flag " & _
    '                                                " , user_record_action " & _
    '                                                " , user_action_status " & _
    '                                                " , recon_comment " & _
    '                                                " , bil_rec_hdr_id " & _
    '                                                " , bil_rec_chg_id " & _
    '                                                " , ecs_bill_type " & _
    '                                                " , ecs_bill_period_from " & _
    '                                                " , ecs_bill_period_upto " & _
    '                                                " , ecs_cobra_flag " & _
    '                                                " , action_resolver_comment " & _
    '                                                " , ecs_benefit_volume " & _
    '                                                " , ecs_salary " & _
    '                                                " , resolver_name " & _
    '                                                " , resolved_date " & _
    '                                                " ) " & _
    '                                            " VALUES ( " & _
    '                                                " :P_ECS_PLAN_TYPE " & _
    '                                                " , :P_SSN " & _
    '                                                " , :P_LAST_NAME " & _
    '                                                " , :P_FIRST_NAME " & _
    '                                                " , :P_ECS_COVERAGE " & _
    '                                                " , :P_ECS_BILL_AMT " & _
    '                                                " , :P_ECS_RECEIVED_AMT " & _
    '                                                " , :P_CARRIER_PAYABLE_AMT " & _
    '                                                " , :P_SYSTEM_GEN_FLAG " & _
    '                                                " , :P_USER_RECORD_ACTION " & _
    '                                                " , :P_USER_ACTION_STATUS " & _
    '                                                " , :P_RECON_COMMENT " & _
    '                                                " , :P_BIL_REC_HDR_ID " & _
    '                                                " , :P_BIL_REC_CHG_ID " & _
    '                                                " , :P_ECS_BILL_TYPE " & _
    '                                                " , :P_ECS_BILL_PERIOD_FROM  " & _
    '                                                " , :P_ECS_BILL_PERIOD_UPTO " & _
    '                                                " , :P_ECS_COBRA_FLAG  " & _
    '                                                " , :P_ACTION_RESOLVER_COMMENT " & _
    '                                                " , :P_ECS_BENEFIT_VOLUME " & _
    '                                                " , :P_ECS_SALARY " & _
    '                                                " , :P_RESOLVER_NAME " & _
    '                                                " , :P_RESOLVED_DATE " & _
    '                                                " ) " & _
    '                                            " RETURNING " & _
    '                                                " bil_rec_dtl_id " & _
    '                                            " INTO " & _
    '                                                " :P_BIL_REC_DTL_ID ; " & _
    '                                        " :P_MESSAGE := 'SUCCESS' ; " & _
    '                                    " EXCEPTION " & _
    '                                        "WHEN OTHERS THEN " & _
    '                                            " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
    '                                            " ROLLBACK ; " & _
    '                                    " END; "

    '        cmd = New OracleCommand(DetailQuery, con)
    '        cmd.CommandType = Data.CommandType.Text

    '        cmd.Parameters.Add("P_ECS_PLAN_TYPE", OracleType.VarChar, 10).Value = rtbPlanTyp.Text
    '        cmd.Parameters.Add("P_SSN", OracleType.VarChar, 12).Value = rtbSSNN.Text
    '        cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = rtbLName.Text
    '        cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = rtbFirstName.Text
    '        cmd.Parameters.Add("P_ECS_COVERAGE", OracleType.VarChar, 10).Value = rtbECSCvg.Text
    '        cmd.Parameters.Add("P_ECS_BILL_AMT", OracleType.Number).Value = rntECSBillAmount.Text
    '        cmd.Parameters.Add("P_ECS_RECEIVED_AMT", OracleType.Number).Value = rntRecAmount.Text
    '        cmd.Parameters.Add("P_CARRIER_PAYABLE_AMT", OracleType.Number).Value = rntPayAmount.Text
    '        cmd.Parameters.Add("P_SYSTEM_GEN_FLAG", OracleType.VarChar, 1).Value = "N"
    '        cmd.Parameters.Add("P_USER_RECORD_ACTION", OracleType.VarChar, 10).Value = rtbRecTyp.Text
    '        cmd.Parameters.Add("P_USER_ACTION_STATUS", OracleType.VarChar, 10).Value = rtbActStatus.Text
    '        cmd.Parameters.Add("P_RECON_COMMENT", OracleType.VarChar, 4000).Value = rtbReconComments.Text
    '        cmd.Parameters.Add("P_BIL_REC_HDR_ID", OracleType.Number).Value = hfBilRecHdrID.Value
    '        cmd.Parameters.Add("P_BIL_REC_CHG_ID", OracleType.Number).Value = rcbChgReas.SelectedValue
    '        cmd.Parameters.Add("P_ECS_BILL_TYPE", OracleType.VarChar, 10).Value = ""
    '        cmd.Parameters.Add("P_ECS_BILL_PERIOD_FROM", OracleType.DateTime).Value = DBNull.Value
    '        cmd.Parameters.Add("P_ECS_BILL_PERIOD_UPTO", OracleType.DateTime).Value = DBNull.Value
    '        cmd.Parameters.Add("P_ECS_COBRA_FLAG", OracleType.VarChar, 1).Value = "N"
    '        cmd.Parameters.Add("P_ACTION_RESOLVER_COMMENT", OracleType.VarChar, 4000).Value = ""
    '        cmd.Parameters.Add("P_ECS_BENEFIT_VOLUME", OracleType.Number).Value = rntVolume.Text
    '        cmd.Parameters.Add("P_ECS_SALARY", OracleType.Number).Value = rntECSSalary.Text
    '        cmd.Parameters.Add("P_RESOLVER_NAME", OracleType.VarChar, 30).Value = ""
    '        cmd.Parameters.Add("P_RESOLVED_DATE", OracleType.DateTime).Value = DBNull.Value

    '        ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 2000)
    '        ErrorMsg.Direction = Data.ParameterDirection.Output
    '        cmd.Parameters.Add(ErrorMsg)

    '        BilRecDetailID = New OracleParameter("P_BIL_REC_DTL_ID", OracleType.Number)
    '        BilRecDetailID.Direction = Data.ParameterDirection.Output
    '        cmd.Parameters.Add(BilRecDetailID)

    '        cmd.ExecuteNonQuery()

    '        If ErrorMsg.Value = "SUCCESS" Then
    '            rgBilRecDetails.Rebind()
    '            BilRecDtlID = BilRecDetailID.Value.ToString
    '        Else
    '            ramReconBill.Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
    '        End If

    '    Catch ex As Exception
    '        ramReconBill.Alert(ex.Message.ToString.Replace("""", "'"))
    '    Finally
    '        cmd.Dispose()
    '        con.Close()
    '    End Try
    'End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindChgReason(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                        " brcc.bil_rec_chg_id " & _
                        " , brcc.bil_rec_chg_code " & _
                        " , brcc.description " & _
                " FROM " & _
                        " bill_recon_change_codes brcc" & _
                " ORDER BY " & _
                        " brcc.bil_rec_chg_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daChgReason As New OracleDataAdapter(cmd)
        Dim dtChgReason As New DataTable()

        Try
            con.Open()
            daChgReason.Fill(dtChgReason)
            For Each dtRow As DataRow In dtChgReason.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("bil_rec_chg_code").ToString()
                itemData.Value = dtRow("bil_rec_chg_id").ToString()
                itemData.Attributes("bil_rec_chg_code") = dtRow("bil_rec_chg_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()

                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtChgReason.Dispose()
            daChgReason.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    '<WebMethod(EnableSession:=True)> _
    'Public Shared Function BindAddresses(ByVal context As RadComboBoxContext) As RadComboBoxData
    '    Dim comboData As New RadComboBoxData()
    '    Dim itemData As RadComboBoxItemData
    '    Dim result As New Generic.List(Of RadComboBoxItemData)
    '    Dim AddressQuery As String
    '    Dim l_connStr As New ConnString

    '    If HttpContext.Current.Session("UserName") Is Nothing Then
    '        itemData = New RadComboBoxItemData()
    '        itemData.Text = "Session Expired"
    '        itemData.Value = "0"
    '        result.Add(itemData)
    '        comboData.Items = result.ToArray()
    '        Return comboData
    '    End If

    '    AddressQuery = " SELECT " & _
    '                    " add1.add_id " & _
    '                    " , add1.address_1 || DECODE(address_2, NULL, NULL, ' | ' || address_2) || DECODE(address_3, NULL, NULL, ' | ' || address_3) || ' | ' || city || ', ' || state || ' - ' || zip address " & _
    '                    " , 2 sort_order " & _
    '            " FROM " & _
    '                    " addresses add1 " & _
    '            " WHERE " & _
    '                    " add1.pty_id = " & context("CarPtyID") & _
    '                    " AND TRUNC(sysdate) BETWEEN add1.effective_date  " & _
    '                    " AND NVL(add1.termination_date, TRUNC(sysdate)) " & _
    '                    " AND add1.add_id <> " & context("P_ADD_ID") & _
    '            " UNION ALL " & _
    '                    " SELECT " & _
    '                            " ad.add_id " & _
    '                            " , ad.address_1 || DECODE(address_2, NULL, NULL, ' | ' || address_2) || DECODE(address_3, NULL, NULL, ' | ' || address_3) || ' | ' || city || ', ' || state || ' - ' || zip address " & _
    '                            " , 1	sort_order " & _
    '                    " FROM " & _
    '                            " addresses ad " & _
    '                    " WHERE " & _
    '                            " ad.add_id = " & context("P_ADD_ID") & _
    '                    " ORDER BY " & _
    '                            " sort_order "


    '    Dim con As New OracleConnection
    '    con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
    '    Dim cmd As New OracleCommand(AddressQuery, con)
    '    Dim daAddress As New OracleDataAdapter(cmd)
    '    Dim dtAddress As New DataTable()

    '    Try
    '        con.Open()
    '        daAddress.Fill(dtAddress)
    '        For Each dtRow As DataRow In dtAddress.Rows
    '            itemData = New RadComboBoxItemData()
    '            itemData.Text = dtRow("address").ToString()
    '            itemData.Value = dtRow("add_id").ToString()
    '            itemData.Attributes("address") = dtRow("address").ToString()

    '            result.Add(itemData)
    '        Next
    '        comboData.Items = result.ToArray()
    '    Catch ex As Exception
    '        itemData = New RadComboBoxItemData()
    '        itemData.Text = "Error"
    '        itemData.Value = "0"
    '        itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
    '        result.Add(itemData)
    '        comboData.Items = result.ToArray()
    '    Finally
    '        dtAddress.Dispose()
    '        daAddress.Dispose()
    '        cmd.Dispose()
    '        con.Close()
    '    End Try

    '    Return comboData
    'End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ShowBillDetails(ByVal InsModeFlag As String, ByVal selectedBilRecDtlID As String, ByVal BilRecHdrID As String, ByVal pageIndex As String, ByVal pageSize As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ShowDetailInfo)
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daDetails As New OracleDataAdapter
        Dim dsDetails As New DataSet
        Dim ShowDetailInfoList As New System.Collections.Generic.List(Of ShowDetailInfo)
        Dim l_DetailInfo As New ShowDetailInfo
        Dim fromBilRecNo, toBilRecNo As Integer
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim rowIndex As Int32 = 0
        Dim currentPageIndex As String = ""
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.ColumnUniqueName = "ecs_bill_period_from" Or expression.ColumnUniqueName = "ecs_bill_period_upto" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If HttpContext.Current.Session("username") Is Nothing Then
            l_DetailInfo = New ShowDetailInfo
            l_DetailInfo.ErrMsg = "Session Expired"
            ShowDetailInfoList.Add(l_DetailInfo)
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ", bil_rec_dtl_id"
        Else
            l_sortExpressions = " ORDER BY last_name, first_name, ecs_plan_type, bil_rec_dtl_id"
        End If

        If selectedBilRecDtlID <> "" And InsModeFlag = "Y" Then
            Try
                Dim RowNumQuery = " SELECT " & _
                                           " 	q.rnum " & _
                                  " FROM " & _
                                           " 	( " & _
                                                  " SELECT " & _
                                                           "    ROW_NUMBER() OVER (" & l_sortExpressions & ") rnum " & _
                                                           "	, brd.bil_rec_dtl_id " & _
                                                  " FROM " & _
                                                           "    bill_reconciliation_details brd " & _
                                                  " WHERE " & _
                                                           "    bil_rec_hdr_id = :P_BIL_REC_HDR_ID	 " & _
                                                           l_filterExpression.ToUpper & _
                                          "     ) q " & _
                                 "  WHERE " & _
                                          " q.bil_rec_dtl_id = " & selectedBilRecDtlID

                con.Open()
                cmd = New OracleCommand(RowNumQuery, con)
                cmd.Parameters.Add("P_BIL_REC_HDR_ID", OracleType.Number, 10).Value = IIf(BilRecHdrID = "", 0, BilRecHdrID)
                rowIndex = cmd.ExecuteScalar

            Catch ex As Exception
                l_DetailInfo = New ShowDetailInfo
                l_DetailInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
                ShowDetailInfoList.Add(l_DetailInfo)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            currentPageIndex = Math.Truncate((rowIndex - 1) / pageSize)
        End If

        If currentPageIndex <> "" Then
            pageIndex = currentPageIndex
        End If

        fromBilRecNo = (pageIndex * pageSize) + 1
        toBilRecNo = fromBilRecNo + pageSize - 1

        Try
            Dim DetailQuery As String = "SELECT " & _
                                        " r.* " & _
                                        " FROM ( " & _
                                        " SELECT " & _
                                                " q.* " & _
                                                " 	, SUM(ecs_bill_amt) OVER ()                     tot_ecs_bill_amt " & _
                                                " 	, SUM(carrier_payable_amt) OVER ()              tot_carrier_payable_amt " & _
                                                " 	, SUM(ecs_received_amt) OVER ()                 tot_ecs_received_amt " & _
                                                " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                                " , Count(*) OVER()                                   DetailCnt     " & _
                                        " FROM ( " & _
                                                " SELECT " & _
                                                        " brd.bil_rec_dtl_id " & _
                                                        " , brd.last_name " & _
                                                        " , brd.first_name " & _
                                                        " , brd.ecs_bill_amt " & _
                                                        " , brd.carrier_payable_amt " & _
                                                        " , brd.ecs_coverage " & _
                                                        " , brd.ecs_plan_type " & _
                                                        " , brd.ssn " & _
                                                        " , brd.bil_rec_chg_id " & _
                                                        " , (SELECT brcc.bil_rec_chg_code FROM bill_recon_change_codes brcc where brcc.bil_rec_chg_id = brd.bil_rec_chg_id)	bil_rec_chg_code " & _
                                                        " , brd.recon_comment recon_comment " & _
                                                        " , brd.ecs_cobra_flag " & _
                                                        " , brd.system_gen_flag " & _
                                                        " , brd.ecs_salary " & _
                                                        " , brd.ecs_benefit_volume " & _
                                                        " , brd.ecs_bill_type " & _
                                                        " , brd.ecs_bill_period_from " & _
                                                        " , brd.ecs_bill_period_upto " & _
                                                        " , brd.ecs_received_amt " & _
                                                        " , brd.user_record_action " & _
                                                        " , brd.user_action_status " & _
                                                        " , brd.bil_rec_hdr_id " & _
                                                " FROM " & _
                                                        " bill_reconciliation_details brd " & _
                                                " WHERE " & _
                                                        " bil_rec_hdr_id = :P_BIL_REC_HDR_ID " & _
                                                        l_sortExpressions & _
                                            " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " )r  WHERE rnum BETWEEN " & fromBilRecNo & " AND " & toBilRecNo

            con.Open()
            cmd = New OracleCommand(DetailQuery, con)
            cmd.Parameters.Add("P_BIL_REC_HDR_ID", OracleType.Number, 10).Value = IIf(BilRecHdrID = "", 0, BilRecHdrID)
            daDetails.SelectCommand = cmd
            daDetails.Fill(dsDetails)

            For Each drBilDet As DataRow In dsDetails.Tables(0).Rows
                l_DetailInfo = New ShowDetailInfo
                l_DetailInfo.bil_rec_dtl_id = drBilDet("bil_rec_dtl_id").ToString
                l_DetailInfo.last_name = drBilDet("last_name").ToString
                l_DetailInfo.first_name = drBilDet("first_name").ToString
                l_DetailInfo.ecs_bill_amt = String.Format("{0:n2}", drBilDet("ecs_bill_amt"))
                l_DetailInfo.tot_ecs_bill_amt = String.Format("{0:n2}", drBilDet("tot_ecs_bill_amt"))
                l_DetailInfo.carrier_payable_amt = String.Format("{0:n2}", drBilDet("carrier_payable_amt"))
                l_DetailInfo.tot_carrier_payable_amt = String.Format("{0:n2}", drBilDet("tot_carrier_payable_amt"))
                l_DetailInfo.ecs_coverage = drBilDet("ecs_coverage").ToString
                l_DetailInfo.ecs_plan_type = drBilDet("ecs_plan_type").ToString
                l_DetailInfo.ssn = drBilDet("ssn").ToString
                l_DetailInfo.bil_rec_chg_code = drBilDet("bil_rec_chg_code").ToString
                'If drBilDet("bil_rec_chg_code").ToString <> "" Then
                '    l_DetailInfo.bil_rec_chg_code = drBilDet("bil_rec_chg_code").ToString
                'Else
                '    l_DetailInfo.bil_rec_chg_code = " "
                'End If

                'If drBilDet("recon_comment").ToString <> "" Then
                '    l_DetailInfo.recon_comment = drBilDet("recon_comment").ToString
                'Else
                '    l_DetailInfo.recon_comment = " "
                'End If

                l_DetailInfo.recon_comment = drBilDet("recon_comment").ToString
                l_DetailInfo.ecs_cobra_flag = drBilDet("ecs_cobra_flag").ToString
                l_DetailInfo.system_gen_flag = drBilDet("system_gen_flag").ToString

                'If drBilDet("bil_rec_chg_id") Is DBNull.Value Then
                '    l_DetailInfo.bil_rec_chg_id = " "
                'Else
                '    l_DetailInfo.bil_rec_chg_id = drBilDet("bil_rec_chg_id")
                'End If
                l_DetailInfo.bil_rec_chg_id = drBilDet("bil_rec_chg_id").ToString
                l_DetailInfo.ecs_salary = String.Format("{0:n}", drBilDet("ecs_salary"))
                l_DetailInfo.ecs_benefit_volume = String.Format("{0:n}", drBilDet("ecs_benefit_volume"))

                If drBilDet("ecs_bill_type") Is DBNull.Value Then
                    l_DetailInfo.ecs_bill_type = " "
                Else
                    l_DetailInfo.ecs_bill_type = drBilDet("ecs_bill_type").ToString
                End If


                If drBilDet("ecs_bill_period_from") Is DBNull.Value Then
                    l_DetailInfo.ecs_bill_period_from = " "
                Else
                    l_DetailInfo.ecs_bill_period_from = Format(Convert.ToDateTime(drBilDet("ecs_bill_period_from").ToString), "MM-dd-yyyy")
                End If
                If drBilDet("ecs_bill_period_from") Is DBNull.Value Then
                    l_DetailInfo.ecs_bill_period_upto = " "
                Else
                    l_DetailInfo.ecs_bill_period_upto = Format(Convert.ToDateTime(drBilDet("ecs_bill_period_upto").ToString), "MM-dd-yyyy")
                End If

                l_DetailInfo.ecs_received_amt = String.Format("{0:n}", drBilDet("ecs_received_amt"))
                l_DetailInfo.tot_ecs_received_amt = String.Format("{0:n}", drBilDet("tot_ecs_received_amt"))
                l_DetailInfo.user_record_action = drBilDet("user_record_action").ToString
                l_DetailInfo.user_action_status = drBilDet("user_action_status").ToString
                l_DetailInfo.bil_rec_hdr_id = drBilDet("bil_rec_hdr_id")
                l_DetailInfo.currentPageIndex = currentPageIndex
                l_DetailInfo.RowCount = drBilDet("DetailCnt").ToString
                l_DetailInfo.ErrMsg = "SUCCESS"
                ShowDetailInfoList.Add(l_DetailInfo)
            Next

        Catch ex As Exception
            l_DetailInfo = New ShowDetailInfo
            l_DetailInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ShowDetailInfoList.Add(l_DetailInfo)
        Finally
            dsDetails.Clear()
            daDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ShowDetailInfoList
    End Function

    Public Class ShowDetailInfo
        Private _bil_rec_dtl_id As String
        Private _last_name As String
        Private _first_name As String
        Private _ecs_bill_amt As String
        Private _tot_ecs_bill_amt As String
        Private _errMsg As String
        Private _carrier_payable_amt As String
        Private _tot_carrier_payable_amt As String
        Private _ecs_coverage As String
        Private _ecs_plan_type As String
        Private _ssn As String
        Private _bil_rec_chg_id As String
        Private _bil_rec_chg_code As String
        Private _recon_comment As String
        Private _ecs_cobra_flag As String
        Private _system_gen_flag As String
        Private _ecs_salary As String
        Private _ecs_benefit_volume As String
        Private _ecs_bill_type As String
        Private _ecs_bill_period_from As String
        Private _ecs_bill_period_upto As String
        Private _ecs_received_amt As String
        Private _tot_ecs_received_amt As String
        Private _user_record_action As String
        Private _user_action_status As String
        Private _bil_rec_hdr_id As String
        Private _RowCount As Integer
        Private _currentPageIndex As String

        Public Property bil_rec_dtl_id() As String
            Get
                Return Me._bil_rec_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_dtl_id <> value Then
                    Me._bil_rec_dtl_id = value
                End If
            End Set
        End Property

        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property ecs_bill_amt() As String
            Get
                Return Me._ecs_bill_amt
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_amt <> value Then
                    Me._ecs_bill_amt = value
                End If
            End Set
        End Property

        Public Property tot_ecs_bill_amt() As String
            Get
                Return Me._tot_ecs_bill_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_ecs_bill_amt <> value Then
                    Me._tot_ecs_bill_amt = value
                End If
            End Set
        End Property

        Public Property carrier_payable_amt() As String
            Get
                Return Me._carrier_payable_amt
            End Get
            Set(ByVal value As String)
                If Me._carrier_payable_amt <> value Then
                    Me._carrier_payable_amt = value
                End If
            End Set
        End Property

        Public Property tot_carrier_payable_amt() As String
            Get
                Return Me._tot_carrier_payable_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_carrier_payable_amt <> value Then
                    Me._tot_carrier_payable_amt = value
                End If
            End Set
        End Property

        Public Property ecs_coverage() As String
            Get
                Return Me._ecs_coverage
            End Get
            Set(ByVal value As String)
                If Me._ecs_coverage <> value Then
                    Me._ecs_coverage = value
                End If
            End Set
        End Property

        Public Property ecs_plan_type() As String
            Get
                Return Me._ecs_plan_type
            End Get
            Set(ByVal value As String)
                If Me._ecs_plan_type <> value Then
                    Me._ecs_plan_type = value
                End If
            End Set
        End Property

        Public Property ssn() As String
            Get
                Return Me._ssn
            End Get
            Set(ByVal value As String)
                If Me._ssn <> value Then
                    Me._ssn = value
                End If
            End Set
        End Property

        Public Property bil_rec_chg_id() As String
            Get
                Return Me._bil_rec_chg_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_chg_id <> value Then
                    Me._bil_rec_chg_id = value
                End If
            End Set
        End Property

        Public Property bil_rec_chg_code() As String
            Get
                Return Me._bil_rec_chg_code
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_chg_code <> value Then
                    Me._bil_rec_chg_code = value
                End If
            End Set
        End Property

        Public Property recon_comment() As String
            Get
                Return Me._recon_comment
            End Get
            Set(ByVal value As String)
                If Me._recon_comment <> value Then
                    Me._recon_comment = value
                End If
            End Set
        End Property

        Public Property ecs_cobra_flag() As String
            Get
                Return Me._ecs_cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._ecs_cobra_flag <> value Then
                    Me._ecs_cobra_flag = value
                End If
            End Set
        End Property

        Public Property system_gen_flag() As String
            Get
                Return Me._system_gen_flag
            End Get
            Set(ByVal value As String)
                If Me._system_gen_flag <> value Then
                    Me._system_gen_flag = value
                End If
            End Set
        End Property

        Public Property ecs_salary() As String
            Get
                Return Me._ecs_salary
            End Get
            Set(ByVal value As String)
                If Me._ecs_salary <> value Then
                    Me._ecs_salary = value
                End If
            End Set
        End Property

        Public Property ecs_benefit_volume() As String
            Get
                Return Me._ecs_benefit_volume
            End Get
            Set(ByVal value As String)
                If Me._ecs_benefit_volume <> value Then
                    Me._ecs_benefit_volume = value
                End If
            End Set
        End Property

        Public Property ecs_bill_type() As String
            Get
                Return Me._ecs_bill_type
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_type <> value Then
                    Me._ecs_bill_type = value
                End If
            End Set
        End Property

        Public Property ecs_bill_period_from() As String
            Get
                Return Me._ecs_bill_period_from
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_period_from <> value Then
                    Me._ecs_bill_period_from = value
                End If
            End Set
        End Property

        Public Property ecs_bill_period_upto() As String
            Get
                Return Me._ecs_bill_period_upto
            End Get
            Set(ByVal value As String)
                If Me._ecs_bill_period_upto <> value Then
                    Me._ecs_bill_period_upto = value
                End If
            End Set
        End Property

        Public Property ecs_received_amt() As String
            Get
                Return Me._ecs_received_amt
            End Get
            Set(ByVal value As String)
                If Me._ecs_received_amt <> value Then
                    Me._ecs_received_amt = value
                End If
            End Set
        End Property

        Public Property tot_ecs_received_amt() As String
            Get
                Return Me._tot_ecs_received_amt
            End Get
            Set(ByVal value As String)
                If Me._tot_ecs_received_amt <> value Then
                    Me._tot_ecs_received_amt = value
                End If
            End Set
        End Property

        Public Property user_record_action() As String
            Get
                Return Me._user_record_action
            End Get
            Set(ByVal value As String)
                If Me._user_record_action <> value Then
                    Me._user_record_action = value
                End If
            End Set
        End Property

        Public Property user_action_status() As String
            Get
                Return Me._user_action_status
            End Get
            Set(ByVal value As String)
                If Me._user_action_status <> value Then
                    Me._user_action_status = value
                End If
            End Set
        End Property

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property currentPageIndex() As String
            Get
                Return Me._currentPageIndex
            End Get
            Set(ByVal value As String)
                If Me._currentPageIndex <> value Then
                    Me._currentPageIndex = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetHistory(ByVal BilRecHdrId As String) As System.Collections.Generic.IList(Of GetHistoryInfo)
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daHisDetails As New OracleDataAdapter
        Dim dsHisDetails As New DataSet
        Dim HistoryList As New System.Collections.Generic.List(Of GetHistoryInfo)
        Dim l_HisInfo As New GetHistoryInfo

        con.ConnectionString = l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_HisInfo = New GetHistoryInfo
            l_HisInfo.ErrMsg = "Session Expired"
            HistoryList.Add(l_HisInfo)
        End If

        Try
            Dim Query As String = " SELECT " & _
                                      " brhh.bil_rec_his_id " & _
                                      " ,TO_CHAR ( brhh.time_stamp, 'MM-DD-RRRR HH:MI:SS AM' )  time_stamp " & _
                                      " , brhh.status " & _
                                      " , brhh.created_by " & _
                                      " , brhh.bil_rec_hdr_id " & _
                                   " FROM " & _
                                       " bill_recon_hdr_histories    brhh " & _
                                    " WHERE " & _
                                        " brhh.bil_rec_hdr_id = :P_BIL_REC_HDR_ID " & _
                                     " ORDER BY brhh.time_stamp "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_BIL_REC_HDR_ID", OracleType.Number, 10).Value = BilRecHdrId
            daHisDetails.SelectCommand = cmd
            daHisDetails.Fill(dsHisDetails)

            For Each drHisDet As DataRow In dsHisDetails.Tables(0).Rows
                l_HisInfo = New GetHistoryInfo
                l_HisInfo.bil_rec_his_id = drHisDet("bil_rec_his_id").ToString
                l_HisInfo.time_stamp = drHisDet("time_stamp").ToString
                l_HisInfo.status = drHisDet("status").ToString
                l_HisInfo.created_by = drHisDet("created_by").ToString
                l_HisInfo.bil_rec_hdr_id = drHisDet("bil_rec_hdr_id").ToString
                l_HisInfo.ErrMsg = "SUCCESS"
                HistoryList.Add(l_HisInfo)
            Next
        Catch ex As Exception
            l_HisInfo = New GetHistoryInfo
            l_HisInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            HistoryList.Add(l_HisInfo)
        Finally
            dsHisDetails.Clear()
            daHisDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return HistoryList
    End Function

    Public Class GetHistoryInfo
        Private _bil_rec_his_id As String
        Private _time_stamp As String
        Private _status As String
        Private _created_by As String
        Private _bil_rec_hdr_id As String
        Private _ErrMsg As String

        Public Property bil_rec_his_id() As String
            Get
                Return Me._bil_rec_his_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_his_id <> value Then
                    Me._bil_rec_his_id = value
                End If
            End Set
        End Property

        Public Property time_stamp() As String
            Get
                Return Me._time_stamp
            End Get
            Set(ByVal value As String)
                If Me._time_stamp <> value Then
                    Me._time_stamp = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If

            End Set
        End Property

        Public Property created_by() As String
            Get
                Return Me._created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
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
    Public Shared Function SummaryDetails(ByVal BilRecHdrId As String) As System.Collections.Generic.IList(Of ShowSummaryDetailsInfo)
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim daSumDetails As New OracleDataAdapter
        Dim dsSumDetails As New DataSet
        Dim ShowSumDetailsInfoList As New System.Collections.Generic.List(Of ShowSummaryDetailsInfo)
        Dim l_ShowSumDetailsInfo As New ShowSummaryDetailsInfo
        Dim con As New OracleConnection
        con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ShowSumDetailsInfo = New ShowSummaryDetailsInfo
            l_ShowSumDetailsInfo.ErrMsg = "Session Expired"
            ShowSumDetailsInfoList.Add(l_ShowSumDetailsInfo)
        End If

        Try

            con.Open()

            Dim SumDetailsQuery As String = "SELECT " & _
                             " brsfv.fee_code " & _
                             " , TO_CHAR(brsfv.no_of_lives, 99999) no_of_lives " & _
                             " , TO_CHAR(brsfv.premium_amt, '99,999,999.99') premium_amt " & _
                             " , TO_CHAR(brsfv.premium_volume, '99,999,999.99') premium_volume " & _
                             " , CASE " & _
                                    "	WHEN NVL(brsfv.cr_dr_balance, 0) <= 0 THEN " & _
                                    " NULL " & _
                                    "	WHEN brsfv.cr_dr_balance > 0 THEN " & _
                                    " brsfv.cr_dr_balance " & _
                             " END  Charge " & _
                             " , CASE " & _
                                    "	WHEN NVL(brsfv.cr_dr_balance, 0) >= 0 THEN " & _
                                        " NULL " & _
                                    "	WHEN brsfv.cr_dr_balance < 0 THEN " & _
                                        " ABS (brsfv.cr_dr_balance) " & _
                             " END  Credit " & _
                             " , brsfv.bil_rec_hdr_id " & _
                    " From " & _
                            " bill_recon_fee_summary_view brsfv " & _
                    " WHERE " & _
                            " brsfv.bil_rec_hdr_id = :P_BILL_REC_HDR_ID " & _
                    " ORDER BY " & _
                            " brsfv.fee_code "


            cmd = New OracleCommand(SumDetailsQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_BILL_REC_HDR_ID", OracleType.Number).Value = BilRecHdrId

            daSumDetails.SelectCommand = cmd
            daSumDetails.Fill(dsSumDetails)

            For Each drSummaryDetails As DataRow In dsSumDetails.Tables(0).Rows
                l_ShowSumDetailsInfo = New ShowSummaryDetailsInfo
                l_ShowSumDetailsInfo.bil_rec_hdr_id = drSummaryDetails("bil_rec_hdr_id")
                l_ShowSumDetailsInfo.fee_code = drSummaryDetails("fee_code").ToString
                l_ShowSumDetailsInfo.no_of_lives = drSummaryDetails("no_of_lives").ToString
                l_ShowSumDetailsInfo.premium_volume = drSummaryDetails("premium_volume").ToString
                l_ShowSumDetailsInfo.Charge = drSummaryDetails("Charge").ToString
                l_ShowSumDetailsInfo.Credit = drSummaryDetails("Credit").ToString
                l_ShowSumDetailsInfo.premium_amt = drSummaryDetails("premium_amt").ToString
                l_ShowSumDetailsInfo.ErrMsg = "SUCCESS"
                ShowSumDetailsInfoList.Add(l_ShowSumDetailsInfo)
            Next

        Catch ex As Exception
            l_ShowSumDetailsInfo = New ShowSummaryDetailsInfo
            l_ShowSumDetailsInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ShowSumDetailsInfoList.Add(l_ShowSumDetailsInfo)
        Finally
            dsSumDetails.Clear()
            daSumDetails.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ShowSumDetailsInfoList
    End Function

    Public Class ShowSummaryDetailsInfo
        Private _bil_rec_hdr_id As String
        Private _fee_code As String
        Private _no_of_lives As String
        Private _premium_volume As String
        Private _Charge As String
        Private _Credit As String
        Private _premium_amt As String
        Private _errMsg As String

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property fee_code() As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property

        Public Property no_of_lives() As String
            Get
                Return Me._no_of_lives
            End Get
            Set(ByVal value As String)
                If Me._no_of_lives <> value Then
                    Me._no_of_lives = value
                End If
            End Set
        End Property

        Public Property premium_volume() As String
            Get
                Return Me._premium_volume
            End Get
            Set(ByVal value As String)
                If Me._premium_volume <> value Then
                    Me._premium_volume = value
                End If
            End Set
        End Property

        Public Property Charge() As String
            Get
                Return Me._Charge
            End Get
            Set(ByVal value As String)
                If Me._Charge <> value Then
                    Me._Charge = value
                End If
            End Set
        End Property

        Public Property Credit() As String
            Get
                Return Me._Credit
            End Get
            Set(ByVal value As String)
                If Me._Credit <> value Then
                    Me._Credit = value
                End If
            End Set
        End Property

        Public Property premium_amt() As String
            Get
                Return Me._premium_amt
            End Get
            Set(ByVal value As String)
                If Me._premium_amt <> value Then
                    Me._premium_amt = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function VolAgeGroup(ByVal BilRecHdrId As String) As System.Collections.Generic.IList(Of ShowVolAgeGroupInfo)
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim daVolAgeGrp As New OracleDataAdapter
        Dim dsVolAgeGrp As New DataSet
        Dim ShowVolAgeGrpInfoList As New System.Collections.Generic.List(Of ShowVolAgeGroupInfo)
        Dim l_ShowVolAgeGrpInfo As New ShowVolAgeGroupInfo
        Dim con As New OracleConnection
        con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ShowVolAgeGrpInfo = New ShowVolAgeGroupInfo
            l_ShowVolAgeGrpInfo.ErrMsg = "Session Expired"
            ShowVolAgeGrpInfoList.Add(l_ShowVolAgeGrpInfo)
        End If

        Try

            con.Open()

            Dim VolAgeGrpQuery As String = " SELECT " & _
                                            "   brfvav.age_group " & _
                                            "   , brfvav.fee_code " & _
                                            "   , TO_CHAR(brfvav.no_of_lives, '999999') no_of_lives " & _
                                            "   , TO_CHAR(brfvav.premium_amt, '9,999,999.99') premium_amt " & _
                                            "   , TO_CHAR(brfvav.premium_volume, '999,999,999.99') premium_volume " & _
                                            "   , brfvav.cr_dr_balance " & _
                                            "   , brfvav.bil_rec_hdr_id " & _
                                            " FROM " & _
                                            "   bill_recon_fee_vol_age_view brfvav " & _
                                            " WHERE " & _
                                            "   brfvav.bil_rec_hdr_id = :P_BILL_REC_HDR_ID " & _
                                            " ORDER BY " & _
                                            "   brfvav.age_group "


            cmd = New OracleCommand(VolAgeGrpQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_BILL_REC_HDR_ID", OracleType.Number).Value = BilRecHdrId

            daVolAgeGrp.SelectCommand = cmd
            daVolAgeGrp.Fill(dsVolAgeGrp)

            For Each drVolAgeGrp As DataRow In dsVolAgeGrp.Tables(0).Rows
                l_ShowVolAgeGrpInfo = New ShowVolAgeGroupInfo
                l_ShowVolAgeGrpInfo.bil_rec_hdr_id = drVolAgeGrp("bil_rec_hdr_id")
                l_ShowVolAgeGrpInfo.age_group = drVolAgeGrp("age_group")
                l_ShowVolAgeGrpInfo.fee_code = drVolAgeGrp("fee_code")
                l_ShowVolAgeGrpInfo.no_of_lives = drVolAgeGrp("no_of_lives")
                l_ShowVolAgeGrpInfo.premium_volume = drVolAgeGrp("premium_volume")
                l_ShowVolAgeGrpInfo.premium_amt = drVolAgeGrp("premium_amt")
                l_ShowVolAgeGrpInfo.ErrMsg = "SUCCESS"
                ShowVolAgeGrpInfoList.Add(l_ShowVolAgeGrpInfo)
            Next

        Catch ex As Exception
            l_ShowVolAgeGrpInfo = New ShowVolAgeGroupInfo
            l_ShowVolAgeGrpInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ShowVolAgeGrpInfoList.Add(l_ShowVolAgeGrpInfo)
        Finally
            dsVolAgeGrp.Clear()
            daVolAgeGrp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ShowVolAgeGrpInfoList
    End Function

    Public Class ShowVolAgeGroupInfo
        Private _bil_rec_hdr_id As String
        Private _age_group As String
        Private _fee_code As String
        Private _no_of_lives As String
        Private _premium_volume As String
        Private _premium_amt As String
        Private _errMsg As String

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property age_group() As String
            Get
                Return Me._age_group
            End Get
            Set(ByVal value As String)
                If Me._age_group <> value Then
                    Me._age_group = value
                End If
            End Set
        End Property

        Public Property fee_code() As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property

        Public Property no_of_lives() As String
            Get
                Return Me._no_of_lives
            End Get
            Set(ByVal value As String)
                If Me._no_of_lives <> value Then
                    Me._no_of_lives = value
                End If
            End Set
        End Property

        Public Property premium_volume() As String
            Get
                Return Me._premium_volume
            End Get
            Set(ByVal value As String)
                If Me._premium_volume <> value Then
                    Me._premium_volume = value
                End If
            End Set
        End Property

        Public Property premium_amt() As String
            Get
                Return Me._premium_amt
            End Get
            Set(ByVal value As String)
                If Me._premium_amt <> value Then
                    Me._premium_amt = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function DivisionBreakup(ByVal BilRecHdrId As String) As System.Collections.Generic.IList(Of ShowDivisionBreakupInfo)
        Dim Result As String = ""
        Dim l_sqlconnstr As New ConnString
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim daDivBreakup As New OracleDataAdapter
        Dim dsDivBreakup As New DataSet
        Dim ShowDivBreakupList As New System.Collections.Generic.List(Of ShowDivisionBreakupInfo)
        Dim l_ShowDivBreakupInfo As New ShowDivisionBreakupInfo
        Dim con As New OracleConnection
        con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ShowDivBreakupInfo = New ShowDivisionBreakupInfo
            l_ShowDivBreakupInfo.ErrMsg = "Session Expired"
            ShowDivBreakupList.Add(l_ShowDivBreakupInfo)
        End If

        Try

            con.Open()

            Dim VolAgeGrpQuery As String = " SELECT " & _
                                            " 	rep_loc_code  " & _
                                            "   , fee_code " & _
                                            "   , TO_CHAR(no_of_lives, '999999')    no_of_lives " & _
                                            " 	, TO_CHAR(premium_amt, '9,999,999.99') premium_amt " & _
                                            "	, TO_CHAR(premium_volume, '999,999,999.99') premium_volume " & _
                                            "	, cr_dr_balance " & _
                                            "	, bil_rec_hdr_id " & _
                                            " FROM " & _
                                            "	bill_recon_fee_div_summ_view " & _
                                            " WHERE " & _
                                            "	bil_rec_hdr_id = :P_BILL_REC_HDR_ID " & _
                                            " ORDER BY " & _
                                            "	rep_loc_code,fee_code "


            cmd = New OracleCommand(VolAgeGrpQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_BILL_REC_HDR_ID", OracleType.Number).Value = BilRecHdrId

            daDivBreakup.SelectCommand = cmd
            daDivBreakup.Fill(dsDivBreakup)

            For Each drDivBreakup As DataRow In dsDivBreakup.Tables(0).Rows
                l_ShowDivBreakupInfo = New ShowDivisionBreakupInfo
                l_ShowDivBreakupInfo.bil_rec_hdr_id = drDivBreakup("bil_rec_hdr_id")
                l_ShowDivBreakupInfo.rep_loc_code = drDivBreakup("rep_loc_code")
                l_ShowDivBreakupInfo.fee_code = drDivBreakup("fee_code")
                l_ShowDivBreakupInfo.no_of_lives = drDivBreakup("no_of_lives")
                l_ShowDivBreakupInfo.premium_volume = drDivBreakup("premium_volume")
                l_ShowDivBreakupInfo.premium_amt = drDivBreakup("premium_amt")
                l_ShowDivBreakupInfo.ErrMsg = "SUCCESS"
                ShowDivBreakupList.Add(l_ShowDivBreakupInfo)
            Next

        Catch ex As Exception
            l_ShowDivBreakupInfo = New ShowDivisionBreakupInfo
            l_ShowDivBreakupInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ShowDivBreakupList.Add(l_ShowDivBreakupInfo)
        Finally
            dsDivBreakup.Clear()
            daDivBreakup.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ShowDivBreakupList
    End Function

    Public Class ShowDivisionBreakupInfo
        Private _bil_rec_hdr_id As String
        Private _rep_loc_code As String
        Private _fee_code As String
        Private _no_of_lives As String
        Private _premium_volume As String
        Private _premium_amt As String
        Private _errMsg As String

        Public Property bil_rec_hdr_id() As String
            Get
                Return Me._bil_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_rec_hdr_id <> value Then
                    Me._bil_rec_hdr_id = value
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

        Public Property fee_code() As String
            Get
                Return Me._fee_code
            End Get
            Set(ByVal value As String)
                If Me._fee_code <> value Then
                    Me._fee_code = value
                End If
            End Set
        End Property

        Public Property no_of_lives() As String
            Get
                Return Me._no_of_lives
            End Get
            Set(ByVal value As String)
                If Me._no_of_lives <> value Then
                    Me._no_of_lives = value
                End If
            End Set
        End Property

        Public Property premium_volume() As String
            Get
                Return Me._premium_volume
            End Get
            Set(ByVal value As String)
                If Me._premium_volume <> value Then
                    Me._premium_volume = value
                End If
            End Set
        End Property

        Public Property premium_amt() As String
            Get
                Return Me._premium_amt
            End Get
            Set(ByVal value As String)
                If Me._premium_amt <> value Then
                    Me._premium_amt = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReconcileGroup(ByVal rcbAllStatus As String, ByVal pageIndex As String, ByVal pageSize As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ReconGroup)
        Dim conGrp As New OracleConnection
        Dim cmdGrp As New OracleCommand
        Dim daGrp As New OracleDataAdapter
        Dim dsGrp As New DataSet()
        Dim l_ConnStr As New ConnString
        Dim GrpList As New System.Collections.Generic.List(Of ReconGroup)
        Dim Group As New ReconGroup
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            Group = New ReconGroup
            Group.ErrMsg = "Session Expired"
            GrpList.Add(Group)
            Return GrpList
        End If

        conGrp.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next
        '' Added by Palani R for Querying option
        If rcbAllStatus = "All" Then
            whereCond = " brh.status IN ('NEW', 'RECONCILED')"
        Else
            whereCond = "  brh.status = '" & rcbAllStatus & "'"
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ", BillRecHdrID"
        Else
            l_sortExpressions = " ORDER BY Name, Carrier, ecs_bill_date, BillRecHdrID"
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conGrp.Open()
            query = "SELECT * FROM ( " & _
                                        " SELECT " & _
                                                " q.* " & _
                                                " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " & _
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                        " FROM ( " & _
                                                " SELECT " & _
                                                         " brh.bil_rec_hdr_id                               BillRecHdrID" & _
                                                         " , grp.grp_id                                     GrpID" & _
                                                         " , grp.name                                       Name" & _
                                                         " , TO_CHAR(brh.ecs_bill_date, 'mm-dd-yyyy')       ECSBillDate" & _
                                                         " , brh.ecs_bill_date " & _
                                                         " , brh.status                                     Status" & _
                                                         " , DECODE(audit_flag, 'Y','AUDITED','U/A')        AuditFlag" & _
                                                         " , TO_CHAR(brh.carrier_bill_date, 'mm-dd-yyyy')   CarBillDate" & _
                                                         " , brh.carrier_bill_num                           CarBillNum" & _
                                                         " , brh.carrier_billed_amt                         CarBillAmt" & _
                                                         " , grp.grp_num                                    GrpNum" & _
                                                         " , pty.pty_num                                    Carrier " & _
                                                         " , brh.carrier_pty_id                             CarPtyID" & _
                                                         " , brh.add_id                                     AddID" & _
                                                         " , brh.carrier_ref_number                         CarRefNo" & _
                                                         " , brh.audit_flag                                 AudFlag" & _
                                                         " , cpp.car_pay_id                                 CarPayID" & _
                                                         " , cpp.payable_amt_type                           PayAmtType" & _
                                                " FROM " & _
                                                        " bill_reconciliation_hdrs brh " & _
                                                        " JOIN groups grp ON (grp.grp_id = brh.grp_id) " & _
                                                        " JOIN parties pty ON (pty.pty_id = brh.carrier_pty_id)" & _
                                                        " JOIN carrier_premium_payments cpp ON (cpp.car_pay_id = brh.car_pay_id)" & _
                                                " WHERE " & _
                                                        whereCond & _
                                                        l_sortExpressions & _
                                            " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " )  WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdGrp = New OracleCommand(query, conGrp)
            daGrp.SelectCommand = cmdGrp
            daGrp.Fill(dsGrp)

            query = "SELECT COUNT(*) FROM ( " & _
                                      " SELECT " & _
                                              " q.* " & _
                                      " FROM ( " & _
                                              " SELECT " & _
                                                       " brh.bil_rec_hdr_id                               BillRecHdrID" & _
                                                       " , grp.grp_id                                     GrpID" & _
                                                       " , grp.name                                       Name" & _
                                                       " , TO_CHAR(brh.ecs_bill_date, 'MM-dd-yyyy')       ECSBillDate" & _
                                                       " , brh.ecs_bill_date " & _
                                                       " , brh.status                                     Status" & _
                                                       " , DECODE(audit_flag, 'Y','AUDITED','U/A')        AuditFlag" & _
                                                       " , TO_CHAR(brh.carrier_bill_date, 'MM-dd-yyyy')   CarBillDate" & _
                                                       " , brh.carrier_bill_num                           CarBillNum" & _
                                                       " , brh.carrier_billed_amt                         CarBillAmt" & _
                                                       " , grp.grp_num                                    GrpNum" & _
                                                       " , pty.pty_num                                    Carrier " & _
                                                       " , brh.carrier_pty_id                             CarPtyID" & _
                                                       " , brh.add_id                                     AddID" & _
                                                       " , brh.carrier_ref_number                         CarRefNo" & _
                                                       " , brh.audit_flag                                 AudFlag" & _
                                                       " , cpp.car_pay_id                                 CarPayID" & _
                                                       " , cpp.payable_amt_type                           PayAmtType" & _
                                              " FROM " & _
                                                      " bill_reconciliation_hdrs brh " & _
                                                      " JOIN groups grp ON (grp.grp_id = brh.grp_id) " & _
                                                      " JOIN parties pty ON (pty.pty_id = brh.carrier_pty_id)" & _
                                                      " JOIN carrier_premium_payments cpp ON (cpp.car_pay_id = brh.car_pay_id)" & _
                                              " WHERE " & _
                                                      whereCond & _
                                          " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                              " )  "
            cmdGrp = New OracleCommand(query, conGrp)
            Dim GrpCount As Integer = cmdGrp.ExecuteScalar

            For Each drGrp As DataRow In dsGrp.Tables(0).Rows
                Group = New ReconGroup
                Group.GrpNum = drGrp("GrpNum").ToString
                Group.Name = drGrp("Name").ToString
                Group.GrpID = drGrp("GrpID").ToString
                Group.ECSBillDate = drGrp("ECSBillDate").ToString
                Group.BillRecHdrID = drGrp("BillRecHdrID").ToString
                Group.Status = drGrp("Status").ToString
                Group.AuditFlag = drGrp("AuditFlag").ToString
                Group.CarBillDate = drGrp("CarBillDate").ToString
                Group.CarBillNum = drGrp("CarBillNum").ToString
                Group.CarBillAmt = drGrp("CarBillAmt").ToString
                Group.Carrier = drGrp("Carrier").ToString
                Group.CarPtyID = drGrp("CarPtyID").ToString
                Group.CarPayID = drGrp("CarPayID").ToString
                Group.CarRefNo = drGrp("CarRefNo").ToString
                Group.AudFlag = drGrp("AudFlag").ToString
                Group.PayAmtType = drGrp("PayAmtType").ToString
                Group.AddID = drGrp("AddID").ToString
                Group.RowCount = GrpCount
                Group.ErrMsg = "SUCCESS"
                GrpList.Add(Group)
            Next
        Catch ex As Exception
            Group = New ReconGroup
            Group.ErrMsg = ex.Message.ToString.Replace("""", "'")
            GrpList.Add(Group)
        Finally
            dsGrp.Clear()
            daGrp.Dispose()
            cmdGrp.Dispose()
            conGrp.Close()
        End Try

        Return GrpList

    End Function

    Public Class ReconGroup
        Private _GrpNum As String
        Private _ECSBillDate As String
        Private _Name As String
        Private _GrpID As String
        Private _BillRecHdrID As String
        Private _Status As String
        Private _AuditFlag As String
        Private _CarBillDate As String
        Private _CarBillNum As String
        Private _CarBillAmt As String
        Private _Carrier As String
        Private _CarPtyID As String
        Private _CarPayID As String
        Private _AddID As String
        Private _CarRefNo As String
        Private _AudFlag As String
        Private _PayAmtType As String
        Private _RowCount As Integer
        Private _errMsg As String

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

        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property

        Public Property ECSBillDate() As String
            Get
                Return Me._ECSBillDate
            End Get
            Set(ByVal value As String)
                If Me._ECSBillDate <> value Then
                    Me._ECSBillDate = value
                End If
            End Set
        End Property

        Public Property GrpID() As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property BillRecHdrID() As String
            Get
                Return Me._BillRecHdrID
            End Get
            Set(ByVal value As String)
                If Me._BillRecHdrID <> value Then
                    Me._BillRecHdrID = value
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

        Public Property AuditFlag() As String
            Get
                Return Me._AuditFlag
            End Get
            Set(ByVal value As String)
                If Me._AuditFlag <> value Then
                    Me._AuditFlag = value
                End If
            End Set
        End Property

        Public Property AudFlag() As String
            Get
                Return Me._AudFlag
            End Get
            Set(ByVal value As String)
                If Me._AudFlag <> value Then
                    Me._AudFlag = value
                End If
            End Set
        End Property

        Public Property CarBillDate() As String
            Get
                Return Me._CarBillDate
            End Get
            Set(ByVal value As String)
                If Me._CarBillDate <> value Then
                    Me._CarBillDate = value
                End If
            End Set
        End Property

        Public Property CarBillNum() As String
            Get
                Return Me._CarBillNum
            End Get
            Set(ByVal value As String)
                If Me._CarBillNum <> value Then
                    Me._CarBillNum = value
                End If
            End Set
        End Property

        Public Property CarBillAmt() As String
            Get
                Return Me._CarBillAmt
            End Get
            Set(ByVal value As String)
                If Me._CarBillAmt <> value Then
                    Me._CarBillAmt = value
                End If
            End Set
        End Property

        Public Property Carrier() As String
            Get
                Return Me._Carrier
            End Get
            Set(ByVal value As String)
                If Me._Carrier <> value Then
                    Me._Carrier = value
                End If
            End Set
        End Property

        Public Property CarRefNo() As String
            Get
                Return Me._CarRefNo
            End Get
            Set(ByVal value As String)
                If Me._CarRefNo <> value Then
                    Me._CarRefNo = value
                End If
            End Set
        End Property

        Public Property PayAmtType() As String
            Get
                Return Me._PayAmtType
            End Get
            Set(ByVal value As String)
                If Me._PayAmtType <> value Then
                    Me._PayAmtType = value
                End If
            End Set
        End Property

        Public Property CarPtyID() As String
            Get
                Return Me._CarPtyID
            End Get
            Set(ByVal value As String)
                If Me._CarPtyID <> value Then
                    Me._CarPtyID = value
                End If
            End Set
        End Property

        Public Property CarPayID() As String
            Get
                Return Me._CarPayID
            End Get
            Set(ByVal value As String)
                If Me._CarPayID <> value Then
                    Me._CarPayID = value
                End If
            End Set
        End Property

        Public Property AddID() As String
            Get
                Return Me._AddID
            End Get
            Set(ByVal value As String)
                If Me._AddID <> value Then
                    Me._AddID = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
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

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
