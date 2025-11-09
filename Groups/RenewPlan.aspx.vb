'' =======================================================================================================
''Purpose : Used to Renew Plans
''
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Shahithya        18-Apr-2015     Initial
''
'' Shahithya        17-Sep-2015     RadComboBox Changes (Added Filter="Startswith" Property)
''
'' Shahithya        29-Oct-2015     Model Name = SetupPlanModel
''
'' Anandhi          17-May-2016     Modified Plan Caption to Plan Num
''
'' Arantxa          13-Sep-2016     Added Style Sheet
''
'' Balkis           23-Nov-2016     Show oracle exception message.
''
'' Freeda.S.N       30-Nov-2016       Revisit Page
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Groups_RenewPlan
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        ibFind.Focus()
        chRnwNetwk.Checked = True
        rbRenewPlan.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbRenewPlan_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRenewPlan.Click
        Dim Renewcon As New OracleConnection
        Dim cmd As New OracleCommand
        Try
            Renewcon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Renewcon.Open()
            cmd = New OracleCommand("copy_pkg.renew_plan", Renewcon)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_SOURCE_PLN_ID", OracleType.Number, 10).Value = hfRenewPlnId.Value
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = hfRnewGrpId.Value
            cmd.Parameters.Add("P_DEST_PLN_NUM", OracleType.VarChar, 10).Value = rtbRnwNewPlanNum.Text
            cmd.Parameters.Add("P_DEST_PLN_DESC", OracleType.VarChar, 60).Value = rtbRnwNewDesc.Text
            cmd.Parameters.Add("P_COPY_NETWORK_FLAG", OracleType.VarChar, 10).Value = IIf(chRnwNetwk.Checked = True, "Y", "N")


            If rdpRnwTermDate.SelectedDate.ToString = "" Then
                cmd.Parameters.Add("P_SOURCE_PLN_TERM_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_Eff As DateTime = Convert.ToDateTime(rdpRnwTermDate.SelectedDate)
                cmd.Parameters.Add("P_SOURCE_PLN_TERM_DATE", OracleType.DateTime).Value = Format(l_Eff, "dd-MMM-yyyy hh:mm:ss tt")
            End If

            If rdpRnwNewEff.SelectedDate.ToString = "" Then
                cmd.Parameters.Add("P_DEST_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_newEff As DateTime = Convert.ToDateTime(rdpRnwNewEff.SelectedDate)
                cmd.Parameters.Add("P_DEST_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_newEff, "dd-MMM-yyyy hh:mm:ss tt")
            End If

            If rdpRnwNewTerm.SelectedDate.ToString = "" Then
                cmd.Parameters.Add("P_DEST_PLN_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_Term As DateTime = Convert.ToDateTime(rdpRnwNewTerm.SelectedDate)
                cmd.Parameters.Add("P_DEST_PLN_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_Term, "dd-MMM-yyyy hh:mm:ss tt")
            End If

            cmd.ExecuteNonQuery()
            RadAjaxManager.GetCurrent(Me.Page).Alert("Plan - '" + rtbRnwNewPlanNum.Text + "' , is Renewed Successfully.")

            rtbRnwNewPlanNum.Text = ""
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            Renewcon.Close()
        End Try
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
