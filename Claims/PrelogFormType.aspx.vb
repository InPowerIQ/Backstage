'========================================================================
' Purpose : Prelog Form Type Authorization
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
'' Malathy          20-Mar-15      Initial 
''   
''Nandhinidevi      13-sep-2016    Added Stylesheet
''
'' KKSri            23-Apr-2019     Added MEDVIV Claim Type
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data


Partial Class Claims_PrelogFormType
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_PftId As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPreloggerFormTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimsImageModel")
        edsClaimFormTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimsImageModel")
        sdsOrgUsers.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        hfRowSelect.Value = ""
    End Sub

    Protected Sub rgFormType_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFormType.ItemCommand
        If e.CommandName = "RowClick" Then
            rgPreloggerFormTypes.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgFormType.AllowFilteringByColumn = True
            ClearFilterExpression(rgFormType)
            rgFormType.Rebind()
            TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFormType.AllowFilteringByColumn = False
            rgFormType.Rebind()
            TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFormType)
        End If
    End Sub

    Protected Sub rgFormType_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFormType.ItemDataBound
        If rgFormType.MasterTableView.Items.Count <> 0 Then
            If rgFormType.SelectedIndexes.Count = 0 Then
                rgFormType.SelectedIndexes.Add(0)
                rgFormType.MasterTableView.Items(0).Selected = True
                e.Item.FireCommandEvent("RowClick", "")
            End If
        End If
    End Sub

    Protected Sub rgFormType_PreRender(sender As Object, e As System.EventArgs) Handles rgFormType.PreRender
        If rgFormType.MasterTableView.Items.Count = 0 Then
            rgPreloggerFormTypes.Rebind()
        End If

        'To Hide/Show filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgFormType.AllowFilteringByColumn Then
                TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgFormType.AllowFilteringByColumn Then
                TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgFormType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgPreloggerFormTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPreloggerFormTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                l_PftId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PFT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PftId = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgPreloggerFormTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgPreloggerFormTypes)
            rgPreloggerFormTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "yes"
            rgPreloggerFormTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPreloggerFormTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgPreloggerFormTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "PerformInsert" Then
            edsPreloggerFormTypes.InsertParameters("ORG_USR_ID").DefaultValue = TryCast(e.Item.FindControl("rcbOrgUsers"), RadComboBox).SelectedValue
        End If

        'To hide & show Filter
        Dim cmdItem As GridCommandItem = DirectCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgPreloggerFormTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgPreloggerFormTypes)
            rgPreloggerFormTypes.Rebind()
            TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPreloggerFormTypes.AllowFilteringByColumn = False
            rgPreloggerFormTypes.Rebind()
            TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPreloggerFormTypes)
        End If
    End Sub

    Protected Sub rgPreloggerFormTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPreloggerFormTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgPreloggerFormTypes.EditIndexes.Count > 0 Or rgPreloggerFormTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("PreloggerFormTypesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("Deletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPrelogger"), LinkButton)
                lnkinsBtn.Text = "Edit Prelogger: " + DataBinder.Eval(e.Item.DataItem, "ORGANIZATION_USERS.USERNAME").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            'hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddPrelogger"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPreloggerFormTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbOrgUsers As RadComboBox = TryCast(edititem("username").FindControl("rcbOrgUsers"), RadComboBox)
                    rcbOrgUsers.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPreloggerFormTypes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rdpEffDate As RadDatePicker = TryCast(edititem("EFFECTIVE_DATE").FindControl("rdpEffDate"), RadDatePicker)
                    rdpEffDate.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgPreloggerFormTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPreloggerFormTypes.PreRender

        If l_PftId = "" Then
            If rgPreloggerFormTypes.Items.Count > 0 And rgPreloggerFormTypes.EditIndexes.Count = 0 And Not rgPreloggerFormTypes.MasterTableView.IsItemInserted And rgPreloggerFormTypes.SelectedIndexes.Count = 0 Then
                rgPreloggerFormTypes.Items(0).Selected = True
                rgPreloggerFormTypes.SelectedIndexes.Add(0)
                rgPreloggerFormTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPreloggerFormTypes.MasterTableView.FindItemByKeyValue("PFT_ID", Convert.ToInt32(l_PftId)) IsNot Nothing Then
                rgPreloggerFormTypes.MasterTableView.FindItemByKeyValue("PFT_ID", Convert.ToInt32(l_PftId)).Selected = True
                rgPreloggerFormTypes.MasterTableView.FindItemByKeyValue("PFT_ID", Convert.ToInt32(l_PftId)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPreloggerFormTypes.EditIndexes.Count = 1 Or rgPreloggerFormTypes.MasterTableView.IsItemInserted Then
            rgPreloggerFormTypes.ClientSettings.Selecting.AllowRowSelect = False
        End If

        'To Hide/Show filter
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPreloggerFormTypes.AllowFilteringByColumn Then
                TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPreloggerFormTypes.AllowFilteringByColumn Then
                TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPreloggerFormTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsPreloggerFormTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPreloggerFormTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPreloggerFormTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPreloggerFormTypes, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.FRM_TYP_ID=" & If(rgFormType.SelectedValue Is Nothing, "0", rgFormType.SelectedValue)
    End Sub

    Protected Sub edsClaimFormTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClaimFormTypes.Selecting
        If rgFormType.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFormType, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub rgPreloggerFormTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPreloggerFormTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPreloggerFormTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPreloggerFormTypes.ItemInserted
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

    Protected Sub rgPreloggerFormTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPreloggerFormTypes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
   
    Protected Sub edsPreloggerFormTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreloggerFormTypes.Inserted
        If e.Exception Is Nothing Then
            l_PftId = TryCast(e.Entity, ClaimsImageModel.PRELOGGER_FORM_TYPES).PFT_ID
        End If
    End Sub

    Protected Sub edsPreloggerFormTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreloggerFormTypes.Updated
        If e.Exception Is Nothing Then
            l_PftId = TryCast(e.Entity, ClaimsImageModel.PRELOGGER_FORM_TYPES).PFT_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgFormType.MasterTableView.GetColumn("FRM_TYP_CODE").CurrentFilterValue = "" Then
            rgFormType.MasterTableView.GetColumn("FRM_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgFormType.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgFormType.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPreloggerFormTypes.MasterTableView.GetColumn("USERNAME").CurrentFilterValue = "" Then
            rgPreloggerFormTypes.MasterTableView.GetColumn("USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPreloggerFormTypes.MasterTableView.GetColumn("LAST_NAME").CurrentFilterValue = "" Then
            rgPreloggerFormTypes.MasterTableView.GetColumn("LAST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPreloggerFormTypes.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterValue = "" Then
            rgPreloggerFormTypes.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgPreloggerFormTypes.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgPreloggerFormTypes.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgPreloggerFormTypes.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgPreloggerFormTypes.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PrelogCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PrelogCol Is GridTemplateColumn Then
                Dim PrelogClmn As GridTemplateColumn = TryCast(PrelogCol, GridTemplateColumn)
                PrelogClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
