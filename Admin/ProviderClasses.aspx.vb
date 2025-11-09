'========================================================================
''Purpose : To add Provider Classes 

''Who             When           What
''--------        -------        ----------------------
''Shahithya       29-Sep-14      Initial   
''
'' Vigneshwari    06-Oct-2015    Change the Entity AdminModel to AdmPartiesModel
''
''Saranya. A      13-Jun-2016    Revisit
''=======================================================================
' Grid Used
' 1. rgProviderClasses  - EntityDataSource - edsProviderClasses
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ProviderClasses
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ProvClass As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsProviderClasses.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmPartiesModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderClassescol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderClassescol Is GridTemplateColumn Then
                Dim ProviderClassesClmn As GridTemplateColumn = TryCast(ProviderClassescol, GridTemplateColumn)
                ProviderClassesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgProviderClasses_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProviderClasses.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ProvClass = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRV_CLS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ProvClass = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgProviderClasses.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgProviderClasses.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgProviderClasses.AllowFilteringByColumn = False
            ClearFilterExpression(rgProviderClasses)
            rgProviderClasses.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgProviderClasses.AllowFilteringByColumn = True
            ClearFilterExpression(rgProviderClasses)
            rgProviderClasses.Rebind()
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgProviderClasses.AllowFilteringByColumn = False
            rgProviderClasses.Rebind()
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgProviderClasses)
        End If
    End Sub

    Protected Sub rgProviderClasses_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProviderClasses.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("ProvClassesEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgProviderClasses.EditIndexes.Count > 0 Or rgProviderClasses.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PrvdClassesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Provider Class : " + DataBinder.Eval(e.Item.DataItem, "PRV_CLS_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProviderClasses.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPrvClCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProviderClasses.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPrvClCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgProviderClasses_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProviderClasses.ItemInserted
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

    Protected Sub rgProviderClasses_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProviderClasses.ItemUpdated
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

    Protected Sub rgProviderClasses_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProviderClasses.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgProviderClasses.MasterTableView.GetColumn("PRV_CLS_CODE").CurrentFilterValue = "" Then
            rgProviderClasses.MasterTableView.GetColumn("PRV_CLS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgProviderClasses.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgProviderClasses.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsProviderClasses_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProviderClasses.Inserted
        If e.Exception Is Nothing Then
            l_ProvClass = TryCast(e.Entity, AdmPartiesModel.PROVIDER_CLASSES).PRV_CLS_ID
        End If
    End Sub

    Protected Sub edsProviderClasses_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProviderClasses.Selecting
        If rgProviderClasses.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgProviderClasses, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsProviderClasses_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProviderClasses.Updated
        If e.Exception Is Nothing Then
            l_ProvClass = TryCast(e.Entity, AdmPartiesModel.PROVIDER_CLASSES).PRV_CLS_ID
        End If
    End Sub

    Protected Sub rgProviderClasses_PreRender(sender As Object, e As System.EventArgs) Handles rgProviderClasses.PreRender
        If l_ProvClass = "" Then
            If rgProviderClasses.MasterTableView.Items.Count <> 0 And rgProviderClasses.MasterTableView.IsItemInserted <> True Then
                If rgProviderClasses.SelectedIndexes.Count = 0 And rgProviderClasses.EditIndexes.Count = 0 Then
                    rgProviderClasses.SelectedIndexes.Add(0)
                    rgProviderClasses.MasterTableView.Items(0).Selected = True
                    rgProviderClasses.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgProviderClasses.MasterTableView.FindItemByKeyValue("PRV_CLS_ID", Convert.ToInt32(l_ProvClass)) IsNot Nothing Then
                rgProviderClasses.MasterTableView.FindItemByKeyValue("PRV_CLS_ID", Convert.ToInt32(l_ProvClass)).Selected = True
            End If
        End If

        If rgProviderClasses.AllowFilteringByColumn Then
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgProviderClasses.AllowFilteringByColumn Then
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgProviderClasses.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
