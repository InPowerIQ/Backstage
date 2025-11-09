''===============================================================================================================================
''Purpose :  To add Administrative Service

'    Who              When            What
''--------            -------         ------
'' Vigneshwari      13-Aug-2014       Initial
''
'' Shahithya        05-Oct-2015       Model Name = AdmGeneralModel
''
''  Malathy         02-Nov-2015       show filter, hide filter 
''                                    Filter case sensitive changes 
''
''Poorna.K          13-Sep-2016       Add StyleSheeet
''
''Karthika R        10-Jan-2019       Added Show in Onboarding rule setup? column for Onboarding.
''===============================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_AdministrativeService
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim AdminKey As String


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        EDSAdministrativeService.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
        lblAdminErr.Text = ""
    End Sub

    Protected Sub rgAdministrativeServices_EditCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdministrativeServices.EditCommand

    End Sub

    Protected Sub rgAdministrativeServices_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAdministrativeServices.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                AdminKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADM_SERV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AdminKey = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgAdministrativeServices.AllowFilteringByColumn = True
            ClearFilterExpression(rgAdministrativeServices)
            rgAdministrativeServices.Rebind()
            TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAdministrativeServices.AllowFilteringByColumn = False
            rgAdministrativeServices.Rebind()
            TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAdministrativeServices)
        End If
        Dim cbShowInOnbRuleFlag As CheckBox = DirectCast(e.Item.FindControl("ChkShowInOnbRuleFlag"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            EDSAdministrativeService.InsertParameters("SHOW_IN_ONB_RULE_FLAG").DefaultValue = IIf(cbShowInOnbRuleFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            EDSAdministrativeService.UpdateParameters("SHOW_IN_ONB_RULE_FLAG").DefaultValue = IIf(cbShowInOnbRuleFlag.Checked = True, "Y", "N")
        End If
    End Sub


    Protected Sub rgAdministrativeServices_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAdministrativeServices.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("AdministrativeserviceEdit").Controls(0), ImageButton)
            Dim cmdItem As GridCommandItem = DirectCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide Add New record button and show Edit Administrative Service Link button
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Administrative Service : " + DataBinder.Eval(e.Item.DataItem, "ADM_SERV_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"                'Santhi added on 18-Sep-2014
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If

            ''hide Add New record button and show Add Administrative Service Link button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Administrative Service"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If

            ''hide Edit and Delete button while editing
            If rgAdministrativeServices.EditIndexes.Count > 0 Or rgAdministrativeServices.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("AdminDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAdministrativeServices.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbServicecode As RadTextBox = TryCast(edititem("ADM_SERV_CODE").FindControl("rtbServicecode"), RadTextBox)
                    rtbServicecode.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAdministrativeServices.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbServicecode As RadTextBox = TryCast(edititem("ADM_SERV_CODE").FindControl("rtbServicecode"), RadTextBox)
                    rtbServicecode.Focus()
                    TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If

            End If

        End If
    End Sub

    Protected Sub rgAdministrativeServices_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAdministrativeServices.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)

        
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgAdministrativeServices_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAdministrativeServices.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)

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

    Protected Sub rgAdministrativeServices_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAdministrativeServices.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
      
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgAdministrativeServices.MasterTableView.GetColumn("ADM_SERV_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAdministrativeServices.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAdministrativeServices.MasterTableView.GetColumn("NOTIFICATION_EMAILS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
       
    End Sub

    Protected Sub EDSAdministrativeService_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles EDSAdministrativeService.Selecting
        If rgAdministrativeServices.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAdministrativeServices, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub EDSAdministrativeService_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles EDSAdministrativeService.Inserted, EDSAdministrativeService.Updated
        If e.Exception Is Nothing Then
            AdminKey = DirectCast(e.Entity, AdmGeneralModel.ADMIN_SERVICES).ADM_SERV_ID
        End If

    End Sub

    Protected Sub EDSAdministrativeService_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSAdministrativeService.Inserting
        Dim l_AdminService As AdmGeneralModel.ADMIN_SERVICES = TryCast(e.Entity, AdmGeneralModel.ADMIN_SERVICES)
        If l_AdminService IsNot Nothing Then
            l_AdminService.ADM_SERV_CODE = l_AdminService.ADM_SERV_CODE.Trim.ToUpper
            l_AdminService.DESCRIPTION = l_AdminService.DESCRIPTION.ToUpper

            If l_AdminService.NOTIFICATION_EMAILS <> Nothing Then
                l_AdminService.NOTIFICATION_EMAILS = l_AdminService.NOTIFICATION_EMAILS.ToUpper
            End If

        End If
    End Sub

    Protected Sub EDSAdministrativeService_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles EDSAdministrativeService.Updating
        Dim l_AdminService As AdmGeneralModel.ADMIN_SERVICES = TryCast(e.Entity, AdmGeneralModel.ADMIN_SERVICES)
        If l_AdminService IsNot Nothing Then
            l_AdminService.ADM_SERV_CODE = l_AdminService.ADM_SERV_CODE.Trim.ToUpper
            l_AdminService.DESCRIPTION = l_AdminService.DESCRIPTION.ToUpper

            If l_AdminService.NOTIFICATION_EMAILS <> Nothing Then
                l_AdminService.NOTIFICATION_EMAILS = l_AdminService.NOTIFICATION_EMAILS.ToUpper
            End If

        End If
    End Sub

    Protected Sub rgAdministrativeServices_PreRender(sender As Object, e As System.EventArgs) Handles rgAdministrativeServices.PreRender
        If AdminKey = "" Then
            If rgAdministrativeServices.Items.Count > 0 And rgAdministrativeServices.EditIndexes.Count = 0 And Not rgAdministrativeServices.MasterTableView.IsItemInserted And rgAdministrativeServices.SelectedIndexes.Count = 0 Then
                rgAdministrativeServices.Items(0).Selected = True
                rgAdministrativeServices.SelectedIndexes.Add(0)
                rgAdministrativeServices.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgAdministrativeServices.MasterTableView.FindItemByKeyValue("ADM_SERV_ID", Convert.ToInt32(AdminKey)) IsNot Nothing Then
                rgAdministrativeServices.MasterTableView.FindItemByKeyValue("ADM_SERV_ID", Convert.ToInt32(AdminKey)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAdministrativeServices.AllowFilteringByColumn Then
                TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAdministrativeServices.AllowFilteringByColumn Then
                TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAdministrativeServices.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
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
