
'=====================================================================================
'' Purpose : To get Admin/Interface Accounts

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            22-Aug-2014           Initial
''
''  Bala                 16-Sep-2015           Added in OnClientKeyPressing for combo box.
''
''  Shahithya            05-Oct-2015           Model Name = AdmGeneralModel
''
''  Malathy              02-Nov-2015            show filter, hide filter 
''                                              Filter case sensitive changes   
''
''poorna.K               13-Sep-2016            Add StyleSheeet
''
'' M.Ushanandhini        24-April-2017          Pass checkbox name correctly based on UniqueName
'=====================================================================================
'' Grid Used
'' rgInterfaceAccounts - EntityDatasource - edsInterfaceAccounts

'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_InterfaceAccounts
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim GlAccount As String = ""
    Dim l_InterfaceAccounts As String = ""
    Dim interFaceId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsInterfaceAccounts.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgInterfaceAccounts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInterfaceAccounts.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)

        Dim rgInterfaceAccounts As RadGrid = TryCast(sender, RadGrid)

        Dim cbAdjustPenny As CheckBox = DirectCast(e.Item.FindControl("cbAdjustPenny"), CheckBox)
        Dim CbEDHAllow As CheckBox = DirectCast(e.Item.FindControl("CbEDHAllow"), CheckBox)
        Dim CbPPOFee As CheckBox = DirectCast(e.Item.FindControl("CbPPOFee"), CheckBox)
        Dim CbTECHFee As CheckBox = DirectCast(e.Item.FindControl("CbTECHFee"), CheckBox)
        Dim CbCarrierFee As CheckBox = DirectCast(e.Item.FindControl("CbCarrierFee"), CheckBox)
        Dim CbIACFee As CheckBox = DirectCast(e.Item.FindControl("CbIACFee"), CheckBox)
        Dim CbAMCAllow As CheckBox = DirectCast(e.Item.FindControl("CbAMCAllow"), CheckBox)
        Dim CbMGUFee As CheckBox = DirectCast(e.Item.FindControl("CbMGUFee"), CheckBox)
        Dim CbReverseAmt As CheckBox = DirectCast(e.Item.FindControl("CbReverseAmt"), CheckBox)
        Dim CbTax As CheckBox = DirectCast(e.Item.FindControl("CbTax"), CheckBox)
        Dim CbCobraAdmin As CheckBox = DirectCast(e.Item.FindControl("CbCobraAdmin"), CheckBox)
        Dim Cb5500Fee As CheckBox = DirectCast(e.Item.FindControl("Cb5500Fee"), CheckBox)
        Dim Cb5500Comm As CheckBox = DirectCast(e.Item.FindControl("Cb5500Comm"), CheckBox)
        Dim CbEscrow As CheckBox = DirectCast(e.Item.FindControl("CbEscrow"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsInterfaceAccounts.InsertParameters("ADJUST_PENNY_FLAG").DefaultValue = IIf(cbAdjustPenny.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("EDH_ALLOWANCE_FLAG").DefaultValue = IIf(CbEDHAllow.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("PPO_FEE_FLAG").DefaultValue = IIf(CbPPOFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("TECH_FEE_FLAG").DefaultValue = IIf(CbTECHFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("CARRIER_FEE_FLAG").DefaultValue = IIf(CbCarrierFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("IAC_FEE_FLAG").DefaultValue = IIf(CbIACFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("AMC_ALLOWANCE_FLAG").DefaultValue = IIf(CbAMCAllow.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("ESCROW_FLAG").DefaultValue = IIf(CbEscrow.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("MGU_FEE_FLAG").DefaultValue = IIf(CbMGUFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("RESERVE_FLAG").DefaultValue = IIf(CbReverseAmt.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("TAX_FLAG").DefaultValue = IIf(CbTax.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("COBRA_ADMIN_FEE_FLAG").DefaultValue = IIf(CbCobraAdmin.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("IRS_5500_FEE_FLAG").DefaultValue = IIf(Cb5500Fee.Checked = True, "Y", "N")
            edsInterfaceAccounts.InsertParameters("IRS_5500_COMMISSION_FLAG").DefaultValue = IIf(Cb5500Comm.Checked = True, "Y", "N")

        ElseIf e.CommandName = "Update" Then

            edsInterfaceAccounts.UpdateParameters("ADJUST_PENNY_FLAG").DefaultValue = IIf(cbAdjustPenny.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("EDH_ALLOWANCE_FLAG").DefaultValue = IIf(CbEDHAllow.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("PPO_FEE_FLAG").DefaultValue = IIf(CbPPOFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("TECH_FEE_FLAG").DefaultValue = IIf(CbTECHFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("CARRIER_FEE_FLAG").DefaultValue = IIf(CbCarrierFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("IAC_FEE_FLAG").DefaultValue = IIf(CbIACFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("AMC_ALLOWANCE_FLAG").DefaultValue = IIf(CbAMCAllow.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("ESCROW_FLAG").DefaultValue = IIf(CbEscrow.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("MGU_FEE_FLAG").DefaultValue = IIf(CbMGUFee.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("RESERVE_FLAG").DefaultValue = IIf(CbReverseAmt.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("TAX_FLAG").DefaultValue = IIf(CbTax.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("COBRA_ADMIN_FEE_FLAG").DefaultValue = IIf(CbCobraAdmin.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("IRS_5500_FEE_FLAG").DefaultValue = IIf(Cb5500Fee.Checked = True, "Y", "N")
            edsInterfaceAccounts.UpdateParameters("IRS_5500_COMMISSION_FLAG").DefaultValue = IIf(Cb5500Comm.Checked = True, "Y", "N")

        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                interFaceId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INT_ACC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            interFaceId = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgInterfaceAccounts.AllowFilteringByColumn = True
            ClearFilterExpression(rgInterfaceAccounts)
            rgInterfaceAccounts.Rebind()
            TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgInterfaceAccounts.AllowFilteringByColumn = False
            rgInterfaceAccounts.Rebind()
            TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgInterfaceAccounts)
        End If
    End Sub

    Protected Sub rgInterfaceAccounts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgInterfaceAccounts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgInterfaceAccounts.EditIndexes.Count > 0 Or rgInterfaceAccounts.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                linInsBtn.Text = "Edit Interface Account : " + DataBinder.Eval(e.Item.DataItem, "GL_ACCOUNT").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                linkinsBtn.Text = "Add Interface Account"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgInterfaceAccounts.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("GL_ACCOUNT").FindControl("rtbGlAccount"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgInterfaceAccounts.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)

                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub rgInterfaceAccounts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgInterfaceAccounts.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgInterfaceAccounts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgInterfaceAccounts.ItemInserted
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

    Protected Sub rgInterfaceAccounts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgInterfaceAccounts.ItemUpdated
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

    Protected Sub edsInterfaceAccounts_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_InterfaceAccounts = TryCast(e.Entity, AdmGeneralModel.INTERFACE_ACCOUNTS)
        If l_InterfaceAccounts.GL_ACCOUNT IsNot Nothing Then
            l_InterfaceAccounts.GL_ACCOUNT = l_InterfaceAccounts.GL_ACCOUNT.Trim
        End If
    End Sub


    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgInterfaceAccounts.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(4).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(5).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(6).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(7).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(8).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(9).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(10).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(11).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(12).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(13).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(14).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(15).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(16).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgInterfaceAccounts.Columns(17).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub

    Protected Sub rgInterfaceAccounts_PreRender(sender As Object, e As System.EventArgs) Handles rgInterfaceAccounts.PreRender
        If interFaceId = "" Then
            If rgInterfaceAccounts.MasterTableView.Items.Count <> 0 And rgInterfaceAccounts.SelectedIndexes.Count = 0 And rgInterfaceAccounts.EditIndexes.Count = 0 And Not rgInterfaceAccounts.MasterTableView.IsItemInserted Then
                rgInterfaceAccounts.SelectedIndexes.Add(0)
                rgInterfaceAccounts.MasterTableView.Items(0).Selected = True
                rgInterfaceAccounts.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgInterfaceAccounts.MasterTableView.FindItemByKeyValue("INT_ACC_ID", Convert.ToInt32(interFaceId)) IsNot Nothing Then
                rgInterfaceAccounts.MasterTableView.FindItemByKeyValue("INT_ACC_ID", Convert.ToInt32(interFaceId)).Selected = True
                rgInterfaceAccounts.MasterTableView.FindItemByKeyValue("INT_ACC_ID", Convert.ToInt32(interFaceId)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgInterfaceAccounts.EditItems.Count <> 0 Then
            rgInterfaceAccounts.SelectedIndexes.Add(rgInterfaceAccounts.EditItems.Item(0).ItemIndex)
            rgInterfaceAccounts.MasterTableView.Items(rgInterfaceAccounts.EditItems.Item(0).ItemIndex).Selected = True

        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInterfaceAccounts.AllowFilteringByColumn Then
                TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgInterfaceAccounts.AllowFilteringByColumn Then
                TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInterfaceAccounts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub edsInterfaceAccounts_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInterfaceAccounts.Inserted
        If e.Exception Is Nothing Then
            interFaceId = DirectCast(e.Entity, AdmGeneralModel.INTERFACE_ACCOUNTS).INT_ACC_ID
        End If
    End Sub

    Protected Sub edsInterfaceAccounts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsInterfaceAccounts.Selecting
        If rgInterfaceAccounts.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgInterfaceAccounts, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsInterfaceAccounts_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsInterfaceAccounts.Updated
        If e.Exception Is Nothing Then
            interFaceId = DirectCast(e.Entity, AdmGeneralModel.INTERFACE_ACCOUNTS).INT_ACC_ID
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



