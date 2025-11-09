''================================================================================================================================
' Purpose : To add Tooth Codes.

' Who             When           What
''--------        -------        -------
''Siddharth       16-oct-14      Intial
'  Yogesh        10-Oct-2015    Changed the entity container name.
''
''Saranya. A      13-Jun-2016    Revisit
''================================================================================================================================
' Grid used
' 1. rgToothcodes - EntityDataSource - edsToothCodes

''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ToothCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ToothCode As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsToothCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ToothCodescol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ToothCodescol Is GridTemplateColumn Then
                Dim ToothCodesClmn As GridTemplateColumn = TryCast(ToothCodescol, GridTemplateColumn)
                ToothCodesClmn.CurrentFilterValue = String.Empty
            End If
        Next

      
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgToothcodes.MasterTableView.GetColumn("TOH_CODE").CurrentFilterValue = "" Then
            rgToothcodes.MasterTableView.GetColumn("TOH_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgToothcodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgToothcodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgToothcodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgToothcodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ToothCode = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TOH_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ToothCode = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgToothcodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgToothcodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgToothcodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgToothcodes)
            rgToothcodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgToothcodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgToothcodes)
            rgToothcodes.Rebind()
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgToothcodes.AllowFilteringByColumn = False
            rgToothcodes.Rebind()
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgToothcodes)
        End If
    End Sub

    Protected Sub rgContactTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgToothcodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgToothcodes.EditIndexes.Count > 0 Or rgToothcodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ToothEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ToothDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Tooth Code : " + DataBinder.Eval(e.Item.DataItem, "TOH_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgToothcodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("TOH_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgToothcodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("TOH_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgContactTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgToothcodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgToothcodes.ItemInserted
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

    Protected Sub rgContactTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgToothcodes.ItemUpdated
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

    Protected Sub edsToothCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsToothCodes.Inserted
        If e.Exception Is Nothing Then
            l_ToothCode = TryCast(e.Entity, AdmClaimCodeModel.TOOTH_CODES).TOH_ID
        End If
    End Sub

    Protected Sub edsToothCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsToothCodes.Selecting
        If rgToothcodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgToothcodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsToothCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsToothCodes.Updated
        If e.Exception Is Nothing Then
            l_ToothCode = TryCast(e.Entity, AdmClaimCodeModel.TOOTH_CODES).TOH_ID
        End If
    End Sub

    Protected Sub rgToothcodes_PreRender(sender As Object, e As System.EventArgs) Handles rgToothcodes.PreRender
        If l_ToothCode = "" Then
            If rgToothcodes.MasterTableView.Items.Count <> 0 And rgToothcodes.MasterTableView.IsItemInserted <> True Then
                If rgToothcodes.SelectedIndexes.Count = 0 And rgToothcodes.EditIndexes.Count = 0 Then
                    rgToothcodes.SelectedIndexes.Add(0)
                    rgToothcodes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgToothcodes.MasterTableView.FindItemByKeyValue("TOH_ID", Convert.ToInt32(l_ToothCode)) IsNot Nothing Then
                rgToothcodes.MasterTableView.FindItemByKeyValue("TOH_ID", Convert.ToInt32(l_ToothCode)).Selected = True
            End If
        End If

        If rgToothcodes.AllowFilteringByColumn Then
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgToothcodes.AllowFilteringByColumn Then
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgToothcodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
End Class
