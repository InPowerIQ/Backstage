'' Purpose : To setup Card Templates.

''       Who                   When                What  
''   ----------             -----------           -------
''     Ramsekar.K           22-10-2015             Íntial
''
''     Ramsekar.K           06-01-2016             In Variable Name Tab, Implement Order By to placeholder_name. Implement Sorting to all Grid.
''
''     Ramsekar.K           28-04-2016             Revisit Page. Remove unwanted codes.
''
''     Ramsekar.K           24-05-2016             Implement filter option in rgUnassignedPlans grid.
''
''     Ramsekar.K           12-09-2016             Implement Filter Template (rcbCardDescription) in rgDescription Grid.
''                                                 Add Style Sheet.
''     Poorna K             04-28-2017             Added active_flag column
''
''     Divya V              31-Mar-2020            Cloud Migration - Changed Varchar as char with size 2000
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Web.Services

Partial Class Cards_SetupCardTemplates
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim conDesc As New OracleConnection
    Dim cmdDesc As New OracleCommand
    Dim crdTempAttrId As String = ""
    Dim ErrMsg As New OracleParameter

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsCards.asmx"))

        sdsImages.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsVariable.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsAttributes.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CardsModel")
        edsPlans.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CardsModel")
        edsUnassignedPlans.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CardsModel")
        edsColums.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "CardsModel")
        rwUnassignedPlans.VisibleOnPageLoad = False
    End Sub

    Protected Sub btnFindDesc_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnFindDesc.Click
        GetDescription()
        Dim tab As RadTab = rtsSetupCardTemplates.Tabs.FindTabByText("Front Header")
        tab.Selected = True
        tab.PageView.Selected = True
    End Sub

    Protected Sub GetDescription()
        Dim crd_temp_id As String = hfCardId.Value
        Dim dtDesc As New DataTable()
        rcbHdrLogo.SelectedValue = ""
        rcbFooterImg.SelectedValue = ""
        rcbBackFooterImg.SelectedValue = ""
        rcbType.SelectedValue = ""
        Try
            conDesc.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conDesc.Open()

            Dim queryDesc As String = " SELECT " & _
                                               " crd_temp_id " & _
                                            " , description " & _
                                            " , DECODE(template_type,'R','Regular','C','Cobra') template_type " & _
                                            " , front_hdr_line " & _
                                            " , back_hdr_line " & _
                                            " , front_hdr_info_1 " & _
                                            " , front_hdr_info_2 " & _
                                            " , front_hdr_info_3 " & _
                                            " , front_body_info_1 " & _
                                            " , front_body_info_2 " & _
                                            " , front_body_info_3 " & _
                                            " , front_body_info_4 " & _
                                            " , back_hdr_info_1 " & _
                                            " , back_hdr_info_2 " & _
                                            " , back_body_info_1 " & _
                                            " , back_body_info_2 " & _
                                            " , back_body_info_3 " & _
                                            " , back_body_info_4 " & _
                                            " , back_body_info_5 " & _
                                            " , front_hdr_img_id " & _
                                            " , (SELECT description FROM images WHERE img_id = front_hdr_img_id)	front_hdr_img_desc " & _
                                            " , front_footer_img_id " & _
                                            " , (SELECT description FROM images WHERE img_id = front_footer_img_id) 	front_footer_img_desc" & _
                                            " , back_footer_img_id " & _
                                            " , (SELECT description FROM images WHERE img_id = back_footer_img_id) 	back_footer_img_desc " & _
                                            " , active_flag " & _
                                    " From " & _
                                            " card_templates " & _
                                    " WHERE " & _
                                            " crd_temp_id = " & hfCardId.Value

            cmdDesc = conDesc.CreateCommand
            cmdDesc.CommandText = queryDesc
            dtDesc.Load(cmdDesc.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmdDesc.ExecuteReader()

            If dtDesc.Rows.Count > 0 Then
                rtbDescription.Text = dtDesc.Rows(0)("description").ToString
                rcbType.Text = dtDesc.Rows(0)("template_type").ToString
                rcbHdrLogo.Text = dtDesc.Rows(0)("front_hdr_img_desc").ToString
                rcbHdrLogo.SelectedValue = dtDesc.Rows(0)("front_hdr_img_id").ToString
                If dtDesc.Rows(0)("front_hdr_line").ToString = "Y" Then
                    cbPrintLine.Checked = True
                ElseIf dtDesc.Rows(0)("front_hdr_line").ToString = "N" Then
                    cbPrintLine.Checked = False
                End If
                rtbFrntHdrInfo1.Text = dtDesc.Rows(0)("front_hdr_info_1").ToString
                rtbFrntHdrInfo2.Text = dtDesc.Rows(0)("front_hdr_info_2").ToString
                rtbFrntHdrInfo3.Text = dtDesc.Rows(0)("front_hdr_info_3").ToString
                rcbFooterImg.Text = dtDesc.Rows(0)("front_footer_img_desc").ToString
                rcbFooterImg.SelectedValue = dtDesc.Rows(0)("front_footer_img_id").ToString
                rtbFrntBodyInfo1.Text = dtDesc.Rows(0)("front_body_info_1").ToString
                rtbFrntBodyInfo2.Text = dtDesc.Rows(0)("front_body_info_2").ToString
                rtbFrntBodyInfo3.Text = dtDesc.Rows(0)("front_body_info_3").ToString
                rtbFrntBodyInfo4.Text = dtDesc.Rows(0)("front_body_info_4").ToString
                If dtDesc.Rows(0)("back_hdr_line").ToString = "Y" Then
                    cbBHPrintLine.Checked = True
                ElseIf dtDesc.Rows(0)("back_hdr_line").ToString = "N" Then
                    cbBHPrintLine.Checked = False
                End If
                rcbBackFooterImg.Text = dtDesc.Rows(0)("back_footer_img_desc").ToString
                rcbBackFooterImg.SelectedValue = dtDesc.Rows(0)("back_footer_img_id").ToString
                rtbBHInfo1.Text = dtDesc.Rows(0)("back_hdr_info_1").ToString
                rtbBHInfo2.Text = dtDesc.Rows(0)("back_hdr_info_2").ToString
                rtbBBInfo1.Text = dtDesc.Rows(0)("back_body_info_1").ToString
                rtbBBInfo2.Text = dtDesc.Rows(0)("back_body_info_2").ToString
                rtbBBInfo3.Text = dtDesc.Rows(0)("back_body_info_3").ToString
                rtbBBInfo4.Text = dtDesc.Rows(0)("back_body_info_4").ToString
                rtbBBInfo5.Text = dtDesc.Rows(0)("back_body_info_5").ToString
                If dtDesc.Rows(0)("active_flag").ToString = "Y" Then
                    cbShowActive.Checked = True
                ElseIf dtDesc.Rows(0)("active_flag").ToString = "N" Then
                    cbShowActive.Checked = False
                End If
            End If
            rbSave.Text = "Update"
            rbSave.Visible = True
            rbDelete.Visible = True
            rbCancel.Visible = True
            ibAddDesc.Visible = True
            rgAttributesInfo.Rebind()
            rgPlans.Rebind()
            rgVariableName.Rebind()

        Catch ex As Exception
            ramSetupCardTemplates.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmdDesc.Dispose()
            conDesc.Close()
        End Try
    End Sub

    Protected Sub rgVariableName_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgVariableName.ItemCommand
        'To hide & show Filter
        If e.CommandName = "ShowFilter" Then
            rgVariableName.AllowFilteringByColumn = True
            ClearFilterExpression(rgVariableName)
            rgVariableName.Rebind()
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgVariableName.AllowFilteringByColumn = False
            rgVariableName.Rebind()
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgVariableName)
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each CardCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CardCol Is GridColumn Then
                Dim CardClmn As GridColumn = TryCast(CardCol, GridColumn)
                CardClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgVariableName_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgVariableName.PreRender
        If rgVariableName.AllowFilteringByColumn Then
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgVariableName.AllowFilteringByColumn Then
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgVariableName.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgAttributesInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAttributesInfo.ItemCommand
        'To hide & show Filter
        If e.CommandName = "ShowFilter" Then
            rgAttributesInfo.AllowFilteringByColumn = True
            ClearFilterExpression(rgAttributesInfo)
            rgAttributesInfo.Rebind()
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAttributesInfo.AllowFilteringByColumn = False
            rgAttributesInfo.Rebind()
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAttributesInfo)
        End If

        If e.CommandName = "RebindGrid" Then
            rgAttributesInfo.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                crdTempAttrId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CRD_TEMP_ATT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            crdTempAttrId = ""
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkBorder As CheckBox = DirectCast(e.Item.FindControl("chkBorder"), CheckBox)
            edsAttributes.InsertParameters("BORDER").DefaultValue = IIf(chkBorder.Checked, "Y", "N")

            edsAttributes.UpdateParameters("BORDER").DefaultValue = IIf(chkBorder.Checked, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Then
            rgAttributesInfo.AllowFilteringByColumn = False
            ClearFilterExpression(rgAttributesInfo)
            rgAttributesInfo.MasterTableView.ClearSelectedItems()
        End If

    End Sub

    Protected Sub rgAttributesInfo_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAttributesInfo.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("DeleteColumn").Controls(0), ImageButton)

            If rgAttributesInfo.EditIndexes.Count > 0 Or rgAttributesInfo.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkRevinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                lnkRevinsBtn.OnClientClick = "return false"
                Dim lnkAttrShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkAttrShowFilter"), LinkButton)
                lnkAttrShowFilter.Visible = False
                Dim lnkAttrClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkAttrClearFilter"), LinkButton)
                lnkAttrClearFilter.Visible = False

                If rgAttributesInfo.EditIndexes.Count > 0 Then
                    If rgAttributesInfo.EditIndexes(0) = e.Item.ItemIndex Then
                        lnkRevinsBtn.Text = "Edit Attributes Info: " + DataBinder.Eval(e.Item.DataItem, "CARD_COLUMN_NAMES.COLUMN_NAME").ToString
                        lnkRevinsBtn.ToolTip = "Edit Attributes Info"
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAttributesInfo.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CARD_COLUMN_NAMES.COLUMN_NAME").FindControl("rcbColumnName"), RadComboBox).Focus()
                TryCast(e.Item.FindControl("rntbFontSize"), RadNumericTextBox).Text = 8
                TryCast(e.Item.FindControl("rtbFontName"), RadTextBox).Text = "Arial"
                TryCast(e.Item.FindControl("rtbFontColor"), RadTextBox).Text = "BLACK"
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 9
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAttributesInfo.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 9
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgAttributesInfo_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAttributesInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAttributesInfo_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAttributesInfo.ItemInserted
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

    Protected Sub rgAttributesInfo_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAttributesInfo.ItemUpdated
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

    Protected Sub rgAttributesInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAttributesInfo.PreRender

        If crdTempAttrId = "" Then
            If rgAttributesInfo.MasterTableView.Items.Count > 0 And rgAttributesInfo.EditItems.Count = 0 And rgAttributesInfo.SelectedIndexes.Count = 0 And Not rgAttributesInfo.MasterTableView.IsItemInserted Then
                rgAttributesInfo.SelectedIndexes.Add(0)
                rgAttributesInfo.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgAttributesInfo.MasterTableView.FindItemByKeyValue("CRD_TEMP_ATT_ID", Convert.ToInt32(crdTempAttrId)) IsNot Nothing Then
                rgAttributesInfo.MasterTableView.FindItemByKeyValue("CRD_TEMP_ATT_ID", Convert.ToInt32(crdTempAttrId)).Selected = True
            End If
        End If

        If rgAttributesInfo.EditIndexes.Count = 1 Or rgAttributesInfo.MasterTableView.IsItemInserted Then
            rgAttributesInfo.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAttributesInfo.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgAttributesInfo.AllowFilteringByColumn Then
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAttributesInfo.AllowFilteringByColumn Then
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAttributesInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttrClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsAttributes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAttributes.Inserted
        If e.Exception Is Nothing Then
            crdTempAttrId = DirectCast(e.Entity, CardsModel.CARD_TEMPLATE_ATTRIBUTES).CRD_TEMP_ATT_ID
        End If
    End Sub

    Protected Sub edsAttributes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAttributes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CRD_TEMP_ID = " & If(hfCardId.Value = "", "0", hfCardId.Value)
        If rgAttributesInfo.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgAttributesInfo, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rtsSetupCardTemplates_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsSetupCardTemplates.TabClick
        If rtsSetupCardTemplates.SelectedTab.Text = "Attributes Info" And ibAddDesc.CommandName = "InitInsert" Then
            rbSave.Visible = False
            rbDelete.Visible = False
            rbCancel.Visible = False
            rgAttributesInfo.Rebind()
        ElseIf rtsSetupCardTemplates.SelectedTab.Text = "Plans" And ibAddDesc.CommandName = "InitInsert" Then
            rbSave.Visible = False
            rbDelete.Visible = False
            rbCancel.Visible = False
            rgPlans.Rebind()
        ElseIf rtsSetupCardTemplates.SelectedTab.Text = "Variable Name" And ibAddDesc.CommandName = "InitInsert" Then
            rbSave.Visible = False
            rbDelete.Visible = False
            rbCancel.Visible = False
            rgVariableName.Rebind()
        ElseIf rtsSetupCardTemplates.SelectedTab.Text = "Front Header" And ibAddDesc.CommandName = "InitInsert" Then
            If hfCardId.Value <> "" Then
                rbSave.Text = "Update"
                rbSave.Visible = True
                rbCancel.Visible = True
                rbDelete.Visible = True
            End If
        ElseIf rtsSetupCardTemplates.SelectedTab.Text = "Front Body" And ibAddDesc.CommandName = "InitInsert" Then
            If hfCardId.Value <> "" Then
                rbSave.Text = "Update"
                rbSave.Visible = True
                rbCancel.Visible = True
                rbDelete.Visible = True
            End If
        ElseIf rtsSetupCardTemplates.SelectedTab.Text = "Back Header" And ibAddDesc.CommandName = "InitInsert" Then
            If hfCardId.Value <> "" Then
                rbSave.Text = "Update"
                rbSave.Visible = True
                rbCancel.Visible = True
                rbDelete.Visible = True
            End If
        ElseIf rtsSetupCardTemplates.SelectedTab.Text = "Back Body" And ibAddDesc.CommandName = "InitInsert" Then
            If hfCardId.Value <> "" Then
                rbSave.Text = "Update"
                rbSave.Visible = True
                rbCancel.Visible = True
                rbDelete.Visible = True
            End If
        End If
    End Sub

    Protected Sub rgPlans_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlans.ItemCommand

        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("PLANS.GROUPS.grp_num")
            newValues.Remove("PLANS.pln_num")
            newValues.Remove("PLANS.PLAN_TYPES.pln_typ_code")
            newValues.Remove("PLANS.EFFECTIVE_DATE")
            newValues.Remove("PLANS.termination_date")
            newValues.Remove("PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code")
            newValues.Remove("PLANS.GROUPS.name")
            newValues.Remove("PLANS.description")
        End If

        'To hide & show Filter
        If e.CommandName = "ShowFilter" Then
            rgPlans.AllowFilteringByColumn = True
            ClearFilterExpression(rgPlans)
            rgPlans.Rebind()
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlans.AllowFilteringByColumn = False
            rgPlans.Rebind()
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPlans)
        End If
    End Sub

    Protected Sub rgPlans_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlans.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("Delete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Plan - {0}?');", TryCast(dataItem.FindControl("lblGrpNum"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgPlans_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlans.PreRender
        If rgPlans.AllowFilteringByColumn Then
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlans.AllowFilteringByColumn Then
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlansClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsPlans_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlans.Inserting
        TryCast(e.Entity, CardsModel.PLAN_CARD_TEMPLATES).CRD_TEMP_ID = hfCardId.Value
    End Sub

    Protected Sub edsPlans_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlans.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CRD_TEMP_ID = " & If(hfCardId.Value = "", "0", hfCardId.Value)

        If rgPlans.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgPlans, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub ibAddDesc_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles ibAddDesc.Click
        ClearAll()
        Dim tab As RadTab = rtsSetupCardTemplates.Tabs.FindTabByText("Front Header")
        tab.Selected = True
        tab.PageView.Selected = True

        If rtsSetupCardTemplates.SelectedTab.Text = "Plans" Or rtsSetupCardTemplates.SelectedTab.Text = "Attributes Info" Or rtsSetupCardTemplates.SelectedTab.Text = "Variable Name" Then
            rbSave.Visible = False
            rbCancel.Visible = False
            rbDelete.Visible = False
        Else
            rbSave.Visible = True
            rbCancel.Visible = True
            rbDelete.Visible = False
        End If
        ibAddDesc.Visible = False
    End Sub

    Protected Sub Ins_Upd_Del(ByVal P_MODE As String)
        Dim l_crdTempID As OracleParameter

        l_crdTempID = New OracleParameter("P_CRD_TEMP_ID", OracleType.Number, 10)
        l_crdTempID.Direction = ParameterDirection.InputOutput
        Try
            conDesc.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            conDesc.Open()

            Dim Query As String = " DECLARE " & _
                                    " l_crd_temp_id NUMBER ; " & _
                                    " BEGIN " & _
                                    " 	IF :P_MODE = 'INSERT'  THEN " & _
                                    "       SELECT CLA_CRD_TEMP_SEQ.NEXTVAL INTO l_crd_temp_id FROM dual ; " & _
                                    " 		INSERT INTO  " & _
                                    " 			card_templates	 " & _
                                    " 				(  " & _
                                    "                   crd_temp_id " & _
                                    " 					, template_type " & _
                                    " 					, description " & _
                                    " 					, front_hdr_line " & _
                                    " 					, back_hdr_line " & _
                                    " 					, front_hdr_info_1 " & _
                                    " 					, front_hdr_info_2 " & _
                                    " 					, front_hdr_info_3 " & _
                                    " 					, front_body_info_1 " & _
                                    " 					, front_body_info_2 " & _
                                    " 					, front_body_info_3 " & _
                                    " 					, front_body_info_4 " & _
                                    " 					, back_hdr_info_1 " & _
                                    " 					, back_hdr_info_2 " & _
                                    " 					, back_body_info_1 " & _
                                    " 					, back_body_info_2 " & _
                                    " 					, back_body_info_3 " & _
                                    " 					, back_body_info_4 " & _
                                    " 					, back_body_info_5 " & _
                                    " 					, front_hdr_img_id " & _
                                    " 					, front_footer_img_id " & _
                                    " 					, back_footer_img_id " & _
                                    " 					, active_flag " & _
                                    " 				) " & _
                                    " 			values " & _
                                    " 				( " & _
                                    "                   l_crd_temp_id " & _
                                    " 					, :P_TEMPLATE_TYPE " & _
                                    " 					, :P_DESCRIPTION		 " & _
                                    " 					, :P_FRONT_HDR_LINE " & _
                                    " 					, :P_BACK_HDR_LINE " & _
                                    " 					, :P_FRONT_HDR_INFO_1 " & _
                                    " 					, :P_FRONT_HDR_INFO_2 " & _
                                    " 					, :P_FRONT_HDR_INFO_3 " & _
                                    " 					, :P_FRONT_BODY_INFO_1 " & _
                                    " 					, :P_FRONT_BODY_INFO_2 " & _
                                    " 					, :P_FRONT_BODY_INFO_3 " & _
                                    " 					, :P_FRONT_BODY_INFO_4 " & _
                                    " 					, :P_BACK_HDR_INFO_1 " & _
                                    " 					, :P_BACK_HDR_INFO_2 " & _
                                    " 					, :P_BACK_BODY_INFO_1 " & _
                                    " 					, :P_BACK_BODY_INFO_2 " & _
                                    " 					, :P_BACK_BODY_INFO_3 " & _
                                    " 					, :P_BACK_BODY_INFO_4 " & _
                                    " 					, :P_BACK_BODY_INFO_5 " & _
                                    " 					, :P_FRONT_HDR_IMG_ID " & _
                                    " 					, :P_FRONT_FOOTER_IMG_ID " & _
                                    " 					, :P_BACK_FOOTER_IMG_ID " & _
                                    " 					, :P_ACTIVE_FLAG " & _
                                    " 	         ) ; " & _
                                    "   :P_CRD_TEMP_ID := l_crd_temp_id ; " & _
                                    " 	ELSIF :P_MODE =  'UPDATE' THEN	 " & _
                                    " 		UPDATE " & _
                                    " 			card_templates " & _
                                    " 		SET " & _
                                    " 			template_type			= :P_TEMPLATE_TYPE " & _
                                    " 			, description			= :P_DESCRIPTION " & _
                                    " 			, front_hdr_line		= :P_FRONT_HDR_LINE " & _
                                    " 			, back_hdr_line			= :P_BACK_HDR_LINE " & _
                                    " 			, front_hdr_info_1		= :P_FRONT_HDR_INFO_1 " & _
                                    " 			, front_hdr_info_2		= :P_FRONT_HDR_INFO_2 " & _
                                    " 			, front_hdr_info_3		= :P_FRONT_HDR_INFO_3 " & _
                                    " 			, front_body_info_1		= :P_FRONT_BODY_INFO_1 " & _
                                    " 			, front_body_info_2		= :P_FRONT_BODY_INFO_2 " & _
                                    " 			, front_body_info_3		= :P_FRONT_BODY_INFO_3 " & _
                                    " 			, front_body_info_4		= :P_FRONT_BODY_INFO_4 " & _
                                    " 			, back_hdr_info_1		= :P_BACK_HDR_INFO_1 " & _
                                    " 			, back_hdr_info_2		= :P_BACK_HDR_INFO_2 " & _
                                    " 			, back_body_info_1		= :P_BACK_BODY_INFO_1 " & _
                                    " 			, back_body_info_2		= :P_BACK_BODY_INFO_2 " & _
                                    " 			, back_body_info_3		= :P_BACK_BODY_INFO_3 " & _
                                    " 			, back_body_info_4		= :P_BACK_BODY_INFO_4 " & _
                                    "           , back_body_info_5		= :P_BACK_BODY_INFO_5 " & _
                                    " 			, front_hdr_img_id		= :P_FRONT_HDR_IMG_ID " & _
                                    " 			, front_footer_img_id	= :P_FRONT_FOOTER_IMG_ID " & _
                                    " 			, back_footer_img_id	= :P_BACK_FOOTER_IMG_ID		 " & _
                                    "           , active_flag           = :P_ACTIVE_FLAG " & _
                                    " 		WHERE " & _
                                    " 			crd_temp_id = :P_CRD_TEMP_ID ; " & _
                                    " 	ELSIF :P_MODE = 'DELETE' THEN	  " & _
                                    " 		DELETE FROM card_templates	WHERE crd_temp_id = :P_CRD_TEMP_ID ;  " & _
                                    " 	END IF; " & _
                                    "   :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                    " 	WHEN OTHERS THEN " & _
                                    " 		:P_MESSAGE := 'ERROR IN PROCEDURE - ' || SQLERRM; " & _
                                    " END ; "

            cmdDesc = conDesc.CreateCommand
            cmdDesc.CommandText = Query
            If P_MODE.ToString = "INSERT" Then
                l_crdTempID.Value = DBNull.Value
            Else
                l_crdTempID.Value = hfCardId.Value
            End If

            cmdDesc.Parameters.Add("P_MODE", OracleType.VarChar).Value = P_MODE
            cmdDesc.Parameters.Add("P_TEMPLATE_TYPE", OracleType.VarChar).Value = rcbType.SelectedValue
            cmdDesc.Parameters.Add("P_DESCRIPTION", OracleType.VarChar).Value = rtbDescription.Text
            cmdDesc.Parameters.Add("P_FRONT_HDR_LINE", OracleType.VarChar).Value = IIf(cbPrintLine.Checked, "Y", "N")
            cmdDesc.Parameters.Add("P_BACK_HDR_LINE", OracleType.VarChar).Value = IIf(cbBHPrintLine.Checked, "Y", "N")
            cmdDesc.Parameters.Add("P_FRONT_HDR_INFO_1", OracleType.VarChar).Value = rtbFrntHdrInfo1.Text
            cmdDesc.Parameters.Add("P_FRONT_HDR_INFO_2", OracleType.VarChar).Value = rtbFrntHdrInfo2.Text
            cmdDesc.Parameters.Add("P_FRONT_HDR_INFO_3", OracleType.VarChar).Value = rtbFrntHdrInfo3.Text
            cmdDesc.Parameters.Add("P_FRONT_BODY_INFO_1", OracleType.VarChar).Value = rtbFrntBodyInfo1.Text
            cmdDesc.Parameters.Add("P_FRONT_BODY_INFO_2", OracleType.VarChar).Value = rtbFrntBodyInfo2.Text
            cmdDesc.Parameters.Add("P_FRONT_BODY_INFO_3", OracleType.VarChar).Value = rtbFrntBodyInfo3.Text
            cmdDesc.Parameters.Add("P_FRONT_BODY_INFO_4", OracleType.VarChar).Value = rtbFrntBodyInfo4.Text
            cmdDesc.Parameters.Add("P_BACK_HDR_INFO_1", OracleType.VarChar).Value = rtbBHInfo1.Text
            cmdDesc.Parameters.Add("P_BACK_HDR_INFO_2", OracleType.VarChar).Value = rtbBHInfo2.Text
            cmdDesc.Parameters.Add("P_BACK_BODY_INFO_1", OracleType.VarChar).Value = rtbBBInfo1.Text
            cmdDesc.Parameters.Add("P_BACK_BODY_INFO_2", OracleType.VarChar).Value = rtbBBInfo2.Text
            cmdDesc.Parameters.Add("P_BACK_BODY_INFO_3", OracleType.VarChar).Value = rtbBBInfo3.Text
            cmdDesc.Parameters.Add("P_BACK_BODY_INFO_4", OracleType.VarChar).Value = rtbBBInfo4.Text
            cmdDesc.Parameters.Add("P_BACK_BODY_INFO_5", OracleType.VarChar).Value = rtbBBInfo5.Text
            cmdDesc.Parameters.Add("P_FRONT_HDR_IMG_ID", OracleType.VarChar).Value = rcbHdrLogo.SelectedValue
            cmdDesc.Parameters.Add("P_FRONT_FOOTER_IMG_ID", OracleType.VarChar).Value = rcbFooterImg.SelectedValue
            cmdDesc.Parameters.Add("P_BACK_FOOTER_IMG_ID", OracleType.VarChar).Value = rcbBackFooterImg.SelectedValue
            cmdDesc.Parameters.Add("P_ACTIVE_FLAG", OracleType.VarChar).Value = IIf(cbShowActive.Checked, "Y", "N")
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmdDesc.Parameters.Add(l_crdTempID)
            cmdDesc.Parameters.Add(ErrMsg)
            cmdDesc.ExecuteNonQuery()
            hfCardId.Value = l_crdTempID.Value
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If P_MODE = "DELETE" Then
                    hfCardId.Value = ""
                    ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ClearAll();", True)
                    ClearAll()
                    rbSave.Visible = False
                    rbCancel.Visible = False
                    rbDelete.Visible = False
                End If
            Else
                ramSetupCardTemplates.Alert(ErrMsg.Value.Replace("""", "'"))
            End If
        Catch ex As Exception
            ramSetupCardTemplates.Alert(ex.Message.Replace("""", "'"))
        Finally
            conDesc.Close()
            cmdDesc.Dispose()
        End Try

    End Sub

    Protected Sub rbSave_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbSave.Click
        If rbSave.Text = "Save" Then
            Ins_Upd_Del("INSERT")
        ElseIf rbSave.Text = "Update" Then
            Ins_Upd_Del("UPDATE")
        End If
        GetDescription()
    End Sub

    Protected Sub rbDelete_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbDelete.Click
        Ins_Upd_Del("DELETE")
        Dim tab As RadTab = rtsSetupCardTemplates.Tabs.FindTabByText("Front Header")
        tab.Selected = True
        tab.PageView.Selected = True
    End Sub

    Protected Sub rbCancel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCancel.Click
        If hfCardId.Value <> "" Then
            GetDescription()
        Else
            ScriptManager.RegisterStartupScript(Me, Page.GetType, "Script", "ClearAll();", True)
        End If
    End Sub

    Protected Sub edsUnassignedPlans_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsUnassignedPlans.Selecting
        If e.DataSource.Where <> "" Then
            e.DataSource.Where += " AND "
            If rgUnassignedPlans.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgUnassignedPlans, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "NOT EXISTS ( SELECT 1 FROM plan_card_templates AS pct WHERE pct.pln_id = it.PLN_ID ) AND it.ID_CARD_FLAG = 'Y'"
    End Sub

    Protected Sub rgUnassignedPlans_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgUnassignedPlans.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgUnassignedPlans.AllowFilteringByColumn = True
            ClearFilterExpression(rgUnassignedPlans)
            rgUnassignedPlans.Rebind()
            TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgUnassignedPlans.AllowFilteringByColumn = False
            rgUnassignedPlans.Rebind()
            TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgUnassignedPlans)
        End If

        rwUnassignedPlans.Visible = True
        rwUnassignedPlans.VisibleOnPageLoad = True
    End Sub

    Protected Sub ClearAll()

        rbSave.Text = "Save"
        rbSave.Visible = True
        rbCancel.Visible = True
        rbDelete.Visible = False
        hfCardId.Value = ""
        rtbDescription.Text = ""
        rcbType.Text = ""
        rcbType.SelectedValue = ""
        rcbHdrLogo.Text = ""
        rcbHdrLogo.SelectedValue = ""
        cbPrintLine.Checked = False
        rtbFrntHdrInfo1.Text = ""
        rtbFrntHdrInfo2.Text = ""
        rtbFrntHdrInfo3.Text = ""
        rcbFooterImg.Text = ""
        rcbFooterImg.SelectedValue = ""
        rtbFrntBodyInfo1.Text = ""
        rtbFrntBodyInfo2.Text = ""
        rtbFrntBodyInfo3.Text = ""
        rtbFrntBodyInfo4.Text = ""
        rcbBackFooterImg.Text = ""
        rcbBackFooterImg.SelectedValue = ""
        rtbBHInfo1.Text = ""
        rtbBHInfo2.Text = ""
        rtbBBInfo1.Text = ""
        rtbBBInfo2.Text = ""
        rtbBBInfo3.Text = ""
        rtbBBInfo4.Text = ""
        rtbBBInfo5.Text = ""
        rgAttributesInfo.Rebind()
        rgPlans.Rebind()
        rgVariableName.Rebind()

    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetTemplate(ByVal context As RadComboBoxContext) As RadComboBoxData

        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_connstr As New ConnString
        Dim whereCond As String = ""

        If HttpContext.Current.Session("userName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("whereCondition").ToString = "" Then
            whereCond = " WHERE active_flag = 'Y' "
        Else
            whereCond = ""
        End If

        query = " SELECT " & _
                        " crd_temp_id CRD_TEMP_ID " & _
                        " , description DESCRIPTION " & _
                " FROM " & _
                        " card_templates " & _
                        whereCond &
                " ORDER BY " & _
                        " DESCRIPTION "

        Dim con As New OracleConnection
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            con.Open()
            daStud.Fill(dtStud)
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("DESCRIPTION").ToString()
                itemData.Value = dtRow("DESCRIPTION").ToString()
                itemData.Attributes("DESCRIPTION") = dtRow("DESCRIPTION").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Dispose()
            daStud.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub ibAddNewRecord_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        rwUnassignedPlans.VisibleOnPageLoad = True
        rgUnassignedPlans.Rebind()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgAttributesInfo.MasterTableView.GetColumn("CARD_COLUMN_NAMES.COLUMN_NAME").CurrentFilterValue = "" Then
            rgAttributesInfo.MasterTableView.GetColumn("CARD_COLUMN_NAMES.COLUMN_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAttributesInfo.MasterTableView.GetColumn("FONT_SIZE").CurrentFilterValue = "" Then
            rgAttributesInfo.MasterTableView.GetColumn("FONT_SIZE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgAttributesInfo.MasterTableView.GetColumn("FONT_NAME").CurrentFilterValue = "" Then
            rgAttributesInfo.MasterTableView.GetColumn("FONT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAttributesInfo.MasterTableView.GetColumn("FONT_COLOR").CurrentFilterValue = "" Then
            rgAttributesInfo.MasterTableView.GetColumn("FONT_COLOR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.GROUPS.grp_num").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.GROUPS.grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.pln_num").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.pln_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.PLAN_TYPES.pln_typ_code").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.PLAN_TYPES.pln_typ_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.termination_date").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.termination_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.PLAN_FUNDING_TYPES.pln_fnd_typ_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.GROUPS.name").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.GROUPS.name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlans.MasterTableView.GetColumn("PLANS.description").CurrentFilterValue = "" Then
            rgPlans.MasterTableView.GetColumn("PLANS.description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgVariableName.MasterTableView.GetColumn("placeholder_name").CurrentFilterValue = "" Then
            rgVariableName.MasterTableView.GetColumn("placeholder_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("GROUPS.grp_num").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("GROUPS.grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("pln_num").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("pln_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("PLAN_TYPES.pln_typ_code").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("PLAN_TYPES.pln_typ_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("termination_date").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("termination_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.pln_fnd_typ_code").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("PLAN_FUNDING_TYPES.pln_fnd_typ_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("GROUPS.name").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("GROUPS.name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgUnassignedPlans.MasterTableView.GetColumn("description").CurrentFilterValue = "" Then
            rgUnassignedPlans.MasterTableView.GetColumn("description").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgUnassignedPlans_PreRender(sender As Object, e As System.EventArgs) Handles rgUnassignedPlans.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgUnassignedPlans.AllowFilteringByColumn Then
                TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgUnassignedPlans.AllowFilteringByColumn Then
                TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgUnassignedPlans.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
End Class
