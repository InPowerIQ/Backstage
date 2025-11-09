'========================================================================
' Purpose : To Export ACA Form
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           -------------        ----------------------
'' Dhamu           13-Apr-2016           Initial 
'' 
'' Dhamu            14-Apr-2016         Changed Button text to Export
''
'' Arantxa          13-Sep-2016         Added Style Sheet
''
'''R.MANOHARAN      02-APR-2020         Change the datatype of oracle output parameter from 'varchar' into 'char' – Oracle Migration
''
''========================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.IO

Partial Class Groups_ACAExport
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As OracleCommand
    Dim l_ConnStr As New ConnString
    Public errMsg, l_FileName As New OracleParameter

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        TryCast(ucGroupForGrid.FindControl("hfCorporate"), HiddenField).Value = "Y"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.Width = 120
    End Sub

    Protected Sub rbACADownload_Click(sender As Object, e As System.EventArgs) Handles rbACADownload.Click
        Try
            Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
            con.Open()
            cmd = New OracleCommand("aca_pln_b_pkg.aca_plan_b_download", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 20).Value = rcbGroup.SelectedValue
            cmd.Parameters.Add("P_YEAR", OracleType.VarChar, 20).Value = lblYear.Text
            l_FileName = New OracleParameter("P_FILENAME", OracleType.Char, 2000)
            l_FileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_FileName)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            l_FileName.Value = l_FileName.Value.ToString().Trim()

            If errMsg.Value.ToString = "SUCCESS" Then
                DownloadFile(l_FileName.Value.ToString)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If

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
