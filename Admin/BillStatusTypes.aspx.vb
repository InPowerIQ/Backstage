'========================================================================
' Purpose : Bill Status Types
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       07-Oct-14      Initial 
'' 
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma            22-Jul-2015     Functionalities & Alignments  
''
'' Jaiyanthi       06-sep-2015     Model changed to  AdminBillCommissionModel
''
'' Sridevi         02-Nov-2015     Added Show/Hide Filters and filtering columns 
''
'' Saranya.R       13-Jul-2016     Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_BillStatusCode
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim BSTkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsStatusTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreLoad
        If rgBillStatusTypes.MasterTableView.GetColumn("BILL_STATUS_CODE").CurrentFilterValue = "" Then
            rgBillStatusTypes.MasterTableView.GetColumn("BILL_STATUS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgBillStatusTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBillStatusTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BSTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BIL_STA_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            BSTkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgBillStatusTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBillStatusTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgBillStatusTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgBillStatusTypes)
            rgBillStatusTypes.MasterTableView.ClearSelectedItems()
        End If

        '' To show & hide filter
        If e.CommandName = "ShowFilter" Then
            rgBillStatusTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgBillStatusTypes)
            rgBillStatusTypes.Rebind()
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBillStatusTypes.AllowFilteringByColumn = False
            rgBillStatusTypes.Rebind()
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBillStatusTypes)
        End If
    End Sub

    Protected Sub rgBillStatusTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBillStatusTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgBillStatusTypes.EditIndexes.Count > 0 Or rgBillStatusTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("BillStatusTypesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("BillstatusTypesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit bill status type imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Bill Status Type: " + DataBinder.Eval(e.Item.DataItem, "BILL_STATUS_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"   '' Added By Saranya.R 
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")   '' Added By Saranya.R 

            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("BillstatusTypesDelete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Bill Status Code - {0}?');", TryCast(dataItem.FindControl("lblBillStatusCode"), Label).Text)
            End If

            ' hide add new record button and show add bill status type imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False       '' Changed by Sridevi  - changed to Image Button
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBillStatusTypes.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbBillStatusCode As RadTextBox = TryCast(edititem("BILL_STATUS_CODE").FindControl("rtbBillStatusCode"), RadTextBox)
            rtbBillStatusCode.Focus()
            TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBillStatusTypes.MasterTableView.IsItemInserted Then
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbBillStatusCode As RadTextBox = TryCast(edititem("BILL_STATUS_CODE").FindControl("rtbBillStatusCode"), RadTextBox)
            rtbBillStatusCode.Focus()
            TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
            TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
            TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgBillStatusTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBillStatusTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBillStatusTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBillStatusTypes.ItemInserted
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

    Protected Sub rgBillStatusTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBillStatusTypes.ItemUpdated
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

    Protected Sub edsStatusTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStatusTypes.Inserted
        If e.Exception Is Nothing Then
            BSTkey = DirectCast(e.Entity, AdminBillCommissionModel.BILL_STATUS_TYPES).BIL_STA_ID
        End If
    End Sub

    Protected Sub edsStatusTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsStatusTypes.Inserting
        Dim l_BillStatusTypes = TryCast(e.Entity, AdminBillCommissionModel.BILL_STATUS_TYPES)
        If l_BillStatusTypes IsNot Nothing Then
            l_BillStatusTypes.BILL_STATUS_CODE = l_BillStatusTypes.BILL_STATUS_CODE.Trim
        End If
    End Sub

    Protected Sub edsStatusTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStatusTypes.Selecting
        If rgBillStatusTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBillStatusTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsStatusTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStatusTypes.Updated
        If e.Exception Is Nothing Then
            BSTkey = DirectCast(e.Entity, AdminBillCommissionModel.BILL_STATUS_TYPES).BIL_STA_ID
        End If
    End Sub

    Protected Sub edsStatusTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsStatusTypes.Updating
        Dim l_BillStatusTypes = TryCast(e.Entity, AdminBillCommissionModel.BILL_STATUS_TYPES)
        If l_BillStatusTypes IsNot Nothing Then
            l_BillStatusTypes.BILL_STATUS_CODE = l_BillStatusTypes.BILL_STATUS_CODE.Trim
        End If
    End Sub

    Protected Sub rgBillStatusTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillStatusTypes.PreRender
        If BSTkey = "" Then
            If rgBillStatusTypes.Items.Count > 0 And rgBillStatusTypes.EditIndexes.Count = 0 And Not rgBillStatusTypes.MasterTableView.IsItemInserted And rgBillStatusTypes.SelectedIndexes.Count = 0 Then
                rgBillStatusTypes.Items(0).Selected = True
                rgBillStatusTypes.SelectedIndexes.Add(0)
            End If
        Else
            If rgBillStatusTypes.MasterTableView.FindItemByKeyValue("BIL_STA_ID", Convert.ToInt32(BSTkey)) IsNot Nothing Then
                rgBillStatusTypes.MasterTableView.FindItemByKeyValue("BIL_STA_ID", Convert.ToInt32(BSTkey)).Selected = True
            End If
        End If

        '' To show & hide filter
        If rgBillStatusTypes.AllowFilteringByColumn Then
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBillStatusTypes.AllowFilteringByColumn Then
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBillStatusTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each BillStatusTypesCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf BillStatusTypesCol Is GridTemplateColumn Then
                Dim BillStatusTypesClmn As GridTemplateColumn = TryCast(BillStatusTypesCol, GridTemplateColumn)
                BillStatusTypesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
