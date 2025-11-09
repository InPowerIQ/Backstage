Imports ASPPDFLib
Imports System.Reflection
Imports Telerik.Web.UI
'Imports Microsoft.Office.Interop.Word
'Imports docConverter
Imports System.IO
Imports System.Data.OracleClient

Partial Class Merge2Files
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim dr As OracleDataReader
    Dim l_ConnStr As New ConnString

    Protected Sub Merge2Files_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Page.IsPostBack = False Then
            Try
                con.Open()
                Dim query As String = "SELECT ECS_PKG.GET_BLOB_DIR('DB') from dual"
                cmd = New OracleCommand(query, con)
                dr = cmd.ExecuteReader
                While dr.Read
                    lblMsg.Text = dr(0)
                End While
                dr.Close()
                cmd.Dispose()
                con.Close()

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
        End If
        lnkBlodir.Text = "Manifest_1094B_Request_BB0RN20160425T150954552Z.xml"
    End Sub


    Protected Sub rbMerge_Click(sender As Object, e As System.EventArgs)
        'Try
        '    Dim Pdf As New PdfManager
        '    Dim firstFileName As String = "TESTPDF1STFILE" & DateTime.Now.Millisecond & ".pdf"
        '    Dim secondFileName As String = "TESTPDF2NDFILE" & DateTime.Now.Millisecond & ".pdf"
        '    ' Open Document 1
        '    lblError.Text = "Bef Copy"
        '    myFile1.PostedFile.SaveAs(Session("blob_dir") & firstFileName)
        '    myFile2.PostedFile.SaveAs(Session("blob_dir") & secondFileName)
        '    lblError.Text = "Aft Copy"
        '    Dim objDoc1 As IPdfDocument = Pdf.OpenDocument(Session("blob_dir") & firstFileName)
        '    lblError.Text = "First File"
        '    ' Open Document 2
        '    Dim objDoc2 As IPdfDocument = Pdf.OpenDocument(Session("blob_dir") & secondFileName)
        '    lblError.Text = "Second File"
        '    '' Append doc2 to doc1
        '    objDoc1.AppendDocument(objDoc2)
        '    lblError.Text = "Merged File"
        '    Dim outFileName As String = "MERGEPDFFILEOUT" & DateTime.Now.Millisecond & ".PDF"
        '    '' Save document, the Save method returns generated file name
        '    Dim strFilename As [String] = objDoc1.Save(Session("blob_dir") & outFileName, False)
        '    lblError.Text = "File Out"
        '    Response.Clear()
        '    Response.AddHeader("Content-disposition", "attachment; filename=" & outFileName)

        '    If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(outFileName, 4) = ".PDF") Then
        '        Response.ContentType = "application/pdf"
        '    Else
        '        Response.ContentType = "application/octet-stream"
        '    End If

        '    If File.Exists(Session("blob_dir") & outFileName) Then
        '        HttpContext.Current.Response.TransmitFile(Session("blob_dir") & outFileName)
        '    Else
        '        lblError.Text = "File Not Found" & outFileName
        '    End If

        '    HttpContext.Current.Response.End()
        'Catch ex As Exception
        '    lblError.Text = lblError.Text & " - " & ex.Message
        'End Try

    End Sub

    'Protected Sub RadButton1_Click(sender As Object, e As System.EventArgs) Handles RadButton1.Click
    '    Dim fileToConvert As String = "C:\Test.docx"
    '    fileToConvert = Session("blob_dir") & "22654714AR_1443737461.DOC"
    '    '' fileToConvert = myFile.PostedFile.FileName
    '    'Dim doc = New Neevia.docConverter
    '    'Dim dcID = doc.GUID
    '    Dim outputFN As String = "ARDocxFile_" & DateTime.Now.Millisecond & ".pdf"
    '   Dim DC = New Neevia.docConverter
    '    Dim docID = DC.GUID
    '    'Dim tempFile = docID & System.IO.Path.GetExtension(fileToConvert)
    '    'myFile.PostedFile.SaveAs(Server.MapPath(".") & "\" & tempFile)

    '    DC.setParameter("DocumentOutputFolder", Session("blob_dir"))
    '    ''    DC.setParameter("DocumentOutputName", outputFN)

    '    ''DC.fileCopy(fileToConvert, Server.MapPath(".") & "\22644856AR_1443737461.DOC")

    '    Dim rVal = DC.submitFile(fileToConvert.Replace("\\", "\"), "")
    '    'rVal = DC.convertFile(fileToConvert, Session("blob_dir"), 360)
    '    ''  System.IO.File.Delete(Server.MapPath(".") & "\" & tempFile)
    '    If rVal <> 0 Then
    '        MsgBox("Error")
    '    Else
    '        'Dim newFile As String = System.IO.Path.ChangeExtension(tempFile, ".pdf")
    '        'myFile.PostedFile.SaveAs(Server.MapPath(".") & "\" & newFile)
    '        '' CheckStatus(fileToConvert)
    '    End If

    '    'Response.Redirect("checkStatus.aspx?docID=" & tempFile)
    '    'Dim appWord As New Microsoft.Office.Interop.Word.Application()

    '    'Dim m_wordDocument As New Microsoft.Office.Interop.Word.Document
    '    'wordDocument = appWord.Documents.Open("C:\TRUMAN.doc")

    '    'wordDocument.ExportAsFixedFormat("C:\Truman_2.pdf", WdExportFormat.wdExportFormatPDF)
    '    'wordDocument.Close()

    'End Sub

    'Public Sub CheckStatus(inputStr As String)
    '    Dim DC = New Neevia.docConverter
    '    DC.setParameter("DocumentOutputFormat", "PDF")
    '    DC.setParameter("DocumentOutputFolder", Server.MapPath("."))
    '    Dim docID = inputStr
    '    Dim rVal = DC.checkStatus(docID, "")

    '    If rVal = 0 Then
    '        '' Dim newFile As String = System.IO.Path.ChangeExtension(docID, ".pdf")
    '        ''myFile.PostedFile.SaveAs(Server.MapPath(".") & "\" & newFile)
    '        '' MsgBox(System.IO.Path.ChangeExtension(docID, ".pdf"))
    '        ' Response.Redirect("done.aspx?docID=" & System.IO.Path.ChangeExtension(docID, ".pdf"))
    '    End If
    '    If rVal <> 2 Then
    '        MsgBox("Error")
    '    End If
    '    ' Response.Redirect("error.aspx")
    'End Sub

    'Public Property wordDocument() As Microsoft.Office.Interop.Word.Document
    '    Get
    '        Return m_wordDocument
    '    End Get
    '    Set(ByVal value As Microsoft.Office.Interop.Word.Document)
    '        m_wordDocument = Value
    '    End Set
    'End Property

    'Private m_wordDocument As Microsoft.Office.Interop.Word.Document

    Protected Sub lnkBlodir_Click(sender As Object, e As System.EventArgs) Handles lnkBlodir.Click
        Try
            DownloadFile(lnkBlodir.Text)
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        End Try
    End Sub

    Public Sub DownloadFile(ByVal fileName As String)

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & fileName)

        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(fileName, 4) = ".PDF") Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(lblMsg.Text & fileName) Then
            HttpContext.Current.Response.TransmitFile(lblMsg.Text & fileName)
        End If

        ' HttpContext.Current.Response.End()


    End Sub
End Class
