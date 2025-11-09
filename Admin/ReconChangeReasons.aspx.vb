''=================================================================================
'' Purpose :  Reconciliation Change Reasons(ex.Generic,Changed)

'' Who               When           What
''--------           ---------      -----------------------------------------------
''Santhi             19-Aug-14      Initial
''Shahithya         06-Oct-2015    Model Name = AdmGeneralModel
''
''Santhi             02-Nov-2015    Changed Row Selection
''
''Malathy           02-Nov-2015     show filter, hide filter 
''                                  Filter case sensitive changes   
''
''Poorna.K          13-Sep-2016     Add StyleSheeet
''=================================================================================
' Grid Used
' 1.  rgReconChangeReasons  - EntityDataSource - edsReconChangeReasons
''=======================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class Admin_ReconChangeReasons
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ReconChg As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsReconChangeReasons.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub rgReconChangeReasons_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReconChangeReasons.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ReconChg = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BIL_REC_CHG_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ReconChg = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgReconChangeReasons.ClientSettings.Selecting.AllowRowSelect = False
            rgReconChangeReasons.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgReconChangeReasons.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgReconChangeReasons.AllowFilteringByColumn = True
            ClearFilterExpression(rgReconChangeReasons)
            rgReconChangeReasons.Rebind()
            TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReconChangeReasons.AllowFilteringByColumn = False
            rgReconChangeReasons.Rebind()
            TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgReconChangeReasons)
        End If

    End Sub

    Protected Sub rgReconChangeReasons_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReconChangeReasons.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("ReconEdit").Controls(0), ImageButton)

            ' To Hide edit and delete column while editing
            If rgReconChangeReasons.EditIndexes.Count > 0 Or rgReconChangeReasons.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ReconDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Reconciliation Reason : " + DataBinder.Eval(e.Item.DataItem, "BIL_REC_CHG_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Reconciliation Reason"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If
        End If

        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReconChangeReasons.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbReconCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReconChangeReasons.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbReconCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgReconChangeReasons_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReconChangeReasons.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReconChangeReasons_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReconChangeReasons.ItemInserted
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

    Protected Sub rgReconChangeReasons_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReconChangeReasons.ItemUpdated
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
        rgReconChangeReasons.MasterTableView.GetColumn("BIL_REC_CHG_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgReconChangeReasons.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgReconChangeReasons_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReconChangeReasons.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgReconChangeReasons.AllowFilteringByColumn Then
                TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgReconChangeReasons.AllowFilteringByColumn Then
                TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReconChangeReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If

        If l_ReconChg = "" Then
            If rgReconChangeReasons.MasterTableView.Items.Count <> 0 And rgReconChangeReasons.MasterTableView.IsItemInserted <> True Then
                If rgReconChangeReasons.SelectedIndexes.Count = 0 And rgReconChangeReasons.EditIndexes.Count = 0 Then
                    rgReconChangeReasons.SelectedIndexes.Add(0)
                    rgReconChangeReasons.MasterTableView.Items(0).Selected = True
                    rgReconChangeReasons.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgReconChangeReasons.MasterTableView.FindItemByKeyValue("BIL_REC_CHG_ID", Convert.ToInt32(l_ReconChg)) IsNot Nothing Then
                rgReconChangeReasons.MasterTableView.FindItemByKeyValue("BIL_REC_CHG_ID", Convert.ToInt32(l_ReconChg)).Selected = True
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
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsReconChangeReasons_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReconChangeReasons.Inserted
        If e.Exception Is Nothing Then
            l_ReconChg = TryCast(e.Entity, AdmGeneralModel.BILL_RECON_CHANGE_CODES).BIL_REC_CHG_ID
        End If
    End Sub

    Protected Sub edsReconChangeReasons_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReconChangeReasons.Selecting
        If rgReconChangeReasons.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgReconChangeReasons, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsReconChangeReasons_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReconChangeReasons.Updated
        If e.Exception Is Nothing Then
            l_ReconChg = TryCast(e.Entity, AdmGeneralModel.BILL_RECON_CHANGE_CODES).BIL_REC_CHG_ID
        End If
    End Sub
End Class






