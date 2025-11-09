'========================================================================
' Purpose :  To set  the Class for Provider
''=======================================================================
''=======================================================================
'    Who                 When                  What
''--------           ------------        ----------------------
'' Anupriya            25-Mar-2015          Initial 
'' 
''Anupriya             13-Oct-2015          Added New Claims ProviderModel
''========================================================================
' Need to Pass Parameters to this  hidden fields.
'
' hfPtyProviderClass     ---   Need to pass value of selected provider pty id
'=====================================================================================

Imports Telerik.Web.UI

Partial Class Tools_ucProviderClass
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsProviderClassUsage.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsProviderModel")
        edsProviderClass.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimsProviderModel")
        If Request("Context") = "View" Then
            rgProviderClassUsage.MasterTableView.Columns.FindByUniqueName("EditProvCodeColumn").Visible = False
            rgProviderClassUsage.MasterTableView.Columns.FindByUniqueName("columnDeleteCode").Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgProviderClassUsage.MasterTableView.GetColumn("PROVIDER_CLASSES.PRV_CLS_CODE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgProviderClassUsage.MasterTableView.GetColumn("PROVIDER_CLASSES.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgProviderClassUsage_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgProviderClassUsage.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgProviderClassUsage.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditProvCodeColumn").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgProviderClassUsage.EditIndexes.Count > 0 Or rgProviderClassUsage.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("columnDeleteCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Specialty/Class: " + DataBinder.Eval(e.Item.DataItem, "PROVIDER_CLASSES.PRV_CLS_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")         
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Specialty/Class"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgProviderClassUsage.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbProviderClassCode"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgProviderClassUsage.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbProviderClassCode"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgProviderClassUsage, "Specialty/Class")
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

    Protected Sub rgProviderClassUsage_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProviderClassUsage.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProviderClassUsage_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProviderClassUsage.ItemInserted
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

    Protected Sub rgProviderClassUsage_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProviderClassUsage.ItemUpdated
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

    Protected Sub rgProviderClassUsage_PreRender(sender As Object, e As System.EventArgs) Handles rgProviderClassUsage.PreRender
        If rgProviderClassUsage.MasterTableView.Items.Count <> 0 And rgProviderClassUsage.MasterTableView.IsItemInserted <> True Then
            If rgProviderClassUsage.SelectedIndexes.Count = 0 Then
                rgProviderClassUsage.SelectedIndexes.Add(0)
                rgProviderClassUsage.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsProviderClassUsage_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProviderClassUsage.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += " it.pty_id =" & If(hfPtyProviderClass.Value = "", "0", hfPtyProviderClass.Value)
    End Sub


End Class
