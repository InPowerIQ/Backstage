'========================================================================
' Purpose : Pre-Cert Contact Types
''=======================================================================
''=======================================================================
' Who             When           What
''--------        -------        ----------------------
''Yogalakshmi     10-Oct-14      Initial 
'' Sethupathi     08-oct-2015    ClaimCodesEntities
''  Karthik       02-Nov-2015    Done changes for case sensitivity while filtering in entity grid, implemented show/hide filter.
''  Ramsekar      20-Jun-2016    Revisit Page.  
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_Pre_CertContactTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ConTypID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPreCertContactTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPreCertContactTypes.MasterTableView.GetColumn("PRE_CON_TYP_CODE").CurrentFilterValue = "" Then
            rgPreCertContactTypes.MasterTableView.GetColumn("PRE_CON_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPreCertContactTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPreCertContactTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgPreCertContactTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPreCertContactTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ConTypID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRE_CON_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ConTypID = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgPreCertContactTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgPreCertContactTypes)
            rgPreCertContactTypes.Rebind()
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPreCertContactTypes.AllowFilteringByColumn = False
            rgPreCertContactTypes.Rebind()
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPreCertContactTypes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgPreCertContactTypes)
            rgPreCertContactTypes.AllowFilteringByColumn = False
            rgPreCertContactTypes.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ContactTypeCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ContactTypeCol Is GridTemplateColumn Then
                Dim ContactTypeClmn As GridTemplateColumn = TryCast(ContactTypeCol, GridTemplateColumn)
                ContactTypeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPreCertContactTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPreCertContactTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgPreCertContactTypes.EditIndexes.Count > 0 Or rgPreCertContactTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("PreCertContactTypesEdit").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("PreCertContactTypesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Pre-Cert Contact Type : " + DataBinder.Eval(e.Item.DataItem, "PRE_CON_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If
        
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPreCertContactTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PRE_CON_TYP_CODE").FindControl("rtbConTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
       
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPreCertContactTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PRE_CON_TYP_CODE").FindControl("rtbConTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsPreCertContactTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreCertContactTypes.Inserted
        If e.Exception Is Nothing Then
            ConTypID = DirectCast(e.Entity, ClaimCodeModel.PRE_CERT_CONTACT_TYPES).PRE_CON_TYP_ID
        End If
    End Sub

    Protected Sub edsPreCertContactTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPreCertContactTypes.Selecting
        If rgPreCertContactTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPreCertContactTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPreCertContactTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreCertContactTypes.Updated
        If e.Exception Is Nothing Then
            ConTypID = DirectCast(e.Entity, ClaimCodeModel.PRE_CERT_CONTACT_TYPES).PRE_CON_TYP_ID
        End If
    End Sub

    Protected Sub rgPreCertContactTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPreCertContactTypes.ItemInserted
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

    Protected Sub rgPreCertContactTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPreCertContactTypes.ItemUpdated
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

    Protected Sub rgPreCertContactTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPreCertContactTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPreCertContactTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPreCertContactTypes.PreRender
        If ConTypID = "" Then
            If rgPreCertContactTypes.Items.Count > 0 And rgPreCertContactTypes.EditIndexes.Count = 0 And Not rgPreCertContactTypes.MasterTableView.IsItemInserted And rgPreCertContactTypes.SelectedIndexes.Count = 0 Then
                rgPreCertContactTypes.Items(0).Selected = True
                rgPreCertContactTypes.SelectedIndexes.Add(0)
            End If
        Else
            If rgPreCertContactTypes.MasterTableView.FindItemByKeyValue("PRE_CON_TYP_ID", Convert.ToInt32(ConTypID)) IsNot Nothing Then
                rgPreCertContactTypes.MasterTableView.FindItemByKeyValue("PRE_CON_TYP_ID", Convert.ToInt32(ConTypID)).Selected = True
            End If
        End If

        If rgPreCertContactTypes.EditIndexes.Count = 1 Or rgPreCertContactTypes.MasterTableView.IsItemInserted Then
            rgPreCertContactTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPreCertContactTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgPreCertContactTypes.AllowFilteringByColumn Then
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPreCertContactTypes.AllowFilteringByColumn Then
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPreCertContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_Pre_CertContactTypes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
