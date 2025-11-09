''================================================================================================================================
' Purpose : To add Value Codes.

' Who             When           What
''--------        -------        -------
''Siddharth       16-oct-14      Intial

'  Yogesh        10-Oct-2015    Changed the entity container name.
''
'' Santhi        02-Nov-2015    Changed Filter functionalities.
'' Ramsekar.K    14-Jun-2016    Revisit Page.    
''================================================================================================================================
' Grid used
' 1. rgValueCodes - EntityDataSource - edsValueCodes

''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ValueCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ValKey As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsValueCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Protected Sub rgValueCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgValueCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ValKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("VAL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ValKey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgValueCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgValueCodes)
            rgValueCodes.Rebind()
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgValueCodes.AllowFilteringByColumn = False
            rgValueCodes.Rebind()
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgValueCodes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgValueCodes)
            rgValueCodes.AllowFilteringByColumn = False
            rgValueCodes.Rebind()
        End If
    End Sub

    Protected Sub rgValueCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgValueCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgValueCodes.EditIndexes.Count > 0 Or rgValueCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("ValueEditColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("ValueDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Value Code : " + DataBinder.Eval(e.Item.DataItem, "VAL_CODE").ToString
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            'Hide edit and delete and add buttons
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If
      
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgValueCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("VAL_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgValueCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("VAL_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgValueCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgValueCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgValueCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgValueCodes.ItemInserted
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

    Protected Sub rgValueCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgValueCodes.ItemUpdated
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

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgValueCodes.MasterTableView.GetColumn("VAL_CODE").CurrentFilterValue = "" Then
            rgValueCodes.MasterTableView.GetColumn("VAL_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgValueCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgValueCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsValueCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsValueCodes.Inserted
        If e.Exception Is Nothing Then
            ValKey = TryCast(e.Entity, AdmClaimCodeModel.VALUE_CODES).VAL_ID
        End If
    End Sub

    Protected Sub edsValueCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsValueCodes.Selecting
        If rgValueCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgValueCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsValueCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsValueCodes.Updated
        If e.Exception Is Nothing Then
            ValKey = TryCast(e.Entity, AdmClaimCodeModel.VALUE_CODES).VAL_ID
        End If
    End Sub

    Protected Sub rgValueCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgValueCodes.PreRender
        If ValKey = "" Then
            If rgValueCodes.Items.Count > 0 And rgValueCodes.EditIndexes.Count = 0 And Not rgValueCodes.MasterTableView.IsItemInserted And rgValueCodes.SelectedIndexes.Count = 0 Then
                rgValueCodes.SelectedIndexes.Add(0)
                rgValueCodes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgValueCodes.MasterTableView.FindItemByKeyValue("VAL_ID", Convert.ToInt32(ValKey)) IsNot Nothing Then
                rgValueCodes.MasterTableView.FindItemByKeyValue("VAL_ID", Convert.ToInt32(ValKey)).Selected = True
            End If
        End If

        If rgValueCodes.EditIndexes.Count = 1 Or rgValueCodes.MasterTableView.IsItemInserted Then
            rgValueCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgValueCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgValueCodes.AllowFilteringByColumn Then
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgValueCodes.AllowFilteringByColumn Then
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgValueCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ValCodeCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ValCodeCol Is GridTemplateColumn Then
                Dim ValCodeClmn As GridTemplateColumn = TryCast(ValCodeCol, GridTemplateColumn)
                ValCodeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
