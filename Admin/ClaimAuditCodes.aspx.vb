'=====================================================================================
'' Purpose : To get Admin/Claim Audit Codes
''
'' Modification History
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            13-Oct-2014           Initial
''  Siddharth            07-oct-2015           Create a new model for performance issues  
''  Karthik              02-Nov-2015           Done changes for case sensitivity while filtering in entity grid, implemented show/hide filter.
''  Sridevi K R          06-Jun-2016           Revisit
'====================================================================================
'' Grid Used
'' 1.rgClaimAdtCodes - EntityDataSource  - edsClaimAdtCodes
''
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ClaimAuditCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ClaimAuditId As String = ""


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsClaimAdtCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")

    End Sub

    Protected Sub rgClaimAdtCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimAdtCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ClaimAuditId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLM_ADT_COD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            ClaimAuditId = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgClaimAdtCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgClaimAdtCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgClaimAdtCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgClaimAdtCodes)
            rgClaimAdtCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgClaimAdtCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgClaimAdtCodes)
            rgClaimAdtCodes.Rebind()
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClaimAdtCodes.AllowFilteringByColumn = False
            rgClaimAdtCodes.Rebind()
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            rgClaimAdtCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgClaimAdtCodes)
            rgClaimAdtCodes.Rebind()
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ClmAuditCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ClmAuditCol Is GridTemplateColumn Then
                Dim ClaimAudColumn As GridTemplateColumn = TryCast(ClmAuditCol, GridTemplateColumn)
                ClaimAudColumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgClaimAdtCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimAdtCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgClaimAdtCodes.EditIndexes.Count > 0 Or rgClaimAdtCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("ibAddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddClmAuditCode"), LinkButton)
                linkinsbtn.Text = "Edit Claim Audit Code : " + DataBinder.Eval(e.Item.DataItem, "CLM_ADT_CODE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("ibAddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddClmAuditCode"), LinkButton)
                linkinsbtn.Text = "Add Claim Audit Code"
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgClaimAdtCodes.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("CLM_ADT_CODE").FindControl("rtbClmCode"), RadTextBox).Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClaimAdtCodes.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("CLM_ADT_CODE").FindControl("rtbClmCode"), RadTextBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub edsClaimAdtCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClaimAdtCodes.Inserted
        If e.Exception Is Nothing Then
            ClaimAuditId = DirectCast(e.Entity, AdmClaimsModel.CLAIM_AUDIT_CODES).CLM_ADT_COD_ID
        End If
    End Sub

    Protected Sub edsClaimAdtCodes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClaimAdtCodes.Inserting
        Dim l_ClaimAuditInsert = TryCast(e.Entity, AdmClaimsModel.CLAIM_AUDIT_CODES)
        If l_ClaimAuditInsert IsNot Nothing Then
            l_ClaimAuditInsert.CLM_ADT_CODE = l_ClaimAuditInsert.CLM_ADT_CODE.Trim
        End If
    End Sub

    Protected Sub edsClaimAdtCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClaimAdtCodes.Selecting
        If rgClaimAdtCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgClaimAdtCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsClaimAdtCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClaimAdtCodes.Updated
        If e.Exception Is Nothing Then
            ClaimAuditId = DirectCast(e.Entity, AdmClaimsModel.CLAIM_AUDIT_CODES).CLM_ADT_COD_ID
        End If
    End Sub

    Protected Sub edsClaimAdtCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClaimAdtCodes.Updating
        Dim l_ClaimAuditUpdate = TryCast(e.Entity, AdmClaimsModel.CLAIM_AUDIT_CODES)
        If l_ClaimAuditUpdate IsNot Nothing Then
            l_ClaimAuditUpdate.CLM_ADT_CODE = l_ClaimAuditUpdate.CLM_ADT_CODE.Trim
        End If
    End Sub

    Protected Sub rgClaimAdtCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClaimAdtCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClaimAdtCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClaimAdtCodes.ItemInserted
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

    Protected Sub rgClaimAdtCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClaimAdtCodes.ItemUpdated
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

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgClaimAdtCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgClaimAdtCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgClaimAdtCodes.MasterTableView.GetColumn("CLM_ADT_CODE").CurrentFilterValue = "" Then
            rgClaimAdtCodes.MasterTableView.GetColumn("CLM_ADT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgClaimAdtCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgClaimAdtCodes.PreRender
        If ClaimAuditId = "" Then
            If rgClaimAdtCodes.MasterTableView.Items.Count <> 0 And rgClaimAdtCodes.SelectedIndexes.Count = 0 And rgClaimAdtCodes.EditIndexes.Count = 0 And Not rgClaimAdtCodes.MasterTableView.IsItemInserted Then
                rgClaimAdtCodes.SelectedIndexes.Add(0)
                rgClaimAdtCodes.MasterTableView.Items(0).Selected = True


            End If
        Else
            If rgClaimAdtCodes.MasterTableView.FindItemByKeyValue("CLM_ADT_COD_ID", Convert.ToInt32(ClaimAuditId)) IsNot Nothing Then
                rgClaimAdtCodes.MasterTableView.FindItemByKeyValue("CLM_ADT_COD_ID", Convert.ToInt32(ClaimAuditId)).Selected = True

            End If
        End If
        If rgClaimAdtCodes.AllowFilteringByColumn Then
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClaimAdtCodes.AllowFilteringByColumn Then
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClaimAdtCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
