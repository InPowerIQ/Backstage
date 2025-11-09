'========================================================================
''  Who              When                                 What
'' ---------         -------           ---------------------------------------------
''
'' Dhamu            08-Jun-2016          Initial Page from EDI Realtime Request
''
'' Madhumitha M     05-Jul-2019          To Add the Common Stylesheet.  
''
'' Poorna K         10-Apr-2020          Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                       To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''====================================================================================================================
Imports System
Imports System.Collections.Generic
Imports System.Linq
Imports System.Text
Imports System.Threading.Tasks
Imports System.Web
Imports System.Xml
Imports System.ServiceModel.Security
Imports System.Data.OracleClient
Imports System.IO
Imports System.Data
Imports System.Web.Services
Imports System.Web.UI
Imports Telerik.Web.UI

Partial Class EDIRealtimeSendRequest
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

    End Sub

    Protected Sub rbSendRealTime_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSendRealTime.Click
        Dim myService As New EligXmlRTProd.ServiceClient
        Dim myResponse As EligXmlRTProd.COREEnvelopeRealTimeResponse
        Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
        Dim fName As String = ruSendRequest.UploadedFiles.Item(0).FileName
        Dim fileName() As String = fName.Split("\")
        Dim file_name As String = fileName(fileName.Length - 1)
        Dim extFileName() As String = file_name.Split(".")
        Dim nRandomNext As String = nRandom.Next

        file_name = nRandomNext & fName
        Dim uploadAttachFile As UploadedFile = ruSendRequest.UploadedFiles.Item(0)
        Dim strFilePath As String = Session("blob_dir") & file_name
        uploadAttachFile.SaveAs(strFilePath, True)
        Dim doc As New XmlDocument
        doc.Load(strFilePath)
        Dim prePayload As String = doc.InnerXml.ToString
        Dim sRequest As String = prePayload
        sRequest = "<![CDATA[" + sRequest + "]]>"
        myService.ClientCredentials.ServiceCertificate.Authentication.CertificateValidationMode = X509CertificateValidationMode.None
        myService.ClientCredentials.UserName.UserName = "orchestrate"
        myService.ClientCredentials.UserName.Password = "blue!Pot25"

        Dim senderID As String = "15G015G00"  ' l_sender_id --Assigned by Softcare   (used in real-time wrapper request)
        Dim ReceiverID As String = "SOFTCARE" ' Hardcode
        Dim payloadType As String = "XML_270" ' Hardcode
        Dim processingMode As String = "RealTimeMode" ' HardCode
        Dim payloadID As String = rtbSendBatchId.Text ' P_EDI_270_OUT_BAT_ID
        Dim timeStamp As String = DateTime.Now.Year & "-" & DateTime.Now.Month & "-" & DateTime.Now.Day & "T" & DateTime.Now.Hour & ":" & DateTime.Now.Minute & ":" & DateTime.Now.Second & "Z" ' "2016-06-07T05:20:34Z" ' TimeStamp
        Dim coreRuleVersion As String = "2.2.0" ' HardCode
        Dim payload As String = sRequest

        myResponse = myService.COREEnvelopeRealTimeRequest(payloadType, processingMode, payloadID, timeStamp, senderID, ReceiverID, coreRuleVersion, payload)
        Dim timeFormat As String = DateTime.Now.Month & DateTime.Now.Day & DateTime.Now.Year & DateTime.Now.Hour & DateTime.Now.Minute & DateTime.Now.Second
        Dim fp As StreamWriter
        Dim respFileName As String = "271_RESPONSE_" & rtbSendBatchId.Text & "_" & timeFormat & ".xml"
        fp = File.CreateText(Session("blob_dir") & respFileName)
        fp.WriteLine(myResponse.Payload.ToString)
        lblStatus.Text = "File Succesfully created! - "
        fp.Close()
        DownloadFile(respFileName)
    End Sub

    Protected Sub rbSendBatchId_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSendBatchId.Click
        Dim myService As New EligXmlRTProd.ServiceClient
        Dim myResponse As EligXmlRTProd.COREEnvelopeRealTimeResponse

        Dim doc As New XmlDocument
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_msg, l_result, l_innerXML As OracleParameter
        Try

            Dim sQuery As String = " DECLARE " &
                                                        " BEGIN " &
                                                             " edi_voi_pkg.edi_create_270_xml( " &
                                                              " P_EDI_270_OUT_BAT_ID	=> " & rtbSendBatchId.Text &
                                                              " , P_RESULT		=> :P_RESULT " &
                                                              " , P_INNER_XML		=> :P_INNER_XML " &
                                                                " , P_SUB_LAST_NAME	=> NULL " &
                                                                " , P_SUB_FIRST_NAME => NULL  " &
                                                                " , P_SUB_DOB => NULL " &
                                                                " , P_SUB_GENDER => NULL " &
                                                                " , P_PAT_LAST_NAME => NULL " &
                                                                " , P_PAT_FIRST_NAME => NULL " &
                                                                " , P_PAT_MIDDLE_NAME => NULL " &
                                                                " , P_PAT_DOB => NULL " &
                                                                " , P_PAT_GENDER => NULL " &
                                                                " , P_RELATIONSHIP => NULL " &
                                                                " , P_POLICY_NUM => NULL " &
                                                             " ) ; " &
                                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                                        " EXCEPTION " &
                                                         " WHEN OTHERS THEN " &
                                                          " :P_MESSAGE := SQLERRM ; " &
                                                          " ROLLBACK ; " &
                                                        " END ; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            l_result = New OracleParameter("P_RESULT", OracleType.Char, 500)
            l_result.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_result)
            l_innerXML = New OracleParameter("P_INNER_XML", OracleType.Clob)
            l_innerXML.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_innerXML)
            cmd.ExecuteNonQuery()
            l_msg.Value = l_msg.Value.ToString().Trim()
            l_result.Value = l_result.Value.ToString().Trim()
            Dim prePayload As String = TryCast(l_innerXML.Value, OracleLob).Value()
            Dim sRequest As String = prePayload
            sRequest = "<![CDATA[" + sRequest.Replace("&lt;", "<").Replace("&gt;", ">") + "]]>"
            myService.ClientCredentials.ServiceCertificate.Authentication.CertificateValidationMode = X509CertificateValidationMode.None
            myService.ClientCredentials.UserName.UserName = "orchestrate"
            myService.ClientCredentials.UserName.Password = "blue!Pot25"

            Dim senderID As String = "15G015G00"  ' l_sender_id --Assigned by Softcare   (used in real-time wrapper request)
            Dim ReceiverID As String = "SOFTCARE" ' Hardcode
            Dim payloadType As String = "XML_270" ' Hardcode
            Dim processingMode As String = "RealTimeMode" ' HardCode
            Dim payloadID As String = rtbSendBatchId.Text ' P_EDI_270_OUT_BAT_ID
            Dim timeStamp As String = DateTime.Now.Year & "-" & DateTime.Now.Month & "-" & DateTime.Now.Day & "T" & DateTime.Now.Hour & ":" & DateTime.Now.Minute & ":" & DateTime.Now.Second & "Z" ' "2016-06-07T05:20:34Z" ' TimeStamp
            Dim coreRuleVersion As String = "2.2.0" ' HardCode
            Dim payload As String = sRequest

            myResponse = myService.COREEnvelopeRealTimeRequest(payloadType, processingMode, payloadID, timeStamp, senderID, ReceiverID, coreRuleVersion, payload)

            Dim timeFormat As String = DateTime.Now.Month & DateTime.Now.Day & DateTime.Now.Year & DateTime.Now.Hour & DateTime.Now.Minute & DateTime.Now.Second
            Dim fp As StreamWriter
            Dim fileName As String = "271_RESPONSE_" & rtbSendBatchId.Text & "_" & timeFormat & ".xml"
            fp = File.CreateText(Session("blob_dir") & fileName)
            fp.WriteLine(myResponse.Payload.ToString)
            fp.Close()
            DownloadFile(fileName)
            lblStatus.Text = "File Succesfully created! "

        Catch err As Exception
            lblStatus.Text = "File Creation failed. Reason is as follows " & err.ToString()
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        myService.Close()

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
