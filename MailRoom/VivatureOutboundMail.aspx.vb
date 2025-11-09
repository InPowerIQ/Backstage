'=======================================================================================
'' Purpose : Mail Room page for AR Outbound

''   Who                    When                What  
'' ----------            -----------           -------
''  Prasanna            23-Dec-2015         Initial
''
''  Sridevi K R         21-Jan-2016         Removed calling Procedure from UpdateARBatch-  Named Routine
''
''  Prasanna            01-Feb-2016         Fixed error of find batch while selecting All
''
''  Prasanna            02-Feb-2016         Shows exception message changed.
''
''  Prasanna            03-Feb-2016         Added a new button for Print Address. Print Address button calling AR_Label.trdx.
''
''  Prasanna            04-Feb-2016         Added a new field to get No Of Empty Labels.
''
''  Prasanna            12-Feb-2016         Shows HCFA Orginal Form list separately in Downlod File window by checking attachment type is 'OUT_ARHCFA'
''
'' Dhamu                20-Apr-2016         Restrict parentDoc only for PDF
''
'' Prasanna             27-Apr-2016         Change the Parameter size in Creating Batch block and GetAttachFileNames.
''
'' Prasanna             31-May-2016         Handled JPG format file in GetPrintFileList function
''
'' Sridevi K R          05-aug-2016         Added Paging for the grid to allow 15 Txns only to Create a batch
''
'' Freeda               16-sep-2016         To add StyleSheet
''
'' Vignesh Babu.S.S     16-Dec-2016         To change "ucAttachment" to "ucClientAttachments"
''                                          Added Ajax Loading panel to "Print Address Label" Button For Report.      
''
'' Dhamu                01-Feb-2017         Fixed "Object Reference not set to an Instance", "HRESULT" issue because of server Version and dll is mismatch. Finally we installed latest version if ASPPDF 4.6 and copied correct dll into bin. No changes in pages
''
'' Sridevi K R          14-Mar-2017         Change the doc Ref number to upper position because of printer margin cut off
''
'' Sridevi K R          14-Mar-2017         Change the Doc ref to Right side and visible the Page 1 of 1 --only for HCFA forms
''
'' Sridevi K R          23-Mar-2017         changed the Doc ref# printing location
''
'' Sridevi K R          27-Mar-2017         Fix overlapping issue
''
'' Dhamu                17-Jul-2017         Added filename in exception message
''
'' Dhamu                18-Jul-2017         Added AR Ref# into alert message if file has an issue
''
'' KKSri                25-Jun-2018         Fix for File is being used by another process 
''
'' Dhamu                16-Aug-2018         Added Random number for Unique file Name
''
'' Dhamu                17-Aug-2018         Convert Random number to int type
''
'' Dhamu                22-Aug-2018         Added PrimaryKey into File Name to avoid duplicate name
''
'' Anusha               12-Dec-2018         Changed Report calling path via ReportsWS webservice.
'' 
'' Sruthi V             14-Feb-2019         Added new tab - Create Pre Auth Batch
''
'' Pavithra D           14-Feb-2019         Added new tab - Print Pre Auth Batch
''
'' Sridevi K R          02-Jul-2019         Added AR Ref# in concat string of files
''
'' Saranya. A           16-Jul-2019         Removed unwanted code and ctrl+K+D
''
'' Saranya. A           17-Jul-2019         Added AR Ref # in Search Batches (AR Outbound Batches)
''
'' Saranya. A           24-Jul-2019         Added Pre Auth Txn# in Search Batches (Pre Auth Outbound Batches)
''
'' Pavithra D           10-Dec-2019         Attachment changes based on latest response type
''
'' Vijaya Vaishnavi J M 31-Mar-2020        Change the datatype of oracleparameter from 'varchar' into 'char'
''                                         To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                         Function Name - rbCreateBatch_Click, UpdateARBatch, rbCreatePreAuth_Click, UpdatePreAuthBatch
''
'' Vignesh B            21-Oct-2021        Added Paging for the grid to allow 10 Txns only to Create a batch
''
'' Vignesh B            27-Oct-2021        Added new button to separate the batch in printAR Batch tab.
'=====================================================================================================================

Imports ASPPDFLib
Imports System.Data
Imports System.Data.OracleClient
Imports System.IO
Imports System.Web.Services
Imports Telerik.Web.UI
Imports System.Reflection
Imports ReportsWS

