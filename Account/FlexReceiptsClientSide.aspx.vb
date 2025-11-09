'' Purpose:For FlexReceipts Client Side

''   Who                    When                What  
'' ----------            -----------           -------
'' Santhi                26-Aug-2015            Initial
''
'' Vijayalakshmi          02-Nov-2015            Added page_unload events and filter case sensitive changed in eds selecting event and filter width changed and added Redirect function in pageload
''
'' Santhi                 03-Nov-2015            Remove ShowFilter/HideFilter LinkButton
''
'' Santhi                 30-Dec-2015            Fixed issue in DocumentNum validation, Remove Premium Check# and Prem Chk Amount columns
''
'' Santhi                 01-Jun-2016            Revisit
''
'' Karthik                26-Dec-2016            Implemented F3 option.
'' 
'' Vignesh Babu.S.S       09-Jan-2017            To add F8 option in "rgFlxRecQuery" RadGrid in Query Tab
''
'' Karthik                10-Aug-2017            Added F6 option, removed validate_batch_date, added Hotkeys icon and fixed issue with rcbFlxGroup combobox.
''
'' Sowndarya AN ,         12-Jul-2017            Convert the page into Client Side
'' Krishnamoorthy         
''
'' K. Jusmitha            01-Apr-2020            Cloud Migration - Changed Varchar as char with size 2000
''
'' Abinaya B              24-Sep-2020            Calling FlexReceiptsListReport from ReportsWS.
''
'' Sathesh Kumar K        02-Aug-2024            Updated the Bank Account in GetBankAccount Method
''
''================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.Collections.Generic
Imports System.Web.Services
Imports ReportsWS

