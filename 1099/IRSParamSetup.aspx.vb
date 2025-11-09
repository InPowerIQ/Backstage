''======================================================================
'' Purpose :  To add a IRS Parameter

'' Who               When           What
''--------          ---------      -------------------------------------
'' Santhi           28-Jan-2016      Initial
''
'' Santhi           30-Mar-2016      Check Whether current filter value="" in page prerender event.
''
'' Vignesh          12-Sep-2016      Added Stylesheet Link.
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class _1099_IRSParamSetup
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_IRSPRMID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsIRSParamSetup.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "IRSSetupModel")
    End Sub

    Protected Sub rgIRSParamSetup_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgIRSParamSetup.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_IRSPRMID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("IRS_PRM_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_IRSPRMID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgIRSParamSetup.ClientSettings.Selecting.AllowRowSelect = False
            rgIRSParamSetup.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgIRSParamSetup.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgIRSParamSetup.AllowFilteringByColumn = True
            ClearFilterExpression(rgIRSParamSetup)
            rgIRSParamSetup.Rebind()
            TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgIRSParamSetup.AllowFilteringByColumn = False
            rgIRSParamSetup.Rebind()
            TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgIRSParamSetup)
        End If
    End Sub

    Protected Sub rgIRSParamSetup_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgIRSParamSetup.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgIRSParamSetup.EditIndexes.Count > 0 Or rgIRSParamSetup.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("IRSParamEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("IRSParamDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit IRS Parameter : " + DataBinder.Eval(e.Item.DataItem, "IRS_YEAR").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add IRS Parameter"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgIRSParamSetup.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rntbYear"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("rntbAmtCap1099"), RadNumericTextBox).Text = "0.00"
                TryCast(item.FindControl("rntbAmtCapW2"), RadNumericTextBox).Text = "0.00"
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgIRSParamSetup.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rntbYear"), RadNumericTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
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

    Protected Sub edsIRSParamSetup_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsIRSParamSetup.Selecting
        If rgIRSParamSetup.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgIRSParamSetup, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsIRSParamSetup_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSParamSetup.Inserted
        If e.Exception Is Nothing Then
            l_IRSPRMID = TryCast(e.Entity, IRSSetupModel.IRS_PARAMETERS).IRS_PRM_ID
        End If
    End Sub

    Protected Sub rgIRSParamSetup_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgIRSParamSetup.ItemInserted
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

    Protected Sub edsIRSParamSetup_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsIRSParamSetup.Updated
        If e.Exception Is Nothing Then
            l_IRSPRMID = TryCast(e.Entity, IRSSetupModel.IRS_PARAMETERS).IRS_PRM_ID
        End If
    End Sub

    Protected Sub rgIRSParamSetup_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgIRSParamSetup.ItemUpdated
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

    Protected Sub rgIRSParamSetup_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgIRSParamSetup.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgIRSParamSetup_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgIRSParamSetup.PreRender
        If l_IRSPRMID = "" Then
            If rgIRSParamSetup.MasterTableView.Items.Count <> 0 And rgIRSParamSetup.MasterTableView.IsItemInserted <> True Then
                If rgIRSParamSetup.SelectedIndexes.Count = 0 And rgIRSParamSetup.EditIndexes.Count = 0 Then
                    rgIRSParamSetup.SelectedIndexes.Add(0)
                    rgIRSParamSetup.MasterTableView.Items(0).Selected = True
                    rgIRSParamSetup.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgIRSParamSetup.MasterTableView.FindItemByKeyValue("IRS_PRM_ID", Convert.ToInt32(l_IRSPRMID)) IsNot Nothing Then
                rgIRSParamSetup.MasterTableView.FindItemByKeyValue("IRS_PRM_ID", Convert.ToInt32(l_IRSPRMID)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgIRSParamSetup.AllowFilteringByColumn Then
                TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgIRSParamSetup.AllowFilteringByColumn Then
                TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgIRSParamSetup.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgIRSParamSetup.MasterTableView.GetColumn("IRS_YEAR").CurrentFilterValue = "" Then
            rgIRSParamSetup.MasterTableView.GetColumn("IRS_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSParamSetup.MasterTableView.GetColumn("AMOUNT_CAP_1099").CurrentFilterValue = "" Then
            rgIRSParamSetup.MasterTableView.GetColumn("AMOUNT_CAP_1099").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgIRSParamSetup.MasterTableView.GetColumn("AMOUNT_CAP_W2").CurrentFilterValue = "" Then
            rgIRSParamSetup.MasterTableView.GetColumn("AMOUNT_CAP_W2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
