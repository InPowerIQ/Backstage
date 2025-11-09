'=====================================================================================
'' Purpose : To get Admin/Payment Terms

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            08-OCT-2014           Initial
''
'' Jaiyanthi P H         06-Oct-2015           Model Changed,Model name= AdminBillCommissionModel
''
'' Shankari              02-Nov-2015           Filter Changes - Upper Case
''
'' Siva Parvathy S       10-Jul-2019           Added common stylesheet 
'====================================================================================
'' Grid Used
''
'' 1.rgPaymentTerms  - EntityDatasource  - edsPaymentTerms
''
''
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_PaymentTerms
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_paymentTerms As String = ""
    Dim paymentId As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsPaymentTerms.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")
    End Sub

    Protected Sub rgPaymentTerms_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPaymentTerms.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                paymentId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PAY_TRM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            paymentId = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgPaymentTerms.AllowFilteringByColumn = True
            ClearFilterExpression(rgPaymentTerms)
            rgPaymentTerms.Rebind()
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPaymentTerms.AllowFilteringByColumn = False
            rgPaymentTerms.Rebind()
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPaymentTerms)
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

    Protected Sub rgPaymentTerms_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPaymentTerms.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgPaymentTerms.EditIndexes.Count > 0 Or rgPaymentTerms.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkFeeType"), LinkButton).Text = "Edit Payment Term : " + DataBinder.Eval(e.Item.DataItem, "PAY_TRM_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPaymentTerms.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PAY_TRM_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPaymentTerms.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PAY_TRM_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub
    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsPaymentTerms_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_paymentTerms = TryCast(e.Entity, AdminBillCommissionModel.PAYMENT_TERMS)
        If l_paymentTerms IsNot Nothing Then
            l_paymentTerms.PAY_TRM_CODE = l_paymentTerms.PAY_TRM_CODE.Trim
        End If
    End Sub

    Protected Sub rgPaymentTerms_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPaymentTerms.ItemDeleted
       If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPaymentTerms_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPaymentTerms.ItemInserted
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

    Protected Sub rgPaymentTerms_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPaymentTerms.ItemUpdated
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
        rgPaymentTerms.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPaymentTerms.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPaymentTerms.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo

    End Sub

    Protected Sub rgPaymentTerms_PreRender(sender As Object, e As System.EventArgs) Handles rgPaymentTerms.PreRender
        If paymentId = "" Then
            If rgPaymentTerms.MasterTableView.Items.Count <> 0 And rgPaymentTerms.SelectedIndexes.Count = 0 And rgPaymentTerms.EditIndexes.Count = 0 And Not rgPaymentTerms.MasterTableView.IsItemInserted Then
                rgPaymentTerms.SelectedIndexes.Add(0)
                rgPaymentTerms.MasterTableView.Items(0).Selected = True
                rgPaymentTerms.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgPaymentTerms.MasterTableView.FindItemByKeyValue("PAY_TRM_ID", Convert.ToInt32(paymentId)) IsNot Nothing Then
                rgPaymentTerms.MasterTableView.FindItemByKeyValue("PAY_TRM_ID", Convert.ToInt32(paymentId)).Selected = True
                rgPaymentTerms.MasterTableView.FindItemByKeyValue("PAY_TRM_ID", Convert.ToInt32(paymentId)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgPaymentTerms.AllowFilteringByColumn Then
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPaymentTerms.AllowFilteringByColumn Then
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPaymentTerms.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPaymentTerms_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPaymentTerms.Inserted
        If e.Exception Is Nothing Then
            paymentId = DirectCast(e.Entity, AdminBillCommissionModel.PAYMENT_TERMS).PAY_TRM_ID
        End If
    End Sub

    Protected Sub edsPaymentTerms_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPaymentTerms.Selecting
        If rgPaymentTerms.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPaymentTerms, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub edsPaymentTerms_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPaymentTerms.Updated
        If e.Exception Is Nothing Then
            paymentId = DirectCast(e.Entity, AdminBillCommissionModel.PAYMENT_TERMS).PAY_TRM_ID
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class