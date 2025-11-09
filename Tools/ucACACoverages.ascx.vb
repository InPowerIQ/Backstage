'' ===============================================================================================================================================================================
''  Purpose:  To Insert the ACACoverage for the Plans
''
''  Parameters:1. hfACACoveragesPlanID        - "PLN_ID" 
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Sethupathi        22-May-2015     User Control for Displaying ACACoverage Based on Plans
'' Anandhi           02-Oct-2015     Model Name = SetupPlansACAModel
'' Shahithya         02-Nov-2015     Filter MixedCase Changes
'' Anandhi           04-Nov-2015     Added Exclude_Report_Flag in rcbACACoverages dropdown
'' Shahithya         12-Nov-2015     To Clear the filter while inserting the record.
'' Shahithya         24-Nov-2015     Changes done in prerender for view.
''=============================================================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Tools_ucACACoverages
    Inherits System.Web.UI.UserControl
    Dim l_ACACoverages As String = ""
    Dim l_ConnStr As New ConnString
    Dim dr As OracleDataReader
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_ACACoverage As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsACACoverages.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlansACAModel")
        edsACACove.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlansACAModel")


        If Request("Context") = "View" Then
            rgACACoverages.MasterTableView.Columns.FindByUniqueName("ACACoveragesEdit").Visible = False
            rgACACoverages.MasterTableView.Columns.FindByUniqueName("DeleteACACoverages").Visible = False
        End If
    End Sub

    Protected Sub rgACACoverages_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACACoverages.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgACACoverages.AllowFilteringByColumn = True
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).CommandName = "RemoveFilter"
            rgACACoverages.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACACoverages.AllowFilteringByColumn = False
            ACACoverageClearFilter(rgACACoverages)
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).CommandName = "ShowFilter"
            rgACACoverages.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ACACoverageClearFilter(rgACACoverages)
            rgACACoverages.Rebind()
            rgACACoverages.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgACACoverages.AllowFilteringByColumn = False
            ACACoverageClearFilter(rgACACoverages)
            rgACACoverages.MasterTableView.ClearSelectedItems()
            rgACACoverages.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgACACoverages.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ACACoverage = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLN_ACA_COV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ACACoverage = ""
        End If


    End Sub

    Protected Sub ACACoverageClearFilter(ByVal filtergrid As RadGrid)
        For Each ACACoverageCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf ACACoverageCol Is GridTemplateColumn Then
                Dim ACACoverageClumn As GridTemplateColumn = TryCast(ACACoverageCol, GridTemplateColumn)
                ACACoverageClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgACACoverages_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACACoverages.ItemDataBound

        'To select first record
        If rgACACoverages.MasterTableView.Items.Count <> 0 And rgACACoverages.MasterTableView.IsItemInserted <> True Then
            If rgACACoverages.SelectedIndexes.Count = 0 And rgACACoverages.EditIndexes.Count = 0 Then
                rgACACoverages.SelectedIndexes.Add(0)
                rgACACoverages.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("ACACoveragesEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgACACoverages.EditIndexes.Count > 0 Or rgACACoverages.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteACACoverages").Controls(0), ImageButton).Visible = False
                End If
            End If


            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit ACA Coverage  : " + DataBinder.Eval(e.Item.DataItem, "ACA_COVERAGES.ACA_CVG_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACACoverageShowFilt"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACACoverageClearFilter"), LinkButton).Visible = False

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkACACoverageShowFilt"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACACoverageClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If


        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACACoverages.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ACA_COVERAGES.ACA_CVG_TYP_CODE").FindControl("rcbACACoverages"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACACoverages.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ACA_COVERAGES.ACA_CVG_TYP_CODE").FindControl("lblACACoverage"), Label).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'If Request("Context") = "View" Then
        '    BindViewPage(rgACACoverages, "ACA Coverages")
        'End If

    End Sub

    Protected Sub rgACACoverages_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgACACoverages.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgACACoverages_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACACoverages.ItemInserted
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

    Protected Sub rgACACoverages_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACACoverages.ItemUpdated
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

    Protected Sub rgACACoverages_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACACoverages.PreRender
        If rgACACoverages.AllowFilteringByColumn Then
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).Text = "Hide Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgACACoverages.AllowFilteringByColumn Then
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShowFilt"), LinkButton).Text = "Show Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageClearFilter"), LinkButton).Visible = False
        End If


        If l_ACACoverage = "" Then
            If rgACACoverages.MasterTableView.Items.Count <> 0 And rgACACoverages.MasterTableView.IsItemInserted <> True Then
                If rgACACoverages.SelectedIndexes.Count = 0 And rgACACoverages.EditIndexes.Count = 0 Then
                    rgACACoverages.SelectedIndexes.Add(0)
                    rgACACoverages.MasterTableView.Items(0).Selected = True
                    rgACACoverages.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgACACoverages.MasterTableView.FindItemByKeyValue("PLN_ACA_COV_ID", Convert.ToInt32(l_ACACoverage)) IsNot Nothing Then
                rgACACoverages.MasterTableView.FindItemByKeyValue("PLN_ACA_COV_ID", Convert.ToInt32(l_ACACoverage)).Selected = True
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgACACoverages, "ACA Coverages")
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgACACoverages.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgACACoverages.Columns(2).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgACACoverages.Columns(3).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgACACoverages.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsACACoverages_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACACoverages.Selecting
        If hfACACoveragesPlanID.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.PLN_ID=" + hfACACoveragesPlanID.Value
            If rgACACoverages.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgACACoverages, e.DataSource.Where).ToUpper
            End If
        Else
            e.DataSource.Where += "it.PLN_ID=0"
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

    Protected Sub edsACACoverages_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACACoverages.Updated
        If e.Exception Is Nothing Then
            l_ACACoverage = TryCast(e.Entity, SetupPlanACAModel.PLAN_ACA_COVERAGES).PLN_ACA_COV_ID
        End If

    End Sub

    Protected Sub edsACACoverages_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACACoverages.Inserted
        If e.Exception Is Nothing Then
            l_ACACoverage = TryCast(e.Entity, SetupPlanACAModel.PLAN_ACA_COVERAGES).PLN_ACA_COV_ID
        End If
    End Sub
End Class
