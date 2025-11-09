
''   Who                                When            What  
'' -----------------------          -----------         -------
''  Uma Maheswari K         05-Jul-2019      To Add the Common StyleSheet.
'=============================================================
Imports Datalys
Imports System.IO
Imports Telerik.Web.UI
'Imports System.Xml.Linq

Partial Class DatalysExport
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString

    Protected Sub DatalysImport_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsDatalysGroups.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
    End Sub

  Protected Sub rbSubmit_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSubmit.Click
        Try
            Dim userName As String = rtbUserName.Text
            Dim password As String = rtbPassword.Text
            'Dim userName As String = "DatalysEE3786"
            'Dim password As String = "ta4gAcMs"
            Dim fName As String = ruAttachFiles.UploadedFiles.Item(0).FileName
            Dim filname() As String = fName.Split("\")
            Dim file_name As String = filname(filname.Length - 1)
            Dim extFilename() As String = file_name.Split(".")
            Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
            file_name = "Datalys_" + nRandom.Next.ToString + "." + extFilename(extFilename.Length - 1).ToString
            Dim uploadAttachFile As UploadedFile = ruAttachFiles.UploadedFiles.Item(0)
            Dim XmlFileName As String = Session("blob_dir") & file_name
            uploadAttachFile.SaveAs(XmlFileName)
            lblConfirmation.Text = XmlFileName
            'Dim XmlFileName As String = "C:\Users\jambu\Desktop\datalys\dat30494_2015090120150930.xml"
            Dim xmldata As String = ""
            If (File.Exists(XmlFileName)) Then
                Dim sr As StreamReader
                sr = New StreamReader(XmlFileName)
                xmldata = sr.ReadToEnd
            End If

            Dim client As New DatalysXmlWebServices
            Dim result As System.Xml.XmlNode
            result = client.SubmitXml(userName, password, xmldata)

            If (result.Name = "Confirmation") Then
                lblConfirmation.Text = result.OuterXml

            ElseIf (result.Name = "Error") Then
                Dim res As String = result.OuterXml
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.ToString)
        End Try

    End Sub

    Protected Sub rbVerify_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbVerify.Click
        Dim userName As String = rtbUserName.Text
        Dim password As String = rtbPassword.Text
        'Dim userName As String = "DatalysEE3786"
        'Dim password As String = "ta4gAcMs"
        Dim client As New DatalysXmlWebServices
        'Dim ConfirmationCode As String = "f096e9651adc4853a52bad72669f2804"
        'Dim ConfirmationCode As String = "b6355f9c2f4440dc8d5027f512e9ea89"
        'Dim ConfirmationCode As String = "49febee34290450a8077d57211ea0073"
        Dim ConfirmationCode As String = rtbVerify.Text
        Dim XmlOutput As Boolean = False
        Dim confResult As System.Xml.XmlNode
        confResult = client.CheckSubmissionXml(userName, password, ConfirmationCode)
        lblConfirmation.Text = confResult.OuterXml
    End Sub
End Class
