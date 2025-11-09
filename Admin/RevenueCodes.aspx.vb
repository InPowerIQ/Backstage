'========================================================================
''Purpose : To add Revenue Codes 

''Who             When           What
''--------        -------        ----------------------
''Shahithya       16-Oct-14      Initial 
''
''Revathy         06-Oct-15     Made Change of Admin Model in to AdmClaimCodeModel
''
''Saranya. A      13-Jun-2016    Revisit
''=======================================================================
' Grid Used
' 1. rgRevnCodes  - EntityDataSource - edsRevenueCodes
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_RevenueCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Revcde As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsRevenueCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each RevenueCodescol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf RevenueCodescol Is GridTemplateColumn Then
                Dim RevenueCodesClmn As GridTemplateColumn = TryCast(RevenueCodescol, GridTemplateColumn)
                RevenueCodesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgRevnCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRevnCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Revcde = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REV_COD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Revcde = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgRevnCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRevnCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgRevnCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgRevnCodes)
            rgRevnCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgRevnCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgRevnCodes)
            rgRevnCodes.Rebind()
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRevnCodes.AllowFilteringByColumn = False
            rgRevnCodes.Rebind()
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRevnCodes)
        End If
    End Sub

    Protected Sub rgRevnCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRevnCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("RevenueCodesEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgRevnCodes.EditIndexes.Count > 0 Or rgRevnCodes.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("RevenueCodesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Revenue Code : " + DataBinder.Eval(e.Item.DataItem, "REV_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRevnCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbRenvCodes"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRevnCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbRenvCodes"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgRevnCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRevnCodes.ItemInserted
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

    Protected Sub rgRevnCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRevnCodes.ItemUpdated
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

    Protected Sub rgRevnCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRevnCodes.ItemDeleted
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
        If rgRevnCodes.MasterTableView.GetColumn("REV_CODE").CurrentFilterValue = "" Then
            rgRevnCodes.MasterTableView.GetColumn("REV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRevnCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRevnCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsRevenueCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRevenueCodes.Inserted
        If e.Exception Is Nothing Then
            l_Revcde = TryCast(e.Entity, AdmClaimCodeModel.REVENUE_CODES).REV_COD_ID
        End If
    End Sub

    Protected Sub edsRevenueCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRevenueCodes.Selecting
        If rgRevnCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRevnCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsRevenueCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRevenueCodes.Updated
        If e.Exception Is Nothing Then
            l_Revcde = TryCast(e.Entity, AdmClaimCodeModel.REVENUE_CODES).REV_COD_ID
        End If
    End Sub

    Protected Sub rgRevnCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgRevnCodes.PreRender
        If l_Revcde = "" Then
            If rgRevnCodes.MasterTableView.Items.Count <> 0 And rgRevnCodes.MasterTableView.IsItemInserted <> True Then
                If rgRevnCodes.SelectedIndexes.Count = 0 And rgRevnCodes.EditIndexes.Count = 0 Then
                    rgRevnCodes.SelectedIndexes.Add(0)
                    rgRevnCodes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgRevnCodes.MasterTableView.FindItemByKeyValue("REV_COD_ID", Convert.ToInt32(l_Revcde)) IsNot Nothing Then
                rgRevnCodes.MasterTableView.FindItemByKeyValue("REV_COD_ID", Convert.ToInt32(l_Revcde)).Selected = True
            End If
        End If

        If rgRevnCodes.AllowFilteringByColumn Then
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRevnCodes.AllowFilteringByColumn Then
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRevnCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
