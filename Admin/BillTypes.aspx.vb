'========================================================================
' Purpose : Bill Types
''=======================================================================
''=======================================================================
'    Who             When           What
''--------           -------        ----------------------
''   Saranya       07-Oct-14      Initial 
''=======================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Uma           27-Jul-15        Functionalities & Alignments  
''
'' Jaiyanthi      06-sep-2015      Model changed to  AdminBillCommissionModel
''
'' Sridevi        02-Nov-2015      Added Show/Hide Filters and filtering columns
''
'' Saranya.R      12-Jul-2016      Revisit
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_BillTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim BTkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsBillTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminBillCommissionModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgBillTypes.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterValue = "" Then
            rgBillTypes.MasterTableView.GetColumn("BIL_TYP_CODE").CurrentFilterValue = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBillTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgBillTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgBillTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBillTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                BTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BIL_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            BTkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgBillTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgBillTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgBillTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgBillTypes)
            rgBillTypes.MasterTableView.ClearSelectedItems()
        End If

        '' To show & hide filter
        If e.CommandName = "ShowFilter" Then
            rgBillTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgBillTypes)
            rgBillTypes.Rebind()
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBillTypes.AllowFilteringByColumn = False
            rgBillTypes.Rebind()
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgBillTypes)
        End If

    End Sub

    Protected Sub rgBillTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgBillTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgBillTypes.EditIndexes.Count > 0 Or rgBillTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("BillTypesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("BillTypesDelete").Controls(0), ImageButton).Visible = False
                End If
            End If
            ' hide add new record button and show edit bill type imagebutton.
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Bill Type: " + DataBinder.Eval(e.Item.DataItem, "BIL_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).OnClientClick = "return false"   '' Added By Saranya.R 
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Style.Add("Cursor", "default")   '' Added By Saranya.R 
            End If

            ' hide add new record button and show add bill type imagebutton.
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

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBillTypes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbBillTypeCode As RadTextBox = TryCast(edititem("BIL_TYP_CODE").FindControl("rtbBillTypeCode"), RadTextBox)
                rtbBillTypeCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBillTypes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbBillTypeCode As RadTextBox = TryCast(edititem("BIL_TYP_CODE").FindControl("rtbBillTypeCode"), RadTextBox)
                rtbBillTypeCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgBillTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBillTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBillTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBillTypes.ItemInserted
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

    Protected Sub rgBillTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBillTypes.ItemUpdated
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

    Protected Sub edsBillTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBillTypes.Inserted
        If e.Exception Is Nothing Then
            BTkey = DirectCast(e.Entity, AdminBillCommissionModel.BILL_TYPES).BIL_TYP_ID
        End If
    End Sub

    Protected Sub edsBillTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsBillTypes.Inserting
        Dim l_BillTypes = TryCast(e.Entity, AdminBillCommissionModel.BILL_TYPES)
        If l_BillTypes IsNot Nothing Then
            l_BillTypes.BIL_TYP_CODE = l_BillTypes.BIL_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub edsBillTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBillTypes.Selecting
        If rgBillTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgBillTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsBillTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBillTypes.Updated
        If e.Exception Is Nothing Then
            BTkey = DirectCast(e.Entity, AdminBillCommissionModel.BILL_TYPES).BIL_TYP_ID
        End If
    End Sub

    Protected Sub edsBillTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsBillTypes.Updating
        Dim l_BillTypes = TryCast(e.Entity, AdminBillCommissionModel.BILL_TYPES)
        If l_BillTypes IsNot Nothing Then
            l_BillTypes.BIL_TYP_CODE = l_BillTypes.BIL_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgBillTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgBillTypes.PreRender
        If BTkey = "" Then
            If rgBillTypes.Items.Count > 0 And rgBillTypes.EditIndexes.Count = 0 And Not rgBillTypes.MasterTableView.IsItemInserted And rgBillTypes.SelectedIndexes.Count = 0 Then
                rgBillTypes.Items(0).Selected = True
                rgBillTypes.SelectedIndexes.Add(0)
            End If
        Else
            If rgBillTypes.MasterTableView.FindItemByKeyValue("BIL_TYP_ID", Convert.ToInt32(BTkey)) IsNot Nothing Then
                rgBillTypes.MasterTableView.FindItemByKeyValue("BIL_TYP_ID", Convert.ToInt32(BTkey)).Selected = True
            End If
        End If

        '' To show & hide filter
        If rgBillTypes.AllowFilteringByColumn Then
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBillTypes.AllowFilteringByColumn Then
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBillTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Admin_BillTypes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each BillTypesCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf BillTypesCol Is GridTemplateColumn Then
                Dim BillTypesClmn As GridTemplateColumn = TryCast(BillTypesCol, GridTemplateColumn)
                BillTypesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
End Class
