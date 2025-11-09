'========================================================================
''Purpose : To add Surface Codes 

''Who             When           What
''--------        -------        ----------------------
''Shahithya       16-Oct-14      Initial   

'  Yogesh        10-Oct-2015    Changed the entity container name.
''
''Saranya. A      13-Jun-2016    Revisit
''=======================================================================
' Grid Used
' 1. rgSurfCodes  - EntityDataSource - edsSurfaceCodes
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_SurfaceCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_SurfCde As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsSurfaceCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SurfaceCodescol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SurfaceCodescol Is GridTemplateColumn Then
                Dim SurfaceCodesClmn As GridTemplateColumn = TryCast(SurfaceCodescol, GridTemplateColumn)
                SurfaceCodesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgSurfCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSurfCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_SurfCde = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SUR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_SurfCde = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSurfCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSurfCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgSurfCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgSurfCodes)
            rgSurfCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgSurfCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgSurfCodes)
            rgSurfCodes.Rebind()
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSurfCodes.AllowFilteringByColumn = False
            rgSurfCodes.Rebind()
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSurfCodes)
        End If
    End Sub

    Protected Sub rgSurfCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgSurfCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("SurfaceCodesEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgSurfCodes.EditIndexes.Count > 0 Or rgSurfCodes.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("SurfaceCodesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Surface Code : " + DataBinder.Eval(e.Item.DataItem, "SUR_CODE").ToString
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSurfCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbSurCodes"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSurfCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbSurCodes"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgSurfCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSurfCodes.ItemInserted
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

    Protected Sub rgSurfCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSurfCodes.ItemUpdated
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

    Protected Sub rgSurfCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSurfCodes.ItemDeleted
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
        If rgSurfCodes.MasterTableView.GetColumn("SUR_CODE").CurrentFilterValue = "" Then
            rgSurfCodes.MasterTableView.GetColumn("SUR_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSurfCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgSurfCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsSurfaceCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSurfaceCodes.Inserted
        If e.Exception Is Nothing Then
            l_SurfCde = TryCast(e.Entity, AdmClaimCodeModel.SURFACE_CODES).SUR_ID
        End If
    End Sub

    Protected Sub edsSurfaceCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSurfaceCodes.Selecting
        If rgSurfCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgSurfCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSurfaceCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSurfaceCodes.Updated
        If e.Exception Is Nothing Then
            l_SurfCde = TryCast(e.Entity, AdmClaimCodeModel.SURFACE_CODES).SUR_ID
        End If
    End Sub

    Protected Sub rgSurfCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgSurfCodes.PreRender
        If l_SurfCde = "" Then
            If rgSurfCodes.MasterTableView.Items.Count <> 0 And rgSurfCodes.MasterTableView.IsItemInserted <> True Then
                If rgSurfCodes.SelectedIndexes.Count = 0 And rgSurfCodes.EditIndexes.Count = 0 Then
                    rgSurfCodes.SelectedIndexes.Add(0)
                    rgSurfCodes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgSurfCodes.MasterTableView.FindItemByKeyValue("SUR_ID", Convert.ToInt32(l_SurfCde)) IsNot Nothing Then
                rgSurfCodes.MasterTableView.FindItemByKeyValue("SUR_ID", Convert.ToInt32(l_SurfCde)).Selected = True
            End If
        End If


        If rgSurfCodes.AllowFilteringByColumn Then
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSurfCodes.AllowFilteringByColumn Then
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSurfCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class


