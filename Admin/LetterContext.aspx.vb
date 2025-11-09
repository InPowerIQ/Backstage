'========================================================================
' Purpose : Letter Context
''=======================================================================
''=======================================================================
'    Who             When           What
''--------          -------      ------------------
''   Saranya       10-Oct-14        Initial 
''
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            24-jul-15      Functionalities & Alignments   
''  Siddharth      06-oct-15      Create a separate model for performance issue. 
'' Saranya. A      21-Jun-2016    Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_LetterContext
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim LCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsLetterContext.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each LetterContextcol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf LetterContextcol Is GridTemplateColumn Then
                Dim LetterContextClmn As GridTemplateColumn = TryCast(LetterContextcol, GridTemplateColumn)
                LetterContextClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgLetterContext_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLetterContext.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                LCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("LET_CON_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            LCkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgLetterContext.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgLetterContext.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgLetterContext.AllowFilteringByColumn = False
            ClearFilterExpression(rgLetterContext)
            rgLetterContext.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgLetterContext.AllowFilteringByColumn = True
            ClearFilterExpression(rgLetterContext)
            rgLetterContext.Rebind()
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgLetterContext.AllowFilteringByColumn = False
            rgLetterContext.Rebind()
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgLetterContext)
        End If
    End Sub

    Protected Sub rgLetterContext_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgLetterContext.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgLetterContext.EditIndexes.Count > 0 Or rgLetterContext.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("LetterContextEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("LetterContextdelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Letter Context: " + DataBinder.Eval(e.Item.DataItem, "LET_CON_CODE").ToString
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

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgLetterContext.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("LET_CON_CODE").FindControl("rtbContextCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgLetterContext.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem("LET_CON_CODE").FindControl("rtbContextCode"), RadTextBox).Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgLetterContext_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgLetterContext.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub


    Protected Sub rgLetterContext_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgLetterContext.ItemInserted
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

    Protected Sub rgLetterContext_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgLetterContext.ItemUpdated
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
        If rgLetterContext.MasterTableView.GetColumn("LET_CON_CODE").CurrentFilterValue = "" Then
            rgLetterContext.MasterTableView.GetColumn("LET_CON_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgLetterContext.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgLetterContext.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgLetterContext.MasterTableView.GetColumn("CONTEXT_FUNCTION").CurrentFilterValue = "" Then
            rgLetterContext.MasterTableView.GetColumn("CONTEXT_FUNCTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsLetterContext_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLetterContext.Inserted
        If e.Exception Is Nothing Then
            LCkey = DirectCast(e.Entity, AdmClaimsModel.LETTER_CONTEXTS).LET_CON_ID
        End If
    End Sub

    Protected Sub edsLetterContext_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsLetterContext.Inserting
        Dim l_LetterContext = TryCast(e.Entity, AdmClaimsModel.LETTER_CONTEXTS)
        If l_LetterContext IsNot Nothing Then
            l_LetterContext.LET_CON_CODE = l_LetterContext.LET_CON_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsLetterContext_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsLetterContext.Updating
        Dim l_LetterContext = TryCast(e.Entity, AdmClaimsModel.LETTER_CONTEXTS)
        If l_LetterContext IsNot Nothing Then
            l_LetterContext.LET_CON_CODE = l_LetterContext.LET_CON_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsLetterContext_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsLetterContext.Selecting
        If rgLetterContext.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgLetterContext, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsLetterContext_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsLetterContext.Updated
        If e.Exception Is Nothing Then
            LCkey = DirectCast(e.Entity, AdmClaimsModel.LETTER_CONTEXTS).LET_CON_ID
        End If
    End Sub

    Protected Sub rgLetterContext_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgLetterContext.PreRender
        If LCkey = "" Then
            If rgLetterContext.Items.Count > 0 And rgLetterContext.EditIndexes.Count = 0 And Not rgLetterContext.MasterTableView.IsItemInserted And rgLetterContext.SelectedIndexes.Count = 0 Then
                rgLetterContext.Items(0).Selected = True
                rgLetterContext.SelectedIndexes.Add(0)
            End If
        Else
            If rgLetterContext.MasterTableView.FindItemByKeyValue("LET_CON_ID", Convert.ToInt32(LCkey)) IsNot Nothing Then
                rgLetterContext.MasterTableView.FindItemByKeyValue("LET_CON_ID", Convert.ToInt32(LCkey)).Selected = True
            End If
        End If

        If rgLetterContext.AllowFilteringByColumn Then
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgLetterContext.AllowFilteringByColumn Then
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgLetterContext.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
