'=====================================================================================
'' Purpose : To Enter Commission Receipts
''
'' User Controls used:
''

'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
'' ucSearchCommGroups                       Yogesh
'' ucCommGroupForGrid                       Prasanna    
'' ucAttchement                             Anandhi 

''================================================================================================
'' Modification History :
''
''   Who                               When                What  
'' -------------------------------------------------------------------------------------------
''  Vigneshwari,Jaiyanthi             13-Oct-2015           Initial
''
''  Jaiyanthi                         05-Apr-2016           Up And Down Arrow Enabled in Apply Tab,Set Focus to Group Name.
''
''  Jaiyanthi                         26-May-2016           In Receipts tab: set alert while tab Click and add new button in RadDataForm,
''                                                          if there is any changes in rgCommReceipts.In Apply Tab Attachment ucVWAttachments is used
''                                                          after clicking save button Clear filter is enabled,delete coloumn is rearranged as first column
''                                                          In Page Prerender CurrentFilterValue is Checked to set current filter function.
''
''  Jaiyanthi                        17-Jun-2016            ucVWAttachments.ascx removed in Apply tab.Replaced with ucAttachment.ascx
''
''  Jaiyanthi                        20-Jun-2016            ucVWAttachments.ascx added in Apply tab.
''
''  Jaiyanthi                        20-Jun-2016            In Apply Tab : Set Focus on Group Name When Getting Records implemented in rgApplication_OnGridCreated.
''                                                          After clicking save button filter expression is removed. when delete button is clicked validations written in javascript to check changes.
''                                                          In search window added check box- Show All to view carriers.
''
'' Jaiyanthi                         14-Jul-2016            In Query and Receivables tab All Date Columns default filtering set to Between.
''
'' Jaiyanthi                         29-Jul-2016            In Receipts Tab,EDSCommissionReceipts_Updating UnApplied Amount Calculation rounding off Problem solved.
''
'' Jaiyanthi                         05-Aug-2016            In Apply Tab Enter Key issue fixed in searching Receipts.In Receivable Tab Added filtering option Policy number is added.
''
'' Karthik                           28-Oct-2016            Changed ucAttachment, ucVWAttachments to ucClientAttachments and related changes.
''
'' Vignesh Babu.S.S                  20-Oct-2016            To Add Ajax Loading Panel in Print Button.
''
'' Balkis                            22-Dec-2016            Modified named routine in SaveReceivables function.
''
'' Vignesh Babu.S.S                  04-Jan-2017            To add F8 Option for multi column filtering in Query And Receivables Tab’s
''
'' Malathy,
'' shabitha,                         13-Jan-2017            Changed the page into ClientSide.
'' vignesh Babu,
'' Nandhinidevi 
''
'' Malathy                          16-Feb-2017             Added View for this page
''
'' Malathy                          17-Feb-2017             After clicking save button Clear the filter values
''
'' Malathy                          21-Feb-2017             Apply Tab - Call BindUnappAmt() in refersh button click, Added F7 key for Clear filter
''
'' Balkis,                          17-Apr-2017             Bind rgOpenReceivable grid in Apply tab without filter condition (Remove the mandatory of filter condition to bind this grid).
'' Vignesh Babu.S.S                                         Apply Tab - Modified the "Date" and "End Date" Column as "GridDateTimeColumn" for Filter convenience.
''
'' Vignesh Babu.S.S                 20-Apr-2017             To set bank combobox default item and clear button in Receipts Tab,
''                                                          To set focus in Group Name column filter textbox while clear filter or refresh or Bind
'' Vignesh Babu.S.S                 21-Apr-2017             To set focus in Group Name Item text box while bind the record
''
'' Vignesh Babu.S.S                 25-Apr-2017             To add F3,F4,F6 option in Receipts Tab Batch Edit Grid.
''
'' Vignesh Babu.S.S                 26-Apr-2017             To fix AutoComplete issue in Carrier Combobox in Receipts Tab.
''
'' Karthik                          01-May-2017             Changed order by clause in BindCommReceiptHdrs function and corresponding changes while forming XML.
''
'' Karthik                          05-May-2017             Fixed issue with F4 option.
''
'' Karthik                          16-May-2017             Fixed issue with F4 option validation.
'' 
'' Shabitha S                       19-June-2017            Fixed the issue in amount Column.
''
'' Priyanka.C.S.                    22-Jun-2017             Added Clear Button in Apply Tab.
''
'' Nandhinidevi                     06-Oct-2017             Fixed Issue in date filter Format and paging implementation For Applied Receivables in query tab .
''
'' Nandhinidevi                     25-Oct-2017             Set focus on Carrier DropDown when press F4 in Receipts Tab 
''                                                          and Bch date CurrentFilter Function change into EqualTo in Query Tab.
'' Nandhinidevi                     09-Nov-2017             Batch date Column in Query tab changed to GridDataTimeColumn.
'' 
'' Nathiya                          01-Mar-2018             Removed Headcount column in Apply tab.
''
'' K.Jusmitha                       21-Aug-2018             Added "imgExportToPdf" button For Applied Receivables in query tab to get the report.
''
'' Rajaganapathy P                  21-Dec-2018             Restrict f4,f6 for ViewCommissionReceipts.
''
'' ArunPrasad                       22-Jan-2019             Removed the key codes 8 and 46 in OnKeyDown() function to allow editable with the arrow keys, backspace and delete in Group Name, Actual Premium and Actual Comm columns.

''Muralidharan N                    10-May-2019             Rdf to Trdx Conversion and Trdx Report calling via New Webservice call.
''
'' Saranya R                        31-Mar-2020             Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size – Oracle cloud Migration
''
'' Sathish Kumar S,                 25-FEB-2020             Trdx Report calling via New Webservice call.
'' Sruthi V
''
'' Mahalakshmi S                    22-Mar-2021             Removed space in BindCommOpenReceiptBatches() function.             
''====================================================================================================================================================================================                   
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.IO
Imports System.Web
Imports System.Data
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports ReportsWS