Partial Class MailRoom_VivatureOutboundMail
    Inherits System.Web.UI.Page
    Dim report As New wsBackStage
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_findError As String
    Dim dtFiles As New DataTable("TableFile")
    Dim excepFileName As String = ""
    Dim exceptPosition As String    'kksri added on 6/25/18

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsARQueue.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsPrintARRecord.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsCreatePreAuthBatch.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsPrintPreAuthRecord.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rdpBatchDate.SelectedDate = Date.Today
        End If
        rwDownloadFileList.VisibleOnPageLoad = False
        rwDownloadPreAuthFileList.VisibleOnPageLoad = False
        rgPrintARRecord.MasterTableView.GetColumn("ChkSelectColumn").Visible = False
        rbPrintBatch.Visible = True
        rbPrintBatchLabel.Visible = True
        lblAddressEmptyCount.Visible = True
        rntbEmptyLabelCount.Visible = True
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    ''Added by Anusha on 12-Dec-2018 for changing Report calling path via ReportsWS webservice.
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunVivatureOutboundMailReport(ByVal paramlist As String, ByVal reportname As String, ByVal destformat As String) As String
        Dim OutFileName As String = ""
        Dim ReportWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportname, paramlist, destformat)
        Return OutFileName
    End Function

    Protected Sub rbPrint_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrintBatch.Click

        Dim IsNeedUpdate As Boolean = (rtbPrintStatus.Text = "NEW")
        Dim retMsg As String = "SUCCESS"

        Dim l_fileNames As String = GetAttachFileNames("'COVERSHEET', 'OUTBOUNDAR'")
        Dim l_hcfaFiles As String = GetAttachFileNames("'OUT_ARHCFA'")
        dtFiles.Columns.Add(New DataColumn("FileName"))
        dtFiles.Columns.Add(New DataColumn("Ref#"))

        Try
            If l_fileNames <> "" Or l_hcfaFiles <> "" Then


                If (rtbPrintStatus.Text = "NEW") Then
                    retMsg = UpdateARBatch(hfBatchID.Value)
                End If

                If retMsg <> "SUCCESS" Then
                    ramARMailOut.Alert(retMsg)
                Else
                    If l_fileNames <> "" Then
                        rgDownloadFile.DataSource = GetPrintFileList(l_fileNames, "COVERSHEETLETTER")
                        rgDownloadFile.Rebind()
                    Else
                        rgDownloadFile.DataSource = New ArrayList()
                        rgDownloadFile.Rebind()
                    End If
                    dtFiles.Clear()
                    If l_hcfaFiles <> "" Then
                        rgHcfaForms.DataSource = GetPrintFileList(l_hcfaFiles, "HCFAFORM")
                        rgHcfaForms.Rebind()
                    Else
                        rgHcfaForms.DataSource = New ArrayList()
                        rgHcfaForms.Rebind()
                    End If

                    rwDownloadFileList.Title = String.Format("Files for Batch - {0}/{1}", rtbPrintDesc.Text, rtbPrintBatDate.Text)
                    rwDownloadFileList.VisibleOnPageLoad = True

                End If
                dtFiles.Dispose()
            End If

        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.ToString.Replace("""", "'") & " " & excepFileName & " Position : " & exceptPosition)
        Finally

            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Public Function ConvertTxtToPdf(ByVal inputFN As String) As String
        Dim outputFN As String = ""
        Dim pdf As New PdfManager
        Dim txtDoc As IPdfDocument = pdf.CreateDocument
        txtDoc.Title = "Student Txns"
        txtDoc.Creator = "Prasanna"
        Dim page As IPdfPage = txtDoc.Pages.Add(612, 792)
        Dim str As String = pdf.LoadTextFromFile(Session("blob_dir") & inputFN)

        Dim pageParam As IPdfParam = pdf.CreateParam("x=10, y=782;")

        Do While Len(str) > 0
            Dim count As Integer = page.Canvas.DrawText(str, pageParam, txtDoc.Fonts("Segoe UI"))
            If count = Len(str) Then Exit Do

            page = page.NextPage
            str = Right(str, Len(str) - count)
        Loop
        Dim concatString1 As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        outputFN = "ARTextFile_" & concatString1 & ".pdf"
        txtDoc.Save(Session("blob_dir") & outputFN, False)
        txtDoc.Close()
        Return outputFN
    End Function

    Protected Sub rbGetARRecord_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetARRecord.Click
        rgARQueueTxns.Rebind()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetARBatches(ByVal sortExpression As String, ByVal filterExpression As String, ByVal ARRefNum As String) As System.Collections.Generic.IList(Of ARBatch)
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim daARBatch As New OracleDataAdapter
        Dim dsARBatch As New DataSet()
        Dim arBatList As New System.Collections.Generic.List(Of ARBatch)
        Dim l_ar_batches As New ARBatch
        Dim whereCond As String = ""

        If sortExpression = "" Then
            sortExpression = "BatchDate desc,BatchName"
        End If

        If ARRefNum <> "" Then
            whereCond = " AND EXISTS (SELECT 1 FROM pm_ar_queue_txns paqt WHERE  paqt.ar_outbound_batch_id = aob.ar_outbound_batch_id AND paqt.pm_ar_queue_txn_id LIKE " & ARRefNum & ")"
        End If
        Try
            con.Open()
            query = "Select " &
                            " aob.ar_outbound_batch_id                  BatID" &
                            " , aob.description                         BatchName" &
                            " , TO_CHAR(aob.batch_date,'MM-dd-yyyy')    BatchDate " &
                            " , aob.status " &
                        " FROM " &
                            " ar_outbound_batches aob " &
                        " WHERE " &
                            " 1 = 1 " &
                            filterExpression.ToUpper &
                            whereCond &
                        " ORDER BY " & sortExpression

            cmd = New OracleCommand(query, con)
            daARBatch.SelectCommand = cmd
            daARBatch.Fill(dsARBatch)

            For Each drARBatch As DataRow In dsARBatch.Tables(0).Rows
                l_ar_batches = New ARBatch
                l_ar_batches.BatID = drARBatch("BatID").ToString
                l_ar_batches.BatName = drARBatch("BatchName").ToString
                l_ar_batches.BatchDate = drARBatch("BatchDate").ToString
                l_ar_batches.Status = drARBatch("status").ToString
                l_ar_batches.ErrMsg = "SUCCESS"
                arBatList.Add(l_ar_batches)
            Next
        Catch ex As Exception
            l_ar_batches = New ARBatch
            l_ar_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
            arBatList.Add(l_ar_batches)
        Finally
            dsARBatch.Dispose()
            daARBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return arBatList
    End Function

    Public Class ARBatch
        Private _BatID As String
        Private _BatName As String
        Private _Status As String
        Private _BatchDate As String
        Private _ErrMsg As String

        Public Property BatID As String
            Get
                Return Me._BatID
            End Get
            Set(ByVal value As String)
                If Me._BatID <> value Then
                    Me._BatID = value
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

    Protected Sub rbCreateBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateBatch.Click
        Dim errMsg, batID As OracleParameter
        Dim l_pmARQTxnID As String = ""

        Try
            For Each selItem As GridDataItem In rgARQueueTxns.SelectedItems
                If l_pmARQTxnID = "" Then
                    l_pmARQTxnID = selItem.GetDataKeyValue("pm_ar_queue_txn_id")
                Else
                    l_pmARQTxnID = l_pmARQTxnID & "," & selItem.GetDataKeyValue("pm_ar_queue_txn_id")
                End If
            Next

            con = New OracleConnection(l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            Dim inertQuery As String = " DECLARE " &
                                         " l_ar_out_bat_id  NUMBER ; " &
                                        " BEGIN " &
                                              " /* creating batch for AR Records */ " &
                                              " INSERT INTO " &
                                                    " ar_outbound_batches " &
                                                          " ( " &
                                                                " batch_date " &
                                                                " , description " &
                                                                " , status " &
                                                                " , org_usr_id " &
                                                          " ) " &
                                                    " VALUES " &
                                                          " ( " &
                                                                " :P_BATCH_DATE " &
                                                                " , :P_DESCRIPTION " &
                                                                " , 'NEW' " &
                                                                " , :P_ORG_USR_ID " &
                                                          " ) " &
                                                    " RETURNING " &
                                                          " ar_outbound_batch_id " &
                                                    " INTO " &
                                                          " l_ar_out_bat_id ; " &
                                                          ":P_AR_OUTBOUND_BATCH_ID := l_ar_out_bat_id ;" &
                                              " /* Update the txn to set the batch id     */ " &
                                              " EXECUTE IMMEDIATE " &
                                                    " 'UPDATE pm_ar_queue_txns SET ar_outbound_batch_id = ' || l_ar_out_bat_id || ' WHERE pm_ar_queue_txn_id IN ( ' || :P_PM_AR_Q_TXN_ID || ' ) ' ; " &
                                              " :P_MESSAGE := 'SUCCESS'; " &
                                        " EXCEPTION " &
                                              " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'ERR in creating Ar Outbound batch - ' || SQLERRM ; " &
                                                    " ROLLBACK; " &
                                        " END; "
            cmd = New OracleCommand(inertQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = rdpBatchDate.SelectedDate
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 40).Value = rtbDescription.Text
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = Session("org_usr_id")
            cmd.Parameters.Add("P_PM_AR_Q_TXN_ID", OracleType.VarChar, 4000).Value = l_pmARQTxnID   '' Modified by Prasanna on 27-Apr-2016

            batID = New OracleParameter("P_AR_OUTBOUND_BATCH_ID", OracleType.Number)
            batID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(batID)

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                ramARMailOut.Alert(errMsg.Value.ToString.Replace("""", "'"))
            Else

                hfBatchID.Value = batID.Value.ToString
                ramARMailOut.Alert("Batch '" + batID.Value.ToString + "' created successfully. Press Ok to continue.")
                rtsCreateBatch.SelectedIndex = 1
                rmCreateBatch.SelectedIndex = 1
                hfBatchID.Value = batID.Value.ToString
                rtbDescription.Text = ""
                rdpBatchDate.SelectedDate = Date.Today
                rgARQueueTxns.Rebind()
                GetARBatchInfo(hfBatchID.Value)
            End If
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rgARQueueTxns_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgARQueueTxns.ItemCommand, rgPrintARRecord.ItemCommand
        rgPrintARRecord.Rebind()
    End Sub

    Protected Sub rgARQueueTxns_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgARQueueTxns.ItemDataBound, rgPrintARRecord.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            TryCast(e.Item.FindControl("lnkDocCount"), LinkButton).OnClientClick = String.Format("javascript: return lnkDocCount_OnClientClick('{0}');", TryCast(sender, RadGrid).MasterTableView.DataKeyValues(e.Item.ItemIndex)("pm_ar_queue_txn_id"))
        End If
        rgPrintARRecord.MasterTableView.GetColumn("ChkSelectColumn").Visible = False
        rbCreateSeparateBatch.Visible = False
        rbSeparatebatchCancel.Visible = False
    End Sub

    Public Function UpdateARBatch(ByVal l_ar_outbound_bat_id As Integer) As String
        Dim retMsg As String = "SUCCESS"
        Dim errMsg As OracleParameter
        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            Dim updQuery As String = " BEGIN " &
                                        " UPDATE ar_outbound_batches SET status = 'PRINTED' WHERE ar_outbound_batch_id = :P_AR_OUTBOUND_BATCH_ID; " &
                                        " UPDATE pm_ar_queue_txns SET outbound_status = 'SENT' WHERE ar_outbound_batch_id = :P_AR_OUTBOUND_BATCH_ID; " &
                                        " :P_MESSAGE := 'SUCCESS'; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'ERR in updating Ar Outbound batch - ' || SQLERRM ; " &
                                    " END; "

            con.Open()
            cmd = New OracleCommand(updQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_AR_OUTBOUND_BATCH_ID", OracleType.Number).Value = l_ar_outbound_bat_id
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                retMsg = errMsg.Value.ToString.Replace("""", "'")
            Else
                GetARBatchInfo(l_ar_outbound_bat_id)
            End If
        Catch ex As Exception
            retMsg = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try


        Return retMsg
    End Function

    Public Sub GetARBatchInfo(ByVal l_ar_outbound_batch_id As Integer)
        Dim drARBatch As OracleDataReader
        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            Dim query As String = " SELECT " &
                                    " TO_CHAR(batch_date, 'MM-dd-yyyy') BatchDate " &
                                    " , description " &
                                    " , status " &
                                    " , ar_outbound_batch_id " &
                                " FROM " &
                                    " ar_outbound_batches " &
                                " WHERE " &
                                    " ar_outbound_batch_id = " & l_ar_outbound_batch_id
            con.Open()
            cmd = New OracleCommand(query, con)
            drARBatch = cmd.ExecuteReader()

            If drARBatch.HasRows Then
                drARBatch.Read()
                rtbBatchNum.Text = drARBatch("ar_outbound_batch_id").ToString
                rtbPrintBatDate.Text = drARBatch("BatchDate").ToString
                rtbPrintDesc.Text = drARBatch("description")
                rtbPrintStatus.Text = drARBatch("status")
                drARBatch.Close()
            Else
                rtbBatchNum.Text = ""
                rtbPrintBatDate.Text = ""
                rtbPrintDesc.Text = ""
                rtbPrintStatus.Text = ""
            End If
            drARBatch.Dispose()

            rgPrintARRecord.Rebind()
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rtsCreateBatch_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsCreateBatch.TabClick
        If rtsCreateBatch.SelectedTab.Value = "Print_Batch" Then
            hfBatchID.Value = "0"
            rtbBatchNum.Text = ""
            GetARBatchInfo(hfBatchID.Value)

        ElseIf rtsCreateBatch.SelectedTab.Value = "Create_Pre_Auth_Batch" Then
            rtbCreatePreAuthDesc.Text = ""
            rdpCreatePreAuthDatepicker.SelectedDate = Date.Today

        ElseIf rtsCreateBatch.SelectedTab.Value = "Print_Pre_Auth_Batch" Then
            hfBatchID.Value = "0"
            rtbPreAuthBatchNum.Text = ""
            GetPreAuthBatchInfo(hfBatchID.Value)

        Else
            rtbDescription.Text = ""
            rdpBatchDate.SelectedDate = Date.Today
        End If

    End Sub

    Protected Sub rgDownloadFile_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDownloadFile.ItemCommand, rgHcfaForms.ItemCommand
        If e.CommandName = "ViewAttach" Then
            DownloadFile(TryCast(sender, RadGrid).MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("FileName"))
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

    Protected Sub btnViewAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAttach.Click
        Dim retMsg As String = "SUCCESS"
        If (rtbPrintStatus.Text = "NEW") Then
            retMsg = UpdateARBatch(hfBatchID.Value)
        End If

        If retMsg <> "SUCCESS" Then
            ramARMailOut.Alert(retMsg)
        Else
            Dim l_singleFile As String() = GetAttachFileNames("'COVERSHEET', 'OUTBOUNDAR'").Split("|")

            Dim l_downFileName As String = ""
            Dim pdf As New PdfManager
            Dim parentDoc As IPdfDocument = pdf.CreateDocument


            If l_singleFile(1).Split(".")(1) = "PDF" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & l_singleFile(1))
            ElseIf l_singleFile(1).Split(".")(1) = "TXT" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & ConvertTxtToPdf(l_singleFile(1)))
            ElseIf l_singleFile(1).Split(".")(1) = "DOCX" Then
                l_downFileName = l_singleFile(1)
            ElseIf l_singleFile(1).Split(".")(1) = "DOC" Then
                l_downFileName = l_singleFile(1)
            End If

            For Each Page As IPdfPage In parentDoc.Pages
                Page.Canvas.DrawText(String.Format("Doc Ref # : {0}", l_singleFile(0)), "x=480, y=19; width=612, height=792;", parentDoc.Fonts("Segoe UI"))
            Next
            l_downFileName = "parentDoc_" & DateTime.Now.Millisecond & ".pdf"
            parentDoc.Save(Session("blob_dir") & l_downFileName, True)

            DownloadFile(l_downFileName)
        End If
    End Sub

    Public Function GetAttachFileNames(ByVal l_attTypes As String) As String
        Dim l_files As String = ""
        Dim l_fileNams As OracleParameter

        Try
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                        " l_file_name               CLOB ; " &
                        " l_old_pm_ar_queue_txn_id  NUMBER := NULL ; " &
        " BEGIN " &
                        " DBMS_LOB.CREATETEMPORARY(:P_FILE_NAMES, true); " &
                        " FOR att_rec IN ( " &
                                " SELECT " &
                                    " att.att_id " &
                                    " , att.pm_ar_queue_txn_id " &
                                " FROM " &
                                    " pm_ar_queue_txns 	paqt " &
                                    " JOIN attachments 	att 	ON ( att.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) " &
                                    " JOIN attachment_types 	att_typ ON ( att_typ.att_typ_id = att.att_typ_id ) " &
                                " WHERE " &
                                    " paqt.ar_outbound_batch_id = :P_AR_OUTBOUND_BATCH_ID " &
                                    " AND att_typ.att_typ_code IN (" & l_attTypes & ") " &
                                " ORDER BY " &
                                    " att.pm_ar_queue_txn_id, att_typ.att_typ_code, att.att_id " &
                         " ) " &
                        " LOOP " &
                                        " /*  Copying file to blob directory */ " &
                                        " att_pkg.export_attachment ( att_rec.att_id, l_file_name ) ; " &
                                        " IF DBMS_LOB.GETLENGTH(:P_FILE_NAMES) > 0 THEN " &
                                            " IF l_old_pm_ar_queue_txn_id = att_rec.pm_ar_queue_txn_id THEN " &
                                            "   :P_FILE_NAMES := :P_FILE_NAMES || ',' ; " &
                                            " ELSE " &
                                            "   :P_FILE_NAMES := :P_FILE_NAMES || '~' || att_rec.pm_ar_queue_txn_id || '|' ; " &
                                            " END IF ; " &
                                        " ELSE " &
                                        "   :P_FILE_NAMES := att_rec.pm_ar_queue_txn_id || '|' ; " &
                                        " END IF ; " &
                                        " :P_FILE_NAMES := :P_FILE_NAMES || l_file_name ; " &
                                        " l_old_pm_ar_queue_txn_id := att_rec.pm_ar_queue_txn_id ; " &
                        " END LOOP ; " &
                        " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " RAISE_APPLICATION_ERROR(-20001, SQLERRM);" &
        " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_AR_OUTBOUND_BATCH_ID", OracleType.Number).Value = hfBatchID.Value
            l_fileNams = New OracleParameter("P_FILE_NAMES", OracleType.Clob)   '' Modified by Prasanna on 27-Apr-2016
            l_fileNams.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_fileNams)
            con.Open()
            cmd.ExecuteNonQuery()
            l_files = TryCast(l_fileNams.Value, OracleLob).Value
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_files
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetCurrentDateTime() As String
        Dim date_time As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        Return date_time
    End Function

    Public Function GetPrintFileList(ByVal l_attachedFileList As String, ByVal fileMode As String) As DataTable
        Dim filePath As String = ""
        Dim fileName As String = ""
        Dim pdf As New PdfManager
        Dim l_currTxnID As String = ""
        Dim parentDoc As IPdfDocument = pdf.CreateDocument
        Dim childDoc As IPdfDocument = pdf.CreateDocument

        Dim l_attachFileNames As String() = l_attachedFileList.Split("~")
        Dim l_collection As New Generic.List(Of IPdfDocument)
        Dim l_files As String()


        Dim drFile As DataRow

        For fileIndex As Integer = 0 To l_attachFileNames.Length - 1
            l_files = l_attachFileNames(fileIndex).Split("|")(1).Split(",")

            If l_files.Length > 0 Then
                If l_files(0).Split(".")(1) = "PDF" Then
                    parentDoc = pdf.OpenDocument(Session("blob_dir") & l_files(0))
                ElseIf l_files(0).Split(".")(1) = "TXT" Then
                    parentDoc = pdf.OpenDocument(Session("blob_dir") & ConvertTxtToPdf(l_files(0)))
                ElseIf l_files(0).Split(".")(1) = "DOCX" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files(0)
                    drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                    dtFiles.Rows.Add(drFile)
                ElseIf l_files(0).Split(".")(1) = "DOC" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files(0)
                    drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                    dtFiles.Rows.Add(drFile)
                Else
                    ' Added by Prasanna on 31-May-2016
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files(0)
                    drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                    dtFiles.Rows.Add(drFile)
                End If

                For fileItem As Integer = 1 To l_files.Length - 1
                    ' Dhamu Added Random number for Unique
                    Dim randomNumber As New Random()
                    Dim concatString As String = l_attachFileNames(fileIndex).Split("|")(0) + DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString + Convert.ToInt32(randomNumber.Next(1, 99)).ToString
                    concatString = concatString & "_" & l_files(fileItem).Split("_")(0) & "_" & fileItem    ' kksri added 06-25-2018 ' Dhamu Added PrimaryKey on 08-22-2018
                    excepFileName = "Ref# " + l_attachFileNames(fileIndex).Split("|")(0) + " FileName - " + l_files(fileItem)
                    If l_files(fileItem).Split(".")(1) = "PDF" Then
                        exceptPosition = "Before Opendocument "     ' kksri added on 06-25-2018
                        childDoc = pdf.OpenDocument(Session("blob_dir") & l_files(fileItem))
                        exceptPosition = "Before Append document "  ' kksri added on 06-25-2018
                        parentDoc.AppendDocument(childDoc)
                        fileName = "ChildDocTemp_" & concatString & ".pdf"
                        filePath = Session("blob_dir") & fileName
                        exceptPosition = "Before Saving " + filePath ' kksri added on 06-25-2018
                        parentDoc.Save(filePath, True)
                        exceptPosition = "Before Opendocument with the saved " ' kksri added on 06-25-2018
                        parentDoc = pdf.OpenDocument(filePath)
                    ElseIf l_files(fileItem).Split(".")(1) = "TXT" Then
                        childDoc = pdf.OpenDocument(Session("blob_dir") & ConvertTxtToPdf(l_files(fileItem)))
                        parentDoc.AppendDocument(childDoc)
                        fileName = "ChildDocTemp_" & concatString & ".pdf"
                        filePath = Session("blob_dir") & fileName
                        parentDoc.Save(filePath, True)
                        parentDoc = pdf.OpenDocument(filePath)
                    ElseIf l_files(fileItem).Split(".")(1) = "DOCX" Then
                        drFile = dtFiles.NewRow()
                        drFile("FileName") = l_files(fileItem)
                        drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                        dtFiles.Rows.Add(drFile)
                    ElseIf l_files(fileItem).Split(".")(1) = "DOC" Then
                        drFile = dtFiles.NewRow()
                        drFile("FileName") = l_files(fileItem)
                        drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                        dtFiles.Rows.Add(drFile)
                    Else
                        '' Added by Prasanna on 31-May-2016
                        drFile = dtFiles.NewRow()
                        drFile("FileName") = l_files(fileItem)
                        drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                        dtFiles.Rows.Add(drFile)
                    End If

                Next
            End If
            'Dhamu added Condition for Only PDF
            If l_attachFileNames(fileIndex).Contains(".PDF") Then   '' Modified by Prasanna on 31-May-2016
                parentDoc.Title = l_attachFileNames(fileIndex).Split("|")(0)
                l_collection.Add(parentDoc)
            End If
            l_findError = "Total Pages Read " + fileIndex.ToString
        Next
        Dim l_pagePosition As String = ""

        Dim masterPdf As IPdfDocument = pdf.CreateDocument
        Dim i As Integer = 0
        For Each pdfItem As IPdfDocument In l_collection
            For Each Page As IPdfPage In pdfItem.Pages
                Dim Table1 As IPdfTable = masterPdf.CreateTable("rows=1; cols=1; width=180; height=25; border=0; cellborder=0; cellspacing=0; bgcolor=White")
                Table1.At(1, 1).AddText(String.Format("Doc Ref # : {0} - Page {1} of {2}", pdfItem.Title, Page.Index, pdfItem.Pages.Count), "", pdfItem.Fonts("Segoe UI"))
                Page.Canvas.DrawTable(Table1, "x=385; y=28;")
            Next

            Dim concatString As String = pdfItem.Title + DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
            fileName = "parentDoc_" & concatString.ToString & ".pdf"
            filePath = Session("blob_dir") & fileName
            pdfItem.Save(filePath, True)
            pdfItem = pdf.OpenDocument(filePath)
            masterPdf.AppendDocument(pdfItem)
            i = i + 1
            l_findError = l_findError + " - Total Page Merged " + i.ToString
        Next
        Dim concatString1 As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        fileName = fileMode & concatString1.ToString & ".PDF"
        filePath = Session("blob_dir") & fileName
        Dim strtFile As String = masterPdf.Save(filePath, False)

        drFile = dtFiles.NewRow()
        drFile("FileName") = fileName
        drFile("Ref#") = ""
        dtFiles.Rows.InsertAt(drFile, 0)

        Return dtFiles
    End Function

    '' Added By Vignesh Babu.S.S on 12-19-2016
    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        report.ShowBlobDirFile(hfParam.Value)
    End Sub

    ''Added by sruthi
    Protected Sub rbCreatePreAuth_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreatePreAuth.Click
        Dim ErrMsg, batchID As OracleParameter
        Dim l_adsPreAuthQueTxnID As String = ""
        Try
            For Each selItem As GridDataItem In rgCreatePreAuthBatch.SelectedItems
                If l_adsPreAuthQueTxnID = "" Then
                    l_adsPreAuthQueTxnID = selItem.GetDataKeyValue("ads_pre_aut_que_txn_id")
                Else
                    l_adsPreAuthQueTxnID = l_adsPreAuthQueTxnID & "," & selItem.GetDataKeyValue("ads_pre_aut_que_txn_id")
                End If
            Next

            con = New OracleConnection(l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            Dim inertQuery As String = " DECLARE " &
                                         " l_pre_auth_out_bch_id        NUMBER ; " &
                                         " P_PRE_AUTH_OUT_BCH_ID        NUMBER ; " &
                                         " P_MESSAGE                    VARCHAR2(4000) ; " &
                                        " BEGIN " &
                                              " /* creating batch for PRE AUTH Records */ " &
                                              " INSERT INTO " &
                                                    " pre_auth_outbound_batches " &
                                                          " ( " &
                                                                " batch_date " &
                                                                " , description " &
                                                                " , status " &
                                                                " , org_usr_id " &
                                                          " ) " &
                                                    " VALUES " &
                                                          " ( " &
                                                                " :P_BATCH_DATE " &
                                                                " , :P_DESCRIPTION " &
                                                                " , 'NEW' " &
                                                                " , :P_ORG_USR_ID " &
                                                          " ) " &
                                                    " RETURNING " &
                                                          " pre_auth_out_bch_id " &
                                                    " INTO " &
                                                          " l_pre_auth_out_bch_id; " &
                                                          ":P_PRE_AUTH_OUT_BCH_ID := l_pre_auth_out_bch_id;" &
                                              " /* Update the txn to set the batch id     */ " &
                                              " EXECUTE IMMEDIATE " &
                                                    " 'UPDATE ads_pre_auth_queue_txns SET pre_auth_out_bch_id = ' || l_pre_auth_out_bch_id || ' WHERE ADS_PRE_AUT_QUE_TXN_ID IN ( ' || :P_ADS_PRE_AUT_QUE_TXN_ID || ' ) ' ; " &
                                              " :P_MESSAGE := 'SUCCESS'; " &
                                        " EXCEPTION " &
                                              " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'ERR in creating Pre Auth Outbound batch - ' || SQLERRM ; " &
                                                    " ROLLBACK; " &
                                        " END; "
            cmd = New OracleCommand(inertQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = rdpCreatePreAuthDatepicker.SelectedDate
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 40).Value = rtbCreatePreAuthDesc.Text
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = Session("org_usr_id")
            cmd.Parameters.Add("P_ADS_PRE_AUT_QUE_TXN_ID", OracleType.VarChar, 4000).Value = l_adsPreAuthQueTxnID

            batchID = New OracleParameter("P_PRE_AUTH_OUT_BCH_ID", OracleType.Number)
            batchID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(batchID)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                ramARMailOut.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            Else

                hfBatchID.Value = batchID.Value.ToString
                ramARMailOut.Alert("Batch '" + batchID.Value.ToString + "' created successfully. Press Ok to continue.")
                rtsCreateBatch.SelectedIndex = 3
                rmCreateBatch.SelectedIndex = 3
                hfBatchID.Value = batchID.Value.ToString
                rtbCreatePreAuthDesc.Text = ""
                rdpCreatePreAuthDatepicker.SelectedDate = Date.Today
                rgCreatePreAuthBatch.Rebind()
                GetPreAuthBatchInfo(hfBatchID.Value)
            End If
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rbGetPreAuthTrns_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetPreAuthTrns.Click
        rgCreatePreAuthBatch.Rebind()
    End Sub

    '' Added by Pavithra D
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPreAuthBatches(ByVal sortExpression As String, ByVal filterExpression As String, ByVal preAuthARTxnNum As String) As System.Collections.Generic.IList(Of PreAuthBatch)
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("Username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim daPreAuthBatch As New OracleDataAdapter
        Dim dsPreAuthBatch As New DataSet()
        Dim preauthBatList As New System.Collections.Generic.List(Of PreAuthBatch)
        Dim l_pre_auth_batches As New PreAuthBatch
        Dim whereCond As String = ""

        If sortExpression = "" Then
            sortExpression = "PreAuthBatchDate desc, PreAuthBatchName"
        End If

        If preAuthARTxnNum <> "" Then
            whereCond = " AND EXISTS (SELECT 1 FROM ads_pre_auth_queue_txns adspaqt WHERE adspaqt.pre_auth_out_bch_id = paob.pre_auth_out_bch_id AND adspaqt.ads_pre_aut_que_txn_id LIKE " & preAuthARTxnNum & ")"
        End If

        Try
            con.Open()
            query = "SELECT " &
                            " paob.pre_auth_out_bch_id                   PreAuthBatID" &
                            " , paob.description                         PreAuthBatchName" &
                            " , TO_CHAR(paob.batch_date,'MM-dd-yyyy')    PreAuthBatchDate " &
                            " , paob.status " &
                        " FROM " &
                            " pre_auth_outbound_batches  paob" &
                        " WHERE " &
                            " 1 = 1 " &
                            filterExpression.ToUpper &
                            whereCond &
                        " ORDER BY " & sortExpression

            cmd = New OracleCommand(query, con)
            daPreAuthBatch.SelectCommand = cmd
            daPreAuthBatch.Fill(dsPreAuthBatch)

            For Each drPreAuthBatch As DataRow In dsPreAuthBatch.Tables(0).Rows
                l_pre_auth_batches = New PreAuthBatch
                l_pre_auth_batches.PreAuthBatID = drPreAuthBatch("PreAuthBatID").ToString
                l_pre_auth_batches.PreAuthBatName = drPreAuthBatch("PreAuthBatchName").ToString
                l_pre_auth_batches.PreAuthBatchDate = drPreAuthBatch("PreAuthBatchDate").ToString
                l_pre_auth_batches.PreAuthStatus = drPreAuthBatch("status").ToString
                l_pre_auth_batches.ErrMsg = "SUCCESS"
                preauthBatList.Add(l_pre_auth_batches)
            Next

        Catch ex As Exception
            l_pre_auth_batches = New PreAuthBatch
            l_pre_auth_batches.ErrMsg = ex.Message.ToString.Replace("""", "'")
            preauthBatList.Add(l_pre_auth_batches)
        Finally
            dsPreAuthBatch.Dispose()
            daPreAuthBatch.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return preauthBatList
    End Function

    Public Class PreAuthBatch
        Private _PreAuthBatID As String
        Private _PreAuthBatName As String
        Private _PreAuthStatus As String
        Private _PreAuthBatchDate As String
        Private _ErrMsg As String

        Public Property PreAuthBatID As String
            Get
                Return Me._PreAuthBatID
            End Get
            Set(ByVal value As String)
                If Me._PreAuthBatID <> value Then
                    Me._PreAuthBatID = value
                End If
            End Set
        End Property

        Public Property PreAuthBatName As String
            Get
                Return _PreAuthBatName
            End Get
            Set(ByVal value As String)
                If Me._PreAuthBatName <> value Then
                    Me._PreAuthBatName = value
                End If
            End Set
        End Property

        Public Property PreAuthStatus As String
            Get
                Return Me._PreAuthStatus
            End Get
            Set(ByVal value As String)
                If Me._PreAuthStatus <> value Then
                    Me._PreAuthStatus = value
                End If
            End Set
        End Property

        Public Property PreAuthBatchDate As String
            Get
                Return Me._PreAuthBatchDate
            End Get
            Set(ByVal value As String)
                If Me._PreAuthBatchDate <> value Then
                    Me._PreAuthBatchDate = value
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

    Public Sub GetPreAuthBatchInfo(ByVal l_pre_auth_out_bch_id As Integer)
        Dim drPreAuthBatch As OracleDataReader
        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            Dim query As String = "SELECT " &
                                         "  TO_CHAR(batch_date,'MM-dd-yyyy') PreAuthBatchDate " &
                                         " , description " &
                                         " , status " &
                                         " , pre_auth_out_bch_id  " &
                                  " FROM " &
                                     " pre_auth_outbound_batches " &
                                  " WHERE " &
                                     " pre_auth_out_bch_id = " & l_pre_auth_out_bch_id
            con.Open()
            cmd = New OracleCommand(query, con)
            drPreAuthBatch = cmd.ExecuteReader()

            If drPreAuthBatch.HasRows Then
                drPreAuthBatch.Read()
                rtbPreAuthBatchNum.Text = drPreAuthBatch("pre_auth_out_bch_id").ToString
                rtbPreAuthPrintBatDate.Text = drPreAuthBatch("PreAuthBatchDate").ToString
                rtbPreAuthPrintDesc.Text = drPreAuthBatch("description")
                rtbPreAuthPrintStatus.Text = drPreAuthBatch("status")
                drPreAuthBatch.Close()
            Else
                rtbPreAuthBatchNum.Text = ""
                rtbPreAuthPrintBatDate.Text = ""
                rtbPreAuthPrintDesc.Text = ""
                rtbPreAuthPrintStatus.Text = ""
            End If
            drPreAuthBatch.Dispose()

            rgPrintPreAuthRecord.Rebind()
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Private Sub rgCreatePreAuthBatch_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCreatePreAuthBatch.ItemCommand, rgPrintPreAuthRecord.ItemCommand
        rgPrintPreAuthRecord.Rebind()
    End Sub

    Protected Sub rgCreatePreAuthBatch_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCreatePreAuthBatch.ItemDataBound, rgPrintPreAuthRecord.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            TryCast(e.Item.FindControl("lnkDocumentCount"), LinkButton).OnClientClick = String.Format("javascript: return lnkDocumentCount_OnClientClick('{0}',{1});", TryCast(sender, RadGrid).MasterTableView.DataKeyValues(e.Item.ItemIndex)("ads_pre_auth_call_resp_id"), TryCast(sender, RadGrid).MasterTableView.DataKeyValues(e.Item.ItemIndex)("ads_pre_aut_que_txn_id"))
        End If
    End Sub

    Public Function UpdatePreAuthBatch(ByVal l_pre_auth_out_bch_id As Integer) As String
        Dim retMsg As String = "SUCCESS"
        Dim errMsg As OracleParameter

        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            Dim updateQuery As String = " BEGIN " &
                                        " UPDATE pre_auth_outbound_batches SET status='PRINTED' WHERE  pre_auth_out_bch_id = :P_PRE_AUTH_OUT_BCH_ID; " &
                                        " UPDATE ads_pre_auth_queue_txns SET outbound_status = 'SENT' WHERE pre_auth_out_bch_id = :P_PRE_AUTH_OUT_BCH_ID; " &
                                        " :P_MESSAGE := 'SUCCESS'; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'ERR in updating Pre Auth Outbound batch - ' || SQLERRM ; " &
                                    " END; "
            con.Open()
            cmd = New OracleCommand(updateQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(":P_PRE_AUTH_OUT_BCH_ID", OracleType.Number).Value = l_pre_auth_out_bch_id
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                retMsg = errMsg.Value.ToString.Replace("""", "'")
            Else
                GetPreAuthBatchInfo(l_pre_auth_out_bch_id)
            End If

        Catch ex As Exception
            retMsg = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return retMsg

    End Function

    Protected Sub rbPrintPreAuth_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPrintPreAuthBatch.Click
        Dim IsNeedUpdate As Boolean = (rtbPreAuthPrintStatus.Text = "NEW")
        Dim retMsg As String = "SUCCESS"

        Dim l_fileNames As String = GetPreAuthAttachFileNames("'MED_REC' , 'OB_PREAUTH'")
        dtFiles.Columns.Add(New DataColumn("FileName"))
        dtFiles.Columns.Add(New DataColumn("Ref#"))

        Try
            If l_fileNames <> "" Then

                If (rtbPreAuthPrintStatus.Text = "NEW") Then
                    retMsg = UpdatePreAuthBatch(hfBatchID.Value)
                    rgPrintPreAuthRecord.Rebind()
                    rtbPreAuthPrintStatus.Text = "PRINTED"
                End If

                If retMsg <> "SUCCESS" Then
                    ramARMailOut.Alert(retMsg)
                Else
                    If l_fileNames <> "" Then
                        rgDownloadPreAuthFile.DataSource = GetPrintPreAuthFileList(l_fileNames, "COVERSHEETLETTER")
                        rgDownloadPreAuthFile.Rebind()
                    Else
                        rgDownloadPreAuthFile.DataSource = New ArrayList()
                        rgDownloadPreAuthFile.Rebind()
                    End If

                    dtFiles.Clear()

                    rwDownloadPreAuthFileList.Title = String.Format("Files for Batch - {0}/{1}", rtbPreAuthPrintDesc.Text, rtbPreAuthPrintBatDate.Text)
                    rwDownloadPreAuthFileList.VisibleOnPageLoad = True
                End If
                dtFiles.Dispose()
            End If
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.ToString.Replace("""", "'") & " " & excepFileName & " Position : " & exceptPosition)
        Finally

            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Public Function ConvertPreAuthTxtToPdf(ByVal inputFN As String) As String
        Dim outputFN As String = ""
        Dim pdf As New PdfManager

        Dim txtDoc As IPdfDocument = pdf.CreateDocument
        txtDoc.Title = "Student Txns"
        Dim page As IPdfPage = txtDoc.Pages.Add(612, 792)
        Dim str As String = pdf.LoadTextFromFile(Session("blob_dir") & inputFN)

        Dim pageParam As IPdfParam = pdf.CreateParam("x=10, y=782;")

        Do While Len(str) > 0
            Dim count As Integer = page.Canvas.DrawText(str, pageParam, txtDoc.Fonts("Segoe UI"))
            If count = Len(str) Then Exit Do

            page = page.NextPage
            str = Right(str, Len(str) - count)
        Loop
        Dim concatString1 As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        outputFN = "PreAuthTextFile_" & concatString1 & ".pdf"
        txtDoc.Save(Session("blob_dir") & outputFN, False)
        txtDoc.Close()
        Return outputFN
    End Function

    Private Sub rgDownloadPreAuthFile_ItemCommand(sender As Object, e As GridCommandEventArgs) Handles rgDownloadPreAuthFile.ItemCommand
        If e.CommandName = "PreAuthViewAttach" Then
            DownloadPreAuthFile(TryCast(sender, RadGrid).MasterTableView.Items(e.Item.ItemIndex).GetDataKeyValue("FileName"))
        End If
    End Sub

    Public Sub DownloadPreAuthFile(ByVal PreAuthFileName As String)

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & PreAuthFileName)

        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(PreAuthFileName, 4) = ".PDF") Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & PreAuthFileName) Then
            HttpContext.Current.Response.TransmitFile(Session("blob_dir") & PreAuthFileName)
        End If

        HttpContext.Current.Response.End()

    End Sub

    Public Function GetPreAuthAttachFileNames(ByVal l_attTypes As String) As String
        Dim l_files As String = ""
        Dim l_fileNames As OracleParameter

        Try
            con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                        "  l_file_name               CLOB ; " &
                        "  l_old_ads_pre_auth_resp_id  NUMBER := NULL ; " &
        " BEGIN " &
                        " DBMS_LOB.CREATETEMPORARY(:P_FILE_NAMES, true); " &
                        " FOR att_rec IN ( " &
                                " SELECT " &
                                    " att.att_id " &
                                    " , apaqt.ads_pre_aut_que_txn_id " &
                                    " , apacr.ads_pre_auth_call_resp_id " &
                                " FROM " &
                                    " ads_pre_auth_queue_txns 	apaqt " &
                                    " JOIN ads_pre_auth_call_response   apacr	ON ( apaqt.ads_pre_aut_que_txn_id = apacr.ads_pre_aut_que_txn_id)  " &
                                    " JOIN attachments 	        att 	ON ( apacr.ads_pre_auth_call_resp_id = att.ads_pre_auth_call_resp_id)  " &
                                    " JOIN attachment_types 	att_typ	ON ( att_typ.att_typ_id = att.att_typ_id ) " &
                                " WHERE " &
                                    " apaqt.pre_auth_out_bch_id = :P_PRE_AUTH_OUT_BCH_ID " &
                                    " AND att_typ.att_typ_code IN (" & l_attTypes & ") " &
                                    " AND apacr.ads_pre_auth_call_resp_id = (select max(ads_pre_auth_call_resp_id ) from ads_pre_auth_call_response where ads_pre_aut_que_txn_id = apaqt.ads_pre_aut_que_txn_id ) " &
                                " ORDER BY " &
                                    " att_typ.att_typ_code, apaqt.ads_pre_aut_que_txn_id " &
                         " ) " &
                        " LOOP " &
                                        " /*  Copying file to blob directory */ " &
                                        " att_pkg.export_attachment ( att_rec.att_id, l_file_name ) ; " &
                                        " IF DBMS_LOB.GETLENGTH(:P_FILE_NAMES) > 0 THEN " &
                                            " IF l_old_ads_pre_auth_resp_id = att_rec.ads_pre_auth_call_resp_id  THEN  " &
                                            "   :P_FILE_NAMES := :P_FILE_NAMES || ',' ; " &
                                            " ELSE " &
                                            "   :P_FILE_NAMES := :P_FILE_NAMES || '~' || att_rec.ads_pre_auth_call_resp_id || '|' ; " &
                                            " END IF ; " &
                                        " ELSE " &
                                        "   :P_FILE_NAMES := att_rec.ads_pre_auth_call_resp_id || '|' ; " &
                                        " END IF ; " &
                                        " :P_FILE_NAMES := :P_FILE_NAMES || l_file_name ; " &
                                        " l_old_ads_pre_auth_resp_id := att_rec.ads_pre_auth_call_resp_id ; " &
                        " END LOOP ; " &
                        " EXCEPTION " &
                            " WHEN OTHERS THEN " &
                                " RAISE_APPLICATION_ERROR(-20001, SQLERRM);" &
        " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_PRE_AUTH_OUT_BCH_ID", OracleType.Number, 10).Value = hfBatchID.Value
            l_fileNames = New OracleParameter("P_FILE_NAMES", OracleType.Clob)
            l_fileNames.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_fileNames)
            con.Open()
            cmd.ExecuteNonQuery()
            l_files = TryCast(l_fileNames.Value, OracleLob).Value
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_files
    End Function

    Protected Sub btnViewPreAuthAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAttach.Click
        Dim retMsg As String = "SUCCESS"
        If (rtbPreAuthPrintStatus.Text = "NEW") Then
            retMsg = UpdatePreAuthBatch(hfBatchID.Value)
        End If

        If retMsg <> "SUCCESS" Then
            ramARMailOut.Alert(retMsg)
        Else
            Dim l_singleFile As String() = GetPreAuthAttachFileNames("'COVERSHEET', 'MED_REC', 'OB_PREAUTH'").Split("|")

            Dim l_downFileName As String = ""
            Dim pdf As New PdfManager
            Dim parentDoc As IPdfDocument = pdf.CreateDocument

            If l_singleFile(1).Split(".")(1) = "PDF" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & l_singleFile(1))
            ElseIf l_singleFile(1).Split(".")(1) = "TXT" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & ConvertPreAuthTxtToPdf(l_singleFile(1)))
            ElseIf l_singleFile(1).Split(".")(1) = "DOCX" Then
                l_downFileName = l_singleFile(1)
            ElseIf l_singleFile(1).Split(".")(1) = "DOC" Then
                l_downFileName = l_singleFile(1)
            End If

            For Each Page As IPdfPage In parentDoc.Pages
                Page.Canvas.DrawText(String.Format("Doc Ref # : {0}", l_singleFile(0)), "x=480, y=19; width=612, height=792;", parentDoc.Fonts("Segoe UI"))
            Next
            l_downFileName = "parentDoc_" & DateTime.Now.Millisecond & ".pdf"
            parentDoc.Save(Session("blob_dir") & l_downFileName, True)

            DownloadPreAuthFile(l_downFileName)
        End If
    End Sub

    Public Function GetPrintPreAuthFileList(ByVal l_attachedFileList As String, ByVal fileMode As String) As DataTable
        Dim filePath As String = ""
        Dim fileName As String = ""
        Dim pdf As New PdfManager
        Dim l_currTxnID As String = ""
        Dim parentDoc As IPdfDocument = pdf.CreateDocument
        Dim childDoc As IPdfDocument = pdf.CreateDocument

        Dim l_attachFileNames As String() = l_attachedFileList.Split("~")
        Dim l_collection As New Generic.List(Of IPdfDocument)
        Dim l_files As String()


        Dim drFile As DataRow

        For fileIndex As Integer = 0 To l_attachFileNames.Length - 1
            l_files = l_attachFileNames(fileIndex).Split("|")(1).Split(",")

            If l_files.Length > 0 Then
                If l_files(0).Split(".")(1) = "PDF" Then
                    parentDoc = pdf.OpenDocument(Session("blob_dir") & l_files(0))

                ElseIf l_files(0).Split(".")(1) = "TXT" Then
                    parentDoc = pdf.OpenDocument(Session("blob_dir") & ConvertPreAuthTxtToPdf(l_files(0)))

                ElseIf l_files(0).Split(".")(1) = "DOCX" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files(0)
                    drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                    dtFiles.Rows.Add(drFile)

                ElseIf l_files(0).Split(".")(1) = "DOC" Then
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files(0)
                    drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                    dtFiles.Rows.Add(drFile)

                Else
                    drFile = dtFiles.NewRow()
                    drFile("FileName") = l_files(0)
                    drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                    dtFiles.Rows.Add(drFile)
                End If

                For fileItem As Integer = 1 To l_files.Length - 1        '           
                    Dim randomNumber As New Random()
                    Dim concatString As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString + Convert.ToInt32(randomNumber.Next(1, 99)).ToString
                    concatString = concatString & "_" & l_files(fileItem).Split("_")(0) & "_" & fileItem
                    excepFileName = "Ref# " + l_attachFileNames(fileIndex).Split("|")(0) + " FileName - " + l_files(fileItem)

                    If l_files(fileItem).Split(".")(1) = "PDF" Then
                        exceptPosition = "Before Opendocument "
                        childDoc = pdf.OpenDocument(Session("blob_dir") & l_files(fileItem))
                        exceptPosition = "Before Append document "
                        parentDoc.AppendDocument(childDoc)
                        fileName = "ChildDocTemp_" & concatString & ".pdf"
                        filePath = Session("blob_dir") & fileName
                        exceptPosition = "Before Saving " + filePath
                        parentDoc.Save(filePath, True)
                        exceptPosition = "Before Opendocument with the saved "
                        parentDoc = pdf.OpenDocument(filePath)

                    ElseIf l_files(fileItem).Split(".")(1) = "TXT" Then
                        childDoc = pdf.OpenDocument(Session("blob_dir") & ConvertPreAuthTxtToPdf(l_files(fileItem)))
                        parentDoc.AppendDocument(childDoc)
                        fileName = "ChildDocTemp_" & concatString & ".pdf"
                        filePath = Session("blob_dir") & fileName
                        parentDoc.Save(filePath, True)
                        parentDoc = pdf.OpenDocument(filePath)

                    ElseIf l_files(fileItem).Split(".")(1) = "DOCX" Then
                        drFile = dtFiles.NewRow()
                        drFile("FileName") = l_files(fileItem)
                        drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                        dtFiles.Rows.Add(drFile)

                    ElseIf l_files(fileItem).Split(".")(1) = "DOC" Then
                        drFile = dtFiles.NewRow()
                        drFile("FileName") = l_files(fileItem)
                        drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                        dtFiles.Rows.Add(drFile)

                    Else
                        drFile = dtFiles.NewRow()
                        drFile("FileName") = l_files(fileItem)
                        drFile("Ref#") = l_attachFileNames(fileIndex).Split("|")(0)
                        dtFiles.Rows.Add(drFile)
                    End If

                Next
            End If

            If l_attachFileNames(fileIndex).Contains(".PDF") Then
                parentDoc.Title = l_attachFileNames(fileIndex).Split("|")(0)
                l_collection.Add(parentDoc)
            End If
            l_findError = "Total Pages Read " + fileIndex.ToString
        Next
        Dim l_pagePosition As String = ""

        Dim masterPdf As IPdfDocument = pdf.CreateDocument
        Dim i As Integer = 0
        For Each pdfItem As IPdfDocument In l_collection
            For Each Page As IPdfPage In pdfItem.Pages        '        
                Dim Table1 As IPdfTable = masterPdf.CreateTable("rows=1; cols=1; width=180; height=25; border=0; cellborder=0; cellspacing=0; bgcolor=White")
                Table1.At(1, 1).AddText(String.Format("Doc Ref # : {0} - Page {1} of {2}", pdfItem.Title, Page.Index, pdfItem.Pages.Count), "", pdfItem.Fonts("Segoe UI"))
                Page.Canvas.DrawTable(Table1, "x=385; y=28;")
            Next

            Dim concatString As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
            fileName = "parentDoc_" & concatString.ToString & ".pdf"
            filePath = Session("blob_dir") & fileName
            pdfItem.Save(filePath, True)
            pdfItem = pdf.OpenDocument(filePath)
            masterPdf.AppendDocument(pdfItem)
            i = i + 1
            l_findError = l_findError + " - Total Page Merged " + i.ToString
        Next
        Dim concatString1 As String = DateTime.Now.Year.ToString + DateTime.Now.Month.ToString + DateTime.Now.Day.ToString + DateTime.Now.Hour.ToString + DateTime.Now.Minute.ToString + DateTime.Now.Second.ToString + DateTime.Now.Millisecond.ToString
        fileName = fileMode & concatString1.ToString & ".PDF"
        filePath = Session("blob_dir") & fileName
        Dim strtFile As String = masterPdf.Save(filePath, False)

        drFile = dtFiles.NewRow()
        drFile("FileName") = fileName
        drFile("Ref#") = ""
        dtFiles.Rows.InsertAt(drFile, 0)

        Return dtFiles
    End Function

    Private Sub rbSeparatebatch_Click(sender As Object, e As EventArgs) Handles rbSeparatebatch.Click
        rbPrintBatch.Visible = False
        rbPrintBatchLabel.Visible = False
        lblAddressEmptyCount.Visible = False
        rntbEmptyLabelCount.Visible = False
        rgPrintARRecord.Rebind()
        rgPrintARRecord.MasterTableView.GetColumn("ChkSelectColumn").Visible = True
        rbCreateSeparateBatch.Visible = True
        rbSeparatebatchCancel.Visible = True
    End Sub

    Private Sub rbSeparatebatchCancel_Click(sender As Object, e As EventArgs) Handles rbSeparatebatchCancel.Click
        rbPrintBatch.Visible = True
        rbPrintBatchLabel.Visible = True
        lblAddressEmptyCount.Visible = True
        rntbEmptyLabelCount.Visible = True
        rgPrintARRecord.MasterTableView.ClearSelectedItems()
        rgPrintARRecord.MasterTableView.GetColumn("ChkSelectColumn").Visible = False
        rbCreateSeparateBatch.Visible = False
        rbSeparatebatchCancel.Visible = False
    End Sub

    Private Sub rbCreateSeparateBatch_Click(sender As Object, e As EventArgs) Handles rbCreateSeparateBatch.Click
        Dim errMsg, batID As OracleParameter
        Dim l_pmARQTxnID As String = ""

        Try
            For Each selItem As GridDataItem In rgPrintARRecord.SelectedItems
                If l_pmARQTxnID = "" Then
                    l_pmARQTxnID = selItem.GetDataKeyValue("pm_ar_queue_txn_id")
                Else
                    l_pmARQTxnID = l_pmARQTxnID & "," & selItem.GetDataKeyValue("pm_ar_queue_txn_id")
                End If
            Next

            con = New OracleConnection(l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            Dim inertQuery As String = " DECLARE " &
                                         " l_ar_out_bat_id  NUMBER ; " &
                                        " BEGIN " &
                                              " /* creating batch for AR Records */ " &
                                              " INSERT INTO " &
                                                    " ar_outbound_batches " &
                                                          " ( " &
                                                                " batch_date " &
                                                                " , description " &
                                                                " , status " &
                                                                " , org_usr_id " &
                                                          " ) " &
                                                    " VALUES " &
                                                          " ( " &
                                                                " :P_BATCH_DATE " &
                                                                " , :P_DESCRIPTION " &
                                                                " , 'NEW' " &
                                                                " , :P_ORG_USR_ID " &
                                                          " ) " &
                                                    " RETURNING " &
                                                          " ar_outbound_batch_id " &
                                                    " INTO " &
                                                          " l_ar_out_bat_id ; " &
                                                          ":P_AR_OUTBOUND_BATCH_ID := l_ar_out_bat_id ;" &
                                              " /* Update the txn to set the batch id     */ " &
                                              " EXECUTE IMMEDIATE " &
                                                    " 'UPDATE pm_ar_queue_txns SET ar_outbound_batch_id = ' || l_ar_out_bat_id || ' WHERE pm_ar_queue_txn_id IN ( ' || :P_PM_AR_Q_TXN_ID || ' ) ' ; " &
                                              " :P_MESSAGE := 'SUCCESS'; " &
                                        " EXCEPTION " &
                                              " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'ERR in creating Ar Outbound batch - ' || SQLERRM ; " &
                                                    " ROLLBACK; " &
                                        " END; "
            cmd = New OracleCommand(inertQuery, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_BATCH_DATE", OracleType.DateTime).Value = rdpBatchDate.SelectedDate
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 40).Value = rtbPrintDesc.Text
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = Session("org_usr_id")
            cmd.Parameters.Add("P_PM_AR_Q_TXN_ID", OracleType.VarChar, 4000).Value = l_pmARQTxnID
            batID = New OracleParameter("P_AR_OUTBOUND_BATCH_ID", OracleType.Number)
            batID.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(batID)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "SUCCESS" Then
                ramARMailOut.Alert(errMsg.Value.ToString.Replace("""", "'"))
            Else
                hfBatchID.Value = batID.Value.ToString
                ramARMailOut.Alert("Separate Batch '" + batID.Value.ToString + "' created successfully. Press Ok to continue.")
                rtsCreateBatch.SelectedIndex = 1
                rmCreateBatch.SelectedIndex = 1
                hfBatchID.Value = batID.Value.ToString
                rtbDescription.Text = ""
                rdpBatchDate.SelectedDate = Date.Today
                rgARQueueTxns.Rebind()
                GetARBatchInfo(hfBatchID.Value)
            End If
        Catch ex As Exception
            ramARMailOut.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rbPrintBatch.Visible = True
        rbPrintBatchLabel.Visible = True
        lblAddressEmptyCount.Visible = True
        rntbEmptyLabelCount.Visible = True
        rgPrintARRecord.MasterTableView.GetColumn("ChkSelectColumn").Visible = False
        rbCreateSeparateBatch.Visible = False
        rbSeparatebatchCancel.Visible = False
    End Sub

End Class
