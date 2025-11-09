'========================================================================
' Purpose : To Create EOB Comments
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
''  Uma            22-Jul-2015    Functionalities & Alignments 
''
'' Anupriya        06-Oct-2015     Model Name = ClaimCodeModel
''
'' Saranya. A      09-Jun-2016    Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_EOBComments
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim ECkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsEOBComments.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each EOBCommentscol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf EOBCommentscol Is GridTemplateColumn Then
                Dim EOBCommentsClmn As GridTemplateColumn = TryCast(EOBCommentscol, GridTemplateColumn)
                EOBCommentsClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEOBComments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEOBComments.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkFlag As CheckBox = DirectCast(e.Item.FindControl("chkFlag"), CheckBox)
            edsEOBComments.InsertParameters("SEND_EOB_FLAG").DefaultValue = IIf(chkFlag.Checked = True, "Y", "N")

            edsEOBComments.UpdateParameters("SEND_EOB_FLAG").DefaultValue = IIf(chkFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ECkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EOB_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ECkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEOBComments.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEOBComments.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgEOBComments.AllowFilteringByColumn = False
            ClearFilterExpression(rgEOBComments)
            rgEOBComments.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgEOBComments.AllowFilteringByColumn = True
            ClearFilterExpression(rgEOBComments)
            rgEOBComments.Rebind()
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEOBComments.AllowFilteringByColumn = False
            rgEOBComments.Rebind()
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEOBComments)
        End If

    End Sub

    Protected Sub rgEOBComments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEOBComments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgEOBComments.EditIndexes.Count > 0 Or rgEOBComments.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EOBCommentsEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("EOBCommentsDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit EOB Comment Code: " + DataBinder.Eval(e.Item.DataItem, "EOB_CODE").ToString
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgEOBComments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEOBCode As RadTextBox = TryCast(edititem("EOB_CODE").FindControl("rtbEOBCode"), RadTextBox)
                rtbEOBCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgEOBComments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbEOBCode As RadTextBox = TryCast(edititem("EOB_CODE").FindControl("rtbEOBCode"), RadTextBox)
                rtbEOBCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgEOBComments_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEOBComments.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEOBComments_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEOBComments.ItemInserted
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

    Protected Sub rgEOBComments_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEOBComments.ItemUpdated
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
        If rgEOBComments.MasterTableView.GetColumn("EOB_CODE").CurrentFilterValue = "" Then
            rgEOBComments.MasterTableView.GetColumn("EOB_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgEOBComments.MasterTableView.GetColumn("EOB_COMMENT").CurrentFilterValue = "" Then
            rgEOBComments.MasterTableView.GetColumn("EOB_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsEOBComments_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEOBComments.Inserted
        If e.Exception Is Nothing Then
            ECkey = DirectCast(e.Entity, ClaimCodeModel.EOB_COMMENTS).EOB_ID
        End If
    End Sub

    Protected Sub edsEOBComments_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEOBComments.Updated
        If e.Exception Is Nothing Then
            ECkey = DirectCast(e.Entity, ClaimCodeModel.EOB_COMMENTS).EOB_ID
        End If
    End Sub

    Protected Sub edsEOBComments_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEOBComments.Inserting
        If e.Exception Is Nothing Then
            Dim l_EOBComments = TryCast(e.Entity, ClaimCodeModel.EOB_COMMENTS)
            l_EOBComments.EOB_CODE = l_EOBComments.EOB_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsEOBComments_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEOBComments.Updating
        If e.Exception Is Nothing Then
            Dim l_EOBComments = TryCast(e.Entity, ClaimCodeModel.EOB_COMMENTS)
            l_EOBComments.EOB_CODE = l_EOBComments.EOB_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsEOBComments_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEOBComments.Selecting
        If rgEOBComments.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgEOBComments, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgEOBComments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEOBComments.PreRender
        If ECkey = "" Then
            If rgEOBComments.Items.Count > 0 And rgEOBComments.EditIndexes.Count = 0 And Not rgEOBComments.MasterTableView.IsItemInserted And rgEOBComments.SelectedIndexes.Count = 0 Then
                rgEOBComments.Items(0).Selected = True
                rgEOBComments.SelectedIndexes.Add(0)
                rgEOBComments.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgEOBComments.MasterTableView.FindItemByKeyValue("EOB_ID", Convert.ToInt32(ECkey)) IsNot Nothing Then
                rgEOBComments.MasterTableView.FindItemByKeyValue("EOB_ID", Convert.ToInt32(ECkey)).Selected = True
            End If
        End If

        If rgEOBComments.AllowFilteringByColumn Then
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEOBComments.AllowFilteringByColumn Then
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEOBComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
