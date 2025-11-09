'=====================================================================================
'' Purpose : Search EDI Acknowledgement

''   Who                           When                What  
'' ----------                   -----------           -------
''  Dhamu                   10-Feb-2016           Initial
''
''  Vijaya Vaishnavi.J.M    13-Sep-2016           Add StyleSheet
''
'' Dhamu                    31-Oct-2017         Implement Search option for Group
'=====================================================================================

Imports System.Diagnostics
Imports System.IO
Imports System.Collections.Generic
Imports System.IO.DirectoryInfo
Imports System.Linq
Imports System.Data
Imports ASPPDFLib

Partial Class PM_SearchEDIAcknowledgement
    Inherits System.Web.UI.Page
    Dim dtGrid As New DataTable()
    Dim l_connstr As New ConnString
    Dim strFilePath As String = "\\10.0.9.5\ediack\"


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsEDIgrid.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        dtGrid.Columns.Add("FileName", GetType(System.String))
        dtGrid.Columns.Add("fileNameFolder", GetType(System.String))
        dtGrid.Columns.Add("creationTime", GetType(System.String))
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Page.IsPostBack = False Then
            rgEDIgrid.DataSource = dtGrid
            rgEDIgrid.DataBind()
        End If
        rwSearchSchool.VisibleOnPageLoad = False
    End Sub

    Protected Sub rbSearch_Click(sender As Object, e As System.EventArgs) Handles rbSearch.Click

        Dim FromDate As DateTime = rdpFromDate.SelectedDate
        Dim toDate As DateTime = rdpToDate.SelectedDate
        Dim Pdf As New PdfManager
        If FromDate.AddMonths(3) > toDate Then
            Dim cntMonth As Integer = (toDate.Year - FromDate.Year) * 12 + toDate.Month - FromDate.Month
            For i = 0 To cntMonth
                Dim folderName As String = FromDate.AddMonths(i).Year & FromDate.AddMonths(i).Month.ToString("d2")
                Dim filePaths As Linq.IOrderedEnumerable(Of IO.FileInfo) = New DirectoryInfo(strFilePath & folderName).GetFiles("*" & rtbSchoolName.Text & "*", System.IO.SearchOption.AllDirectories) _
                                                                                                                            .Where(Function(f As FileInfo) f.CreationTime >= FromDate AndAlso f.CreationTime <= toDate) _
                                                                                                                            .OrderBy(Function(f As FileInfo) f.CreationTime)


                For Each fi As IO.FileInfo In filePaths
                    Dim extensionFile As String = System.IO.Path.GetExtension(fi.ToString)
                    If extensionFile.ToLower = ".pdf" Then
                        If fi.ToString.ToLower.Contains(rtbSchoolName.Text.ToString.ToLower) Then

                            Dim objDoc As IPdfDocument = Pdf.OpenDocument(strFilePath & folderName & "\" & fi.ToString)
                            For Each page As IPdfPage In objDoc.Pages

                                If (page.ExtractText.ToUpper.Contains(rtbSearchText.Text.ToUpper)) Then
                                    Dim drGrid As DataRow = dtGrid.NewRow()
                                    drGrid("fileName") = fi.ToString
                                    drGrid("fileNameFolder") = folderName
                                    drGrid("creationTime") = fi.CreationTime.ToString("MM-dd-yyyy hh:mm:ss tt")
                                    dtGrid.Rows.Add(drGrid)
                                    Exit For
                                End If
                            Next
                        End If
                    End If
                Next
            Next

            rgEDIgrid.DataSource = dtGrid
            rgEDIgrid.DataBind()
            Session("dtEDIGrid") = dtGrid
        End If
    End Sub

    Protected Sub lnkFileName_OnClick(sender As Object, e As System.EventArgs)
        Dim lnkFile As LinkButton = DirectCast(sender, LinkButton)
        Dim hfFileNameFolder As HiddenField = TryCast(lnkFile.NamingContainer.FindControl("hfFileNameFolder"), HiddenField)
        Dim fileName As String = lnkFile.Text
        Dim _FileName As String
        Dim ACKdownloadFileName As String = strFilePath & hfFileNameFolder.Value & "\" & fileName
        Dim fileExist As Boolean = False
        If File.Exists(ACKdownloadFileName) Then
            _FileName = fileName
            fileExist = True
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If fileExist = True Then
            Response.TransmitFile(ACKdownloadFileName)
        End If
        Response.End()


        dtGrid = Session("dtEDIGrid")
        rgEDIgrid.DataSource = dtGrid
        rgEDIgrid.DataBind()
    End Sub

    Protected Sub ibSearchSchool_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles ibSearchSchool.Click

        Dim FromDate As DateTime = rdpFromDate.SelectedDate
        Dim toDate As DateTime = rdpToDate.SelectedDate
        Dim Pdf As New PdfManager
        Dim SchoolNames As New List(Of ListItem)

        If FromDate.AddMonths(3) > toDate Then
            Dim cntMonth As Integer = (toDate.Year - FromDate.Year) * 12 + toDate.Month - FromDate.Month
            For i = 0 To cntMonth
                Dim folderName As String = FromDate.AddMonths(i).Year & FromDate.AddMonths(i).Month.ToString("d2")
                Dim filePaths As Linq.IOrderedEnumerable(Of IO.FileInfo) = New DirectoryInfo(strFilePath & folderName).GetFiles() _
                                                                                                                            .Where(Function(f As FileInfo) f.CreationTime >= FromDate AndAlso f.CreationTime <= toDate) _
                                                                                                                            .OrderBy(Function(f As FileInfo) f.CreationTime)

                For Each fi As IO.FileInfo In filePaths
                    Dim extensionFile As String = System.IO.Path.GetExtension(fi.ToString)
                    If extensionFile.ToLower = ".pdf" Then
                        SchoolNames.Add(New ListItem(fi.ToString.Split("~")(1).ToUpper))
                    End If
                Next
            Next
            rgSerachSchool.DataSource = SchoolNames.Distinct.OrderBy(Function(f As ListItem) f.Text)
            rgSerachSchool.DataBind()
            rwSearchSchool.VisibleOnPageLoad = True

        End If
    End Sub
End Class
