'' =======================================================================================================
''Purpose : Used to Copy Plans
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
''Freeda.S.N        4-Nov-16        Revisit
''=======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class CopyPlan
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        imgCpyPlan.Focus()
        sdsPlanTypes.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rbCopyPlan.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbCopyPlan_Click(sender As Object, e As System.EventArgs) Handles rbCopyPlan.Click
        Dim Copycon As New OracleConnection
        Dim cmd As New OracleCommand
        Try
            Copycon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Copycon.Open()
            cmd = New OracleCommand("copy_pkg.copy_diff_plan", Copycon)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_SOURCE_PLN_ID", OracleType.Number, 10).Value = hfCopyPlnId.Value
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = hfCopyGrpId.Value
            cmd.Parameters.Add("P_DEST_PLN_NUM", OracleType.VarChar, 10).Value = rtbNewPlanNum.Text
            cmd.Parameters.Add("P_DEST_PLN_DESC", OracleType.VarChar, 60).Value = rtbNewDesc.Text
            cmd.Parameters.Add("P_DEST_PLN_TYP_ID", OracleType.Number, 10).Value = rcbPlanType.SelectedValue
            cmd.Parameters.Add("P_COPY_NETWORK", OracleType.VarChar, 10).Value = IIf(chCpyNetw.Checked = True, "YES", "NO")
            cmd.Parameters.Add("P_COPY_ALT_KEYS", OracleType.VarChar, 10).Value = IIf(chCpyAltKeys.Checked = True, "YES", "NO")

            If rdpNewEff.SelectedDate.ToString = "" Then
                cmd.Parameters.Add("P_DEST_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_Eff As DateTime = Convert.ToDateTime(rdpNewEff.SelectedDate)
                cmd.Parameters.Add("P_DEST_PLN_EFFECTIVE_DATE", OracleType.DateTime).Value = Format(l_Eff, "dd-MMM-yyyy hh:mm:ss tt")
            End If

            If rdpNewTerm.SelectedDate.ToString = "" Then
                cmd.Parameters.Add("P_DEST_PLN_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                Dim l_Term As DateTime = Convert.ToDateTime(rdpNewTerm.SelectedDate)
                cmd.Parameters.Add("P_DEST_PLN_TERMINATION_DATE", OracleType.DateTime).Value = Format(l_Term, "dd-MMM-yyyy hh:mm:ss tt")
            End If

            cmd.ExecuteNonQuery()
            RadAjaxManager.GetCurrent(Me.Page).Alert("Plan - '" + rtbNewPlanNum.Text + "' , is Created Successfully.")

            rtbNewPlanNum.Text = ""
            chCpyNetw.Checked = False
            chCpyAltKeys.Checked = False
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            cmd.Dispose()
            Copycon.Close()
        Finally
            cmd.Dispose()
            Copycon.Close()
        End Try
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
