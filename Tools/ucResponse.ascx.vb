'=====================================================================================
'' Purpose : injury Pre Auth Queue Response

''   Who                    When                    What  
'' ----------              -----------             -------
'' Jeyashree               17-Sep-2015             Initial
'' 
'' Jeyashree               24-Sep-2015             Adjusted Repsonse Type drop down width,
''                                                 filter and tab key press event resolved
''
'' Jeyashree               25-Sep-2015             set padding top and bottom for fieldset
''
'' Jeyashree               13-Oct-2015             Restricted showing reminder Response type and added order by
''
'' Jeyashree               15-Oct-2015             Added user name for response history
''
'' Poorna K                28-May-2018             Added rgCallResponse_OnCommand for sorting
''
'' P.Rajaganapathy         10-Jan-2019             Added Reference Number in ResponseInfo.
''
'' P.Rajaganapathy         18-Feb-2019             Added Fax, Mail and Attachment option in ResponseInfo.
''
'' P.RajaGanapathy          09-Apr-2019           Made changes For Attestation Providers.
''
'' Pavithra D               18-Jun-2019           Changed OracleConnection in GetAttachFileNames.

'' Madhumitha M             17-Jul-2019           Added 4 fields(ContactName,StartDateofAuth,ReqVisitCount,PendAuthNumber) for PreAuth Coversheet.
''
'' Madhumitha M             12-Sep-2019           Changes Made For Group Logo and Group Name in Preauth Coversheet. 
''
'' Madhumitha M             21-Nov-2019           Made Pending Authorization Number Column as Optional.
''
'' Poorna K                 06-Dec-2019           Save attachments for each response.
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports ASPPDFLib
Partial Class Tools_ucResponse
    Inherits System.Web.UI.UserControl
    Dim l_sqlConnStr As New ConnString
    Dim wsBackStage As New wsBackStage
    Dim cmd As New OracleCommand
    Dim con As New OracleConnection
    Dim dtFiles As New DataTable("Files")
    Dim strFilePath As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        strFilePath = Session("blob_dir")
        sdsRespStatus.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
    End Sub

    Protected Sub rbAddAttach_Click(sender As Object, e As System.EventArgs) Handles rbAddAttach.Click
        Dim fName As String = ""
        Dim l_FileName As String = ""
        Try
            If ruAttachment.UploadedFiles.Count > 0 Then
                fName = ruAttachment.UploadedFiles.Item(0).FileName
                fName = fName.Split(".")(0) & "_" & New Random(DateTime.Now.Millisecond).Next & "." & fName.Split(".")(1)
                Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
                For splchrindex = 0 To SplChr.Length - 1
                    fName = fName.Replace(SplChr(splchrindex), "_")
                Next
                Dim uploadAttachFile As UploadedFile = ruAttachment.UploadedFiles.Item(0)
                l_FileName = strFilePath & fName
                uploadAttachFile.SaveAs(l_FileName, True)
                hfFilename.Value = rtbDesc.Text & "|" & fName
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        End Try
    End Sub

    Protected Sub rbRespFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRespFile.Click
        CallReport()
    End Sub

    Public Sub CallReport()

        Dim l_fileNames As String = GetAttachFileNames(hfStuId.Value)
        dtFiles.Columns.Add(New DataColumn("FileName"))

        If l_fileNames <> "" Then
            GetPrintFileList(l_fileNames)
        End If

    End Sub

    Public Function GetAttachFileNames(ByVal stu_id As String) As String
        Dim l_files As String = ""
        Dim l_fileNames As New OracleParameter
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim query As String = " DECLARE " &
                                            " l_file_name       CLOB ; " &
                                  " BEGIN " &
                                            " DBMS_LOB.CREATETEMPORARY(:P_FILE_NAMES, true); " &
                                            " FOR att_rec IN ( " &
                                                    " SELECT " &
                                                            " att_id " &
                                                     " FROM " &
                                                             " attachments           att " &
                                                             " JOIN attachment_types at  ON ( at.att_typ_id = att.att_typ_id AND at.att_typ_code = 'ADS_AOB' ) " &
                                                             " JOIN students         s   ON  ( s.pty_id = att.pty_id )  " &
                                                     " WHERE " &
                                                             " s.stu_id = " & stu_id & " " &
                                                    " ORDER BY " &
                                                            " s.stu_id , att.att_typ_id, att_id " &
                                                    " ) " &
                                 " LOOP " &
                                            " /* Copying file to blob directory */ " &
                                            " att_pkg.export_attachment ( att_rec.att_id, l_file_name ) ; " &
                                            " IF DBMS_LOB.GETLENGTH(:P_FILE_NAMES) = 0 THEN " &
                                                " :P_FILE_NAMES := l_file_name ; " &
                                            " ELSE " &
                                                " :P_FILE_NAMES := :P_FILE_NAMES || '|' || l_file_name ; " &
                                            " END IF ;" &
                                 " END LOOP; " &
                                 " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " RAISE_APPLICATION_ERROR(-20001, SQLERRM); " &
                                 " END; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            l_fileNames = New OracleParameter("P_FILE_NAMES", OracleType.Clob)
            l_fileNames.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_fileNames)
            con.Open()
            cmd.ExecuteNonQuery()
            l_files = TryCast(l_fileNames.Value, OracleLob).Value
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me.Page, GetType(Page), Guid.NewGuid().ToString(), "AlertErrMessage('" & l_files & "');", True)
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If l_files <> "" Then
            Return hfRespParam.Value + "|" + l_files
        Else
            Return hfRespParam.Value
        End If

    End Function

    Public Function GetPrintFileList(ByVal l_attfiles As String) As DataTable
        Dim l_files As String
        Dim fileName As String = ""
        Dim pdf As New PdfManager
        Dim parentDoc As IPdfDocument = pdf.CreateDocument
        Dim childDoc As IPdfDocument = pdf.CreateDocument
        Dim drFile As DataRow
        Dim randomNumber As New Random()

        If l_attfiles.Split("|").Length = 1 Then
            If l_attfiles.Split(".")(1) = "PDF" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & l_attfiles)
                fileName = "PreAuthCoverSheet_BS" + Convert.ToInt32(randomNumber.Next(1, 99)).ToString + ".PDF"
                parentDoc.Save(Session("blob_dir") & fileName)
                parentDoc = pdf.OpenDocument(Session("blob_dir") & fileName)
            End If
            drFile = dtFiles.NewRow()
            drFile("FileName") = fileName
            dtFiles.Rows.InsertAt(drFile, 0)
        Else
            l_files = l_attfiles.Split("|")(0)

            If l_files.Split(".")(1) = "PDF" Then
                parentDoc = pdf.OpenDocument(Session("blob_dir") & l_files)
            End If

            For fileIndex As Integer = 1 To l_attfiles.Split("|").Length - 1
                l_files = l_attfiles.Split("|")(fileIndex)
                If l_files.Split(".")(1) = "PDF" Then
                    childDoc = pdf.OpenDocument(Session("blob_dir") & l_files)
                    parentDoc.AppendDocument(childDoc)
                    fileName = "PreAuthCoverSheet_BS" + Convert.ToInt32(randomNumber.Next(1, 99)).ToString + ".PDF"
                    parentDoc.Save(Session("blob_dir") & fileName)
                    parentDoc = pdf.OpenDocument(Session("blob_dir") & fileName)
                End If
            Next

            drFile = dtFiles.NewRow()
            drFile("FileName") = fileName
            dtFiles.Rows.InsertAt(drFile, 0)
        End If
        DownloadFile(fileName)
        Return dtFiles

    End Function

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
