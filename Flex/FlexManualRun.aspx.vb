'================================================================================================================================
' Purpose : Flex Manual Run
' Following UserControl are used in this page
' ucGroupforGrid.ascx
' ucCbPleanSearch.ascx

' Modification history
'
' Who              When           What
''--------        -------        -------
''Anandhi       30-Nov-15       Intial
''Uma           25-Jan-16       Tab Index Changes for Button
''Sethu. A      02-Feb-2016     ToolTip implemented
''Poorna.K      13-Sep-2016     Add StyleSheeet
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Configuration

Partial Class Flex_FlexManulRun
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_Sqlconnstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        con.ConnectionString = l_Sqlconnstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        Dim rcbPlans As RadComboBox = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox)
        rcbPlans.OnClientSelectedIndexChanged = "rcbPlans_OnClientSelectedIndexChanged"
        rcbPlans.OnClientTextChange = "rcbPlans_OnClientTextChange"
        rcbPlans.TabIndex = "2"

        rbPayment.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub rbContribution_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbContribution.Click
       
        Try
            con.Open()
            cmd = New OracleCommand("flex_pkg.ins_prt_contribution", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).SelectedValue
            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox).SelectedValue
            cmd.ExecuteNonQuery()
            RadAjaxManager.GetCurrent(Me.Page).Alert("Completed")
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rbPayment_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPayment.Click
       
        Try
            con.Open()
            cmd = New OracleCommand("roll_pkg.flex_rollover_claim", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Try
            con.Open()
            cmd = New OracleCommand("flex_pkg.flex_clm_auto_create", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).SelectedValue
            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = TryCast(ucCbPlanSearch.FindControl("rcbPlans"), RadComboBox).SelectedValue
            cmd.ExecuteNonQuery()
            RadAjaxManager.GetCurrent(Me.Page).Alert("Completed")
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            cmd.Dispose()
            con.Close()
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
