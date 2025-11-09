'=====================================================================================
'' Purpose : To correct the address of IRS Payees
''
'' User Controls used:
''
'' User Control Name                        Created By
'' ----------------------------------------------------------------------------------------
''  ucIRSPayees.ascx                            Balkis
''
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Balkis               05-Feb-2016            Initial
''  Vignesh              12-Sep-2016            Added Stylesheet Link.
''  Sangeetha M          08-Apr-2020            Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                              , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''================================================================================================ 
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services

Partial Class _1099_IRSPayeesAddress
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsIRSPayeesAddress.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "IRSPayees")
    End Sub

    Protected Sub rdfIRSPayeesAddress_PreRender(sender As Object, e As System.EventArgs) Handles rdfIRSPayeesAddress.PreRender
        If rdfIRSPayeesAddress.Items.Count > 0 Then
            rdfIRSPayeesAddress.Items(0).FireCommandEvent("Edit", "")
            rdfIRSPayeesAddress.Items(0).FindControl("rtbAddress").Focus()
        Else
            rdfIRSPayeesAddress.IsItemInserted = True
            If rdfIRSPayeesAddress.InsertItem IsNot Nothing Then
                rdfIRSPayeesAddress.InsertItem.FindControl("ibSearchPayee").Focus()
            End If
        End If
        rdfIRSPayeesAddress.Rebind()
        rdfOldInformation.Rebind()
    End Sub

    Protected Sub edsIRSPayeesAddress_Deleted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayeesAddress.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsIRSPayeesAddress_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayeesAddress.Updated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rdfOldInformation_PreRender(sender As Object, e As System.EventArgs) Handles rdfOldInformation.PreRender
        If rdfOldInformation.Items.Count > 0 Then
            rdfOldInformation.Items(0).FireCommandEvent("Edit", "")
        Else
            rdfOldInformation.IsItemInserted = True
        End If
        rdfOldInformation.Rebind()
    End Sub

    Protected Sub edsIRSPayeesAddress_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIRSPayeesAddress.Updating
        Dim retVal As Boolean = True
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim msg As New OracleParameter
        Dim query As String = ""

        If hfupdateIRSPrint.Value = "Y" Then
            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                query = " DECLARE " & _
                        " BEGIN " & _
                            " UPDATE " & _
                                    " irs_prints " & _
                            " SET " & _
                                    " corrected = 'Y' " & _
                                    " , printed = 'N' " & _
                                    " , payee_address = :P_PAYEE_ADDR" & _
                                    " , payee_city = :P_PAYEE_CITY" & _
                                    " , payee_state = :P_PAYEE_STATE" & _
                                    " , payee_zip = :P_PAYEE_ZIP" & _
                            " WHERE " & _
                                    " irs_payee_id = :P_IRS_PAYEE_ID " & _
                                    " AND irs_amount > 0 ;" & _
                            " :P_MESSAGE := 'SUCCESS'; " & _
                        " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                    ":P_MESSAGE := SQLERRM ; " & _
                                    " ROLLBACK ; " & _
                        " END ;"

                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_IRS_PAYEE_ID", OracleType.Number, 10).Value = hfIRSPayeeID.Value
                cmd.Parameters.Add("P_PAYEE_ADDR", OracleType.VarChar, 40).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).ADDRESS
                cmd.Parameters.Add("P_PAYEE_CITY", OracleType.VarChar, 40).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).CITY
                cmd.Parameters.Add("P_PAYEE_STATE", OracleType.VarChar, 2).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).STATE
                cmd.Parameters.Add("P_PAYEE_ZIP", OracleType.VarChar, 9).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).ZIP
                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(msg)
                cmd.ExecuteNonQuery()
                msg.Value = msg.Value.ToString().Trim()
                If msg.Value <> "SUCCESS" Then
                    retVal = False
                    RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                retVal = False
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            If retVal = False Then
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Sub rbRebind_Click(sender As Object, e As System.EventArgs) Handles rbRebind.Click
        rdfIRSPayeesAddress.IsItemInserted = False
        rdfIRSPayeesAddress.Rebind()
        rdfOldInformation.IsItemInserted = False
        rdfOldInformation.Rebind()
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
