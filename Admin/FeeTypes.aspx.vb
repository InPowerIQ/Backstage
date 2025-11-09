'========================================================================
' Purpose : Fee Types
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       07-Oct-14      Initial 
''   
''=======================================================================
''Grid Used
'' 1. rgFeeTypes  - EntityDataSource - edsFeeTypes
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma             17-Jul-2015     Functionalities & Alignments   
''  Jaiyanthi       06-sep-2015     Model changed to  AdminBillCommissionModel,Added  REPORT_TO_IRS_FLAG 
''  Shankari        02-Nov-2015     Filter Changes - Upper Case
''  Kowsalya C      08-Jul-2019     Added Common Style Sheet
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_FeeTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim FTkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsFeeTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")
    End Sub


    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgFeeTypes.MasterTableView.GetColumn("FEE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFeeTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFeeTypes.MasterTableView.GetColumn("APPLY_PER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgFeeTypes.MasterTableView.GetColumn("DETAIL_BY_PARTICIPANT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgFeeTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgFeeTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                FTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("FEE_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            FTkey = ""
        End If


        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkParticipant As CheckBox = DirectCast(e.Item.FindControl("chkParticipant"), CheckBox)
            Dim chkReport As CheckBox = DirectCast(e.Item.FindControl("chkReport"), CheckBox)

            edsFeeTypes.InsertParameters("DETAIL_BY_PARTICIPANT").DefaultValue = IIf(chkParticipant.Checked, "Y", "N")
            edsFeeTypes.UpdateParameters("DETAIL_BY_PARTICIPANT").DefaultValue = IIf(chkParticipant.Checked, "Y", "N")

            edsFeeTypes.InsertParameters("REPORT_TO_IRS_FLAG").DefaultValue = IIf(chkParticipant.Checked, "Y", "N")
            edsFeeTypes.UpdateParameters("REPORT_TO_IRS_FLAG").DefaultValue = IIf(chkParticipant.Checked, "Y", "N")
        End If

        If e.CommandName = "ShowFilter" Then
            rgFeeTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgFeeTypes)
            rgFeeTypes.Rebind()
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgFeeTypes.AllowFilteringByColumn = False
            rgFeeTypes.Rebind()
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgFeeTypes)
        End If

    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgFeeTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFeeTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgFeeTypes.EditIndexes.Count > 0 Or rgFeeTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("FeeTypesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("FeeTypesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            ' hide add new record button and show edit fee type imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkFeeType"), LinkButton).Text = "Edit Fee Type : " + DataBinder.Eval(e.Item.DataItem, "FEE_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ' hide add new record button and show add fee type imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFeeTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbFeeCode As RadTextBox = TryCast(item("FEE_CODE").FindControl("rtbFeeCode"), RadTextBox)
                rtbFeeCode.Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFeeTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbFeeCode As RadTextBox = TryCast(item("FEE_CODE").FindControl("rtbFeeCode"), RadTextBox)
                rtbFeeCode.Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgFeeTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFeeTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFeeTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFeeTypes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgFeeTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFeeTypes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsFeeTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFeeTypes.Inserted
        If e.Exception Is Nothing Then
            FTkey = DirectCast(e.Entity, AdminBillCommissionModel.FEE_TYPES).FEE_TYP_ID
        End If
    End Sub

    Protected Sub edsFeeTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFeeTypes.Inserting
        Dim l_FeeTypes = TryCast(e.Entity, AdminBillCommissionModel.FEE_TYPES)
        If l_FeeTypes IsNot Nothing Then
            l_FeeTypes.FEE_CODE = l_FeeTypes.FEE_CODE.Trim
        End If
    End Sub

    Protected Sub edsFeeTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsFeeTypes.Selecting
        If rgFeeTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgFeeTypes, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub edsFeeTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFeeTypes.Updated
        If e.Exception Is Nothing Then
            FTkey = DirectCast(e.Entity, AdminBillCommissionModel.FEE_TYPES).FEE_TYP_ID
        End If
    End Sub

    Protected Sub edsFeeTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFeeTypes.Updating
        Dim l_FeeTypes = TryCast(e.Entity, AdminBillCommissionModel.FEE_TYPES)
        If l_FeeTypes IsNot Nothing Then
            l_FeeTypes.FEE_CODE = l_FeeTypes.FEE_CODE.Trim
        End If
    End Sub

    Protected Sub rgFeeTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgFeeTypes.PreRender
        If FTkey = "" Then
            If rgFeeTypes.Items.Count > 0 And rgFeeTypes.EditIndexes.Count = 0 And Not rgFeeTypes.MasterTableView.IsItemInserted And rgFeeTypes.SelectedIndexes.Count = 0 Then
                rgFeeTypes.Items(0).Selected = True
                rgFeeTypes.SelectedIndexes.Add(0)
                rgFeeTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgFeeTypes.MasterTableView.FindItemByKeyValue("FEE_TYP_ID", Convert.ToInt32(FTkey)) IsNot Nothing Then
                rgFeeTypes.MasterTableView.FindItemByKeyValue("FEE_TYP_ID", Convert.ToInt32(FTkey)).Selected = True
            End If
        End If
        If rgFeeTypes.AllowFilteringByColumn Then
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgFeeTypes.AllowFilteringByColumn Then
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgFeeTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
