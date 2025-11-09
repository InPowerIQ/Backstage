'=====================================================================================
'' Purpose : To get Admin/Party Types

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            13-Aug-2014           Initial
''
''  Shahithya            05-Oct-2015           Model Name = AdmGeneralModel
''
''  Malathy              02-Nov-2015           show filter, hide filter 
''                                             Filter case sensitive changes  
''
''  Poorna.K              13-Sep-2016          Add StyleSheet
''
'' K.K.PremKumar        29-Nov-2016             Revisit
'=====================================================================================
'' Grid used
' 1. rgPartyTypes - EntityDataSource - edsPartyTypes

'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PartyTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim PartyCode As String = ""
    Dim PartId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPartyTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub rgPartyTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPartyTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PartId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PartId = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPartyTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPartyTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPartyTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgPartyTypes)
            rgPartyTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPartyTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgPartyTypes)
            rgPartyTypes.Rebind()
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPartyTypes.AllowFilteringByColumn = False
            rgPartyTypes.Rebind()
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPartyTypes)
        End If
    End Sub

    Protected Sub rgPartyTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPartyTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPartyTypes.EditIndexes.Count > 0 Or rgPartyTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditPartyType").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeletePartyType").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Party Type : " + DataBinder.Eval(e.Item.DataItem, "PTY_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Party Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPartyTypes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPartyTypes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("PTY_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If
       
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsPartyTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_PartyTypes = TryCast(e.Entity, AdmGeneralModel.PARTY_TYPES)
        If l_PartyTypes IsNot Nothing Then
            l_PartyTypes.PTY_TYP_CODE = l_PartyTypes.PTY_TYP_CODE.Trim
        End If
    End Sub

    '' To check referential integrity while deleting a record
    Protected Sub rgPartyTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPartyTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    ''Unique Constraint validation while inserting in Party Types
    Protected Sub rgPartyTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPartyTypes.ItemInserted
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

    ''Unique Constraint validation while Updateing in Party Types
    Protected Sub rgPartyTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPartyTypes.ItemUpdated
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

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        If rgPartyTypes.MasterTableView.GetColumn("PTY_TYP_CODE").CurrentFilterValue = "" Then
            rgPartyTypes.MasterTableView.GetColumn("PTY_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgPartyTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPartyTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgPartyTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgPartyTypes.PreRender
        If PartId = "" Then
            If rgPartyTypes.MasterTableView.Items.Count <> 0 And rgPartyTypes.SelectedIndexes.Count = 0 And rgPartyTypes.EditIndexes.Count = 0 And Not rgPartyTypes.MasterTableView.IsItemInserted Then
                rgPartyTypes.SelectedIndexes.Add(0)
                rgPartyTypes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgPartyTypes.MasterTableView.FindItemByKeyValue("PTY_TYP_ID", Convert.ToInt32(PartId)) IsNot Nothing Then
                rgPartyTypes.MasterTableView.FindItemByKeyValue("PTY_TYP_ID", Convert.ToInt32(PartId)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPartyTypes.AllowFilteringByColumn Then
                TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPartyTypes.AllowFilteringByColumn Then
                TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPartyTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsPartyTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPartyTypes.Inserted
        If e.Exception Is Nothing Then
            PartId = DirectCast(e.Entity, AdmGeneralModel.PARTY_TYPES).PTY_TYP_ID
        End If
    End Sub

    Protected Sub edsPartyTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPartyTypes.Selecting
        If rgPartyTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPartyTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPartyTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPartyTypes.Updated
        If e.Exception Is Nothing Then
            PartId = DirectCast(e.Entity, AdmGeneralModel.PARTY_TYPES).PTY_TYP_ID
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class



