'================================================================================================================================
' Purpose : To Genarate the adhoc invoice records

'  Who                         When           What
' --------                   -------        -------

' Bilal. J                  28-Mar-2019     Initial
'
' Yohapriyadharshni S       20-Jun-2019     Added Attachment Option  
'
' Yohapriyadharshni S       10-Jul-2019     Added to Show the Attached Document in link format.
'
' Yohapriyadharshni S       30-Jul-2019     Fixed the status issue while adding attachments.
'
' Yohapriyadharshni S       31-Jul-2019     Allowed to print all types of attachments.
' 
' Yohapriyadharshni S       02-Aug-2019     Changed CANCELED caption to CANCELLED.
'
' Yohapriyadharshni S       04-Sep-2019     Delete button show while refreshing grid.
'
' Madhumitha M              16-Sep-2019     To expose Account Manager and reason for canceling the invoice.
'                                           Added GetAccountManager Method.
'                                           Added From date and To date Column in grid.
'
' Yohapriyadharshni S,       28-Oct-2019    Added Copy invoice option.
' Madhumitha M                              To Make attention column as optional and allow all groups in group selection menu.
' Sangeetha M                07-Apr-2020    Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
'                                           , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
'
' Sabintaj J                 17-Jun-2020    To Change the address field on the adhoc invoice.
'================================================================================================================================

