''================================================================================
'' Purpose :  To add Diagnosis Codes 

'' Who               When           What
''--------           ---------      -----------------------------------------------
''Santhi             16-Oct-14      Initial
''
''Revathy            06-Oct-15     Made Change of Admin Model in to ClaimsCodesModel
''
''Santhi             02-Nov-15     Changed Fliter functionalities and set Row selection
''
''Palani R          10-Jun-16       Revisit
''
''Kavitha.M.H       21-Aug-18       Default value changed in cbChkPreEx
''=================================================================================
' Grid Used
' 1. rgDiagnosisCode  - EntityDataSource - edsDiagnosisCodes
''=================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_DiagnosisCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_DxID As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsDiagnosisCodes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")

    End Sub

    Protected Sub rgDiagnosisCode_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDiagnosisCode.ItemCommand
        If e.CommandName = "PerformInsert" Then
            Dim cbVwAlData As CheckBox = DirectCast(e.Item.FindControl("cbChkPreEx"), CheckBox)
            edsDiagnosisCodes.InsertParameters("CHECK_PRE_EX").DefaultValue = IIf(cbVwAlData.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            Dim cbVwAlData As CheckBox = DirectCast(e.Item.FindControl("cbChkPreEx"), CheckBox)
            edsDiagnosisCodes.UpdateParameters("CHECK_PRE_EX").DefaultValue = IIf(cbVwAlData.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_DxID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DX_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_DxID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgDiagnosisCode.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgDiagnosisCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgDiagnosisCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgDiagnosisCode)
            rgDiagnosisCode.Rebind()
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDiagnosisCode.AllowFilteringByColumn = False
            rgDiagnosisCode.Rebind()
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDiagnosisCode)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgDiagnosisCode)
            rgDiagnosisCode.AllowFilteringByColumn = False
            rgDiagnosisCode.Rebind()
        End If
    End Sub

    Protected Sub rgDiagnosisCode_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDiagnosisCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgDiagnosisCode.EditIndexes.Count > 0 Or rgDiagnosisCode.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("DiagnosisEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DiagnosisDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Edit Diagnosis Code : " + DataBinder.Eval(e.Item.DataItem, "DX_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddButton"), LinkButton)
                lnkinsBtn.Text = "Add Diagnosis Code"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDiagnosisCode.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbIcdType As RadComboBox = TryCast(item.FindControl("rcbIcdType"), RadComboBox)
                rcbIcdType.Text = "ICD09"
                rcbIcdType.Focus()
                'TryCast(item.FindControl("rtbDXCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        'For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDiagnosisCode.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbIcdType"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsDiagnosisCodes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_DiagTypes = TryCast(e.Entity, ClaimCodeModel.DIAGNOSIS_CODES)
        If l_DiagTypes IsNot Nothing Then
            l_DiagTypes.DX_CODE = l_DiagTypes.DX_CODE.Trim
        End If
    End Sub

    Protected Sub rgDiagnosisCode_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDiagnosisCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDiagnosisCode_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDiagnosisCode.ItemInserted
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

    Protected Sub rgDiagnosisCode_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDiagnosisCode.ItemUpdated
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgDiagnosisCode.MasterTableView.GetColumn("ICD_TYPE").CurrentFilterValue = "" Then
            rgDiagnosisCode.MasterTableView.GetColumn("ICD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDiagnosisCode.MasterTableView.GetColumn("DX_CODE").CurrentFilterValue = "" Then
            rgDiagnosisCode.MasterTableView.GetColumn("DX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDiagnosisCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgDiagnosisCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDiagnosisCode.MasterTableView.GetColumn("LONG_DESCRIPTION").CurrentFilterValue = "" Then
            rgDiagnosisCode.MasterTableView.GetColumn("LONG_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgDiagnosisCode.MasterTableView.GetColumn("CHECK_PRE_EX").CurrentFilterValue = "" Then
            rgDiagnosisCode.MasterTableView.GetColumn("CHECK_PRE_EX").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsDiagnosisCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDiagnosisCodes.Inserted
        If e.Exception Is Nothing Then
            l_DxID = DirectCast(e.Entity, ClaimCodeModel.DIAGNOSIS_CODES).DX_ID
        End If
    End Sub

    Protected Sub edsDiagnosisCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDiagnosisCodes.Selecting
        If rgDiagnosisCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgDiagnosisCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsDiagnosisCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDiagnosisCodes.Updated
        If e.Exception Is Nothing Then
            l_DxID = DirectCast(e.Entity, ClaimCodeModel.DIAGNOSIS_CODES).DX_ID
        End If
    End Sub

    Protected Sub rgDiagnosisCode_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDiagnosisCode.PreRender
        If l_DxID = "" Then
            If rgDiagnosisCode.MasterTableView.Items.Count <> 0 And rgDiagnosisCode.MasterTableView.IsItemInserted <> True Then
                If rgDiagnosisCode.SelectedIndexes.Count = 0 And rgDiagnosisCode.EditIndexes.Count = 0 Then
                    rgDiagnosisCode.SelectedIndexes.Add(0)
                    rgDiagnosisCode.MasterTableView.Items(0).Selected = True
                    'rgDiagnosisCode.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgDiagnosisCode.MasterTableView.FindItemByKeyValue("DX_ID", Convert.ToInt32(l_DxID)) IsNot Nothing Then
                rgDiagnosisCode.MasterTableView.FindItemByKeyValue("DX_ID", Convert.ToInt32(l_DxID)).Selected = True
            End If
        End If

        If rgDiagnosisCode.AllowFilteringByColumn Then
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDiagnosisCode.AllowFilteringByColumn Then
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDiagnosisCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Gridfiltercolumn As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Gridfiltercolumn Is GridTemplateColumn Then
                Dim GridfilterTmpcolumn As GridTemplateColumn = TryCast(Gridfiltercolumn, GridTemplateColumn)
                GridfilterTmpcolumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
