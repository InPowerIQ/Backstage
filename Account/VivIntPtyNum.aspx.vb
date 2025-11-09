'================================================================================================================================
' Purpose : To update Vivature interface party Num.

'  Who                   When                What
''------                -------              -----
'' Nandhinidevi       22-sep-2016           Initial  

''==============================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Account_VivIntPtyNum
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_HC_ID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        EDSHealthCenters.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PMSoftcareClaimHoldsModel")
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientBlur = "rcbGroup_OnClientBlur"
    End Sub

    Protected Sub EDSHealthCenters_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSHealthCenters.Selecting
        e.DataSource.Where = "it.GRP_ID= " & IIf(hfGrpID.Value = "", "0", hfGrpID.Value)
    End Sub
    
    Protected Sub btnSelGrp_Click(sender As Object, e As System.EventArgs) Handles btnSelGrp.Click
        rgVivIntPtyNum.Rebind()
    End Sub

    ''To pass the value to table without space for inserting and updating function
    Protected Sub EDSHealthCenters_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_InterfacePtyNum = TryCast(e.Entity, PMSoftcareClaimHoldsModel.HEALTH_CENTERS)
        If l_InterfacePtyNum IsNot Nothing Then
            l_InterfacePtyNum.INTERFACE_PTY_NUM = l_InterfacePtyNum.INTERFACE_PTY_NUM.Trim
        End If
    End Sub

    Protected Sub rgVivIntPtyNum_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgVivIntPtyNum.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("VivIntPtyNumEditColumn").Controls(0), ImageButton)
            ''To hide other edit button while editing
            If rgVivIntPtyNum.EditIndexes.Count > 0 Or rgVivIntPtyNum.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            ''For tab Key Purpose while updateing
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgVivIntPtyNum.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgVivIntPtyNum_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVivIntPtyNum.ItemCommand
        If e.CommandName = "Edit" Then
            Dim con As New OracleConnection
            Dim l_connstr As New ConnString
            Dim cmd As New OracleCommand
            ''Dim result As String = "SUCCESS"
            Dim count As Integer
            Dim query As String = String.Empty
            '' Dim ErrMsg As OracleParameter

            Try
                con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
                con.Open()

                query = String.Format("SELECT COUNT(*) FROM pm_invoices WHERE hc_id = {0} AND exp_bch_id IS NOT NULL", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HC_ID").ToString)

                cmd = New OracleCommand(query, con)
                count = cmd.ExecuteScalar().ToString

                If count > 0 Then
                    ramVivIntPtyNum.Alert("Invoices have been exported for Health Center, " & e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HC_NAME").ToString & " therefore changing Interface Pty Num is not allowed")
                    e.Canceled = True
                End If
            Catch ex As Exception
                e.Canceled = True
                ramVivIntPtyNum.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_HC_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("HC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Then
            l_HC_ID = ""
        End If
    End Sub

    Protected Sub rgVivIntPtyNum_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgVivIntPtyNum.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgVivIntPtyNum_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgVivIntPtyNum.PreRender
        If l_HC_ID = "" Then
            If rgVivIntPtyNum.MasterTableView.Items.Count <> 0 And rgVivIntPtyNum.MasterTableView.IsItemInserted <> True Then
                If rgVivIntPtyNum.SelectedIndexes.Count = 0 And rgVivIntPtyNum.EditIndexes.Count = 0 Then
                    rgVivIntPtyNum.SelectedIndexes.Add(0)
                    rgVivIntPtyNum.MasterTableView.Items(0).Selected = True
                    rgVivIntPtyNum.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgVivIntPtyNum.MasterTableView.FindItemByKeyValue("HC_ID", Convert.ToInt32(l_HC_ID)) IsNot Nothing Then
                rgVivIntPtyNum.MasterTableView.FindItemByKeyValue("HC_ID", Convert.ToInt32(l_HC_ID)).Selected = True
            End If
        End If
    End Sub

    Protected Sub EDSHealthCenters_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSHealthCenters.Updated
        If e.Exception Is Nothing Then
            l_HC_ID = TryCast(e.Entity, PMSoftcareClaimHoldsModel.HEALTH_CENTERS).HC_ID
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
