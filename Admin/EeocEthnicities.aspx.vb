'========================================================================
' Purpose : To Admin Model in the EeocEthnicities
''=======================================================================
''=======================================================================
''    Who                When                   What
'' -----------         -----------      ----------------------
'' k.k. Premkumar         25-jun-2015       Initial 
''
'' k.k. premKumar         21-sep-2015       ClientKeypress & showfilter & hide filter new inserted   
''
'' Vigneshwari            06-Oct-2015       Change the Entity AdminModel to AdmPayrollHRModel
''
'' Ramsekar.K             02-Nov-15         Filter Condition - Upper and Lower Case.
''
'' Santhi                 06-Jun-2016       Revisit
''=======================================================================
''Grid Used
'' 1. rgEeocEthnicities  - EntityDataSource - edsEeocEthnicities
''
''=======================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class Admin_EeocEthnicities
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim EEkey As String


    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsEeocEthnicities.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub rgEeocEthnicities_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEeocEthnicities.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EEkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("EEOC_ETH_ID").ToString
            End If
            If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
                EEkey = ""
            End If
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgEeocEthnicities.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgEeocEthnicities.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgEeocEthnicities.AllowFilteringByColumn = True
            ClearFilterExpression(rgEeocEthnicities)
            rgEeocEthnicities.Rebind()
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEeocEthnicities.AllowFilteringByColumn = False
            rgEeocEthnicities.Rebind()
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgEeocEthnicities)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgEeocEthnicities)
            rgEeocEthnicities.AllowFilteringByColumn = False
            rgEeocEthnicities.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each FilterCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf FilterCol Is GridTemplateColumn Then
                Dim FilterClmn As GridTemplateColumn = TryCast(FilterCol, GridTemplateColumn)
                FilterClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEeocEthnicities_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgEeocEthnicities.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            'Hide edit and delete button while insert/edit
            If rgEeocEthnicities.EditIndexes.Count > 0 Or rgEeocEthnicities.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditEeocEthnicities").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteEeocEthnicities").Controls(0), ImageButton).Visible = False
                End If
                If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEeocEthid"), LinkButton)
                    lnkinsBtn.Text = "Edit EEOC Ethnicities: " + DataBinder.Eval(e.Item.DataItem, "ETHNIC_CODE").ToString
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                End If
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkEeocEthid"), LinkButton)
                lnkinsBtn.Text = "Add Ethnic Code"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
        'Hide add new record button while insert

        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.IsInEditMode And rgEeocEthnicities.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbEthnicCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If e.Item.IsInEditMode And Not rgEeocEthnicities.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rtbEthnicCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

            End If
        End If

    End Sub

    Protected Sub rgEeocEthnicities_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgEeocEthnicities.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgEeocEthnicities_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgEeocEthnicities.ItemInserted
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

    Protected Sub rgEeocEthnicities_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgEeocEthnicities.ItemUpdated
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

    Protected Sub edsEeocEthnicities_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEeocEthnicities.Inserted
        If e.Exception Is Nothing Then
            EEkey = DirectCast(e.Entity, AdminPayrollHRModel.EEOC_ETHNICITIES).EEOC_ETH_ID
        End If
    End Sub


    Protected Sub edsEeocEthnicities_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEeocEthnicities.Inserting
        If e.Exception Is Nothing Then
            Dim l_EthnicCode = TryCast(e.Entity, AdminPayrollHRModel.EEOC_ETHNICITIES)
            l_EthnicCode.ETHNIC_CODE = l_EthnicCode.ETHNIC_CODE.ToUpper
            l_EthnicCode.DESCRIPTION = l_EthnicCode.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsEeocEthnicities_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsEeocEthnicities.Selecting
        If rgEeocEthnicities.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgEeocEthnicities, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsEeocEthnicities_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsEeocEthnicities.Updated
        If e.Exception Is Nothing Then
            EEkey = DirectCast(e.Entity, AdminPayrollHRModel.EEOC_ETHNICITIES).EEOC_ETH_ID
        End If
    End Sub

    Protected Sub edsEeocEthnicities_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsEeocEthnicities.Updating
        If e.Exception Is Nothing Then
            Dim l_EthnicCode = TryCast(e.Entity, AdminPayrollHRModel.EEOC_ETHNICITIES)
            l_EthnicCode.ETHNIC_CODE = l_EthnicCode.ETHNIC_CODE.ToUpper
            l_EthnicCode.DESCRIPTION = l_EthnicCode.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgEeocEthnicities_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEeocEthnicities.PreRender
        If EEkey = "" Then
            If rgEeocEthnicities.Items.Count > 0 And rgEeocEthnicities.EditIndexes.Count = 0 And Not rgEeocEthnicities.MasterTableView.IsItemInserted And rgEeocEthnicities.SelectedIndexes.Count = 0 Then
                rgEeocEthnicities.Items(0).Selected = True
                rgEeocEthnicities.SelectedIndexes.Add(0)
                rgEeocEthnicities.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgEeocEthnicities.MasterTableView.FindItemByKeyValue("EEOC_ETH_ID", Convert.ToInt32(EEkey)) IsNot Nothing Then
                rgEeocEthnicities.MasterTableView.FindItemByKeyValue("EEOC_ETH_ID", Convert.ToInt32(EEkey)).Selected = True
            End If
        End If
        If rgEeocEthnicities.AllowFilteringByColumn Then
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEeocEthnicities.AllowFilteringByColumn Then
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEeocEthnicities.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgEeocEthnicities.MasterTableView.GetColumn("ETHNIC_CODE").CurrentFilterValue = "" Then
            rgEeocEthnicities.MasterTableView.GetColumn("ETHNIC_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgEeocEthnicities.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgEeocEthnicities.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Admin_EeocEthnicities_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
