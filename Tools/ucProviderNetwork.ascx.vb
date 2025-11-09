'========================================================================
' Purpose :  To set  the Network for Provider
''=======================================================================
''=======================================================================
'    Who                 When                  What
''--------           ------------        ----------------------
'' Anupriya            02-Apr-2015           Initial 
''
''Anupriya             13-Oct-2015          Added New Claims ProviderModel
''=======================================================================
' Need to Pass Parameters to this  hidden fields.
'
' hfPtyProviderNetwork     ---   Need to pass value of selected provider pty id
'=====================================================================================

Imports Telerik.Web.UI

Partial Class Tools_ucProviderNetwork
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsProviderNetwork.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsProviderModel")
        sdsNetworkView.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        If Request("Context") = "View" Then
            rgProviderNetwork.MasterTableView.Columns.FindByUniqueName("EditProvdateColumn").Visible = False
            rgProviderNetwork.MasterTableView.Columns.FindByUniqueName("columnDeletePartyNum").Visible = False
        End If
    End Sub

    Protected Sub rgProviderNetwork_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProviderNetwork.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProviderNetwork.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditProvdateColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgProviderNetwork.EditIndexes.Count > 0 Or rgProviderNetwork.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("columnDeletePartyNum").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Network Effective/Termination Date "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("columnDeletePartyNum").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the  Party Num - {0}?');", TryCast(dataItem.FindControl("lbldispPtyNum"), Label).Text)
            End If
            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Network"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProviderNetwork.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                'TryCast(item.FindControl("rcbPartyNum"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProviderNetwork.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                'TryCast(item.FindControl("rcbPartyNum"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem Then

            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("lblEditPartyType"), Label).Text = DataBinder.Eval(e.Item.DataItem, "PARTIES.PTY_NUM").ToString
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgProviderNetwork, "Network")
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

    Protected Sub rgProviderNetwork_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProviderNetwork.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProviderNetwork_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProviderNetwork.ItemInserted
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

    Protected Sub rgProviderNetwork_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProviderNetwork.ItemUpdated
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

    Protected Sub rgProviderNetwork_PreRender(sender As Object, e As System.EventArgs) Handles rgProviderNetwork.PreRender
        If rgProviderNetwork.MasterTableView.Items.Count <> 0 And rgProviderNetwork.MasterTableView.IsItemInserted <> True Then
            If rgProviderNetwork.SelectedIndexes.Count = 0 Then
                rgProviderNetwork.SelectedIndexes.Add(0)
                rgProviderNetwork.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsProviderNetwork_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProviderNetwork.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PTY_ID_PROVIDER=" & If(hfPtyProviderNetwork.Value = "", "0", hfPtyProviderNetwork.Value)

    End Sub
End Class
