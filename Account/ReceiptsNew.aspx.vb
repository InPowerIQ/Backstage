'=====================================================================================
'' Purpose : To enter, reverse, apply receipts.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              01-Sep-2015          Initial
''
''  Vijayalakshmi        02-Nov-2015          Added ToUpper in GetReceiptBatch and Page_unload event and Filter width changed 
''
''  Karthik              23-Nov-2015          Fixed alignment issue in apply tab, document number validation.
''
''  Karthik              17-Dec-2015          Query fix.
''
''  Karthik              21-Jan-2016          Fixed issue with combobox in batchedit grid, changed validateDocNum subroutine to call a function for validation.
''
''  Karthik              03-Jun-2016          Revisit, batch edit delete button exposed, Implemented apply all option.
''
''  Karthik              04-Oct-2016          Fixed issue while selecting open receipts, added a validation in rgOpenBills_OnRowSelecting function. 
''
''  Karthik              05-Oct-2016          sdsOpenBills query performance enhancement and related changes.
''
''  Karthik              24-Nov-2016          Fixed issue with printing receipt batch in view mode.
''
''  Karthik              26-Dec-2016          Implemented F3 option.
''
''  Karthik              13-Mar-2017          Implemented F4, F6 option.
''
''  Karthik              20-Mar-2017          Fixed combobox retaining old items, alignment issue in receipt batches tab.
''
''  Karthik              22-Mar-2017          Changed raddataform to table in apply tab.
''
''  Karthik              04-Apr-2017          Enabled keyboard navigation, paging in rgBillsToUnapp grid.
''
''  Karthik              10-Apr-2017          Implemented wildcard search on batch date, gl date.
''
''  Priyanka C.S.        03-May-2017          Added Amount TextBox in Query Receipts.
''
''  Priyanka C.S.        07-Feb-2018          Fixed the Applied Amount Validation issue.
''
''  Priyanka C.S.        21-Aug-2018          Changed logic with Doc Num Validation (considering only interface pty num for duplicate check).
''
''  Priyanka C.S. ,      29-Sep-2017          ClientSide Conversion. 
''  RajaGanapathy P ,
''  NandhiniDevi
''  
''  Divya S.R             13-Jun-2019         Added Multiselect option to Unapply in rgBillsToUnapp grid in Unapply Receipt tab.
''  , Meenakshi
''
''  Meenakshi             25-Jun-2019         Added open amount column in rgUnappRec and rgBillsToUnapp grid in Unapply Receipt tab.
''
''  Meenakshi             11-Jun-2019         Made rgOpenBills grid to bind simuntaneously when rgOpenReceipts grid binds.
''
''  Meenakshi             11-Jun-2019         Removed Filter starts with property from rcbGroups combobox.
''
''  Yohapriyadharshni     20-Aug-2019         Changed to apply the all bills for allocated receipts when apply all button clicked.
''
'' Thamarai Selvi E       02-Dec-2019          Rdf to trdx conversion and changed Report calling path via new webservice.
''
'' K. Jusmitha            02-Apr-2020         Cloud Migration - Changed Varchar as char with size 2000
''
'' Saranya A              17-Nov-2020         Fixed missing expression(Chrome) issue in GetOpenReceipts() for sortexpression
''
'' Sathesh Kumar K        02-Aug-2024         Updated the Bank Account in GetBankAccount Method
''
'==================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports System.Web.Services
Imports System.Data.OracleClient
Imports ReportsWS
Imports System.Data

