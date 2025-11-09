'========================================================================
' Purpose : Bill Cycle Types
''=======================================================================
''=======================================================================
'  Who             When           What
'' ----            ---------      --------------
'' Yogalakshmi     07-Oct-14      Initial 
''
'' Sethupathi      31-july-2015   Changes
''
'' Jaiyanthi P H   10-Sep-2015    Model changed,Model name=AdminBillCommissionModel,Row select,Set TabIndex for save and cancel while Insert and Update
''
'' Sridevi K R     02-Nov-2015    Added Show/Hide Filters and filtering columns

'' Saranya.R       13-Jul-2016    Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_BillCycles
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim BCKey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsBillCycles.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")

    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgBillCycles.MasterTableView.GetColumn("BIL_CYL_TYPE").CurrentFilterValue = "" Then
            rgBillCycles.MasterTableView.GetColumn("BIL_CYL_TYPE").CurrentFilterValue = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgBillCycles_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBillCycles.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BCKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BIL_CYL_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            BCKey = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgBillCycles.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBillCycles.ClientSettings.Selecting.AllowRowSelect = True
        End If


        If e.CommandName = "InitInsert" Then
            rgBillCycles.AllowFilteringByColumn = False
            ClearFilterExpression(rgBillCycles)
            rgBillCycles.MasterTableView.ClearSelectedItems()
        End If

        '' To show & hide filter
        If e.CommandName = "ShowFilter" Then
            rgBillCycles.AllowFilteringByColumn = True
            ClearFilterExpression(rgBillCycles)
            rgBillCycles.Rebind()
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBillCycles.AllowFilteringByColumn = False
            rgBillCycles.Rebind()
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBillCycles)
        End If
    End Sub


    Protected Sub rgBillCycles_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBillCycles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgBillCycles.EditIndexes.Count > 0 Or rgBillCycles.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("BillCyclesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("BillCycleDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit bill cycle type imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Bill Cycle Type: " + DataBinder.Eval(e.Item.DataItem, "BIL_CYL_TYPE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"   '' Added By Saranya.R 
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")   '' Added By Saranya.R 
            End If

            ' hide add new record button and show add bill cycle type imagebutton.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False '' Changed to Image Button
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"   '' Added By Saranya.R 
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")   '' Added By Saranya.R 
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBillCycles.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbBillCycleCode As RadTextBox = TryCast(edititem("BIL_CYL_TYPE").FindControl("rtbBillCycleType"), RadTextBox)
                rtbBillCycleCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBillCycles.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbBillCCode As RadTextBox = TryCast(edititem("BIL_CYL_TYPE").FindControl("rtbBillCycleType"), RadTextBox)
                rtbBillCCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgBillCycles_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBillCycles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBillCycles_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBillCycles.ItemInserted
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

    Protected Sub rgBillCycles_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBillCycles.ItemUpdated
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

    Protected Sub rgBillCycles_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillCycles.PreRender
        If BCKey = "" Then
            If rgBillCycles.Items.Count > 0 And rgBillCycles.EditIndexes.Count = 0 And Not rgBillCycles.MasterTableView.IsItemInserted And rgBillCycles.SelectedIndexes.Count = 0 Then
                rgBillCycles.Items(0).Selected = True
                rgBillCycles.SelectedIndexes.Add(0)
            End If
        Else
            If rgBillCycles.MasterTableView.FindItemByKeyValue("BIL_CYL_ID", Convert.ToInt32(BCKey)) IsNot Nothing Then
                rgBillCycles.MasterTableView.FindItemByKeyValue("BIL_CYL_ID", Convert.ToInt32(BCKey)).Selected = True
            End If
        End If
        '' To show & hide filter
        If rgBillCycles.AllowFilteringByColumn Then
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBillCycles.AllowFilteringByColumn Then
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBillCycles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsBillCycles_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBillCycles.Inserted
        If e.Exception Is Nothing Then
            BCKey = TryCast(e.Entity, AdminBillCommissionModel.BILL_CYCLES).BIL_CYL_ID
        End If

    End Sub

    Protected Sub edsBillTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsBillCycles.Inserting
        Dim l_billCycles = TryCast(e.Entity, AdminBillCommissionModel.BILL_CYCLES)
        If l_billCycles IsNot Nothing Then
            l_billCycles.BIL_CYL_TYPE = l_billCycles.BIL_CYL_TYPE.Trim
        End If
    End Sub

    Protected Sub edsBillCycles_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBillCycles.Selecting
        If rgBillCycles.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBillCycles, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsBillCycles_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBillCycles.Updated
        If e.Exception Is Nothing Then
            BCKey = TryCast(e.Entity, AdminBillCommissionModel.BILL_CYCLES).BIL_CYL_ID
        End If
    End Sub

    Protected Sub edsBillCycles_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsBillCycles.Updating
        Dim l_BillCycles = TryCast(e.Entity, AdminBillCommissionModel.BILL_TYPES)
        If l_BillCycles IsNot Nothing Then
            l_BillCycles.BIL_TYP_CODE = l_BillCycles.BIL_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each BillCyclesCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf BillCyclesCol Is GridTemplateColumn Then
                Dim BillCyclesClmn As GridTemplateColumn = TryCast(BillCyclesCol, GridTemplateColumn)
                BillCyclesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
