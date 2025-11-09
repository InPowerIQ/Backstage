'=====================================================================================
'' Purpose : Flex Adjustments .

''   Who              When              What  
'' ----------    -----------           -------
''  Sethu           09-Nov-2015      Initial
''  Sethu           13-Nov-2015      Implemented  ViewFlexAdjustments
''  Sethu           25-Jan-2016      Increse the Memo Coloum Size 
''  Sethu           12-Feb-2016      GroupColumn Clear Implemented
''  Poorna.K        13-Sep-2016      Add StyleSheeet

''  FlexAdjustmentEdit Visible False
''  FlexAdjustmentDelete Visible False
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Flex_FlexAdjustment
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Public rcbGroup As RadComboBox
    Dim l_FlexAdjustment As String
    Dim lblGrpNum As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsFlexAdjustment.ConnectionString = l_connStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "FlexEntityModel")

        If Request("Context") = "View" Then
            rgFlexAdjustment.MasterTableView.Columns.FindByUniqueName("FlexAdjustmentEdit").Visible = False
            rgFlexAdjustment.MasterTableView.Columns.FindByUniqueName("FlexAdjustmentDelete").Visible = False
        End If

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

    End Sub

    Protected Sub rgFlexAdjustment_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFlexAdjustment.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgFlexAdjustment.AllowFilteringByColumn = True
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).CommandName = "RemoveFilter"
            rgFlexAdjustment.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFlexAdjustment.AllowFilteringByColumn = False
            FlxAdjustmentClrFiltr(rgFlexAdjustment)
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).CommandName = "ShowFilter"
            rgFlexAdjustment.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            FlxAdjustmentClrFiltr(rgFlexAdjustment)
            rgFlexAdjustment.Rebind()
            rgFlexAdjustment.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgFlexAdjustment.AllowFilteringByColumn = False
            FlxAdjustmentClrFiltr(rgFlexAdjustment)
            rgFlexAdjustment.MasterTableView.ClearSelectedItems()
            rgFlexAdjustment.Rebind()
        End If
        If e.CommandName = "RebindGrid" Then
            rgFlexAdjustment.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_FlexAdjustment = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FLX_REC_ADJ_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_FlexAdjustment = ""
        End If

        'To Edit Group Column Initially To select Recort
        If e.CommandName = "Edit" Then
            lblGrpNum = TryCast(e.Item.FindControl("lblGrpNum"), Label).Text
        End If


        ''For row click while inserting  
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfGroupId.Value = "Yes"
            rgFlexAdjustment.ClientSettings.Selecting.AllowRowSelect = False
            rgFlexAdjustment.Rebind()
        Else
            rgFlexAdjustment.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgFlexAdjustment_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgFlexAdjustment.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("FlexAdjustmentEdit").Controls(0), ImageButton)


            ''To hide edit and delete button  while editing
            If rgFlexAdjustment.EditIndexes.Count > 0 Or rgFlexAdjustment.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("FlexAdjustmentDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            If TypeOf e.Item Is GridEditableItem And e.Item.IsInEditMode And rgFlexAdjustment.MasterTableView.IsItemInserted Then
                Dim rcbGroup As RadComboBox = TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
                rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
                rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
                rcbGroup.TabIndex = "1"
                rcbGroup.Width = System.Web.UI.WebControls.Unit.Pixel(120)
            End If

            If e.Item.IsInEditMode And rgFlexAdjustment.MasterTableView.IsItemInserted = False Then
                Dim rcbGroup As RadComboBox = TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)
                rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
                rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
                rcbGroup.TabIndex = "1"
                rcbGroup.Focus()
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Flex Adjustment: " + DataBinder.Eval(e.Item.DataItem, "GROUPS.GRP_NUM").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkFlxAdjustmntClrFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkFlxAdjustmntClrFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFlexAdjustment.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbGroup As RadComboBox = TryCast(TryCast(item("GROUPS.GRP_NUM").FindControl("ucGroupForGrid"), UserControl).FindControl("rcbGroup"), RadComboBox)
                rcbGroup.Focus()

                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFlexAdjustment.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbGroup As RadComboBox = TryCast(TryCast(item("GROUPS.GRP_NUM").FindControl("ucGroupForGrid"), UserControl).FindControl("rcbGroup"), RadComboBox)
                rcbGroup.Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If


        If TypeOf e.Item Is GridEditableItem And Not e.Item.OwnerTableView.IsItemInserted Then
            If e.Item.IsInEditMode Then
                Dim rcbGroup As RadComboBox = TryCast(e.Item.FindControl("ucGroupForGrid").FindControl("rcbGroup"), RadComboBox)

                Dim FlxAdjustItem As New RadComboBoxItem()
                If DirectCast(e.Item.DataItem, FlexEntityModel.FLEX_RECON_ADJUSTMENTS).GROUPS IsNot Nothing Then
                    FlxAdjustItem.Value = DirectCast(e.Item.DataItem, FlexEntityModel.FLEX_RECON_ADJUSTMENTS).GROUPS.GRP_ID
                    FlxAdjustItem.Text = DirectCast(e.Item.DataItem, FlexEntityModel.FLEX_RECON_ADJUSTMENTS).GROUPS.GRP_NUM
                    FlxAdjustItem.Selected = True
                    rcbGroup.Items.Add(FlxAdjustItem)
                    hfGroupId.Value = DirectCast(e.Item.DataItem, FlexEntityModel.FLEX_RECON_ADJUSTMENTS).GROUPS.GRP_ID
                End If

            End If
        End If

    End Sub

    Protected Sub FlxAdjustmentClrFiltr(ByVal filtergrid As RadGrid)
        For Each FlexAdjustmentCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf FlexAdjustmentCol Is GridTemplateColumn Then
                Dim FlexAdjustmentClumn As GridTemplateColumn = TryCast(FlexAdjustmentCol, GridTemplateColumn)
                FlexAdjustmentClumn.CurrentFilterValue = String.Empty
            End If
        Next

    End Sub

    Protected Sub rgFlexAdjustment_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFlexAdjustment.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgFlexAdjustment_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFlexAdjustment.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFlexAdjustment_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFlexAdjustment.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub edsFlexAdjustment_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexAdjustment.Inserted
        If e.Exception Is Nothing Then
            l_FlexAdjustment = TryCast(e.Entity, FlexEntityModel.FLEX_RECON_ADJUSTMENTS).FLX_REC_ADJ_ID
        End If
    End Sub

    Protected Sub edsFlexAdjustment_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlexAdjustment.Updated
        If e.Exception Is Nothing Then
            l_FlexAdjustment = TryCast(e.Entity, FlexEntityModel.FLEX_RECON_ADJUSTMENTS).FLX_REC_ADJ_ID
        End If
    End Sub

    Protected Sub edsFlexAdjustment_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFlexAdjustment.Selecting
        If rgFlexAdjustment.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connStr.GenerateWhereClause(rgFlexAdjustment, e.DataSource.Where).ToUpper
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

    Protected Sub rgFlexAdjustment_PreRender(sender As Object, e As System.EventArgs) Handles rgFlexAdjustment.PreRender

        If rgFlexAdjustment.AllowFilteringByColumn Then
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFlexAdjustment.AllowFilteringByColumn Then
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntShwFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFlexAdjustment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkFlxAdjustmntClrFilter"), LinkButton).Visible = False
        End If

        If l_FlexAdjustment = "" Then
            If rgFlexAdjustment.MasterTableView.Items.Count <> 0 And rgFlexAdjustment.MasterTableView.IsItemInserted <> True Then
                If rgFlexAdjustment.SelectedIndexes.Count = 0 And rgFlexAdjustment.EditIndexes.Count = 0 Then
                    rgFlexAdjustment.SelectedIndexes.Add(0)
                    rgFlexAdjustment.MasterTableView.Items(0).Selected = True

                End If
            End If
        Else
            If rgFlexAdjustment.MasterTableView.FindItemByKeyValue("FLX_REC_ADJ_ID", Convert.ToInt32(l_FlexAdjustment)) IsNot Nothing Then
                rgFlexAdjustment.MasterTableView.FindItemByKeyValue("FLX_REC_ADJ_ID", Convert.ToInt32(l_FlexAdjustment)).Selected = True
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgFlexAdjustment, "Flex Adjustments")
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
