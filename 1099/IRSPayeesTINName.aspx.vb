'=====================================================================================
'' Purpose : To correct the TIN/Name of IRS Payees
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
''  Balkis               11-Feb-2016            Initial
''  Vignesh              12-Sep-2016            Added Stylesheet Link.
''  Sangeetha M          08-Apr-2020            Change the datatype of oracleparameter from 'varchar' into 'char'. Double the Char size
''                                              , to fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''================================================================================================ 

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data

Partial Class _1099_IRSPayeesTINName
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsIRSPayeesTIN.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "IRSPayees")
    End Sub

    Protected Sub rdfIRSPayeesTIN_PreRender(sender As Object, e As System.EventArgs) Handles rdfIRSPayeesTIN.PreRender
        If rdfIRSPayeesTIN.Items.Count > 0 Then
            rdfIRSPayeesTIN.Items(0).FireCommandEvent("Edit", "")
            rdfIRSPayeesTIN.Items(0).FindControl("rtbTin").Focus()
        Else
            rdfIRSPayeesTIN.IsItemInserted = True
            If rdfIRSPayeesTIN.InsertItem IsNot Nothing Then
                rdfIRSPayeesTIN.InsertItem.FindControl("ibSearchPayee").Focus()
            End If
        End If
        rdfIRSPayeesTIN.Rebind()
        rdfOldInformation.Rebind()
    End Sub

    Protected Sub edsIRSPayeesTIN_Deleted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayeesTIN.Deleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsIRSPayeesTIN_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSPayeesTIN.Updated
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

    Protected Sub edsIRSPayeesTIN_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIRSPayeesTIN.Updating
        If hfupdateIRSPrint.Value <> "" Then
            Dim retVal As Boolean = True
            Dim con As New OracleConnection
            Dim cmd As New OracleCommand
            Dim query As String = ""
            Dim msg As New OracleParameter
            msg.Value = "SUCCESS"
            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

            If hfupdateIRSPrint.Value.Split("|")(0) = "TINNAME" Then
                Try
                    con.Open()
                    query = " DECLARE " & _
                            " BEGIN " & _
                                " INSERT INTO " & _
                                    " irs_prints ( " & _
                                                    " IRS_PRT_ID " & _
                                                    " , IRS_PAYER_ID " & _
                                                    " , IRS_PAYEE_ID " & _
                                                    " , IRS_YEAR " & _
                                                    " , IRS_AMOUNT " & _
                                                    " , VOID " & _
                                                    " , CORRECTED " & _
                                                    " , PRINTED " & _
                                                    " , ORG_ID " & _
                                                    " , PAYEE_TIN " & _
                                                    " , FIRST_PAYEE_NAME " & _
                                                    " , SECOND_PAYEE_NAME " & _
                                                    " , PAYEE_ADDRESS " & _
                                                    " , PAYEE_CITY " & _
                                                    " , PAYEE_STATE " & _
                                                    " , PAYEE_ZIP " & _
                                                    " , PAYEE_PHONE " & _
                                               " ) " & _
                                               " SELECT " & _
                                                    " cla_irs_prt_seq.nextval " & _
                                                    " , IRS_PAYER_ID " & _
                                                    " , IRS_PAYEE_ID " & _
                                                    " , IRS_YEAR " & _
                                                    " /* --irs Amount */ " & _
                                                    " , 0 " & _
                                                    " , VOID " & _
                                                    " /* --Corrected */ " & _
                                                    " , 'Y' " & _
                                                    " /* --Printed */ " & _
                                                    " , 'N' " & _
                                                    " , ORG_ID " & _
                                                    " , :P_OLD_PAYEE_TIN " & _
                                                    " , :P_OLD_FIRST_PAYEE_NAME " & _
                                                    " , :P_OLD_SECOND_PAYEE_NAME " & _
                                                    " , :P_OLD_ADDRESS " & _
                                                    " , :P_OLD_CITY " & _
                                                    " , :P_OLD_STATE " & _
                                                    " , :P_OLD_ZIP " & _
                                                    " , PAYEE_PHONE " & _
                                                " FROM " & _
                                                    " irs_prints " & _
                                                " WHERE " & _
                                                    " irs_payee_id = :P_IRS_PAYEE_ID " & _
                                                    " AND irs_amount > 0; " & _
                                                " UPDATE " & _
                                                    " irs_prints " & _
                                                " SET " & _
                                                    " corrected = 'N' " & _
                                                    " , printed = 'N' " & _
                                                    " , payee_tin = :P_PAYEE_TIN " & _
                                                    " , first_payee_name = :P_FIRST_PAYEE_NAME " & _
                                                    " , second_payee_name = :P_SECOND_PAYEE_NAME " & _
                                                    " , payee_address = :P_ADDRESS " & _
                                                    " , payee_city = :P_CITY " & _
                                                    " , payee_state = :P_STATE " & _
                                                    " , payee_zip = :P_ZIP " & _
                                                " WHERE " & _
                                                    " irs_payee_id = :P_IRS_PAYEE_ID " & _
                                                    " AND irs_amount>0 ;" & _
                                                " :P_MESSAGE := 'SUCCESS'; " & _
                            " EXCEPTION " & _
                                " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                            " END ;"

                    cmd = New OracleCommand(query, con)
                    cmd.Parameters.Add("P_OLD_PAYEE_TIN", OracleType.VarChar, 9).Value = hfDBValues.Value.Split("|")(0)
                    cmd.Parameters.Add("P_OLD_FIRST_PAYEE_NAME", OracleType.VarChar, 40).Value = hfDBValues.Value.Split("|")(1)
                    cmd.Parameters.Add("P_OLD_SECOND_PAYEE_NAME", OracleType.VarChar, 40).Value = hfDBValues.Value.Split("|")(2)
                    cmd.Parameters.Add("P_OLD_ADDRESS", OracleType.VarChar, 40).Value = hfDBValues.Value.Split("|")(3)
                    cmd.Parameters.Add("P_OLD_CITY", OracleType.VarChar, 40).Value = hfDBValues.Value.Split("|")(4)
                    cmd.Parameters.Add("P_OLD_STATE", OracleType.VarChar, 2).Value = hfDBValues.Value.Split("|")(5)
                    cmd.Parameters.Add("P_OLD_ZIP", OracleType.VarChar, 9).Value = hfDBValues.Value.Split("|")(6)

                    cmd.Parameters.Add("P_PAYEE_TIN", OracleType.VarChar, 9).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).PAYEE_TIN
                    cmd.Parameters.Add("P_FIRST_PAYEE_NAME", OracleType.VarChar, 40).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).FIRST_PAYEE_NAME
                    If TryCast(e.Entity, IRSPayees.IRS_PAYEES).SECOND_PAYEE_NAME Is Nothing Then
                        cmd.Parameters.Add("P_SECOND_PAYEE_NAME", OracleType.VarChar, 40).Value = ""
                    Else
                        cmd.Parameters.Add("P_SECOND_PAYEE_NAME", OracleType.VarChar, 40).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).SECOND_PAYEE_NAME
                    End If
                    cmd.Parameters.Add("P_ADDRESS", OracleType.VarChar, 40).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).ADDRESS
                    cmd.Parameters.Add("P_CITY", OracleType.VarChar, 40).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).CITY
                    cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).STATE
                    cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 9).Value = TryCast(e.Entity, IRSPayees.IRS_PAYEES).ZIP

                    cmd.Parameters.Add("P_IRS_PAYEE_ID", OracleType.Number, 10).Value = hfIRSPayeeID.Value

                    msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    msg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(msg)
                    cmd.ExecuteNonQuery()
                    msg.Value = msg.Value.ToString().Trim()
                    If msg.Value <> "SUCCESS" Then
                        retVal = False
                        RadAjaxManager.GetCurrent(Me.Page).Alert(msg.Value.ToString.Replace("""", "'"))
                    End If
                Catch ex As Exception
                    msg.Value = "ERROR"
                    retVal = False
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If

            If msg.Value = "SUCCESS" Then
                If hfupdateIRSPrint.Value.Split("|")(1) = "ADDR" Then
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
                End If
            End If

            If retVal = False Then
                e.Cancel = True
            End If
        End If
    End Sub

    Protected Sub rbRebind_Click(sender As Object, e As System.EventArgs) Handles rbRebind.Click
        rdfIRSPayeesTIN.IsItemInserted = False
        rdfIRSPayeesTIN.Rebind()
        rdfOldInformation.IsItemInserted = False
        rdfOldInformation.Rebind()
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
