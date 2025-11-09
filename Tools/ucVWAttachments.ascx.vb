'=====================================================================================
'' Purpose : To View Attachment Records (View Only)

''   Who                     When                    What  
'' ----------               -----------             -------
'' Kavikumar                02-Mar-2016             Initial
'' Siddharth                02-May-2016             Fixed the window title issue and Grid height problem.
''
'' Jeyashree                11-May-2016             Fixed window title issue
'' Siddharth                06-Jun-2016             Fixed the window title for ucAccumulatorQuery.ascx
''
'' Jaiyanthi                20-Jun-2016             Table Id Changed to fix ajax.
''
'' Madhumitha M             11-Dec-2019             Added hfAdsPreAuthCallRespId in ucVWAttachments for Exposing PreAuthHistory Window.
'' 
'' Remalin                  16-Apr-2020             Change the datatype for oracle parameter from varchar to char for oracle migration
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.IO

Partial Class Tools_ucVWAttachments
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Report_file_name As OracleParameter
    Dim strFilePath As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))
        strFilePath = Session("blob_dir")
    End Sub

    Protected Sub btnVwAttach_Click(sender As Object, e As System.EventArgs) Handles btnVwAttach.Click
        con.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        Dim _FileName As String
        Try
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = hfViewAttId.Value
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
    End Sub

End Class
