'========================================================================
' Purpose : Place of Service
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       15-Oct-14      Initial 
''   
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            27-Jul-2015    Functionalities & Alignments  
''
'' Anupriya        06-Oct-2015     Model Name = AdmClaimCodeModel
''
'' Sridevi         02-Nov-2015    Filter changes - upper case
''
'' Sridevi         08-Jun-2016    Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_TypeOfService
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim POSkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPlaceOfService.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimCodeModel")

    End Sub

    Protected Sub rgPlaceOfService_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlaceOfService.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                POSkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("POS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            POSkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPlaceOfService.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPlaceOfService.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPlaceOfService.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlaceOfService)
            rgPlaceOfService.MasterTableView.ClearSelectedItems()
        End If

        '' To show & hide filter
        If e.CommandName = "ShowFilter" Then
            rgPlaceOfService.AllowFilteringByColumn = True
            ClearFilterExpression(rgPlaceOfService)
            rgPlaceOfService.Rebind()
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlaceOfService.AllowFilteringByColumn = False
            rgPlaceOfService.Rebind()
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPlaceOfService)
        End If
    End Sub


    Protected Sub rgPlaceOfService_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlaceOfService.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgPlaceOfService.EditIndexes.Count > 0 Or rgPlaceOfService.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("PlaceOfServiceEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PlaceOfServiceDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button and show edit imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Place Of Service: " + DataBinder.Eval(e.Item.DataItem, "POS_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ' hide add new record button and show add imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlaceOfService.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbPOSCode As RadTextBox = TryCast(edititem("POS_CODE").FindControl("rtbPOSCode"), RadTextBox)
                    rtbPOSCode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlaceOfService.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbPOSCode As RadTextBox = TryCast(edititem("POS_CODE").FindControl("rtbPOSCode"), RadTextBox)
                    rtbPOSCode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgPlaceOfService_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlaceOfService.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlaceOfService_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlaceOfService.ItemInserted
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

    Protected Sub rgPlaceOfService_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlaceOfService.ItemUpdated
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


    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgPlaceOfService.MasterTableView.GetColumn("POS_CODE").CurrentFilterValue = "" Then
            rgPlaceOfService.MasterTableView.GetColumn("POS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlaceOfService.MasterTableView.GetColumn("POS_CODE").CurrentFilterValue = "" Then
            rgPlaceOfService.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsPlaceOfService_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlaceOfService.Inserted
        If e.Exception Is Nothing Then
            POSkey = DirectCast(e.Entity, AdmClaimCodeModel.PLACE_OF_SERVICES).POS_ID
        End If
    End Sub

    Protected Sub edsPlaceOfService_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlaceOfService.Inserting
        Dim l_PlaceOfService = TryCast(e.Entity, AdmClaimCodeModel.PLACE_OF_SERVICES)
        If l_PlaceOfService IsNot Nothing Then
            l_PlaceOfService.POS_CODE = l_PlaceOfService.POS_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsPlaceOfService_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlaceOfService.Selecting
        If rgPlaceOfService.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPlaceOfService, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPlaceOfService_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlaceOfService.Updated
        If e.Exception Is Nothing Then
            POSkey = DirectCast(e.Entity, AdmClaimCodeModel.PLACE_OF_SERVICES).POS_ID
        End If
    End Sub

    Protected Sub rgPlaceOfService_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlaceOfService.PreRender
        If POSkey = "" Then
            If rgPlaceOfService.Items.Count > 0 And rgPlaceOfService.EditIndexes.Count = 0 And Not rgPlaceOfService.MasterTableView.IsItemInserted And rgPlaceOfService.SelectedIndexes.Count = 0 Then
                rgPlaceOfService.Items(0).Selected = True
                rgPlaceOfService.SelectedIndexes.Add(0)
            End If
        Else
            If rgPlaceOfService.MasterTableView.FindItemByKeyValue("POS_ID", Convert.ToInt32(POSkey)) IsNot Nothing Then
                rgPlaceOfService.MasterTableView.FindItemByKeyValue("POS_ID", Convert.ToInt32(POSkey)).Selected = True
            End If
        End If

        '' To show & hide filter
        If rgPlaceOfService.AllowFilteringByColumn Then
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlaceOfService.AllowFilteringByColumn Then
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlaceOfService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsPlaceOfService_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlaceOfService.Updating
        Dim l_PlaceOfService = TryCast(e.Entity, AdmClaimCodeModel.PLACE_OF_SERVICES)
        If l_PlaceOfService IsNot Nothing Then
            l_PlaceOfService.POS_CODE = l_PlaceOfService.POS_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub Admin_TypeOfService_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PlaceofSerCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PlaceofSerCol Is GridTemplateColumn Then
                Dim PlaceOfSerClmn As GridTemplateColumn = TryCast(PlaceofSerCol, GridTemplateColumn)
                PlaceOfSerClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
