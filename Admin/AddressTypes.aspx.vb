'=====================================================================================
'' Purpose : To get Admin/Address Types

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            18-Aug-2014           Initial
''
''  Shahithya            05-Oct-2015           Model Name = AdmGeneralModel
''
''  Malathy             02-Nov-2015            show filter, hide filter 
''                                             Filter case sensitive changes 
''
''Poorna.K              13-Sep-2016             Add StyleSheeet
''
'' Prem                 30-Nov-2016             Revisit
'====================================================================================
'' Grid Used 
'' 1. rgAddressTypes - EntityDatasource - edsAddressTypes
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_AddressTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim AddKey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsAddressTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub rgAddressTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAddressTypes.ItemCommand
      
        Dim cbRequired As CheckBox = DirectCast(e.Item.FindControl("cbRequired"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsAddressTypes.InsertParameters("REQUIRED").DefaultValue = IIf(cbRequired.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Update" Then
            edsAddressTypes.UpdateParameters("REQUIRED").DefaultValue = IIf(cbRequired.Checked = True, "Y", "N")
        End If


        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AddKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADD_TYPE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            AddKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAddressTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAddressTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgAddressTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgAddressTypes)
            rgAddressTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAddressTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgAddressTypes)
            rgAddressTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAddressTypes.AllowFilteringByColumn = False
            rgAddressTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAddressTypes)
        End If
    End Sub

    Protected Sub rgAddressTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAddressTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAddressTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgAddressTypes.EditIndexes.Count > 0 Or rgAddressTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Address Type : " + DataBinder.Eval(e.Item.DataItem, "ADD_TYPE_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Address Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAddressTypes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ADD_TYPE_CODE").FindControl("rtbAddressType"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAddressTypes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ADD_TYPE_CODE").FindControl("rtbAddressType"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsAddressTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_AddressTypes = TryCast(e.Entity, AdmGeneralModel.ADDRESS_TYPES)
        If l_AddressTypes IsNot Nothing Then
            l_AddressTypes.ADD_TYPE_CODE = l_AddressTypes.ADD_TYPE_CODE.Trim
        End If
    End Sub

    Protected Sub rgAddressTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAddressTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAddressTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAddressTypes.ItemInserted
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

    Protected Sub rgAddressTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAddressTypes.ItemUpdated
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

        If rgAddressTypes.MasterTableView.GetColumn("ADD_TYPE_CODE").CurrentFilterValue = "" Then
            rgAddressTypes.MasterTableView.GetColumn("ADD_TYPE_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsAddressTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAddressTypes.Inserted
        If e.Exception Is Nothing Then
            AddKey = DirectCast(e.Entity, AdmGeneralModel.ADDRESS_TYPES).ADD_TYPE_ID
        End If
    End Sub

    Protected Sub edsAddressTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAddressTypes.Selecting
        If rgAddressTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAddressTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAddressTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAddressTypes.Updated
        If e.Exception Is Nothing Then
            AddKey = DirectCast(e.Entity, AdmGeneralModel.ADDRESS_TYPES).ADD_TYPE_ID
        End If
    End Sub

    Protected Sub rgAddressTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgAddressTypes.PreRender
        If AddKey = "" Then
            If rgAddressTypes.MasterTableView.Items.Count <> 0 And rgAddressTypes.SelectedIndexes.Count = 0 And rgAddressTypes.EditIndexes.Count = 0 And Not rgAddressTypes.MasterTableView.IsItemInserted Then
                rgAddressTypes.SelectedIndexes.Add(0)
                rgAddressTypes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgAddressTypes.MasterTableView.FindItemByKeyValue("ADD_TYPE_ID", Convert.ToInt32(AddKey)) IsNot Nothing Then
                rgAddressTypes.MasterTableView.FindItemByKeyValue("ADD_TYPE_ID", Convert.ToInt32(AddKey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAddressTypes.AllowFilteringByColumn Then
                TryCast(rgAddressTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAddressTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAddressTypes.AllowFilteringByColumn Then
                TryCast(rgAddressTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAddressTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAddressTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class


