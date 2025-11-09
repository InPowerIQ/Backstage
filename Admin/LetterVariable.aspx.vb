'========================================================================
' Purpose : Letter Variables
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------
''   Saranya       10-Oct-14        Initial 
''
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma             05-Aug-2015    Functionalities & Alignments 
''  Uma             08-Oct-15      AdmClaimsModel Added
''  Karthik         03-Nov-15      Done changes for case sensitivity while filtering in entity grid, disabled entire page reload while filtering in context grid in radwindow.
''  Ramsekar.K      20-Jun-16      Revisit Page. 
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_LetterVariable
    Inherits System.Web.UI.Page
    Dim LVkey As String
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        rwFindLetterContext.VisibleOnPageLoad = False
        edsFindLetterContext.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        edsLetterContext.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        edsLetterVariables.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
    End Sub

    Protected Sub rgLetterContext_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLetterContext.ItemCommand
        If e.CommandName = "RowClick" Then
            rgLetterVariables.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each LetterVarCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf LetterVarCol Is GridColumn Then
                Dim LetterVarClmn As GridColumn = TryCast(LetterVarCol, GridColumn)
                LetterVarClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgLetterContext_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLetterContext.ItemDataBound
        If rgLetterContext.MasterTableView.Items.Count <> 0 And rgLetterContext.MasterTableView.IsItemInserted <> True Then
            If rgLetterContext.SelectedIndexes.Count = 0 Then
                rgLetterContext.SelectedIndexes.Add(0)
                rgLetterContext.MasterTableView.Items(0).Selected = True
                e.Item.FireCommandEvent("RowClick", "")
            End If
        End If
    End Sub

    Protected Sub edsLetterVariables_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLetterVariables.Inserted
        If e.Exception Is Nothing Then
            LVkey = DirectCast(e.Entity, AdmClaimsModel.LETTER_VARIABLE_REFS).LET_VAR_ID
        End If
    End Sub

    Protected Sub edsLetterVariables_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsLetterVariables.Selecting
        If rgLetterVariables.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgLetterVariables, e.DataSource.Where).ToUpper
        End If
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.LET_CON_ID=" & If(rgLetterContext.SelectedValue Is Nothing, "0", rgLetterContext.SelectedValue)
    End Sub

    Protected Sub edsLetterContext_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsLetterContext.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.LET_CON_ID=" & hfLetterid.Value
    End Sub

    Protected Sub rgLetterVariables_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLetterVariables.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                LVkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("LET_VAR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            LVkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgLetterVariables.AllowFilteringByColumn = True
            ClearFilterExpression(rgLetterVariables)
            rgLetterVariables.Rebind()
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLetterVariables.AllowFilteringByColumn = False
            rgLetterVariables.Rebind()
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLetterVariables)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgLetterVariables)
            rgLetterVariables.AllowFilteringByColumn = False
            rgLetterVariables.Rebind()
        End If
    End Sub

    Protected Sub rgLetterVariables_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLetterVariables.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgLetterVariables.EditIndexes.Count > 0 Or rgLetterVariables.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditLetterVariableRefs").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteLetterVariableRefs").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Letter Variable : " + DataBinder.Eval(e.Item.DataItem, "LET_VAR_NAME").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLetterVariables.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISPLAY_ORDER").FindControl("rntbDisplayOrder"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLetterVariables.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISPLAY_ORDER").FindControl("rntbDisplayOrder"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgLetterVariables_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLetterVariables.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgLetterVariables_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLetterVariables.ItemInserted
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

    Protected Sub rgLetterVariables_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLetterVariables.ItemUpdated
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

    Protected Sub rgLetterVariables_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLetterVariables.PreRender
        If LVkey = "" Then
            If rgLetterVariables.Items.Count > 0 And rgLetterVariables.EditIndexes.Count = 0 And Not rgLetterVariables.MasterTableView.IsItemInserted And rgLetterVariables.SelectedIndexes.Count = 0 Then
                rgLetterVariables.Items(0).Selected = True
                rgLetterVariables.SelectedIndexes.Add(0)
            End If
        Else
            If rgLetterVariables.MasterTableView.FindItemByKeyValue("LET_VAR_ID", Convert.ToInt32(LVkey)) IsNot Nothing Then
                rgLetterVariables.MasterTableView.FindItemByKeyValue("LET_VAR_ID", Convert.ToInt32(LVkey)).Selected = True
            End If
        End If

        If rgLetterVariables.EditIndexes.Count = 1 Or rgLetterVariables.MasterTableView.IsItemInserted Then
            rgLetterVariables.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgLetterVariables.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgLetterVariables.AllowFilteringByColumn Then
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgLetterVariables.AllowFilteringByColumn Then
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLetterVariables.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsLetterVariables_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLetterVariables.Updated
        If e.Exception Is Nothing Then
            LVkey = DirectCast(e.Entity, AdmClaimsModel.LETTER_VARIABLE_REFS).LET_VAR_ID
        End If
    End Sub

    Protected Sub edsFindLetterContext_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFindLetterContext.Selecting
        If rgFindLetterContext.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFindLetterContext, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub btnLetterVariable_Click(sender As Object, e As System.EventArgs) Handles btnLetterVariable.Click
        ClearFilterExpression(rgFindLetterContext)
        rgFindLetterContext.MasterTableView.FilterExpression = ""
        rgFindLetterContext.Rebind()
        rgLetterContext.Rebind()
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgLetterVariables.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgLetterVariables.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgLetterVariables.MasterTableView.GetColumn("LET_VAR_NAME").CurrentFilterValue = "" Then
            rgLetterVariables.MasterTableView.GetColumn("LET_VAR_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFindLetterContext.MasterTableView.GetColumn("LET_CON_CODE").CurrentFilterValue = "" Then
            rgFindLetterContext.MasterTableView.GetColumn("LET_CON_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgFindLetterContext.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgFindLetterContext.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Admin_LetterVariable_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
