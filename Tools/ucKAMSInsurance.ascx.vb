''============================================================================================================================================
''   Who                                    When                 What  
'' ---------------------------------        -----------          -------
'' Ashok, Vignesh
'' Poorna, Sruthi                           08-06-2021           Initial 
''
'' K. Jusmitha                              08-30-2021           Clear notes field on initial load.
''=============================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class Tools_ucKAMSInsurance
    Inherits System.Web.UI.UserControl
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))
        ChkCounselFlag.Enabled = False
        ChkPreAuthReqFlag.Enabled = False
        ChkReferralFlag.Enabled = False
        ChkHipaaFlag.Enabled = False
        ChkMedSignedFlag.Enabled = False
    End Sub
    Protected Sub ImgBack_Click(sender As Object, e As EventArgs) Handles ImgBack.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim FileName As OracleParameter
        Dim strFilePath = Session("blob_dir")
        Dim _FileName As String
        Dim attid As String = ""
        Dim Query As String
        Dim drImgBack As OracleDataReader
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Query = "SELECT " &
                    " att.att_id " &
                    "FROM " &
                            " attachments att " &
                           "  JOIN attachment_types atyp ON (atyp.att_typ_id = att.att_typ_id) " &
                        "WHERE " &
                                " att.stu_ins_info_id = :P_STU_INS_INFO_ID" &
                                " And atyp.att_typ_code = 'INS_BACK' "

        Try
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = hfStuInsInfoID.Value
            drImgBack = cmd.ExecuteReader()
            If drImgBack.HasRows Then
                drImgBack.Read()
                attid = drImgBack("att_id").ToString
                drImgBack.Close()
            End If
            drImgBack.Dispose()
        Catch ex As Exception
            lblError.Text = "Problem in retrieving details. Please contact Administrator"
        Finally
            '   Closing the connection if it is open state.
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Try
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 10).Value = attid
            FileName = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            FileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(FileName)
            cmd.ExecuteNonQuery()
            FileName.Value = FileName.Value.ToString.Trim()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        If File.Exists(strFilePath & FileName.Value) Then
            _FileName = FileName.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If
        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(FileName.Value, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & FileName.Value) Then
            Response.TransmitFile(Session("blob_dir") & FileName.Value)
        End If
        Response.End()
    End Sub

    Protected Sub ImgFront_Click(sender As Object, e As EventArgs) Handles ImgFront.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim FileName As OracleParameter
        Dim strFilePath = Session("blob_dir")
        Dim _FileName As String
        Dim attid As String = ""
        Dim Query As String
        Dim drImgFront As OracleDataReader
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Query = "SELECT " &
                    "att.att_id " &
                    "  FROM " &
                            "attachments att " &
                            "JOIN attachment_types atyp ON (atyp.att_typ_id = att.att_typ_id) " &
                        "WHERE " &
                            "att.stu_ins_info_id = :P_STU_INS_INFO_ID " &
                            " AND atyp.att_typ_code = 'INS_FRONT' "

        Try
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = hfStuInsInfoID.Value
            drImgFront = cmd.ExecuteReader()
            If drImgFront.HasRows Then
                drImgFront.Read()
                attid = drImgFront("att_id").ToString
                drImgFront.Close()
            End If
            drImgFront.Dispose()
        Catch ex As Exception
            lblError.Text = "Problem in retrieving details. Please contact Administrator"
        Finally
            '   Closing the connection if it is open state.
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Try
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 10).Value = attid
            FileName = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            FileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(FileName)
            cmd.ExecuteNonQuery()
            FileName.Value = FileName.Value.ToString.Trim()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        If File.Exists(strFilePath & FileName.Value) Then
            _FileName = FileName.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If
        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(FileName.Value, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & FileName.Value) Then
            Response.TransmitFile(Session("blob_dir") & FileName.Value)
        End If
        Response.End()
    End Sub
End Class
