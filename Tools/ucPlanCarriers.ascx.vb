'' ===============================================================================================================================================================================
''  Purpose:  To Insert the Carriers for the Plans
''
''  Parameters:1. hfCarrierPlanID        - "PLN_ID" 
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Sethupathi        06-Apr-2015     User Control for Displaying Carriers Based on Plans
'' Anandhi           02-Oct-2015     Model Name = SetupPlanDetailsModel
'' Shahithya         02-Nov-2015     Filter MixedCase Changes
'' Sethu             17-Nov-2015     To Clear the filter while inserting the record.
'' Shahithya         24-Nov-2015     Changes done in prerender for view.
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucPlanCarriers
    Inherits System.Web.UI.UserControl
    Dim l_Carrier As String = ""
    Dim l_ConnStr As New ConnString
    Dim dr As OracleDataReader
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_PlanCarrier As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPartyNum.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        edsCarrier.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlanDetailsModel")
        edsCarrierTyp.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlanDetailsModel")
        If Request("Context") = "View" Then
            rgPlanCarriers.MasterTableView.Columns.FindByUniqueName("PlanCarrierEdit").Visible = False
            rgPlanCarriers.MasterTableView.Columns.FindByUniqueName("DeleteCarrier").Visible = False
        End If
    End Sub

    Protected Sub rgPlanCarriers_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanCarriers.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgPlanCarriers.AllowFilteringByColumn = True
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).Text = "RemoveFilter"
            rgPlanCarriers.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlanCarriers.AllowFilteringByColumn = False
            PlnCarrierClearFilter(rgPlanCarriers)
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).CommandName = "ShowFilter"
            rgPlanCarriers.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PlnCarrierClearFilter(rgPlanCarriers)
            rgPlanCarriers.Rebind()
            rgPlanCarriers.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgPlanCarriers.AllowFilteringByColumn = False
            PlnCarrierClearFilter(rgPlanCarriers)
            rgPlanCarriers.MasterTableView.ClearSelectedItems()
            rgPlanCarriers.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgPlanCarriers.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_PlanCarrier = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLN_CAR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PlanCarrier = ""
        End If

    End Sub

    Protected Sub PlnCarrierClearFilter(ByVal filtergrid As RadGrid)
        For Each plnCarrierCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf plnCarrierCol Is GridBoundColumn Then
                Dim PlnCarrierClumn As GridBoundColumn = TryCast(plnCarrierCol, GridBoundColumn)
                PlnCarrierClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPlanCarriers_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanCarriers.ItemDataBound
        'To select first record
        If rgPlanCarriers.MasterTableView.Items.Count <> 0 And rgPlanCarriers.MasterTableView.IsItemInserted <> True Then
            If rgPlanCarriers.SelectedIndexes.Count = 0 And rgPlanCarriers.EditIndexes.Count = 0 Then
                rgPlanCarriers.SelectedIndexes.Add(0)
                rgPlanCarriers.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then

                Dim cmdItem As GridCommandItem = DirectCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                Dim imgEdit As ImageButton = TryCast(dataItem("PlanCarrierEdit").Controls(0), ImageButton)
                ''To hide edit and delete button  while editing
                If rgPlanCarriers.EditIndexes.Count > 0 Or rgPlanCarriers.MasterTableView.IsItemInserted Then
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeleteCarrier").Controls(0), ImageButton).Visible = False
                    End If
                End If

                '' hide add button and show edited field
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Carrier Type : " + DataBinder.Eval(e.Item.DataItem, "CARRIER_TYPES.CAR_TYP_CODE").ToString
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkplanCarrierShowFilt"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkplanCarrierClearFilter"), LinkButton).Visible = False
                End If

                ''hide add button after clicking add new button
                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkplanCarrierShowFilt"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkplanCarrierClearFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                End If
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlanCarriers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CAR_TYP_ID").FindControl("rcbCarrierTypes"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlanCarriers.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CAR_TYP_ID").FindControl("lblCarrierTypeCode"), Label).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If rgPlanCarriers.MasterTableView.IsItemInserted And e.Item.IsInEditMode Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)

            Dim rdpCarEffDate As RadDatePicker = DirectCast(edititem.FindControl("rdpCarEffDate"), RadDatePicker)
            Dim rdpCarTermDate As RadDatePicker = DirectCast(edititem.FindControl("rdpCarTermDate"), RadDatePicker)

            Try
                con.Open()
                Dim PlanDate As String = "SELECT Effective_date, Termination_date FROM Plans WHERE PLN_ID = " & hfCarrierPlanID.Value
                cmd = New OracleCommand(PlanDate, con)
                dr = cmd.ExecuteReader

                If dr.HasRows Then
                    dr.Read()
                    rdpCarEffDate.SelectedDate = Convert.ToDateTime(dr("Effective_date").ToString)
                    If dr("Termination_date").ToString <> "" Then
                        rdpCarTermDate.SelectedDate = Convert.ToDateTime(dr("Termination_date").ToString)
                    End If
                    dr.Close()
                End If
                dr.Dispose()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If


    End Sub

    Protected Sub rgPlanCarriers_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanCarriers.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanCarriers_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanCarriers.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanCarriers_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlanCarriers.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsCarrier_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCarrier.Selecting
        If hfCarrierPlanID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += "AND "
            End If
            e.DataSource.Where += "it.PLN_ID=" + hfCarrierPlanID.Value
            If rgPlanCarriers.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPlanCarriers, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.PLN_ID=0"
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgPlanCarriers.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanCarriers.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanCarriers.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgPlanCarriers.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Protected Sub rgPlanCarriers_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanCarriers.PreRender
        If rgPlanCarriers.AllowFilteringByColumn Then
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlanCarriers.AllowFilteringByColumn Then
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierShowFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanCarriers.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkplanCarrierClearFilter"), LinkButton).Visible = False
        End If


        If l_PlanCarrier = "" Then
            If rgPlanCarriers.MasterTableView.Items.Count <> 0 And rgPlanCarriers.MasterTableView.IsItemInserted <> True Then
                If rgPlanCarriers.SelectedIndexes.Count = 0 And rgPlanCarriers.EditIndexes.Count = 0 Then
                    rgPlanCarriers.SelectedIndexes.Add(0)
                    rgPlanCarriers.MasterTableView.Items(0).Selected = True
                    rgPlanCarriers.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgPlanCarriers.MasterTableView.FindItemByKeyValue("PLN_CAR_ID", Convert.ToInt32(l_PlanCarrier)) IsNot Nothing Then
                rgPlanCarriers.MasterTableView.FindItemByKeyValue("PLN_CAR_ID", Convert.ToInt32(l_PlanCarrier)).Selected = True
            End If
        End If
        If Request("Context") = "View" Then
            BindViewPage(rgPlanCarriers, "Carriers")
        End If

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub edsCarrier_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrier.Updated
        If e.Exception Is Nothing Then
            l_PlanCarrier = TryCast(e.Entity, SetupPlanDtsModel.PLAN_CARRIERS).PLN_CAR_ID
        End If

    End Sub

    Protected Sub edsCarrier_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCarrier.Inserted
        If e.Exception Is Nothing Then
            l_PlanCarrier = TryCast(e.Entity, SetupPlanDtsModel.PLAN_CARRIERS).PLN_CAR_ID
        End If
    End Sub

End Class