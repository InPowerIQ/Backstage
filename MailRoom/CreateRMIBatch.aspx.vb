'================================================================================================================================
' Purpose : To Create RMI (Request More Info )Batch.

'   Who             When                 What
'' --------        -------              -------
''  Sethu. A         21-Aug-2015         Intial
''  Sethu. A         26-Feb-2016        Revisit Added Welcome Redirect Script , Tooltip  & TabIndex implemented
''  Freeda         16-sep-2016      To add StyleSheet

'' ==============================================================================================================================

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class MailRoom_CreateRMIBatch
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_rmi_bat_id As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsRMIBatch.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        rtbDescription.Focus()
    End Sub

    Protected Sub rbCreateBatch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateBatch.Click
        Dim RequestBatchQry As String

        Try
            con.Open()
            Dim Query As String = String.Format(" SELECT " & _
                                                        " cla_rmi_bat_seq.nextval " & _
                                                 " FROM " & _
                                                        " dual ")

            cmd = New OracleCommand(Query, con)
            l_rmi_bat_id = cmd.ExecuteScalar().ToString

        Catch ex As Exception
            ramRMIBatch.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

        If l_rmi_bat_id <> "" Then
            Try
                con.Open()
                RequestBatchQry = " INSERT INTO " & _
                                             " request_more_info_batches ( " & _
                                                                             "  rmi_bat_id " & _
                                                                             " , Description " & _
                                                                             " , Batch_date " & _
                                                                             " , Status " & _
                                                                             " ) " & _
                                           " VALUES                      ( " & _
                                                                             "  " & l_rmi_bat_id & " " & _
                                                                             " , '" & rtbDescription.Text & "' " & _
                                                                             " , TRUNC(SYSDATE) " & _
                                                                             " , 'NEW' " & _
                                                                             " ) "



                cmd = New OracleCommand(RequestBatchQry, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.ExecuteNonQuery()
            Catch ex As Exception
                ramRMIBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                con.Close()
                cmd.Dispose()
            End Try

            Try
                con.Open()
                If hfRmiHdrId.Value <> "" Then
                    RequestBatchQry = " UPDATE " & _
                                                 " request_more_info_hdrs " & _
                                           " SET " & _
                                                 " rmi_bat_id = " & l_rmi_bat_id & " " & _
                                         " WHERE " & _
                                                 " rmi_hdr_id IN (" & hfRmiHdrId.Value & ")"


                    cmd = New OracleCommand(RequestBatchQry, con)
                    cmd.CommandType = Data.CommandType.Text

                    cmd.ExecuteNonQuery()
                End If
                ramRMIBatch.Alert(" RMI Batch " & l_rmi_bat_id & " is created successfully.")

                rgRMIBatch.Rebind()
                rtbDescription.Text = ""
            Catch ex As Exception
                ramRMIBatch.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
