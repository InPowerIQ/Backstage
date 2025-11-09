''========================================================================
' Purpose : To Upload the File
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            20-Aug-15        Initial 
'' Ramsekar.K           24-Mar-15        Caption Changes, increase the width of Comments column, set the focus.
''                                       Implemented welcome screen rebind.
'' M.Ushanandhini       13-Sep-2016      To add Stylesheet
'' Saranya. A           10-Sep-2016      Implement Label to show “Import file must be in Text-Tab-Delimited format”.
''=======================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.IO
Imports System.Data.OracleClient

Partial Class Payroll_ImportAccumulatorAdjustments
    Inherits System.Web.UI.Page
    Dim cmd As New OracleCommand
    Dim strFilePath As String
    Dim l_ConnStr As New ConnString
    Dim l_FileName As String
    Dim Importcon As New OracleConnection

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        strFilePath = Session("blob_dir")
        Importcon.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "")
        rdpCheckdate.Focus()
        rbImport.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbImport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbImport.Click
        Try
            If rsuFileName.UploadedFiles.Count > 0 Then
                Dim fName As String = rsuFileName.UploadedFiles.Item(0).FileName
                Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
                For splchrindex = 0 To SplChr.Length - 1
                    fName = fName.Replace(SplChr(splchrindex), "_")
                Next

                Dim uploadImportFile As UploadedFile = rsuFileName.UploadedFiles.Item(0)
                l_FileName = strFilePath & fName
                uploadImportFile.SaveAs(l_FileName, True)
                import_file(fName, rdpCheckdate.SelectedDate, rtbComments.Text.ToUpper)
            End If
        Catch ex As Exception
            ramImportAccumulatorAdjustments.Alert("Upload Failed because: " & ex.Message.Replace("""", "'"))
        End Try
    End Sub

    Private Sub import_file(ByVal p_file_name As String, ByVal p_check_date As Date, ByVal p_comments As String)
        Try
            Importcon.Open()
            cmd = New OracleCommand("misc_pkg.imp_pay_acc_adj_file", Importcon)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = p_file_name
            cmd.Parameters.Add("P_CHECK_DATE", OracleType.DateTime, 10).Value = p_check_date
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 60).Value = p_comments
            cmd.ExecuteNonQuery()
            ramImportAccumulatorAdjustments.Alert("Accumulators Updated Successfully")
            rtbComments.Text = ""
            rdpCheckdate.Clear()

        Catch ex As Exception
            ramImportAccumulatorAdjustments.Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            Importcon.Close()
        Finally
            cmd.Dispose()
            Importcon.Close()
        End Try
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
