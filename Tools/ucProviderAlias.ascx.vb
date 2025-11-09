'========================================================================
' Purpose :  To set the Alias for Provider
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           ------------        ----------------------
'' Anupriya          27-Apr-2015            Initial 
''  
''Anupriya           13-Oct-2015          Added New Claims ProviderModel
''=======================================================================
' Need to Pass Parameters to this  hidden fields.
'
' hfPtyProviderAlias     ---   Need to pass value of selected provider pty id
'=====================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucProviderAlias
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
  
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsAlias.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsProviderModel")
        edsAliasTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsProviderModel")
        If Request("Context") = "View" Then
            rgAlias.MasterTableView.Columns.FindByUniqueName("EditProvAliasColumn").Visible = False
            rgAlias.MasterTableView.Columns.FindByUniqueName("columnDeleteCode").Visible = False
        End If
    End Sub

    Protected Sub rgAlias_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAlias.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAlias.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditProvAliasColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgAlias.EditIndexes.Count > 0 Or rgAlias.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("columnDeleteCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Alias Type: " + DataBinder.Eval(e.Item.DataItem, "PARTY_ALIAS_TYPES.PTY_ALS_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("columnDeleteCode").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the  Alias - {0}?');", TryCast(dataItem.FindControl("lblProvClassCode"), Label).Text)
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Alias"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAlias.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbProviderAliasType"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAlias.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbProviderAliasType"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


        If Request("Context") = "View" Then
            BindViewPage(rgAlias, "Alias")
        End If

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Text = heading
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgAlias_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAlias.ItemInserted       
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

    Protected Sub rgAlias_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAlias.ItemUpdated      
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

    Protected Sub rgAlias_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAlias.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAlias_PreRender(sender As Object, e As System.EventArgs) Handles rgAlias.PreRender
        If rgAlias.MasterTableView.Items.Count <> 0 And rgAlias.MasterTableView.IsItemInserted <> True Then
            If rgAlias.SelectedIndexes.Count = 0 Then
                rgAlias.SelectedIndexes.Add(0)
                rgAlias.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgAlias.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAlias.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAlias.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub edsAlias_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAlias.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.pty_id =" & If(hfPtyProviderAlias.Value = "", "0", hfPtyProviderAlias.Value)
    End Sub

  
End Class
