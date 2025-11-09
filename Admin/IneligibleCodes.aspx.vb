'=====================================================================================
'' Purpose : To get Admin/Ineligible Codes

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            15-Oct-2014           Initial
''  
''  Ramsekar             16-Sep-2015           Added OnClientKeyPressing for ComboBox
''
'' Anupriya              06-Oct-2015           Model Name = ClaimCodeModel
''
''  Saranya. A           10-Jun-2016           Revisit
'====================================================================================
'' Grid Used
'' 1. rgIneligibleCodes - EntityDatasource   - edsIneligibleCodes  , edsEDIReasonCodes
''
'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_IneligibleCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim Ineligible As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsIneligibleCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsEDIReasonCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each IneligibleCodescol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf IneligibleCodescol Is GridTemplateColumn Then
                Dim IneligibleCodesClmn As GridTemplateColumn = TryCast(IneligibleCodescol, GridTemplateColumn)
                IneligibleCodesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgIneligibleCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgIneligibleCodes.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbPrimaryResp As CheckBox = DirectCast(e.Item.FindControl("cbPrimaryResp"), CheckBox)
            Dim CbOtherPatient As CheckBox = DirectCast(e.Item.FindControl("CbOtherPatient"), CheckBox)
            Dim cbSendEob As CheckBox = DirectCast(e.Item.FindControl("cbSendEob"), CheckBox)

            edsIneligibleCodes.InsertParameters("PRIMARY_PATIENT_RESP_FLAG").DefaultValue = IIf(cbPrimaryResp.Checked = True, "Y", "N")
            edsIneligibleCodes.InsertParameters("OTHER_CARR_PATIENT_RESP_FLAG").DefaultValue = IIf(CbOtherPatient.Checked = True, "Y", "N")
            edsIneligibleCodes.InsertParameters("SEND_EOB_FLAG").DefaultValue = IIf(cbSendEob.Checked = True, "Y", "N")

            edsIneligibleCodes.UpdateParameters("PRIMARY_PATIENT_RESP_FLAG").DefaultValue = IIf(cbPrimaryResp.Checked = True, "Y", "N")
            edsIneligibleCodes.UpdateParameters("OTHER_CARR_PATIENT_RESP_FLAG").DefaultValue = IIf(CbOtherPatient.Checked = True, "Y", "N")
            edsIneligibleCodes.UpdateParameters("SEND_EOB_FLAG").DefaultValue = IIf(cbSendEob.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Ineligible = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            Ineligible = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgIneligibleCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgIneligibleCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgIneligibleCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgIneligibleCodes)
            rgIneligibleCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgIneligibleCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgIneligibleCodes)
            rgIneligibleCodes.Rebind()
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgIneligibleCodes.AllowFilteringByColumn = False
            rgIneligibleCodes.Rebind()
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgIneligibleCodes)
        End If

    End Sub

    Protected Sub rgIneligibleCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgIneligibleCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgIneligibleCodes.EditIndexes.Count > 0 Or rgIneligibleCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Ineligible Code : " + DataBinder.Eval(e.Item.DataItem, "INE_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If Not e.Item.IsInEditMode Then
                Dim lblEDIReasonDesc As Label = TryCast(e.Item.FindControl("lblEDIReasonDesc"), Label)
                Dim lnkEDIReasonDesc As LinkButton = TryCast(e.Item.FindControl("lnkEDIReasonDesc"), LinkButton)

                lnkEDIReasonDesc.Attributes.Add("Message", DataBinder.Eval(e.Item.DataItem, "EDI_REASON_CODES.EDI_REASON"))
                Dim Message As String = DataBinder.Eval(e.Item.DataItem, "EDI_REASON_CODES.EDI_REASON")

                If Message IsNot Nothing Then
                    If Message.Length > 60 Then
                        lblEDIReasonDesc.Text = Message.Substring(0, 60)
                        lnkEDIReasonDesc.Visible = True
                    Else
                        lblEDIReasonDesc.Text = Message
                        lnkEDIReasonDesc.Visible = False
                    End If
                End If

                Dim lblComment As Label = TryCast(e.Item.FindControl("lblComment"), Label)
                Dim lnkComment As LinkButton = TryCast(e.Item.FindControl("lnkComment"), LinkButton)

                lnkComment.Attributes.Add("IneMessage", DataBinder.Eval(e.Item.DataItem, "INE_COMMENT"))
                Dim IneMessage As String = DataBinder.Eval(e.Item.DataItem, "INE_COMMENT")
                If IneMessage IsNot Nothing Then
                    If IneMessage.Length > 60 Then
                        lblComment.Text = IneMessage.Substring(0, 60)
                        lnkComment.Visible = True
                    Else
                        lblComment.Text = IneMessage
                        lnkComment.Visible = False
                    End If
                End If
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgIneligibleCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("INE_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgIneligibleCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 8
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgIneligibleCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgIneligibleCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgIneligibleCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgIneligibleCodes.ItemInserted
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

    Protected Sub rgIneligibleCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgIneligibleCodes.ItemUpdated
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
        If rgIneligibleCodes.MasterTableView.GetColumn("INE_CODE").CurrentFilterValue = "" Then
            rgIneligibleCodes.MasterTableView.GetColumn("INE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIneligibleCodes.MasterTableView.GetColumn("INE_COMMENT").CurrentFilterValue = "" Then
            rgIneligibleCodes.MasterTableView.GetColumn("INE_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIneligibleCodes.MasterTableView.GetColumn("EDI_REASON_CODES.EDI_REASON_CODE").CurrentFilterValue = "" Then
            rgIneligibleCodes.MasterTableView.GetColumn("EDI_REASON_CODES.EDI_REASON_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgIneligibleCodes.MasterTableView.GetColumn("EDI_REASON_CODES.EDI_REASON").CurrentFilterValue = "" Then
            rgIneligibleCodes.MasterTableView.GetColumn("EDI_REASON_CODES.EDI_REASON").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgIneligibleCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgIneligibleCodes.PreRender
        If Ineligible = "" Then
            If rgIneligibleCodes.MasterTableView.Items.Count <> 0 And rgIneligibleCodes.SelectedIndexes.Count = 0 And rgIneligibleCodes.EditIndexes.Count = 0 And Not rgIneligibleCodes.MasterTableView.IsItemInserted Then
                rgIneligibleCodes.SelectedIndexes.Add(0)
                rgIneligibleCodes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgIneligibleCodes.MasterTableView.FindItemByKeyValue("INE_ID", Convert.ToInt32(Ineligible)) IsNot Nothing Then
                rgIneligibleCodes.MasterTableView.FindItemByKeyValue("INE_ID", Convert.ToInt32(Ineligible)).Selected = True
                rgIneligibleCodes.MasterTableView.FindItemByKeyValue("INE_ID", Convert.ToInt32(Ineligible)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgIneligibleCodes.AllowFilteringByColumn Then
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgIneligibleCodes.AllowFilteringByColumn Then
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgIneligibleCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsIneligibleCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIneligibleCodes.Inserted
        If e.Exception Is Nothing Then
            Ineligible = DirectCast(e.Entity, ClaimCodeModel.INELIGIBLE_CODES).INE_ID
        End If
    End Sub

    Protected Sub edsIneligibleCodes_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIneligibleCodes.Inserting
        If e.Exception Is Nothing Then
            Dim l_IneligibleCode = TryCast(e.Entity, ClaimCodeModel.INELIGIBLE_CODES)
            l_IneligibleCode.INE_CODE = l_IneligibleCode.INE_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsIneligibleCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsIneligibleCodes.Selecting
        If rgIneligibleCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgIneligibleCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsIneligibleCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIneligibleCodes.Updated
        If e.Exception Is Nothing Then
            Ineligible = DirectCast(e.Entity, ClaimCodeModel.INELIGIBLE_CODES).INE_ID
        End If
    End Sub

    Protected Sub edsIneligibleCodes_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsIneligibleCodes.Updating
        If e.Exception Is Nothing Then
            Dim l_IneligibleCode = TryCast(e.Entity, ClaimCodeModel.INELIGIBLE_CODES)
            l_IneligibleCode.INE_CODE = l_IneligibleCode.INE_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
