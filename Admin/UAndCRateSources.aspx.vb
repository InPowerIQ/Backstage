''============================================================
'' Purpose : To add u anc Source and its Modules
''============================================================
''============================================================
''  Who              when            What
'' ----             ------          ------
'' Anandhi.V                        Initial
'  Yogesh        10-Oct-2015        Changed the entity container name.
'' Revathy       02-Nov-2015        Changes for show,hide filters.
'' Ramsekar.K    15-Jun-2016        Revisit Page.    

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_UAndCRateSources
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim UandCLocKey As String
    Dim UCModuleKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsUCRateSources.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
        edsUcsModules.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub ClearFilterExpression(ByVal filtergrid As RadGrid)
        For Each UcRateFltrCoulmn As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf UcRateFltrCoulmn Is GridColumn Then
                Dim UcRateCoulmn As GridColumn = TryCast(UcRateFltrCoulmn, GridColumn)
                UcRateCoulmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgUCRateSources_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUCRateSources.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkAllowModification As CheckBox = DirectCast(e.Item.FindControl("chkAllowModification"), CheckBox)

            edsUCRateSources.InsertParameters("ALLOW_MODIFICATIONS").DefaultValue = IIf(chkAllowModification.Checked = True, "Y", "N")

            edsUCRateSources.UpdateParameters("ALLOW_MODIFICATIONS").DefaultValue = IIf(chkAllowModification.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                UandCLocKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("UCS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            UandCLocKey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgUCRateSources.AllowFilteringByColumn = True
            ClearFilterExpression(rgUCRateSources)
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).Text = "RemoveFilter"
            rgUCRateSources.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgUCRateSources.AllowFilteringByColumn = False
            rgUCRateSources.Rebind()
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).Text = "Show Filter"
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).Text = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgUCRateSources)
        End If

        If e.CommandName = "RowClick" Then
            rgUcsModules.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgUCRateSources)
            rgUCRateSources.AllowFilteringByColumn = False
            rgUCRateSources.Rebind()
        End If
    End Sub

    Protected Sub rgUCRateSources_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgUCRateSources.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgUCRateSources.EditIndexes.Count > 0 Or rgUCRateSources.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("UcsEditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("UcsDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit U and C Rate Source : " + DataBinder.Eval(e.Item.DataItem, "UCS_CODE").ToString
                DirectCast(cmdItem.FindControl("lnkUAndCShowFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkUAndCClrFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkUAndCClrFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkUAndCShowFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgUCRateSources.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("UCS_CODE").FindControl("rtbUcsCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgUCRateSources.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("UCS_CODE").FindControl("rtbUcsCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgUCRateSources_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgUCRateSources.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgUCRateSources_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgUCRateSources.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgUCRateSources_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgUCRateSources.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgUcsModules_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUcsModules.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                UCModuleKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("UCM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            UCModuleKey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgUcsModules.AllowFilteringByColumn = True
            ClearFilterExpression(rgUcsModules)
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).Text = "RemoveFilter"
            rgUcsModules.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgUcsModules.AllowFilteringByColumn = False
            ClearFilterExpression(rgUcsModules)
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).Text = "Show Filter"
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).Text = "ShowFilter"
            rgUcsModules.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgUcsModules)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgUcsModules)
            rgUcsModules.AllowFilteringByColumn = False
            rgUcsModules.Rebind()
        End If
    End Sub

    Protected Sub rgUcsModules_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgUcsModules.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgUcsModules.EditIndexes.Count > 0 Or rgUcsModules.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("UsModEditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("UcsModDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Module : " + DataBinder.Eval(e.Item.DataItem, "U_C_MODULE").ToString
                DirectCast(cmdItem.FindControl("lnkModShowFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkModCClrFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkModCClrFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkModShowFltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgUcsModules.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("U_C_MODULE").FindControl("rtbUCModule"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgUcsModules.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("U_C_MODULE").FindControl("rtbUCModule"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgUcsModules_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgUcsModules.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgUcsModules_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgUcsModules.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgUcsModules_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgUcsModules.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgUCRateSources_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUCRateSources.PreRender
        If UandCLocKey = "" Then
            If rgUCRateSources.MasterTableView.Items.Count <> 0 And rgUCRateSources.SelectedIndexes.Count = 0 And rgUCRateSources.EditIndexes.Count = 0 And rgUCRateSources.MasterTableView.IsItemInserted <> True Then
                rgUCRateSources.SelectedIndexes.Add(0)
                rgUCRateSources.MasterTableView.Items(0).Selected = True
                rgUCRateSources.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgUCRateSources.MasterTableView.FindItemByKeyValue("UCS_ID", Convert.ToInt32(UandCLocKey)) IsNot Nothing Then
                rgUCRateSources.MasterTableView.FindItemByKeyValue("UCS_ID", Convert.ToInt32(UandCLocKey)).Selected = True
            End If
        End If

        If rgUCRateSources.EditIndexes.Count = 1 Or rgUCRateSources.MasterTableView.IsItemInserted Then
            rgUCRateSources.ClientSettings.Selecting.AllowRowSelect = False
            rgUCRateSources.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgUCRateSources.ClientSettings.Selecting.AllowRowSelect = True
            rgUCRateSources.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgUCRateSources.MasterTableView.IsItemInserted Or rgUCRateSources.MasterTableView.Items.Count = 0 Then
            rgUcsModules.Rebind()
        End If

        If rgUCRateSources.AllowFilteringByColumn Then
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgUCRateSources.AllowFilteringByColumn Then
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCShowFltr"), LinkButton).Text = "Show Filter"
            TryCast(rgUCRateSources.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkUAndCClrFltr"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsUCRateSources_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsUCRateSources.Inserted
        If e.Exception Is Nothing Then
            UandCLocKey = DirectCast(e.Entity, AdmClaimCodeModel.U_C_SOURCES).UCS_ID
        End If
    End Sub

    Protected Sub edsUCRateSources_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsUCRateSources.Selecting
        If rgUCRateSources.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgUCRateSources, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsUCRateSources_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsUCRateSources.Updated
        If e.Exception Is Nothing Then
            UandCLocKey = DirectCast(e.Entity, AdmClaimCodeModel.U_C_SOURCES).UCS_ID
        End If
    End Sub

    Protected Sub rgUcsModules_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgUcsModules.PreRender
        If UCModuleKey = "" Then
            If rgUcsModules.MasterTableView.Items.Count > 0 And rgUcsModules.SelectedIndexes.Count = 0 And rgUcsModules.EditIndexes.Count = 0 And rgUcsModules.MasterTableView.IsItemInserted <> True Then
                If rgUcsModules.SelectedIndexes.Count = 0 Then
                    rgUcsModules.SelectedIndexes.Add(0)
                End If
            End If
        Else
            If rgUcsModules.MasterTableView.FindItemByKeyValue("UCM_ID", Convert.ToInt32(UCModuleKey)) IsNot Nothing Then
                rgUcsModules.MasterTableView.FindItemByKeyValue("UCM_ID", Convert.ToInt32(UCModuleKey)).Selected = True
            End If
        End If

        If rgUcsModules.EditIndexes.Count = 1 Or rgUcsModules.MasterTableView.IsItemInserted Then
            rgUcsModules.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgUcsModules.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgUcsModules.AllowFilteringByColumn Then
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgUcsModules.AllowFilteringByColumn Then
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModShowFltr"), LinkButton).Text = "Show Filter"
            TryCast(rgUcsModules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkModCClrFltr"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsUcsModules_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsUcsModules.Inserted
        If e.Exception Is Nothing Then
            UCModuleKey = DirectCast(e.Entity, AdmClaimCodeModel.U_C_MODULES).UCM_ID
        End If
    End Sub

    Protected Sub edsUcsModules_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsUcsModules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.UCS_ID =" & IIf(rgUCRateSources.SelectedValue Is Nothing, "0", rgUCRateSources.SelectedValue)

        If rgUcsModules.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgUcsModules, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsUcsModules_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsUcsModules.Updated
        If e.Exception Is Nothing Then
            UCModuleKey = DirectCast(e.Entity, AdmClaimCodeModel.U_C_MODULES).UCM_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgUCRateSources.MasterTableView.GetColumn("UCS_CODE").CurrentFilterValue = "" Then
            rgUCRateSources.MasterTableView.GetColumn("UCS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUCRateSources.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgUCRateSources.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUcsModules.MasterTableView.GetColumn("U_C_MODULE").CurrentFilterValue = "" Then
            rgUcsModules.MasterTableView.GetColumn("U_C_MODULE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUcsModules.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgUcsModules.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUcsModules.MasterTableView.GetColumn("CURRENT_VERSION").CurrentFilterValue = "" Then
            rgUcsModules.MasterTableView.GetColumn("CURRENT_VERSION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
