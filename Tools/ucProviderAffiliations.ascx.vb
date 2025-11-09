'========================================================================
' Purpose :  To set  the Affiliations for Provider
''=======================================================================
''=======================================================================
'    Who               When                  What
''--------           ------------        ----------------------
'' Anupriya          08-Apr-2015             Initial 
''
''Anupriya             13-Oct-2015          Added New Claims ProviderModel
''=======================================================================
' Need to Pass Parameters to this  hidden fields.
'
' hfPtyProviderAffiliations     ---   Need to pass value of selected provider pty id
'=====================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucProviderAffiliations
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsProviderAffiliations.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsProviderModel")
        If Request("Context") = "View" Then
            rgProviderAffiliations.MasterTableView.Columns.FindByUniqueName("EditProvAffColumn").Visible = False
            rgProviderAffiliations.MasterTableView.Columns.FindByUniqueName("columnDeletePartyNum").Visible = False
        End If
    End Sub

    Protected Sub rgProviderAffiliations_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProviderAffiliations.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProviderAffiliations.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditProvAffColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgProviderAffiliations.EditIndexes.Count > 0 Or rgProviderAffiliations.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("columnDeletePartyNum").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Affiliation " + DataBinder.Eval(e.Item.DataItem, "PARTIES.FID_SSN").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("columnDeletePartyNum").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the  TIN  - {0}?');", TryCast(dataItem.FindControl("lbldispPtyNum"), Label).Text)
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Affiliation"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProviderAffiliations.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProviderAffiliations.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgProviderAffiliations, "Affiliation")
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

    Protected Sub edsProviderAffiliations_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProviderAffiliations.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.pty_id_provider=" & If(hfPtyProviderAffiliations.Value = "", "0", hfPtyProviderAffiliations.Value)
    End Sub
    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgProviderAffiliations.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgProviderAffiliations.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgProviderAffiliations.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgProviderAffiliations.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgProviderAffiliations.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgProviderAffiliations_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProviderAffiliations.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProviderAffiliations_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProviderAffiliations.ItemInserted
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

    Protected Sub rgProviderAffiliations_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProviderAffiliations.ItemUpdated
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

    Protected Sub rgProviderAffiliations_PreRender(sender As Object, e As System.EventArgs) Handles rgProviderAffiliations.PreRender
        If rgProviderAffiliations.MasterTableView.Items.Count <> 0 And rgProviderAffiliations.MasterTableView.IsItemInserted <> True Then
            If rgProviderAffiliations.SelectedIndexes.Count = 0 Then
                rgProviderAffiliations.SelectedIndexes.Add(0)
                rgProviderAffiliations.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub
End Class
