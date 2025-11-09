
'========================================================================
' Purpose : To Enter the Occupational Codes
''=======================================================================
''=======================================================================
''    Who                  When                What
'' -----------           -----------       ----------------------
'' k.k. Premkumar         16-Mar-2015      Initial 
'' k.k. premkumar         23-Sep-2015
'' Bala                   06-Oct-2015      Added New Model Changes (PayrollDetailModel)  
'' k.k. prem kumar        02-Nov-2015      Change filter(contain -StartsWith)
'' k.k.prem kumar         13-Nov-2015      Clear filter and model updated
'' Saranya. A             04-Apr-2016      Revisit with new documentation
''M.Ushanandhini          13-Sep-2016      To add Stylesheet
''=======================================================================
''Grid Used
'' 1. rgOccupCode  - EntityDataSource - edsOccupationalCodes
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Payroll_Occupational
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim OccpKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsOccupationalCodes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
    End Sub

    Protected Sub rgOccupCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOccupCode.ItemCommand
        If e.CommandName = "InitInsert" Then
            rgOccupCode.AllowFilteringByColumn = False
            ClearFilterExpression(rgOccupCode)
            rgOccupCode.MasterTableView.ClearSelectedItems()
            rgOccupCode.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                OccpKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MT_OCC_ID").ToString
            End If
        End If

        If e.CommandName = "RabindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            OccpKey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgOccupCode.ClientSettings.Selecting.AllowRowSelect = False
            rgOccupCode.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgOccupCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgOccupCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgOccupCode)
            rgOccupCode.Rebind()
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOccupCode.AllowFilteringByColumn = False
            rgOccupCode.Rebind()
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOccupCode)
        End If
    End Sub

    Protected Sub rgOccupCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgOccupCode.ItemDataBound
        ' Dim editItem As GridEditableItem
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgOccupCode.EditIndexes.Count > 0 Or rgOccupCode.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditOccupationalCode").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteOccupationalCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddOccupationalCode"), LinkButton)
                lnkinsBtn.Text = "Edit Occupational Code: " + DataBinder.Eval(e.Item.DataItem, "OCC_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddOccupationalCode"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Add Occupational Code"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOccupCode.MasterTableView.IsItemInserted Then  '' insert
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbOccupationCode As RadTextBox = TryCast(e.Item.FindControl("rtbOccupationCode"), RadTextBox)
                rtbOccupationCode.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOccupCode.MasterTableView.IsItemInserted Then    '' Update
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbOccupationCode As RadTextBox = TryCast(e.Item.FindControl("rtbOccupationCode"), RadTextBox)
                rtbOccupationCode.Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgOccupCode.MasterTableView.GetColumn("OCC_CODE").CurrentFilterValue = "" Then
            rgOccupCode.MasterTableView.GetColumn("OCC_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgOccupCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgOccupCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub rgOccupCode_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOccupCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub
    Protected Sub rgOccupCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOccupCode.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgOccupCode_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOccupCode.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsOccupationalCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOccupationalCodes.Inserted
        If e.Exception IsNot Nothing Then
            OccpKey = DirectCast(e.Entity, PayrollDetailModel.OCCUPATIONAL_CODES).MT_OCC_ID
        End If
    End Sub

    Protected Sub edsOccupationalCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsOccupationalCodes.Inserting
        Dim l_OccupCode = TryCast(e.Entity, PayrollDetailModel.OCCUPATIONAL_CODES)
        If l_OccupCode IsNot Nothing Then
            l_OccupCode.OCC_CODE = l_OccupCode.OCC_CODE.ToUpper
            l_OccupCode.DESCRIPTION = l_OccupCode.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsOccupationalCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOccupationalCodes.Selecting
        If rgOccupCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgOccupCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsOccupationalCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsOccupationalCodes.Updated
        If e.Exception IsNot Nothing Then
            OccpKey = DirectCast(e.Entity, PayrollDetailModel.OCCUPATIONAL_CODES).MT_OCC_ID
        End If
    End Sub

    Protected Sub edsOccupationalCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsOccupationalCodes.Updating
        Dim l_OccupCode = TryCast(e.Entity, PayrollDetailModel.OCCUPATIONAL_CODES)
        If l_OccupCode IsNot Nothing Then
            l_OccupCode.OCC_CODE = l_OccupCode.OCC_CODE.ToUpper
            l_OccupCode.DESCRIPTION = l_OccupCode.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgOccupCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgOccupCode.PreRender
        If OccpKey = "" Then
            If rgOccupCode.Items.Count > 0 And rgOccupCode.EditIndexes.Count = 0 And Not rgOccupCode.MasterTableView.IsItemInserted And rgOccupCode.SelectedIndexes.Count = 0 Then
                rgOccupCode.Items(0).Selected = True
                rgOccupCode.SelectedIndexes.Add(0)
                rgOccupCode.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgOccupCode.MasterTableView.FindItemByKeyValue("MT_OCC_ID", Convert.ToInt32(OccpKey)) IsNot Nothing Then
                rgOccupCode.MasterTableView.FindItemByKeyValue("MT_OCC_ID", Convert.ToInt32(OccpKey)).Selected = True
            End If
        End If
        If rgOccupCode.AllowFilteringByColumn Then
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgOccupCode.AllowFilteringByColumn Then
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOccupCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each OccupationalCodeCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf OccupationalCodeCol Is GridTemplateColumn Then
                Dim OccupationalCodeClmn As GridTemplateColumn = TryCast(OccupationalCodeCol, GridTemplateColumn)
                OccupationalCodeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

