
'========================================================================
''Purpose : To add Systemwide Variables

''Who                       When           What
''--------                  -------        ----------------------
''Shahithya                 22-Aug-14      Initial  
'' Shahithya                06-Oct-2015    Model Name = GeneralModel
''
''Saravanan Thangaraj       02-Nov-2015     implemented Show filter and Filter insensitive Implemented
''Vignesh                   12-Sep-2016    Added Stylesheet Link.
''
'' K.K.Premkumar            12-Dec-2016     Revisit
''=======================================================================
' Grid Used
' 1. rgGblVariables  - EntityDataSource - edsGlobalVariables
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_SystemwideVariables
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_SysWideVar As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsGlobalVariables.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
    End Sub

    Protected Sub rgGblVariables_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGblVariables.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_SysWideVar = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_SysWideVar = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgGblVariables.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgGblVariables.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgGblVariables.AllowFilteringByColumn = False
            ClearFilter(rgGblVariables)
            rgGblVariables.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgGblVariables.AllowFilteringByColumn = True
            rgGblVariables.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGblVariables.AllowFilteringByColumn = False
            ClearFilter(rgGblVariables)
            rgGblVariables.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgGblVariables)
        End If
    End Sub

    Protected Sub rgGblVariables_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGblVariables.ItemDataBound
      
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgGblVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgGblVariables.EditIndexes.Count > 0 Or rgGblVariables.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Systemwide Variable : " + DataBinder.Eval(e.Item.DataItem, "GV_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGblVariables.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbGblVblCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGblVariables.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbGblVblCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsGlobalVariables_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_GblVariables = TryCast(e.Entity, GeneralModel.GLOBAL_VARIABLES)
        If l_GblVariables IsNot Nothing Then
            l_GblVariables.GV_CODE = l_GblVariables.GV_CODE.Trim
        End If
    End Sub

    Protected Sub rgGblVariables_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGblVariables.ItemInserted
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

    Protected Sub rgGblVariables_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGblVariables.ItemUpdated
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

    Protected Sub rgGblVariables_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGblVariables.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgGblVariables.MasterTableView.GetColumn("GV_CODE").CurrentFilterValue = "" Then
            rgGblVariables.MasterTableView.GetColumn("GV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGblVariables.MasterTableView.GetColumn("VALUE").CurrentFilterValue = "" Then
            rgGblVariables.MasterTableView.GetColumn("VALUE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGblVariables.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgGblVariables.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsGlobalVariables_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGlobalVariables.Inserted
        If e.Exception Is Nothing Then
            l_SysWideVar = TryCast(e.Entity, GeneralModel.GLOBAL_VARIABLES).GV_ID
        End If
    End Sub

    Protected Sub edsGlobalVariables_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGlobalVariables.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgGblVariables.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgGblVariables, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub edsGlobalVariables_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGlobalVariables.Updated
        If e.Exception Is Nothing Then
            l_SysWideVar = TryCast(e.Entity, GeneralModel.GLOBAL_VARIABLES).GV_ID
        End If
    End Sub

    Protected Sub rgGblVariables_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGblVariables.PreRender
        If l_SysWideVar = "" Then
            If rgGblVariables.MasterTableView.Items.Count <> 0 And rgGblVariables.MasterTableView.IsItemInserted <> True Then
                If rgGblVariables.SelectedIndexes.Count = 0 And rgGblVariables.EditIndexes.Count = 0 Then
                    rgGblVariables.SelectedIndexes.Add(0)
                    rgGblVariables.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgGblVariables.MasterTableView.FindItemByKeyValue("GV_ID", Convert.ToInt32(l_SysWideVar)) IsNot Nothing Then
                rgGblVariables.MasterTableView.FindItemByKeyValue("GV_ID", Convert.ToInt32(l_SysWideVar)).Selected = True
            End If
        End If

        If rgGblVariables.AllowFilteringByColumn Then
            TryCast(rgGblVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGblVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgGblVariables.AllowFilteringByColumn Then
            TryCast(rgGblVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGblVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGblVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
