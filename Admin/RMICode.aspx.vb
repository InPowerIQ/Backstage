'=====================================================================================
'' Purpose : RMI Code

''   Who                    When                What  
'' ----------            -----------           -------
'' Sethupathi                                  Initial
''
'' Anupriya               02-NOV-2015           Added Page Unload Event and Filter Changes
''
'' Malathy                20-Jun-2016           Revisit
''
'' Vijayalakshmi          21-Jun-2016           Added new column Editable Flag,to allow edit or not. 
''
'' Nandhinidevi           30-Nov-2016           Added a description column and make it as an Link button also Remove the white spaces.
''
'' Nandhinidevi           12-Dec-2016           Add and edit the Description column by using Link Buttton.
'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_RMICode
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_RMICodeEdit As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim desc As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPageAddons.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsRMICode.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsRMIIneCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsBenCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
    End Sub

    Protected Sub rgRMICode_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRMICode.ItemCommand
        Dim cbEditableFlag As CheckBox = DirectCast(e.Item.FindControl("cbEditableFlag"), CheckBox)
        Dim cbActiveFlag As CheckBox = DirectCast(e.Item.FindControl("cbActiveFlag"), CheckBox)

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_RMICodeEdit = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMI_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_RMICodeEdit = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgRMICode.AllowFilteringByColumn = False
            ClearFilterExpression(rgRMICode)
            rgRMICode.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            'rtbdescriptioncomm.Enabled = True
            rgRMICode.ClientSettings.Selecting.AllowRowSelect = False
            rgRMICode.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRMICode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            'rtbdescriptioncomm.Enabled = False
            rgRMICode.ClientSettings.Selecting.AllowRowSelect = True
            rgRMICode.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim query As String = "SELECT TRIM(convert(:P_RMI_DESC,'US7ASCII')) FROM DUAL "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_RMI_DESC", OracleType.VarChar).Value = TryCast(e.Item.FindControl("rtbhiddenDescription"), RadTextBox).Text
                desc = cmd.ExecuteScalar.ToString()

            Catch ex As Exception
                ramRMICode.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If e.CommandName = "PerformInsert" Then
            edsRMICode.InsertParameters("DESCRIPTION").DefaultValue = desc
            edsRMICode.InsertParameters("EDITABLE_FLAG").DefaultValue = IIf(cbEditableFlag.Checked, "Y", "N")
            edsRMICode.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(cbActiveFlag.Checked, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsRMICode.UpdateParameters("DESCRIPTION").DefaultValue = desc
            edsRMICode.UpdateParameters("EDITABLE_FLAG").DefaultValue = IIf(cbEditableFlag.Checked, "Y", "N")
            edsRMICode.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(cbActiveFlag.Checked, "Y", "N")
        End If

        If e.CommandName = "RowClick" Then
            'rtbdescriptioncomm.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DESCRIPTION").ToString
        End If

        If e.CommandName = "Edit" Then
            ' rtbdescriptioncomm.Text = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DESCRIPTION").ToString
        ElseIf e.CommandName = "InitInsert" Then
            'rtbdescriptioncomm.Text = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgRMICode.AllowFilteringByColumn = True
            ClearFilterExpression(rgRMICode)
            rgRMICode.Rebind()
            TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRMICode.AllowFilteringByColumn = False
            rgRMICode.Rebind()
            TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRMICode)
        End If
    End Sub

    Protected Sub rgRMICode_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRMICode.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgRMICode.EditIndexes.Count > 0 Or rgRMICode.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("RMICodeEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("RMICodeDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkRMICode"), LinkButton)
                lnkAddBtn.Text = "Edit RMI Code : " + DataBinder.Eval(e.Item.DataItem, "RMI_CODE").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkRMICode"), LinkButton)
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TryCast(dataItem.FindControl("lnkdescriptioncomm"), LinkButton) IsNot Nothing Then
                TryCast(dataItem.FindControl("lnkdescriptioncomm"), LinkButton).OnClientClick = String.Format("return lnkdescriptioncomm_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            End If
            If TryCast(dataItem.FindControl("lnkdescriptionEdit"), LinkButton) IsNot Nothing Then
                TryCast(dataItem.FindControl("lnkdescriptionEdit"), LinkButton).OnClientClick = String.Format("return lnkdescriptionEdit_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            End If

        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRMICode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("ACTIVE_FLAG").FindControl("cbActiveFlag"), CheckBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRMICode.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("ACTIVE_FLAG").FindControl("cbActiveFlag"), CheckBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgRMICode_PreRender(sender As Object, e As System.EventArgs) Handles rgRMICode.PreRender

        If l_RMICodeEdit = "" Then
            If rgRMICode.Items.Count > 0 And rgRMICode.EditIndexes.Count = 0 And Not rgRMICode.MasterTableView.IsItemInserted And rgRMICode.SelectedIndexes.Count = 0 Then
                rgRMICode.Items(0).Selected = True
                rgRMICode.SelectedIndexes.Add(0)
                rgRMICode.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRMICode.MasterTableView.FindItemByKeyValue("RMI_ID", Convert.ToInt32(l_RMICodeEdit)) IsNot Nothing Then
                rgRMICode.MasterTableView.FindItemByKeyValue("RMI_ID", Convert.ToInt32(l_RMICodeEdit)).Selected = True
                rgRMICode.MasterTableView.FindItemByKeyValue("RMI_ID", Convert.ToInt32(l_RMICodeEdit)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgRMICode.EditIndexes.Count = 1 Or rgRMICode.MasterTableView.IsItemInserted Then
            rgRMICode.ClientSettings.Selecting.AllowRowSelect = False
            rgRMICode.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgRMICode.Items.Count = 0 Then
            '  rtbdescriptioncomm.Text = ""
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgRMICode.AllowFilteringByColumn Then
                TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgRMICode.AllowFilteringByColumn Then
                TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgRMICode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgRMICode_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRMICode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgRMICode_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRMICode.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRMICode_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRMICode.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsRMICode_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRMICode.Inserted
        If e.Exception Is Nothing Then
            l_RMICodeEdit = TryCast(e.Entity, ClaimCodeModel.REQUEST_MORE_INFO_CODES).RMI_ID
        End If
    End Sub

    Protected Sub edsRMICode_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRMICode.Selecting
        If rgRMICode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRMICode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsRMICode_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRMICode.Updated
        If e.Exception Is Nothing Then
            l_RMICodeEdit = TryCast(e.Entity, ClaimCodeModel.REQUEST_MORE_INFO_CODES).RMI_ID
        End If
    End Sub

    Protected Sub edsPageAddons_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPageAddons.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.RMI_ID=" & If(rgRMICode.SelectedValue Is Nothing, "0", rgRMICode.SelectedValue)
    End Sub

    Protected Sub btnAddon_Click(sender As Object, e As System.EventArgs) Handles btnAddon.Click
        rgAddonPage.Rebind()
        rwAddonPages.VisibleOnPageLoad = True
    End Sub

    Protected Sub rgAddonPage_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAddonPage.ItemCommand
        If e.CommandName = "InitInsert" Then
            edsPageAddons.InsertParameters("RMI_ID").DefaultValue = rgRMICode.MasterTableView.Items.Item(rgRMICode.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("RMI_ID").ToString
        End If
    End Sub

    Protected Sub rgAddonPage_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAddonPage.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DelCmdClmn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Seq - {0}?');", TryCast(dataItem.FindControl("lblSeq"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgAddonPage_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAddonPage.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAddonPage_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAddonPage.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAddonPage_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAddonPage.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgRMICode.MasterTableView.GetColumn("RMI_CODE").CurrentFilterValue = "" Then
            rgRMICode.MasterTableView.GetColumn("RMI_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRMICode.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterValue = "" Then
            rgRMICode.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRMICode.MasterTableView.GetColumn("BENEFIT_CODES.BEN_CODE").CurrentFilterValue = "" Then
            rgRMICode.MasterTableView.GetColumn("BENEFIT_CODES.BEN_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgRMICode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRMICode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

