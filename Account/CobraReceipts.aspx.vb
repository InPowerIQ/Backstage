'=====================================================================================
'' Purpose : To Enter COBRA Receipts
''
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis               09-Oct-2015            Initial
''
''  Balkis               20-Oct-2015            Modified the code in rgCobraReceipts_OnBatchEditOpened - to fix the substring error problem for group,SSN,location combobox.
''
''  Santhi               21-Oct-2015            Restrict the grid controls for view Cobra Receipts and to show error message while the runreport function throws exception..
''
'' Vijayalakshmi         02-Nov-2015            Added page_unload events and filter case sensitive changed in eds selecting event and filter width changed
''
'' Santhi                03-Nov-2015            Remove ShowFilter/HideFilter LinkButton
''
'' Santhi                23-Nov-2015            Changed filter date functionality, add Current filter function function in Page Prerender 
''                                                 and wrote called function for binding the grid 'rgCobraRecQuery'
''
'' Karthik               01-Dec-2015            Fixed issue with document number validation.
''
'' Karthik               24-May-2016            Changed Batch, Receipts to client side, Revisit.
''
'' Karthik               31-May-2016            Clear filter while adding record, Adjusted date filter width in query tab.
''
'' Karthik               15-Jun-2016            Fixed custom validator error message issue. (Once the item is selected the message will be hidden immediately)
''
'' Karthik               06-Jul-2016            Fixed issue when binding many records.
''
'' Karthik               15-Jul-2016            Added order by in GetCobraReceipts pagemethod.
''
'' Karthik               28-Jul-2016            Implemented progress panel for report.
''
'' Vignesh Babu.S.S      02-Nov-2016            Added GetServerCurrentDate function to get Current Date from server side. 
''
'' Karthik               07-Dec-2016            Implemented F3 and F4 option to copy record.
''
'' Karthik               04-Jan-2017            Implemented F8 option.
''
'' Karthik               20-Mar-2017            Increased page size to 100 in query tab.
''
'' Karthik               09-Oct-2017            Restricted double click for Save button as it may leads to multiple inserts.
''
'' Karthik               12-Oct-2017            Fixed issue with Document Number validation (It was case sensitive before).
''
'' Suganya R             08-Jan-2019            Changed Report calling path via ReportsWS web service.
''
'' Rubina A              16-Dec-2019            Added member_id column in GetCobraReceipts function-Member ID changes.
''
'' K. Jusmitha           31-Mar-2020            Cloud Migration - Changed Varchar as char with size 2000 in ManageReceiptBatches, ManageReceipts
''
'' Sathesh Kumar K       02-Aug-2024            Updated the Bank Account in sdsBankAcc
''
''================================================================================================ 

Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports ReportsWS


