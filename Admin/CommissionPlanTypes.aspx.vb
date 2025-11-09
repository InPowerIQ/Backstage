'=====================================================================================
' Purpose : To setup Commission Plan Type
''====================================================================================
''====================================================================================
'    Who               When                  What
''--------           ------------        ----------------------
'' Anupriya           09-Dec-14             Initial 
''   
''Vijayalakshmi       06-Oct-2015           Changed the Entity Model 'AdminModel' as  'AdminBillCommissionModel' and Added AllowRowSelect
''
''Vijayalakshmi       06-Oct-2015           Add a allow row select condition[while insert and edit,the rows are not selected]
''Ramsekar.K          02-Nov-2015           Filter Condition - All Cases.
''Sharan M R          24-Feb-2020           Exposed two columns(display seq and display flag)
''=====================================================================================
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient

Partial Class Admin_CommissionPlanTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim commPlanId As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.PreLoad
        edsCommissionPlanTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")
    End Sub

    Protected Sub rgCommissionPlanTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCommissionPlanTypes.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                commPlanId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COMM_PLN_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            commPlanId = ""
        End If



        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim rgCommissionPlanTypes As RadGrid = TryCast(sender, RadGrid)
        Dim cbAutoReceivable As CheckBox = DirectCast(e.Item.FindControl("cbAutoReceivableflag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsCommissionPlanTypes.InsertParameters("AUTO_GEN_RECEIVABLE_FLAG").DefaultValue = IIf(cbAutoReceivable.Checked = "True", "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsCommissionPlanTypes.UpdateParameters("AUTO_GEN_RECEIVABLE_FLAG").DefaultValue = IIf(cbAutoReceivable.Checked = "True", "Y", "N")
        End If

        Dim cbSevDispFlag As CheckBox = DirectCast(e.Item.FindControl("cbSevDispFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsCommissionPlanTypes.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSevDispFlag.Checked = "True", "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsCommissionPlanTypes.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(cbSevDispFlag.Checked = "True", "Y", "N")
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgCommissionPlanTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgCommissionPlanTypes)
            rgCommissionPlanTypes.Rebind()
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCommissionPlanTypes.AllowFilteringByColumn = False
            rgCommissionPlanTypes.Rebind()
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCommissionPlanTypes)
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

    Protected Sub rgCommissionPlanTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCommissionPlanTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("PlanTypeEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgCommissionPlanTypes.EditIndexes.Count > 0 Or rgCommissionPlanTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("ColumnDeletePlanType").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then

                DirectCast(cmdItem.FindControl("lnkCommissionPlanTypes"), LinkButton).Text = "Edit Commission Plan Type : " + DataBinder.Eval(e.Item.DataItem, "COMM_PLN_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCommissionPlanTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCommissionPlanType"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCommissionPlanTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCommissionPlanType"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgCommissionPlanTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCommissionPlanTypes.ItemInserted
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

    Protected Sub rgCommissionPlanTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCommissionPlanTypes.ItemUpdated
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

    Protected Sub rgCommissionPlanTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCommissionPlanTypes.ItemDeleted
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
        rgCommissionPlanTypes.MasterTableView.GetColumn("COMM_PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgCommissionPlanTypes.MasterTableView.GetColumn("COMM_PLN_TYP_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsCommissionPlanTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommissionPlanTypes.Inserted
        If e.Exception Is Nothing Then
            commPlanId = DirectCast(e.Entity, AdminBillCommissionModel.COMM_PLAN_TYPES).COMM_PLN_TYP_ID
        End If
    End Sub

    Protected Sub edsCommissionPlanTypes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCommissionPlanTypes.Inserting
        Dim l_type As AdminBillCommissionModel.COMM_PLAN_TYPES = TryCast(e.Entity, AdminBillCommissionModel.COMM_PLAN_TYPES)
        If l_type IsNot Nothing Then
            l_type.COMM_PLN_TYP_CODE = l_type.COMM_PLN_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub edsCommissionPlanTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCommissionPlanTypes.Selecting
        If rgCommissionPlanTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCommissionPlanTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCommissionPlanTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCommissionPlanTypes.Updated
        If e.Exception Is Nothing Then
            commPlanId = DirectCast(e.Entity, AdminBillCommissionModel.COMM_PLAN_TYPES).COMM_PLN_TYP_ID
        End If
    End Sub

    Protected Sub edsCommissionPlanTypes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCommissionPlanTypes.Updating
        Dim l_type As AdminBillCommissionModel.COMM_PLAN_TYPES = TryCast(e.Entity, AdminBillCommissionModel.COMM_PLAN_TYPES)
        If l_type IsNot Nothing Then
            l_type.COMM_PLN_TYP_CODE = l_type.COMM_PLN_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgCommissionPlanTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCommissionPlanTypes.PreRender
        If commPlanId = "" Then
            If rgCommissionPlanTypes.Items.Count > 0 And rgCommissionPlanTypes.EditIndexes.Count = 0 And Not rgCommissionPlanTypes.MasterTableView.IsItemInserted And rgCommissionPlanTypes.SelectedIndexes.Count = 0 Then
                rgCommissionPlanTypes.Items(0).Selected = True
                rgCommissionPlanTypes.SelectedIndexes.Add(0)
                rgCommissionPlanTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCommissionPlanTypes.MasterTableView.FindItemByKeyValue("COMM_PLN_TYP_ID", Convert.ToInt32(commPlanId)) IsNot Nothing Then
                rgCommissionPlanTypes.MasterTableView.FindItemByKeyValue("COMM_PLN_TYP_ID", Convert.ToInt32(commPlanId)).Selected = True
            End If

        End If

        If rgCommissionPlanTypes.AllowFilteringByColumn Then
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCommissionPlanTypes.AllowFilteringByColumn Then
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCommissionPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Admin_CommissionPlanTypes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
