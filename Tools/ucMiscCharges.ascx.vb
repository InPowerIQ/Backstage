
'=====================================================================================
'' Purpose : To Add MiscCharges for healthcenter
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Vigneshwari             23-Apr-2015           Initial

''
'' Vigneshwari             24-Aug-2015           Remove MyConnstr in sdsMiscCharges
''
'' Vigneshwari              28-Aug-2015           Allow Row select for grid
''
'' Jaiyanthi                18-Sep-2015           In Combo Box did changes for drop down selection using Tab
''
'' Palani                   10-Oct-2015           Added the new model PMContractSetup instead of PMModel
''
'' Yogesh                   02-Nov-2015           Removed the Refresh text in grid.
''
'' Jaiyanthi                13-Nov-2015           Set show Filter and Hide Filter,While filtering if we click add means, Hide the filter, 
''                                                Filter Case sensitive changes and ShowFilter width changes.
''
'' Vigneshwari              08-Jan-2016           Remove To date Validation
''
'' Vigneshwari              11-Jan-2016           Allow to edit fields if Billed So far amount is 0,Confirmation message for To date    
''
'' Vigneshwari              14-Jan-2015           Show Confirmation message for To date when Insert and update. While update To Date compare with last billed date validation.
''
'' Shabitha                 24-Nov-2016           Added type column in Misc charge grid and  in Misc charge Code combo box.
''
'==============================================================================================================================================================
' Need to Pass Parameters to this  hidden field
'
'hfMCHealthCtrid
'
'
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_ucMiscCharges
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        sdsMiscCharges.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsMiscCharges.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMContractSetup")

    End Sub

    Protected Sub rgMiscCharges_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgMiscCharges.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                hfMiscChargeKeyValue.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_HC_MISC_CHARGE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            hfMiscChargeKeyValue.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgMiscCharges.AllowFilteringByColumn = False
            ClearFilterExpression(rgMiscCharges)
            rgMiscCharges.MasterTableView.ClearSelectedItems()

        End If
        If e.CommandName = "PerformInsert" Then
            Dim chkInRevShare As CheckBox = DirectCast(e.Item.FindControl("chkInRevShare"), CheckBox)
            edsMiscCharges.InsertParameters("INCLUDE_IN_REV_SHARE_FLAG").DefaultValue = IIf(chkInRevShare.Checked, "Y", "N")
        End If

        If e.CommandName = "Update" Then
            Dim chkEditInRevShare As CheckBox = DirectCast(e.Item.FindControl("chkEditInRevShare"), CheckBox)
            edsMiscCharges.UpdateParameters("INCLUDE_IN_REV_SHARE_FLAG").DefaultValue = IIf(chkEditInRevShare.Checked, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgMiscCharges.ClientSettings.Selecting.AllowRowSelect = False
            rgMiscCharges.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgMiscCharges.ClientSettings.Selecting.AllowRowSelect = True
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgMiscCharges.AllowFilteringByColumn = True
            ClearFilterExpression(rgMiscCharges)
            rgMiscCharges.Rebind()
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgMiscCharges.AllowFilteringByColumn = False
            rgMiscCharges.Rebind()
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgMiscCharges)
        End If

    End Sub

    Protected Sub rgMiscCharges_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgMiscCharges.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim cmdItem As GridCommandItem = DirectCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkMiscCharges"), LinkButton).Text = "Edit Misc Charge : " + DataBinder.Eval(e.Item.DataItem, "PM_MISC_CHARGES.PM_MISC_CHARGE_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsertBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkMiscCharges"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMiscCharges"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then

                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsertBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkMiscCharges"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkMiscCharges"), LinkButton).Style.Add("Cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted And e.Item.IsInEditMode Then
                TryCast(e.Item.FindControl("rntbTotAmt"), RadNumericTextBox).Text = 0
                TryCast(e.Item.FindControl("rntbMonChargeAmt"), RadNumericTextBox).Text = 0

            End If


            If rgMiscCharges.EditIndexes.Count > 0 Or rgMiscCharges.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteColumn").Controls(0), ImageButton).Visible = False
                End If

            End If


            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then
                Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
                Dim chkInRevShare As CheckBox = DirectCast(item.FindControl("chkInRevShare"), CheckBox)
                If rgMiscCharges.MasterTableView.IsItemInserted Then
                    chkInRevShare.Checked = True
                End If
            End If


            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgMiscCharges.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 8
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgMiscCharges.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim BillAmt As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BILLED_AMOUNT").ToString()

                    If BillAmt <> 0 Then
                        TryCast(edititem.FindControl("rtbTotalAmt"), RadNumericTextBox).Visible = False
                        TryCast(edititem.FindControl("rtbMonthAmt"), RadNumericTextBox).Visible = False
                        TryCast(edititem.FindControl("rdpEditfromdate"), RadDatePicker).Visible = False
                        TryCast(edititem.FindControl("chkEditInRevShare"), CheckBox).Enabled = False
                        TryCast(edititem.FindControl("lblTotalAmt"), Label).Visible = True
                        TryCast(edititem.FindControl("lblReqEditTotalAmt"), Label).Visible = False
                        TryCast(edititem.FindControl("lblMonCharge"), Label).Visible = True
                        TryCast(edititem.FindControl("lblEditReqMonthCharge"), Label).Visible = False
                        TryCast(edititem.FindControl("lblReqFromdate"), Label).Visible = False
                        TryCast(edititem.FindControl("lblFromdate"), Label).Visible = True
                        TryCast(edititem.FindControl("rdptodate"), RadDatePicker).DateInput.TabIndex = 3
                        TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                        TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    Else
                        TryCast(edititem.FindControl("lblTotalAmt"), Label).Visible = False
                        TryCast(edititem.FindControl("lblMonCharge"), Label).Visible = False
                        TryCast(edititem.FindControl("lblFromdate"), Label).Visible = False
                        TryCast(edititem.FindControl("rtbTotalAmt"), RadNumericTextBox).Visible = True
                        TryCast(edititem.FindControl("rtbTotalAmt"), RadNumericTextBox).TabIndex = 3
                        TryCast(edititem.FindControl("rtbMonthAmt"), RadNumericTextBox).Visible = True
                        TryCast(edititem.FindControl("rtbMonthAmt"), RadNumericTextBox).TabIndex = 4
                        TryCast(edititem.FindControl("rdpEditfromdate"), RadDatePicker).Visible = True
                        TryCast(edititem.FindControl("rdpEditfromdate"), RadDatePicker).DateInput.TabIndex = 5
                        TryCast(edititem.FindControl("rdptodate"), RadDatePicker).DateInput.TabIndex = 6
                        TryCast(edititem.FindControl("chkEditInRevShare"), CheckBox).Enabled = True
                        TryCast(edititem.FindControl("chkEditInRevShare"), CheckBox).TabIndex = 7
                        TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 8
                        TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 9
                    End If

                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If


        If rgMiscCharges.MasterTableView.Items.Count <> 0 And rgMiscCharges.MasterTableView.IsItemInserted <> True Then
            If rgMiscCharges.SelectedIndexes.Count = 0 And rgMiscCharges.EditIndexes.Count = 0 Then
                rgMiscCharges.SelectedIndexes.Add(0)
                rgMiscCharges.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgMiscCharges_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgMiscCharges.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgMiscCharges_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgMiscCharges.ItemInserted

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

    Protected Sub rgMiscCharges_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgMiscCharges.ItemUpdated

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

    Protected Sub rgMiscCharges_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgMiscCharges.PreRender

        If hfMiscChargeKeyValue.Value <> "" Then
            If rgMiscCharges.MasterTableView.FindItemByKeyValue("PM_HC_MISC_CHARGE_ID", Convert.ToInt32(hfMiscChargeKeyValue.Value)) IsNot Nothing Then
                rgMiscCharges.MasterTableView.FindItemByKeyValue("PM_HC_MISC_CHARGE_ID", Convert.ToInt32(hfMiscChargeKeyValue.Value)).Selected = True
            End If
        End If
        If rgMiscCharges.AllowFilteringByColumn Then
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgMiscCharges.AllowFilteringByColumn Then
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgMiscCharges.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsMiscCharges_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsMiscCharges.Inserted
        If e.Exception Is Nothing Then
            hfMiscChargeKeyValue.Value = DirectCast(e.Entity, PMContractSetupModel.PM_HC_MISC_CHARGES).PM_HC_MISC_CHARGE_ID
        End If
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsMiscCharges_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsMiscCharges.Inserting

    End Sub

    Protected Sub edsMiscCharges_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsMiscCharges.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        e.DataSource.Where += "it.HC_ID=" & If(hfMCHealthCtrid.Value = "", "0", hfMCHealthCtrid.Value)

        If rgMiscCharges.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgMiscCharges, e.DataSource.Where).ToUpper
        End If
    End Sub

   
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgMiscCharges.MasterTableView.GetColumn("PM_MISC_CHARGES.PM_MISC_CHARGE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMiscCharges.MasterTableView.GetColumn("INV_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMiscCharges.MasterTableView.GetColumn("TOTAL_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMiscCharges.MasterTableView.GetColumn("MONTHLY_CHARGE_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMiscCharges.MasterTableView.GetColumn("FROM_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMiscCharges.MasterTableView.GetColumn("TO_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMiscCharges.MasterTableView.GetColumn("INCLUDE_IN_REV_SHARE_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgMiscCharges.MasterTableView.GetColumn("BILLED_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMiscCharges.MasterTableView.GetColumn("LAST_BILLED_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgMiscCharges.MasterTableView.GetColumn("PM_MISC_CHARGES.PM_MISC_CHARGE_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
End Class
