'================================================================================================================================
' Purpose : Creating Transactions for group 
' ---------------------------------------------------------
' Who                           When           What
''--------                    --------        -------
''Revathi.G                   04-Nov-15        Intial

''Vijaya Vaishnavi.J.M        10-Oct-16        Revisit

''Vijaya Vaishnavi.J.M        07-Dec-16        Changed PayrollDate should automatically get populated.

''Vijaya Vaishnavi.J.M        23-Jan-17        Changed EntityDataSource into ServerSide function for GroupPayrollHdr
''                                             and changed EntityDataSource into SqlDataSource for HdrHistory,TxnHistory.

'' Surya K                    08-Feb-19        Changed Payroll Date Column to show as descending Order in Find Groups RadWindow
''
'' Saranya R                  27-Mar-2020      Changed DataType from Varchar to Char for output parameter, double the size - ODAC Cloud Migration 12.2
'----------------------------------------------------------------------------------------------------------------------------------------
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Imports System.IO

Partial Class ASO_GroupPayrollTxn
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim cmd As New OracleCommand
    Dim GPTkey As String = ""
    Dim con As New OracleConnection


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If


        sdsASOTxns.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPayrollDate.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsTotals.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsStatus.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsGroupAsoServHdrHist.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAsoServTxnHist.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Page.IsPostBack = False Then
            hfGrpASOHdrId.Value = "0"
            setTotalAmountSelectCommand()
            rdfTotalAmount.Rebind()
            rcbGroup.Focus()
        End If

        ''wsBackstage is called for Attachment 
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    Protected Sub rcbPayrollDate_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)

        Dim l_Msg, l_payroll_date, l_edas_draft_date, l_pay_prov_draft_date, l_edas_fee_method, l_headcount_percent As OracleParameter

        If rcbPayrollDate.SelectedValue <> "" Then

            Try
                Dim SQuery As String = " DECLARE " & _
                                 " l_edas_fee_method           VARCHAR2(10); " & _
            " l_headcount_percentage      NUMBER  ; " & _
             " l_payroll_date		        VARCHAR2(10) ; " & _
             " l_edas_draft_date           VARCHAR2(10)  ;  " & _
             " l_pay_prov_draft_date       VARCHAR2(10)  ; " & _
             "    BEGIN " & _
             " /*--Validate */ " & _
            " aso_pkg.validate_aso_payroll(:P_ASO_PAY_SCH_ID) ; " & _
     " SELECT " & _
               "  edas_fee_method " & _
               "  , headcount_percentage " & _
                " , TO_CHAR (gaps.schedule_date,'MM-DD-YYYY')          payroll_date " & _
               "  , aso_pkg.get_edas_draft_date(:P_ASO_PAY_SCH_ID)     edas_draft_date " & _
                 "  , TO_CHAR (gaps.schedule_date -1 ,'MM-DD-YYYY')       pay_prov_draft_date  " & _
               "  INTO " & _
                     "   l_edas_fee_method " & _
                     "  , l_headcount_percentage " & _
                     "  , l_payroll_date  " & _
                     "  , l_edas_draft_date " & _
                    " , l_pay_prov_draft_date " & _
               "  FROM " & _
                   " group_aso_pay_schedules  gaps " & _
                   "  , group_aso_payrolls gap  " & _
                " WHERE " & _
                     " gaps.aso_pay_sch_id = :P_ASO_PAY_SCH_ID  " & _
                     " AND gaps.grp_aso_pay_id = gap.grp_aso_pay_id ; " & _
                        " IF l_edas_fee_method = 'HEADCOUNT' THEN  " & _
                      " l_headcount_percentage := NULL ;  " & _
                " END IF ;  " & _
                      " :P_PAYROLL_DATE := l_payroll_date;  " & _
                      " :P_EDAS_DRAFT := l_edas_draft_date;  " & _
                      " :P_PAY_DRAFT := l_pay_prov_draft_date;  " & _
                      " :P_EDAS_FEE_METHOD := l_edas_fee_method; " & _
                      " :P_HEADCOUNT_PERCENT := l_headcount_percentage; " & _
                      "	:P_MESSAGE := 'SUCCESS' ;  " & _
              "   EXCEPTION " & _
      " WHEN OTHERS THEN   " & _
       "	:P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
      "END ; "

                con.Open()
                cmd = New OracleCommand(SQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_ASO_PAY_SCH_ID", OracleType.Number, 10).Value = sender.SelectedValue

                l_payroll_date = New OracleParameter("P_PAYROLL_DATE", OracleType.Char, 20)
                l_payroll_date.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_payroll_date)
                l_edas_draft_date = New OracleParameter("P_EDAS_DRAFT", OracleType.Char, 20)
                l_edas_draft_date.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_edas_draft_date)
                l_pay_prov_draft_date = New OracleParameter("P_PAY_DRAFT", OracleType.Char, 20)
                l_pay_prov_draft_date.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_pay_prov_draft_date)
                l_edas_fee_method = New OracleParameter("P_EDAS_FEE_METHOD", OracleType.Char, 20)
                l_edas_fee_method.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_edas_fee_method)
                l_headcount_percent = New OracleParameter("P_HEADCOUNT_PERCENT", OracleType.Char, 20)
                l_headcount_percent.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_headcount_percent)
                l_Msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                l_Msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(l_Msg)
                cmd.ExecuteNonQuery()
                con.Close()
                l_Msg.Value = l_Msg.Value.ToString().Trim()
                l_pay_prov_draft_date.Value = l_pay_prov_draft_date.Value.ToString().Trim()
                l_edas_fee_method.Value = l_edas_fee_method.Value.ToString().Trim()
                If (l_edas_draft_date.Value.ToString() <> "") Then
                    l_edas_draft_date.Value = l_edas_draft_date.Value.ToString().Trim()
                End If

                If l_Msg.Value = "SUCCESS" Then

                    If l_pay_prov_draft_date.Value IsNot DBNull.Value Then
                        rdpPayDraftDate.SelectedDate = Format(Convert.ToDateTime(l_pay_prov_draft_date.Value), "MM-dd-yyyy")
                    Else
                        rdpPayDraftDate.Clear()
                    End If
                    rtbASOFeeMethod.Text = l_edas_fee_method.Value
                    If l_headcount_percent.Value IsNot DBNull.Value Then
                        rntbHeadCount.Text = l_headcount_percent.Value
                    Else
                        rntbHeadCount.Text = ""
                    End If
                    If rtbASOFeeMethod.Text = "HEADCOUNT" Then
                        lblHeadCount.Text = "HeadCount"
                        rntbHeadCount.MaxLength = 5
                        rntbHeadCount.NumberFormat.DecimalDigits = 0
                        rfvHeadCount.ErrorMessage = "<br>Please enter HeadCount"
                        rvHeadCount.MinimumValue = -9999
                        rvHeadCount.MaximumValue = 9999
                        rvHeadCount.Type = ValidationDataType.Currency
                        rvHeadCount.ErrorMessage = "<br>Field must be of form 9999"
                    Else
                        lblHeadCount.Text = "Percentage"
                        rntbHeadCount.Visible = True
                        rntbHeadCount.MaxLength = 7
                        rntbHeadCount.NumberFormat.DecimalDigits = 2
                        rfvHeadCount.ErrorMessage = "<br>Please enter Percentage"
                        rvHeadCount.MinimumValue = -999.99
                        rvHeadCount.MaximumValue = 999.99
                        rvHeadCount.Type = ValidationDataType.Currency
                        rvHeadCount.ErrorMessage = "<br>Field must be of form 999.99"
                    End If
                    If l_edas_draft_date.Value IsNot DBNull.Value Then
                        rdpASODraftDate.SelectedDate = Format(Convert.ToDateTime(l_edas_draft_date.Value), "MM-dd-yyyy")
                    Else
                        rdpASODraftDate.Clear()
                    End If
                    sender.text = Format(Convert.ToDateTime(l_payroll_date.Value), "MM-dd-yyyy")
                    rcbStatus.Enabled = True
                    rbInsert.Enabled = True
                    rbInsert.Text = "Save"
                    rbInsert.ToolTip = "Save"
                Else

                    ramGroupPayrollTxn.Alert(l_Msg.Value.ToString.Replace("""", "'"))
                    rbInsert.Enabled = False
                    sender.text = Format(Convert.ToDateTime(sender.text), "MM-dd-yyyy")

                End If
            Catch ex As Exception
                ramGroupPayrollTxn.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        Else
            rtbASOFeeMethod.Text = ""
            rntbHeadCount.Text = ""
            rtbCycle.Text = ""
            rdpASODraftDate.Clear()
            rdpPayDraftDate.Clear()
        End If
    End Sub

    Protected Sub rcbPayrollDate_OnItemsRequested(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxItemsRequestedEventArgs)
        Dim rcbPayrolldate As RadComboBox = TryCast(sender, RadComboBox)
        rcbPayrolldate.Items.Clear()
        sdsPayrollDate.SelectParameters("P_GRP_ID").DefaultValue = e.Context("GrpID")
        rcbPayrolldate.DataSourceID = sdsPayrollDate.ID
        rcbPayrolldate.DataBind()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal sortExpressions As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of GrpList)
        Dim conGrps As New OracleConnection
        Dim cmdGrps As New OracleCommand
        Dim daGrps As New OracleDataAdapter
        Dim dsGrps As New DataSet()
        Dim GrpList As New System.Collections.Generic.List(Of GrpList)
        Dim Grps As New GrpList
        Dim query As String = String.Empty
        Dim l_connstr As New ConnString

        conGrps.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "GRP_NUM ,  PAYROLL_DATE DESC ", sortExpressions)

        If HttpContext.Current.Session("username") Is Nothing Then
            Grps = New GrpList
            Grps.ErrMsg = "Session Expired"
            GrpList.Add(Grps)
            Return GrpList
        End If

        conGrps.Open()

        If filterExpression <> "" Then

            Try
                query = " SELECT " & _
                                    "  gash.grp_aso_hdr_id                      grp_aso_hdr_id " & _
                                    ", gash.grp_id                              grp_id " & _
                                    ", grp.name                                 name  " & _
                                    ", grp.grp_num                              grp_num  " & _
                                    ", gash.payroll_date                        payroll_date" & _
                                    ", gash.status                              status " & _
                                    ", gash.edas_fee_method                     edas_fee_method " & _
                                    ", gash.headcount_percentage                headcount_percentage " & _
                                    ", gash.edas_draft_date                     edas_draft_date " & _
                                    ", gash.pay_prov_draft_date                 pay_prov_draft_date " & _
                                    ", gash.description                         description " & _
                         " FROM " & _
                                    " group_aso_service_hdrs gash " & _
                                    " JOIN groups grp ON ( grp.grp_id = gash.grp_id) " & _
                         " WHERE 1=1 " &
                                    filterExpression.ToUpper() & _
                                    sortExpressions

                cmdGrps = New OracleCommand(query, conGrps)
                daGrps.SelectCommand = cmdGrps
                daGrps.Fill(dsGrps)

                For Each drGrps As DataRow In dsGrps.Tables(0).Rows
                    Grps = New GrpList
                    Grps.GRP_ASO_HDR_ID = drGrps("grp_aso_hdr_id").ToString
                    Grps.GRP_ID = drGrps("grp_id").ToString
                    Grps.NAME = drGrps("name").ToString
                    Grps.GRP_NUM = drGrps("grp_num").ToString

                    If drGrps("payroll_date").ToString <> "" Then
                        Grps.PAYROLL_DATE = Format(drGrps("payroll_date"), "dd-MMM-yy").ToUpper
                    End If

                    Grps.STATUS = drGrps("status").ToString
                    Grps.EDAS_FEE_METHOD = drGrps("edas_fee_method").ToString
                    Grps.HEADCOUNT_PERCENTAGE = drGrps("headcount_percentage").ToString
                    Grps.EDAS_DRAFT_DATE = drGrps("edas_draft_date").ToString
                    Grps.PAY_PROV_DRAFT_DATE = drGrps("pay_prov_draft_date").ToString
                    Grps.DESCRIPTION = drGrps("description").ToString
                    Grps.ErrMsg = "SUCCESS"
                    GrpList.Add(Grps)
                Next
            Catch ex As Exception
                Grps = New GrpList
                Grps.ErrMsg = ex.Message.Replace("""", "'")
                GrpList.Add(Grps)
            Finally
                dsGrps.Clear()
                daGrps.Dispose()
                cmdGrps.Dispose()
                conGrps.Close()
            End Try
        End If
        Return GrpList
    End Function

    Public Class GrpList
        Private _grp_aso_hdr_id As String
        Private _name As String
        Private _grp_num As String
        Private _grp_id As String
        Private _payroll_date As String
        Private _status As String
        Private _edas_fee_method As String
        Private _headcount_percentage As String
        Private _edas_draft_date As String
        Private _pay_prov_draft_date As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property GRP_ASO_HDR_ID As String
            Get
                Return Me._grp_aso_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._grp_aso_hdr_id <> value Then
                    Me._grp_aso_hdr_id = value
                End If
            End Set
        End Property

        Public Property GRP_ID As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property NAME As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property GRP_NUM As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property PAYROLL_DATE As String
            Get
                Return Me._payroll_date
            End Get
            Set(ByVal value As String)
                If Me._payroll_date <> value Then
                    Me._payroll_date = value
                End If
            End Set
        End Property

        Public Property STATUS As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property EDAS_FEE_METHOD As String
            Get
                Return Me._edas_fee_method
            End Get
            Set(ByVal value As String)
                If Me._edas_fee_method <> value Then
                    Me._edas_fee_method = value
                End If
            End Set
        End Property

        Public Property HEADCOUNT_PERCENTAGE As String
            Get
                Return Me._headcount_percentage
            End Get
            Set(ByVal value As String)
                If Me._headcount_percentage <> value Then
                    Me._headcount_percentage = value
                End If
            End Set
        End Property

        Public Property EDAS_DRAFT_DATE As String
            Get
                Return Me._edas_draft_date
            End Get
            Set(ByVal value As String)
                If Me._edas_draft_date <> value Then
                    Me._edas_draft_date = value
                End If
            End Set
        End Property

        Public Property PAY_PROV_DRAFT_DATE As String
            Get
                Return Me._pay_prov_draft_date
            End Get
            Set(ByVal value As String)
                If Me._pay_prov_draft_date <> value Then
                    Me._pay_prov_draft_date = value
                End If
            End Set
        End Property

        Public Property DESCRIPTION As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        Dim l_connStr As New ConnString
        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( grp.grp_num like '{0}' OR grp.name LIKE '{0}' ) ", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT " & _
                                "  grp.name              NAME " & _
                                ", grp.grp_num           GRP_NUM " & _
                                ", grp.grp_id            GRP_ID " & _
                    " FROM " & _
                               " groups grp " & _
                    " WHERE " & _
                                 EnterKeyCond &
                                " AND grp.grp_id IN (SELECT grp_id FROM group_aso_payrolls) " & _
                    " ORDER BY " & _
                                   " grp.name, grp.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daPayroll As New OracleDataAdapter(cmd)
            Dim dtPayroll As New DataTable()

            If HttpContext.Current.Session("username") Is Nothing Then
                itemData = New RadComboBoxItemData
                itemData.Text = "Session Expired"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray
                Return comboData
            End If
            Try
                con.Open()
                daPayroll.Fill(dtPayroll)
                For Each dtRow As DataRow In dtPayroll.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("NAME").ToString()
                    itemData.Value = dtRow("GRP_ID").ToString()
                    itemData.Attributes("NAME") = dtRow("NAME").ToString()
                    itemData.Attributes("GRP_NUM") = dtRow("GRP_NUM").ToString()
                    itemData.Attributes("GRP_ID") = dtRow("GRP_ID").ToString()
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
                cmd.Dispose()
                dtPayroll.Clear()
                daPayroll.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub btnGrpSelect_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnGrpSelect.Click
        AsoGrpDataBind()
        rgASOServices.Rebind()
        setTotalAmountSelectCommand()
        rdfTotalAmount.Rebind()
    End Sub

    Protected Sub rgASOServices_BatchEditCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridBatchEditingEventArgs) Handles rgASOServices.BatchEditCommand
        Dim l_TxnXML As String = ""
        Dim Txnmsg As OracleParameter
        Dim newValues As Hashtable
        Dim oldValues As Hashtable
        Dim rntbEditAmount As String
        Dim rcbIStatus As String
        Dim rtbRemarks As String
        Dim txn_id As String
        For Each command As GridBatchEditingCommand In e.Commands
            newValues = command.NewValues
            oldValues = command.OldValues
            rntbEditAmount = newValues("ServiceAmount").ToString()
            rcbIStatus = newValues("status").ToString()
            rtbRemarks = newValues("Remarks").ToString()
            txn_id = newValues("GRP_ASO_TXN_ID").ToString()
            If rntbEditAmount = "" Then
                rntbEditAmount = "0.00"
            End If

            l_TxnXML = String.Format("{0}<ASO_SERVICE><GRP_ASO_HDR_ID>{1}</GRP_ASO_HDR_ID><GRP_ASO_TXN_ID>{2}</GRP_ASO_TXN_ID><SERVICE_AMOUNT>{3}</SERVICE_AMOUNT><ASO_STATUS_CODE>{4}</ASO_STATUS_CODE><REMARKS>{5}</REMARKS> </ASO_SERVICE>", l_TxnXML, hfGrpASOHdrId.Value, txn_id, rntbEditAmount, rcbIStatus, rtbRemarks.ToUpper)

        Next

        l_TxnXML = String.Format("<ASO_SERVICES>{0}</ASO_SERVICES>", l_TxnXML)

        Try

            Dim AsoQuery As String = " DECLARE " & _
                                                    " l_approv_rec_cnt    NUMBER  :=  0 ; " & _
                                                    " l_aso_srv_sta_id   NUMBER ;" & _
                                     " BEGIN " & _
                                     "  FOR rec IN " & _
                                     "	( " & _
                                                    " SELECT " & _
                                                               "   TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/GRP_ASO_HDR_ID'))      grp_aso_hdr_id  " & _
                                                               " , TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/GRP_ASO_TXN_ID'))      grp_aso_txn_id " & _
                                                               " , TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/SERVICE_AMOUNT'))      service_amount " & _
                                                               " , TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/ASO_STATUS_CODE'))     aso_status_code " & _
                                                               " , TRIM(EXTRACTVALUE(VALUE(X), '/ASO_SERVICE/REMARKS'))			    remarks " & _
                                                     " FROM " & _
                                                                " TABLE(XMLSEQUENCE(XMLTYPE(:P_ASO_SER_XML).extract('/ASO_SERVICES/ASO_SERVICE'))) X " & _
                                    "	) " & _
                                    "	LOOP " & _
                                                 " SELECT " & _
                                                           "  aso_srv_sta_id " & _
                                                 " INTO   " & _
                                                            " l_aso_srv_sta_id " & _
                                                 " FROM " & _
                                                            " aso_service_status " & _
                                                 " WHERE " & _
                                                            " aso_status_code = rec.aso_status_code ; " & _
                                                 " IF l_approv_rec_cnt > 0 THEN " & _
                                                     "	/*	-- Update the status in hdrs */" & _
                                                     " UPDATE " & _
                                                            " group_aso_service_hdrs " & _
                                                     " SET  " & _
                                                            " status = 'IN-PROCESS'" & _
                                                     " WHERE " & _
                                                            " grp_aso_hdr_id = rec.grp_aso_hdr_id ;" & _
                                                 "END IF ;" & _
                                               " /*	-- Update the service_amount, remarks in txns */ " & _
                                                 " UPDATE " & _
                                                          " group_aso_service_txns " & _
                                                 " SET " & _
                                                          "   service_amount = rec.service_amount " & _
                                                          " , aso_srv_sta_id = l_aso_srv_sta_id " & _
                                                          " , remarks = rec.remarks " & _
                                                 " WHERE " & _
                                                          " grp_aso_txn_id = rec.grp_aso_txn_id ; " & _
                                      "	END LOOP ;" & _
                                                  " :P_MESSAGE := 'SUCCESS' ; " & _
                                 " EXCEPTION " & _
                                      "	WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'ERROR -' || SQLERRM ;" & _
                                            " ROLLBACK ;" & _
                                            " RETURN ;" & _
                                 "   END ; "

            con.Open()
            cmd = New OracleCommand(AsoQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ASO_SER_XML", OracleType.Clob).Value = l_TxnXML
            Txnmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            Txnmsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Txnmsg)

            cmd.ExecuteNonQuery()
            Txnmsg.Value = Txnmsg.Value.ToString().Trim()
            If Txnmsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(Txnmsg.Value.ToString.Replace("""", "'"))
                e.Canceled = True

            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.ToString.Replace("""", "'"))
            e.Canceled = True
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        rgASOServices.Rebind()
        AsoGrpDataBind()
        rgTxnHistory.Rebind()
        setTotalAmountSelectCommand()
        rdfTotalAmount.Rebind()
    End Sub

    Protected Sub rgASOServices_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgASOServices.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                GPTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GRP_ASO_TXN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            GPTkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgASOServices.AllowFilteringByColumn = True
            ClearFilterExpression(rgASOServices)
            rgASOServices.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgASOServices.AllowFilteringByColumn = False
            rgASOServices.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgASOServices)
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each FundCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf FundCol Is GridColumn Then
                Dim ProviderClmn As GridColumn = TryCast(FundCol, GridColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgASOServices_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgASOServices.ItemDataBound

        Dim cmdItem As GridCommandItem = DirectCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If rgASOServices.MasterTableView.Items.Count = 0 Then
            DirectCast(cmdItem.FindControl("lblASOServices"), Label).Visible = True
            DirectCast(cmdItem.FindControl("imgSaveCommChanges"), ImageButton).Style("display") = "none"
            DirectCast(cmdItem.FindControl("lbSaveCommChanges"), LinkButton).Style("display") = "none"
            DirectCast(cmdItem.FindControl("imgCommCancelChanges"), ImageButton).Style("display") = "none"
            DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style("display") = "none"
        ElseIf rgASOServices.MasterTableView.Items.Count <> 0 And rcbStatus.Text = "NEW" Then
            DirectCast(cmdItem.FindControl("lblASOServices"), Label).Visible = False
            DirectCast(cmdItem.FindControl("imgSaveCommChanges"), ImageButton).Style("display") = "inline"
            DirectCast(cmdItem.FindControl("lbSaveCommChanges"), LinkButton).Style("display") = "inline"
            DirectCast(cmdItem.FindControl("imgCommCancelChanges"), ImageButton).Style("display") = "inline"
            DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Style("display") = "inline"
        End If
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgASOAttachment As ImageButton = TryCast(dataitem.FindControl("imgASOAttachment"), ImageButton)
            imgASOAttachment.OnClientClick = String.Format("return imgASOAttachment_OnClientClick(this,'{0}');", e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub rgASOServices_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgASOServices.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgASOServices_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgASOServices.PreRender
        Dim cmdItem As GridCommandItem = DirectCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If GPTkey = "" Then
            If rgASOServices.MasterTableView.Items.Count <> 0 And rgASOServices.SelectedIndexes.Count = 0 And Not rgASOServices.MasterTableView.IsItemInserted And rgASOServices.EditIndexes.Count = 0 Then
                rgASOServices.MasterTableView.Items(0).Selected = True
                rgASOServices.SelectedIndexes.Add(0)
                setTotalAmountSelectCommand()
                rdfTotalAmount.Rebind()
            End If
        Else
            If rgASOServices.MasterTableView.FindItemByKeyValue("GRP_ASO_TXN_ID", Convert.ToDecimal(GPTkey)) IsNot Nothing Then
                rgASOServices.MasterTableView.FindItemByKeyValue("GRP_ASO_TXN_ID", Convert.ToDecimal(GPTkey)).Selected = True
                rgTxnHistory.Rebind()
            End If
        End If

        If rgASOServices.AllowFilteringByColumn Then
            TryCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgASOServices.AllowFilteringByColumn Then
            TryCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Aso_Payroll_Pkg(ByVal AsoHdrId As String)
        Dim cmdItem As GridCommandItem = DirectCast(rgASOServices.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        hfGrpASOHdrId.Value = AsoHdrId
        Try
            Dim l_Msg As OracleParameter
            Dim Query As String =
                    " BEGIN " & _
                         " aso_pkg.pop_aso_payroll(" & hfGrpASOHdrId.Value & ") ; " & _
                          "	:P_MESSAGE := 'SUCCESS' ;  " & _
                "   EXCEPTION " & _
                        " WHEN OTHERS THEN   " & _
                         "	:P_MESSAGE := 'ERROR - ' || SQLERRM ; " & _
                    " END ; "

            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = CommandType.Text
            l_Msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_Msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_Msg)
            cmd.ExecuteNonQuery()
            con.Close()
            l_Msg.Value = l_Msg.Value.ToString().Trim()
            If l_Msg.Value = "SUCCESS" Then
                rgASOServices.Rebind()
                rcbGroup.Enabled = False
                rcbPayrollDate.Enabled = False
                rtbCycle.ReadOnly = True
                rtbASOFeeMethod.ReadOnly = True
                rntbHeadCount.Enabled = True
                rtbDescription.Enabled = True
                rbInsert.Visible = False
                rbCancel.Visible = True
                rbUpdate.Visible = True
                AddNewRecordButton.Style("display") = "inline"
                rgASOServices.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.Click
            End If
        Catch ex As Exception
            ramGroupPayrollTxn.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Public Sub AddNewRecordButton_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        rgASOServices.Rebind()
    End Sub

    Protected Sub rbTxnHistory_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbTxnHistory.Click
        ClearFilterExpression(rgTxnHistory)
        rgTxnHistory.MasterTableView.FilterExpression = ""
        rgTxnHistory.DataSourceID = sdsAsoServTxnHist.ID
        rgTxnHistory.Rebind()
        rwTxnHistory.VisibleOnPageLoad = True
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgASOServices.MasterTableView.GetColumn("Service").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("Service").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServices.MasterTableView.GetColumn("ServiceAmount").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("ServiceAmount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgASOServices.MasterTableView.GetColumn("status").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServices.MasterTableView.GetColumn("Remarks").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("Remarks").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServices.MasterTableView.GetColumn("recipient").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("recipient").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServices.MasterTableView.GetColumn("Address").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("Address").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServices.MasterTableView.GetColumn("SchDays").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("SchDays").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgASOServices.MasterTableView.GetColumn("PaymentMethod").CurrentFilterValue = "" Then
            rgASOServices.MasterTableView.GetColumn("PaymentMethod").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgHistory.MasterTableView.GetColumn("TXN_DATETIME").CurrentFilterValue = "" Then
            rgHistory.MasterTableView.GetColumn("TXN_DATETIME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgHistory.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgHistory.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgHistory.MasterTableView.GetColumn("CREATED_BY").CurrentFilterValue = "" Then
            rgHistory.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTxnHistory.MasterTableView.GetColumn("TXN_DATETIME").CurrentFilterValue = "" Then
            rgTxnHistory.MasterTableView.GetColumn("TXN_DATETIME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTxnHistory.MasterTableView.GetColumn("ASO_STATUS_CODE").CurrentFilterValue = "" Then
            rgTxnHistory.MasterTableView.GetColumn("ASO_STATUS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTxnHistory.MasterTableView.GetColumn("CREATED_BY").CurrentFilterValue = "" Then
            rgTxnHistory.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgTxnHistory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTxnHistory.ItemCommand
        Dim cmdItem As GridCommandItem = DirectCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgTxnHistory.AllowFilteringByColumn = True
            ClearFilterExpression(rgTxnHistory)
            rgTxnHistory.Rebind()
            TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTxnHistory.AllowFilteringByColumn = False
            rgTxnHistory.Rebind()
            TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTxnHistory)
        End If

    End Sub

    Protected Sub rgTxnHistory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTxnHistory.PreRender
        If rgTxnHistory.MasterTableView.Items.Count > 0 Then
            rgTxnHistory.MasterTableView.Items(0).Selected = True
            rgTxnHistory.SelectedIndexes.Add(0)
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTxnHistory.AllowFilteringByColumn Then
                TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTxnHistory.AllowFilteringByColumn Then
                TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTxnHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgHistory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgHistory.ItemCommand
        Dim cmdItem As GridCommandItem = DirectCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgHistory.AllowFilteringByColumn = True
            ClearFilterExpression(rgHistory)
            rgHistory.Rebind()
            TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgHistory.AllowFilteringByColumn = False
            rgHistory.Rebind()
            TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgHistory)
        End If
    End Sub

    Protected Sub rgHistory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgHistory.PreRender
        If rgHistory.MasterTableView.Items.Count > 0 Then
            rgHistory.MasterTableView.Items(0).Selected = True
            rgHistory.SelectedIndexes.Add(0)
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgHistory.AllowFilteringByColumn Then
                TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgHistory.AllowFilteringByColumn Then
                TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgHistory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub btnHdrHistory_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnHdrHistory.Click
        ClearFilterExpression(rgHistory)
        rgHistory.MasterTableView.FilterExpression = ""
        rgHistory.DataSourceID = sdsGroupAsoServHdrHist.ID
        rgHistory.Rebind()
        rwHistory.VisibleOnPageLoad = True
    End Sub

    Private Sub setTotalAmountSelectCommand()
        Dim keyValues As String = ""
        Dim whereCont As String = ""
        If rgASOServices.MasterTableView.FilterExpression <> "" Then
            For Each rgASOServicesItem As GridDataItem In rgASOServices.MasterTableView.Items
                If keyValues = "" Then
                    keyValues = rgASOServicesItem.GetDataKeyValue("GRP_ASO_ID").ToString
                Else
                    keyValues = keyValues + ", " + rgASOServicesItem.GetDataKeyValue("GRP_ASO_ID").ToString
                End If
            Next
            whereCont = " AND gast.grp_aso_id IN ( " & keyValues & " ) "
        End If
        sdsTotals.SelectCommand = " SELECT " & _
                                            " TO_CHAR(NVL(aso_amount,0), '999,999.99')      aso_amount " & _
                                            " , TO_CHAR(NVL(pay_amount,0), '999,999.99')    pay_amount " & _
                                            " , TO_CHAR(NVL(TotalService,0), '999,999.99')  TotalService " & _
                                  " FROM " & _
                                            " (SELECT " & _
                                                " SUM(CASE " & _
                                                " WHEN gas.draft_by_edas = 'Y' THEN " & _
                                                " SUM(gast.service_amount) " & _
                                                " END )	aso_amount    " & _
                                                " , SUM( CASE " & _
                                                " WHEN gas.draft_by_payroll_provider = 'Y' THEN " & _
                                                " SUM(gast.service_amount) " & _
                                                " END ) pay_amount " & _
                                                " , SUM(gast.service_amount)  TotalService            " & _
                                            " FROM " & _
                                                " group_aso_services  gas " & _
                                                " JOIN group_aso_service_txns gast ON (gast.grp_aso_id = gas.grp_aso_id) " & _
                                            " WHERE " & _
                                                " gast.grp_aso_hdr_id = " & hfGrpASOHdrId.Value & _
                                                whereCont & _
                                            " GROUP BY " & _
                                                " gas.draft_by_edas " & _
                                                " , gas.draft_by_payroll_provider " & _
                                                " , gast.service_amount " & _
                                                "  , gast.grp_aso_id " & _
                                            "  ) "

    End Sub

    Protected Sub AsoGrpDataBind()
        Dim GrpAsoHdrId As String = ""
        Dim add_dtl As New DataTable

        If hfGRPID.Value <> "" Then
            Try
                Dim query As String = " SELECT " & _
                                        " gash.grp_aso_hdr_id                                           GRP_ASO_HDR_ID " & _
                                        " , gash.grp_id                                                 GRP_ID " & _
                                        " , gash.aso_pay_sch_id                                         ASO_PAY_SCH_ID " & _
                                        " , gash.status		                                            STATUS " & _
                                        " , gash.edas_fee_method	                                    EDAS_FEE_METHOD	" & _
                                        " , gash.headcount_percentage	                                HEADCOUNT_PERCENTAGE " & _
                                        " , gash.edas_draft_date	                                    EDAS_DRAFT_DATE	" & _
                                        " , gash.pay_prov_draft_date	                                PAY_PROV_DRAFT_DATE " & _
                                        " , gash.description		                                    DESCRIPTION " & _
                                        " , gash.remarks		                                        Remarks" & _
                                        " , g.name			                                            NAME " & _
                                        " , g.grp_num		                                            GRP_NUM " & _
                                        " , TRUNC(gaps.schedule_date)                                   PAYROLL_DATE " & _
                                        " ,  ct.cyc_typ_code		                                    CYCLE " & _
                                    " FROM " & _
                                        " group_aso_service_hdrs                                    gash" & _
                                        " JOIN groups 		                                        g       ON (g.grp_id = gash.grp_id)" & _
                                        " JOIN group_aso_pay_schedules	                            gaps    ON (gaps.aso_pay_sch_id = gash.aso_pay_sch_id)" & _
                                        " JOIN group_aso_payrolls                                   gap	    ON (gap.grp_aso_pay_id = gaps.grp_aso_pay_id )" & _
                                        " JOIN cycle_types		                                    ct	    ON (ct.cyc_typ_id = gap.cyc_typ_id)" & _
                                    " WHERE " & _
                                        " GRP_ASO_HDR_ID = " & hfGrpASOHdrId.Value
                con.Open()
                cmd = con.CreateCommand
                cmd.CommandText = query
                add_dtl.Rows.Clear()
                add_dtl.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)

                If add_dtl.Rows.Count > 0 Then

                    rcbGroup.Text = add_dtl.Rows(0)("NAME").ToString
                    rcbGroup.Enabled = False
                    rtbGroupNum.Text = add_dtl.Rows(0)("GRP_NUM").ToString
                    rcbPayrollDate.Enabled = False
                    rcbPayrollDate.Text = Format(add_dtl.Rows(0)("PAYROLL_DATE"), "MM-dd-yyyy")
                    rtbCycle.ReadOnly = True
                    rtbCycle.Text = add_dtl.Rows(0)("CYCLE").ToString
                    rcbStatus.Text = add_dtl.Rows(0)("STATUS").ToString
                    rtbASOFeeMethod.ReadOnly = True
                    rtbASOFeeMethod.Text = add_dtl.Rows(0)("EDAS_FEE_METHOD").ToString
                    If rtbASOFeeMethod.Text = "HEADCOUNT" Then
                        lblHeadCount.Text = "HeadCount"
                        rntbHeadCount.MaxLength = 5
                        rntbHeadCount.NumberFormat.DecimalDigits = 0
                        rfvHeadCount.ErrorMessage = "<br>Please enter HeadCount"
                        rvHeadCount.MinimumValue = -9999
                        rvHeadCount.MaximumValue = 9999
                        rvHeadCount.Type = ValidationDataType.Currency
                        rvHeadCount.ErrorMessage = "<br>Field must be of form 9999"
                    Else
                        lblHeadCount.Text = "Percentage"
                        rntbHeadCount.Visible = True
                        rntbHeadCount.MaxLength = 7
                        rntbHeadCount.NumberFormat.DecimalDigits = 2
                        rfvHeadCount.ErrorMessage = "<br>Please enter Percentage"
                        rvHeadCount.MinimumValue = -999.99
                        rvHeadCount.MaximumValue = 999.99
                        rvHeadCount.Type = ValidationDataType.Currency
                        rvHeadCount.ErrorMessage = "<br>Field must be of form 999.99"
                    End If
                    rntbHeadCount.Text = add_dtl.Rows(0)("HEADCOUNT_PERCENTAGE").ToString
                    rdpASODraftDate.SelectedDate = add_dtl.Rows(0)("EDAS_DRAFT_DATE").ToString
                    rdpPayDraftDate.SelectedDate = add_dtl.Rows(0)("PAY_PROV_DRAFT_DATE").ToString
                    rtbDescription.Text = add_dtl.Rows(0)("DESCRIPTION").ToString

                    If Not rcbStatus.Text = "NEW" Then
                        rcbStatus.Enabled = False
                        rntbHeadCount.Enabled = False
                        rtbDescription.Enabled = False
                        rbInsert.Enabled = False
                        rbCancel.Enabled = False
                        rbUpdate.Enabled = False
                        rgASOServices.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
                    ElseIf rcbStatus.Text = "NEW" Then
                        rcbStatus.Enabled = True
                        rntbHeadCount.Enabled = True
                        rtbDescription.Enabled = True
                        rbInsert.Visible = False
                        rbCancel.Enabled = True
                        rbUpdate.Visible = True
                        rbUpdate.Enabled = True
                        rgASOServices.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.Click
                    End If
                    AddNewRecordButton.Style("display") = "inline"

                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                add_dtl.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rbInsert_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbInsert.Click

        Dim l_GrpasohdrId As String = ""
        Dim l_grp_id As String = rcbGroup.SelectedValue
        Dim l_aso_pay_sch_id As String = rcbPayrollDate.SelectedValue
        Dim l_payrolldate As String = rcbPayrollDate.Text
        Dim l_status As String = rcbStatus.Text
        Dim l_headcount As String = rntbHeadCount.Text
        Dim l_description As String = rtbDescription.Text
        Dim l_edas_draft_date As String = rdpASODraftDate.SelectedDate
        Dim l_pay_prov_draft_date As String = rdpPayDraftDate.SelectedDate
        Dim l_edas_fee_method As String = rtbASOFeeMethod.Text
        Dim l_mode As String = "INSERT"
        Hdrs_Insert_Update(l_GrpasohdrId, l_grp_id, l_aso_pay_sch_id, l_payrolldate, l_status, l_headcount, l_description, l_edas_draft_date, l_pay_prov_draft_date, l_edas_fee_method, l_mode)
    End Sub

    Protected Sub Hdrs_Insert_Update(ByVal l_GrpasohdrId As String, ByVal l_grp_id As String, ByVal l_aso_pay_sch_id As String, ByVal l_payrolldate As String, ByVal l_status As String, ByVal l_headcount As String, ByVal l_description As String, ByVal l_edas_draft_date As String, ByVal l_pay_prov_draft_date As String, ByVal l_edas_fee_method As String, ByVal l_mode As String)
        Dim AsoHdrId, errMsg As New OracleParameter
        Dim Query As String = ""
        Try
            con.Open()
            Query = " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " &
                                " INSERT INTO " &
                                    " group_aso_service_hdrs " &
                                       " ( " &
                                       "  payroll_date " &
                                       " , status  " &
                                       " , grp_id  " &
                                       " , headcount_percentage " &
                                       " , description " &
                                       " , edas_draft_date " &
                                       " , pay_prov_draft_date " &
                                       " , edas_fee_method " &
                                       " , aso_pay_sch_id " &
                                       " ) " &
                                " VALUES " &
                                   "(" &
                                   " :P_PAYROLL_DATE " &
                                   "  , :P_STATUS " &
                                   "  , :P_GRP_ID " &
                                   "  , :P_HEADCOUNT_PERCENTAGE " &
                                   "  , :P_DESCRIPTION" &
                                   "  , :P_EDAS_DRAFT_DATE " &
                                   "  , :P_PAY_PROV_DRAFT_DATE " &
                                   "  , :P_EDAS_FEE_METHOD " &
                                   "  , :P_ASO_PAY_SCH_ID " &
                                   ")" &
                                " RETURNING grp_aso_hdr_id INTO :P_GRP_ASO_HDR_ID ; " &
                     " ELSIF :P_MODE = 'UPDATE' THEN " &
                          " UPDATE " &
                                " group_aso_service_hdrs " &
                          " SET " &
                                " payroll_date           = :P_PAYROLL_DATE " &
                                " , status               = :P_STATUS " &
                                " , headcount_percentage = :P_HEADCOUNT_PERCENTAGE " &
                                " , description          = :P_DESCRIPTION " &
                          " WHERE " &
                                " grp_aso_hdr_id = :P_GRP_ASO_HDR_ID ; " &
                     " END IF ; " &
                     " :P_MESSAGE  := 'SUCCESS' ;" &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                        " :P_MESSAGE := SQLERRM ; " &
                    " ROLLBACK ; " &
                " END ; "

            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            AsoHdrId = New OracleParameter("P_GRP_ASO_HDR_ID", OracleType.Char, 40)
            AsoHdrId.Direction = ParameterDirection.InputOutput

            If l_GrpasohdrId = "" Then
                AsoHdrId.Value = DBNull.Value
            Else
                AsoHdrId.Value = l_GrpasohdrId
            End If
            cmd.Parameters.Add(AsoHdrId)
            cmd.Parameters.Add("P_PAYROLL_DATE", OracleType.DateTime).Value = l_payrolldate
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = l_status
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = IIf(l_grp_id <> "", l_grp_id, DBNull.Value)
            cmd.Parameters.Add("P_HEADCOUNT_PERCENTAGE", OracleType.Number).Value = l_headcount
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 80).Value = l_description
            cmd.Parameters.Add("P_EDAS_DRAFT_DATE", OracleType.DateTime).Value = IIf(l_edas_draft_date <> "", l_edas_draft_date, DBNull.Value)
            cmd.Parameters.Add("P_PAY_PROV_DRAFT_DATE", OracleType.DateTime).Value = IIf(l_pay_prov_draft_date <> "", l_pay_prov_draft_date, DBNull.Value)
            cmd.Parameters.Add("P_EDAS_FEE_METHOD", OracleType.VarChar, 10).Value = l_edas_fee_method
            cmd.Parameters.Add("P_ASO_PAY_SCH_ID", OracleType.Number).Value = IIf(l_aso_pay_sch_id <> "", l_aso_pay_sch_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.InputOutput
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()

            AsoHdrId.Value = AsoHdrId.Value.ToString().Trim()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If l_mode = "INSERT" Then
            Aso_Payroll_Pkg(AsoHdrId.Value.ToString)
            If rcbStatus.Text <> "NEW" Then
                rcbStatus.Enabled = False
                rntbHeadCount.Enabled = False
                rtbDescription.Enabled = False
                rbInsert.Enabled = False
                rbCancel.Enabled = False
                rbUpdate.Enabled = False
            Else
                rcbStatus.Enabled = True
                rntbHeadCount.Enabled = True
                rtbDescription.Enabled = True
                rbInsert.Enabled = True
                rbCancel.Enabled = True
                rbUpdate.Enabled = True
            End If
        ElseIf l_mode = "UPDATE" Then
            If rcbStatus.Text <> "NEW" Then
                rcbStatus.Enabled = False
                rntbHeadCount.Enabled = False
                rtbDescription.Enabled = False
                rbInsert.Enabled = False
                rbCancel.Enabled = False
                rbUpdate.Enabled = False
            Else
                rcbStatus.Enabled = True
                rntbHeadCount.Enabled = True
                rtbDescription.Enabled = True
                rbInsert.Enabled = True
                rbCancel.Enabled = True
            End If
        End If
    End Sub

    Protected Sub rbUpdate_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUpdate.Click
        Dim l_grp_id As String = ""
        Dim l_aso_pay_sch_id As String = ""
        Dim l_edas_draft_date As String = ""
        Dim l_pay_prov_draft_date As String = ""
        Dim l_edas_fee_method As String = ""
        Dim l_GrpasohdrId As String = hfGrpASOHdrId.Value
        Dim l_payrolldate As String = rcbPayrollDate.Text
        Dim l_status As String = rcbStatus.Text
        Dim l_headcount As String = rntbHeadCount.Text
        Dim l_description As String = rtbDescription.Text
        Dim l_mode As String = "UPDATE"

        Hdrs_Insert_Update(l_GrpasohdrId, l_grp_id, l_aso_pay_sch_id, l_payrolldate, l_status, l_headcount, l_description, l_edas_draft_date, l_pay_prov_draft_date, l_edas_fee_method, l_mode)
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        If hfGrpASOHdrId.Value <> 0 Then
            AsoGrpDataBind()
        Else
            rcbGroup.Text = ""
            rcbGroup.SelectedValue = ""
            rtbGroupNum.Text = ""
            rcbPayrollDate.Text = ""
            rcbPayrollDate.SelectedValue = ""
            rtbCycle.Text = ""
            rcbStatus.Text = "NEW"
            rtbASOFeeMethod.Text = ""
            lblHeadCount.Text = "HeadCount"
            rntbHeadCount.Text = ""
            rdpASODraftDate.Clear()
            rdpPayDraftDate.Clear()
            rtbDescription.Text = ""
            rcbGroup.Focus()
            hfGRPID.Value = ""
            rbInsert.Enabled = True
        End If
    End Sub

    Protected Sub AddNewRecordButton_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles AddNewRecordButton.Click
        hfGRPID.Value = ""
        rcbGroup.Enabled = True
        rcbPayrollDate.Enabled = True
        rntbHeadCount.Enabled = True
        rtbDescription.Enabled = True

        rcbGroup.Focus()
        rcbGroup.Text = ""
        rcbGroup.SelectedValue = ""
        rtbGroupNum.Text = ""
        rcbPayrollDate.Text = ""
        rtbCycle.Text = ""
        rcbStatus.Enabled = True
        rcbStatus.Text = "NEW"
        rtbASOFeeMethod.Text = ""
        rntbHeadCount.Text = ""
        rdpASODraftDate.Clear()
        rdpPayDraftDate.Clear()
        rtbDescription.Text = ""
        AddNewRecordButton.Style("display") = "none"
        rbInsert.Visible = True
        rbInsert.Enabled = True
        rbCancel.Enabled = True
        rbInsert.Text = "Save"
        rbInsert.ToolTip = "Save"
        rbUpdate.Visible = False

        rgASOServices.Rebind()
        ClearFilterExpression(rgASOServices)
        hfGrpASOHdrId.Value = "0"
        setTotalAmountSelectCommand()
        rgASOServices.AllowFilteringByColumn = False
    End Sub
End Class
