'' Purpose : To Create UWDiagnosisCodes.

''   Who                    When                What  
'' ----------            -----------           -------
''  Sethupathi           05-Oct-2015           Initial
''
''  Vijayalakshmi        06-Oct-2015           Changed the Entity Model 'AdminModel' as  'AdminUnderWritingModel'
''
''  Santhi               15-Mar-2017           Added Paging for rgDiagnosis grid changed the filter condition in Page_Prerender.
''
'======================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_UWDiagnosiscodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_Diagnosis As String
    Dim DiagnosisCode As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsAccDiagnosis.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminUnderWritingModel")
        lblDiagnosisErrMsg.Text = ""
    End Sub

    Protected Sub rgDiagnosis_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDiagnosis.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancle" Then
            If e.Item.ItemIndex <> -1 Then
                l_Diagnosis = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("UW_DX_CD_ID").ToString


            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Diagnosis = ""

        End If
        'Combobox Edit Condition
        If e.CommandName = "Edit" Then

        ElseIf e.CommandName = "InitInsert" Then
            hfIcdType.Value = "ICD09"
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgDiagnosis.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgDiagnosis.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgDiagnosis.AllowFilteringByColumn = True
            ClearFilterExpression(rgDiagnosis)
            rgDiagnosis.Rebind()
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"


        ElseIf e.CommandName = "RemoveFilter" Then
            rgDiagnosis.AllowFilteringByColumn = False
            rgDiagnosis.Rebind()
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgDiagnosis)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgDiagnosis)
            rgDiagnosis.AllowFilteringByColumn = False
            rgDiagnosis.Rebind()
        End If
    End Sub
    Protected Sub rgDiagnosis_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgDiagnosis.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgDiagnosis.EditIndexes.Count > 0 Or rgDiagnosis.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("DiagnosisEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DiagnosisDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button and show edit Diagnosis Codes type imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Diagnosis Code : " + DataBinder.Eval(e.Item.DataItem, "DIAGNOSIS_CODES.ICD_TYPE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ' hide add new record button and show add Diagnosis Codes type imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkRptFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRptClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

            'For RadCombox Condition
            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode AndAlso e.Item.OwnerTableView.IsItemInserted = False Then
                    Dim rcbCode As RadComboBox = TryCast(e.Item.FindControl("rcbCode"), RadComboBox)
                    Dim lblEditDescription As Label = TryCast(e.Item.FindControl("lblEditDescription"), Label)
                    Dim dxcodeitem As New RadComboBoxItem()
                    dxcodeitem.Value = DirectCast(e.Item.DataItem, AdminUnderWritingModel.UW_DX_CODES).DIAGNOSIS_CODES.DX_ID
                    dxcodeitem.Text = DirectCast(e.Item.DataItem, AdminUnderWritingModel.UW_DX_CODES).DIAGNOSIS_CODES.DX_ID
                    dxcodeitem.Selected = True
                    rcbCode.Items.Add(dxcodeitem)
                    lblEditDescription.Text = DirectCast(e.Item.DataItem, AdminUnderWritingModel.UW_DX_CODES).DIAGNOSIS_CODES.DESCRIPTION
                End If
            End If

            'For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDiagnosis.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDiagnosis.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgDiagnosis_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDiagnosis.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDiagnosis_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDiagnosis.ItemInserted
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

    Protected Sub rgDiagnosis_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDiagnosis.ItemUpdated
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

    Protected Sub rgDiagnosis_PreRender(sender As Object, e As System.EventArgs) Handles rgDiagnosis.PreRender
        If l_Diagnosis <> "" Then

            If rgDiagnosis.MasterTableView.FindItemByKeyValue("UW_DX_CD_ID", Convert.ToInt32(l_Diagnosis)) IsNot Nothing Then
                rgDiagnosis.MasterTableView.FindItemByKeyValue("UW_DX_CD_ID", Convert.ToInt32(l_Diagnosis)).Selected = True

            End If
        End If

        If rgDiagnosis.AllowFilteringByColumn Then
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDiagnosis.AllowFilteringByColumn Then
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDiagnosis.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsAccDiagnosis_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccDiagnosis.Inserted
        If e.Exception Is Nothing Then
            l_Diagnosis = TryCast(e.Entity, AdminUnderWritingModel.UW_DX_CODES).UW_DX_CD_ID

        End If

    End Sub

    Protected Sub edsAccDiagnosis_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAccDiagnosis.Selecting
        If rgDiagnosis.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgDiagnosis, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAccDiagnosis_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAccDiagnosis.Updated
        If e.Exception Is Nothing Then
            l_Diagnosis = TryCast(e.Entity, AdminUnderWritingModel.UW_DX_CODES).UW_DX_CD_ID

        End If

    End Sub

    Protected Sub Admin_UWDiagnosiscodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.ICD_TYPE").CurrentFilterValue = "" Then
            rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.ICD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DX_CODE").CurrentFilterValue = "" Then
            rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DX_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgDiagnosis.MasterTableView.GetColumn("DIAGNOSIS_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
