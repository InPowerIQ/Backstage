'======================================================================================
'' Purpose : To Add Address for Group Reporting Locations
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Dhamu,               01-July-2014           Initial
''  Anandhi
''  Shahithya            17-Sep-2015            RadComboBox Changes (Added Filter="Startswith" Property) 
''
'' Anandhi               01-Oct-2015            Model Name = ucAddress
''
'' Siddharth             02-Nov-2015            Fixed the show filter alignment issues and fixed the filtering allows uppercase, lowercase.
''
'' Shahithya             12-Nov-2015            To Clear filter while inserting the record.
'' 
'' Anandhi               08-Apr-2016            To restrict postback for Add Address link button and increase city column width (Ash asked for Enrollment screen)
''
'' Sridevi K R           14-Jun-2016            Revisit for Party Master -Chnaged filtering column codes
''
'' Sridevi K R           24-Jun-2016            Changed rgAddress_GridCreated
''
'' Palani. R             28-Jun-2016            Checked hfAdrContextId.value =  BNK_ACC_ID for rdpAdrEffDate.SelectedDate = DateAndTime.Now.ToString("MM-dd-yyyy") for BankAccounts Page.
''
'' Vijayalakshmi.R.S     29-Jun-2016            Removed hfAdrContextId.value= PTY_ID
'=======================================================================================
' Need to Pass Parameters to this 2 hidden fields.
'
' hfAdrContextId     --- "PTY_ID" ' Need to pass which type of foreign key need to be use
' hfAdrContextValue  ---  ' Need to pass value to the foreign key 

'
'=======================================================================================

Imports Telerik.Web.UI

