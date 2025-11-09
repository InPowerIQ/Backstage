'=====================================================================================
'' Purpose : To get Admin/Cycle Types

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            29-oct-2014           Initial
''  Sethupathi A         05-oct-2015           AdminFlexModel
''  Vijayalakshmi        02-Nov-2015           Added Page_Unload Event
''  Vijayalakshmi        02-Nov-2015           Added ShowFilter,HideFilter and case sensitive changes done in eds selecting event
''  Meena B              08-July-2019          Added Common StyleSheet 
'=====================================================================================
'' Grid Used
'' 1.rgCycleTypes  - EntityDataSource - edsCycleTypes
''
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_CycleTypes
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_CycleInsert As String = ""
    Dim l_CycleInsertCount As String = ""
    Dim l_CycleUpdate As String = ""
    Dim l_CycleUpdateCount As String = ""
    Dim Code As String = ""
    Dim cycleTypid As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsCycleTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminFlexModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgCycleTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCycleTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                cycleTypid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CYC_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            cycleTypid = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgCycleTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgCycleTypes)
            rgCycleTypes.Rebind()
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCycleTypes.AllowFilteringByColumn = False
            rgCycleTypes.Rebind()
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCycleTypes)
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

    Protected Sub rgCycleTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCycleTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCycleTypes.EditIndexes.Count > 0 Or rgCycleTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkCycleTypes"), LinkButton)
                linkinsbtn.Text = "Edit Cycle Type : " + DataBinder.Eval(e.Item.DataItem, "CYC_TYP_CODE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If
            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkCycleTypes"), LinkButton)
                linkinsbtn.Text = "Add Cycle Type "
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCycleTypes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CYC_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCycleTypes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CYC_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsCycleTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCycleTypes.Inserted
        If e.Exception Is Nothing Then
            cycleTypid = DirectCast(e.Entity, AdminFlexModel.CYCLE_TYPES).CYC_TYP_ID
        End If
    End Sub



    Protected Sub edsCycleTypes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCycleTypes.Inserting
        Dim l_CycleInsert = TryCast(e.Entity, AdminFlexModel.CYCLE_TYPES)
        If l_CycleInsert IsNot Nothing Then
            Try
                con.Open()
                Dim CycleInsertCount As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " cycle_types " & _
                                                              " WHERE " & _
                                                                               " CYC_TYP_CODE = '" & l_CycleInsert.CYC_TYP_CODE.Trim.ToUpper & "' "
                cmd = New OracleCommand(CycleInsertCount, con)
                l_CycleInsertCount = cmd.ExecuteScalar()
                If l_CycleInsertCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramCycleTypes.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

    End Sub

    Protected Sub edsCycleTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCycleTypes.Selecting
        '' Filter Case sensitive changes
        If rgCycleTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCycleTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCycleTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCycleTypes.Updated
        If e.Exception Is Nothing Then
            cycleTypid = DirectCast(e.Entity, AdminFlexModel.CYCLE_TYPES).CYC_TYP_ID
        End If
    End Sub

    Protected Sub edsCycleTypes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCycleTypes.Updating
        Dim l_CycleUpdate = TryCast(e.Entity, AdminFlexModel.CYCLE_TYPES)
        If l_CycleUpdate IsNot Nothing Then
            Try
                con.Open()
                Dim CycleUpdateCount As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " cycle_types " & _
                                                              " WHERE " & _
                                                                               " CYC_TYP_CODE = '" & l_CycleUpdate.CYC_TYP_CODE.Trim.ToUpper & "' " & _
                                                                               "AND CYC_TYP_ID <> " & l_CycleUpdate.CYC_TYP_ID
                cmd = New OracleCommand(CycleUpdateCount, con)
                l_CycleUpdateCount = cmd.ExecuteScalar()
                If l_CycleUpdateCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramCycleTypes.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

    End Sub

    Protected Sub rgCycleTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCycleTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCycleTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCycleTypes.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Code = TryCast(edititem.FindControl("rtbCode"), RadTextBox).Text.ToUpper
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If l_CycleInsertCount <> "0" Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                ramCycleTypes.Alert(Code.ToUpper + " - Cycle Type already exists")
            End If
        End If

    End Sub

    Protected Sub rgCycleTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCycleTypes.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Code = TryCast(edititem.FindControl("rtbCode"), RadTextBox).Text.ToUpper
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If l_CycleUpdateCount <> "0" Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                ramCycleTypes.Alert(Code.ToUpper + " - Cycle Type already exists")
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgCycleTypes.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCycleTypes.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgCycleTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgCycleTypes.PreRender
        If cycleTypid = "" Then
            If rgCycleTypes.MasterTableView.Items.Count <> 0 And rgCycleTypes.SelectedIndexes.Count = 0 And rgCycleTypes.EditIndexes.Count = 0 And Not rgCycleTypes.MasterTableView.IsItemInserted Then
                rgCycleTypes.SelectedIndexes.Add(0)
                rgCycleTypes.MasterTableView.Items(0).Selected = True
                rgCycleTypes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCycleTypes.MasterTableView.FindItemByKeyValue("CYC_TYP_ID", Convert.ToInt32(cycleTypid)) IsNot Nothing Then
                rgCycleTypes.MasterTableView.FindItemByKeyValue("CYC_TYP_ID", Convert.ToInt32(cycleTypid)).Selected = True
                rgCycleTypes.MasterTableView.FindItemByKeyValue("CYC_TYP_ID", Convert.ToInt32(cycleTypid)).FireCommandEvent("RowClick", "")
            End If
        End If


        If rgCycleTypes.EditItems.Count <> 0 Then
            rgCycleTypes.SelectedIndexes.Add(rgCycleTypes.EditItems.Item(0).ItemIndex)
            rgCycleTypes.MasterTableView.Items(rgCycleTypes.EditItems.Item(0).ItemIndex).Selected = True

        End If

        If rgCycleTypes.AllowFilteringByColumn Then
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCycleTypes.AllowFilteringByColumn Then
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCycleTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    ''Added Page_Unload function
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
