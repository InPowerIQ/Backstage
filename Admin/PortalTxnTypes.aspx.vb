'=====================================================================
'Purpose :  Portal Txn Types
'=====================================================================
''  Who              When            What
''-------         -----------     ----------
''Anupriya        05-Jan-2015       Initial
''
''Anupriya        25-Aug-2015       Removed MyConnstring
''
''Malathy         07-Oct-2015       Changed AdminModel to AdminPortalModel

'' Sethu          02-Nov-2015       To Implement Filter Function
''
''Freeda          14-sep-16         To add StyleSheet
''====================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Admin_PortalTxnTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim TxnCode As String
    Dim l_TxnTypes As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsPortalTxnTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPortalModel")
    End Sub

    Protected Sub rgPortalTxnTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPortalTxnTypes.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgPortalTxnTypes.AllowFilteringByColumn = True
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgPortalTxnTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPortalTxnTypes.AllowFilteringByColumn = False
            AdmnNwsClrFiltr(rgPortalTxnTypes)
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgPortalTxnTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AdmnNwsClrFiltr(rgPortalTxnTypes)
            rgPortalTxnTypes.Rebind()
            rgPortalTxnTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_TxnTypes = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PORT_TXN_TYPE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_TxnTypes = ""
        End If
    End Sub

    Protected Sub AdmnNwsClrFiltr(ByVal filtergrid As RadGrid)
        For Each AdmNwsCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AdmNwsCol Is GridBoundColumn Then
                Dim AdmNwsClumn As GridBoundColumn = TryCast(AdmNwsCol, GridBoundColumn)
                AdmNwsClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPortalTxnTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgPortalTxnTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditTxnType").Controls(0), ImageButton)

            ''To hide edit and delete button  while editing
            If rgPortalTxnTypes.EditIndexes.Count > 0 Or rgPortalTxnTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("columnDeleteType").Controls(0), ImageButton).Visible = False
                End If
            End If


            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit PortalTxnTypes : " + DataBinder.Eval(e.Item.DataItem, "PORT_TXN_TYPE_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAdmPortalShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAdmPortalClrFiltr"), LinkButton).Visible = False
            End If



            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkAdmPortalShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAdmPortalClrFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If


          
        End If

        ''For Tab key Purpose while inserting
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPortalTxnTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbcodetype"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPortalTxnTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbcodetype"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgPortalTxnTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPortalTxnTypes.ItemInserted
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

    Protected Sub rgPortalTxnTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPortalTxnTypes.ItemUpdated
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

    Protected Sub rgPortalTxnTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPortalTxnTypes.ItemDeleted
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
        rgPortalTxnTypes.MasterTableView.GetColumn("PORT_TXN_TYPE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgPortalTxnTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgPortalTxnTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgPortalTxnTypes.PreRender
        If rgPortalTxnTypes.AllowFilteringByColumn Then
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPortalTxnTypes.AllowFilteringByColumn Then
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgPortalTxnTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdmPortalClrFiltr"), LinkButton).Visible = False
        End If


        If l_TxnTypes = "" Then
            If rgPortalTxnTypes.MasterTableView.Items.Count <> 0 And rgPortalTxnTypes.MasterTableView.IsItemInserted <> True Then
                If rgPortalTxnTypes.SelectedIndexes.Count = 0 And rgPortalTxnTypes.EditIndexes.Count = 0 Then
                    rgPortalTxnTypes.SelectedIndexes.Add(0)
                    rgPortalTxnTypes.MasterTableView.Items(0).Selected = True
                    rgPortalTxnTypes.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgPortalTxnTypes.MasterTableView.FindItemByKeyValue("PORT_TXN_TYPE_ID", Convert.ToInt32(l_TxnTypes)) IsNot Nothing Then
                rgPortalTxnTypes.MasterTableView.FindItemByKeyValue("PORT_TXN_TYPE_ID", Convert.ToInt32(l_TxnTypes)).Selected = True
            End If
        End If

    End Sub

    Protected Sub edsPortalTxnTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalTxnTypes.Inserted
        If e.Exception Is Nothing Then
            l_TxnTypes = TryCast(e.Entity, AdminPortalModel.PORTAL_TXN_TYPES).PORT_TXN_TYPE_ID
        End If

    End Sub

    Protected Sub edsPortalTxnTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPortalTxnTypes.Selecting
        If rgPortalTxnTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPortalTxnTypes, e.DataSource.Where).ToUpper
        End If
    End Sub


    Protected Sub edsPortalTxnTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPortalTxnTypes.Updated
        If e.Exception Is Nothing Then
            l_TxnTypes = TryCast(e.Entity, AdminPortalModel.PORTAL_TXN_TYPES).PORT_TXN_TYPE_ID
        End If

    End Sub


    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
