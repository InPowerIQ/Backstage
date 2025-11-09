''=================================================================================
'' Purpose :  To add Benefit Codes

'' Who               When           What
''--------           ---------      ---------------------------------------------------
''Santhi             17-Oct-14      Initial
''Ramsekar           16-Sep-15      Added OnClientKeyPressing for ComboBox
''Revathy            06-Oct-15     Made Change of Admin Model in to ClaimsCodesModel
''
'Saranya. A          15-Jun-2016           Revisit
''=================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_BenefitCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim BenCode As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsBenefitCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsIneligibleCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each BenefitCodescol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf BenefitCodescol Is GridTemplateColumn Then
                Dim BenefitCodesClmn As GridTemplateColumn = TryCast(BenefitCodescol, GridTemplateColumn)
                BenefitCodesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgBenefitCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBenefitCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BenCode = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BEN_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            BenCode = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgBenefitCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBenefitCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgBenefitCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgBenefitCodes)
            rgBenefitCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgBenefitCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgBenefitCodes)
            rgBenefitCodes.Rebind()
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBenefitCodes.AllowFilteringByColumn = False
            rgBenefitCodes.Rebind()
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBenefitCodes)
        End If
    End Sub

    Protected Sub rgBenefitCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBenefitCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgBenefitCodes.EditIndexes.Count > 0 Or rgBenefitCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("BenefitCodeEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("BenefitDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Benefit Code : " + DataBinder.Eval(e.Item.DataItem, "BEN_CODE").ToString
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

            If Not e.Item.IsInEditMode Then
                Dim lblComments As Label = TryCast(e.Item.FindControl("lblComments"), Label)
                Dim lnkViewComments As LinkButton = TryCast(e.Item.FindControl("lnkViewComments"), LinkButton)

                lnkViewComments.Attributes.Add("Message", DataBinder.Eval(e.Item.DataItem, "INELIGIBLE_CODES.INE_COMMENT"))
                Dim Message As String = DataBinder.Eval(e.Item.DataItem, "INELIGIBLE_CODES.INE_COMMENT")
                If Message IsNot Nothing Then
                    If Message.Length > 50 Then
                        lblComments.Text = Message.Substring(0, 50)
                        lnkViewComments.Visible = True
                    Else
                        lblComments.Text = Message
                        lnkViewComments.Visible = False
                    End If
                End If
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBenefitCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("BEN_CODE").FindControl("rtbBenCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBenefitCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("BEN_CODE").FindControl("rtbBenCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgBenefitCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBenefitCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBenefitCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBenefitCodes.ItemInserted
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

    Protected Sub rgBenefitCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBenefitCodes.ItemUpdated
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

    Protected Sub edsBenefitCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenefitCodes.Inserted
        If e.Exception Is Nothing Then
            BenCode = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_CODES).BEN_ID
        End If
    End Sub

    Protected Sub edsBenefitCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBenefitCodes.Selecting
        If rgBenefitCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBenefitCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsBenefitCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenefitCodes.Updated
        If e.Exception Is Nothing Then
            BenCode = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_CODES).BEN_ID
        End If
    End Sub


    Protected Sub rgBenefitCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgBenefitCodes.PreRender
        If BenCode = "" Then
            If rgBenefitCodes.MasterTableView.Items.Count <> 0 And rgBenefitCodes.SelectedIndexes.Count = 0 And rgBenefitCodes.EditIndexes.Count = 0 And Not rgBenefitCodes.MasterTableView.IsItemInserted Then
                rgBenefitCodes.SelectedIndexes.Add(0)
                rgBenefitCodes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgBenefitCodes.MasterTableView.FindItemByKeyValue("BEN_ID", Convert.ToInt32(BenCode)) IsNot Nothing Then
                rgBenefitCodes.MasterTableView.FindItemByKeyValue("BEN_ID", Convert.ToInt32(BenCode)).Selected = True
            End If
        End If

        If rgBenefitCodes.AllowFilteringByColumn Then
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBenefitCodes.AllowFilteringByColumn Then
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgBenefitCodes.MasterTableView.GetColumn("BEN_CODE").CurrentFilterValue = "" Then
            rgBenefitCodes.MasterTableView.GetColumn("BEN_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenefitCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgBenefitCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenefitCodes.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterValue = "" Then
            rgBenefitCodes.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenefitCodes.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_COMMENT").CurrentFilterValue = "" Then
            rgBenefitCodes.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub
End Class
