'=====================================================================================
'' Purpose : To get Pre Auth cue record

''   Who                    When                What  
'' ----------            -----------           -------
'' Jeayshree        17-Sep-2015            Initial
''
'' Balkis           17-Sep-2015            Remove Subscriber ID
''
'' Balkis           21-Sep-15              Copy DX and CPT Code option, pull up previous record.
''
'' Jeyashree        24-Sep-2015            Copy function corrected
''
'' Jeyashree        24-Sep-2015            Changed provider npi and provider name, enable while closing
''
'' Jeyashree        24-Sep-2015            Changed alignments and empty pre auth records while clicking checkbox
''
'' Jeyashree        25-Sep-2015            Changed clear all and onclientClick_chkPreAuthPayer function
''
'' Jeyashree        28-Sep-2015            Added Provider network and website address
''
'' Jeyashree        13-Oct-2015            Avoided binding grid while closing pre auth cue card
''
'' R.MANOHARAN      15-Sep-2015            Show error message when Provider data not available
''
'' Sridevi K R      09-Nov-2016            Changed Missing Provider Error Based on condition.
''
'' Poorna K         15-Jun-2018            Set AutoPostBack=false for rbSave, removed save click in vb and added ucPreAuthReturn()
''
'' P.RajaGanapathy  26-Dec-2018            Added SelectPreAuth option and InjuryInfo Report.Modified Queries for PreAuth Changes.
'' ,K.Jusmitha                             Made changes For Manage Pre Authorization page.                            
'' ,Poorna K          
''
'' P.RajaGanapathy  18-Feb-2019            Added Fax, Mail and Attachments option.
''
'' P.RajaGanapathy  09-Apr-2019            Made changes For Attestation Providers.
''
'' Madhumitha M     17-Jul-2019            Added 5 fields(ContactName,StartDateofAuth,ReqVisitCount,PendAuthnumber,PreAuthcoverSheetFlag) for PreAuth Coversheet in SavePreAuthResp.
''
'' Madhumitha M     12-Sep-2019            Changes Made For Group Logo and Group Name in Preauth Coversheet.
''
'' Madhumitha M     21-Nov-2019            Made Pending Authorization Number Column as Optional.
''
'' Poorna K         10-Dec-2019            Save attachments for each response.
''
'' Anusha S         31-Mar-2020           Changed OracleOutputParameter datatype from Varchar to Char for Cloud migration
''===================================================================================================================================================================================
Imports System.Web.Services
Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI
Imports System.IO
Partial Class Tools_ucPreAuthCueCard
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim l_connstr As New ConnString
    Dim cmd As New OracleCommand
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
        rbClose.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub lnkAttachDoc_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles lnkAttachDoc.Click
        ViewAttachments(hfFrontAttID.Value)
    End Sub

    Protected Sub lnkAttachDoc_2_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles lnkAttachDoc_2.Click
        ViewAttachments(hfBackAttID.Value)
    End Sub

    '' To view attachment when click View link button
    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Try
            'Open Database Connecton
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()       '' Added by Anusha S On 31-Mar-2020
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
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

        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
            Response.TransmitFile(Session("blob_dir") & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfparam.Value)
    End Sub
End Class
