''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================
''Following code should be added in calling programs :
''
'' Pass CLIENT_PAY_INFO_ID while calling the usercontrol as a hiddenfield(hfPayInfoIdShift)
''
''================================================================================================================================
''
''Modification History:
''
'' Who              When           What
''--------        ---------        -------
''
''Saranya.K       03-April-14      Intial
''Uma             18-Aug-15        Fixed issues alignments
''prem.k          05-Oct-15        PayrollModel  change to PayCostingShiftModel
''Uma             02-Nov-15        Made changes for filtering 
''Uma             19-Nov-15       changed view only from itemdatabound to preRender, Hide filter on inserting
''Ramsekar.K      08-Mar-15        Restrict Row select while insert and Update. Remove unwanted codes.    
'' Yogesh R       11-May-16        Added the If Condition while assigning the CurrentFilter function in Page_PreRender event.
''Nandhinidevi    02-Dec-16        Fixed issue with grid height. 
''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Tools_Payroll_ucPayrollShift
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim PSkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsShifts.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayCostingShiftModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgShift.MasterTableView.GetColumn("CLIENT_SHIFT_CODE").CurrentFilterValue = "" Then
            rgShift.MasterTableView.GetColumn("CLIENT_SHIFT_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgShift.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgShift.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgShift_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgShift.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PSkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_SHIFT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PSkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgShift.AllowFilteringByColumn = False
            ClearFilterExpression(rgShift)
            rgShift.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgShift.AllowFilteringByColumn = True
            ClearFilterExpression(rgShift)
            rgShift.Rebind()
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgShift.AllowFilteringByColumn = False
            rgShift.Rebind()
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgShift)
        End If
    End Sub

    Protected Sub rgShift_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgShift.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgShift.EditIndexes.Count > 0 Or rgShift.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditShift").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteShift").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Shift : " + DataBinder.Eval(e.Item.DataItem, "CLIENT_SHIFT_CODE").ToString
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgShift.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("CLIENT_SHIFT_CODE").FindControl("rtbClientShiftCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgShift.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("CLIENT_SHIFT_CODE").FindControl("rtbClientShiftCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgShift_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgShift.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgShift_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgShift.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgShift_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgShift.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsShifts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsShifts.Inserted
        If e.Exception Is Nothing Then
            PSkey = DirectCast(e.Entity, PayCostingShiftModel.CLIENT_SHIFT_CODES).CLI_SHIFT_ID
        End If
    End Sub

    Protected Sub edsShifts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsShifts.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdShift.Value = "", "0", hfPayInfoIdShift.Value)
        If rgShift.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgShift, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgShift_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgShift.PreRender
        If PSkey = "" Then
            If rgShift.Items.Count > 0 And rgShift.EditIndexes.Count = 0 And Not rgShift.MasterTableView.IsItemInserted And rgShift.SelectedIndexes.Count = 0 Then
                rgShift.Items(0).Selected = True
                rgShift.SelectedIndexes.Add(0)
            End If
        Else
            If rgShift.MasterTableView.FindItemByKeyValue("CLI_SHIFT_ID", Convert.ToInt32(PSkey)) IsNot Nothing Then
                rgShift.MasterTableView.FindItemByKeyValue("CLI_SHIFT_ID", Convert.ToInt32(PSkey)).Selected = True
            End If
        End If

        If rgShift.EditIndexes.Count = 1 Or rgShift.MasterTableView.IsItemInserted Then
            rgShift.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgShift.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgShift.AllowFilteringByColumn Then
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgShift.AllowFilteringByColumn Then
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgShift.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgShift, "Shift")
        End If
        
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ShiftCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ShiftCol Is GridTemplateColumn Then
                Dim ShiftClmn As GridTemplateColumn = TryCast(ShiftCol, GridTemplateColumn)
                ShiftClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsShifts_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsShifts.Updated
        If e.Exception Is Nothing Then
            PSkey = DirectCast(e.Entity, PayCostingShiftModel.CLIENT_SHIFT_CODES).CLI_SHIFT_ID
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        InitInsertButton.Text = "Shift"
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")
        GridName.MasterTableView.GetColumn("EditShift").Visible = False
        GridName.MasterTableView.GetColumn("DeleteShift").Visible = False
    End Sub
End Class