Partial Class Commission_CommissionReceipts
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        Dim rcbGroupName As RadComboBox = TryCast(ucCommGroupForGrid.FindControl("rcbCommGroups"), RadComboBox)
        rcbGroupName.Width = Unit.Pixel(320)

        If Page.IsPostBack = False Then
            rdpGlDate.SelectedDate = Date.Today
        End If

        If Request("Context") = "View" Then
            imgAddReceipt.Style.Add("display", "none")
            rbSave.Style.Add("display", "none")
            rbCancel.Style.Add("display", "none")
            rbDelete.Style.Add("display", "none")
            rgCommReceipts.MasterTableView.Columns.FindByUniqueName("DelReceipt").Visible = False
            rgCommReceipts.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
            rgOpenReceivable.MasterTableView.Columns.FindByUniqueName("Delete").Visible = False
            hfReqContext.Value = Request("Context")

        End If
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    ''===================== Receipts Tab - Begin ======================''

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommissionBatches(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CommReceipts)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCommRec As New OracleDataAdapter
        Dim dsCommRec As New DataSet()
        Dim CommReceipts As New System.Collections.Generic.List(Of CommReceipts)
        Dim l_CommRec As New CommReceipts
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "RecBchDate desc", sortExpression)
        filterExpression = " WHERE 1 = 1 " & filterExpression

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        If filterExpression <> "" Then
            Try
                query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() commBatchRowCount" &
                                                        " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                    " FROM ( " &
                                                   " SELECT " &
                                                            "   comm_rec_bch_id     CommRecBchID " &
                                                            " , cash_comm_acc_id    BankAccID " &
                                                            " , rec_bch_date        RecBchDate " &
                                                            " , description         Description " &
                                                            " , gl_date             GlDate " &
                                                     " FROM " &
                                                            " comm_receipt_batches " &
                                                          " ) q " & filterExpression.ToUpper &
                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmd = New OracleCommand(query, con)
                daCommRec.SelectCommand = cmd
                daCommRec.Fill(dsCommRec)

                For Each drCommRec As DataRow In dsCommRec.Tables(0).Rows
                    l_CommRec = New CommReceipts
                    l_CommRec.CommRecBchID = drCommRec("CommRecBchID").ToString
                    l_CommRec.BankAccID = drCommRec("BankAccID").ToString
                    If drCommRec("RecBchDate").ToString <> "" Then
                        l_CommRec.RecBchDate = Format(drCommRec("RecBchDate"), "dd-MMM-yy").ToUpper
                    End If

                    l_CommRec.Description = drCommRec("Description").ToString

                    If drCommRec("GlDate").ToString <> "" Then
                        l_CommRec.GlDate = Format(drCommRec("GlDate"), "dd-MMM-yy").ToUpper
                    End If
                    l_CommRec.RowCount = drCommRec("commBatchRowCount").ToString
                    l_CommRec.ErrMsg = "SUCCESS"
                    CommReceipts.Add(l_CommRec)
                Next
            Catch ex As Exception
                l_CommRec = New CommReceipts
                l_CommRec.ErrMsg = ex.Message.ToString.Replace("""", "'")
                CommReceipts.Add(l_CommRec)
            Finally
                dsCommRec.Clear()
                daCommRec.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return CommReceipts
    End Function

    Public Class CommReceipts
        Private _CommRecBchID As Int32
        Private _BankAccID As Int32
        Private _RecBchDate As String
        Private _Description As String
        Private _GlDate As String
        Private _RowCount As Integer
        Private _ErrMsg As String

        Public Property CommRecBchID As Int32
            Get
                Return _CommRecBchID
            End Get
            Set(ByVal value As Int32)
                If Me._CommRecBchID <> value Then
                    Me._CommRecBchID = value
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

        Public Property GlDate() As String
            Get
                Return Me._GlDate
            End Get
            Set(ByVal value As String)
                If Me._GlDate <> value Then
                    Me._GlDate = value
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
    End Class

    '' function to validate duplicate of same docnum,amount,ptyid
    <WebMethod(EnableSession:=True)>
    Public Shared Function ValidateAmount(ByVal comm_rec_hdr_id As String, ByVal amount As String, ByVal docnum As String, ByVal ptyId As String, ByVal index As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Validatequery As String = ""
        Dim ValidateCount As String = ""
        Dim retVal As String = "SUCCESS"
        Dim whereCond As String = ""
        Try
            If comm_rec_hdr_id <> "" Then
                whereCond = " AND comm_receipt_hdrs.comm_rec_hdr_id <> " & comm_rec_hdr_id
            End If

            Validatequery = " SELECT  " &
                                    " COUNT(*)  " &
                            " FROM " &
                                    " comm_receipt_hdrs" &
                           "  WHERE  " &
                                    " carrier_pty_id = " & ptyId &
                                    " AND doc_num = '" & docnum & "'" &
                                    " AND amount =   " & amount & "" & whereCond

            con.Open()
            cmd = New OracleCommand(Validatequery, con)
            ValidateCount = cmd.ExecuteScalar
            If ValidateCount > 0 Then
                retVal = "This receipt is a duplicate entry.  Please verify" + "|" + index
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'") + "|" + index
        Finally
            cmd.Dispose()
            con.Close()

        End Try
        Return retVal
    End Function

    '' Modified By Vignesh Babu.S.S on 04-18-2017
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGLAccount(ByVal context As RadComboBoxContext) As RadComboBoxData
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

        If context("matchStr") <> "" Then
            matchString = " AND comm_gl_number LIKE '" & context("matchStr").ToString.ToUpper & "%'"
        End If

        query = " SELECT " &
                        " Description " &
                        ", comm_acc_id " &
                        ",  comm_gl_number " &
                " FROM " &
                        " comm_interface_accounts " &
                " WHERE " &
                "   1=1 " & matchString &
                " ORDER BY " &
                        " comm_gl_number "


        Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable()

        Try
            con.Open()
            da.Fill(dt)

            For Each dtRow As DataRow In dt.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("comm_gl_number").ToString()
                itemData.Value = dtRow("comm_acc_id").ToString()
                itemData.Attributes("Description") = dtRow("Description").ToString()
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


    <WebMethod(EnableSession:=True)>
    Public Shared Function BatchOperation(ByVal mode As String, ByVal recBatId As String, ByVal recBatDate As String, ByVal desc As String, ByVal GLDate As String, ByVal bankId As String) As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim retVal As String = "SUCCESS"
        Dim ErrMsg, comm_rec_bat_id As New OracleParameter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backst_comm_pkg.mng_comm_rec_bch", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_REC_BCH_DATE", OracleType.DateTime).Value = IIf(recBatDate <> "", recBatDate, DBNull.Value)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = desc
            cmd.Parameters.Add("P_GL_DATE", OracleType.DateTime).Value = IIf(GLDate <> "", GLDate, DBNull.Value)
            cmd.Parameters.Add("P_CASH_COMM_ACC_ID", OracleType.Number, 10).Value = IIf(bankId <> "", bankId, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            comm_rec_bat_id = New OracleParameter("P_COMM_REC_BCH_ID", OracleType.Number)
            comm_rec_bat_id.Direction = Data.ParameterDirection.InputOutput
            comm_rec_bat_id.Value = IIf(recBatId <> "", recBatId, DBNull.Value)
            cmd.Parameters.Add(comm_rec_bat_id)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                retVal = "SUCCESS|" + comm_rec_bat_id.Value.ToString + "|" + mode
            Else
                retVal = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            Return "ERROR : " & ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return retVal
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetReceiptBatches(ByVal recBatId As String) As String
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
            query = " SELECT " &
                                "   crb.cash_comm_acc_id    BankAccID " &
                                " , crb.rec_bch_date        RecBchDate " &
                                " , crb.description         Description " &
                                " , crb.gl_date             GlDate " &
                                " , cia.comm_gl_number      GlNumber " &
                                " , cia.description         BnkDescription " &
                         " FROM " &
                                " comm_receipt_batches crb " &
                                " JOIN comm_interface_accounts cia  ON   (cia.comm_acc_id = crb.cash_comm_acc_id) " &
                         " WHERE " &
                                " crb.comm_rec_bch_id = " & recBatId



            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("BankAccID").ToString + "|" + dr("RecBchDate").ToString + "|" + dr("Description").ToString + "|" + dr("GlDate").ToString + "|" + dr("GlNumber").ToString + "|" + dr("BnkDescription").ToString
                dr.Close()
            End If

        Catch ex As Exception
            result = "ERROR : " + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindCommReceiptHdrs(ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal recBatId As String, ByVal sortExpression As String, ByVal filterExpression As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of CommReceiptHdrs)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim CommReceiptHdrs As New System.Collections.Generic.List(Of CommReceiptHdrs)
        Dim l_CommRecHdrs As New CommReceiptHdrs
        Dim query As String = String.Empty, filterExpVal As String
        Dim l_filterExp As String = ""
        Dim fromRecNo, toRecNo As Integer
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))


        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression & " ,commRecHdrID desc "
        Else
            sortExpression = " ORDER BY commRecHdrID desc "
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + (pageSize - 1)

        For Each expression As GridFilterExpression In filterExpression

            If expression.FieldName = "docDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            If expression.FieldName = "receivedDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If
            If expression.FieldName = "stmtDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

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
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() commReceiptRowCount" &
                                                        " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                    " FROM ( " &
                                                   " SELECT * FROM (SELECT " &
                        " crh.comm_rec_hdr_id   commRecHdrID  " &
                        " , crh.doc_num	        docNum " &
                        " , crh.payment_type	paymentType " &
                        " , crh.amount		    amount	 " &
                        " , crh.document_date	docDate	 " &
                        " , crh.received_date	receivedDate " &
                        " , crh.statement_date	stmtDate " &
                        " , crh.carrier_pty_id	carrierPtyID	 " &
                        " , pty.name		    partiesName " &
                        " , pty.pty_num	        PartiesNum " &
                        " , crh.comm_rec_bch_id commRecBchID " &
                    " FROM " &
                        " comm_receipt_hdrs     crh  " &
                    " JOIN parties pty ON ( crh.carrier_pty_id = pty.pty_id ) ) " &
                    " ) q WHERE commRecBchID = :P_COMM_REC_BCH_ID " & l_filterExp.ToUpper &
            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_COMM_REC_BCH_ID", OracleType.Number, 10).Value = IIf(recBatId <> "", recBatId, DBNull.Value)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drCommRecHdr As DataRow In ds.Tables(0).Rows
                l_CommRecHdrs = New CommReceiptHdrs
                l_CommRecHdrs.commRecHdrID = drCommRecHdr("commRecHdrID").ToString
                l_CommRecHdrs.docNum = drCommRecHdr("docNum").ToString
                l_CommRecHdrs.paymentType = drCommRecHdr("paymentType").ToString
                l_CommRecHdrs.amount = String.Format("{0:n2}", drCommRecHdr("amount"))
                If drCommRecHdr("docDate").ToString <> "" Then
                    l_CommRecHdrs.docDate = Format(drCommRecHdr("docDate"), "MM-dd-yyyy").ToUpper
                End If
                If drCommRecHdr("receivedDate").ToString <> "" Then
                    l_CommRecHdrs.receivedDate = Format(drCommRecHdr("receivedDate"), "MM-dd-yyyy").ToUpper
                End If
                If drCommRecHdr("stmtDate").ToString <> "" Then
                    l_CommRecHdrs.stmtDate = Format(drCommRecHdr("stmtDate"), "MM-dd-yyyy").ToUpper
                End If
                l_CommRecHdrs.carrierPtyID = drCommRecHdr("carrierPtyID").ToString
                l_CommRecHdrs.partiesName = drCommRecHdr("partiesName").ToString
                l_CommRecHdrs.PartiesNum = drCommRecHdr("PartiesNum").ToString
                l_CommRecHdrs.RowCount = drCommRecHdr("commReceiptRowCount").ToString
                l_CommRecHdrs.ErrMsg = "SUCCESS"
                CommReceiptHdrs.Add(l_CommRecHdrs)
            Next

        Catch ex As Exception
            l_CommRecHdrs = New CommReceiptHdrs
            l_CommRecHdrs.ErrMsg = ex.Message.ToString.Replace("""", "'")
            CommReceiptHdrs.Add(l_CommRecHdrs)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return CommReceiptHdrs
    End Function

    Public Class CommReceiptHdrs
        Private _commRecHdrID As Int32
        Private _docNum As String
        Private _paymentType As String
        Private _amount As String
        Private _docDate As String
        Private _receivedDate As String
        Private _stmtDate As String
        Private _carrierPtyID As Int32
        Private _partiesName As String
        Private _PartiesNum As String
        Private _RowCount As Integer
        Private _ErrMsg As String

        Public Property commRecHdrID As Int32
            Get
                Return _commRecHdrID
            End Get
            Set(ByVal value As Int32)
                If Me._commRecHdrID <> value Then
                    Me._commRecHdrID = value
                End If
            End Set
        End Property

        Public Property docNum As String
            Get
                Return _docNum
            End Get
            Set(ByVal value As String)
                If Me._docNum <> value Then
                    Me._docNum = value
                End If
            End Set
        End Property

        Public Property paymentType As String
            Get
                Return _paymentType
            End Get
            Set(ByVal value As String)
                If Me._paymentType <> value Then
                    Me._paymentType = value
                End If
            End Set
        End Property

        Public Property amount As String
            Get
                Return _amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property

        Public Property docDate As String
            Get
                Return _docDate
            End Get
            Set(ByVal value As String)
                If Me._docDate <> value Then
                    Me._docDate = value
                End If
            End Set
        End Property

        Public Property receivedDate As String
            Get
                Return _receivedDate
            End Get
            Set(ByVal value As String)
                If Me._receivedDate <> value Then
                    Me._receivedDate = value
                End If
            End Set
        End Property

        Public Property stmtDate As String
            Get
                Return _stmtDate
            End Get
            Set(ByVal value As String)
                If Me._stmtDate <> value Then
                    Me._stmtDate = value
                End If
            End Set
        End Property

        Public Property carrierPtyID As Int32
            Get
                Return _carrierPtyID
            End Get
            Set(ByVal value As Int32)
                If Me._carrierPtyID <> value Then
                    Me._carrierPtyID = value
                End If
            End Set
        End Property

        Public Property partiesName As String
            Get
                Return _partiesName
            End Get
            Set(ByVal value As String)
                If Me._partiesName <> value Then
                    Me._partiesName = value
                End If
            End Set
        End Property

        Public Property PartiesNum As String
            Get
                Return _PartiesNum
            End Get
            Set(ByVal value As String)
                If Me._PartiesNum <> value Then
                    Me._PartiesNum = value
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

    End Class


    ''function to get parties in Receipts tab
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""


        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                                    " p.name || NVL2(p.first_name, ', ' || p.first_name, '') || ' (' || p.pty_num || ') ' PartyName " &
                                    " , p.fid_ssn " &
                                    " , p.name  " &
                                    " , p.pty_id   " &
                                    " , p.pty_num " &
                                " FROM  " &
                                        " parties                  p  " &
                                " WHERE " &
                                        String.Format(" EXISTS ( " &
                                                " SELECT " &
                                                    " 1 " &
                                                " FROM " &
                                                    " party_usages              pu " &
                                                    " JOIN party_types          pt            ON         ( pt.pty_typ_id = pu.pty_typ_id ) " &
                                                " WHERE " &
                                                    " pu.pty_id = p.pty_id " &
                                                    " AND pt.pty_typ_code IN ({0}) " &
                                            " ) " &
                                            " AND ( " &
                                                 " p.name like '{1}' " &
                                                " OR p.pty_num like '{1}' " &
                                            " ) ", context("partyTypes"), matchStr) &
                                        " ORDER BY " &
                                                " p.name "



            Dim con As New OracleConnection
            Dim l_connStr As New ConnString
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 150
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtParty.Rows(DataItem)("name").ToString()
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtParty.Rows(DataItem)("fid_ssn").ToString())
                    itemData.Attributes.Add("pty_num", dtParty.Rows(DataItem)("pty_num").ToString())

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
                dtParty.Dispose()
                daParty.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function


    <WebMethod(EnableSession:=True)>
    Public Shared Function ManageCommReceipts(ByVal mode As String, ByVal CommRecXml As String, ByVal commRecHdrID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            Return "Session Expired"
        End If

        Try
            con.Open()
            cmd = New OracleCommand("backst_comm_pkg.MNG_COMM_REC_HDR", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add("P_COMM_REC_HDR_XML", OracleType.Clob).Value = IIf(CommRecXml <> "", CommRecXml, DBNull.Value)
            cmd.Parameters.Add("P_COMM_REC_HDR_ID", OracleType.Number, 10).Value = IIf(commRecHdrID <> "", commRecHdrID, DBNull.Value)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                Return ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            Return ex.InnerException.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        If commRecHdrID <> "" Then
            Return "SUCCESS|" & commRecHdrID
        End If

        Return "SUCCESS"
    End Function


    ''===================== Receipts Tab - End ======================''

    ''===================== Apply Tab - Begin ======================''

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetApCarrierName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim l_ConnStr As New ConnString
        Dim wherecond As String = ""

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
            wherecond = String.Format(" AND (UPPER(pty.name) LIKE '{0}' OR UPPER(pty.pty_num) LIKE '{0}' OR UPPER(crh.doc_num) LIKE '{0}' OR TO_CHAR(crh.amount) = TO_CHAR('{0}') ) ", matchStr)

            query = String.Format("SELECT" &
                                       "  crh.comm_rec_hdr_id " &
                                       " , crh.amount  Amount " &
                                       " , crh.doc_num  docNum " &
                                       " , crh.unapplied_amt  UnAppl  " &
                                       " , pty.pty_num  PtyNum  " &
                                       " , pty.name    Name " &
                                       " , TO_CHAR(crb.rec_bch_date, 'DD-MON-YY') RecBchDate " &
                                       " , pty.pty_id  PtyID " &
                                       " , TO_CHAR(crh.statement_date, 'MM-dd-yyyy') Stmtdate " &
                                       " , TO_CHAR(crh.received_date, 'MM-dd-yyyy') received_date " &
                                       " , crh.payment_type   " &
                                       " , TO_CHAR(crh.document_date, 'MM-dd-yyyy') document_date " &
                         "FROM " &
                                    " comm_receipt_hdrs crh " &
                                    " JOIN parties pty ON ( pty.pty_id = crh.carrier_pty_id ) " &
                                    " JOIN comm_receipt_batches crb ON ( crb.comm_rec_bch_id = crh.comm_rec_bch_id ) " &
                        "WHERE " &
                                    " crh.unapplied_amt <> 0 " &
                                      wherecond &
                        " ORDER BY  RecBchDate,Name")



            Dim con As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(query, con)
            Dim daCarrierName As New OracleDataAdapter(cmd)
            Dim dtCarrierName As New DataTable()

            Try
                con.Open()
                daCarrierName.Fill(dtCarrierName)
                For Each dtRow As DataRow In dtCarrierName.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("Name").ToString()
                    itemData.Value = dtRow("comm_rec_hdr_id").ToString()
                    itemData.Attributes("RecBchDate") = dtRow("RecBchDate").ToString()
                    itemData.Attributes("Amount") = dtRow("Amount").ToString()
                    itemData.Attributes("UnAppl") = dtRow("UnAppl").ToString()
                    itemData.Attributes("docNum") = dtRow("docNum").ToString()
                    itemData.Attributes("PtyNum") = dtRow("PtyNum").ToString()
                    itemData.Attributes("PtyID") = dtRow("PtyID").ToString()
                    itemData.Attributes("Stmtdate") = dtRow("Stmtdate").ToString()
                    itemData.Attributes("received_date") = dtRow("received_date").ToString()
                    itemData.Attributes("payment_type") = dtRow("payment_type").ToString()
                    itemData.Attributes("document_date") = dtRow("document_date").ToString()
                    itemData.Attributes("Amt") = String.Format("{0:n}", dtRow("Amount"))
                    itemData.Attributes("UnApplAmt") = String.Format("{0:n}", dtRow("UnAppl"))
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
                dtCarrierName.Dispose()
                daCarrierName.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetOpenReceivables(ByVal pageIndex As Int32, ByVal pageSize As String, ByVal sortExpressions As String, ByVal SortValue As String, ByVal futureflag As String,
                                              ByVal hfAppComRecHdrID As String, ByVal hfAppPtyID As String, ByVal hfStmtDate As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of OpenRecv)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daOpenRecv As New OracleDataAdapter
        Dim dsOpenRecv As New DataSet
        Dim sortorder As String = ""
        Dim l_sortExpressions As String
        Dim fromRecNo, toRecNo As Integer
        Dim whereCond As String = ""
        Dim l_CommHdrID As String = ""
        Dim l_PtyID As String = ""
        Dim l_stmtdate As String
        Dim l_filterflag As String = ""
        Dim gridFilter As String = ""
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim OpenRecv As New OpenRecv
        Dim OpenRecvList As New System.Collections.Generic.List(Of OpenRecv)

        If HttpContext.Current.Session("username") Is Nothing Then
            OpenRecv = New OpenRecv
            OpenRecv.ErrMsg = "Session Expired"
            OpenRecvList.Add(OpenRecv)
            Return OpenRecvList
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1


        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "start_date" Or expression.FieldName = "end_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If l_filterExpression <> "" Then
            l_filterflag = "Y"
            gridFilter = " WHERE 1=1 " & l_filterExpression.ToUpper
            'Else
            '    l_filterflag = "N"
        End If

        If hfAppComRecHdrID = "" Then
            l_CommHdrID = 0
        Else
            l_CommHdrID = hfAppComRecHdrID

        End If

        If hfAppPtyID = "" Then
            l_PtyID = 0
        Else
            l_PtyID = hfAppPtyID
        End If

        If hfStmtDate = "" Then
            l_stmtdate = "SYSDATE"
        Else
            l_stmtdate = Format(Convert.ToDateTime(hfStmtDate), "dd-MMM-yyyy")
        End If

        'If l_filterflag = "N" Then
        '    whereCond = " 1 = 2 "
        'Else
        whereCond = " cp.carrier_pty_id = " & l_PtyID &
                    " AND (actual_comm_amount = 0 OR ( actual_comm_amount <> 0 AND comm_rec_hdr_id = " & l_CommHdrID & "))  " &
                    " AND NOT EXISTS(SELECT 1 FROM comm_fund_alloc_trns WHERE comm_rcv_id = cr.comm_rcv_id)"
        If futureflag = "N" Then
            whereCond = whereCond & " AND cr.start_date <='" & l_stmtdate & "'"
        End If
        'End If

        If SortValue = "GD" Then
            sortorder = " RPAD(grp_name,40) || policy_number, start_date "
        ElseIf SortValue = "PD" Then
            sortorder = " policy_number, start_date "
        ElseIf SortValue = "AGD" Then
            sortorder = " DECODE(group_type, 'INDIVIDUAL', 1, 0) || RPAD(agent_name, 40) || RPAD(grp_name, 60) || policy_number, start_date "
        ElseIf SortValue = "RGD" Then
            sortorder = " DECODE(group_type, 'INDIVIDUAL', 1, 0) || RPAD(reg_agent_name, 40) || RPAD(grp_name, 60) || policy_number, start_date "
        ElseIf SortValue = "APD" Then
            sortorder = " DECODE(group_type, 'INDIVIDUAL' , 1, 0) || RPAD(agent_name, 40) || policy_number, start_date "
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY " & sortorder & ""
        End If

        Try
            Dim query As String = "SELECT " &
                                            " * " &
                                " FROM " &
                                        " ( " &
                                            "SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() OpenReceivableCnt" &
                                                    " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM " &
                                                    " ( " &
                                                            " SELECT  " &
                                                                    "  cr.comm_rec_hdr_id " &
                                                                    " , cr.start_date       start_date  " &
                                                                    " , cr.actual_premium_amount  " &
                                                                    " , cr.actual_comm_amount " &
                                                                    " , cr.actual_headcount " &
                                                                    " , TRUNC(cr.end_date)  end_date " &
                                                                    " , cr.proj_premium_amount " &
                                                                    " , cr.proj_headcount " &
                                                                    " , cr.proj_comm_percent " &
                                                                    " , cr.proj_comm_amount " &
                                                                    " , cr.auto_generated_flag " &
                                                                    " , cr.gl_date " &
                                                                    " , cr.comm_rcv_id " &
                                                                    " , cr.comm_pln_id " &
                                                                    " , (SELECT agt_pty.name FROM parties agt_pty WHERE agt_pty.pty_id = cp.agent_pty_id)				agent_name " &
                                                                    " , (SELECT reg_pty.name FROM parties reg_pty WHERE reg_pty.pty_id = cp.registered_agent_pty_id)	reg_agent_name " &
                                                                    " , cg.name               grp_name " &
                                                                    " , pt.comm_pln_typ_code  plan_type " &
                                                                    " , pt.comm_pln_typ_desc  plan_typ_desc " &
                                                                    " , cp.policy_number      policy_number " &
                                                                    " , cp.group_type         group_type " &
                                                        " FROM  " &
                                                                " comm_receivables  cr " &
                                                                " JOIN comm_plans		 cp	ON (cp.comm_pln_id = cr.comm_pln_id) " &
                                                                " JOIN comm_groups	 cg ON (cg.comm_grp_id = cp.comm_grp_id) " &
                                                                " JOIN comm_plan_types pt ON (pt.comm_pln_typ_id = cp.comm_pln_typ_id)  " &
                                                        " WHERE " &
                                                                whereCond &
                                                        " ORDER BY " &
                                                                " " & sortorder &
                                        " ) q  " & gridFilter &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            daOpenRecv.SelectCommand = cmd
            daOpenRecv.Fill(dsOpenRecv)

            For Each drOpenRecv As DataRow In dsOpenRecv.Tables(0).Rows
                OpenRecv = New OpenRecv
                OpenRecv.comm_rec_hdr_id = drOpenRecv("comm_rec_hdr_id").ToString
                OpenRecv.start_date = Format(drOpenRecv("start_date"), "MM-dd-yyyy")
                OpenRecv.actual_premium_amount = String.Format("{0:n}", drOpenRecv("actual_premium_amount"))
                OpenRecv.actual_comm_amount = String.Format("{0:n}", drOpenRecv("actual_comm_amount"))
                OpenRecv.actual_headcount = drOpenRecv("actual_headcount").ToString
                OpenRecv.end_date = Format(drOpenRecv("end_date"), "MM-dd-yyyy")
                OpenRecv.proj_premium_amount = String.Format("{0:n}", drOpenRecv("proj_premium_amount"))
                OpenRecv.proj_headcount = drOpenRecv("proj_headcount").ToString
                OpenRecv.proj_comm_percent = String.Format("{0:n}", drOpenRecv("proj_comm_percent"))
                OpenRecv.proj_comm_amount = String.Format("{0:n}", drOpenRecv("proj_comm_amount"))
                OpenRecv.auto_generated_flag = drOpenRecv("auto_generated_flag").ToString
                OpenRecv.gl_date = Format(drOpenRecv("gl_date"), "MM-dd-yyyy")
                OpenRecv.comm_rcv_id = drOpenRecv("comm_rcv_id").ToString
                OpenRecv.comm_pln_id = drOpenRecv("comm_pln_id").ToString
                OpenRecv.agent_name = drOpenRecv("agent_name").ToString
                OpenRecv.reg_agent_name = drOpenRecv("reg_agent_name").ToString
                OpenRecv.grp_name = drOpenRecv("grp_name").ToString
                OpenRecv.plan_type = drOpenRecv("plan_type").ToString
                OpenRecv.plan_typ_desc = drOpenRecv("plan_typ_desc").ToString
                OpenRecv.policy_number = drOpenRecv("policy_number").ToString
                OpenRecv.RowCount = drOpenRecv("OpenReceivableCnt").ToString
                OpenRecv.ErrMsg = "SUCCESS"
                OpenRecvList.Add(OpenRecv)
            Next

        Catch ex As Exception
            OpenRecv = New OpenRecv
            OpenRecv.ErrMsg = ex.Message.ToString
            OpenRecvList.Add(OpenRecv)
        Finally
            dsOpenRecv.Clear()
            daOpenRecv.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return OpenRecvList
    End Function

    Public Class OpenRecv
        Private _comm_rec_hdr_id As String
        Private _start_date As String
        Private _actual_premium_amount As String
        Private _actual_comm_amount As String
        Private _actual_headcount As String
        Private _end_date As String
        Private _proj_premium_amount As String
        Private _proj_headcount As String
        Private _proj_comm_percent As String
        Private _proj_comm_amount As String
        Private _auto_generated_flag As String
        Private _gl_date As String
        Private _comm_rcv_id As String
        Private _comm_pln_id As String
        Private _agent_name As String
        Private _reg_agent_name As String
        Private _grp_name As String
        Private _plan_type As String
        Private _plan_typ_desc As String
        Private _policy_number As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property comm_rec_hdr_id() As String
            Get
                Return Me._comm_rec_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._comm_rec_hdr_id <> value Then
                    Me._comm_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property start_date() As String
            Get
                Return Me._start_date
            End Get
            Set(ByVal value As String)
                If Me._start_date <> value Then
                    Me._start_date = value
                End If
            End Set
        End Property

        Public Property actual_premium_amount() As String
            Get
                Return Me._actual_premium_amount
            End Get
            Set(ByVal value As String)
                If Me._actual_premium_amount <> value Then
                    Me._actual_premium_amount = value
                End If
            End Set
        End Property

        Public Property actual_comm_amount() As String
            Get
                Return Me._actual_comm_amount
            End Get
            Set(ByVal value As String)
                If Me._actual_comm_amount <> value Then
                    Me._actual_comm_amount = value
                End If
            End Set
        End Property

        Public Property actual_headcount() As String
            Get
                Return Me._actual_headcount
            End Get
            Set(ByVal value As String)
                If Me._actual_headcount <> value Then
                    Me._actual_headcount = value
                End If
            End Set
        End Property

        Public Property end_date() As String
            Get
                Return Me._end_date
            End Get
            Set(ByVal value As String)
                If Me._end_date <> value Then
                    Me._end_date = value
                End If
            End Set
        End Property

        Public Property proj_premium_amount() As String
            Get
                Return Me._proj_premium_amount
            End Get
            Set(ByVal value As String)
                If Me._proj_premium_amount <> value Then
                    Me._proj_premium_amount = value
                End If
            End Set
        End Property

        Public Property proj_headcount() As String
            Get
                Return Me._proj_headcount
            End Get
            Set(ByVal value As String)
                If Me._proj_headcount <> value Then
                    Me._proj_headcount = value
                End If
            End Set
        End Property

        Public Property proj_comm_percent() As String
            Get
                Return Me._proj_comm_percent
            End Get
            Set(ByVal value As String)
                If Me._proj_comm_percent <> value Then
                    Me._proj_comm_percent = value
                End If
            End Set
        End Property

        Public Property proj_comm_amount() As String
            Get
                Return Me._proj_comm_amount
            End Get
            Set(ByVal value As String)
                If Me._proj_comm_amount <> value Then
                    Me._proj_comm_amount = value
                End If
            End Set
        End Property

        Public Property auto_generated_flag() As String
            Get
                Return Me._auto_generated_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_generated_flag <> value Then
                    Me._auto_generated_flag = value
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

        Public Property comm_rcv_id() As String
            Get
                Return Me._comm_rcv_id
            End Get
            Set(ByVal value As String)
                If Me._comm_rcv_id <> value Then
                    Me._comm_rcv_id = value
                End If
            End Set
        End Property

        Public Property comm_pln_id() As String
            Get
                Return Me._comm_pln_id
            End Get
            Set(ByVal value As String)
                If Me._comm_pln_id <> value Then
                    Me._comm_pln_id = value
                End If
            End Set
        End Property

        Public Property agent_name() As String
            Get
                Return Me._agent_name
            End Get
            Set(ByVal value As String)
                If Me._agent_name <> value Then
                    Me._agent_name = value
                End If
            End Set
        End Property

        Public Property reg_agent_name() As String
            Get
                Return Me._reg_agent_name
            End Get
            Set(ByVal value As String)
                If Me._reg_agent_name <> value Then
                    Me._reg_agent_name = value
                End If
            End Set
        End Property

        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
                End If
            End Set
        End Property

        Public Property plan_type() As String
            Get
                Return Me._plan_type
            End Get
            Set(ByVal value As String)
                If Me._plan_type <> value Then
                    Me._plan_type = value
                End If
            End Set
        End Property

        Public Property plan_typ_desc() As String
            Get
                Return Me._plan_typ_desc
            End Get
            Set(ByVal value As String)
                If Me._plan_typ_desc <> value Then
                    Me._plan_typ_desc = value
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

    '' View attachment
    <WebMethod(EnableSession:=True)>
    Public Shared Function ViewAttachment(ByVal CommRecHdrId As String) As String
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_errMsg As OracleParameter
        Dim l_att_id As OracleParameter
        Dim l_msg As String = ""
        Dim att_id As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_msg = "Session Expired"
            Return l_msg
        End If

        Try
            con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            Dim l_query As String = " DECLARE " &
                                        " l_att_id NUMBER := NULL;  " &
                                    " BEGIN " &
                                        " IF :P_COMM_HDR_ID IS NOT NULL THEN " &
                                     " BEGIN " &
                                                " SELECT att.att_id  INTO l_att_id  " &
                                                " FROM  " &
                                                    " attachments att  " &
                                                    " , attachment_types  att_typ  " &
                                                " WHERE  " &
                                                    " att.att_typ_id = att_typ.att_typ_id  " &
                                                    " AND att.comm_rec_hdr_id =  :P_COMM_HDR_ID " &
                                                    " AND att_typ.att_typ_code = 'COMMISSION' ; " &
                                            " EXCEPTION " &
                                                " WHEN TOO_MANY_ROWS THEN  " &
                                                    " :P_MESSAGE := 'Receipt has two or more attachments. Please view via attachment button'; " &
                                                    " :P_ATT_ID := NULL ;" &
                                                    " RETURN; " &
                                                " WHEN NO_DATA_FOUND THEN  " &
                                                    " :P_MESSAGE := ' No Attachment.!! ';  " &
                                                    " :P_ATT_ID := NULL ;" &
                                                    " RETURN;   " &
                                                " WHEN OTHERS THEN  " &
                                                    " :P_MESSAGE := ' Error : ' || SQLERRM;  " &
                                                    " :P_ATT_ID := NULL ;" &
                                                    " RETURN ;  " &
                                            " END;  " &
                                            " END IF;      " &
                                              " :P_ATT_ID := l_att_id;  " &
                                   " :P_MESSAGE := 'SUCCESS'; " &
                                    " EXCEPTION  " &
                                        " WHEN OTHERS THEN  " &
                                        " :P_MESSAGE := ' Error : ' || SQLERRM;  " &
                                    "END; "

            con.Open()
            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMM_HDR_ID", OracleType.Number, 10).Value = CommRecHdrId

            l_att_id = New OracleParameter("P_ATT_ID", OracleType.Number, 10)
            l_att_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_att_id)
            l_errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_errMsg)

            cmd.ExecuteNonQuery()
            l_errMsg.Value = l_errMsg.Value.ToString().Trim()
            If l_errMsg.Value = "SUCCESS" Then
                att_id = l_att_id.Value.ToString
                l_msg = "SUCCESS" & "|" & l_att_id.Value.ToString
            Else
                l_msg = l_errMsg.Value
            End If

        Catch ex As Exception
            l_msg = ex.Message.ToString.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_msg
    End Function

    ''function to get open receipt in apply tab
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommissionOpenReceipts(ByVal pageIndex As Int16, ByVal pageSize As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CommOpenReceipts)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daCommOpenRec As New OracleDataAdapter
        Dim dsCommOpenRec As New DataSet()
        Dim fromRecNo, toRecNo As Integer
        Dim CommOpenReceipts As New System.Collections.Generic.List(Of CommOpenReceipts)
        Dim l_CommRec As New CommOpenReceipts
        Dim query As String = String.Empty
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "RecBchDate,Name", sortExpression)
        filterExpression = " 1 = 1 " & filterExpression
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        If HttpContext.Current.Session("username") Is Nothing Then
            l_CommRec = New CommOpenReceipts
            l_CommRec.ErrMsg = "Session Expired"
            CommOpenReceipts.Add(l_CommRec)
            Return CommOpenReceipts
        End If

        If filterExpression <> "" Then
            Try
                query = "SELECT " &
                                            " * " &
                                " FROM " &
                                        " ( " &
                                            "SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() ReceiptsCnt" &
                                                    " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                    " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                            " FROM " &
                                                    " ( " &
                                                            "SELECT" &
                                                                   "  crh.comm_rec_hdr_id " &
                                                                   " , crb.rec_bch_date  RecBchDate " &
                                                                   " , crh.amount  Amount " &
                                                                   " , crh.doc_num  docNum " &
                                                                   " , crh.unapplied_amt   UnAppl  " &
                                                                   " , pty.pty_num  PtyNum  " &
                                                                   " , pty.name    Name " &
                                                                   " , pty.pty_id  PtyID " &
                                                                   " , crh.statement_date  Stmtdate " &
                                                                   " , crh.received_date  " &
                                                                   " , crh.payment_type   " &
                                                                   " , crh.document_date  " &
                                                    "FROM " &
                                                                " comm_receipt_hdrs crh " &
                                                                " JOIN parties pty ON ( pty.pty_id = crh.carrier_pty_id ) " &
                                                                " JOIN comm_receipt_batches crb ON ( crb.comm_rec_bch_id = crh.comm_rec_bch_id ) " &
                                                    "WHERE " &
                                                                filterExpression.ToUpper &
                                                                sortExpression &
                                                    " ) q  " &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmd = New OracleCommand(query, con)
                daCommOpenRec.SelectCommand = cmd
                daCommOpenRec.Fill(dsCommOpenRec)

                For Each drCommRec As DataRow In dsCommOpenRec.Tables(0).Rows
                    l_CommRec = New CommOpenReceipts
                    l_CommRec.docNum = drCommRec("docNum").ToString
                    l_CommRec.comm_rec_hdr_id = drCommRec("comm_rec_hdr_id").ToString
                    If drCommRec("RecBchDate").ToString <> "" Then
                        l_CommRec.RecBchDate = Format(drCommRec("RecBchDate"), "dd-MMM-yy").ToUpper
                    End If
                    If drCommRec("Stmtdate").ToString <> "" Then
                        l_CommRec.Stmtdate = Format(drCommRec("Stmtdate"), "MM-dd-yyyy").ToUpper
                    End If
                    l_CommRec.PtyID = drCommRec("PtyID").ToString
                    l_CommRec.PtyNum = drCommRec("PtyNum").ToString
                    l_CommRec.Amount = String.Format("{0:n}", drCommRec("Amount"))
                    l_CommRec.UnAppl = String.Format("{0:n}", drCommRec("UnAppl"))
                    l_CommRec.Name = drCommRec("Name").ToString
                    l_CommRec.received_date = Format(drCommRec("received_date"), "MM-dd-yyyy").ToUpper
                    l_CommRec.payment_type = drCommRec("payment_type").ToString
                    l_CommRec.document_date = Format(drCommRec("document_date"), "MM-dd-yyyy").ToUpper
                    l_CommRec.RowCount = drCommRec("ReceiptsCnt").ToString
                    l_CommRec.ErrMsg = "SUCCESS"
                    CommOpenReceipts.Add(l_CommRec)
                Next
            Catch ex As Exception
                l_CommRec = New CommOpenReceipts
                l_CommRec.ErrMsg = ex.Message.ToString.Replace("""", "'")
                CommOpenReceipts.Add(l_CommRec)
            Finally
                dsCommOpenRec.Clear()
                daCommOpenRec.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return CommOpenReceipts
    End Function

    Public Class CommOpenReceipts
        Private _comm_rec_hdr_id As Integer
        Private _docNum As String
        Private _RecBchDate As String
        Private _PtyNum As String
        Private _Name As String
        Private _Amount As String
        Private _UnAppl As String
        Private _PtyID As Integer
        Private _Stmtdate As String
        Private _received_date As String
        Private _payment_type As String
        Private _document_date As String
        Private _RowCount As Integer
        Private _ErrMsg As String

        Public Property comm_rec_hdr_id As Integer
            Get
                Return _comm_rec_hdr_id
            End Get
            Set(ByVal value As Integer)
                If Me._comm_rec_hdr_id <> value Then
                    Me._comm_rec_hdr_id = value
                End If
            End Set
        End Property

        Public Property PtyID As Integer
            Get
                Return _PtyID
            End Get
            Set(ByVal value As Integer)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property

        Public Property Stmtdate() As String
            Get
                Return Me._Stmtdate
            End Get
            Set(ByVal value As String)
                If Me._Stmtdate <> value Then
                    Me._Stmtdate = value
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

        Public Property UnAppl As String
            Get
                Return _UnAppl
            End Get
            Set(ByVal value As String)
                If Me._UnAppl <> value Then
                    Me._UnAppl = value
                End If
            End Set
        End Property

        Public Property docNum As String
            Get
                Return _docNum
            End Get
            Set(ByVal value As String)
                If Me._docNum <> value Then
                    Me._docNum = value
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

        Public Property PtyNum() As String
            Get
                Return Me._PtyNum
            End Get
            Set(ByVal value As String)
                If Me._PtyNum <> value Then
                    Me._PtyNum = value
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

        Public Property received_date() As String
            Get
                Return Me._received_date
            End Get
            Set(ByVal value As String)
                If Me._received_date <> value Then
                    Me._received_date = value
                End If
            End Set
        End Property

        Public Property payment_type() As String
            Get
                Return Me._payment_type
            End Get
            Set(ByVal value As String)
                If Me._payment_type <> value Then
                    Me._payment_type = value
                End If
            End Set
        End Property

        Public Property document_date() As String
            Get
                Return Me._document_date
            End Get
            Set(ByVal value As String)
                If Me._document_date <> value Then
                    Me._document_date = value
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

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function SaveReceivables(ByVal l_appliedAmtXML As String, ByVal ComRecHdrID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim Query As String = " DECLARE " &
                                     " l_comm_rec_hdr_id	NUMBER ; " &
                                     " l_clob               CLOB ; " &
                                    " BEGIN " &
                                    "   DBMS_LOB.CREATETEMPORARY(l_clob, TRUE) ; " &
                                    "   l_clob := :P_COMM_RCV_XML ; " &
                                     " FOR rec IN (  " &
                                      " SELECT  " &
                                       " EXTRACTVALUE(VALUE(X), '/comm_rcv/comm_rcv_id')                comm_rcv_id  " &
                                       " , EXTRACTVALUE(VALUE(X), '/comm_rcv/actual_comm_amt')           actual_comm_amt " &
                                       " , EXTRACTVALUE(VALUE(X), '/comm_rcv/actual_prem_amt')            actual_prem_amt " &
                                       " FROM  " &
                                       " TABLE(XMLSEQUENCE(XMLTYPE(l_clob).EXTRACT('/comm_rcvs/comm_rcv'))) X  " &
                                     " )   " &
                                     " LOOP    " &
                                      " IF rec.actual_comm_amt = 0 THEN " &
                                       " l_comm_rec_hdr_id := NULL ; " &
                                      " ELSE " &
                                       " l_comm_rec_hdr_id := :P_COMM_REC_HDR_ID ;	 " &
                                      " END IF ;	 " &
                                      " UPDATE   " &
                                       " comm_receivables  " &
                                      " SET    " &
                                       " actual_comm_amount = rec.actual_comm_amt   " &
                                       " , actual_premium_amount = rec.actual_prem_amt   " &
                                       " , comm_rec_hdr_id = l_comm_rec_hdr_id " &
                                      " WHERE " &
                                       " comm_rcv_id = rec.comm_rcv_id ;  " &
                                      " END LOOP ;   " &
                                      " :P_MESSAGE := 'SUCCESS' ;   " &
                                    " EXCEPTION " &
                                     " WHEN OTHERS THEN    " &
                                      " :P_MESSAGE := 'PROBLEM IN SAVING COMMISSION RECEIVABLES - ' || SQLERRM ;   " &
                                      " ROLLBACK ;   " &
                                    " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMM_RCV_XML", OracleType.Clob).Value = l_appliedAmtXML
            cmd.Parameters.Add("P_COMM_REC_HDR_ID", OracleType.Number).Value = ComRecHdrID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function DeleteReceivable(ByVal comm_rcv_id As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            Dim query = " BEGIN " &
                                " DELETE FROM comm_receivables WHERE comm_rcv_id = :P_COMM_RCV_ID ; " &
                                " :P_MESSAGE := 'SUCCESS' ; " &
                        " EXCEPTION " &
                                " WHEN OTHERS THEN " &
                                        " 	:P_MESSAGE := SQLERRM ; " &
                                        " ROLLBACK ; " &
                        " END; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_COMM_RCV_ID", OracleType.Number, 10).Value = comm_rcv_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUnappAmt(ByVal comm_rec_hdr_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String = String.Empty
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            Query = "SELECT unapplied_amt FROM comm_receipt_hdrs WHERE comm_rec_hdr_id = " & comm_rec_hdr_id

            cmd = New OracleCommand(Query, con)
            result = result + "|" + String.Format("{0:n}", cmd.ExecuteScalar())

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result

    End Function

    ''===================== Apply Tab - End ======================''

    ''===================== Query Tab - Begin ======================''

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommReceiptsQuery(ByVal CurrentPageIndex As Int16, ByVal PageSize As Int16, ByVal sortExp As String, ByVal filterExplist As String) As System.Collections.Generic.IList(Of ReceiptsQuery)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim ReceiptsQuery As New ReceiptsQuery
        Dim query As String = String.Empty
        Dim sortExpression As String
        Dim ReceiptsQueryList As New System.Collections.Generic.List(Of ReceiptsQuery)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            ReceiptsQuery = New ReceiptsQuery
            ReceiptsQuery.ErrMsg = "Session Expired"
            ReceiptsQueryList.Add(ReceiptsQuery)
            Return ReceiptsQueryList
        End If

        fromRecNo = (CurrentPageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)

        sortExpression = "ORDER BY " & If(sortExp = String.Empty, "CARRIER_NAME", sortExp)
        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                    " , Count(*) OVER() ReceiptsCnt" &
                                                        " , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                                    " SELECT  " &
                                                                  " crv.comm_rec_hdr_id " &
                                                                  " , crv.comm_rec_bch_id " &
                                                                  " , crv.carrier_name " &
                                                                  " , crv.doc_num " &
                                                                  " , crv.amount " &
                                                                  " , crv.rec_bch_date            rec_bch_date " &
                                                                  " , TRUNC(crv.received_date)  received_date " &
                                                                  " , TRUNC(crv.document_date)             document_date " &
                                                                  " , TRUNC(crv.statement_date)             statement_date " &
                                                                  " , crv.unapplied_amt       unapplied_amt " &
                                                                  " , crv.payment_type " &
                                                                  " , TRUNC(crv.gl_date)                      gl_date " &
                                                                  " , crv.pty_num " &
                                                    " FROM " &
                                                            " comm_receipts_view crv " &
                                                " ) q WHERE  1 = 1 " & filterExplist.ToUpper &
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                ReceiptsQuery = New ReceiptsQuery
                ReceiptsQuery.CARRIER_NAME = dr("CARRIER_NAME").ToString
                ReceiptsQuery.DOC_NUM = dr("DOC_NUM").ToString
                ReceiptsQuery.AMOUNT = String.Format("{0:n}", dr("AMOUNT"))
                ReceiptsQuery.REC_BCH_DATE = Format(dr("REC_BCH_DATE"), "MM-dd-yyyy")
                ReceiptsQuery.RECEIVED_DATE = Format(dr("RECEIVED_DATE"), "MM-dd-yyyy")
                ReceiptsQuery.DOCUMENT_DATE = Format(dr("DOCUMENT_DATE"), "MM-dd-yyyy")
                ReceiptsQuery.STATEMENT_DATE = Format(dr("STATEMENT_DATE"), "MM-dd-yyyy")
                ReceiptsQuery.UNAPPLIED_AMT = String.Format("{0:n}", dr("UNAPPLIED_AMT"))
                ReceiptsQuery.PAYMENT_TYPE = dr("PAYMENT_TYPE").ToString
                ReceiptsQuery.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy")
                ReceiptsQuery.PTY_NUM = dr("PTY_NUM").ToString
                ReceiptsQuery.RowCount = dr("ReceiptsCnt").ToString
                ReceiptsQuery.COMM_REC_HDR_ID = dr("COMM_REC_HDR_ID").ToString
                ReceiptsQuery.ErrMsg = "SUCCESS"
                ReceiptsQueryList.Add(ReceiptsQuery)
            Next
        Catch ex As Exception
            ReceiptsQuery = New ReceiptsQuery
            ReceiptsQuery.ErrMsg = ex.Message.Replace("""", "'")
            ReceiptsQueryList.Add(ReceiptsQuery)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ReceiptsQueryList
    End Function

    Public Class ReceiptsQuery
        Private _CARRIER_NAME As String
        Private _DOC_NUM As String
        Private _AMOUNT As String
        Private _REC_BCH_DATE As String
        Private _RECEIVED_DATE As String
        Private _DOCUMENT_DATE As String
        Private _STATEMENT_DATE As String
        Private _UNAPPLIED_AMT As String
        Private _PAYMENT_TYPE As String
        Private _GL_DATE As String
        Private _PTY_NUM As String
        Private _ROWCOUNT As String
        Private _ErrMsg As String
        Private _COMM_REC_HDR_ID As String

        Public Property CARRIER_NAME As String
            Get
                Return _CARRIER_NAME
            End Get
            Set(ByVal value As String)
                If Me._CARRIER_NAME <> value Then
                    Me._CARRIER_NAME = value
                End If
            End Set
        End Property

        Public Property DOC_NUM As String
            Get
                Return _DOC_NUM
            End Get
            Set(ByVal value As String)
                If Me._DOC_NUM <> value Then
                    Me._DOC_NUM = value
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

        Public Property RECEIVED_DATE As String
            Get
                Return _RECEIVED_DATE
            End Get
            Set(ByVal value As String)
                If Me._RECEIVED_DATE <> value Then
                    Me._RECEIVED_DATE = value
                End If
            End Set
        End Property

        Public Property REC_BCH_DATE As String
            Get
                Return _REC_BCH_DATE
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_DATE <> value Then
                    Me._REC_BCH_DATE = value
                End If
            End Set
        End Property

        Public Property DOCUMENT_DATE As String
            Get
                Return _DOCUMENT_DATE
            End Get
            Set(ByVal value As String)
                If Me._DOCUMENT_DATE <> value Then
                    Me._DOCUMENT_DATE = value
                End If
            End Set
        End Property

        Public Property STATEMENT_DATE As String
            Get
                Return _STATEMENT_DATE
            End Get
            Set(ByVal value As String)
                If Me._STATEMENT_DATE <> value Then
                    Me._STATEMENT_DATE = value
                End If
            End Set
        End Property

        Public Property UNAPPLIED_AMT As String
            Get
                Return _UNAPPLIED_AMT
            End Get
            Set(ByVal value As String)
                If Me._UNAPPLIED_AMT <> value Then
                    Me._UNAPPLIED_AMT = value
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

        Public Property GL_DATE As String
            Get
                Return _GL_DATE
            End Get
            Set(ByVal value As String)
                If Me._GL_DATE <> value Then
                    Me._GL_DATE = value
                End If
            End Set
        End Property

        Public Property PTY_NUM As String
            Get
                Return _PTY_NUM
            End Get
            Set(ByVal value As String)
                If Me._PTY_NUM <> value Then
                    Me._PTY_NUM = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._ROWCOUNT
            End Get
            Set(ByVal value As String)
                If Me._ROWCOUNT <> value Then
                    Me._ROWCOUNT = value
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

        Public Property COMM_REC_HDR_ID As String
            Get
                Return _COMM_REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_REC_HDR_ID <> value Then
                    Me._COMM_REC_HDR_ID = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAppReceivables(ByVal COMM_REC_HDR_ID As String, ByVal CurrentPageIndex As Int16, ByVal PageSize As Int16, ByVal SortExp As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AppliedReceivables)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim daAppRec As New OracleDataAdapter
        Dim dsAppRec As New DataSet
        Dim sortExpressions As String = ""
        Dim AppliedReceivables As New AppliedReceivables
        Dim query As String
        Dim l_filterExpression As String = ""
        Dim filterExpressionVal As String
        Dim AppliedReceivablesList As New System.Collections.Generic.List(Of AppliedReceivables)
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            AppliedReceivables = New AppliedReceivables
            AppliedReceivables.ErrMsg = "Session Expired"
            AppliedReceivablesList.Add(AppliedReceivables)
            Return AppliedReceivablesList
        End If

        fromRecNo = (CurrentPageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)

        sortExpressions = " ORDER BY " & If(SortExp = String.Empty, "name ,DUE_DATE", SortExp)

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "DUE_DATE" Or expression.FieldName = "end_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        Try

            query = " SELECT * FROM ( " &
                         " SELECT " &
                                          " q.* " &
                                          " , ROW_NUMBER() OVER (  " & sortExpressions & " ) rnum " &
                                          " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM " &
                                " ( " &
                                    "SELECT " &
                                                " cr.start_date  DUE_DATE " &
                                                " ,cr.actual_premium_amount " &
                                                " ,cr.actual_comm_amount " &
                                                " ,cr.actual_headcount " &
                                                " ,TRUNC(cr.end_date)   end_date " &
                                                " ,cr.proj_premium_amount " &
                                                " ,cr.Proj_headcount " &
                                                " ,cr.proj_comm_percent " &
                                                " ,cr.proj_comm_amount " &
                                                " ,cr.remarks " &
                                                " ,cr.receivable_type " &
                                                " ,cr.gl_date                  GLDate " &
                                                " ,cr.comm_rec_hdr_id " &
                                                " ,cr.comm_rcv_id " &
                                                " ,cr.comm_pln_id " &
                                                " ,cr.auto_generated_flag " &
                                                " ,cg.name  name" &
                                                " ,cpt.comm_pln_typ_code " &
                                                " ,cp.comm_grp_id " &
                                                " ,cp.comm_pln_typ_id " &
                                " FROM " &
                                            " comm_receivables               cr " &
                                            " JOIN   comm_plans              cp     ON  (cr.comm_pln_id=cp.comm_pln_id) " &
                                            " JOIN   comm_groups             cg     ON  (cp.comm_grp_id=cg.comm_grp_id) " &
                                            " JOIN   comm_plan_types         cpt    ON  (cp.comm_pln_typ_id=cpt.comm_pln_typ_id) " &
                                " WHERE " &
                                            " cr.comm_rec_hdr_id= " & COMM_REC_HDR_ID &
                                " ) q " &
                          " WHERE 1=1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            con.Open()
            cmd = New OracleCommand(query, con)
            daAppRec.SelectCommand = cmd
            daAppRec.Fill(dsAppRec)

            For Each dr As DataRow In dsAppRec.Tables(0).Rows
                AppliedReceivables = New AppliedReceivables
                AppliedReceivables.COMM_REC_HDR_ID = dr("COMM_REC_HDR_ID").ToString
                AppliedReceivables.NAME = dr("NAME").ToString
                AppliedReceivables.COMM_PLN_TYP_CODE = dr("COMM_PLN_TYP_CODE").ToString
                If dr("DUE_DATE").ToString <> "" Then
                    AppliedReceivables.DUE_DATE = Format(dr("DUE_DATE"), "MM-dd-yyyy")
                End If
                AppliedReceivables.actual_premium_amount = String.Format("{0:n}", dr("actual_premium_amount"))
                AppliedReceivables.actual_comm_amount = String.Format("{0:n}", dr("actual_comm_amount"))
                AppliedReceivables.actual_headcount = dr("actual_headcount").ToString
                If dr("end_date").ToString <> "" Then
                    AppliedReceivables.end_date = Format(dr("end_date"), "MM-dd-yyyy")
                End If
                AppliedReceivables.proj_premium_amount = String.Format("{0:n}", dr("proj_premium_amount"))
                AppliedReceivables.Proj_headcount = dr("Proj_headcount").ToString
                AppliedReceivables.proj_comm_percent = String.Format("{0:n}", dr("proj_comm_percent"))
                AppliedReceivables.proj_comm_amount = String.Format("{0:n}", dr("proj_comm_amount"))
                AppliedReceivables.auto_generated_flag = dr("auto_generated_flag").ToString
                If dr("GLDate").ToString <> "" Then
                    AppliedReceivables.GLDate = Format(dr("GLDate"), "MM-dd-yyyy")
                End If
                AppliedReceivables.RowCount = dr("rows_count").ToString
                AppliedReceivables.ErrMsg = "SUCCESS"
                AppliedReceivablesList.Add(AppliedReceivables)
            Next

        Catch ex As Exception
            AppliedReceivables = New AppliedReceivables
            AppliedReceivables.ErrMsg = ex.Message.Replace("""", "'")
            AppliedReceivablesList.Add(AppliedReceivables)
        Finally
            dsAppRec.Clear()
            daAppRec.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AppliedReceivablesList
    End Function

    Public Class AppliedReceivables
        Private _COMM_REC_HDR_ID As String
        Private _NAME As String
        Private _COMM_PLN_TYP_CODE As String
        Private _DUE_DATE As String
        Private _actual_premium_amount As String
        Private _actual_comm_amount As String
        Private _actual_headcount As String
        Private _end_date As String
        Private _proj_premium_amount As String
        Private _Proj_headcount As String
        Private _proj_comm_percent As String
        Private _proj_comm_amount As String
        Private _auto_generated_flag As String
        Private _GLDate As String
        Private _ErrMsg As String
        Private _RowCount As String

        Public Property COMM_REC_HDR_ID As String
            Get
                Return _COMM_REC_HDR_ID
            End Get
            Set(ByVal value As String)
                If Me._COMM_REC_HDR_ID <> value Then
                    Me._COMM_REC_HDR_ID = value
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

        Public Property COMM_PLN_TYP_CODE As String
            Get
                Return _COMM_PLN_TYP_CODE
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_TYP_CODE <> value Then
                    Me._COMM_PLN_TYP_CODE = value
                End If
            End Set
        End Property

        Public Property DUE_DATE As String
            Get
                Return _DUE_DATE
            End Get
            Set(ByVal value As String)
                If Me._DUE_DATE <> value Then
                    Me._DUE_DATE = value
                End If
            End Set
        End Property

        Public Property actual_premium_amount As String
            Get
                Return _actual_premium_amount
            End Get
            Set(ByVal value As String)
                If Me._actual_premium_amount <> value Then
                    Me._actual_premium_amount = value
                End If
            End Set
        End Property

        Public Property actual_comm_amount As String
            Get
                Return _actual_comm_amount
            End Get
            Set(ByVal value As String)
                If Me._actual_comm_amount <> value Then
                    Me._actual_comm_amount = value
                End If
            End Set
        End Property

        Public Property actual_headcount As String
            Get
                Return _actual_headcount
            End Get
            Set(ByVal value As String)
                If Me._actual_headcount <> value Then
                    Me._actual_headcount = value
                End If
            End Set
        End Property

        Public Property end_date As String
            Get
                Return _end_date
            End Get
            Set(ByVal value As String)
                If Me._end_date <> value Then
                    Me._end_date = value
                End If
            End Set
        End Property

        Public Property proj_premium_amount As String
            Get
                Return _proj_premium_amount
            End Get
            Set(ByVal value As String)
                If Me._proj_premium_amount <> value Then
                    Me._proj_premium_amount = value
                End If
            End Set
        End Property

        Public Property Proj_headcount As String
            Get
                Return _Proj_headcount
            End Get
            Set(ByVal value As String)
                If Me._Proj_headcount <> value Then
                    Me._Proj_headcount = value
                End If
            End Set
        End Property

        Public Property proj_comm_percent As String
            Get
                Return _proj_comm_percent
            End Get
            Set(ByVal value As String)
                If Me._proj_comm_percent <> value Then
                    Me._proj_comm_percent = value
                End If
            End Set
        End Property

        Public Property proj_comm_amount As String
            Get
                Return _proj_comm_amount
            End Get
            Set(ByVal value As String)
                If Me._proj_comm_amount <> value Then
                    Me._proj_comm_amount = value
                End If
            End Set
        End Property

        Public Property auto_generated_flag As String
            Get
                Return _auto_generated_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_generated_flag <> value Then
                    Me._auto_generated_flag = value
                End If
            End Set
        End Property

        Public Property GLDate As String
            Get
                Return _GLDate
            End Get
            Set(ByVal value As String)
                If Me._GLDate <> value Then
                    Me._GLDate = value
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

        Public Property RowCount As String
            Get
                Return _RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

    End Class
    ''===================== Query Tab - End ======================''

    ''===================== Receivables Tab - Begin ======================''
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommReceiptsReceivables(ByVal PageIndex As Int16, ByVal PageSize As Int16, ByVal sortExp As String, ByVal filterExplist As String, ByVal GroupName As String, ByVal RecePolicyNumber As String) As System.Collections.Generic.IList(Of ReceiptsReceivables)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim ReceiptsReceivables As New ReceiptsReceivables
        Dim query As String = String.Empty
        Dim sortexpression As String
        Dim ReceiptsReceivablesList As New System.Collections.Generic.List(Of ReceiptsReceivables)
        Dim WhereCond As String = ""
        Dim fromRecNo, toRecNo As Integer


        If HttpContext.Current.Session("username") Is Nothing Then
            ReceiptsReceivables = New ReceiptsReceivables
            ReceiptsReceivables.ErrMsg = "Session Expired"
            ReceiptsReceivablesList.Add(ReceiptsReceivables)
            Return ReceiptsReceivablesList
        End If
        If GroupName <> "" Then
            WhereCond = " group_name = '" & GroupName & "'"
        End If

        If RecePolicyNumber <> "" Then
            If GroupName <> "" Then
                WhereCond = WhereCond + " AND policy_number = '" & RecePolicyNumber.ToUpper & "' "
            Else
                WhereCond = "  policy_number = '" & RecePolicyNumber.ToUpper & "' "
            End If

        End If

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + (PageSize - 1)

        sortexpression = " ORDER BY " & If(sortExp = String.Empty, " carrier_name, comm_pln_typ_code, start_date DESC ", sortExp)
        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                                    " q.* " &
                                                        " , Count(*) OVER() ReceiptsCnt" &
                                                        " , ROW_NUMBER() OVER ( " & sortexpression & " ) rnum " &
                                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1) rows_count " &
                                    " FROM ( " &
                                                    " SELECT " &
                                                                " crv.group_name    group_name " &
                                                                " , crv.policy_number   policy_number " &
                                                                " , crv.comm_pln_typ_code " &
                                                                " , crv.carrier_name " &
                                                                " , crv.agent_pty_num " &
                                                                " , crv.comm_rcv_id " &
                                                                " , TRUNC(crv.start_date)                  start_date " &
                                                                " , crv.doc_num " &
                                                                " , crv.check_amount " &
                                                                " , TRUNC(crv.rec_bch_date)         rec_bch_date " &
                                                                " , TRUNC(crv.statement_date)             statement_date " &
                                                                " , crv.actual_premium_amount " &
                                                                " , crv.actual_comm_amount " &
                                                                " , crv.actual_comm_percent " &
                                                                " , crv.actual_headcount " &
                                                                " , crv.proj_premium_amount " &
                                                                " , crv.proj_comm_amount " &
                                                                " , crv.proj_headcount " &
                                                                " , crv.proj_comm_percent " &
                                                                " , crv.auto_generated_flag " &
                                                                " , crv.created_by " &
                                                                " , TRUNC(crv.creation_date)  creation_date " &
                                                                " , crv.remarks " &
                                                                " , TRUNC(crv.end_date)                  end_date " &
                                                                " , TRUNC(crv.gl_date)                               gl_date " &
                                                                " , crv.comm_pln_typ_desc " &
                                                    " FROM " &
                                                            " comm_receivables_view crv " &
                                                    " WHERE " & WhereCond &
                                                " ) q WHERE 1 = 1 " & filterExplist.ToUpper &
                                    " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)


            For Each dr As DataRow In ds.Tables(0).Rows
                ReceiptsReceivables = New ReceiptsReceivables
                ReceiptsReceivables.comm_rcv_id = dr("comm_rcv_id").ToString
                ReceiptsReceivables.GROUP_NAME = dr("GROUP_NAME").ToString
                ReceiptsReceivables.POLICY_NUMBER = dr("POLICY_NUMBER").ToString
                ReceiptsReceivables.COMM_PLN_TYP_CODE = dr("COMM_PLN_TYP_CODE").ToString
                ReceiptsReceivables.CARRIER_NAME = dr("CARRIER_NAME").ToString
                ReceiptsReceivables.AGENT_PTY_NUM = dr("AGENT_PTY_NUM").ToString
                ReceiptsReceivables.START_DATE = Format(dr("START_DATE"), "MM-dd-yyyy")
                ReceiptsReceivables.DOC_NUM = dr("DOC_NUM").ToString
                If dr("CHECK_AMOUNT").ToString <> "" Then
                    ReceiptsReceivables.CHECK_AMOUNT = String.Format("{0:n}", dr("CHECK_AMOUNT"))
                End If
                If dr("REC_BCH_DATE").ToString <> "" Then
                    ReceiptsReceivables.REC_BCH_DATE = Format(dr("REC_BCH_DATE"), "MM-dd-yyyy")
                End If
                If dr("STATEMENT_DATE").ToString <> "" Then
                    ReceiptsReceivables.STATEMENT_DATE = Format(dr("STATEMENT_DATE"), "MM-dd-yyyy")
                End If
                ReceiptsReceivables.ACTUAL_PREMIUM_AMOUNT = String.Format("{0:n}", dr("ACTUAL_PREMIUM_AMOUNT"))
                ReceiptsReceivables.ACTUAL_COMM_AMOUNT = String.Format("{0:n}", dr("ACTUAL_COMM_AMOUNT"))
                ReceiptsReceivables.ACTUAL_COMM_PERCENT = String.Format("{0:n}", dr("ACTUAL_COMM_PERCENT"))
                ReceiptsReceivables.ACTUAL_HEADCOUNT = String.Format("{0:n}", dr("ACTUAL_HEADCOUNT"))
                ReceiptsReceivables.PROJ_PREMIUM_AMOUNT = String.Format("{0:n}", dr("PROJ_PREMIUM_AMOUNT"))
                ReceiptsReceivables.PROJ_COMM_AMOUNT = String.Format("{0:n}", dr("PROJ_COMM_AMOUNT"))
                ReceiptsReceivables.PROJ_HEADCOUNT = String.Format("{0:n}", dr("PROJ_HEADCOUNT"))
                ReceiptsReceivables.PROJ_COMM_PERCENT = String.Format("{0:n}", dr("PROJ_COMM_PERCENT"))
                ReceiptsReceivables.auto_generated_flag = dr("auto_generated_flag").ToString
                ReceiptsReceivables.CREATED_BY = dr("CREATED_BY").ToString
                ReceiptsReceivables.CREATION_DATE = Format(dr("CREATION_DATE"), "MM-dd-yyyy")
                ReceiptsReceivables.REMARKS = dr("REMARKS").ToString
                ReceiptsReceivables.END_DATE = Format(dr("END_DATE"), "MM-dd-yyyy")
                ReceiptsReceivables.GL_DATE = Format(dr("GL_DATE"), "MM-dd-yyyy")
                ReceiptsReceivables.COMM_PLN_TYP_DESC = dr("COMM_PLN_TYP_DESC").ToString
                ReceiptsReceivables.ErrMsg = "SUCCESS"
                ReceiptsReceivables.RowCount = dr("ReceiptsCnt").ToString
                ReceiptsReceivablesList.Add(ReceiptsReceivables)
            Next
        Catch ex As Exception
            ReceiptsReceivables = New ReceiptsReceivables
            ReceiptsReceivables.ErrMsg = ex.Message.Replace("""", "'")
            ReceiptsReceivablesList.Add(ReceiptsReceivables)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ReceiptsReceivablesList
    End Function

    Public Class ReceiptsReceivables
        Private _comm_rcv_id As String
        Private _GROUP_NAME As String
        Private _POLICY_NUMBER As String
        Private _COMM_PLN_TYP_CODE As String
        Private _CARRIER_NAME As String
        Private _AGENT_PTY_NUM As String
        Private _START_DATE As String
        Private _DOC_NUM As String
        Private _CHECK_AMOUNT As String
        Private _REC_BCH_DATE As String
        Private _STATEMENT_DATE As String
        Private _ACTUAL_PREMIUM_AMOUNT As String
        Private _ACTUAL_COMM_PERCENT As String
        Private _ACTUAL_COMM_AMOUNT As String
        Private _ACTUAL_HEADCOUNT As String
        Private _PROJ_PREMIUM_AMOUNT As String
        Private _PROJ_COMM_AMOUNT As String
        Private _PROJ_HEADCOUNT As String
        Private _PROJ_COMM_PERCENT As String
        Private _auto_generated_flag As String
        Private _CREATED_BY As String
        Private _CREATION_DATE As String
        Private _REMARKS As String
        Private _END_DATE As String
        Private _GL_DATE As String
        Private _COMM_PLN_TYP_DESC As String
        Private _ROWCOUNT As String
        Private _ErrMsg As String

        Public Property comm_rcv_id As String
            Get
                Return _comm_rcv_id
            End Get
            Set(ByVal value As String)
                If Me._comm_rcv_id <> value Then
                    Me._comm_rcv_id = value
                End If
            End Set
        End Property

        Public Property GROUP_NAME As String
            Get
                Return _GROUP_NAME
            End Get
            Set(ByVal value As String)
                If Me._GROUP_NAME <> value Then
                    Me._GROUP_NAME = value
                End If
            End Set
        End Property

        Public Property POLICY_NUMBER As String
            Get
                Return _POLICY_NUMBER
            End Get
            Set(ByVal value As String)
                If Me._POLICY_NUMBER <> value Then
                    Me._POLICY_NUMBER = value
                End If
            End Set
        End Property

        Public Property COMM_PLN_TYP_CODE As String
            Get
                Return _COMM_PLN_TYP_CODE
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_TYP_CODE <> value Then
                    Me._COMM_PLN_TYP_CODE = value
                End If
            End Set
        End Property

        Public Property CARRIER_NAME As String
            Get
                Return _CARRIER_NAME
            End Get
            Set(ByVal value As String)
                If Me._CARRIER_NAME <> value Then
                    Me._CARRIER_NAME = value
                End If
            End Set
        End Property

        Public Property AGENT_PTY_NUM As String
            Get
                Return _AGENT_PTY_NUM
            End Get
            Set(ByVal value As String)
                If Me._AGENT_PTY_NUM <> value Then
                    Me._AGENT_PTY_NUM = value
                End If
            End Set
        End Property

        Public Property START_DATE As String
            Get
                Return _START_DATE
            End Get
            Set(ByVal value As String)
                If Me._START_DATE <> value Then
                    Me._START_DATE = value
                End If
            End Set
        End Property

        Public Property DOC_NUM As String
            Get
                Return _DOC_NUM
            End Get
            Set(ByVal value As String)
                If Me._DOC_NUM <> value Then
                    Me._DOC_NUM = value
                End If
            End Set
        End Property

        Public Property CHECK_AMOUNT As String
            Get
                Return _CHECK_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._CHECK_AMOUNT <> value Then
                    Me._CHECK_AMOUNT = value
                End If
            End Set
        End Property

        Public Property REC_BCH_DATE As String
            Get
                Return _REC_BCH_DATE
            End Get
            Set(ByVal value As String)
                If Me._REC_BCH_DATE <> value Then
                    Me._REC_BCH_DATE = value
                End If
            End Set
        End Property

        Public Property STATEMENT_DATE As String
            Get
                Return _STATEMENT_DATE
            End Get
            Set(ByVal value As String)
                If Me._STATEMENT_DATE <> value Then
                    Me._STATEMENT_DATE = value
                End If
            End Set
        End Property

        Public Property ACTUAL_PREMIUM_AMOUNT As String
            Get
                Return _ACTUAL_PREMIUM_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._ACTUAL_PREMIUM_AMOUNT <> value Then
                    Me._ACTUAL_PREMIUM_AMOUNT = value
                End If
            End Set
        End Property

        Public Property ACTUAL_COMM_PERCENT As String
            Get
                Return _ACTUAL_COMM_PERCENT
            End Get
            Set(ByVal value As String)
                If Me._ACTUAL_COMM_PERCENT <> value Then
                    Me._ACTUAL_COMM_PERCENT = value
                End If
            End Set
        End Property

        Public Property ACTUAL_COMM_AMOUNT As String
            Get
                Return _ACTUAL_COMM_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._ACTUAL_COMM_AMOUNT <> value Then
                    Me._ACTUAL_COMM_AMOUNT = value
                End If
            End Set
        End Property

        Public Property ACTUAL_HEADCOUNT As String
            Get
                Return _ACTUAL_HEADCOUNT
            End Get
            Set(ByVal value As String)
                If Me._ACTUAL_HEADCOUNT <> value Then
                    Me._ACTUAL_HEADCOUNT = value
                End If
            End Set
        End Property

        Public Property PROJ_PREMIUM_AMOUNT As String
            Get
                Return _PROJ_PREMIUM_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._PROJ_PREMIUM_AMOUNT <> value Then
                    Me._PROJ_PREMIUM_AMOUNT = value
                End If
            End Set
        End Property

        Public Property PROJ_COMM_AMOUNT As String
            Get
                Return _PROJ_COMM_AMOUNT
            End Get
            Set(ByVal value As String)
                If Me._PROJ_COMM_AMOUNT <> value Then
                    Me._PROJ_COMM_AMOUNT = value
                End If
            End Set
        End Property

        Public Property PROJ_HEADCOUNT As String
            Get
                Return _PROJ_HEADCOUNT
            End Get
            Set(ByVal value As String)
                If Me._PROJ_HEADCOUNT <> value Then
                    Me._PROJ_HEADCOUNT = value
                End If
            End Set
        End Property

        Public Property PROJ_COMM_PERCENT As String
            Get
                Return _PROJ_COMM_PERCENT
            End Get
            Set(ByVal value As String)
                If Me._PROJ_COMM_PERCENT <> value Then
                    Me._PROJ_COMM_PERCENT = value
                End If
            End Set
        End Property

        Public Property auto_generated_flag As String
            Get
                Return _auto_generated_flag
            End Get
            Set(ByVal value As String)
                If Me._auto_generated_flag <> value Then
                    Me._auto_generated_flag = value
                End If
            End Set
        End Property

        Public Property CREATED_BY As String
            Get
                Return _CREATED_BY
            End Get
            Set(ByVal value As String)
                If Me._CREATED_BY <> value Then
                    Me._CREATED_BY = value
                End If
            End Set
        End Property

        Public Property CREATION_DATE As String
            Get
                Return _CREATION_DATE
            End Get
            Set(ByVal value As String)
                If Me._CREATION_DATE <> value Then
                    Me._CREATION_DATE = value
                End If
            End Set
        End Property

        Public Property REMARKS As String
            Get
                Return _REMARKS
            End Get
            Set(ByVal value As String)
                If Me._REMARKS <> value Then
                    Me._REMARKS = value
                End If
            End Set
        End Property

        Public Property END_DATE As String
            Get
                Return _END_DATE
            End Get
            Set(ByVal value As String)
                If Me._END_DATE <> value Then
                    Me._END_DATE = value
                End If
            End Set
        End Property

        Public Property GL_DATE As String
            Get
                Return _GL_DATE
            End Get
            Set(ByVal value As String)
                If Me._GL_DATE <> value Then
                    Me._GL_DATE = value
                End If
            End Set
        End Property

        Public Property COMM_PLN_TYP_DESC As String
            Get
                Return _COMM_PLN_TYP_DESC
            End Get
            Set(ByVal value As String)
                If Me._COMM_PLN_TYP_DESC <> value Then
                    Me._COMM_PLN_TYP_DESC = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me._ROWCOUNT
            End Get
            Set(ByVal value As String)
                If Me._ROWCOUNT <> value Then
                    Me._ROWCOUNT = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCommReceiptsRecTrans(ByVal comm_rcv_id As String, ByVal filterExplist As List(Of GridFilterExpression), ByVal sortExpression As String) As System.Collections.Generic.List(Of ReceiptsRecTrans)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query, filterExpressionVal As String
        Dim ReceiptsRecTransList As New System.Collections.Generic.List(Of ReceiptsRecTrans)
        Dim daReceivables As New OracleDataAdapter
        Dim dtReceivables As New DataTable
        Dim l_RecTrans As New ReceiptsRecTrans
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_RecTrans = New ReceiptsRecTrans
            l_RecTrans.ErrMsg = "Session Expired"
            ReceiptsRecTransList.Add(l_RecTrans)
            Return ReceiptsRecTransList
        End If

        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression
        Else
            sortExpression = " ORDER BY pty_num "
        End If

        For Each expression As GridFilterExpression In filterExplist
            If expression.FieldName = "gl_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yy")
                End If
            End If

            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next


        Try
            con.Open()

            query = " SELECT " &
                        " q.* " &
                    " FROM ( " &
                         "SELECT " &
                                   " cfat.percentage       " &
                                   " ,cfat.amount          " &
                                   " ,cfat.gl_date         " &
                                   " ,cfat.exp_bch_id      " &
                                   " ,cfat.comm_rcv_id     " &
                                   " ,cfat.comm_fnd_trn_id " &
                                   " ,cfat.agent_pty_id    " &
                                   " ,cfat.comm_fnd_id     " &
                                   " ,cfa.recipient_pty_id " &
                                   " ,p.pty_id             " &
                                   " ,p.pty_num            " &
                    " FROM " &
                                   " comm_fund_alloc_trns             cfat " &
                                   " JOIN  comm_fund_allocations      cfa  ON  (cfat.comm_fnd_id=cfa.comm_fnd_id) " &
                                   " JOIN  Parties                     p   ON  (cfa.recipient_pty_id=p.pty_id) " &
                    " WHERE " &
                                   " cfat.comm_rcv_id = " & comm_rcv_id &
                   " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & sortExpression


            cmd = New OracleCommand(query, con)
            daReceivables.SelectCommand = cmd
            daReceivables.Fill(dtReceivables)

            For Each drRecei As DataRow In dtReceivables.Rows
                l_RecTrans = New ReceiptsRecTrans
                l_RecTrans.pty_num = drRecei("pty_num").ToString
                l_RecTrans.percentage = String.Format("{0:n}", drRecei("percentage"))
                l_RecTrans.amount = String.Format("{0:n}", drRecei("amount"))
                If drRecei("gl_date").ToString <> "" Then
                    l_RecTrans.gl_date = Format(drRecei("gl_date"), "MM-dd-yyyy")
                End If
                l_RecTrans.exp_bch_id = drRecei("exp_bch_id").ToString
                l_RecTrans.comm_rcv_id = drRecei("comm_rcv_id").ToString
                l_RecTrans.comm_fnd_trn_id = drRecei("comm_fnd_trn_id").ToString
                l_RecTrans.agent_pty_id = drRecei("agent_pty_id").ToString
                l_RecTrans.comm_fnd_id = drRecei("comm_fnd_id").ToString
                l_RecTrans.recipient_pty_id = drRecei("recipient_pty_id").ToString
                l_RecTrans.pty_id = drRecei("pty_id").ToString
                l_RecTrans.ErrMsg = "SUCCESS"
                ReceiptsRecTransList.Add(l_RecTrans)
            Next
        Catch ex As Exception
            l_RecTrans = New ReceiptsRecTrans
            l_RecTrans.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ReceiptsRecTransList.Add(l_RecTrans)
        Finally
            daReceivables.Dispose()
            dtReceivables.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return ReceiptsRecTransList
    End Function

    Public Class ReceiptsRecTrans
        Private _percentage As String
        Private _amount As String
        Private _gl_date As String
        Private _exp_bch_id As String
        Private _comm_rcv_id As String
        Private _comm_fnd_trn_id As String
        Private _agent_pty_id As String
        Private _comm_fnd_id As String
        Private _recipient_pty_id As String
        Private _pty_id As String
        Private _pty_num As String
        Private _ErrMsg As String

        Public Property percentage As String
            Get
                Return Me._percentage
            End Get
            Set(ByVal value As String)
                If Me._percentage <> value Then
                    Me._percentage = value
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

        Public Property exp_bch_id As String
            Get
                Return Me._exp_bch_id
            End Get
            Set(ByVal value As String)
                If Me._exp_bch_id <> value Then
                    Me._exp_bch_id = value
                End If
            End Set
        End Property

        Public Property comm_rcv_id As String
            Get
                Return Me._comm_rcv_id
            End Get
            Set(ByVal value As String)
                If Me._comm_rcv_id <> value Then
                    Me._comm_rcv_id = value
                End If
            End Set
        End Property

        Public Property comm_fnd_trn_id As String
            Get
                Return Me._comm_fnd_trn_id
            End Get
            Set(ByVal value As String)
                If Me._comm_fnd_trn_id <> value Then
                    Me._comm_fnd_trn_id = value
                End If
            End Set
        End Property

        Public Property comm_fnd_id As String
            Get
                Return Me._comm_fnd_id
            End Get
            Set(ByVal value As String)
                If Me._comm_fnd_id <> value Then
                    Me._comm_fnd_id = value
                End If
            End Set
        End Property

        Public Property agent_pty_id As String
            Get
                Return Me._agent_pty_id
            End Get
            Set(ByVal value As String)
                If Me._agent_pty_id <> value Then
                    Me._agent_pty_id = value
                End If
            End Set
        End Property

        Public Property recipient_pty_id As String
            Get
                Return Me._recipient_pty_id
            End Get
            Set(ByVal value As String)
                If Me._recipient_pty_id <> value Then
                    Me._recipient_pty_id = value
                End If
            End Set
        End Property

        Public Property pty_id As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property pty_num As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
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

    ''===================== Receivables Tab - End ======================''

    Protected Sub rgCommReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCommReceipts.PreRender
        Dim cmdItem As GridCommandItem = rgCommReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lbAddNewReceipt"), LinkButton)
        If Request("Context") = "View" Then
            DirectCast(cmdItem.FindControl("ibAddNewReceipt"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("imgHotKeys"), ImageButton).Visible = False

            lnkinsBtn.Text = "Commission Receipts"
            lnkinsBtn.OnClientClick = "return false"
            lnkinsBtn.Style.Add("Cursor", "default")
        End If
    End Sub

    Protected Sub rgOpenReceivable_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOpenReceivable.PreRender
        Dim cmdItem As GridCommandItem = rgOpenReceivable.MasterTableView.GetItems(GridItemType.CommandItem)(0)

        If Request("Context") = "View" Then
            DirectCast(cmdItem.FindControl("imgSaveCommChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("imgCommCancelChanges"), ImageButton).Visible = False
            DirectCast(cmdItem.FindControl("lbSaveCommChanges"), LinkButton).Visible = False
            DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
        End If
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunCommissionReceiptsReport(ByVal reportName As String, ByVal paramList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, paramList, "PDF")
        Return OutFileName
    End Function
End Class
