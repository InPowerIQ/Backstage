'=================================================================
''Purpose: To set the Rejection Reason code for Claims
''====================================================================================
'    Who               When                  What
''--------           ------------        ----------------------
'' Anupriya           06-Mar-2015            Initial 
'' 
'' Nandhinidevi       13-sep-2016            Added Stylesheet
''=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Claims_RejectionCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim RejectionCode As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsRejectionCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsImageModel")
        hfRowSelect.Value = ""
    End Sub

    Protected Sub rgRejectionCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRejectionCodes.ItemCommand

        ''while insert and edit to select a record
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                RejectionCode = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ATT_REJ_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            RejectionCode = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgRejectionCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgRejectionCodes)
            rgRejectionCodes.MasterTableView.ClearSelectedItems()

        End If


        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfRowSelect.Value = "yes"
            rgRejectionCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRejectionCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgRejectionCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgRejectionCodes)
            rgRejectionCodes.Rebind()
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRejectionCodes.AllowFilteringByColumn = False
            rgRejectionCodes.Rebind()
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRejectionCodes)
        End If

    End Sub

    Protected Sub rgRejectionCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRejectionCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgRejectionCodes.EditIndexes.Count > 0 Or rgRejectionCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("RejectionCodeEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("RejectionDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkRejection As LinkButton = DirectCast(cmdItem.FindControl("lnkRejection"), LinkButton)
                lnkRejection.Text = "Edit Rejection Reason: " + DataBinder.Eval(e.Item.DataItem, "ATT_REJ_CODE").ToString
                lnkRejection.OnClientClick = "return false"
                lnkRejection.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkRejection"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRejectionCodes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("ATT_REJ_CODE").FindControl("rtbRejectionCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRejectionCodes.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("ATT_REJ_CODE").FindControl("rtbRejectionCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgRejectionCodes.MasterTableView.GetColumn("ATT_REJ_CODE").CurrentFilterValue = "" Then
            rgRejectionCodes.MasterTableView.GetColumn("ATT_REJ_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRejectionCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRejectionCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsRejectionCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRejectionCodes.Selecting
        '' Filter Case sensitive changes
        If rgRejectionCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRejectionCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsRejectionCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRejectionCodes.Inserted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            RejectionCode = DirectCast(e.Entity, ClaimsImageModel.ATTACHMENT_REJECTION_CODES).ATT_REJ_ID
        End If
    End Sub

    Protected Sub edsRejectionCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRejectionCodes.Updated

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            RejectionCode = DirectCast(e.Entity, ClaimsImageModel.ATTACHMENT_REJECTION_CODES).ATT_REJ_ID
        End If
    End Sub

    Protected Sub edsRejectionCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsRejectionCodes.Updating
        Dim l_title As ClaimsImageModel.ATTACHMENT_REJECTION_CODES = TryCast(e.Entity, ClaimsImageModel.ATTACHMENT_REJECTION_CODES)
        l_title.ATT_REJ_CODE = l_title.ATT_REJ_CODE.Trim
    End Sub

    Protected Sub rgRejectionCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgRejectionCodes.PreRender

        If RejectionCode = "" Then
            If rgRejectionCodes.Items.Count > 0 And rgRejectionCodes.EditIndexes.Count = 0 And Not rgRejectionCodes.MasterTableView.IsItemInserted And rgRejectionCodes.SelectedIndexes.Count = 0 Then
                rgRejectionCodes.Items(0).Selected = True
                rgRejectionCodes.SelectedIndexes.Add(0)
                rgRejectionCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRejectionCodes.MasterTableView.FindItemByKeyValue("ATT_REJ_ID", Convert.ToInt32(RejectionCode)) IsNot Nothing Then
                rgRejectionCodes.MasterTableView.FindItemByKeyValue("ATT_REJ_ID", Convert.ToInt32(RejectionCode)).Selected = True
            End If
        End If
        If rgRejectionCodes.AllowFilteringByColumn Then
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRejectionCodes.AllowFilteringByColumn Then
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRejectionCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgRejectionCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRejectionCodes.ItemInserted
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

    Protected Sub rgRejectionCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRejectionCodes.ItemUpdated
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

    Protected Sub rgRejectionCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRejectionCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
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

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