Partial Class Account_ReceiptsNew
    Inherits System.Web.UI.Page
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))

        If Request("Context") = "View" Then
            rgReceipts.MasterTableView.EditMode = GridEditMode.InPlace
            rgReceipts.MasterTableView.GetColumn("DeleteReceiptHdr").Visible = False
            rbCancel.Visible = False
            rbInsert.Visible = False
            rbUpdate.Visible = False
            rbDelete.Visible = False

            rgOpenBills.MasterTableView.Columns(0).Display = False
            rntbSumAppAmt.Enabled = False
            rntbSumBilAmt.Enabled = False
            rntbSumOpenAmt.Enabled = False
            rbSaveBillApp.Visible = False
            rbApplyAll.Visible = False
            rbCancelBill.Visible = False
            rgBillDetails.MasterTableView.Columns(0).Display = False

            rgBillsToUnapp.MasterTableView.GetColumn("Sel").Display = False
            rbUnappBill.Visible = False
            TryCast(tblBillDetails.FindControl("tdSumBilAmt"), HtmlTableCell).Style.Add("padding-left", "91px")
            TryCast(tblReceiptsBatches.FindControl("ibAddReceipt"), ImageButton).Visible = False

            rbReverseRec.Visible = False
            rbReverseRec.Visible = False
            hfReqContext.Value = Request("Context")
            hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        End If
    End Sub

    ' --------------------------- Receipt Batches tab - begin-----------------------------------------------
    ' --------------------------- Bank Account Combobox ---------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBankAccount(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_ConnStr As New ConnString
        Dim matchString As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                         " ba.bnk_acc_id      bnk_acc_id" &
                         " ,ba.bnk_acc_code   bnk_acc_code" &
                         " ,ba.bnk_acc_num    bnk_acc_num" &
                         " ,ba.description    description" &
                " FROM " &
                         " bank_accounts ba " &
                " WHERE " &
                         " ba.bnk_acc_code IN ('MAIN','MAIN_CHASE') " &
                " ORDER BY " &
                         " ba.bnk_acc_code"

        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("bnk_acc_code").ToString()
                itemData.Value = dtRow("bnk_acc_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                itemData.Attributes("bnk_acc_num") = dtRow("bnk_acc_num").ToString()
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
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    '--------------------------- Find ReceiptsGrid --------------------------------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFindReceiptBatches(ByVal sortExpression As String, ByVal filterExpression As String, ByVal pageIndex As Int16, ByVal pageSize As Int16) As Generic.List(Of ReceiptBatches)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim RecBatList As New System.Collections.Generic.List(Of ReceiptBatches)
        Dim daReceiptBatches As New OracleDataAdapter
        Dim dsReceiptBatches As New DataSet
        Dim l_rec_batches As New ReceiptBatches
        Dim fromRecNo, toRecNo As Int16

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rec_batches = New ReceiptBatches
            l_rec_batches.ErrMsg = "Session Expired"
            RecBatList.Add(l_rec_batches)
            Return RecBatList
        End If

        If sortExpression = "" Then
            sortExpression = " rec_bch_date desc "
        End If
        If filterExpression = "" Then
            filterExpression = "rb.rec_bch_id=0"
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        sortExpression = sortExpression & ", rec_bch_id "

        Try
            query = " SELECT * FROM ( " &
                        " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER ( ORDER BY " & sortExpression & " ) rnum " &
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM ( " &
                            " SELECT " &
                                "  rb.rec_bch_date " &
                                " ,rb.rec_bch_id " &
                                " ,rb.description " &
                                " ,rb.gl_date " &
                            " FROM " &
                                " receipt_batches rb " &
                        " ) q WHERE 1 = 1 AND " & filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daReceiptBatches.SelectCommand = cmd
            daReceiptBatches.Fill(dsReceiptBatches)
            For Each drRecBatch As DataRow In dsReceiptBatches.Tables(0).Rows
                l_rec_batches = New ReceiptBatches
                l_rec_batches.RecBatID = drRecBatch("rec_bch_id").ToString
                l_rec_batches.description = drRecBatch("description").ToString
                l_rec_batches.BatchDate = Format(drRecBatch("rec_bch_date"), "MM-dd-yyyy").ToString
                l_rec_batches.glDate = Format(drRecBatch("gl_date"), "MM-dd-yyyy").ToString
                l_rec_batches.RowCount = drRecBatch("rows_count")
                l_rec_batches.ErrMsg = "SUCCESS"
                RecBatList.Add(l_rec_batches)
            Next
        Catch ex As Exception
            l_rec_batches = New ReceiptBatches
            l_rec_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RecBatList.Add(l_rec_batches)
        Finally
            daReceiptBatches.Dispose()
            dsReceiptBatches.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return RecBatList
    End Function
    Public Class ReceiptBatches
        Private _RecBatID As String
        Private _description As String
        Private _BatchDate As String
        Private _glDate As String
        Private _RowCount As Int32
        Private _ErrMsg As String
        Private _bnkaccid As String

        Public Property RecBatID As String
            Get
                Return Me._RecBatID
            End Get
            Set(ByVal value As String)
                If Me._RecBatID <> value Then
                    Me._RecBatID = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property glDate As String
            Get
                Return Me._glDate
            End Get
            Set(ByVal value As String)
                If Me._glDate <> value Then
                    Me._glDate = value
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
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property

        Public Property bnkaccid As String
            Get
                Return Me._bnkaccid
            End Get
            Set(ByVal value As String)
                If Me._bnkaccid <> value Then
                    Me._bnkaccid = value
                End If
            End Set
        End Property
    End Class

    '---------------------------- Receipts batch  ------------------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceiptBatches(ByVal recBatId As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim val_key As String = ""
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If


        Try
            con.Open()
            query = " SELECT " &
                                "  rb.rec_bch_date  recbatdate " &
                                " ,rb.rec_bch_id    recbatid " &
                                " ,rb.description   description " &
                                " ,rb.gl_date       gldate " &
                                " ,ba.bnk_acc_code  bnkacccode " &
                                " ,ba.description   bnkDesc " &
                                " ,ba.bnk_acc_id    bnkaccid " &
                                " , TO_CHAR(rb.rec_bch_date,'RRRRMM')       RR_REC_BCH_DATE " &
                                " ,(SELECT count(*) FROM receipt_hdrs rh WHERE rh.rec_bch_id= " & recBatId & "AND rh.exp_bch_id IS NOT NULL) exp_count " &
                    " FROM " &
                                " receipt_batches  rb " &
                                " JOIN bank_accounts ba ON (rb.bnk_acc_id = ba.bnk_acc_id) " &
                    " WHERE " &
                                " rec_bch_id = " & recBatId


            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                If dr("RR_REC_BCH_DATE") <> Format(Date.Today, "yyyy''MM") Then
                    val_key = "M"
                ElseIf dr("exp_count").ToString <> 0 Then
                    val_key = "E"
                Else
                    val_key = ""
                End If
                result = result + "|" + dr("recbatdate").ToString + "|" + dr("description").ToString + "|" + dr("gldate").ToString + "|" + dr("bnkacccode").ToString + "|" + dr("bnkDesc").ToString + "|" + dr("bnkaccid").ToString + "|" + val_key
                dr.Close()
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function


    '------------------------- ReceiptsBatchHdr Grid ---------------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceiptHdrs(ByVal recBatId As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BatchReceiptHdrs)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim BatchReceiptHdrs As New System.Collections.Generic.List(Of BatchReceiptHdrs)
        Dim l_batRecHdrs As New BatchReceiptHdrs
        Dim query As String = String.Empty, filterExpVal As String
        Dim l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim sortexpression As String

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        sortexpression = " ORDER BY " & If(sortExp = String.Empty, "q.REC_BCH_ID", sortExp)

        For Each expression As GridFilterExpression In filterExpression

            filterExpVal = wsBackStage.GetFilterExpression(expression)

            If filterExpVal <> "" Then

                If l_filterExp <> "" Then
                    l_filterExp = l_filterExp + " AND " + filterExpVal.ToUpper
                Else
                    l_filterExp = " AND " + filterExpVal
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                                   "  SELECT    q.*  " &
                                            "  , Count(*) OVER() RecRowCount  " &
                                            "  , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " &
                                       " FROM ( " &
                                            " SELECT " &
                                                " rhdr.ADVANCE_PAYMENT                      ADVANCE_PAYMENT " &
                                                " , grp.NAME                                NAME " &
                                                " , grp.GRP_NUM                             GRP_NUM " &
                                                " , rhdr.DOCUMENT_NUM                       DOCUMENT_NUM " &
                                                " , rhdr.PAYMENT_TYPE                       PAYMENT_TYPE " &
                                                " , rhdr.AMOUNT                             AMOUNT " &
                                                " , rl.REP_LOC_CODE                         REP_LOC_CODE " &
                                                " , rl.REP_LOC_ID                           REP_LOC_ID " &
                                                " , rhdr.MEMO                               MEMO " &
                                                " , rhdr.REC_HDR_ID                         REC_HDR_ID " &
                                                " , rhdr.REC_BCH_ID                         REC_BCH_ID " &
                                                " , TO_CHAR(rb.rec_bch_date,'RRRRMM')       REC_BCH_DATE " &
                                                " , rhdr.reversal_rec_hdr_id                REV_REC_HDR_ID" &
                                                " , rhdr.exp_bch_id                         EXP_BCH_ID" &
                                                " , rl.INTERFACE_PTY_NUM                    INTERFACE_PTY_NUM" &
                                                " , (SELECT count(*) FROM bill_applications WHERE rec_hdr_id = rhdr.rec_hdr_id) BILL_APP_COUNT " &
                                        " FROM " &
                                                " receipt_hdrs   rhdr " &
                                                " JOIN Reporting_locations rl   ON   (rl.rep_loc_id = rhdr.rep_loc_id) " &
                                                " JOIN Groups  		   grp  ON   (grp.Grp_id = rl.Grp_id) " &
                                                " JOIN receipt_batches rb   ON (rb.rec_bch_id = rhdr.rec_bch_id) " &
                                        " WHERE " &
                                                " rhdr.rec_bch_id = " & recBatId &
                                                ") q WHERE 1=1 " & l_filterExp.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drCommRecHdr As DataRow In ds.Tables(0).Rows
                l_batRecHdrs = New BatchReceiptHdrs
                l_batRecHdrs.ADVANCE_PAYMENT = drCommRecHdr("ADVANCE_PAYMENT").ToString
                l_batRecHdrs.NAME = drCommRecHdr("NAME").ToString
                l_batRecHdrs.GRP_NUM = drCommRecHdr("GRP_NUM").ToString
                l_batRecHdrs.DOCUMENT_NUM = drCommRecHdr("DOCUMENT_NUM").ToString
                l_batRecHdrs.PAYMENT_TYPE = drCommRecHdr("PAYMENT_TYPE").ToString
                l_batRecHdrs.AMOUNT = String.Format("{0:n2}", drCommRecHdr("AMOUNT"))
                l_batRecHdrs.REP_LOC_CODE = drCommRecHdr("REP_LOC_CODE").ToString
                l_batRecHdrs.MEMO = drCommRecHdr("MEMO").ToString
                If drCommRecHdr("MEMO").ToString <> "" Then
                    l_batRecHdrs.MEMO = drCommRecHdr("MEMO").ToString
                Else
                    l_batRecHdrs.MEMO = " "
                End If
                l_batRecHdrs.INTERFACE_PTY_NUM = drCommRecHdr("INTERFACE_PTY_NUM").ToString
                l_batRecHdrs.REC_HDR_ID = drCommRecHdr("REC_HDR_ID").ToString
                l_batRecHdrs.REP_LOC_ID = drCommRecHdr("REP_LOC_ID").ToString
                l_batRecHdrs.REC_BCH_ID = drCommRecHdr("REC_BCH_ID").ToString
                If drCommRecHdr("REC_BCH_DATE") <> Format(Date.Today, "yyyy''MM") Then
                    l_batRecHdrs.VAL_KEY = "M"
                ElseIf drCommRecHdr("REV_REC_HDR_ID").ToString <> "" Then
                    l_batRecHdrs.VAL_KEY = "R"
                ElseIf drCommRecHdr("EXP_BCH_ID").ToString <> "" Then
                    l_batRecHdrs.VAL_KEY = "E"
                ElseIf drCommRecHdr("BILL_APP_COUNT") <> 0 Then
                    l_batRecHdrs.VAL_KEY = "A"
                Else
                    l_batRecHdrs.VAL_KEY = ""
                End If
                l_batRecHdrs.RecRowCount = drCommRecHdr("RecRowCount").ToString
                l_batRecHdrs.ErrMsg = "SUCCESS"
                BatchReceiptHdrs.Add(l_batRecHdrs)
            Next

        Catch ex As Exception
            l_batRecHdrs = New BatchReceiptHdrs
            l_batRecHdrs.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BatchReceiptHdrs.Add(l_batRecHdrs)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BatchReceiptHdrs
    End Function

    Public Class BatchReceiptHdrs
        Private _ADVANCE_PAYMENT As String
        Private _NAME As String
        Private _GRP_NUM As String
        Private _DOCUMENT_NUM As String
        Private _PAYMENT_TYPE As String
        Private _AMOUNT As String
        Private _REP_LOC_CODE As String
        Private _REP_LOC_ID As String
        Private _MEMO As String
        Private _RowCount As Integer
        Private _ErrMsg As String
        Private _REC_HDR_ID As String
        Private _REC_BCH_ID As String
        Private _INTERFACE_PTY_NUM As String
        Private _VAL_KEY As String
        Private _RecRowCount As String
        Public Property RecRowCount As String
            Get
                Return _RecRowCount
            End Get
            Set(ByVal value As String)
                If Me._RecRowCount <> value Then
                    Me._RecRowCount = value
                End If
            End Set
        End Property
        Public Property ADVANCE_PAYMENT As String
            Get
                Return _ADVANCE_PAYMENT
            End Get
            Set(ByVal value As String)
                If Me._ADVANCE_PAYMENT <> value Then
                    Me._ADVANCE_PAYMENT = value
                End If
            End Set
        End Property

        Public Property NAME As String
            Get
                Return _NAME
            End Get
            Set(ByVal value As String)
                If Me._NAME <> value Then
                    Me._NAME = value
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

        Public Property DOCUMENT_NUM As String
            Get
                Return _DOCUMENT_NUM
            End Get
            Set(ByVal value As String)
                If Me._DOCUMENT_NUM <> value Then
                    Me._DOCUMENT_NUM = value
                End If
            End Set
        End Property

        Public Property PAYMENT_TYPE As String
            Get
                Return _PAYMENT_TYPE
            End Get
            Set(ByVal value As String)
                If Me._PAYMENT_TYPE <> value Then
                    Me._PAYMENT_TYPE = value
                End If
            End Set
        End Property

        Public Property AMOUNT As String
            Get
                Return _AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT <> value Then
                    Me._AMOUNT = value
                End If
            End Set
        End Property

        Public Property REP_LOC_CODE As String
            Get
                Return _REP_LOC_CODE
            End Get
            Set(ByVal value As String)
                If Me._REP_LOC_CODE <> value Then
                    Me._REP_LOC_CODE = value
                End If
            End Set
        End Property

        Public Property REP_LOC_ID As Int32
            Get
                Return _REP_LOC_ID
            End Get
            Set(ByVal value As Int32)
                If Me._REP_LOC_ID <> value Then
                    Me._REP_LOC_ID = value
                End If
            End Set
        End Property

        Public Property MEMO As String
            Get
                Return _MEMO
            End Get
            Set(ByVal value As String)
                If Me._MEMO <> value Then
                    Me._MEMO = value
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
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
        Public Property INTERFACE_PTY_NUM As String
            Get
                Return _INTERFACE_PTY_NUM
            End Get
            Set(ByVal value As String)
                If Me._INTERFACE_PTY_NUM <> value Then
                    Me._INTERFACE_PTY_NUM = value
                End If
            End Set
        End Property
        Public Property REC_HDR_ID As String
            Get
                Return _REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_HDR_ID <> value Then
                    Me._REC_HDR_ID = value
                End If
            End Set
        End Property

        Public Property REC_BCH_ID As String
            Get
                Return _REC_BCH_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_ID <> value Then
                    Me._REC_BCH_ID = value
                End If
            End Set
        End Property

        Public Property VAL_KEY As String
            Get
                Return _VAL_KEY
            End Get
            Set(ByVal value As String)
                If Me._VAL_KEY <> value Then
                    Me._VAL_KEY = value
                End If
            End Set
        End Property

    End Class

    '------------------------- Receipts batch Insert, Update --------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsReceiptsBatch(ByVal mode As String, ByVal recBatId As String, ByVal recBatDate As String, ByVal desc As String, ByVal GLDate As String, ByVal bankId As String, ByVal Status As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_bch_id As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " &
                            " INSERT INTO " &
                                " receipt_batches ( " &
                                    " rec_bch_date " &
                                    " ,description " &
                                    " , gl_date " &
                                    " , bnk_acc_id " &
                                    " , status " &
                                " ) " &
                            " VALUES ( " &
                                " :P_REC_BCH_DATE " &
                                " , :P_DESCRIPTION " &
                                " , :P_GL_DATE " &
                                " , :P_BNK_ACC_ID " &
                                " , :P_STATUS " &
                                " )  " &
                            " RETURNING " &
                                " rec_bch_id " &
                            " INTO " &
                                " :P_REC_BCH_ID ; " &
                                " :P_MESSAGE := 'SUCCESS' ;" &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                            " UPDATE " &
                                    " receipt_batches " &
                            " SET " &
                                    " rec_bch_date  = :P_REC_BCH_DATE " &
                                    " , description = :P_DESCRIPTION " &
                                    " , gl_date = :P_GL_DATE " &
                                    " , bnk_acc_id = :P_BNK_ACC_ID " &
                            " WHERE " &
                                    " rec_bch_id = :P_REC_BCH_ID ; " &
                        " ELSIF :P_MODE = 'DELETE' THEN " &
                            " DELETE FROM receipt_batches WHERE rec_bch_id = :P_REC_BCH_ID ; " &
                        " END IF ;  " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                     " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := 'PROBLEM IN MANAGING RECEIPT_BATCHES -' || SQLERRM; " &
                            " ROLLBACK; " &
                    " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_bch_id = New OracleParameter("P_REC_BCH_ID", OracleType.Number, 10)
            l_bch_id.Direction = ParameterDirection.InputOutput
            If recBatId = "" Then
                l_bch_id.Value = DBNull.Value
            Else
                l_bch_id.Value = recBatId
            End If
            cmd.Parameters.Add(l_bch_id)

            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(bankId = "", DBNull.Value, bankId)

            If recBatDate <> "" Then
                cmd.Parameters.Add("P_REC_BCH_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(recBatDate), "MM-dd-yyyy")
            Else
                cmd.Parameters.Add("P_REC_BCH_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            If GLDate <> "" Then
                cmd.Parameters.Add("P_GL_DATE", OracleType.DateTime).Value = Format(Convert.ToDateTime(GLDate), "MM-dd-yyyy")
            Else
                cmd.Parameters.Add("P_GL_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 80).Value = desc
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 20).Value = Status
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + l_bch_id.Value.ToString + "|" + mode
            Else
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Return "ERROR : " & ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    ''------------------------- validateDocNum ------------------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function validateDocNum(ByVal rec_hdr_id As String, ByVal rep_loc_id As String, ByVal doc_num As String, ByVal index As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim message As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired|" & index
        End If

        Try
            query = " BEGIN " &
                        " /* -- The document number should not be duplicated for a given */ " &
                        " /* -- interface party number (thru reporting location) */ " &
                        " IF rct_pkg.document_num_is_dup(:P_DOCUMENT_NUM, :P_REP_LOC_ID, :P_REC_HDR_ID) = ecs_pkg.const_true THEN " &
                        " /* --Message */ " &
                           " :P_MESSAGE := 'The check number can not be duplicated for this Location. Please suffix the number with ""-MM-DD-YYYY""' ;" &
                        " ELSE " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                        " END IF ; " &
                        " Exception " &
                            " WHEN OTHERS THEN " &
                                   " :P_MESSAGE := sqlerrm ; " &
                    " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DOCUMENT_NUM", OracleType.VarChar).Value = doc_num
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar).Value = rep_loc_id
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.VarChar).Value = rec_hdr_id
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()

            message.Value = message.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value
            End If

        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal + "|" + index
    End Function

    ''------------------------Insert,Update,Delete For Receipt Hdr -----------------------------------------------------

    <WebMethod(EnableSession:=True)>
    Public Shared Function InsReceiptBatchHdr(ByVal ReceiptsBatchHdrXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim flex_rct_Id As New OracleParameter
        Dim flex_rec_bch_id As New OracleParameter
        Dim query As String = ""
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim result As String = "SUCCESS|"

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
            Dim tempbuf As Byte() = encoding.GetBytes(ReceiptsBatchHdrXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " DECLARE " &
                     " l_err_point     NUMBER          := 0 ; " &
                                    " BEGIN " &
                                                " l_err_point := 1 ; " &
                                     " FOR rec IN ( " &
                                                " SELECT " &
                                                       " TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/MODE'))			       rec_mode " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/REC_HDR_ID'))          REC_HDR_ID " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/AMOUNT'))              AMOUNT " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/DOCUMENT_NUM'))        DOCUMENT_NUM " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/PAYMENT_TYPE'))        PAYMENT_TYPE " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/ADVANCE_PAYMENT'))     ADVANCE_PAYMENT " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/MEMO'))                MEMO " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/REP_LOC_ID'))          REP_LOC_ID " &
                                                       " , TRIM(EXTRACTVALUE(VALUE(X), 'REC_HDR/REC_BCH_ID'))          REC_BCH_ID " &
                                                  " FROM " &
                                                       " TABLE(XMLSEQUENCE(XMLTYPE(:P_REC_HDR_XML).EXTRACT('REC_BCH/REC_HDR'))) X " &
                                                " ) " &
                                     " LOOP " &
                                                " l_err_point := 2 ; " &
                                      " IF rec.rec_mode = 'INSERT' THEN " &
                                                " INSERT INTO " &
                                                        " receipt_hdrs ( " &
                                                                     " amount " &
                                                                     " , document_num " &
                                                                     " , payment_type " &
                                                                     " , advance_payment " &
                                                                     " , memo " &
                                                                     " , rep_loc_id " &
                                                                     " , rec_bch_id " &
                                                                    " ) " &
                                                        " VALUES ( " &
                                                                     " rec.amount " &
                                                                     " , rec.document_num " &
                                                                     " , rec.payment_type " &
                                                                     " , rec.advance_payment " &
                                                                     " , rec.memo  " &
                                                                     " , rec.rep_loc_id " &
                                                                     " , rec.rec_bch_id " &
                                                                    " ) ; " &
                                                " l_err_point := 3 ; " &
                                      " ELSIF rec.rec_mode = 'UPDATE' THEN " &
                                                " UPDATE " &
                                                         " receipt_hdrs " &
                                                " SET " &
                                                            " amount			    = rec.amount " &
                                                            " , document_num		= rec.document_num " &
                                                            " , payment_type		= rec.payment_type " &
                                                            " , advance_payment		= rec.advance_payment " &
                                                            " , memo			    = rec.memo " &
                                                            " , rep_loc_id			= rec.rep_loc_id " &
                                                            " , rec_bch_id			= rec.rec_bch_id " &
                                                " WHERE " &
                                                            " rec_hdr_id = rec.rec_hdr_id ; " &
                                                " l_err_point := 4 ; " &
                                     " ELSIF rec.rec_mode = 'DELETE' THEN " &
                                                " DELETE FROM receipt_hdrs WHERE rec_hdr_id = rec.rec_hdr_id ; " &
                                     " END IF ; " &
                                     " END LOOP ; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'ERROR' || l_err_point || 'IN SAVING RECEIPT HDRS - ' || SQLERRM ; " &
                                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_REC_HDR_XML", OracleType.Clob).Value = templob
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            result = ErrMsg.Value.ToString
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub

    ''---------------------------- Receipt Batches tab - End ------------------------------------------------

    ''===================Query Receipts Tab Code Starts======================''Done By- Rajaganapathy

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetQryReceipts(ByVal sortExpression As String, ByVal filterCond As String) As Generic.List(Of QryReceipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim QryRecList As New System.Collections.Generic.List(Of QryReceipts)
        Dim daQryRec As New OracleDataAdapter
        Dim dsQryRec As New DataSet
        Dim l_qry_rec As New QryReceipts

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_qry_rec = New QryReceipts
            l_qry_rec.ErrMsg = "Session Expired"
            QryRecList.Add(l_qry_rec)
            Return QryRecList
        End If

        If sortExpression = "" Then
            sortExpression = "rhv.grp_num, rhv.rep_loc_code, rhv.rec_bch_date desc"
        End If

        Try
            query = " SELECT " &
                              "   rhv.rec_hdr_id " &
                              " , rhv.document_num " &
                              " , rhv.grp_num " &
                              " , rhv.rep_loc_code " &
                              " , rhv.amount " &
                              " , rhv.rec_bch_date " &
                       " FROM " &
                              " receipt_hdrs_view rhv " &
                        " WHERE " & filterCond.ToUpper &
                        " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daQryRec.SelectCommand = cmd
            daQryRec.Fill(dsQryRec)
            For Each drQryRec As DataRow In dsQryRec.Tables(0).Rows
                l_qry_rec = New QryReceipts
                l_qry_rec.RecHdrId = drQryRec("rec_hdr_id").ToString
                l_qry_rec.DocumentNum = drQryRec("document_num").ToString
                l_qry_rec.Amount = String.Format("{0:n}", drQryRec("amount")).ToString
                l_qry_rec.RecBchDate = Format(drQryRec("rec_bch_date"), "MM-dd-yyyy").ToString
                l_qry_rec.GrpNum = drQryRec("grp_num").ToString
                l_qry_rec.Location = drQryRec("rep_loc_code").ToString
                l_qry_rec.ErrMsg = "SUCCESS"
                QryRecList.Add(l_qry_rec)
            Next
        Catch ex As Exception
            l_qry_rec = New QryReceipts
            l_qry_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QryRecList.Add(l_qry_rec)
        Finally
            daQryRec.Dispose()
            dsQryRec.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return QryRecList
    End Function

    Public Class QryReceipts
        Private _RecHdrId As String
        Private _GrpNum As String
        Private _DocumentNum As String
        Private _Location As String
        Private _Amount As String
        Private _RecBchDate As String
        Private _ErrMsg As String

        Public Property RecHdrId As String
            Get
                Return Me._RecHdrId
            End Get
            Set(ByVal value As String)
                If Me._RecHdrId <> value Then
                    Me._RecHdrId = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property DocumentNum As String
            Get
                Return _DocumentNum
            End Get
            Set(ByVal value As String)
                If Me._DocumentNum <> value Then
                    Me._DocumentNum = value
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

        Public Property RecBchDate As String
            Get
                Return Me._RecBchDate
            End Get
            Set(ByVal value As String)
                If Me._RecBchDate <> value Then
                    Me._RecBchDate = value
                End If
            End Set
        End Property

        Public Property Location As String
            Get
                Return Me._Location
            End Get
            Set(ByVal value As String)
                If Me._Location <> value Then
                    Me._Location = value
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
    Public Shared Function GetReverseRec(ByVal sortExpression As String, ByVal filterCond As String, ByVal context As String) As Generic.List(Of QryReceipt)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim QryRevRec As New System.Collections.Generic.List(Of QryReceipt)
        Dim daRevRec As New OracleDataAdapter
        Dim dsRevRec As New DataSet
        Dim l_rev_rec As New QryReceipt
        Dim whereCond As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rev_rec = New QryReceipt
            l_rev_rec.ErrMsg = "Session Expired"
            QryRevRec.Add(l_rev_rec)
            Return QryRevRec
        End If

        If sortExpression = "" Then
            sortExpression = "rb.rec_bch_date desc,g.grp_num,rh.document_num"
        End If
        If context = "reverse" Then
            whereCond = " AND rh.reversal_rec_hdr_id IS NULL " &
                        " AND EXISTS (select 1 from bill_applications ba where ba.rec_hdr_id=rh.rec_hdr_id and ba.exp_bch_id is not null) "
        Else
            whereCond = " AND rh.reversal_rec_hdr_id IS NULL " &
                       " AND EXISTS (select 1 from bill_applications ba where ba.rec_hdr_id=rh.rec_hdr_id and ba.exp_bch_id is not null) "
        End If
        Try
            query = " SELECT " &
                              "   rh.rec_hdr_id " &
                              " , rh.document_num " &
                              " , g.grp_num " &
                              " , rl.rep_loc_code " &
                              " , rh.amount " &
                              " , rb.rec_bch_date " &
                        " FROM " &
                              " receipt_hdrs rh " &
                              " JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id) " &
                              " JOIN reporting_locations rl ON(rl.rep_loc_id=rh.rep_loc_id) " &
                              " JOIN groups g ON(g.grp_id=rl.grp_id) " &
                        " WHERE " & filterCond.ToUpper & whereCond &
                        " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daRevRec.SelectCommand = cmd
            daRevRec.Fill(dsRevRec)
            For Each drQryRec As DataRow In dsRevRec.Tables(0).Rows
                l_rev_rec = New QryReceipt
                l_rev_rec.RecHdrId = drQryRec("rec_hdr_id").ToString
                l_rev_rec.DocumentNum = drQryRec("document_num").ToString
                l_rev_rec.Amount = String.Format("{0:n}", drQryRec("amount")).ToString
                l_rev_rec.RecBchDate = Format(drQryRec("rec_bch_date"), "MM-dd-yyyy").ToString
                l_rev_rec.GrpNum = drQryRec("grp_num").ToString
                l_rev_rec.Location = drQryRec("rep_loc_code").ToString
                l_rev_rec.ErrMsg = "SUCCESS"
                QryRevRec.Add(l_rev_rec)
            Next
        Catch ex As Exception
            l_rev_rec = New QryReceipt
            l_rev_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QryRevRec.Add(l_rev_rec)
        Finally
            daRevRec.Dispose()
            dsRevRec.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return QryRevRec
    End Function

    Public Class QryReceipt
        Private _RecHdrId As String
        Private _GrpNum As String
        Private _DocumentNum As String
        Private _Location As String
        Private _Amount As String
        Private _RecBchDate As String
        Private _ErrMsg As String

        Public Property RecHdrId As String
            Get
                Return Me._RecHdrId
            End Get
            Set(ByVal value As String)
                If Me._RecHdrId <> value Then
                    Me._RecHdrId = value
                End If
            End Set
        End Property

        Public Property GrpNum As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property DocumentNum As String
            Get
                Return _DocumentNum
            End Get
            Set(ByVal value As String)
                If Me._DocumentNum <> value Then
                    Me._DocumentNum = value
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

        Public Property RecBchDate As String
            Get
                Return Me._RecBchDate
            End Get
            Set(ByVal value As String)
                If Me._RecBchDate <> value Then
                    Me._RecBchDate = value
                End If
            End Set
        End Property

        Public Property Location As String
            Get
                Return Me._Location
            End Get
            Set(ByVal value As String)
                If Me._Location <> value Then
                    Me._Location = value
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
    Public Shared Function GetQueryReceipts(ByVal REC_HDR_ID As String) As System.Collections.Generic.IList(Of QueryReceipts)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim QueryReceipts As New System.Collections.Generic.List(Of QueryReceipts)
        Dim l_QueryReceipts As New QueryReceipts
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String = String.Empty

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_QueryReceipts = New QueryReceipts
            l_QueryReceipts.ErrMsg = "Session Expired"
            QueryReceipts.Add(l_QueryReceipts)
            Return QueryReceipts
        End If


        Try
            con.Open()
            query = " SELECT " &
                                 "  rhv.rec_hdr_id                                   REC_HDR_ID " &
                                 " , rhv.grp_num                                     GRP_NUM" &
                                 " , rhv.rep_loc_code                                REP_LOC_CODE" &
                                 " , rhv.document_num                                DOCUMENT_NUM" &
                                 " , rhv.amount                                      AMOUNT" &
                                 " , rhv.rec_bch_date                                REC_BCH_DATE" &
                                 " , rhv.rec_bch_gl_date                             REC_BCH_GL_DATE" &
                    " FROM " &
                                 " receipt_hdrs_view     rhv " &
                    " WHERE " &
                                 " rhv.rec_hdr_id = " & REC_HDR_ID

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_QueryReceipts = New QueryReceipts
                l_QueryReceipts.REC_HDR_ID = dr("REC_HDR_ID").ToString
                l_QueryReceipts.GRP_NUM = dr("GRP_NUM").ToString
                l_QueryReceipts.REP_LOC_CODE = dr("REP_LOC_CODE").ToString
                l_QueryReceipts.DOCUMENT_NUM = dr("DOCUMENT_NUM").ToString
                l_QueryReceipts.AMOUNT = String.Format("{0:n}", dr("AMOUNT")).ToString
                If dr("REC_BCH_DATE").ToString <> "" Then
                    l_QueryReceipts.REC_BCH_DATE = Format(dr("REC_BCH_DATE"), "MM-dd-yyyy").ToUpper
                End If
                If dr("REC_BCH_GL_DATE").ToString <> "" Then
                    l_QueryReceipts.REC_BCH_GL_DATE = Format(dr("REC_BCH_GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_QueryReceipts.ErrMsg = "SUCCESS"
                QueryReceipts.Add(l_QueryReceipts)
            Next

        Catch ex As Exception
            l_QueryReceipts = New QueryReceipts
            l_QueryReceipts.ErrMsg = ex.Message.ToString.Replace("""", "'")
            QueryReceipts.Add(l_QueryReceipts)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return QueryReceipts
    End Function

    Public Class QueryReceipts
        Private _REC_HDR_ID As String
        Private _GRP_NUM As String
        Private _REP_LOC_CODE As String
        Private _DOCUMENT_NUM As String
        Private _AMOUNT As String
        Private _REC_BCH_DATE As String
        Private _REC_BCH_GL_DATE As String
        Private _ErrMsg As String
        Public Property REC_HDR_ID As String
            Get
                Return Me._REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_HDR_ID <> value Then
                    Me._REC_HDR_ID = value
                End If
            End Set
        End Property
        Public Property GRP_NUM As String
            Get
                Return Me._GRP_NUM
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
        Public Property DOCUMENT_NUM As String
            Get
                Return Me._DOCUMENT_NUM
            End Get
            Set(ByVal value As String)
                If Me._DOCUMENT_NUM <> value Then
                    Me._DOCUMENT_NUM = value
                End If
            End Set
        End Property
        Public Property REC_BCH_DATE As String
            Get
                Return Me._REC_BCH_DATE
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_DATE <> value Then
                    Me._REC_BCH_DATE = value
                End If
            End Set
        End Property
        Public Property AMOUNT As String
            Get
                Return Me._AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT <> value Then
                    Me._AMOUNT = value
                End If
            End Set
        End Property

        Public Property REC_BCH_GL_DATE As String
            Get
                Return Me._REC_BCH_GL_DATE
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_GL_DATE <> value Then
                    Me._REC_BCH_GL_DATE = value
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
    Public Shared Function GetAppliedBills(ByVal REC_HDR_ID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, FilterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AppliedBills)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim AppliedBills As New System.Collections.Generic.List(Of AppliedBills)
        Dim l_AppliedBills As New AppliedBills
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim SortExpression As String
        Dim ErrMsg As New OracleParameter
        Dim filterExpressionVal As String

        Dim fromRecNo, toRecNo As Integer

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)


        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AppliedBills = New AppliedBills
            l_AppliedBills.ErrMsg = "Session Expired"
            AppliedBills.Add(l_AppliedBills)
            Return AppliedBills
        End If

        For Each expression As GridFilterExpression In FilterExplist
            If expression.FieldName = "BILL_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "BIL_PERIOD_START_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "BIL_PERIOD_END_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "GL_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next


        SortExpression = "ORDER BY " & If(sortExp = String.Empty, "BIL_PERIOD_START_DATE desc, BIL_PERIOD_END_DATE desc", sortExp)
        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                      " SELECT" &
                                              " q.* " &
                                                    "  , Count(*) OVER() AppRowCount  " &
                                                    "  , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                        "FROM (" &
                                                    "SELECT " &
                                                                " abv.bil_hdr_id                                     BIL_HDR_ID " &
                                                                " ,bh.bill_num                                       BILL_NUM" &
                                                                " ,bh.bill_date                                      BILL_DATE " &
                                                                " ,abv.applied_amount                                APPLIED_AMOUNT" &
                                                                " ,bh.bil_period_start_date                          BIL_PERIOD_START_DATE " &
                                                                " ,bh.bil_period_end_date                            BIL_PERIOD_END_DATE " &
                                                                " ,bh.gl_date                                        GL_DATE " &
                                                                " ,bt.bil_typ_code                                   BIL_TYP_CODE" &
                                                                " ,rct_pkg.bil_amt(abv.bil_hdr_id)                   BILL_AMOUNT " &
                                                        " FROM " &
                                                                " applied_bills_view  abv " &
                                                                " JOIN bill_hdrs bh ON(bh.bil_hdr_id=abv.bil_hdr_id) " &
                                                                " JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id) " &
                                                        " WHERE " &
                                                                " abv.rec_hdr_id = " & REC_HDR_ID &
                                                   ") q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                          " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo



            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_AppliedBills = New AppliedBills
                l_AppliedBills.BIL_HDR_ID = dr("BIL_HDR_ID").ToString
                l_AppliedBills.BILL_NUM = dr("BILL_NUM").ToString
                l_AppliedBills.BIL_TYP_CODE = dr("BIL_TYP_CODE").ToString

                If dr("BILL_DATE").ToString <> "" Then
                    l_AppliedBills.BILL_DATE = Format(dr("BILL_DATE"), "MM-dd-yyyy").ToUpper
                End If

                l_AppliedBills.BILL_AMOUNT = String.Format("{0:n}", dr("BILL_AMOUNT")).ToString
                l_AppliedBills.APPLIED_AMOUNT = String.Format("{0:n}", dr("APPLIED_AMOUNT")).ToString

                If dr("BIL_PERIOD_START_DATE").ToString <> "" Then
                    l_AppliedBills.BIL_PERIOD_START_DATE = Format(dr("BIL_PERIOD_START_DATE"), "MM-dd-yyyy").ToUpper
                End If
                If dr("BIL_PERIOD_END_DATE").ToString <> "" Then
                    l_AppliedBills.BIL_PERIOD_END_DATE = Format(dr("BIL_PERIOD_END_DATE"), "MM-dd-yyyy").ToUpper
                End If

                If dr("GL_DATE").ToString <> "" Then
                    l_AppliedBills.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_AppliedBills.AppRowCount = dr("AppRowCount").ToString
                l_AppliedBills.ErrMsg = "SUCCESS"
                AppliedBills.Add(l_AppliedBills)
            Next

        Catch ex As Exception
            l_AppliedBills = New AppliedBills
            l_AppliedBills.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AppliedBills.Add(l_AppliedBills)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AppliedBills
    End Function

    Public Class AppliedBills
        Private _BIL_HDR_ID As String
        Private _BILL_NUM As String
        Private _BIL_TYP_CODE As String
        Private _BILL_DATE As String
        Private _BILL_AMOUNT As String
        Private _APPLIED_AMOUNT As String
        Private _BIL_PERIOD_START_DATE As String
        Private _BIL_PERIOD_END_DATE As String
        Private _GL_DATE As String
        Private _AppRowCount As String
        Private _ErrMsg As String
        Public Property AppRowCount As String
            Get
                Return _AppRowCount
            End Get
            Set(ByVal value As String)
                If Me._AppRowCount <> value Then
                    Me._AppRowCount = value
                End If
            End Set
        End Property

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
        Public Property BILL_NUM As String
            Get
                Return Me._BILL_NUM
            End Get
            Set(ByVal value As String)
                If Me._BILL_NUM <> value Then
                    Me._BILL_NUM = value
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
        Public Property BILL_AMOUNT As String
            Get
                Return Me._BILL_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._BILL_AMOUNT <> value Then
                    Me._BILL_AMOUNT = value
                End If
            End Set
        End Property
        Public Property APPLIED_AMOUNT As String
            Get
                Return Me._APPLIED_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._APPLIED_AMOUNT <> value Then
                    Me._APPLIED_AMOUNT = value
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
    Public Shared Function GetBillReceipts(ByVal BIL_HDR_ID As String, ByVal REC_HDR_ID As String) As System.Collections.Generic.IList(Of BillReceipts)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim BillReceipts As New System.Collections.Generic.List(Of BillReceipts)
        Dim l_BillReceipts As New BillReceipts
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String = String.Empty

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillReceipts = New BillReceipts
            l_BillReceipts.ErrMsg = "Session Expired"
            BillReceipts.Add(l_BillReceipts)
            Return BillReceipts
        End If


        Try
            con.Open()
            query = " SELECT " &
                               "   abdv.gl_date                                   GL_DATE " &
                               " , abdv.applied_amount                            APPLIED_AMOUNT" &
                               " , abdv.bil_hdr_id                                BIL_HDR_ID" &
                               " , abdv.rec_hdr_id                                REC_HDR_ID" &
                      " FROM " &
                               " app_bills_rct_dt_view  abdv " &
                      " WHERE " &
                               " abdv.rec_hdr_id= " & REC_HDR_ID &
                               " AND abdv.bil_hdr_id= " & BIL_HDR_ID &
                      " ORDER BY " &
                               " abdv.gl_date "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_BillReceipts = New BillReceipts
                l_BillReceipts.REC_HDR_ID = dr("REC_HDR_ID").ToString
                l_BillReceipts.BIL_HDR_ID = dr("BIL_HDR_ID").ToString
                If dr("GL_DATE").ToString <> "" Then
                    l_BillReceipts.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_BillReceipts.APPLIED_AMOUNT = String.Format("{0:n}", dr("APPLIED_AMOUNT")).ToString

                l_BillReceipts.ErrMsg = "SUCCESS"
                BillReceipts.Add(l_BillReceipts)
            Next

        Catch ex As Exception
            l_BillReceipts = New BillReceipts
            l_BillReceipts.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillReceipts.Add(l_BillReceipts)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return BillReceipts
    End Function

    Public Class BillReceipts
        Private _REC_HDR_ID As String
        Private _BIL_HDR_ID As String
        Private _GL_DATE As String
        Private _APPLIED_AMOUNT As String
        Private _ErrMsg As String
        Public Property REC_HDR_ID As String
            Get
                Return Me._REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_HDR_ID <> value Then
                    Me._REC_HDR_ID = value
                End If
            End Set
        End Property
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
        Public Property APPLIED_AMOUNT As String
            Get
                Return Me._APPLIED_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._APPLIED_AMOUNT <> value Then
                    Me._APPLIED_AMOUNT = value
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

    ''================================Query Receipts Tab Code Ends===============''

    ''================================Query Bills Tab Code Starts================''Done By- Rajaganapathy


    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppliedReceipts(ByVal BIL_HDR_ID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal FilterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AppliedReceipts)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim AppliedReceipts As New System.Collections.Generic.List(Of AppliedReceipts)
        Dim l_AppliedReceipts As New AppliedReceipts
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim SortExpression As String
        Dim ErrMsg As New OracleParameter
        Dim filterExpressionVal As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AppliedReceipts = New AppliedReceipts
            l_AppliedReceipts.ErrMsg = "Session Expired"
            AppliedReceipts.Add(l_AppliedReceipts)
            Return AppliedReceipts
        End If

        For Each expression As GridFilterExpression In FilterExplist
            If expression.FieldName = "REC_BCH_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "GL_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        SortExpression = "ORDER BY " & If(sortExp = String.Empty, "REC_BCH_DATE asc, GL_DATE asc", sortExp)
        Try
            con.Open()
            query = " SELECT" &
                                " q.* " &
                                        "FROM (" &
                                                " SELECT" &
                                                            "  abv.rec_hdr_id               REC_HDR_ID" &
                                                            " ,abv.bil_hdr_id               BIL_HDR_ID " &
                                                            " ,abv.applied_amount           APPLIED_AMOUNT" &
                                                            " ,rh.document_num              DOCUMENT_NUM" &
                                                            " ,rb.rec_bch_date              REC_BCH_DATE" &
                                                            " ,NVL(rh.amount,0)             AMOUNT " &
                                                            " ,rb.gl_date                   GL_DATE " &
                                                            " ,rh.payment_type              PAYMENT_TYPE" &
                                                 " FROM " &
                                                            " applied_bills_view  abv " &
                                                            " JOIN receipt_hdrs rh ON(rh.rec_hdr_id=abv.rec_hdr_id) " &
                                                            " JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id) " &
                                                 " WHERE " &
                                                            " abv.bil_hdr_id=" & BIL_HDR_ID &
                                               ") q WHERE  1 = 1 " & l_filterExpression.ToUpper & SortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_AppliedReceipts = New AppliedReceipts
                l_AppliedReceipts.REC_HDR_ID = dr("REC_HDR_ID").ToString
                l_AppliedReceipts.BIL_HDR_ID = dr("BIL_HDR_ID").ToString
                l_AppliedReceipts.APPLIED_AMOUNT = String.Format("{0:n}", dr("APPLIED_AMOUNT")).ToString
                l_AppliedReceipts.DOCUMENT_NUM = dr("DOCUMENT_NUM").ToString

                If dr("REC_BCH_DATE").ToString <> "" Then
                    l_AppliedReceipts.REC_BCH_DATE = Format(dr("REC_BCH_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_AppliedReceipts.AMOUNT = String.Format("{0:n}", dr("AMOUNT")).ToString

                If dr("GL_DATE").ToString <> "" Then
                    l_AppliedReceipts.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_AppliedReceipts.PAYMENT_TYPE = dr("PAYMENT_TYPE").ToString
                l_AppliedReceipts.ErrMsg = "SUCCESS"
                AppliedReceipts.Add(l_AppliedReceipts)
            Next

        Catch ex As Exception
            l_AppliedReceipts = New AppliedReceipts
            l_AppliedReceipts.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AppliedReceipts.Add(l_AppliedReceipts)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return AppliedReceipts
    End Function

    Public Class AppliedReceipts
        Private _REC_HDR_ID As String
        Private _BIL_HDR_ID As String
        Private _APPLIED_AMOUNT As String
        Private _DOCUMENT_NUM As String
        Private _REC_BCH_DATE As String
        Private _AMOUNT As String
        Private _GL_DATE As String
        Private _PAYMENT_TYPE As String
        Private _ErrMsg As String
        Public Property REC_HDR_ID As String
            Get
                Return Me._REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_HDR_ID <> value Then
                    Me._REC_HDR_ID = value
                End If
            End Set
        End Property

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
        Public Property APPLIED_AMOUNT As String
            Get
                Return Me._APPLIED_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._APPLIED_AMOUNT <> value Then
                    Me._APPLIED_AMOUNT = value
                End If
            End Set
        End Property

        Public Property DOCUMENT_NUM As String
            Get
                Return Me._DOCUMENT_NUM
            End Get
            Set(ByVal value As String)
                If Me._DOCUMENT_NUM <> value Then
                    Me._DOCUMENT_NUM = value
                End If
            End Set
        End Property

        Public Property REC_BCH_DATE As String
            Get
                Return Me._REC_BCH_DATE
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_DATE <> value Then
                    Me._REC_BCH_DATE = value
                End If
            End Set
        End Property

        Public Property AMOUNT As String
            Get
                Return Me._AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT <> value Then
                    Me._AMOUNT = value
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


        Public Property PAYMENT_TYPE As String
            Get
                Return Me._PAYMENT_TYPE
            End Get
            Set(ByVal value As String)
                If Me._PAYMENT_TYPE <> value Then
                    Me._PAYMENT_TYPE = value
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
    Public Shared Function GetBillByDate(ByVal BIL_HDR_ID As String, ByVal REC_HDR_ID As String) As System.Collections.Generic.IList(Of BillByDate)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim BillByDate As New System.Collections.Generic.List(Of BillByDate)
        Dim l_BillByDate As New BillByDate
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String = String.Empty

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillByDate = New BillByDate
            l_BillByDate.ErrMsg = "Session Expired"
            BillByDate.Add(l_BillByDate)
            Return BillByDate
        End If


        Try
            con.Open()
            query = " SELECT " &
                                  "   abdv.gl_date                                   GL_DATE " &
                                  " , abdv.applied_amount                            APPLIED_AMOUNT" &
                                  " , abdv.bil_hdr_id                                BIL_HDR_ID" &
                                  " , abdv.rec_hdr_id                                REC_HDR_ID" &
                      " FROM " &
                                                             " app_bills_rct_dt_view  abdv " &
                      " WHERE " &
                                                             " abdv.rec_hdr_id= " & REC_HDR_ID &
                                                             " AND abdv.bil_hdr_id= " & BIL_HDR_ID


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_BillByDate = New BillByDate
                l_BillByDate.REC_HDR_ID = dr("REC_HDR_ID").ToString
                l_BillByDate.BIL_HDR_ID = dr("BIL_HDR_ID").ToString
                If dr("GL_DATE").ToString <> "" Then
                    l_BillByDate.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_BillByDate.APPLIED_AMOUNT = String.Format("{0:n}", dr("APPLIED_AMOUNT")).ToString

                l_BillByDate.ErrMsg = "SUCCESS"
                BillByDate.Add(l_BillByDate)
            Next

        Catch ex As Exception
            l_BillByDate = New BillByDate
            l_BillByDate.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillByDate.Add(l_BillByDate)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return BillByDate
    End Function

    Public Class BillByDate
        Private _REC_HDR_ID As String
        Private _BIL_HDR_ID As String
        Private _GL_DATE As String
        Private _APPLIED_AMOUNT As String
        Private _ErrMsg As String
        Public Property REC_HDR_ID As String
            Get
                Return Me._REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_HDR_ID <> value Then
                    Me._REC_HDR_ID = value
                End If
            End Set
        End Property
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
        Public Property APPLIED_AMOUNT As String
            Get
                Return Me._APPLIED_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._APPLIED_AMOUNT <> value Then
                    Me._APPLIED_AMOUNT = value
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
    ''================================Query Bills Tab Code Ends===============''
    ''================================Reverse Receipts Tab Code Starts==========''Done By- Rajaganapathy

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReverseReceipt(ByVal REC_HDR_ID As String) As System.Collections.Generic.IList(Of ReverseReceipt)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ReverseReceipt As New System.Collections.Generic.List(Of ReverseReceipt)
        Dim l_ReverseReceipt As New ReverseReceipt
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String = String.Empty

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_ReverseReceipt = New ReverseReceipt
            l_ReverseReceipt.ErrMsg = "Session Expired"
            ReverseReceipt.Add(l_ReverseReceipt)
            Return ReverseReceipt
        End If


        Try
            con.Open()
            query = " SELECT" &
                                                "  rh.document_num                          DOCUMENT_NUM " &
                                                " ,NVL(rh.amount,0)                         AMOUNT " &
                                                " ,rh.rec_hdr_id                            REC_HDR_ID" &
                                                " ,rb.rec_bch_date                          REC_BCH_DATE" &
                                                " ,rb.gl_date                               GL_DATE " &
                                                " ,rl.rep_loc_code                          REP_LOC_CODE" &
                                                " ,g.grp_num                                GRP_NUM" &
                     " FROM " &
                                                " receipt_hdrs  rh" &
                                                " JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id)" &
                                                " JOIN reporting_locations rl ON(rl.rep_loc_id=rh.rep_loc_id) " &
                                                " JOIN groups g ON(g.grp_id=rl.grp_id)" &
                     " WHERE " &
                                                " rh.rec_hdr_id= " & REC_HDR_ID &
                                                " AND rh.reversal_rec_hdr_id IS NULL " &
                                                " AND EXISTS (select 1 from bill_applications ba where ba.rec_hdr_id=rh.rec_hdr_id and ba.exp_bch_id is not null)"



            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_ReverseReceipt = New ReverseReceipt
                l_ReverseReceipt.REC_HDR_ID = dr("REC_HDR_ID").ToString
                l_ReverseReceipt.GRP_NUM = dr("GRP_NUM").ToString
                l_ReverseReceipt.REP_LOC_CODE = dr("REP_LOC_CODE").ToString
                l_ReverseReceipt.DOCUMENT_NUM = dr("DOCUMENT_NUM").ToString
                l_ReverseReceipt.AMOUNT = String.Format("{0:n}", dr("AMOUNT")).ToString
                If dr("REC_BCH_DATE").ToString <> "" Then
                    l_ReverseReceipt.REC_BCH_DATE = Format(dr("REC_BCH_DATE"), "MM-dd-yyyy").ToUpper
                End If
                If dr("GL_DATE").ToString <> "" Then
                    l_ReverseReceipt.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_ReverseReceipt.ErrMsg = "SUCCESS"
                ReverseReceipt.Add(l_ReverseReceipt)
            Next

        Catch ex As Exception
            l_ReverseReceipt = New ReverseReceipt
            l_ReverseReceipt.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReverseReceipt.Add(l_ReverseReceipt)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ReverseReceipt
    End Function


    Public Class ReverseReceipt
        Private _REC_HDR_ID As String
        Private _GRP_NUM As String
        Private _REP_LOC_CODE As String
        Private _DOCUMENT_NUM As String
        Private _AMOUNT As String
        Private _REC_BCH_DATE As String
        Private _GL_DATE As String
        Private _ErrMsg As String
        Public Property REC_HDR_ID As String
            Get
                Return Me._REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_HDR_ID <> value Then
                    Me._REC_HDR_ID = value
                End If
            End Set
        End Property
        Public Property GRP_NUM As String
            Get
                Return Me._GRP_NUM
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
        Public Property DOCUMENT_NUM As String
            Get
                Return Me._DOCUMENT_NUM
            End Get
            Set(ByVal value As String)
                If Me._DOCUMENT_NUM <> value Then
                    Me._DOCUMENT_NUM = value
                End If
            End Set
        End Property
        Public Property REC_BCH_DATE As String
            Get
                Return Me._REC_BCH_DATE
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_DATE <> value Then
                    Me._REC_BCH_DATE = value
                End If
            End Set
        End Property
        Public Property AMOUNT As String
            Get
                Return Me._AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT <> value Then
                    Me._AMOUNT = value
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
    Public Shared Function GetBillsReverse(ByVal REC_HDR_ID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal FilterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of BillsReverse)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim BillsReverse As New System.Collections.Generic.List(Of BillsReverse)
        Dim l_BillsReverse As New BillsReverse
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim SortExpression As String
        Dim ErrMsg As New OracleParameter
        Dim filterExpressionVal As String

        Dim fromRecNo, toRecNo As Integer


        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_BillsReverse = New BillsReverse
            l_BillsReverse.ErrMsg = "Session Expired"
            BillsReverse.Add(l_BillsReverse)
            Return BillsReverse
        End If

        For Each expression As GridFilterExpression In FilterExplist
            If expression.FieldName = "BILL_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "BIL_PERIOD_START_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "BIL_PERIOD_END_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "GL_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        SortExpression = "ORDER BY " & If(sortExp = String.Empty, "BIL_PERIOD_START_DATE desc, BIL_PERIOD_END_DATE desc", sortExp)
        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                      " SELECT" &
                                              " q.* " &
                                                    "  , Count(*) OVER() RevRowCount  " &
                                                    "  , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                              "FROM (" &
                                                     "SELECT " &
                                                            "  erbv.bil_hdr_id                                   BIL_HDR_ID " &
                                                            " ,bh.bill_num                                       BILL_NUM" &
                                                            " ,bh.bill_date                                      BILL_DATE " &
                                                            " ,erbv.applied_amt                                  APPLIED_AMT" &
                                                            " ,bh.bil_period_start_date                          BIL_PERIOD_START_DATE " &
                                                            " ,bh.bil_period_end_date                            BIL_PERIOD_END_DATE " &
                                                            " ,bh.gl_date                                        GL_DATE " &
                                                            " ,bt.bil_typ_code                                   BIL_TYP_CODE" &
                                                            " ,rct_pkg.bil_amt(erbv.bil_hdr_id)                  BILL_AMOUNT " &
                    " FROM " &
                                                            " exported_rct_bil_app_view   erbv " &
                                                            " JOIN bill_hdrs  bh ON(bh.bil_hdr_id=erbv.bil_hdr_id) " &
                                                            " JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id) " &
                    " WHERE " &
                                                            " erbv.rec_hdr_id = " & REC_HDR_ID &
                                                             ") q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                          " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_BillsReverse = New BillsReverse
                l_BillsReverse.BIL_HDR_ID = dr("BIL_HDR_ID").ToString
                l_BillsReverse.BILL_NUM = dr("BILL_NUM").ToString
                l_BillsReverse.BIL_TYP_CODE = dr("BIL_TYP_CODE").ToString

                If dr("BILL_DATE").ToString <> "" Then
                    l_BillsReverse.BILL_DATE = Format(dr("BILL_DATE"), "MM-dd-yyyy").ToUpper
                End If

                l_BillsReverse.BILL_AMOUNT = String.Format("{0:n}", dr("BILL_AMOUNT")).ToString
                l_BillsReverse.APPLIED_AMT = String.Format("{0:n}", dr("APPLIED_AMT")).ToString

                If dr("BIL_PERIOD_START_DATE").ToString <> "" Then
                    l_BillsReverse.BIL_PERIOD_START_DATE = Format(dr("BIL_PERIOD_START_DATE"), "MM-dd-yyyy").ToUpper
                End If
                If dr("BIL_PERIOD_END_DATE").ToString <> "" Then
                    l_BillsReverse.BIL_PERIOD_END_DATE = Format(dr("BIL_PERIOD_END_DATE"), "MM-dd-yyyy").ToUpper
                End If

                If dr("GL_DATE").ToString <> "" Then
                    l_BillsReverse.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_BillsReverse.RevRowCount = dr("RevRowCount").ToString
                l_BillsReverse.ErrMsg = "SUCCESS"
                BillsReverse.Add(l_BillsReverse)
            Next

        Catch ex As Exception
            l_BillsReverse = New BillsReverse
            l_BillsReverse.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BillsReverse.Add(l_BillsReverse)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return BillsReverse
    End Function

    Public Class BillsReverse
        Private _BIL_HDR_ID As String
        Private _BILL_NUM As String
        Private _BIL_TYP_CODE As String
        Private _BILL_DATE As String
        Private _BILL_AMOUNT As String
        Private _APPLIED_AMT As String
        Private _BIL_PERIOD_START_DATE As String
        Private _BIL_PERIOD_END_DATE As String
        Private _GL_DATE As String
        Private _RevRowCount As String
        Private _ErrMsg As String
        Public Property RevRowCount As String
            Get
                Return _RevRowCount
            End Get
            Set(ByVal value As String)
                If Me._RevRowCount <> value Then
                    Me._RevRowCount = value
                End If
            End Set
        End Property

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
        Public Property BILL_NUM As String
            Get
                Return Me._BILL_NUM
            End Get
            Set(ByVal value As String)
                If Me._BILL_NUM <> value Then
                    Me._BILL_NUM = value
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
        Public Property BILL_AMOUNT As String
            Get
                Return Me._BILL_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._BILL_AMOUNT <> value Then
                    Me._BILL_AMOUNT = value
                End If
            End Set
        End Property
        Public Property APPLIED_AMT As String
            Get
                Return Me._APPLIED_AMT
            End Get
            Set(ByVal value As String)
                If Me._APPLIED_AMT <> value Then
                    Me._APPLIED_AMT = value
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

    ''================================Reverse Receipts Tab Code Ends===============''

    ''================================Unapply Receipts Tab Code Starts=============''Done By- Rajaganapathy

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUnapplyReceipts(ByVal REC_HDR_ID As String) As System.Collections.Generic.IList(Of UnapplyReceipts)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim UnapplyReceipts As New System.Collections.Generic.List(Of UnapplyReceipts)
        Dim l_UnapplyReceipts As New UnapplyReceipts
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim query As String = String.Empty

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_UnapplyReceipts = New UnapplyReceipts
            l_UnapplyReceipts.ErrMsg = "Session Expired"
            UnapplyReceipts.Add(l_UnapplyReceipts)
            Return UnapplyReceipts
        End If


        Try
            con.Open()
            query = " SELECT" &
                                                            "  rh.document_num                           DOCUMENT_NUM" &
                                                            " , NVL(rh.amount,0)                          AMOUNT " &
                                                            " , rct_pkg.rct_unapplied_amt(rh.rec_hdr_id) OPEN_AMOUNT" &
                                                            " , rh.rec_hdr_id                             REC_HDR_ID" &
                                                            " , rb.rec_bch_date                           REC_BCH_DATE" &
                                                            " , rb.gl_date                                GL_DATE " &
                                                            " , rl.rep_loc_code                           REP_LOC_CODE" &
                                                            " , g.grp_num                                 GRP_NUM" &
                    " FROM" &
                                                            " receipt_hdrs   rh" &
                                                            " JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id)" &
                                                            " JOIN reporting_locations rl ON(rl.rep_loc_id=rh.rep_loc_id)" &
                                                            " JOIN groups g ON(g.grp_id=rl.grp_id)" &
                    " WHERE" &
                                                           " rh.rec_hdr_id=" & REC_HDR_ID &
                                                           " AND rh.reversal_rec_hdr_id IS NULL"


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_UnapplyReceipts = New UnapplyReceipts
                l_UnapplyReceipts.REC_HDR_ID = dr("REC_HDR_ID").ToString
                l_UnapplyReceipts.GRP_NUM = dr("GRP_NUM").ToString
                l_UnapplyReceipts.REP_LOC_CODE = dr("REP_LOC_CODE").ToString
                l_UnapplyReceipts.DOCUMENT_NUM = dr("DOCUMENT_NUM").ToString
                l_UnapplyReceipts.AMOUNT = String.Format("{0:n}", dr("AMOUNT")).ToString
                l_UnapplyReceipts.OPEN_AMOUNT = String.Format("{0:n}", dr("OPEN_AMOUNT")).ToString
                If dr("REC_BCH_DATE").ToString <> "" Then
                    l_UnapplyReceipts.REC_BCH_DATE = Format(dr("REC_BCH_DATE"), "MM-dd-yyyy").ToUpper
                End If
                If dr("GL_DATE").ToString <> "" Then
                    l_UnapplyReceipts.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_UnapplyReceipts.ErrMsg = "SUCCESS"
                UnapplyReceipts.Add(l_UnapplyReceipts)
            Next

        Catch ex As Exception
            l_UnapplyReceipts = New UnapplyReceipts
            l_UnapplyReceipts.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UnapplyReceipts.Add(l_UnapplyReceipts)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return UnapplyReceipts
    End Function


    Public Class UnapplyReceipts
        Private _REC_HDR_ID As String
        Private _GRP_NUM As String
        Private _REP_LOC_CODE As String
        Private _DOCUMENT_NUM As String
        Private _AMOUNT As String
        Private _OPEN_AMOUNT As String
        Private _REC_BCH_DATE As String
        Private _GL_DATE As String
        Private _ErrMsg As String
        Public Property REC_HDR_ID As String
            Get
                Return Me._REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._REC_HDR_ID <> value Then
                    Me._REC_HDR_ID = value
                End If
            End Set
        End Property
        Public Property GRP_NUM As String
            Get
                Return Me._GRP_NUM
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
        Public Property DOCUMENT_NUM As String
            Get
                Return Me._DOCUMENT_NUM
            End Get
            Set(ByVal value As String)
                If Me._DOCUMENT_NUM <> value Then
                    Me._DOCUMENT_NUM = value
                End If
            End Set
        End Property
        Public Property REC_BCH_DATE As String
            Get
                Return Me._REC_BCH_DATE
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_DATE <> value Then
                    Me._REC_BCH_DATE = value
                End If
            End Set
        End Property
        Public Property AMOUNT As String
            Get
                Return Me._AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._AMOUNT <> value Then
                    Me._AMOUNT = value
                End If
            End Set
        End Property
        Public Property OPEN_AMOUNT As String
            Get
                Return Me._OPEN_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._OPEN_AMOUNT <> value Then
                    Me._OPEN_AMOUNT = value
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
    Public Shared Function GetUnappBills(ByVal REC_HDR_ID As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal FilterExplist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of UnappBills)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim UnappBills As New System.Collections.Generic.List(Of UnappBills)
        Dim l_UnappBills As New UnappBills
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim l_filterExpression As String = ""
        Dim query As String = ""
        Dim fromRecNo, toRecNo As Integer
        Dim SortExpression As String
        Dim ErrMsg As New OracleParameter
        Dim filterExpressionVal As String

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_UnappBills = New UnappBills
            l_UnappBills.ErrMsg = "Session Expired"
            UnappBills.Add(l_UnappBills)
            Return UnappBills
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)


        For Each expression As GridFilterExpression In FilterExplist
            If expression.FieldName = "BILL_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "BIL_PERIOD_START_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "BILL_PERIOD_END_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "GL_DATE" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If


            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next


        SortExpression = "ORDER BY " & If(sortExp = String.Empty, "BIL_PERIOD_START_DATE desc, BILL_PERIOD_END_DATE desc", sortExp)
        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                            " q.* " &
                                                          " , Count(*) OVER() UnAppCnt" &
                                                          " , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                                          " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " &
                                    " FROM ( " &
                                            " SELECT " &
                                                            "  erbv.bil_hdr_id                          BIL_HDR_ID" &
                                                            " ,bh.bill_num                              BILL_NUM" &
                                                            " ,bh.bill_date                             BILL_DATE" &
                                                            " ,NVL(rct_pkg.bil_rec_applied_amt(bh.bil_hdr_id, :P_REC_HDR_ID ), 0)   -  NVL(rct_pkg.bil_rec_reversal_amt(bh.bil_hdr_id, :P_REC_HDR_ID), 0)  APPLIED_AMT " &
                                                            " ,NVL(rct_pkg.bil_unapplied_amt(bh.bil_hdr_id), 0)     OPEN_AMT" &
                                                            " ,bh.bil_period_start_date                 BIL_PERIOD_START_DATE" &
                                                            " ,bh.bil_period_end_date                   BILL_PERIOD_END_DATE" &
                                                            " ,bh.gl_date                               GL_DATE" &
                                                            " ,bt.bil_typ_code                          BIL_TYP_CODE" &
                                                            " ,rct_pkg.bil_amt(erbv.bil_hdr_id)         BILL_AMOUNT" &
                                            " FROM " &
                                                           "  exported_rct_bil_app_view   erbv" &
                                                           "  JOIN bill_hdrs bh ON(bh.bil_hdr_id=erbv.bil_hdr_id) " &
                                                           "  JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id) " &
                                            " WHERE " &
                                                            "erbv.rec_hdr_id= :P_REC_HDR_ID " &
                                                      " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                                                      SortExpression &
                                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number, 10).Value = REC_HDR_ID
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_UnappBills = New UnappBills
                l_UnappBills.BIL_HDR_ID = dr("BIL_HDR_ID").ToString
                l_UnappBills.BILL_NUM = dr("BILL_NUM").ToString
                l_UnappBills.BIL_TYP_CODE = dr("BIL_TYP_CODE").ToString

                If dr("BILL_DATE").ToString <> "" Then
                    l_UnappBills.BILL_DATE = Format(dr("BILL_DATE"), "MM-dd-yyyy").ToUpper
                End If

                l_UnappBills.BILL_AMOUNT = String.Format("{0:n}", dr("BILL_AMOUNT")).ToString
                l_UnappBills.APPLIED_AMT = String.Format("{0:n}", dr("APPLIED_AMT")).ToString
                l_UnappBills.OPEN_AMT = String.Format("{0:n}", dr("OPEN_AMT")).ToString

                If dr("BIL_PERIOD_START_DATE").ToString <> "" Then
                    l_UnappBills.BIL_PERIOD_START_DATE = Format(dr("BIL_PERIOD_START_DATE"), "MM-dd-yyyy").ToUpper
                End If
                If dr("BILL_PERIOD_END_DATE").ToString <> "" Then
                    l_UnappBills.BILL_PERIOD_END_DATE = Format(dr("BILL_PERIOD_END_DATE"), "MM-dd-yyyy").ToUpper
                End If

                If dr("GL_DATE").ToString <> "" Then
                    l_UnappBills.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy").ToUpper
                End If
                l_UnappBills.UnAppCnt = dr("UnAppCnt").ToString
                l_UnappBills.ErrMsg = "SUCCESS"
                UnappBills.Add(l_UnappBills)
            Next

        Catch ex As Exception
            l_UnappBills = New UnappBills
            l_UnappBills.ErrMsg = ex.Message.ToString.Replace("""", "'")
            UnappBills.Add(l_UnappBills)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return UnappBills
    End Function

    Public Class UnappBills
        Private _BIL_HDR_ID As String
        Private _BILL_NUM As String
        Private _BIL_TYP_CODE As String
        Private _BILL_DATE As String
        Private _BILL_AMOUNT As String
        Private _APPLIED_AMT As String
        Private _OPEN_AMT As String
        Private _BIL_PERIOD_START_DATE As String
        Private _BILL_PERIOD_END_DATE As String
        Private _GL_DATE As String
        Private _ErrMsg As String
        Private _UnAppCnt As String
        Public Property UnAppCnt As String
            Get
                Return Me._UnAppCnt
            End Get
            Set(ByVal value As String)
                If Me._UnAppCnt <> value Then
                    Me._UnAppCnt = value
                End If
            End Set
        End Property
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
        Public Property BILL_NUM As String
            Get
                Return Me._BILL_NUM
            End Get
            Set(ByVal value As String)
                If Me._BILL_NUM <> value Then
                    Me._BILL_NUM = value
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
        Public Property BILL_AMOUNT As String
            Get
                Return Me._BILL_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._BILL_AMOUNT <> value Then
                    Me._BILL_AMOUNT = value
                End If
            End Set
        End Property
        Public Property APPLIED_AMT As String
            Get
                Return Me._APPLIED_AMT
            End Get
            Set(ByVal value As String)
                If Me._APPLIED_AMT <> value Then
                    Me._APPLIED_AMT = value
                End If
            End Set
        End Property
        Public Property OPEN_AMT As String
            Get
                Return Me._OPEN_AMT
            End Get
            Set(ByVal value As String)
                If Me._OPEN_AMT <> value Then
                    Me._OPEN_AMT = value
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
        Public Property BILL_PERIOD_END_DATE As String
            Get
                Return Me._BILL_PERIOD_END_DATE
            End Get
            Set(ByVal value As String)
                If Me._BILL_PERIOD_END_DATE <> value Then
                    Me._BILL_PERIOD_END_DATE = value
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

    ''==========RbReverse Click in Reverse Receipts======================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function RbReverseClick(ByVal REC_HDR_ID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter

        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " DECLARE " &
                         " l_count           number ; " &
                         " l_bnk_acc_id      number ; " &
                         " l_rec_bch_id      number ; " &
                         " l_rec_hdr_id      number ; " &
                         " l_document_num    varchar(10) ; " &
                     " BEGIN " &
                         " /* See if this receipt already has a reversal receipt */ " &
                         " SELECT " &
                             " COUNT(*) " &
                         " INTO " &
                             " l_count " &
                         " FROM " &
                             " receipt_hdrs rh " &
                         " WHERE " &
                             " rh.reversal_rec_hdr_id= " & REC_HDR_ID & ";" &
                         " IF l_count > 0 THEN " &
                             " :P_MESSAGE:='rct_pkg.reverse_receipt: Can not Reverse Receipt. Already Reversed' ; " &
                             " RETURN ; " &
                         " END IF ; " &
                         " /* Get the earlier batch bank account and document num */ " &
                         " SELECT " &
                             " rec_bch.bnk_acc_id " &
                             " ,rec_hdr.document_num " &
                         " INTO " &
                             " l_bnk_acc_id,l_document_num " &
                         " FROM " &
                             " receipt_batches rec_bch " &
                             " JOIN receipt_hdrs rec_hdr ON(rec_hdr.rec_bch_id=rec_bch.rec_bch_id) " &
                         " WHERE " &
                             " rec_hdr.rec_hdr_id=" & REC_HDR_ID & ";" &
                         " /* Create a receipt batch for this receipt */ " &
                         " SELECT " &
                             " cla_rec_bch_seq.nextval " &
                         " INTO " &
                             " l_rec_bch_id " &
                         " FROM " &
                             " dual ; " &
                         " /* Create a batch */ " &
                         " INSERT INTO " &
                             " receipt_batches(rec_bch_id,rec_bch_date,description,status,bnk_acc_id,gl_date) " &
                         " VALUES(l_rec_bch_id,TRUNC(SYSDATE),'REVERSAL FOR DOCUMENT'||l_document_num,'NEW',l_bnk_acc_id,TRUNC(SYSDATE)) ; " &
                         " /* Create a new reversal receipt for this receipt */ " &
                         " SELECT " &
                             " cla_rec_hdr_seq.nextval " &
                         " INTO " &
                             " l_rec_hdr_id " &
                         " FROM " &
                             " dual ; " &
                         " INSERT INTO " &
                             " receipt_hdrs(rec_hdr_id,amount,document_num,payment_type,memo,rec_bch_id,rep_loc_id,exp_bch_id,pty_id,reversal_rec_hdr_id) " &
                         " SELECT " &
                             " l_rec_hdr_id,rh.amount*-1,rh.document_num||'R',rh.payment_type,rh.memo,l_rec_bch_id,rh.rep_loc_id,NULL,rh.pty_id," & REC_HDR_ID &
                         " FROM " &
                             " receipt_hdrs rh " &
                         " WHERE " &
                             " rh.rec_hdr_id=" & REC_HDR_ID & ";" &
                         " /* Reverse the exported bills for this receipt */ " &
                         " FOR rec IN (SELECT erbav.bil_hdr_id FROM exported_rct_bil_app_view erbav WHERE erbav.rec_hdr_id=" & REC_HDR_ID & ")" &
                             " LOOP " &
                             " /* Create reversal entries for the receipt and bill */ " &
                             " INSERT INTO bill_applications " &
                                 " (bil_app_id,amount,bil_dtl_id,rec_hdr_id,reversal_flag,gl_date,exp_bch_id) " &
                                 " SELECT " &
                                     " cla_bil_app_seq.nextval " &
                                     " ,ba.amount*-1 " &
                                     " ,ba.bil_dtl_id " &
                                     " ,l_rec_hdr_id " &
                                     " ,'Y' " &
                                     " ,TRUNC(SYSDATE) " &
                                     " ,null " &
                                 " FROM " &
                                     " bill_applications ba " &
                                     " JOIN bill_details bd ON(bd.bil_dtl_id=ba.bil_dtl_id) " &
                                 " WHERE " &
                                     " bd.bil_hdr_id=rec.bil_hdr_id " &
                                     " AND ba.rec_hdr_id=" & REC_HDR_ID &
                                     " AND ba.exp_bch_id IS NOT NULL ; " &
                         " END LOOP ; " &
                         " /* Save */ " &
                         " COMMIT ; " &
                         " :P_MESSAGE := 'SUCCESS' ; " &
                     " EXCEPTION " &
                             " WHEN OTHERS THEN " &
                                 " :P_MESSAGE := SQLERRM ; " &
                                 " ROLLBACK ; " &
                     " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)

            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                result = "The Receipt is reversed successfully"
            End If
        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    ''==========RbUnapply Click in Reverse Receipts======================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function RbUnApplyClick(ByVal REC_HDR_ID As String, ByVal BIL_HDR_ID As String, ByVal ALL_SEL_USR_CONF As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter

        Dim query As String = ""
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " DECLARE " &
                        " l_count           NUMBER ; " &
                        " l_bil_tot_count   NUMBER ; " &
                        " l_unapply_count   NUMBER ; " &
                    " BEGIN " &
                        " /* See if this receipt already has a reversal receipt */ " &
                        " SELECT " &
                            " COUNT(*) " &
                        " INTO " &
                            " l_count " &
                        " FROM " &
                            " receipt_hdrs rh " &
                        " WHERE " &
                            " rh.reversal_rec_hdr_id= :P_REC_HDR_ID ;" &
                        " IF l_count > 0 THEN " &
                            " :P_MESSAGE := 'rct_pkg.reverse_receipt: Can not Unapply Bill. This is a reversed receipt' ; " &
                            " RETURN ; " &
                        " END IF ; " &
                        " /* See if bill already unapply */ " &
                        " IF :P_ALL_SEL_USR_CONF = 'N' THEN " &
                            " l_bil_tot_count := 0 ; " &
                            " l_unapply_count := 0 ; " &
                            " FOR chk_rec  IN " &
                            " ( " &
                                " SELECT " &
                                    " erbv.bil_hdr_id   bil_hdr_id " &
                                " FROM " &
                                    " exported_rct_bil_app_view   erbv " &
                                    " JOIN bill_hdrs bh ON ( bh.bil_hdr_id = erbv.bil_hdr_id ) " &
                                    " JOIN bill_types bt ON ( bt.bil_typ_id = bh.bil_typ_id ) " &
                                " WHERE " &
                                    " erbv.rec_hdr_id = :P_REC_HDR_ID " &
                                    " AND ( rct_pkg.bil_rec_exported_amt( erbv.bil_hdr_id , :P_REC_HDR_ID  )) <> ( rct_pkg.bil_rec_reversal_amt(erbv.bil_hdr_id ,:P_REC_HDR_ID )* -1 ) " &
                                    " AND  :P_BILL_XML = 'ALL' " &
                                " UNION ALL " &
                                " SELECT " &
                                    " TO_NUMBER( TRIM (EXTRACTVALUE (VALUE (X), '/rec/bil_hdr_id')))   bil_hdr_id " &
                                " FROM " &
                                    " TABLE(XMLSEQUENCE (XMLTYPE (:P_BILL_XML) .EXTRACT('/bill/rec'))) X " &
                                " WHERE" &
                                    " :P_BILL_XML <> 'ALL' " &
                            " ) " &
                            " LOOP " &
                                " l_bil_tot_count := l_bil_tot_count + 1 ; " &
                                " IF rct_pkg.bil_rec_exported_amt( chk_rec.bil_hdr_id , :P_REC_HDR_ID  ) = rct_pkg.bil_rec_reversal_amt(chk_rec.bil_hdr_id , :P_REC_HDR_ID  )* -1 THEN " &
                                    " l_unapply_count := l_unapply_count + 1 ; " &
                                " END IF ; " &
                            " END LOOP ; " &
                            " IF l_bil_tot_count = l_unapply_count THEN " &
                                " :P_MESSAGE := 'ALL_BILLS_UNAPPLIED' ; " &
                                " RETURN ;" &
                            " ELSIF l_unapply_count > 0 THEN " &
                                " :P_MESSAGE := 'UNAPPLIED_BILL_EXISTS' ; " &
                                " RETURN ;" &
                            " END IF ; " &
                        " END IF ; " &
                        " FOR bil_rec IN " &
                        " ( " &
                            " SELECT " &
                                " erbv.bil_hdr_id   bil_hdr_id " &
                            " FROM " &
                                " exported_rct_bil_app_view   erbv " &
                                " JOIN bill_hdrs bh ON ( bh.bil_hdr_id = erbv.bil_hdr_id ) " &
                                " JOIN bill_types bt ON ( bt.bil_typ_id = bh.bil_typ_id ) " &
                            " WHERE " &
                                " erbv.rec_hdr_id = :P_REC_HDR_ID " &
                                " AND ( rct_pkg.bil_rec_exported_amt( erbv.bil_hdr_id , :P_REC_HDR_ID  )) <> ( rct_pkg.bil_rec_reversal_amt(erbv.bil_hdr_id ,:P_REC_HDR_ID )* -1 ) " &
                                " AND  :P_BILL_XML = 'ALL' " &
                            " UNION ALL " &
                            " SELECT " &
                                " TO_NUMBER( TRIM (EXTRACTVALUE (VALUE (X), '/rec/bil_hdr_id')))   bil_hdr_id " &
                            " FROM " &
                                " TABLE(XMLSEQUENCE (XMLTYPE (:P_BILL_XML) .EXTRACT('/bill/rec'))) X " &
                            " WHERE" &
                                " :P_BILL_XML <> 'ALL' " &
                        " ) " &
                        " LOOP " &
                            " IF rct_pkg.bil_rec_exported_amt(bil_rec.bil_hdr_id ,  :P_REC_HDR_ID ) = rct_pkg.bil_rec_reversal_amt(bil_rec.bil_hdr_id,  :P_REC_HDR_ID ) *-1 THEN  " &
                                " CONTINUE ; " &
                            " END IF ; " &
                            " /*  Create reversal entries for the receipt and bill */" &
                            " INSERT INTO bill_applications " &
                                " (bil_app_id,amount,bil_dtl_id,rec_hdr_id,reversal_flag,gl_date,exp_bch_id) " &
                                " SELECT " &
                                    " cla_bil_app_seq.nextval " &
                                    " , ba.amount*-1 " &
                                    " , ba.bil_dtl_id " &
                                    " , ba.rec_hdr_id " &
                                    " , 'Y' " &
                                    " , TRUNC(SYSDATE) " &
                                    " , NULL " &
                                " FROM " &
                                    " bill_applications ba " &
                                    " JOIN bill_details bd ON ( bd.bil_dtl_id = ba.bil_dtl_id ) " &
                                " WHERE " &
                                    " bd.bil_hdr_id = bil_rec.bil_hdr_id " &
                                    " AND ba.rec_hdr_id = :P_REC_HDR_ID" &
                                    " AND ba.exp_bch_id IS NOT NULL ; " &
                            " /* Save */ " &
                            " COMMIT; " &
                        " END LOOP ; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " :P_MESSAGE := SQLERRM ; " &
                            " ROLLBACK ; " &
                    " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_BILL_XML", OracleType.Clob).Value = BIL_HDR_ID
            cmd.Parameters.Add("P_ALL_SEL_USR_CONF", OracleType.VarChar, 1).Value = ALL_SEL_USR_CONF
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number, 10).Value = REC_HDR_ID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            Else
                result = "SUCCESS"
            End If
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    '' ====================================================== Apply Tab ======================================================== ''
    '' Reporting Location Search Query
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReportingLocations(ByVal sortExpression As String, ByVal filterExpression As String) As Generic.List(Of ReportingLocations)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim RepLocList As New System.Collections.Generic.List(Of ReportingLocations)
        Dim daRepLoc As New OracleDataAdapter
        Dim dsRepLoc As New DataSet
        Dim l_rep_loc As New ReportingLocations

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rep_loc = New ReportingLocations
            l_rep_loc.ErrMsg = "Session Expired"
            RepLocList.Add(l_rep_loc)
            Return RepLocList
        End If

        If sortExpression = "" Then
            sortExpression = "grpName,rl.rep_loc_code"
        End If
        If filterExpression = "" Then
            filterExpression = "AND rl.rep_loc_id=0"
        End If
        Try
            query = " SELECT " &
                              "   rl.rep_loc_id " &
                              " , rl.rep_loc_code " &
                              " , rl.description " &
                              " , g.grp_num || ' (' || g.name || ') '  grpName " &
                              " , g.grp_num " &
                              " , g.name " &
                       " FROM " &
                              " reporting_locations rl " &
                              " JOIN groups g ON (g.grp_id=rl.grp_id) " &
                      " WHERE " &
                              " (rl.billable_flag='Y' AND cobra_flag='N') " & filterExpression.ToUpper &
                   " ORDER BY " & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daRepLoc.SelectCommand = cmd
            daRepLoc.Fill(dsRepLoc)
            For Each drRepLoc As DataRow In dsRepLoc.Tables(0).Rows
                l_rep_loc = New ReportingLocations
                l_rep_loc.RepLocID = drRepLoc("rep_loc_id").ToString
                l_rep_loc.RepLocCode = drRepLoc("rep_loc_code").ToString
                l_rep_loc.Description = drRepLoc("description").ToString
                l_rep_loc.GrpName = drRepLoc("name").ToString
                l_rep_loc.GrpNum = drRepLoc("grp_num").ToString
                l_rep_loc.ErrMsg = "SUCCESS"
                RepLocList.Add(l_rep_loc)
            Next
        Catch ex As Exception
            l_rep_loc = New ReportingLocations
            l_rep_loc.ErrMsg = ex.Message.ToString.Replace("""", "'")
            RepLocList.Add(l_rep_loc)
        Finally
            daRepLoc.Dispose()
            dsRepLoc.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return RepLocList
    End Function

    Public Class ReportingLocations
        Private _RepLocID As String
        Private _Description As String
        Private _RepLocCode As String
        Private _GrpNum As String
        Private _GrpName As String
        Private _ErrMsg As String

        Public Property RepLocID As String
            Get
                Return Me._RepLocID
            End Get
            Set(ByVal value As String)
                If Me._RepLocID <> value Then
                    Me._RepLocID = value
                End If
            End Set
        End Property

        Public Property Description As String
            Get
                Return _Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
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

        Public Property GrpNum As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property

        Public Property GrpName As String
            Get
                Return Me._GrpName
            End Get
            Set(ByVal value As String)
                If Me._GrpName <> value Then
                    Me._GrpName = value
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

    '' Receipts Search Query(Rad Window)
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOpenReceipts(ByVal rep_loc_id As String, ByVal sortExpression As String) As Generic.List(Of OpenReceipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim OpenRecList As New System.Collections.Generic.List(Of OpenReceipts)
        Dim daOpenRec As New OracleDataAdapter
        Dim dsOpenRec As New DataSet
        Dim l_open_rec As New OpenReceipts
        Dim sortExpressionNew As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_open_rec = New OpenReceipts
            l_open_rec.ErrMsg = "Session Expired"
            OpenRecList.Add(l_open_rec)
            Return OpenRecList
        End If

        sortExpression = If(sortExpression = String.Empty Or sortExpression = " DESC" Or sortExpression = " ASC", "rec_bch_date DESC,document_num ASC", sortExpression)

        If Not sortExpression = String.Empty Or sortExpression = " DESC" Or sortExpression = " ASC" Then
            Dim sortExpressionArray() As String = sortExpression.Split(",")
            For index As Int32 = 0 To sortExpressionArray.Length - 1
                If sortExpressionArray(index).Split(" ")(0) <> "" Then
                    If sortExpressionNew <> "" Then
                        sortExpressionNew = sortExpressionNew + ","
                    End If

                    If sortExpressionArray(index).Split(" ")(0) = "rec_hdr_id" Then
                        sortExpressionNew = sortExpressionNew + "rec_hdr_id " + IIf(sortExpressionArray(index).Split(" ")(1) = "ASC", "ASC", "DESC")
                    ElseIf sortExpressionArray(index).Split(" ")(0) = "document_num" Then
                        sortExpressionNew = sortExpressionNew + "document_num " + IIf(sortExpressionArray(index).Split(" ")(1) = "ASC", "ASC", "DESC")
                    ElseIf sortExpressionArray(index).Split(" ")(0) = "amount" Then
                        sortExpressionNew = sortExpressionNew + "amount " + IIf(sortExpressionArray(index).Split(" ")(1) = "ASC", "ASC", "DESC")
                    ElseIf sortExpressionArray(index).Split(" ")(0) = "rec_bch_date" Then
                        sortExpressionNew = sortExpressionNew + "rec_bch_date " + IIf(sortExpressionArray(index).Split(" ")(1) = "ASC", "ASC", "DESC")
                    ElseIf sortExpressionArray(index).Split(" ")(0) = "unapp_amt" Then
                        sortExpressionNew = sortExpressionNew + "unapp_amt " + IIf(sortExpressionArray(index).Split(" ")(1) = "ASC", "ASC", "DESC")
                    End If
                End If
            Next
        End If

        Try
            query = " SELECT " &
                              "   rh.rec_hdr_id " &
                              " , rh.document_num " &
                              " , rh.amount " &
                              " , rb.rec_bch_date " &
                              " , rct_pkg.rct_unapplied_amt(rh.rec_hdr_id) unapp_amt " &
                       " FROM " &
                              " receipt_hdrs rh " &
                              " JOIN receipt_batches rb ON (rb.rec_bch_id=rh.rec_bch_id) " &
                      " WHERE " &
                              " rh.rep_loc_id =" & rep_loc_id &
                              " AND rh.reversal_rec_hdr_id IS NULL " &
                              " AND rct_pkg.rct_is_open(rh.rec_hdr_id) = 'TRUE'" &
                              " AND rb.rec_bch_date > TO_DATE('31-DEC-04','DD-MON-RR') " &
                   " ORDER BY " & sortExpressionNew

            con.Open()
            cmd = New OracleCommand(query, con)
            daOpenRec.SelectCommand = cmd
            daOpenRec.Fill(dsOpenRec)
            For Each drOpenRec As DataRow In dsOpenRec.Tables(0).Rows
                l_open_rec = New OpenReceipts
                l_open_rec.RecHdrID = drOpenRec("rec_hdr_id").ToString
                l_open_rec.DocumentNum = drOpenRec("document_num").ToString
                l_open_rec.Amount = String.Format("{0:n}", drOpenRec("amount")).ToString
                l_open_rec.RecBchDate = Format(drOpenRec("rec_bch_date"), "MM-dd-yyyy").ToString
                l_open_rec.UnappAmt = String.Format("{0:n}", drOpenRec("unapp_amt")).ToString
                l_open_rec.ErrMsg = "SUCCESS"
                OpenRecList.Add(l_open_rec)
            Next
        Catch ex As Exception
            l_open_rec = New OpenReceipts
            l_open_rec.ErrMsg = ex.Message.ToString.Replace("""", "'")
            OpenRecList.Add(l_open_rec)
        Finally
            daOpenRec.Dispose()
            dsOpenRec.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return OpenRecList
    End Function

    Public Class OpenReceipts
        Private _RecHdrID As String
        Private _DocumentNum As String
        Private _Amount As String
        Private _RecBchDate As String
        Private _UnappAmt As String
        Private _ErrMsg As String

        Public Property RecHdrID As String
            Get
                Return Me._RecHdrID
            End Get
            Set(ByVal value As String)
                If Me._RecHdrID <> value Then
                    Me._RecHdrID = value
                End If
            End Set
        End Property

        Public Property DocumentNum As String
            Get
                Return _DocumentNum
            End Get
            Set(ByVal value As String)
                If Me._DocumentNum <> value Then
                    Me._DocumentNum = value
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

        Public Property RecBchDate As String
            Get
                Return Me._RecBchDate
            End Get
            Set(ByVal value As String)
                If Me._RecBchDate <> value Then
                    Me._RecBchDate = value
                End If
            End Set
        End Property

        Public Property UnappAmt As String
            Get
                Return Me._UnappAmt
            End Get
            Set(ByVal value As String)
                If Me._UnappAmt <> value Then
                    Me._UnappAmt = value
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

    '' Open Receipts Bind(First Record)
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOpenReceiptsData(ByVal rep_hdr_id As String, ByVal rep_loc_id As String) As Generic.List(Of OpenReceiptsData)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim OpenReceiptsList As New System.Collections.Generic.List(Of OpenReceiptsData)
        Dim daOpenRecData As New OracleDataAdapter
        Dim dsOpenRecData As New DataSet
        Dim l_open_rec_data As New OpenReceiptsData

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_open_rec_data = New OpenReceiptsData
            l_open_rec_data.ErrMsg = "Session Expired"
            OpenReceiptsList.Add(l_open_rec_data)
            Return OpenReceiptsList
        End If


        If rep_loc_id <> "" And rep_hdr_id = "0" Then
            Dim result As Generic.List(Of OpenReceipts)
            result = GetOpenReceipts(rep_loc_id, "")
            If result.Count <> 0 Then
                rep_hdr_id = result(0).RecHdrID
            Else
                rep_hdr_id = ""
            End If
        End If
        If rep_hdr_id <> "" Then

            Try
                query = " SELECT " &
                                    " rh.document_num " &
                                    " ,NVL(rh.amount,0) amount " &
                                    ",rh.memo " &
                                    " ,rh.payment_type " &
                                    " ,rh.rep_loc_id " &
                                    " ,TO_CHAR(rb.rec_bch_date,'MM-dd-yyyy') rec_bch_date " &
                                    " ,TO_CHAR(rb.gl_date,'MM-dd-yyyy') gl_date " &
                                    " , rct_pkg.rct_applied_amt(rh.rec_hdr_id) applied_amount " &
                                    " , rct_pkg.rct_unapplied_amt(rh.rec_hdr_id)  open_amount " &
                         " FROM " &
                                    " receipt_hdrs rh" &
                                    " JOIN receipt_batches rb ON(rb.rec_bch_id=rh.rec_bch_id) " &
                         " WHERE " &
                                    " rh.rec_hdr_id=" & rep_hdr_id &
                                    " AND rh.reversal_rec_hdr_id IS NULL " &
                                    " AND rct_pkg.rct_is_open(rh.rec_hdr_id) = 'TRUE' " &
                                    " AND rb.rec_bch_date > TO_DATE('31-DEC-04','DD-MON-RR') "

                con.Open()
                cmd = New OracleCommand(query, con)
                daOpenRecData.SelectCommand = cmd
                daOpenRecData.Fill(dsOpenRecData)
                For Each drOpenRecData As DataRow In dsOpenRecData.Tables(0).Rows
                    l_open_rec_data = New OpenReceiptsData
                    l_open_rec_data.document_num = drOpenRecData("document_num").ToString
                    l_open_rec_data.amount = String.Format("{0:n2}", drOpenRecData("amount"))
                    l_open_rec_data.memo = drOpenRecData("memo").ToString
                    l_open_rec_data.payment_type = drOpenRecData("payment_type").ToString
                    l_open_rec_data.rec_bch_date = drOpenRecData("rec_bch_date").ToString
                    l_open_rec_data.gl_date = drOpenRecData("gl_date").ToString
                    l_open_rec_data.applied_amount = String.Format("{0:n2}", drOpenRecData("applied_amount"))
                    l_open_rec_data.open_amount = String.Format("{0:n2}", drOpenRecData("open_amount"))
                    'l_open_rec_data.ErrMsg = "SUCCESS"
                    l_open_rec_data.ErrMsg = String.Format("{0}|{1}", "SUCCESS", rep_hdr_id)
                    OpenReceiptsList.Add(l_open_rec_data)
                Next
            Catch ex As Exception
                l_open_rec_data = New OpenReceiptsData
                l_open_rec_data.ErrMsg = ex.Message.ToString.Replace("""", "'")
                OpenReceiptsList.Add(l_open_rec_data)
            Finally
                daOpenRecData.Dispose()
                dsOpenRecData.Clear()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return OpenReceiptsList
    End Function

    Public Class OpenReceiptsData
        Private _document_num As String
        Private _ErrMsg As String
        Private _amount As String
        Private _memo As String
        Private _payment_type As String
        Private _open_amount As String
        Private _applied_amount As String
        Private _rec_bch_date As String
        Private _gl_date As String
        Public Property rec_bch_date As String
            Get
                Return Me._rec_bch_date
            End Get
            Set(ByVal value As String)
                If Me._rec_bch_date <> value Then
                    Me._rec_bch_date = value
                End If
            End Set
        End Property
        Public Property gl_date As String
            Get
                Return Me._gl_date
            End Get
            Set(ByVal value As String)
                If Me._gl_date <> value Then
                    Me._gl_date = value
                End If
            End Set
        End Property
        Public Property applied_amount As String
            Get
                Return Me._applied_amount
            End Get
            Set(ByVal value As String)
                If Me._applied_amount <> value Then
                    Me._applied_amount = value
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
        Public Property payment_type As String
            Get
                Return Me._payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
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
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillID(ByVal hfBillStatID As String, ByVal hfBillTypID As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim query As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        'If hfBillStatID = 0 And hfBillTypID = 0 Then
        Try
            con.Open()
            query = " SELECT " &
                        " bst.bil_sta_id " &
                    " FROM " &
                        " bill_status_types bst " &
                    " WHERE " &
                        " bst.bill_status_code = 'APPROVED' "
            cmd = New OracleCommand(query, con)
            hfBillStatID = cmd.ExecuteScalar

            query = " SELECT " &
                        " bt.bil_typ_id " &
                    " FROM " &
                        " bill_types bt " &
                    " WHERE " &
                        " bt.bil_typ_code = 'CREDIT' "
            cmd = New OracleCommand(query, con)
            hfBillTypID = cmd.ExecuteScalar
            result = String.Format("{0}|{1}|{2}", "SUCCESS", hfBillStatID, hfBillTypID)

        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        'End If
        Return result
    End Function

    '' Open Bills Query
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOpenBills(ByVal hfBillStatID As String, ByVal hfBillTypID As String, ByVal hfRecHdrID As String, ByVal hfRepLocID As String, ByVal pageIndex As Int32, ByVal PageSize As Int32, ByVal SortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of OpenBills)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim OpenBills As New System.Collections.Generic.List(Of OpenBills)
        Dim l_OpenBills As New OpenBills
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim fromRecNo, toRecNo As Integer
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_OpenBills = New OpenBills
            l_OpenBills.ErrMsg = "Session Expired"
            OpenBills.Add(l_OpenBills)
            Return OpenBills
        End If

        fromRecNo = (pageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)
        SortExpression = " ORDER BY " & If(SortExpression = String.Empty, " q.gl_date,q.bill_date ", SortExpression)

        For Each expression As GridFilterExpression In filterExpList

            If expression.FieldName = "bil_period_start_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "bil_period_end_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "bill_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "gl_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    l_filterExpression = " AND " + filterExpressionVal
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                        "  SELECT    q.*  " &
                                            "  , Count(*) OVER() RowCount  " &
                                            "  , ROW_NUMBER() OVER ( " & SortExpression & " ) rnum " &
                                       " FROM ( " &
                                       " SELECT " &
                                                            " bh.bil_hdr_id " &
                                                            " , bh.bill_num " &
                                                            " , bh.bill_date                                                 bill_date " &
                                                            " , rct_pkg.bil_amt(bh.bil_hdr_id)                               amount " &
                                                            " , NVL(rct_pkg.bil_unapplied_amt(bh.bil_hdr_id),0)              open_amount " &
                                                            " , bh.gl_date                                                   gl_date " &
                                                            " , bt.bil_typ_code " &
                                                            " , bh2.bill_num                                                 cr_bill_num " &
                                                            " , bh.bil_period_start_date                                     bil_period_start_date " &
                                                            " , bh.bil_period_end_date                                       bil_period_end_date " &
                                                            " , rct_pkg.get_cons_bil_flag(bh.bil_hdr_id)                    cons_flag " &
                                                            " , NVL(rct_pkg.bil_rec_applied_amt(bh.bil_hdr_id," & hfRecHdrID & "), 0)  applied_amt " &
                                                            " , NVL(rct_pkg.bil_rec_reversal_amt(bh.bil_hdr_id," & hfRecHdrID & "), 0) reversal_amt " &
                                                            ",  NVL(rct_pkg.bil_rec_applied_amt(bh.bil_hdr_id," & hfRecHdrID & "), 0)   -  NVL(rct_pkg.bil_rec_reversal_amt(bh.bil_hdr_id," & hfRecHdrID & "), 0)                                                      hfAppAmt " &
                                                            ",  NVL(rct_pkg.bil_unapplied_amt(bh.bil_hdr_id),0) + NVL(rct_pkg.bil_rec_applied_amt(bh.bil_hdr_id," & hfRecHdrID & "), 0)   - NVL(rct_pkg.bil_rec_reversal_amt(bh.bil_hdr_id," & hfRecHdrID & "), 0)     hfMaxAppAmt " &
                                                                " FROM " &
                                                                            " bill_hdrs bh " &
                                                                            " JOIN bill_types bt ON(bt.bil_typ_id=bh.bil_typ_id) " &
                                                                            " LEFT JOIN bill_hdrs bh2 ON(bh2.bil_hdr_id=bh.cr_for_bil_hdr_id) " &
                                                                " WHERE " &
                                                                            " bh.rep_loc_id = " & hfRepLocID &
                                                                            " AND bh.bil_sta_id= " & hfBillStatID &
                                                                            " AND bh.bill_date > TO_DATE('31-DEC-04','DD-MON-RR') " &
                                                                " AND EXISTS " &
                                                                        " (SELECT " &
                                                                                " 1 " &
                                                                    " FROM " &
                                                                            " bill_details bd " &
                                                                    " WHERE " &
                                                                            " bd.bil_hdr_id = bh.bil_hdr_id " &
                                                                            " AND bd.bil_receivable_flag='Y' " &
                                                                            " AND bd.bil_amt <> 0 " &
                                                                    " AND ( " &
                                                                            " NOT EXISTS( " &
                                                                        " SELECT " &
                                                                                " 1 " &
                                                                            " FROM " &
                                                                    " bill_applications ba " &
                                                                " WHERE " &
                                                                    " ba.bil_dtl_id = bd.bil_dtl_id " &
                                                                   " ) " &
                                                                " OR " &
                                                               " EXISTS( " &
                                                                    " SELECT " &
                                                                        " 1 " &
                                                                    " FROM " &
                                                                        " bill_applications ba " &
                                                                    " WHERE " &
                                                                       " bd.bil_dtl_id = ba.bil_dtl_id " &
                                                                        " AND ba.exp_bch_id IS NULL " &
                                                                     " ) " &
                                                                " OR " &
                                                                    " ( " &
                                                                    " SELECT " &
                                                                        " SUM(bd.bil_amt) " &
                                                                   " FROM " &
                                                                        " bill_details bd " &
                                                                    " WHERE " &
                                                                       " bd.bil_hdr_id = bh.bil_hdr_id " &
                                                                        " AND bd.bil_receivable_flag='Y' " &
                                                                   " )" &
                                                                    " <> " &
                                                                    " ( " &
                                                                   " SELECT " &
                                                                       " NVL(SUM(NVL(ba.amount, 0) * DECODE(bh.bil_typ_id, " & hfBillTypID & " , " &
                                                                        " DECODE(ba.paid_from_bil_dtl_id, NULL, 1, -1), 1)), 0) " &
                                                                    " FROM " &
                                                                        " bill_details bd " &
                                                                        " LEFT JOIN bill_applications ba ON(ba.bil_dtl_id=bd.bil_dtl_id) " &
                                                                    " WHERE " &
                                                                        " bd.bil_hdr_id = bh.bil_hdr_id " &
                                                                        " AND bd.bil_receivable_flag='Y' " &
                                                                    " ) " &
                                                                " ) " &
                                                           " ) " &
                                                        "  ) q WHERE 1 = 1 " & l_filterExpression.ToUpper & ")" &
                             " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_OpenBills = New OpenBills
                l_OpenBills.bil_hdr_id = dr("bil_hdr_id").ToString
                l_OpenBills.bill_num = dr("bill_num").ToString
                If dr("bill_date").ToString <> "" Then
                    l_OpenBills.bill_date = Format(dr("bill_date"), "MM-dd-yyyy")
                Else
                    l_OpenBills.bill_date = " "
                End If
                l_OpenBills.amount = String.Format("{0:n2}", dr("amount"))
                l_OpenBills.open_amount = String.Format("{0:n2}", dr("open_amount"))
                If dr("gl_date").ToString <> "" Then
                    l_OpenBills.gl_date = Format(dr("gl_date"), "MM-dd-yyyy")
                Else
                    l_OpenBills.gl_date = " "
                End If
                l_OpenBills.cons_flag = dr("cons_flag").ToString
                l_OpenBills.bil_typ_code = dr("bil_typ_code").ToString
                l_OpenBills.cr_bill_num = dr("cr_bill_num").ToString
                If dr("bil_period_start_date").ToString <> "" Then
                    l_OpenBills.bil_period_start_date = Format(dr("bil_period_start_date"), "MM-dd-yyyy")
                Else
                    l_OpenBills.bil_period_start_date = " "
                End If
                If dr("bil_period_end_date").ToString <> "" Then
                    l_OpenBills.bil_period_end_date = Format(dr("bil_period_end_date"), "MM-dd-yyyy")
                Else
                    l_OpenBills.bil_period_end_date = " "
                End If
                l_OpenBills.RowCount = dr("RowCount").ToString
                l_OpenBills.hfAppAmt = dr("hfAppAmt").ToString
                l_OpenBills.hfMaxAppAmt = dr("hfMaxAppAmt").ToString
                l_OpenBills.ErrMsg = "SUCCESS"
                OpenBills.Add(l_OpenBills)
            Next

        Catch ex As Exception
            l_OpenBills = New OpenBills
            l_OpenBills.ErrMsg = ex.Message.ToString.Replace("""", "'")
            OpenBills.Add(l_OpenBills)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return OpenBills
    End Function

    Public Class OpenBills
        Private _ErrMsg As String
        Private _bil_hdr_id As String
        Private _bill_num As String
        Private _bill_date As String
        Private _amount As String
        Private _open_amount As String
        Private _gl_date As String
        Private _cons_flag As String
        Private _bil_typ_code As String
        Private _cr_bill_num As String
        Private _bil_period_start_date As String
        Private _bil_period_end_date As String
        Private _RowCount As String
        Private _hfAppAmt As String
        Private _hfMaxAppAmt As String
        Public Property bil_hdr_id As String
            Get
                Return Me._bil_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._bil_hdr_id <> value Then
                    Me._bil_hdr_id = value
                End If
            End Set
        End Property
        Public Property hfAppAmt As String
            Get
                Return Me._hfAppAmt
            End Get
            Set(ByVal value As String)
                If Me._hfAppAmt <> value Then
                    Me._hfAppAmt = value
                End If
            End Set
        End Property
        Public Property hfMaxAppAmt As String
            Get
                Return Me._hfMaxAppAmt
            End Get
            Set(ByVal value As String)
                If Me._hfMaxAppAmt <> value Then
                    Me._hfMaxAppAmt = value
                End If
            End Set
        End Property
        Public Property RowCount As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property bill_num As String
            Get
                Return Me._bill_num
            End Get
            Set(ByVal value As String)
                If Me._bill_num <> value Then
                    Me._bill_num = value
                End If
            End Set
        End Property
        Public Property cr_bill_num As String
            Get
                Return Me._cr_bill_num
            End Get
            Set(ByVal value As String)
                If Me._cr_bill_num <> value Then
                    Me._cr_bill_num = value
                End If
            End Set
        End Property
        Public Property bil_period_start_date As String
            Get
                Return Me._bil_period_start_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_start_date <> value Then
                    Me._bil_period_start_date = value
                End If
            End Set
        End Property
        Public Property bil_period_end_date As String
            Get
                Return Me._bil_period_end_date
            End Get
            Set(ByVal value As String)
                If Me._bil_period_end_date <> value Then
                    Me._bil_period_end_date = value
                End If
            End Set
        End Property

        Public Property bil_typ_code As String
            Get
                Return Me._bil_typ_code
            End Get
            Set(ByVal value As String)
                If Me._bil_typ_code <> value Then
                    Me._bil_typ_code = value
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
        Public Property bill_date As String
            Get
                Return Me._bill_date
            End Get
            Set(ByVal value As String)
                If Me._bill_date <> value Then
                    Me._bill_date = value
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
        Public Property gl_date As String
            Get
                Return Me._gl_date
            End Get
            Set(ByVal value As String)
                If Me._gl_date <> value Then
                    Me._gl_date = value
                End If
            End Set
        End Property
        Public Property cons_flag As String
            Get
                Return Me._cons_flag
            End Get
            Set(ByVal value As String)
                If Me._cons_flag <> value Then
                    Me._cons_flag = value
                End If
            End Set
        End Property
    End Class

    '' Detail Bill Query(Rad Window)
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetBillDetails(ByVal rec_hdr_id As String, ByVal bil_hdr_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of BillDetails)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim BilDetList As New System.Collections.Generic.List(Of BillDetails)
        Dim daBilDet As New OracleDataAdapter
        Dim dsBilDet As New DataSet
        Dim l_bil_det As New BillDetails
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_bil_det = New BillDetails
            l_bil_det.ErrMsg = "Session Expired"
            BilDetList.Add(l_bil_det)
            Return BilDetList
        End If


        sortExpression = " ORDER BY " & IIf(sortExpression = String.Empty, "PtyName NULLS FIRST, BilAmt, FeeCode", sortExpression)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsAccount.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            query = " SELECT * FROM ( " &
                        " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM ( " &
                            " SELECT " &
                                "  vw.fid_ssn       FidSsn " &
                                " ,vw.bil_amt       BilAmt " &
                                " ,vw.pty_name      PtyName " &
                                " ,vw.fee_code      FeeCode " &
                                " ,vw.bil_hdr_id " &
                                " ,vw.bil_dtl_id " &
                                " ,rct_pkg.bil_dtl_open_amt(vw.bil_dtl_id)      OpenAmt " &
                                " ,DECODE(rct_pkg.bil_dtl_applied_amt(vw.bil_dtl_id," & rec_hdr_id & ")-rct_pkg.bil_dtl_reversal_amt(vw.bil_dtl_id," & rec_hdr_id & "),0,'',rct_pkg.bil_dtl_applied_amt(vw.bil_dtl_id," & rec_hdr_id & ")-rct_pkg.bil_dtl_reversal_amt(vw.bil_dtl_id," & rec_hdr_id & ")) appl_amt" &
                                " ,NVL(rct_pkg.bil_dtl_open_amt(vw.bil_dtl_id),0)+NVL(rct_pkg.bil_dtl_applied_amt(vw.bil_dtl_id," & rec_hdr_id & "),0)-NVL(rct_pkg.bil_dtl_reversal_amt(vw.bil_dtl_id," & rec_hdr_id & "),0) max_app_amt" &
                            " FROM " &
                                " rct_app_bil_dtl_view vw " &
                            " WHERE " &
                                " vw.bil_hdr_id= " & bil_hdr_id &
                                " AND rct_pkg.bil_dtl_is_open(vw.bil_dtl_id," & rec_hdr_id & ")= ecs_pkg.const_true " &
                        " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            con.Open()
            cmd = New OracleCommand(query, con)
            daBilDet.SelectCommand = cmd
            daBilDet.Fill(dsBilDet)
            For Each drBilDet As DataRow In dsBilDet.Tables(0).Rows
                l_bil_det = New BillDetails
                l_bil_det.FidSsn = drBilDet("FidSsn").ToString
                l_bil_det.BilAmt = String.Format("{0:n}", drBilDet("BilAmt")).ToString
                l_bil_det.OpenAmt = String.Format("{0:n}", drBilDet("OpenAmt")).ToString
                l_bil_det.PtyName = drBilDet("PtyName").ToString
                l_bil_det.FeeCode = drBilDet("FeeCode").ToString
                l_bil_det.BilHdrId = drBilDet("bil_hdr_id").ToString
                l_bil_det.BilDtlId = drBilDet("bil_dtl_id").ToString
                l_bil_det.AppAmt = drBilDet("appl_amt").ToString
                l_bil_det.MaxAppAmt = drBilDet("max_app_amt").ToString
                l_bil_det.RowCount = drBilDet("rows_count").ToString
                l_bil_det.ErrMsg = "SUCCESS"
                BilDetList.Add(l_bil_det)
            Next
        Catch ex As Exception
            l_bil_det = New BillDetails
            l_bil_det.ErrMsg = ex.Message.ToString.Replace("""", "'")
            BilDetList.Add(l_bil_det)
        Finally
            daBilDet.Dispose()
            dsBilDet.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return BilDetList
    End Function

    Public Class BillDetails
        Private _FidSsn As String
        Private _BilAmt As String
        Private _OpenAmt As String
        Private _PtyName As String
        Private _FeeCode As String
        Private _BilHdrId As String
        Private _BilDtlId As String
        Private _AppAmt As String
        Private _MaxAppAmt As String
        Private _RowCount As Int32
        Private _ErrMsg As String

        Public Property FidSsn As String
            Get
                Return Me._FidSsn
            End Get
            Set(ByVal value As String)
                If Me._FidSsn <> value Then
                    Me._FidSsn = value
                End If
            End Set
        End Property

        Public Property BilAmt As String
            Get
                Return _BilAmt
            End Get
            Set(ByVal value As String)
                If Me._BilAmt <> value Then
                    Me._BilAmt = value
                End If
            End Set
        End Property

        Public Property OpenAmt As String
            Get
                Return _OpenAmt
            End Get
            Set(ByVal value As String)
                If Me._OpenAmt <> value Then
                    Me._OpenAmt = value
                End If
            End Set
        End Property

        Public Property PtyName As String
            Get
                Return Me._PtyName
            End Get
            Set(ByVal value As String)
                If Me._PtyName <> value Then
                    Me._PtyName = value
                End If
            End Set
        End Property

        Public Property FeeCode As String
            Get
                Return Me._FeeCode
            End Get
            Set(ByVal value As String)
                If Me._FeeCode <> value Then
                    Me._FeeCode = value
                End If
            End Set
        End Property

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

        Public Property BilDtlId As String
            Get
                Return Me._BilDtlId
            End Get
            Set(ByVal value As String)
                If Me._BilDtlId <> value Then
                    Me._BilDtlId = value
                End If
            End Set
        End Property

        Public Property AppAmt As String
            Get
                Return Me._AppAmt
            End Get
            Set(ByVal value As String)
                If Me._AppAmt <> value Then
                    Me._AppAmt = value
                End If
            End Set
        End Property

        Public Property MaxAppAmt As String
            Get
                Return Me._MaxAppAmt
            End Get
            Set(ByVal value As String)
                If Me._MaxAppAmt <> value Then
                    Me._MaxAppAmt = value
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
    Public Shared Function ManageSaveBill(ByVal repLocId As String, ByVal repHdrId As String, ByVal ApplyBillXML As String, ByVal ApplyBillDetailXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If
        Try
            con.Open()
            cmd = New OracleCommand("backstage_pkg.apply_recpt_to_bills", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number).Value = repHdrId
            cmd.Parameters.Add("P_BIL_HDR_XML", OracleType.Clob).Value = IIf(ApplyBillXML = "", DBNull.Value, ApplyBillXML)
            cmd.Parameters.Add("P_BIL_DET_XML", OracleType.Clob).Value = IIf(ApplyBillDetailXML = "", DBNull.Value, ApplyBillDetailXML)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number).Value = repLocId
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
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ApplyAllOpenBills(ByVal rec_hdr_id As String, ByVal rep_loc_id As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backstage_pkg.apply_recpt_to_bills", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_REC_HDR_ID", OracleType.Number).Value = rec_hdr_id
            cmd.Parameters.Add("P_BIL_HDR_XML", OracleType.Clob).Value = DBNull.Value
            cmd.Parameters.Add("P_BIL_DET_XML", OracleType.Clob).Value = DBNull.Value
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number).Value = rep_loc_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                Return ErrMsg.Value.ToString.Replace("""", "'")
            End If

            Return "SUCCESS"
        Catch ex As Exception
            Return ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Function

    Protected Sub rgReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReceipts.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = DirectCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("tdAddNewRecord"), HtmlTableCell).Style.Add("display", "none")
            Dim lbAddNewRecord As LinkButton = DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton)
            lbAddNewRecord.Text = "Receipts"
            lbAddNewRecord.OnClientClick = "return false"
            lbAddNewRecord.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibRecSaveChanges"), ImageButton).Visible = False
            Dim lbSaveChanges As LinkButton = DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton)
            lbSaveChanges.Text = " "
            lbSaveChanges.OnClientClick = "return false"
            lbSaveChanges.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibRecCancelChanges"), ImageButton).Visible = False
            Dim lbRecCancelChanges As LinkButton = DirectCast(cmdItem.FindControl("lbRecCancelChanges"), LinkButton)
            lbRecCancelChanges.Text = " "
            lbRecCancelChanges.OnClientClick = "return false"
            lbRecCancelChanges.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("tdimgHotKeys"), HtmlTableCell).Visible = False
        End If
    End Sub
    ''Added by Thamarai Selvi.E on 02-Dec-2019 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunReceiptsReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "ReceiptsList", param, "pdf")
        Return OutFileName
    End Function
End Class
