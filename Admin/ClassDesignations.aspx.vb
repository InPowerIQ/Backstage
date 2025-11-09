'========================================================================
''Purpose : To add Class Designations 

''Who             When           What
''--------        -------        ----------------------
''Santhi          3-Nov-14      Initial   
''Sethupathi A    05-oct-2015     AdminFlexModel   
''
''Santhi          02-Nov-2015     Changed Fliter functionalities and set Row selection
''
''Anaclet S       08-July-2019    Added common style sheet
''=======================================================================
' Grid Used
' 1.  rgClsDesig  - EntityDataSource - edsClassDesignations
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_ClassDesignations
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ClsDsg As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClassDesignations.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
    End Sub

    Protected Sub rgClsDesig_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClsDesig.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ClsDsg = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLS_DES_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ClsDsg = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgClsDesig.ClientSettings.Selecting.AllowRowSelect = False
            rgClsDesig.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgClsDesig.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgClsDesig.AllowFilteringByColumn = True
            ClearFilterExpression(rgClsDesig)
            rgClsDesig.Rebind()
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClsDesig.AllowFilteringByColumn = False
            rgClsDesig.Rebind()
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClsDesig)
        End If
    End Sub

    Protected Sub rgClsDesig_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClsDesig.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgClsDesig.EditIndexes.Count > 0 Or rgClsDesig.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ClsDesigEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ClsDesigDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Edit Class Designation : " + DataBinder.Eval(e.Item.DataItem, "CLS_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Add Class Designation"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgClsDesig.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClsDesig.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPlanTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClsDesig.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsClassDesignations_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClassDesignations.Inserted
        If e.Exception Is Nothing Then
            l_ClsDsg = DirectCast(e.Entity, AdminFlexModel.CLASS_DESIGNATIONS).CLS_DES_ID
        End If
    End Sub

    Protected Sub edsClassDesignations_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClassDesignations.Inserting
        Dim l_ClsDesig = TryCast(e.Entity, AdminFlexModel.CLASS_DESIGNATIONS)
        If l_ClsDesig IsNot Nothing Then
            l_ClsDesig.CLS_CODE = l_ClsDesig.CLS_CODE.Trim
        End If
    End Sub

    Protected Sub rgPlanTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClsDesig.ItemInserted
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

    Protected Sub edsClassDesignations_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClassDesignations.Selecting
        If rgClsDesig.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgClsDesig, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsClassDesignations_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClassDesignations.Updated
        If e.Exception Is Nothing Then
            l_ClsDsg = DirectCast(e.Entity, AdminFlexModel.CLASS_DESIGNATIONS).CLS_DES_ID
        End If
    End Sub

    Protected Sub edsClassDesignations_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClassDesignations.Updating
        Dim l_ClsDesig = TryCast(e.Entity, AdminFlexModel.CLASS_DESIGNATIONS)
        If l_ClsDesig IsNot Nothing Then
            l_ClsDesig.CLS_CODE = l_ClsDesig.CLS_CODE.Trim
        End If
    End Sub

    Protected Sub rgPlanTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClsDesig.ItemUpdated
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
        rgClsDesig.MasterTableView.GetColumn("CLS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgClsDesig.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgClsDesig_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClsDesig.PreRender
        If l_ClsDsg = "" Then
            If rgClsDesig.MasterTableView.Items.Count <> 0 And rgClsDesig.MasterTableView.IsItemInserted <> True Then
                If rgClsDesig.SelectedIndexes.Count = 0 And rgClsDesig.EditIndexes.Count = 0 Then
                    rgClsDesig.SelectedIndexes.Add(0)
                    rgClsDesig.MasterTableView.Items(0).Selected = True
                    rgClsDesig.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgClsDesig.MasterTableView.FindItemByKeyValue("CLS_DES_ID", Convert.ToInt32(l_ClsDsg)) IsNot Nothing Then
                rgClsDesig.MasterTableView.FindItemByKeyValue("CLS_DES_ID", Convert.ToInt32(l_ClsDsg)).Selected = True
            End If
        End If

        If rgClsDesig.AllowFilteringByColumn Then
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClsDesig.AllowFilteringByColumn Then
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClsDesig.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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