Partial Class Account_FlexReceiptsClientSide
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ConnStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsAccount.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        If Page.IsPostBack = False Then
            rdpDate.SelectedDate = Date.Today
            rdiGLDate.SelectedDate = Date.Today
        End If
        If Request("Context") = "View" Then
            ibAddReceipt.Style.Add("display", "none")
            rbSaveReceipt.Style.Add("display", "none")
            rbCancelReceipt.Style.Add("display", "none")
            rbDeleteReceipt.Style.Add("display", "none")
            rgFlexReceipts.MasterTableView.Columns.FindByUniqueName("FlxrecpDelCmdClmn").Visible = False
            rgFlexReceipts.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            hfReqContext.Value = Request("Context")
        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfReportName.Value)
    End Sub

    Protected Sub rgFlexReceipts_Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFlexReceipts.PreRender
        If Request("Context") = "View" Then
            rdpDate.Enabled = False
            rtbDescription.Enabled = False
            rdiGLDate.Enabled = False
            rcbBank.Enabled = False
            rtbBankName.Enabled = False
            Dim cmdItem As GridCommandItem = DirectCast(rgFlexReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton)
            lnkAddBtn.Text = " "
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
            Dim lnkSaveBtn As LinkButton = DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton)
            lnkSaveBtn.Text = " "
            lnkSaveBtn.OnClientClick = "return false"
            lnkSaveBtn.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
            Dim lnkCancelBtn As LinkButton = DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton)
            lnkCancelBtn.Text = " "
            lnkCancelBtn.OnClientClick = "return false"
            lnkCancelBtn.Style.Add("Cursor", "default")
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False

        End If
    End Sub



    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''======================================= Bank Account Combo Box ======================================================''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetBankAccount(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim con As New OracleConnection
        Dim l_ConnStr As New ConnString
        con.ConnectionString = l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ComboAcc As New RadComboBoxData()
        Dim itemdata As New RadComboBoxItemData
        Dim dtAccount As New DataTable
        Dim daAccount As New OracleDataAdapter
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Session Expired"
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboAcc.Items = result.ToArray()
            Return ComboAcc
        End If

        con.Open()
        query = "SELECT  " &
                                    " bac.bnk_acc_id " &
                                    " ,bac.bnk_acc_code   " &
                                    " ,bac.bnk_acc_num   " &
                                    " ,bac.description  " &
                             " FROM   " &
                                    " bank_accounts bac " &
                            " WHERE " &
                                    " bac.bnk_acc_code IN ('FLEX_CHASE','FLEX_MAIN') " &
                             " ORDER BY " &
                                    " bac.bnk_acc_code "
        Try
            cmd = New OracleCommand(query, con)
            daAccount.SelectCommand = cmd
            daAccount.Fill(dtAccount)
            For Each dtRow As DataRow In dtAccount.Rows
                itemdata = New RadComboBoxItemData()
                itemdata.Text = dtRow("bnk_acc_code").ToString()
                itemdata.Value = dtRow("bnk_acc_id").ToString()
                itemdata.Attributes("bnk_acc_num") = dtRow("bnk_acc_num").ToString()
                itemdata.Attributes("description") = dtRow("description").ToString()
                result.Add(itemdata)
            Next
            ComboAcc.Items = result.ToArray()
        Catch ex As Exception
            itemdata = New RadComboBoxItemData()
            itemdata.Text = "Error"
            itemdata.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
            itemdata.Value = "0"
            result.Add(itemdata)
            ComboAcc.Items = result.ToArray()
        Finally
            dtAccount.Dispose()
            daAccount.Dispose()
            con.Close()
            cmd.Dispose()

        End Try
        Return ComboAcc

    End Function

    ''======================================= Receipt Batches(rgReceiptBatch) Begin ======================================================''

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlexReceipts(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of FlexReceiptsClient)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daFlxRec As New OracleDataAdapter
        Dim dsFlxRec As New DataSet()
        Dim FlexReceipts As New System.Collections.Generic.List(Of FlexReceiptsClient)
        Dim l_FlxRec As New FlexReceiptsClient
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FlxRec = New FlexReceiptsClient
            l_FlxRec.ErrMsg = "Session Expired"
            FlexReceipts.Add(l_FlxRec)
            Return FlexReceipts
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "RecBchDate desc", sortExpression)
        If filterExpression <> "" Then
            filterExpression = " WHERE 1 = 1 " & filterExpression
        Else
            filterExpression = ""
        End If

        If filterExpression <> "" Then
            Try

                con.Open()
                query = " SELECT " & _
                                " flx_rec_bch_id        FlxRecBchID " & _
                                " , bnk_acc_id          BankAccID " & _
                                " , rec_bch_date        RecBchDate " & _
                                " , description         Description " & _
                                " , gl_date             GlDate " & _
                         " FROM " & _
                                " flex_receipt_batches " & _
                                filterExpression.ToUpper & _
                                sortExpression

                cmd = New OracleCommand(query, con)
                daFlxRec.SelectCommand = cmd
                daFlxRec.Fill(dsFlxRec)

                For Each drFlxRec As DataRow In dsFlxRec.Tables(0).Rows
                    l_FlxRec = New FlexReceiptsClient
                    l_FlxRec.FlxRecBchID = drFlxRec("FlxRecBchID").ToString
                    l_FlxRec.BankAccID = drFlxRec("BankAccID").ToString

                    If drFlxRec("RecBchDate").ToString <> "" Then
                        l_FlxRec.RecBchDate = Format(drFlxRec("RecBchDate"), "dd-MMM-yy").ToUpper
                    End If

                    l_FlxRec.Description = drFlxRec("Description").ToString

                    If drFlxRec("GlDate").ToString <> "" Then
                        l_FlxRec.GlDate = Format(drFlxRec("GlDate"), "dd-MMM-yy").ToUpper
                    End If

                    l_FlxRec.ErrMsg = "SUCCESS"
                    FlexReceipts.Add(l_FlxRec)
                Next
            Catch ex As Exception
                l_FlxRec = New FlexReceiptsClient
                l_FlxRec.ErrMsg = ex.Message.ToString.Replace("""", "'")
                FlexReceipts.Add(l_FlxRec)
            Finally
                dsFlxRec.Clear()
                daFlxRec.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return FlexReceipts
    End Function
    Public Class FlexReceiptsClient
        Private _ErrMsg As String
        Private _FlxRecBchID As String
        Private _BankAccID As String
        Private _RecBchDate As String
        Private _Description As String
        Private _GlDate As String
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
        Public Property FlxRecBchID As String
            Get
                Return Me._FlxRecBchID
            End Get
            Set(ByVal value As String)
                If Me._FlxRecBchID <> value Then
                    Me._FlxRecBchID = value
                End If
            End Set
        End Property
        Public Property BankAccID As Int32
            Get
                Return _BankAccID
            End Get
            Set(ByVal value As Int32)
                If Me._BankAccID <> value Then
                    Me._BankAccID = value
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
    End Class
    ''======================================= Receipt Batches(rgReceiptBatch) End ======================================================''

    ''======================================= Flex Receipts(rgFlexReceipts) Begin ======================================================''
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetReceipts(ByVal flxrecBatId As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FlexReceipts)
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daflexRec As New OracleDataAdapter
        Dim dsflexRec As New DataSet()
        Dim FlxRecpt As New System.Collections.Generic.List(Of FlexReceipts)
        Dim FlexReceipts As New FlexReceipts
        Dim filterExpVal As String
        Dim l_filterExp As String = ""
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            FlexReceipts = New FlexReceipts
            FlexReceipts.ErrMsg = "Session Expired"
            FlxRecpt.Add(FlexReceipts)
            Return FlxRecpt
        End If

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
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "flx_rec_id", sortExpression)
        Try
            con.Open()
            query = " SELECT * FROM (" & _
                                       " SELECT " & _
                                                 " q.*  " & _
                                                 " , ROW_NUMBER() OVER (" & sortExpression & ") rnum " & _
                                       " FROM ( " & _
                                                "SELECT " & _
                                                            " fr.rep_loc_id " & _
                                                            " , fr.document_num " & _
                                                            " , fr.receipt_type  " & _
                                                            " , fr.flx_rec_id  " & _
                                                            " , fr.flx_rec_bch_id  " & _
                                                            " , fr.amount  " & _
                                                            " , fr.memo  " & _
                                                            " , rl.rep_loc_code  " & _
                                                            " , g.grp_id " & _
                                                            " , g.grp_num  " & _
                                                            " , g.name  " & _
                                                 " FROM " & _
                                                            " flex_receipts fr " & _
                                                            " JOIN reporting_locations rl ON ( rl.rep_loc_id = fr.rep_loc_id ) " & _
                                                            " JOIN groups g ON ( g.grp_id = rl.grp_id ) " & _
                                                 "  WHERE " & _
                                                            " flx_rec_bch_id = :P_FLX_REC_BCH_ID " & _
                                            ") q WHERE 1=1 " & l_filterExp.ToUpper & _
                                    ")"

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_FLX_REC_BCH_ID", OracleType.Number, 10).Value = IIf(flxrecBatId <> "", flxrecBatId, DBNull.Value)
            daflexRec.SelectCommand = cmd
            daflexRec.Fill(dsflexRec)

            For Each dr As DataRow In dsflexRec.Tables(0).Rows
                FlexReceipts = New FlexReceipts
                FlexReceipts.REP_LOC_ID = dr("rep_loc_id").ToString()
                FlexReceipts.DOCUMENT_NUM = dr("document_num").ToString()
                FlexReceipts.RECEIPT_TYPE = dr("receipt_type").ToString()
                FlexReceipts.flx_rec_id = dr("flx_rec_id").ToString()
                FlexReceipts.FLX_REC_BCH_ID = dr("flx_rec_bch_id").ToString()
                FlexReceipts.AMOUNT = String.Format("{0:n2}", dr("amount"))
                FlexReceipts.MEMO = dr("memo").ToString()
                FlexReceipts.REP_LOC_CODE = dr("rep_loc_code").ToString()
                FlexReceipts.GRPID = dr("grp_id").ToString()
                FlexReceipts.GRP_NUM = dr("grp_num").ToString()
                FlexReceipts.name = dr("name").ToString()

                FlexReceipts.ErrMsg = "SUCCESS"
                FlxRecpt.Add(FlexReceipts)
            Next

        Catch ex As Exception
            FlexReceipts = New FlexReceipts
            FlexReceipts.ErrMsg = ex.Message.Replace("""", "'")
            FlxRecpt.Add(FlexReceipts)
        Finally
            dsflexRec.Clear()
            daflexRec.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return FlxRecpt
    End Function
    Public Class FlexReceipts
        Private _ErrMsg As String
        Private _REP_LOC_ID As String
        Private _DOCUMENT_NUM As String
        Private _RECEIPT_TYPE As String
        Private _flx_rec_id As String
        Private _FLX_REC_BCH_ID As String
        Private _AMOUNT As String
        Private _MEMO As String
        Private _REP_LOC_CODE As String
        Private _GRPID As String
        Private _GRP_NUM As String
        Private _name As String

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

        Public Property REP_LOC_ID As String
            Get
                Return Me._REP_LOC_ID
            End Get
            Set(ByVal value As String)
                If Me._REP_LOC_ID <> value Then
                    Me._REP_LOC_ID = value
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

        Public Property RECEIPT_TYPE As String
            Get
                Return Me._RECEIPT_TYPE
            End Get
            Set(ByVal value As String)
                If Me._RECEIPT_TYPE <> value Then
                    Me._RECEIPT_TYPE = value
                End If
            End Set
        End Property

        Public Property flx_rec_id As String
            Get
                Return Me._flx_rec_id
            End Get
            Set(ByVal value As String)
                If Me._flx_rec_id <> value Then
                    Me._flx_rec_id = value
                End If
            End Set
        End Property

        Public Property FLX_REC_BCH_ID As String
            Get
                Return Me._FLX_REC_BCH_ID
            End Get
            Set(ByVal value As String)
                If Me._FLX_REC_BCH_ID <> value Then
                    Me._FLX_REC_BCH_ID = value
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

        Public Property GRPID As String
            Get
                Return Me._GRPID
            End Get
            Set(ByVal value As String)
                If Me._GRPID <> value Then
                    Me._GRPID = value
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
    End Class
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageFlexReceiptsXML(ByVal FlexReceiptsXML As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim flex_rct_Id As New OracleParameter
        Dim flex_rec_bch_id As New OracleParameter
        Dim query As String = ""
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
            Dim tempbuf As Byte() = encoding.GetBytes(FlexReceiptsXML)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()

            query = " BEGIN " & _
                     " FOR flxrcp_rec  IN " & _
                                              " ( " & _
                                                      " SELECT " & _
                                                              " TRIM(EXTRACTVALUE(VALUE(X),'flx_rcp/flx_rec_id'))	                                     flx_rec_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'flx_rcp/receipt_type'))	                                 receipt_type " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'flx_rcp/doc_num'))	                                     document_num " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'flx_rcp/rep_loc_id'))		                                 rep_loc_id" & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'flx_rcp/flx_rec_bch_id'))	                                 flx_rec_bch_id " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'flx_rcp/amount'))	                                         amount " & _
                                                              " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/flx_rcp/memo')))		     memo " & _
                                                              " , TRIM(EXTRACTVALUE(VALUE(X),'flx_rcp/opmode'))	                                         opmode " & _
                                                      " FROM " & _
                                                          " TABLE(XMLSequence(XMLTYPE(:P_FLEX_RECPT_XML).EXTRACT('flex_recpts/flx_rcp'))) X " & _
                                                  " ) " & _
                                              " LOOP " & _
                                                  " IF flxrcp_rec.opmode = 'INSERT' THEN " & _
                                                        " BEGIN " & _
                                                                " IF flxrcp_rec.flx_rec_bch_id IS NOT NULL THEN " & _
                                                                    " flx_rct_pkg.val_flx_rct_bch_chg(flxrcp_rec.flx_rec_bch_id) ; " & _
                                                                " END IF ; " & _
                                                                 " EXCEPTION " & _
                                                                  " WHEN OTHERS THEN " & _
                                                                   " :P_MESSAGE := SQLERRM ; " & _
                                                                    " RETURN ; " & _
                                                        " END ; " & _
                                                          " INSERT INTO  " & _
                                                              " flex_receipts " & _
                                                                  " ( " & _
                                                                      "  receipt_type " & _
                                                                      " , amount " & _
                                                                      " , document_num " & _
                                                                      " , memo " & _
                                                                      " , flx_rec_bch_id " & _
                                                                      " , rep_loc_id " & _
                                                                  " ) " & _
                                                           " VALUES ( " & _
                                                                      " flxrcp_rec.receipt_type " & _
                                                                      " , flxrcp_rec.amount " & _
                                                                      " , flxrcp_rec.document_num " & _
                                                                      " , flxrcp_rec.memo " & _
                                                                      " , flxrcp_rec.flx_rec_bch_id  " & _
                                                                      " , flxrcp_rec.rep_loc_id " & _
                                                                  " )  ; " & _
                                                  " ELSIF flxrcp_rec.opmode = 'UPDATE' THEN " & _
                                                       " BEGIN " & _
                                                                " IF flxrcp_rec.flx_rec_id IS NOT NULL THEN " & _
                                                                    " flx_rct_pkg.val_flx_rct_chg(flxrcp_rec.flx_rec_id) ; " & _
                                                                " END IF ; " & _
                                                                " EXCEPTION " & _
                                                                  " WHEN OTHERS THEN " & _
                                                                   " :P_MESSAGE := SQLERRM ; " & _
                                                                    " RETURN ; " & _
                                                        " END ; " & _
                                                      " UPDATE " & _
                                                              " flex_receipts " & _
                                                      " SET " & _
                                                              " amount                     = flxrcp_rec.amount" & _
                                                              " , receipt_type             = flxrcp_rec.receipt_type " & _
                                                              " , document_num             = flxrcp_rec.document_num " & _
                                                              " , memo                     = flxrcp_rec.memo " & _
                                                              " , rep_loc_id               = flxrcp_rec.rep_loc_id " & _
                                                      " WHERE " & _
                                                             " flx_rec_id   = flxrcp_rec.flx_rec_id ; " & _
                                                  " ELSIF flxrcp_rec.opmode  = 'DELETE' THEN " & _
                                                        " BEGIN " & _
                                                                " IF flxrcp_rec.flx_rec_id IS NOT NULL THEN " & _
                                                                    " flx_rct_pkg.val_flx_rct_chg(flxrcp_rec.flx_rec_id) ; " & _
                                                                " END IF ; " & _
                                                                " EXCEPTION " & _
                                                                  " WHEN OTHERS THEN " & _
                                                                   " :P_MESSAGE := SQLERRM ; " & _
                                                                    " RETURN ; " & _
                                                        " END ; " & _
                                                      " DELETE FROM flex_receipts WHERE flx_rec_id  = flxrcp_rec.flx_rec_id ; " & _
                                                  " END IF ; " & _
                                              " END LOOP ; " & _
                                           " :P_MESSAGE := 'SUCCESS' ; " & _
                                      " EXCEPTION " & _
                                          " WHEN OTHERS THEN " & _
                                          " :P_MESSAGE := 'ERROR IN MNG_FLEX_RECEIPTS - '|| SQLERRM ; " & _
                                          " ROLLBACK; " & _
                                      " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_FLEX_RECPT_XML", OracleType.Clob).Value = templob
            flex_rec_bch_id = New OracleParameter("P_FLX_REC_BCH_ID", OracleType.Number, 10)
            flex_rec_bch_id.Direction = Data.ParameterDirection.Input
            cmd.Parameters.Add(flex_rec_bch_id)
            flex_rct_Id = New OracleParameter("P_FLX_REC_ID", OracleType.Number, 10)
            flex_rct_Id.Direction = Data.ParameterDirection.Input
            cmd.Parameters.Add(flex_rct_Id)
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
    <WebMethod(EnableSession:=True)>
    Public Shared Function validateDocNum(ByVal flx_rec_id As String, ByVal rep_loc_id As String, ByVal doc_num As String, ByVal index As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim retVal As String = "SUCCESS"
        Dim whereCond As String = ""
        Dim message As New OracleParameter

        Try

            query = " BEGIN " &
                        " /* -- The document number should not be duplicated for a given */ " &
                        " /* -- interface party number (thru reporting location) */ " &
                        " IF flx_rct_pkg.flx_doc_num_is_dup(:P_DOCUMENT_NUM, :P_REP_LOC_ID, :P_FLX_REC_ID) = ecs_pkg.const_true THEN " &
                        " /*--Message*/ " &
                           " :P_MESSAGE := 'The check number can not be duplicated for this Location.  Please suffix the number with MM-DD-YYYY ' ;" &
                           " RETURN ; " &
                        " ELSE " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                            " RETURN ; " &
                        " END IF ; " &
                        " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                   " :P_MESSAGE := SQLERRM ; " &
                                   " RETURN ; " &
                        " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DOCUMENT_NUM", OracleType.VarChar).Value = doc_num.ToUpper
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.VarChar).Value = rep_loc_id
            cmd.Parameters.Add("P_FLX_REC_ID", OracleType.VarChar).Value = flx_rec_id
            message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            message.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(message)
            cmd.ExecuteNonQuery()
            message.Value = message.Value.ToString().Trim()
            If message.Value <> "SUCCESS" Then
                retVal = message.Value + "|" + index
            End If

        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'") + "|" + index
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return retVal
    End Function
    'Added - Calling TelerikReport (FlexReceiptsList) From ReportsWS  24-Sep-2020   Abinaya B'
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunFlexReceiptsListReport(ByVal param As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"),
                                                    HttpContext.Current.Session("login_pwd"), "BS", "FlexReceiptsList", param, "pdf")
        Return OutFileName
    End Function

    ''======================================= Flex Receipts(rgFlexReceipts) End ======================================================''

    ''======================================= Receipt Batches ======================================================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceiptBatches(ByVal flxrecBatId As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If


        Try
            con.Open()
            query = " SELECT " & _
                                 " frb.bnk_acc_id            BankAccID " & _
                                 " , frb.rec_bch_date        RecBchDate " & _
                                 " , frb.description         Description " & _
                                 " , frb.gl_date             GlDate " & _
                                 " , ba.bnk_acc_code " & _
                                 " , ba.description         descrp " & _
                          " FROM " & _
                                 " flex_receipt_batches frb" & _
                                 " JOIN bank_accounts ba ON (ba.bnk_acc_id = frb.bnk_acc_id) " & _
                          " WHERE " & _
                                 " flx_rec_bch_id =" & flxrecBatId



            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("RecBchDate").ToString + "|" + dr("Description").ToString + "|" + dr("GlDate").ToString + "|" + dr("BankAccID").ToString + "|" + dr("bnk_acc_code").ToString + "|" + dr("descrp").ToString
                dr.Close()
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function
    <WebMethod(EnableSession:=True)> _
    Public Shared Function BatchOperation(ByVal mode As String, ByVal recBatId As String, ByVal recBatDate As String, ByVal desc As String, ByVal GLDate As String, ByVal bankId As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_flx_bch_id As New OracleParameter
        Dim ErrMsg As OracleParameter
        Dim query As String = ""
        Dim msg As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " BEGIN " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                            " INSERT INTO " & _
                                " flex_receipt_batches ( " & _
                                    " rec_bch_date " & _
                                    " ,description " & _
                                    " , gl_date " & _
                                    " , bnk_acc_id " & _
                                " ) " & _
                            " VALUES ( " & _
                                " :P_REC_BCH_DATE " & _
                                " , :P_DESCRIPTION " & _
                                " , :P_GL_DATE " & _
                                " , :P_BNK_ACC_ID " & _
                                " )  " & _
                            " RETURNING " & _
                                " flx_rec_bch_id " & _
                            " INTO " & _
                                " :P_FLX_REC_BCH_ID ; " & _
                        " ELSIF :P_MODE = 'UPDATE' THEN " & _
                            " UPDATE " & _
                                    " flex_receipt_batches " & _
                            " SET " & _
                                    " rec_bch_date  = :P_REC_BCH_DATE " & _
                                    " , description = :P_DESCRIPTION " & _
                            " WHERE " & _
                                    " flx_rec_bch_id = :P_FLX_REC_BCH_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " DELETE FROM flex_receipt_batches WHERE flx_rec_bch_id = :P_FLX_REC_BCH_ID ; " & _
                        " END IF ;  " & _
                            " :P_MESSAGE := 'SUCCESS' ; " & _
                     " EXCEPTION " & _
                        " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'PROBLEM IN MANAGING FLEX_RECEIPT_BATCHES -' || SQLERRM; " & _
                            " ROLLBACK; " & _
                    " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_flx_bch_id = New OracleParameter("P_FLX_REC_BCH_ID", OracleType.Number, 10)
            l_flx_bch_id.Direction = ParameterDirection.InputOutput
            If recBatId = "" Then
                l_flx_bch_id.Value = DBNull.Value
            Else
                l_flx_bch_id.Value = recBatId
            End If
            cmd.Parameters.Add(l_flx_bch_id)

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

            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = desc
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = "SUCCESS|" + l_flx_bch_id.Value.ToString + "|" + mode
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Return "ERROR|" + ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    ''======================================== Query Tab =======================================================''
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetFlxRecQuery(ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FlxRecQuery)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdFlxQuery As New OracleCommand
        Dim daFlxQuery As New OracleDataAdapter
        Dim dsFlxQuery As New DataSet
        Dim FlxQuery As New FlxRecQuery
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim FlxQueryList As New System.Collections.Generic.List(Of FlxRecQuery)
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            FlxQuery = New FlxRecQuery
            FlxQuery.ErrMsg = "Session Expired"
            FlxQueryList.Add(FlxQuery)
            Return FlxQueryList
        End If

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "RecBchDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " RecBchDate ", sortExpression)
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
                                                                        "  ) " & _
                                                                        " q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                                                "  ) " & _
                                                    " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmdFlxQuery = New OracleCommand(query, con)
            daFlxQuery.SelectCommand = cmdFlxQuery
            daFlxQuery.Fill(dsFlxQuery)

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
End Class
