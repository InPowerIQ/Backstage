''=================================================================================
'' Purpose :  To add Type Of Services 

'' Who               When           What
''--------           ---------      -----------------------------------------------
''Santhi             15-Oct-14      Initial
''
''Anupriya           06-Oct-2015     Model Name = AdmClaimCodeModel
''
''Santhi             02-Nov-2015     Changed Fliter functionalities and set Row selection
''
''Palani R           10-Jun-2016     Revisit.
''=================================================================================
' Grid Used
' 1.  rgTOS  - EntityDataSource - edsTypeOfServices
''=================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_TypeOfService
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_TosID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsTypeOfServices.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub rgTOS_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTOS.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_TosID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TOS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_TosID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgTOS.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgTOS.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgTOS.AllowFilteringByColumn = True
            ClearFilterExpression(rgTOS)
            rgTOS.Rebind()
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgTOS.AllowFilteringByColumn = False
            rgTOS.Rebind()
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTOS)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgTOS)
            rgTOS.AllowFilteringByColumn = False
            rgTOS.Rebind()
        End If
    End Sub

    Protected Sub rgTOS_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgTOS.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgTOS.EditIndexes.Count > 0 Or rgTOS.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("TOSEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("TOSDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Edit Type of Service : " + DataBinder.Eval(e.Item.DataItem, "TOS_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Add Type of Service"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTOS.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgTOS.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgTOS_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTOS.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsTypeOfServices_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTypeOfServices.Inserted
        If e.Exception Is Nothing Then
            l_TosID = TryCast(e.Entity, AdmClaimCodeModel.TYPE_OF_SERVICES).TOS_ID
        End If
    End Sub

    Protected Sub edsTypeOfServices_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTypeOfServices.Inserting
        Dim l_TOS = TryCast(e.Entity, AdmClaimCodeModel.TYPE_OF_SERVICES)
        If l_TOS IsNot Nothing Then
            l_TOS.TOS_CODE = l_TOS.TOS_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgTOS_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTOS.ItemInserted
       If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsTypeOfServices_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTypeOfServices.Selecting
        If rgTOS.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgTOS, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsTypeOfServices_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTypeOfServices.Updated
        If e.Exception Is Nothing Then
            l_TosID = TryCast(e.Entity, AdmClaimCodeModel.TYPE_OF_SERVICES).TOS_ID
        End If
    End Sub

    Protected Sub edsTypeOfServices_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsTypeOfServices.Updating
        Dim l_TOS = TryCast(e.Entity, AdmClaimCodeModel.TYPE_OF_SERVICES)
        If l_TOS IsNot Nothing Then
            l_TOS.TOS_CODE = l_TOS.TOS_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgTOS_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgTOS.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgTOS.MasterTableView.GetColumn("TOS_CODE").CurrentFilterValue = "" Then
            rgTOS.MasterTableView.GetColumn("TOS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgTOS.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgTOS.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgTOS_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgTOS.PreRender
        If l_TosID = "" Then
            If rgTOS.MasterTableView.Items.Count <> 0 And rgTOS.MasterTableView.IsItemInserted <> True Then
                If rgTOS.SelectedIndexes.Count = 0 And rgTOS.EditIndexes.Count = 0 Then
                    rgTOS.SelectedIndexes.Add(0)
                    rgTOS.MasterTableView.Items(0).Selected = True
                    rgTOS.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgTOS.MasterTableView.FindItemByKeyValue("TOS_ID", Convert.ToInt32(l_TosID)) IsNot Nothing Then
                rgTOS.MasterTableView.FindItemByKeyValue("TOS_ID", Convert.ToInt32(l_TosID)).Selected = True
            End If
        End If

        If rgTOS.AllowFilteringByColumn Then
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgTOS.AllowFilteringByColumn Then
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTOS.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Gridfiltercolumn As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Gridfiltercolumn Is GridTemplateColumn Then
                Dim GridfilterTmpcolumn As GridTemplateColumn = TryCast(Gridfiltercolumn, GridTemplateColumn)
                GridfilterTmpcolumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