Partial Class Tools_ucAddress
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim l_Address As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        edsAddress.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucAddress")
        EDSAddressTypes.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucAddress")

        If Request("Context") = "View" Then
            rgAddress.MasterTableView.Columns.FindByUniqueName("AdrEditCmdClmn").Visible = False
            rgAddress.MasterTableView.Columns.FindByUniqueName("DeleteAddress").Visible = False
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub AddressClearFilter(ByVal filtergrid As RadGrid)
        For Each AddressCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AddressCol Is GridTemplateColumn Then
                Dim AddressClmn As GridTemplateColumn = TryCast(AddressCol, GridTemplateColumn)
                AddressClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgAddress_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAddress.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then

            If e.CommandName = "PerformInsert" Then

                If Not edsAddress.InsertParameters(hfAdrContextId.Value) Is Nothing Then
                    edsAddress.InsertParameters(hfAdrContextId.Value).DefaultValue = hfAdrContextValue.Value
                Else
                    edsAddress.InsertParameters.Add(hfAdrContextId.Value, Data.DbType.Int32, hfAdrContextValue.Value)
                End If

                If Not TryCast(e.Item.FindControl("chInsActive"), CheckBox) Is Nothing Then
                    edsAddress.InsertParameters("ACTIVE_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chInsActive"), CheckBox).Checked = True, "Y", "N")
                End If

            ElseIf e.CommandName = "Update" Then
                If Not TryCast(e.Item.FindControl("chEditActive"), CheckBox) Is Nothing Then
                    edsAddress.UpdateParameters("ACTIVE_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chEditActive"), CheckBox).Checked = True, "Y", "N")
                End If
            End If
        ElseIf e.CommandName = "ShowFilter" Then
            rgAddress.AllowFilteringByColumn = True
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAddress.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAddress.AllowFilteringByColumn = False
            AddressClearFilter(rgAddress)
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "ShowFilter"
            rgAddress.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AddressClearFilter(rgAddress)
            rgAddress.Rebind()
            rgAddress.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgAddress.AllowFilteringByColumn = False
            AddressClearFilter(rgAddress)
            rgAddress.MasterTableView.ClearSelectedItems()
            rgAddress.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Address = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Address = ""
        End If
    End Sub

    Protected Sub edsAddress_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAddress.Selecting
        If hfAdrContextId.Value <> "" And hfAdrContextValue.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it." + hfAdrContextId.Value + "=" & hfAdrContextValue.Value

        ElseIf hfAdrContextId.Value <> "" And hfAdrContextValue.Value = "" Then
            If e.DataSource.Where = String.Empty Then
                e.DataSource.Where += "it." + hfAdrContextId.Value + "=0"
            End If
        End If

        If rgAddress.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgAddress, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgAddress_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAddress.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

                If rgAddress.EditIndexes.Count > 0 Or rgAddress.MasterTableView.IsItemInserted Then
                    Dim imgEdit As ImageButton = TryCast(dataItem("AdrEditCmdClmn").Controls(0), ImageButton)
                    If Not e.Item.IsInEditMode Then
                        imgEdit.Visible = False
                        TryCast(dataItem("DeleteAddress").Controls(0), ImageButton).Visible = False
                    End If
                End If

                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Address : " + DataBinder.Eval(e.Item.DataItem, "ADDRESS_TYPES.ADD_TYPE_CODE").ToString
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkAdrFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkAdrClearFilter"), LinkButton).Visible = False
                End If

                If e.Item.OwnerTableView.IsItemInserted Then
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                    DirectCast(cmditem.FindControl("lnkAdrFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("lnkAdrClearFilter"), LinkButton).Visible = False
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                    DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                End If

                'ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAddress.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(editItem("ADDRESS_TYPES.ADD_TYPE_CODE").FindControl("rcbAddTypeCode"), RadComboBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 111
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 112
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAddress.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(editItem("ADDRESS_TYPES.ADD_TYPE_CODE").FindControl("rcbAddTypeCode"), RadComboBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 111
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 112
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

        'If Request("Context") = "View" Then
        '    BindViewPage(rgAddress, "Address")
        'End If

        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = True Then
                Dim rdpAdrEffDate As RadDatePicker = TryCast(e.Item.FindControl("rdpAdrEffDate"), RadDatePicker)
                'If hfAdrContextId.Value = "PTY_ID" Then
                '    rdpAdrEffDate.SelectedDate = DateAndTime.Now.ToString("MM-dd-yyyy")
                'Else

                '' Added by Palani -- For BankAccounts page
                If hfAdrContextId.Value = "BNK_ACC_ID" Then
                    rdpAdrEffDate.SelectedDate = DateAndTime.Now.ToString("MM-dd-yyyy")
                End If
            End If
        End If


    End Sub

    Protected Sub rgAddress_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAddress.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAddress_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAddress.ItemInserted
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

    Protected Sub rgAddress_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAddress.ItemUpdated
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

    Protected Sub rgAddress_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAddress.PreRender

        If rgAddress.AllowFilteringByColumn Then
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAddress.AllowFilteringByColumn Then
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAddress.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAdrClearFilter"), LinkButton).Visible = False
        End If

        If l_Address = "" Then
            If rgAddress.MasterTableView.Items.Count <> 0 And rgAddress.MasterTableView.IsItemInserted <> True Then
                If rgAddress.SelectedIndexes.Count = 0 And rgAddress.EditIndexes.Count = 0 Then
                    rgAddress.SelectedIndexes.Add(0)
                    rgAddress.MasterTableView.Items(0).Selected = True
                    'rgAddress.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgAddress.MasterTableView.FindItemByKeyValue("ADD_ID", Convert.ToInt32(l_Address)) IsNot Nothing Then
                rgAddress.MasterTableView.FindItemByKeyValue("ADD_ID", Convert.ToInt32(l_Address)).Selected = True
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgAddress, "Address")
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgAddress.MasterTableView.GetColumn("ADDRESS_TYPES.ADD_TYPE_CODE").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ADDRESS_TYPES.ADD_TYPE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("ADDRESS_3").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ADDRESS_3").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("CITY").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("STATE").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("ZIP").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgAddress.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("ACTIVE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAddress.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgAddress.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub edsAddress_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAddress.Updated
        If e.Exception Is Nothing Then
            l_Address = TryCast(e.Entity, ucAddressModel.ADDRESSES).ADD_ID
        End If
    End Sub

    Protected Sub edsAddress_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAddress.Inserted
        If e.Exception Is Nothing Then
            l_Address = TryCast(e.Entity, ucAddressModel.ADDRESSES).ADD_ID
        End If
    End Sub
End Class