Partial Class Account_CobraReceipts
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim wsAccount As New wsAccount
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        sdsBankAcc.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Request("Context") = "View" Then
            rgCobraReceipts.MasterTableView.GetColumn("EditRecColumn").Visible = False
            rgCobraReceipts.MasterTableView.GetColumn("CbrRecDelete").Visible = False
            rbSave.Visible = False
            rbCancel.Visible = False
            rbDelete.Visible = False
            imgAddReceipt.Visible = False
        End If
        rdpBatGLDate.SelectedDate = Date.Today
        rdpRecBatchDate.SelectedDate = Date.Today
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    ''Added by Suganya R on 08-Jan-2019 for Changed Report calling path via ReportsWS web service
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCobraReceiptsReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "CobraReceiptsList", param, "pdf")
        Return OutFileName
    End Function

    Protected Sub rgCobraReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCobraReceipts.ItemDataBound
        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Text = "Cobra Receipts"
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).Enabled = False
                DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton).OnClientClick = ""
                DirectCast(cmdItem.FindControl("tdAddNewRec"), HtmlTableCell).Style.Remove("width")
                DirectCast(cmdItem.FindControl("tdCaption"), HtmlTableCell).Style.Add("display", "none")
            End If
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraReceiptBatches(ByVal sortExpression As String, ByVal filterExpression As String) As Generic.List(Of ReceiptBatches)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim RecBatList As New System.Collections.Generic.List(Of ReceiptBatches)
        Dim daReceiptBatches As New OracleDataAdapter
        Dim dsReceiptBatches As New DataSet
        Dim l_rec_batches As New ReceiptBatches

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rec_batches = New ReceiptBatches
            l_rec_batches.ErrMsg = "Session Expired"
            RecBatList.Add(l_rec_batches)
            Return RecBatList
        End If

        If sortExpression = "" Then
            sortExpression = "crb.cbr_rec_bch_date desc"
        End If

        If filterExpression <> "" Then
            Try
                query = " SELECT " & _
                            "  crb.cbr_rec_bch_date " & _
                            " ,crb.cbr_rec_bch_id " & _
                            " ,crb.description " & _
                            " ,crb.gl_date " & _
                            " ,crb.bnk_acc_id " & _
                        " FROM " & _
                            " cobra_receipt_batches crb " & _
                        " WHERE 1 = 1 AND " & filterExpression.ToUpper & _
                        " ORDER BY " & sortExpression

                con.Open()
                cmd = New OracleCommand(query, con)
                daReceiptBatches.SelectCommand = cmd
                daReceiptBatches.Fill(dsReceiptBatches)
                For Each drRecBatch As DataRow In dsReceiptBatches.Tables(0).Rows
                    l_rec_batches = New ReceiptBatches
                    l_rec_batches.RecBatID = drRecBatch("cbr_rec_bch_id").ToString
                    l_rec_batches.description = drRecBatch("description").ToString
                    l_rec_batches.BatchDate = Format(drRecBatch("cbr_rec_bch_date"), "MM-dd-yyyy").ToString
                    l_rec_batches.glDate = Format(drRecBatch("gl_date"), "MM-dd-yyyy").ToString
                    l_rec_batches.BnkAccID = drRecBatch("bnk_acc_id").ToString
                    l_rec_batches.ErrMsg = "SUCCESS"
                    RecBatList.Add(l_rec_batches)
                Next
            Catch ex As Exception
                l_rec_batches = New ReceiptBatches
                l_rec_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
                RecBatList.Add(l_rec_batches)
            Finally
                daReceiptBatches.Dispose()
                dsReceiptBatches.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return RecBatList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCobraReceiptBatch(ByVal cbr_rec_bch_id As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            query = " SELECT " & _
                        "  TO_CHAR(crb.cbr_rec_bch_date,'MM-dd-yyyy') || '|' || crb.description || '|' || TO_CHAR(crb.gl_date,'MM-dd-yyyy') || '|' || crb.bnk_acc_id " & _
                    " FROM " & _
                        " cobra_receipt_batches crb " & _
                    " WHERE " & _
                        " crb.cbr_rec_bch_id = " & cbr_rec_bch_id

            con.Open()
            cmd = New OracleCommand(query, con)
            retVal = retVal + cmd.ExecuteScalar().ToString

        Catch ex As Exception
            Return "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retVal
    End Function

    Public Class ReceiptBatches
        Private _RecBatID As String
        Private _description As String
        Private _BatchDate As String
        Private _glDate As String
        Private _BnkAccID As String
        Private _ErrMsg As String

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

        Public Property BnkAccID As String
            Get
                Return Me._BnkAccID
            End Get
            Set(ByVal value As String)
                If Me._BnkAccID <> value Then
                    Me._BnkAccID = value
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
    Public Shared Function GetCobraReceipts(ByVal cbr_rec_bch_id As String, ByVal sortExpression As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of CobraReceipts)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim RecList As New System.Collections.Generic.List(Of CobraReceipts)
        Dim daReceipts As New OracleDataAdapter
        Dim dtReceipts As New DataTable
        Dim l_rec As New CobraReceipts
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_rec = New CobraReceipts
            l_rec.ErrMsg = "Session Expired"
            RecList.Add(l_rec)
            Return RecList
        End If

        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression
        Else
            sortExpression = " ORDER BY CbrRecID "
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "BillPeriod" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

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

        Try
            query = " SELECT " &
                        " q.* " &
                    " FROM ( " &
                        " SELECT " &
                            "  cr.cbr_rec_id        CbrRecID " &
                            " ,cr.amount            Amount " &
                            " ,cr.document_num      DocNum " &
                            " ,cr.payment_type      PymType " &
                            " ,cr.memo              Memo " &
                            " ,cr.adjustment_flag   AdjFlag " &
                            " ,cr.bill_period       BillPeriod " &
                            " ,cr.grp_id            GrpID " &
                            " ,g.name               GroupName " &
                            " ,g.grp_num            GrpNum " &
                            " ,cr.rep_loc_id        RepLocID " &
                            " ,rl.rep_loc_code      RepLocCode " &
                            " ,cr.pty_id            PtyID " &
                            " ,pnv.fid_ssn          SSN " &
                            " ,pnv.pty_name         PtyName " &
                            " ,pnv.member_id        MemberID" &
                        " FROM " &
                            " cobra_receipts cr " &
                            " JOIN groups g ON(g.grp_id = cr.grp_id) " &
                            " JOIN party_names_view pnv ON (pnv.pty_id = cr.pty_id) " &
                            " JOIN reporting_locations rl ON (rl.rep_loc_id = cr.rep_loc_id) " &
                        " WHERE " &
                            " cr.cbr_rec_bch_id = " & cbr_rec_bch_id &
                    " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & sortExpression

            con.Open()
            cmd = New OracleCommand(query, con)
            daReceipts.SelectCommand = cmd
            daReceipts.Fill(dtReceipts)
            For Each drRec As DataRow In dtReceipts.Rows
                l_rec = New CobraReceipts
                l_rec.CbrRecID = drRec("CbrRecID").ToString
                l_rec.Amount = FormatNumber(drRec("Amount").ToString, 2)
                l_rec.DocNum = drRec("DocNum").ToString
                l_rec.PymType = drRec("PymType").ToString
                l_rec.Memo = drRec("Memo").ToString
                l_rec.AdjFlag = drRec("AdjFlag").ToString
                l_rec.BillPeriod = Format(drRec("BillPeriod"), "MM-dd-yyyy").ToString
                l_rec.GrpID = drRec("GrpID").ToString
                l_rec.GroupName = drRec("GroupName").ToString
                l_rec.GrpNum = drRec("GrpNum").ToString
                l_rec.RepLocID = drRec("RepLocID").ToString
                l_rec.RepLocCode = drRec("RepLocCode").ToString
                l_rec.PtyID = drRec("PtyID").ToString
                l_rec.SSN = drRec("SSN").ToString
                l_rec.PtyName = drRec("PtyName").ToString
                l_rec.MemberID = drRec("MemberID").ToString
                l_rec.ErrMsg = "SUCCESS"
                RecList.Add(l_rec)
            Next
        Catch ex As Exception
            l_rec = New CobraReceipts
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

    Public Class CobraReceipts
        Private _CbrRecID As String
        Private _Amount As String
        Private _DocNum As String
        Private _PymType As String
        Private _Memo As String
        Private _AdjFlag As String
        Private _BillPeriod As String
        Private _GrpID As String
        Private _GroupName As String
        Private _GrpNum As String
        Private _RepLocID As String
        Private _RepLocCode As String
        Private _PtyID As String
        Private _SSN As String
        Private _PtyName As String
        Private _MemberID As String
        Private _ErrMsg As String

        Public Property CbrRecID As String
            Get
                Return Me._CbrRecID
            End Get
            Set(ByVal value As String)
                If Me._CbrRecID <> value Then
                    Me._CbrRecID = value
                End If
            End Set
        End Property

        Public Property Amount As String
            Get
                Return _Amount
            End Get
            Set(ByVal value As String)
                If Me._Amount <> value Then
                    Me._Amount = value
                End If
            End Set
        End Property

        Public Property DocNum As String
            Get
                Return Me._DocNum
            End Get
            Set(ByVal value As String)
                If Me._DocNum <> value Then
                    Me._DocNum = value
                End If
            End Set
        End Property

        Public Property PymType As String
            Get
                Return Me._PymType
            End Get
            Set(ByVal value As String)
                If Me._PymType <> value Then
                    Me._PymType = value
                End If
            End Set
        End Property

        Public Property Memo As String
            Get
                Return Me._Memo
            End Get
            Set(ByVal value As String)
                If Me._Memo <> value Then
                    Me._Memo = value
                End If
            End Set
        End Property

        Public Property AdjFlag As String
            Get
                Return Me._AdjFlag
            End Get
            Set(ByVal value As String)
                If Me._AdjFlag <> value Then
                    Me._AdjFlag = value
                End If
            End Set
        End Property

        Public Property BillPeriod As String
            Get
                Return Me._BillPeriod
            End Get
            Set(ByVal value As String)
                If Me._BillPeriod <> value Then
                    Me._BillPeriod = value
                End If
            End Set
        End Property

        Public Property GrpID As String
            Get
                Return Me._GrpID
            End Get
            Set(ByVal value As String)
                If Me._GrpID <> value Then
                    Me._GrpID = value
                End If
            End Set
        End Property

        Public Property GroupName As String
            Get
                Return Me._GroupName
            End Get
            Set(ByVal value As String)
                If Me._GroupName <> value Then
                    Me._GroupName = value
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

        Public Property PtyID As String
            Get
                Return Me._PtyID
            End Get
            Set(ByVal value As String)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property

        Public Property SSN As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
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
        Public Property MemberID As String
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
    Public Shared Function ValidateEmpActive(ByVal pty_id As String, ByVal billPeriod As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retMsg As String = "SUCCESS"
        Dim count As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            query = " SELECT " & _
                        " count(*) " & _
                    " FROM " & _
                        " plan_participants pp,plans p " & _
                    " WHERE " & _
                        " pp.pty_id=" & pty_id &
                        " AND pp.pln_id = p.pln_id " & _
                        " AND TO_DATE('" & billPeriod & "','MM-dd-yyyy') BETWEEN pp.effective_date AND NVL(pp.termination_date,p.termination_date) "

            con.Open()
            cmd = New OracleCommand(query, con)
            count = cmd.ExecuteScalar.ToString
            If count <= 0 Then
                retMsg = "ERROR|Employee does not have any active plans of " & billPeriod
            End If
              
        Catch ex As Exception
            retMsg = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageReceiptBatches(ByVal rec_bch_id As String, ByVal rec_bch_date As String, ByVal bat_desc As String, ByVal gl_date As String, ByVal bnk_acc_id As String, ByVal mode As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, cbr_rec_bch_id As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()

            query = " DECLARE " & _
                        " l_count   NUMBER ; " & _
                    " BEGIN " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                            " INSERT INTO " & _
                                " cobra_receipt_batches( " & _
                                    " cbr_rec_bch_date " & _
                                    " ,description " & _
                                    " ,gl_date " & _
                                    " ,bnk_acc_id) " & _
                                " VALUES( " & _
                                    " :P_CBR_REC_BCH_DATE " & _
                                    " ,:P_DESCRIPTION " & _
                                    " ,:P_GL_DATE " & _
                                    " ,:P_BNK_ACC_ID) " & _
                                " RETURNING " & _
                                    " cbr_rec_bch_id " & _
                                " INTO " & _
                                    " :P_CBR_REC_BCH_ID ; " & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                            " BEGIN " & _
                            " IF :P_CBR_REC_BCH_ID IS NOT NULL THEN " & _
                                " SELECT " & _
                                    " count(*) " & _
                                " INTO " & _
                                    " l_count " & _
                                " FROM " & _
                                    " cobra_receipt_batches " & _
                                " WHERE " & _
                                    " cbr_rec_bch_id = :P_CBR_REC_BCH_ID " & _
                                    " AND exp_bch_id IS NOT NULL ; " & _
                                " IF l_count > 0 THEN " & _
                                    " :P_MESSAGE := 'The batch has receipts that are exported to Accounting System. Can not alter batch' ; " & _
                                    " RETURN ; " & _
                                " END IF ; " & _
                            " END IF ; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := SQLERRM ; " & _
                                    " RETURN ; " & _
                            " END ; " & _
                            " UPDATE " & _
                                " cobra_receipt_batches " & _
                            " SET " & _
                                " cbr_rec_bch_date = :P_CBR_REC_BCH_DATE " & _
                                " ,description = :P_DESCRIPTION " & _
                            " WHERE " & _
                                " cbr_rec_bch_id = :P_CBR_REC_BCH_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " DELETE FROM cobra_receipt_batches WHERE cbr_rec_bch_id = :P_CBR_REC_BCH_ID ; " & _
                        " END IF ; " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := SQLERRM ; " & _
                    " END ; "


            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            cmd.Parameters.Add("P_CBR_REC_BCH_DATE", OracleType.DateTime).Value = IIf(rec_bch_date <> "", rec_bch_date, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar).Value = bat_desc
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = IIf(bnk_acc_id <> "", bnk_acc_id, DBNull.Value)
            cmd.Parameters.Add("P_GL_DATE", OracleType.DateTime).Value = IIf(gl_date <> "", gl_date, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cbr_rec_bch_id = New OracleParameter("P_CBR_REC_BCH_ID", OracleType.Number)
            cbr_rec_bch_id.Direction = Data.ParameterDirection.InputOutput
            cbr_rec_bch_id.Value = IIf(rec_bch_id <> "", rec_bch_id, DBNull.Value)
            cmd.Parameters.Add(cbr_rec_bch_id)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If mode = "INSERT" Then
                    retVal = "SUCCESS|" + mode + "|" + cbr_rec_bch_id.Value.ToString
                Else
                    retVal = "SUCCESS|" & mode
                End If
            Else
                retVal = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            retVal = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageReceipts(ByVal cbr_rec_id As String, ByVal cbr_rec_bch_id As String, ByVal pty_id As String, ByVal amount As String, ByVal doc_num As String, ByVal pym_type As String,
                                          ByVal bil_period As String, ByVal memo As String, ByVal grp_id As String, ByVal rep_loc_id As String, ByVal adj_flag As String, ByVal mode As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, rec_id As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()

            query = " DECLARE " & _
                        " l_count   NUMBER ; " & _
                        " l_rec_bch_month   VARCHAR2(10) ; " & _
                        " l_exp_bch_id  NUMBER ; " & _
                        " l_db_bill_period  DATE ; " & _
                    " BEGIN " & _
                        " IF :P_MODE <> 'DELETE' THEN " & _
                            " /* -- Validate_doc_num_duplicates */ " & _
                            " BEGIN " & _
                                " /* -- Look for any duplicates for the same employee and document number */ " & _
                                " /* -- Exclude the record being checked against for dup; when cbr_rec_id is null, it means the record is not saved yet; if saved already, exclude in dup search */ " & _
                                " SELECT " & _
                                    " count(*) " & _
                                " INTO " & _
                                    " l_count " & _
                                " FROM " & _
                                    " cobra_receipts " & _
                                " WHERE " & _
                                    " pty_id = :P_PTY_ID " & _
                                    " AND document_num = :P_DOCUMENT_NUM " & _
                                    " AND (:P_CBR_REC_ID IS NULL OR (:P_CBR_REC_ID IS NOT NULL AND cbr_rec_id != :P_CBR_REC_ID)) ; " & _
                                    " /* --If there was already a record, error out */ " & _
                                    " IF l_count > 0 THEN " & _
                                        " :P_MESSAGE := 'The check number for this COBRA participant already exists' ; " & _
                                        " RETURN ; " & _
                                    " END IF ; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := SQLERRM ; " & _
                                    " RETURN ; " & _
                            " END ; " & _
                        " END IF ; " & _
                        " IF :P_MODE <> 'INSERT' THEN  " & _
                            " /* -- Pre Update - Validate_rct_change */ " & _
                            " BEGIN " & _
                                " /* -- Validate if the change is allowed */ " & _
                                " SELECT " & _
                                    " TO_CHAR(crb.cbr_rec_bch_date, 'RRRRMM') " & _
                                    " ,crb.exp_bch_id " & _
                                    " ,cr.bill_period " & _
                                " INTO " & _
                                    " l_rec_bch_month " & _
                                    " ,l_exp_bch_id " & _
                                    " ,l_db_bill_period " & _
                                " FROM " & _
                                    " cobra_receipt_batches crb " & _
                                    " JOIN cobra_receipts cr ON (cr.cbr_rec_bch_id = crb.cbr_rec_bch_id) " & _
                                " WHERE " & _
                                    " cr.cbr_rec_id = :P_CBR_REC_ID ; " & _
                                " /* -- See if the bill date is changed */ " & _
                                " IF l_db_bill_period != :P_BILL_PERIOD THEN " & _
                                    " /* -- Allow, Do nothing */ " & _
                                    " NULL ; " & _
                                " ELSE " & _
                                    " /* -- Do not allow cross over month */ " & _
                                    " IF l_rec_bch_month <> TO_CHAR(SYSDATE,'RRRRMM') THEN " & _
                                        " :P_MESSAGE := 'The receipt month has passed. Cannot alter record' ; " & _
                                        " RETURN ; " & _
                                    " END IF ; " & _
                                    " /* -- Do not allow cross over month */ " & _
                                    " IF l_exp_bch_id IS NOT NULL THEN " & _
                                        " :P_MESSAGE := 'The receipt is exported to Accounting System. Cannot alter the record' ; " & _
                                        " RETURN ; " & _
                                    " END IF ; " & _
                                " END IF ; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := SQLERRM ; " & _
                                    " RETURN ; " & _
                            " END ; " & _
                        " END IF ; " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                            " /* -- Pre Insert - Validate_rct_bch_chg */ " & _
                            " BEGIN " & _
                                " IF :P_CBR_REC_BCH_ID IS NOT NULL THEN " & _
                                    " /* -- See if the batch has any receipt exported to accounting */ " & _
                                    " SELECT " & _
                                        " count(*) " & _
                                    " INTO " & _
                                        " l_count " & _
                                    " FROM " & _
                                        " cobra_receipt_batches " & _
                                    " WHERE " & _
                                        " cbr_rec_bch_id = :P_CBR_REC_BCH_ID " & _
                                        " AND exp_bch_id IS NOT NULL ; " & _
                                    " IF l_count > 0 THEN " & _
                                        " :P_MESSAGE := 'The batch has receipts that are exported to Accounting System. Cannot alter batch' ; " & _
                                        " RETURN ; " & _
                                    " END IF ; " & _
                                " END IF ; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    " :P_MESSAGE := SQLERRM ; " & _
                                    " RETURN ; " & _
                            " END ; " & _
                            " /* Insert the needed columns */ " & _
                            " INSERT INTO " & _
                                " cobra_receipts( " & _
                                    " amount " & _
                                    " ,document_num " & _
                                    " ,payment_type " & _
                                    " ,bill_period " & _
                                    " ,pty_id " & _
                                    " ,memo " & _
                                    " ,cbr_rec_bch_id " & _
                                    " ,grp_id " & _
                                    " ,rep_loc_id " & _
                                    " ,adjustment_flag) " & _
                            " VALUES( " & _
                                    " :P_AMOUNT " & _
                                    " ,:P_DOCUMENT_NUM " & _
                                    " ,:P_PAYMENT_TYPE " & _
                                    " ,:P_BILL_PERIOD " & _
                                    " ,:P_PTY_ID " & _
                                    " ,:P_MEMO " & _
                                    " ,:P_CBR_REC_BCH_ID " & _
                                    " ,:P_GRP_ID " & _
                                    " ,:P_REP_LOC_ID " & _
                                    " ,:P_ADJUSTMENT_FLAG) " & _
                            " RETURNING " & _
                                " cbr_rec_id " & _
                            " INTO " & _
                                " :P_CBR_REC_ID ; " & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                            " /* -- Update the needed columns */ " & _
                            " UPDATE " & _
                                " cobra_receipts " & _
                            " SET " & _
                                " adjustment_flag = :P_ADJUSTMENT_FLAG " & _
                                " ,document_num = :P_DOCUMENT_NUM " & _
                                " ,amount = :P_AMOUNT " & _
                                " ,payment_type = :P_PAYMENT_TYPE " & _
                                " ,bill_period = :P_BILL_PERIOD " & _
                                " ,memo = :P_MEMO " & _
                                " ,pty_id = :P_PTY_ID " & _
                                " ,grp_id = :P_GRP_ID " & _
                                " ,rep_loc_id = :P_REP_LOC_ID " & _
                            " WHERE " & _
                                " cbr_rec_id = :P_CBR_REC_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " DELETE FROM cobra_receipts WHERE cbr_rec_id = :P_CBR_REC_ID ; " & _
                        " END IF ; " & _
                        " :P_MESSAGE := 'SUCCESS' ; " & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := SQLERRM ; " & _
                            " ROLLBACK ; " & _
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = IIf(pty_id <> "", pty_id, DBNull.Value)
            cmd.Parameters.Add("P_AMOUNT", OracleType.Number).Value = IIf(amount <> "", amount, DBNull.Value)
            cmd.Parameters.Add("P_DOCUMENT_NUM", OracleType.VarChar).Value = doc_num
            cmd.Parameters.Add("P_PAYMENT_TYPE", OracleType.VarChar).Value = pym_type
            cmd.Parameters.Add("P_BILL_PERIOD", OracleType.DateTime).Value = IIf(bil_period <> "", bil_period, DBNull.Value)
            cmd.Parameters.Add("P_CBR_REC_BCH_ID", OracleType.Number).Value = IIf(cbr_rec_bch_id <> "", cbr_rec_bch_id, DBNull.Value)
            cmd.Parameters.Add("P_MEMO", OracleType.VarChar, 80).Value = memo
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = IIf(grp_id <> "", grp_id, DBNull.Value)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number).Value = IIf(rep_loc_id <> "", rep_loc_id, DBNull.Value)
            cmd.Parameters.Add("P_ADJUSTMENT_FLAG", OracleType.VarChar).Value = adj_flag
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            rec_id = New OracleParameter("P_CBR_REC_ID", OracleType.Number)
            rec_id.Direction = Data.ParameterDirection.InputOutput
            rec_id.Value = IIf(cbr_rec_id <> "", cbr_rec_id, DBNull.Value)
            cmd.Parameters.Add(rec_id)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                If mode = "INSERT" Then
                    retVal = "SUCCESS|" + mode + "|" + rec_id.Value.ToString
                Else
                    retVal = "SUCCESS|" & mode
                End If
            Else
                retVal = "ERROR|" + ErrMsg.Value
            End If

        Catch ex As Exception
            retVal = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
