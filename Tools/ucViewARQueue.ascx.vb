'=====================================================================================
'' Purpose : To View Related AR Records 

''   Who                     When                    What  
'' ----------               -----------             -------
'' Kavikumar                11-May-2016              New user control to view related AR and assign to user
'' 
'' Remalin                  16-Apr-2020             Change the datatype for oracle parameter from varchar to char for oracle migration
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services
Imports System.Web
Imports System.IO


Partial Class Tools_ucViewARQueue
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connStr As New ConnString
    Dim report As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

    End Sub

    Function ViewAttachments(ByVal att_id As String) As String
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Dim strFilePath = Session("blob_dir")
        Try
            con = New OracleConnection(l_connStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Report_file_name.Value = Report_file_name.Value.ToString().Trim
        If File.Exists(strFilePath & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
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

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Function

    Protected Sub lnkAttachDoc_Click(sender As Object, e As System.EventArgs) Handles lnkAttachDoc.Click
        ViewAttachments(hfAttIdFront.Value)
    End Sub

    Protected Sub lnkAttachDoc_2_Click(sender As Object, e As System.EventArgs) Handles lnkAttachDoc_2.Click
        ViewAttachments(hfAttIdBack.Value)
    End Sub

    Protected Sub lnkPosted_Click(sender As Object, e As System.EventArgs) Handles lnkPosted.Click
        ViewAttachments(hfWrkAttIdBack.Value)
    End Sub

    Protected Sub lnkPreviewDoc_Click(sender As Object, e As System.EventArgs) Handles lnkPreviewDoc.Click
        ViewAttachments(hfWrkAttIdFront.Value)
    End Sub
End Class
