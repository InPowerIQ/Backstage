'========================================================================
''Purpose : To add Pre-Cert Admission Types 

''Who             When           What
''--------        -------        ----------------------
''Santhi        13-Oct-14        Initial   

''  Yogesh      10-Oct-2015     Changed the entity container name.
''
''Santhi        02-Nov-15       Changed RowSelect while add/edit and changed Filter functionalities
''
''  Palani      20-Jun-16       Revisit
''========================================================================
' Grid Used
' 1.  rgPreAdTypes  - EntityDataSource - edsPreAdmissionTypes
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PreCertAdmissionTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_PreAdID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPreAdmissionTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
    End Sub

    Protected Sub rgPreAdTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPreAdTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_PreAdID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PRE_ADM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PreAdID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPreAdTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPreAdTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgPreAdTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgPreAdTypes)
            rgPreAdTypes.Rebind()
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPreAdTypes.AllowFilteringByColumn = False
            rgPreAdTypes.Rebind()
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPreAdTypes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgPreAdTypes)
            rgPreAdTypes.AllowFilteringByColumn = False
            rgPreAdTypes.Rebind()
        End If
    End Sub

    Protected Sub rgPreAdTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPreAdTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("PreAdTypeEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgPreAdTypes.EditIndexes.Count > 0 Or rgPreAdTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PreAdTypeDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkPreCertAdTyp"), LinkButton).Text = "Edit Pre-Cert Admission Type : " + DataBinder.Eval(e.Item.DataItem, "PRE_ADM_CODE").ToString
                Dim lnkPreCertAdTyp As LinkButton = DirectCast(cmdItem.FindControl("lnkPreCertAdTyp"), LinkButton)
                lnkPreCertAdTyp.OnClientClick = "return false"
                lnkPreCertAdTyp.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkPreCertAdTyp As LinkButton = DirectCast(cmdItem.FindControl("lnkPreCertAdTyp"), LinkButton)
                lnkPreCertAdTyp.OnClientClick = "return false"
                lnkPreCertAdTyp.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPreAdTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPreAdTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPreAdTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPreAdTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPreAdTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPreAdTypes.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPreAdTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPreAdTypes.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPreAdTypes.MasterTableView.GetColumn("PRE_ADM_CODE").CurrentFilterValue = "" Then
            rgPreAdTypes.MasterTableView.GetColumn("PRE_ADM_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPreAdTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPreAdTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsPreAdmissionTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreAdmissionTypes.Inserted
        If e.Exception Is Nothing Then
            l_PreAdID = TryCast(e.Entity, AdmClaimsModel.PRE_ADMISSION_TYPES).PRE_ADM_ID
        End If
    End Sub

    Protected Sub edsPreAdmissionTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPreAdmissionTypes.Selecting
        If rgPreAdTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPreAdTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPreAdmissionTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPreAdmissionTypes.Updated
        If e.Exception Is Nothing Then
            l_PreAdID = TryCast(e.Entity, AdmClaimsModel.PRE_ADMISSION_TYPES).PRE_ADM_ID
        End If
    End Sub

    Protected Sub rgPreAdTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPreAdTypes.PreRender
        If l_PreAdID = "" Then
            If rgPreAdTypes.MasterTableView.Items.Count <> 0 And rgPreAdTypes.MasterTableView.IsItemInserted <> True Then
                If rgPreAdTypes.SelectedIndexes.Count = 0 And rgPreAdTypes.EditIndexes.Count = 0 Then
                    rgPreAdTypes.SelectedIndexes.Add(0)
                    rgPreAdTypes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgPreAdTypes.MasterTableView.FindItemByKeyValue("PRE_ADM_ID", Convert.ToInt32(l_PreAdID)) IsNot Nothing Then
                rgPreAdTypes.MasterTableView.FindItemByKeyValue("PRE_ADM_ID", Convert.ToInt32(l_PreAdID)).Selected = True
            End If
        End If

        If rgPreAdTypes.AllowFilteringByColumn Then
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPreAdTypes.AllowFilteringByColumn Then
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPreAdTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Gridfiltercolumn As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Gridfiltercolumn Is GridTemplateColumn Then
                Dim GridfilterTmpcolumn As GridTemplateColumn = TryCast(Gridfiltercolumn, GridTemplateColumn)
                GridfilterTmpcolumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

 Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
