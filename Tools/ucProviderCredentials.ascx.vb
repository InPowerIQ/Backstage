'========================================================================
' Purpose :  To set  the Credentials for Provider
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           ------------        ----------------------
'' Anupriya           16-Apr-2015           Initial 
''  
''Anupriya           13-Oct-2015           Added New Claims ProviderModel
''=======================================================================
' Need to Pass Parameters to this  hidden fields.
'
' hfPtyProviderCredential     ---   Need to pass value of selected provider pty id
'=====================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucProviderCredentials
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsProviderCredentials.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsProviderModel")
        sdsCredentialtype.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Request("Context") = "View" Then
            rgProviderCredentials.MasterTableView.Columns.FindByUniqueName("EditProvCredenColumn").Visible = False
            rgProviderCredentials.MasterTableView.Columns.FindByUniqueName("columnDeleteCode").Visible = False
        End If
    End Sub

    Protected Sub rgProviderCredentials_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProviderCredentials.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProviderCredentials.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("EditProvCredenColumn").Controls(0), ImageButton).Visible = False
            End If

            Dim imgEdit As ImageButton = TryCast(dataItem("EditProvCredenColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgProviderCredentials.EditIndexes.Count > 0 Or rgProviderCredentials.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("columnDeleteCode").Controls(0), ImageButton).Visible = False
                End If
            End If

                If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("columnDeleteCode").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Credential - {0}?');", TryCast(dataItem.FindControl("lbldispPtyCre"), Label).Text)
                End If

            End If

            ''For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProviderCredentials.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If

            ''For Tab key Purpose while updating
            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProviderCredentials.MasterTableView.IsItemInserted Then
                    Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgProviderCredentials, "Credentials")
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

    Protected Sub edsProviderCredentials_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProviderCredentials.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.pty_id =" & If(hfPtyProviderCredential.Value = "", "0", hfPtyProviderCredential.Value)
    End Sub

    Protected Sub rgProviderCredentials_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProviderCredentials.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProviderCredentials_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProviderCredentials.ItemInserted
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

    Protected Sub rgProviderCredentials_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProviderCredentials.ItemUpdated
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

    Protected Sub rgProviderCredentials_PreRender(sender As Object, e As System.EventArgs) Handles rgProviderCredentials.PreRender
        If rgProviderCredentials.MasterTableView.Items.Count <> 0 And rgProviderCredentials.MasterTableView.IsItemInserted <> True Then
            If rgProviderCredentials.SelectedIndexes.Count = 0 Then
                rgProviderCredentials.SelectedIndexes.Add(0)
                rgProviderCredentials.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgProviderCredentials.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgProviderCredentials.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub
End Class