Imports Telerik.Web.UI
Imports System.IO
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Collections.Generic
Partial Class Account_AdhocGenInvoice
    Inherits System.Web.UI.Page
    Dim wsBackstage As New wsBackStage
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim dtFiles As New DataTable("TableFiles")
    Dim excepFileName As String = ""
    Dim exceptPosition As String
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbAdhocGrp As RadComboBox = TryCast(ucAdhocGrpForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbAdhocGrp.OnClientSelectedIndexChanged = "rcbAdhocGrp_SelectedIndexChanged"
        rcbAdhocGrp.OnClientDropDownClosed = "rcbAdhocGrp_OnDropDownClosed"
        rcbAdhocGrp.TabIndex = 1
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        rwDownloadFile.VisibleOnPageLoad = False
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function SaveInvoiceHdrRecords(ByVal mode As String, ByVal AdhocInvHdrID As String, ByVal AdhocInvCompID As String, ByVal GrpID As String, ByVal rtbAttention As String,
                           ByVal rtbStatus As String, ByVal rdpInvoiceDate As String, ByVal rtbAddr1 As String) As String

        Dim l_conStr As New ConnString
        Dim sCon As New OracleConnection
        sCon.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim sCmd As New OracleCommand
        Dim retMsg As String = "SUCCESS"

        Try
            sCon.Open()
            Dim ErrMsg, l_AdhocInvHdrID As New OracleParameter
            sCmd = New OracleCommand("adhoc_inv_pkg.mng_adh_invoice_hdrs", sCon)
            sCmd.CommandType = Data.CommandType.StoredProcedure
            sCmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            l_AdhocInvHdrID = New OracleParameter("P_ADH_INV_HDR_ID", OracleType.Number, 10)
            l_AdhocInvHdrID.Direction = Data.ParameterDirection.InputOutput
            l_AdhocInvHdrID.Value = IIf(AdhocInvHdrID = "", DBNull.Value, AdhocInvHdrID)
            sCmd.Parameters.Add(l_AdhocInvHdrID)

            If AdhocInvCompID = "" Then
                sCmd.Parameters.Add("P_ADH_INV_COMP_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                sCmd.Parameters.Add("P_ADH_INV_COMP_ID", OracleType.Number, 10).Value = AdhocInvCompID
            End If

            If GrpID = "" Then
                sCmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                sCmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = GrpID
            End If

            sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 60).Value = rtbAttention.ToString()
            sCmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = rtbStatus.ToString()
            sCmd.Parameters.Add("P_MAILING_ADDRESS", OracleType.VarChar, 225).Value = rtbAddr1.ToString()

            If rdpInvoiceDate <> "" Then
                sCmd.Parameters.Add("P_INV_DATE", OracleType.DateTime).Value = rdpInvoiceDate
            Else
                sCmd.Parameters.Add("P_INV_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            sCmd.Parameters.Add(ErrMsg)
            sCmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                retMsg = "SUCCESS|" + l_AdhocInvHdrID.Value.ToString + "|" + mode
            Else
                retMsg = ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            retMsg = ex.Message.ToString.Replace("""", " '")
        Finally
            sCmd.Dispose()
            sCon.Dispose()
            sCon.Close()
        End Try

        Return retMsg

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function BindAdhocHdrs(ByVal adh_inv_hdr_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " &
                                " aic.company_name" &
                                " ,aic.adh_inv_comp_id " &
                                " ,g.grp_id " &
                                " ,g.grp_num " &
                                " ,g.name " &
                                " ,aih.adh_inv_hdr_id " &
                                " ,aih.inv_date " &
                                " ,aih.status" &
                                " ,aih.mailing_address " &
                                " ,aih.attention_to " &
                                " ,(SELECT " &
                                "        count(*)" &
                                "   FROM " &
                                "       adhoc_invoice_dtls	    aid" &
                                "       JOIN adhoc_receipt_inv_details arid ON(arid.ADH_INV_DET_ID=aid.ADH_INV_DET_ID) " &
                                "   WHERE " &
                                "       (aid.adh_inv_hdr_id = aih.adh_inv_hdr_id)) AppAmtCnt   " &
                                " , ( SELECT " &
                                        " ou.username " &
                                     " FROM " &
                                        " group_amd_billing_info gabi " &
                                        " JOIN organization_users ou ON (ou.org_usr_id = gabi.acc_mgr_org_usr_id ) " &
                                     " WHERE " &
                                        " gabi.grp_id = g.grp_id " &
                                     " ) account_manager " &
                                " ,aih.cancel_reason " &
                    " FROM " &
                                " adhoc_invoice_hdrs            aih   " &
                                " JOIN groups                   g    ON (g.grp_id = aih.grp_id) " &
                                " JOIN adhoc_invoice_companies  aic  ON (aic.adh_inv_comp_id = aih.adh_inv_comp_id )      " &
                    " WHERE " &
                                 " aih.adh_inv_hdr_id = " & adh_inv_hdr_id

            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("company_name").ToString + "|" + dr("grp_id").ToString + "|" + dr("grp_num").ToString + "|" + dr("name").ToString + "|" + dr("adh_inv_hdr_id").ToString + "|" + dr("inv_date").ToString + "|" + dr("status").ToString + "|" + dr("mailing_address").ToString + "|" + dr("attention_to").ToString + "|" + dr("AppAmtCnt").ToString + "|" + dr("adh_inv_comp_id").ToString + "|" + dr("account_manager").ToString + "|" + dr("cancel_reason").ToString
                dr.Close()
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAdhocInvoiceDtls(ByVal adh_inv_hdr_id As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of AdhocDtlsInfo)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daAdhocDtls As New OracleDataAdapter
        Dim dsAdhocDtls As New DataSet()
        Dim l_sortExpression As String
        Dim AdhocDtlsList As New System.Collections.Generic.List(Of AdhocDtlsInfo)
        Dim query, filterExpressionVal As String
        Dim l_AdhocDtls As New AdhocDtlsInfo
        Dim l_filterExpression As String = ""
        Dim fromRecNo, toRecNo As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            l_AdhocDtls = New AdhocDtlsInfo
            l_AdhocDtls.ErrMsg = "Session Expired"
            AdhocDtlsList.Add(l_AdhocDtls)
            Return AdhocDtlsList
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ",adh_inv_det_id"
        Else
            l_sortExpression = " ORDER BY adh_inv_det_id" & ""
        End If

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            If expression.FieldName = "memo" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(memo)"
                End If
            End If
            If expression.FieldName = "from_date" Or expression.FieldName = "to_date" Then
                If expression.FieldValue <> "" Then
                    If expression.FieldValue.IndexOf("-") < 0 Then
                        If expression.FieldValue.Length >= 6 Then
                            expression.FieldValue = expression.FieldValue.Substring(0, 2) + "-" + expression.FieldValue.Substring(2, 2) + "-" + expression.FieldValue.Substring(4)
                        End If
                    End If
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
                filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                       " FROM ( " &
                                                " SELECT " &
                                                " aid.adh_inv_det_id " &
                                                " ,aid.adh_inv_hdr_id " &
                                                " ,aidt.adh_inv_det_typ_id" &
                                                " ,aidt.adh_inv_det_typ_code" &
                                                " ,aidt.description" &
                                                " ,aid.amount" &
                                                " ,aid.memo " &
                                                " ,aid.from_date " &
                                                " ,aid.to_date " &
                                                " , SUM(aid.amount) OVER() 	total " &
                                       " FROM " &
                                                " adhoc_invoice_dtls                    aid " &
                                                " JOIN adhoc_invoice_detail_types       aidt     ON (aidt.adh_inv_det_typ_id = aid.adh_inv_det_typ_id)" &
                                       " WHERE " &
                                                " aid.adh_inv_hdr_id = " & adh_inv_hdr_id &
                                       " ORDER BY " &
                                                "aid.adh_inv_det_id " &
                                                  " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper &
                                            " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            con.Open()
            cmd = New OracleCommand(query, con)
            daAdhocDtls.SelectCommand = cmd
            daAdhocDtls.Fill(dsAdhocDtls)

            For Each drAdhocDtls As DataRow In dsAdhocDtls.Tables(0).Rows
                l_AdhocDtls = New AdhocDtlsInfo
                l_AdhocDtls.adh_inv_det_id = drAdhocDtls("adh_inv_det_id").ToString
                l_AdhocDtls.adh_inv_hdr_id = drAdhocDtls("adh_inv_hdr_id").ToString
                l_AdhocDtls.adh_inv_det_typ_id = drAdhocDtls("adh_inv_det_typ_id").ToString
                l_AdhocDtls.adh_inv_det_typ_code = drAdhocDtls("adh_inv_det_typ_code").ToString
                l_AdhocDtls.description = drAdhocDtls("description").ToString
                l_AdhocDtls.total = String.Format("{0:n}", drAdhocDtls("total")).ToString
                l_AdhocDtls.amount = String.Format("{0:n}", drAdhocDtls("amount")).ToString
                l_AdhocDtls.memo = drAdhocDtls("memo").ToString
                If drAdhocDtls("from_date") Is DBNull.Value Then
                    l_AdhocDtls.from_date = " "
                Else
                    l_AdhocDtls.from_date = Format(drAdhocDtls("from_date"), "MM-dd-yyyy")
                End If
                If drAdhocDtls("to_date") Is DBNull.Value Then
                    l_AdhocDtls.to_date = " "
                Else
                    l_AdhocDtls.to_date = Format(drAdhocDtls("to_date"), "MM-dd-yyyy")
                End If
                l_AdhocDtls.row_count = drAdhocDtls("rows_count")
                l_AdhocDtls.ErrMsg = "SUCCESS"
                AdhocDtlsList.Add(l_AdhocDtls)
            Next
        Catch ex As Exception
            l_AdhocDtls = New AdhocDtlsInfo
            l_AdhocDtls.ErrMsg = ex.Message.ToString.Replace("""", "'")
            AdhocDtlsList.Add(l_AdhocDtls)
        Finally
            dsAdhocDtls.Clear()
            daAdhocDtls.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return AdhocDtlsList
    End Function
    Public Class AdhocDtlsInfo
        Private _adh_inv_det_id As String
        Private _adh_inv_hdr_id As String
        Private _adh_inv_det_typ_id As String
        Private _adh_inv_det_typ_code As String
        Private _description As String
        Private _amount As String
        Private _total As String
        Private _memo As String
        Private _from_date As String
        Private _to_date As String
        Private _row_count As String
        Private _ErrMsg As String


        Public Property adh_inv_det_id() As String
            Get
                Return Me._adh_inv_det_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_id <> value Then
                    Me._adh_inv_det_id = value
                End If
            End Set
        End Property
        Public Property adh_inv_hdr_id() As String
            Get
                Return Me._adh_inv_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_hdr_id <> value Then
                    Me._adh_inv_hdr_id = value
                End If
            End Set
        End Property
        Public Property adh_inv_det_typ_id() As String
            Get
                Return Me._adh_inv_det_typ_id
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_typ_id <> value Then
                    Me._adh_inv_det_typ_id = value
                End If
            End Set
        End Property
        Public Property adh_inv_det_typ_code() As String
            Get
                Return Me._adh_inv_det_typ_code
            End Get
            Set(ByVal value As String)
                If Me._adh_inv_det_typ_code <> value Then
                    Me._adh_inv_det_typ_code = value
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
        Public Property amount() As String
            Get
                Return Me._amount
            End Get
            Set(ByVal value As String)
                If Me._amount <> value Then
                    Me._amount = value
                End If
            End Set
        End Property
        Public Property total() As String
            Get
                Return Me._total
            End Get
            Set(ByVal value As String)
                If Me._total <> value Then
                    Me._total = value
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
        Public Property from_date() As String
            Get
                Return Me._from_date
            End Get
            Set(ByVal value As String)
                If Me._from_date <> value Then
                    Me._from_date = value
                End If
            End Set
        End Property
        Public Property to_date() As String
            Get
                Return Me._to_date
            End Get
            Set(ByVal value As String)
                If Me._to_date <> value Then
                    Me._to_date = value
                End If
            End Set
        End Property
        Public Property row_count() As String
            Get
                Return Me._row_count
            End Get
            Set(ByVal value As String)
                If Me._row_count <> value Then
                    Me._row_count = value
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
    Public Shared Function ManageInvoiceDtls(ByVal CancelReason As String, ByVal AdhocInvXml As String) As String

        If HttpContext.Current.Session("userName") Is Nothing Then
            Return "Session Expired"
        End If

        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            Dim adhocinv As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = adhocinv
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(AdhocInvXml)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            adhocinv.Commit()
            cmd.Dispose()

            cmd = New OracleCommand("adhoc_inv_pkg.mng_adh_appr_invoice", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_ADHOC_INV_APPR_XML", OracleType.Clob).Value = IIf(templob Is Nothing, DBNull.Value, templob)
            cmd.Parameters.Add("P_CANCEL_REASON", OracleType.VarChar, 4000).Value = CancelReason
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            result = String.Format("{0}", ErrMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result

    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAdhocTypeCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim l_sqlconnstr As New ConnString
        Dim query As String
        Dim match As String = ""
        Dim whereCond As String = ""


        query = " SELECT " &
                            " aidc.adh_inv_det_typ_id" &
                            " ,aidc.adh_inv_det_typ_code" &
                            " ,aidc.description " &
                     " FROM " &
                            "  adhoc_invoice_detail_types aidc " &
                     "WHERE " &
                            " aidc.display_flag = 'Y'" &
                     " ORDER BY" &
                            "  aidc.disp_seq "

        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daAdhocTyp As New OracleDataAdapter(cmd)
        Dim dtAdhocTyp As New DataTable()

        Try
            con.Open()
            daAdhocTyp.Fill(dtAdhocTyp)
            For Each dtrow As DataRow In dtAdhocTyp.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtrow("adh_inv_det_typ_code").ToString()
                itemData.Value = dtrow("adh_inv_det_typ_id").ToString()
                itemData.Attributes.Add("description", dtrow("description").ToString())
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
            dtAdhocTyp.Dispose()
            daAdhocTyp.Dispose()
            cmd.Dispose()
            con.Close()
        End Try


        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function RunAdhocGenReport(ByVal Paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "AdhocInvoice", Paramlist, "PDF")
        Return OutFileName
    End Function
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackstage.ShowBlobDirFile(hfParam.Value)
    End Sub
    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAttachmentsCount(ByVal adh_inv_hdr_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim result As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " &
                                " count(*)  count" &
                     " FROM " &
                                " vw_backstage_attachments " &
                     " WHERE " &
                                " adh_inv_hdr_id = " & adh_inv_hdr_id
            con.Open()
            cmd = con.CreateCommand
            cmd.CommandText = query
            result = "SUCCESS|" + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    Protected Sub rbPrintInv_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrintInv.Click

        Dim retMsg As String = "SUCCESS"

        Dim l_fileNames As String = GetAttachFileNames()
        dtFiles.Columns.Add(New DataColumn("FileNames"))
        dtFiles.Columns.Add(New DataColumn("Description"))
        Try
            If l_fileNames <> "" Then
                If retMsg <> "SUCCESS" Then
                    ramAdhocGenInvoice.Alert(retMsg)
                Else
                    If l_fileNames <> "" Then
                        rgDownloadFile.DataSource = GetPrintFileList(l_fileNames)
                        rgDownloadFile.Rebind()
                    Else
                        rgDownloadFile.DataSource = New ArrayList()
                        rgDownloadFile.Rebind()
                    End If
                    dtFiles.Clear()
                    rwDownloadFile.VisibleOnPageLoad = True
                End If
                dtFiles.Dispose()
            End If
        Catch ex As Exception
            ramAdhocGenInvoice.Alert(ex.Message.ToString.Replace("""", "'") & " " & excepFileName & " Position : " & exceptPosition)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Public Function GetAttachFileNames() As String
        Dim l_files As String = ""
        Dim l_fileNams As OracleParameter
        Dim l_connStr As New ConnString
        Try
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                        " l_file_name               CLOB ; " &
                        " l_old_adh_inv_hdr_id  NUMBER := NULL ; " &
        " BEGIN " &
                        " DBMS_LOB.CREATETEMPORARY(:P_FILE_NAMES, true); " &
                        " FOR att_rec IN ( " &
                                " SELECT " &
                                    " att.att_id " &
                                    " , att.adh_inv_hdr_id " &
                                    " , att.description " &
                                " FROM " &
                                    " adhoc_invoice_hdrs 	aih " &
                                    " JOIN attachments 	att 	ON ( att.adh_inv_hdr_id = aih.adh_inv_hdr_id ) " &
                                    " JOIN attachment_types 	att_typ ON ( att_typ.att_typ_id = att.att_typ_id ) " &
                                " WHERE " &
                                    " aih.adh_inv_hdr_id = :P_ADH_INV_HDR_ID " &
                                " ORDER BY " &
                                    " att.adh_inv_hdr_id, att.att_id DESC " &
                         " ) " &
                        " LOOP " &
                                        " /*  Copying file to blob directory */ " &
                                        " att_pkg.export_attachment ( att_rec.att_id, l_file_name ) ; " &
                                        " IF DBMS_LOB.GETLENGTH(:P_FILE_NAMES) > 0 THEN " &
                                            " IF l_old_adh_inv_hdr_id = att_rec.adh_inv_hdr_id THEN " &
                                            "   :P_FILE_NAMES := :P_FILE_NAMES || ';' ; " &
                                            " ELSE " &
                                            "   :P_FILE_NAMES := :P_FILE_NAMES || '~' || att_rec.adh_inv_hdr_id || '|' ; " &
                                            " END IF ; " &
                                        " ELSE " &
                                        "   :P_FILE_NAMES := att_rec.adh_inv_hdr_id || '|' ; " &
                                        " END IF ; " &
                                        " :P_FILE_NAMES := :P_FILE_NAMES || l_file_name || '^' || att_rec.description ; " &
                                        " l_old_adh_inv_hdr_id := att_rec.adh_inv_hdr_id ; " &
                        " END LOOP ; " &
                        " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " RAISE_APPLICATION_ERROR(-20001, SQLERRM);" &
        " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_ADH_INV_HDR_ID", OracleType.Number).Value = hfAdhocInvHdrID.Value
            l_fileNams = New OracleParameter("P_FILE_NAMES", OracleType.Clob)
            l_fileNams.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_fileNams)
            con.Open()
            cmd.ExecuteNonQuery()
            l_files = TryCast(l_fileNams.Value, OracleLob).Value
        Catch ex As Exception
            ramAdhocGenInvoice.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_files
    End Function
    Public Function GetPrintFileList(ByVal l_attachedFileList As String) As DataTable
        Dim filePath As String = ""
        Dim fileName As String = ""
        Dim l_currTxnID As String = ""
        Dim randomNumber As New Random()
        Dim l_attachFileNames As String() = l_attachedFileList.Split("~")
        Dim l_files As String()
        Dim drFile As DataRow
        drFile = dtFiles.NewRow()
        drFile("FileNames") = hfParam.Value
        drFile("Description") = "ADHOC INVOICE_" & hfAdhocInvHdrID.Value
        dtFiles.Rows.Add(drFile)
        For fileIndex As Integer = 0 To l_attachFileNames.Length - 1
            l_files = l_attachFileNames(fileIndex).Split("|")(1).Split(";")

            If l_files.Length > 0 Then
                If l_files(0).Split(".")(1) = "PDF" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileNames") = l_files(0).Split("^")(0)
                    drFile("Description") = l_files(0).Split("^")(1)
                    dtFiles.Rows.Add(drFile)
                ElseIf l_files(0).Split("^")(0).Split(".")(1) = "TXT" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileNames") = l_files(0).Split("^")(0)
                    drFile("Description") = l_files(0).Split("^")(1)
                    dtFiles.Rows.Add(drFile)
                ElseIf l_files(0).Split("^")(0).Split(".")(1) = "DOCX" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileNames") = l_files(0).Split("^")(0)
                    drFile("Description") = l_files(0).Split("^")(1)
                    dtFiles.Rows.Add(drFile)
                ElseIf l_files(0).Split("^")(0).Split(".")(1) = "DOC" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileNames") = l_files(0).Split("^")(0)
                    drFile("Description") = l_files(0).Split("^")(1)
                    dtFiles.Rows.Add(drFile)
                Else
                    drFile = dtFiles.NewRow()
                    drFile("FileNames") = l_files(0).Split("^")(0)
                    drFile("Description") = l_files(0).Split("^")(1)
                    dtFiles.Rows.Add(drFile)
                End If

                For fileItem As Integer = 1 To l_files.Length - 1
                    excepFileName = " FileNames - " + l_files(fileItem)
                    If l_files(fileItem).Split("^")(0).Split(".")(1) = "PDF" Then
                        exceptPosition = "Before Opendocument "
                        exceptPosition = "Before Append document "
                        filePath = Session("blob_dir") & fileName
                        exceptPosition = "Before Saving " + filePath
                        exceptPosition = "Before Opendocument with the saved "
                        drFile = dtFiles.NewRow()
                        drFile("FileNames") = l_files(fileItem).Split("^")(0)
                        drFile("Description") = l_files(fileItem).Split("^")(1)
                        dtFiles.Rows.Add(drFile)
                    ElseIf l_files(fileItem).Split("^")(0).Split(".")(1) = "TXT" Then
                        drFile = dtFiles.NewRow()
                        drFile("FileNames") = l_files(fileItem).Split("^")(0)
                        drFile("Description") = l_files(fileItem).Split("^")(1)
                        dtFiles.Rows.Add(drFile)
                    ElseIf l_files(fileItem).Split("^")(0).Split(".")(1) = "DOCX" Then
                        drFile = dtFiles.NewRow()
                        drFile("FileNames") = l_files(fileItem).Split("^")(0)
                        drFile("Description") = l_files(fileItem).Split("^")(1)
                        dtFiles.Rows.Add(drFile)
                    ElseIf l_files(fileItem).Split("^")(0).Split(".")(1) = "DOC" Then
                        drFile = dtFiles.NewRow()
                        drFile("FileNames") = l_files(fileItem).Split("^")(0)
                        drFile("Description") = l_files(fileItem).Split("^")(1)
                        dtFiles.Rows.Add(drFile)
                    Else
                        drFile = dtFiles.NewRow()
                        drFile("FileNames") = l_files(fileItem).Split("^")(0)
                        drFile("Description") = l_files(fileItem).Split("^")(1)
                        dtFiles.Rows.Add(drFile)
                    End If
                Next
            End If
        Next
        Return dtFiles
    End Function
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetAccountManager(ByVal grp_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim query As String
        Dim result As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " SELECT " &
                        " ou.username " &
                    " FROM " &
                        " group_amd_billing_info gabi" &
                        " JOIN organization_users ou ON ( ou.org_usr_id = gabi.acc_mgr_org_usr_id ) " &
                    " WHERE " &
                        " gabi.grp_id = " & grp_id
            con.Open()
            cmd = con.CreateCommand
            cmd.CommandText = query
            result = cmd.ExecuteScalar
            If result <> "" Then
                result = result.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result

    End Function
    Protected Sub rgDownloadFile_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDownloadFile.ItemCommand
        If e.CommandName = "ViewAttach" Then
            DownloadFile(TryCast(sender, RadGrid).MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("FileNames"))
        End If
    End Sub

    Public Sub DownloadFile(ByVal fileName As String)
        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & fileName)

        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(fileName, 4) = ".PDF") Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & fileName) Then
            HttpContext.Current.Response.TransmitFile(Session("blob_dir") & fileName)
        End If

        HttpContext.Current.Response.End()
    End Sub
End Class