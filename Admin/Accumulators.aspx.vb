'========================================================================
''Purpose : To add Accumulators 

''Who             When           What
''--------        -------        ----------------------
''Shahithya       17-Oct-14      Initial   
''Shahithya       25-Aug-15      Alignment Changes
''Ramsekar        16-Sep-15      Added OnClientKeyPressing for ComboBox
''Revathy         06-Oct-15      Made Change of Admin Model in to ClaimsCodesModel
' Saranya. A      22-Jun-2016    Revisit
''=======================================================================================
' Grid Used
' 1. rgAccumTyp  - EntityDataSource - edsAccumTypes
' 2. rgAccumulators  - EntityDataSource - edsAccumulators,edsIneligibleCodes,edsEobCom
''=======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_Accumulators
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Accumu As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsAccumTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsAccumulators.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsIneligibleCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsEobCom.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Accumulatorscol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Accumulatorscol Is GridTemplateColumn Then
                Dim AccumulatorsClmn As GridTemplateColumn = TryCast(Accumulatorscol, GridTemplateColumn)
                AccumulatorsClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgAccumulators_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccumulators.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbCnsAllPaidAmt As CheckBox = DirectCast(e.Item.FindControl("cbCnsAllPaidAmt"), CheckBox)

            edsAccumulators.InsertParameters("CONSIDER_ALL_PAID_AMOUNTS").DefaultValue = IIf(cbCnsAllPaidAmt.Checked, "Y", "N")

            edsAccumulators.UpdateParameters("CONSIDER_ALL_PAID_AMOUNTS").DefaultValue = IIf(cbCnsAllPaidAmt.Checked, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Accumu = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACC_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Accumu = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAccumulators.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgAccumulators.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgAccumulators.AllowFilteringByColumn = False
            ClearFilterExpression(rgAccumulators)
            rgAccumulators.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAccumulators.AllowFilteringByColumn = True
            ClearFilterExpression(rgAccumulators)
            rgAccumulators.Rebind()
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAccumulators.AllowFilteringByColumn = False
            rgAccumulators.Rebind()
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAccumulators)
        End If
    End Sub

    Protected Sub rgAccumulators_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccumulators.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            Dim imgEdit As ImageButton = TryCast(dataItem("AccumEdit").Controls(0), ImageButton)
            ''To hide edit and delete button  while editing
            If rgAccumulators.EditIndexes.Count > 0 Or rgAccumulators.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("AccumDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Accumulator: " + DataBinder.Eval(e.Item.DataItem, "ACC_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAccumulators.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbAccCode"), RadTextBox).Focus()
                Dim rcbIneCde As RadComboBox = TryCast(item("INELIGIBLE_CODES.INE_CODE").FindControl("rcbIneCde"), RadComboBox)
                rcbIneCde.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbEobCde As RadComboBox = TryCast(item("EOB_COMMENTS.EOB_CODE").FindControl("rcbEobCde"), RadComboBox)
                rcbEobCde.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbEobFmCde As RadComboBox = TryCast(item("EOB_COMMENTS1.EOB_CODE").FindControl("rcbEobFmCde"), RadComboBox)
                rcbEobFmCde.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAccumulators.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbIneCde As RadComboBox = TryCast(item("INELIGIBLE_CODES.INE_CODE").FindControl("rcbIneCde"), RadComboBox)
                rcbIneCde.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbEobCde As RadComboBox = TryCast(item("EOB_COMMENTS.EOB_CODE").FindControl("rcbEobCde"), RadComboBox)
                rcbEobCde.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                Dim rcbEobFmCde As RadComboBox = TryCast(item("EOB_COMMENTS1.EOB_CODE").FindControl("rcbEobFmCde"), RadComboBox)
                rcbEobFmCde.Items.Insert(0, New RadComboBoxItem("Select", String.Empty))
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 10
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 11
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAccumulators_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAccumulators.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAccumulators_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAccumulators.ItemInserted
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

    Protected Sub rgAccumulators_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAccumulators.ItemUpdated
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

    Protected Sub rgAccumTyp_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAccumTyp.ItemCommand
        If e.CommandName = "RowClick" Then
            rgAccumulators.Rebind()
        End If
    End Sub

    Protected Sub rgAccumTyp_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgAccumTyp.ItemDataBound
        ''To select first row automatically
        If rgAccumTyp.MasterTableView.Items.Count <> 0 Then
            rgAccumTyp.SelectedIndexes.Add(0)
            rgAccumTyp.MasterTableView.Items(0).Selected = True
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgAccumulators.MasterTableView.GetColumn("ACC_CODE").CurrentFilterValue = "" Then
            rgAccumulators.MasterTableView.GetColumn("ACC_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAccumulators.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgAccumulators.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAccumulators.MasterTableView.GetColumn("CONSIDER_ALL_PAID_AMOUNTS").CurrentFilterValue = "" Then
            rgAccumulators.MasterTableView.GetColumn("CONSIDER_ALL_PAID_AMOUNTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAccumulators.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterValue = "" Then
            rgAccumulators.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAccumulators.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_COMMENT").CurrentFilterValue = "" Then
            rgAccumulators.MasterTableView.GetColumn("INELIGIBLE_CODES.INE_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAccumulators.MasterTableView.GetColumn("EOB_COMMENTS.EOB_CODE").CurrentFilterValue = "" Then
            rgAccumulators.MasterTableView.GetColumn("EOB_COMMENTS.EOB_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgAccumulators.MasterTableView.GetColumn("EOB_COMMENTS.EOB_COMMENT").CurrentFilterValue = "" Then
            rgAccumulators.MasterTableView.GetColumn("EOB_COMMENTS.EOB_COMMENT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub


    Protected Sub edsAccumulators_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccumulators.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAccumulators.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAccumulators, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.ACC_TYP_ID=" & If(rgAccumTyp.SelectedValue Is Nothing, "0", rgAccumTyp.SelectedValue)
    End Sub

    Protected Sub edsAccumulators_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccumulators.Inserted
        If e.Exception Is Nothing Then
            l_Accumu = TryCast(e.Entity, ClaimCodeModel.ACCUMULATORS).ACC_ID
        End If
    End Sub

    Protected Sub edsAccumulators_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccumulators.Updated
        If e.Exception Is Nothing Then
            l_Accumu = TryCast(e.Entity, ClaimCodeModel.ACCUMULATORS).ACC_ID
        End If
    End Sub

    Protected Sub rgAccumulators_PreRender(sender As Object, e As System.EventArgs) Handles rgAccumulators.PreRender
        If l_Accumu = "" Then
            If rgAccumulators.MasterTableView.Items.Count <> 0 And rgAccumulators.MasterTableView.IsItemInserted <> True Then
                If rgAccumulators.SelectedIndexes.Count = 0 And rgAccumulators.EditIndexes.Count = 0 Then
                    rgAccumulators.SelectedIndexes.Add(0)
                    rgAccumulators.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgAccumulators.MasterTableView.FindItemByKeyValue("ACC_ID", Convert.ToInt32(l_Accumu)) IsNot Nothing Then
                rgAccumulators.MasterTableView.FindItemByKeyValue("ACC_ID", Convert.ToInt32(l_Accumu)).Selected = True
            End If
        End If

        If rgAccumulators.AllowFilteringByColumn Then
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAccumulators.AllowFilteringByColumn Then
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAccumulators.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class



