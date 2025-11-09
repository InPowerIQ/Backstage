'=====================================================================================
'' Purpose : To get Admin/Carrier Types

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            29-Sep-2014           Initial
''
''  Vigneshwari          06-Oct-2015           Change the Entity AdminModel to AdmPartiesModel
''
''  Saranya A            02-Nov-2015           Made Changes for filter
''
''  Vijayalakshmi.R.S    06-Jul-2016           Revisit
''
''  Freeda.S.N           04-Jan-2012           Added F8 option.
'=====================================================================================
'' Grid Used
''   1.rgCarrierTypes - EntityDatasource - edsCarrierTypes
''
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_CarrierTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim CarrTypId As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsCarrierTypes.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AdmPartiesModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each CarrierTypCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CarrierTypCol Is GridTemplateColumn Then
                Dim CarrierTypClmn As GridTemplateColumn = TryCast(CarrierTypCol, GridTemplateColumn)
                CarrierTypClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCarrierTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCarrierTypes.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgCarrierTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgCarrierTypes)
            rgCarrierTypes.Rebind()
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCarrierTypes.AllowFilteringByColumn = False
            rgCarrierTypes.Rebind()
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCarrierTypes)
            '' While initinsert filter need to off
        ElseIf e.CommandName = "InitInsert" Then
            rgCarrierTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgCarrierTypes)
            rgCarrierTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CarrTypId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CAR_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            CarrTypId = ""
        End If
    End Sub

    Protected Sub rgCarrierTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCarrierTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgCarrierTypes.EditIndexes.Count > 0 Or rgCarrierTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If

            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "Edit Carrier Type : " + DataBinder.Eval(e.Item.DataItem, "CAR_TYP_CODE").ToString
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False

            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")


            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCarrierTypes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CAR_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCarrierTypes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CAR_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgCarrierTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCarrierTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCarrierTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCarrierTypes.ItemInserted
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

    Protected Sub rgCarrierTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCarrierTypes.ItemUpdated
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

        If rgCarrierTypes.MasterTableView.GetColumn("CAR_TYP_CODE").CurrentFilterValue = "" Then
            rgCarrierTypes.MasterTableView.GetColumn("CAR_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgCarrierTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCarrierTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgCarrierTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgCarrierTypes.PreRender
        If CarrTypId = "" Then
            If rgCarrierTypes.MasterTableView.Items.Count <> 0 And rgCarrierTypes.SelectedIndexes.Count = 0 And rgCarrierTypes.EditIndexes.Count = 0 And Not rgCarrierTypes.MasterTableView.IsItemInserted Then
                rgCarrierTypes.SelectedIndexes.Add(0)
                rgCarrierTypes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgCarrierTypes.MasterTableView.FindItemByKeyValue("CAR_TYP_ID", Convert.ToInt32(CarrTypId)) IsNot Nothing Then
                rgCarrierTypes.MasterTableView.FindItemByKeyValue("CAR_TYP_ID", Convert.ToInt32(CarrTypId)).Selected = True
            End If
        End If

        If rgCarrierTypes.AllowFilteringByColumn Then
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCarrierTypes.AllowFilteringByColumn Then
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCarrierTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsCarrierTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrierTypes.Inserted
        If e.Exception Is Nothing Then
            CarrTypId = DirectCast(e.Entity, AdmPartiesModel.CARRIER_TYPES).CAR_TYP_ID
        End If
    End Sub

    Protected Sub edsCarrierTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarrierTypes.Selecting
        If rgCarrierTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCarrierTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCarrierTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrierTypes.Updated
        If e.Exception Is Nothing Then
            CarrTypId = DirectCast(e.Entity, AdmPartiesModel.CARRIER_TYPES).CAR_TYP_ID
        End If
    End Sub

    Protected Sub rbCarrierTypes_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCarrierTypes.Click
        If rgCarrierTypes.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgCarrierTypes.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
