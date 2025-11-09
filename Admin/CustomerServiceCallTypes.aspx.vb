'=====================================================================================
'' Purpose : To get Admin/Customer Service Call Types

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            13-Oct-2014           Initial
''  Bala                 16-Sep-15             Added in OnClientKeyPressing for (rcbSupervisor) combo box.
''  Revathy               07-Oct-15            Made Change of Admin Model in to AdmClaimsModel
''  Anupriya              11-Nov-15            Added Page Unload Event and Filter
''  Palani               21-Jun-16             Revisit
'====================================================================================
'' Grid Used 
'' 1.rgCustServCallTypes   - EntityDataSource  - edsCustServiceCallTypes , edsSupervisor
''
'====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient


Partial Class Admin_CustomerServiceCallTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim CustCallId As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsCustServiceCallTypes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
        sdsSupervisor.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

    End Sub

    Protected Sub rgCustServCallTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCustServCallTypes.ItemCommand

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbNeedResolution As CheckBox = DirectCast(e.Item.FindControl("cbNeedResolution"), CheckBox)
            edsCustServiceCallTypes.InsertParameters("NEEDS_RESOLUTION_FLAG").DefaultValue = IIf(cbNeedResolution.Checked = True, "Y", "N")

            edsCustServiceCallTypes.UpdateParameters("NEEDS_RESOLUTION_FLAG").DefaultValue = IIf(cbNeedResolution.Checked = True, "Y", "N")
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CustCallId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CST_CALL_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            CustCallId = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgCustServCallTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgCustServCallTypes)
            rgCustServCallTypes.Rebind()
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCustServCallTypes.AllowFilteringByColumn = False
            rgCustServCallTypes.Rebind()
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCustServCallTypes)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgCustServCallTypes)
            rgCustServCallTypes.AllowFilteringByColumn = False
            rgCustServCallTypes.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgCustServCallTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCustServCallTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

    End Sub

    Protected Sub rgCustServCallTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCustServCallTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCustServCallTypes.EditIndexes.Count > 0 Or rgCustServCallTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkCustomerServiceCall"), LinkButton).Text = "Edit Customer Service Call Type : " + DataBinder.Eval(e.Item.DataItem, "CST_CALL_TYP_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkCustomerServiceCall As LinkButton = DirectCast(cmditem.FindControl("lnkCustomerServiceCall"), LinkButton)
                lnkCustomerServiceCall.OnClientClick = "return false"
                lnkCustomerServiceCall.Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkCustomerServiceCall As LinkButton = DirectCast(cmditem.FindControl("lnkCustomerServiceCall"), LinkButton)
                lnkCustomerServiceCall.OnClientClick = "return false"
                lnkCustomerServiceCall.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCustServCallTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_CALL_TYP_CODE").FindControl("rtbTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCustServCallTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_CALL_TYP_CODE").FindControl("rtbTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsCustServiceCallTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustServiceCallTypes.Inserted
        If e.Exception Is Nothing Then
            CustCallId = DirectCast(e.Entity, AdmClaimsModel.CUST_SERVICE_CALL_TYPES).CST_CALL_TYP_ID
        End If
    End Sub

    Protected Sub edsCustServiceCallTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCustServiceCallTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgCustServCallTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgCustServCallTypes, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CS_TYPE = 'MEMBER'"
    End Sub

    Protected Sub edsCustServiceCallTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustServiceCallTypes.Updated
        If e.Exception Is Nothing Then
            CustCallId = DirectCast(e.Entity, AdmClaimsModel.CUST_SERVICE_CALL_TYPES).CST_CALL_TYP_ID
        End If
    End Sub

    Protected Sub rgCustServCallTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCustServCallTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgCustServCallTypes.MasterTableView.GetColumn("CST_CALL_TYP_CODE").CurrentFilterValue = "" Then
            rgCustServCallTypes.MasterTableView.GetColumn("CST_CALL_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustServCallTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCustServCallTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCustServCallTypes.MasterTableView.GetColumn("ORGANIZATION_USERS.USERNAME").CurrentFilterValue = "" Then
            rgCustServCallTypes.MasterTableView.GetColumn("ORGANIZATION_USERS.USERNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgCustServCallTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgCustServCallTypes.PreRender
        If CustCallId = "" Then
            If rgCustServCallTypes.MasterTableView.Items.Count <> 0 And rgCustServCallTypes.SelectedIndexes.Count = 0 And rgCustServCallTypes.EditIndexes.Count = 0 And Not rgCustServCallTypes.MasterTableView.IsItemInserted Then
                rgCustServCallTypes.SelectedIndexes.Add(0)
                rgCustServCallTypes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgCustServCallTypes.MasterTableView.FindItemByKeyValue("CST_CALL_TYP_ID", Convert.ToInt32(CustCallId)) IsNot Nothing Then
                rgCustServCallTypes.MasterTableView.FindItemByKeyValue("CST_CALL_TYP_ID", Convert.ToInt32(CustCallId)).Selected = True
            End If
        End If

        If rgCustServCallTypes.AllowFilteringByColumn Then
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCustServCallTypes.AllowFilteringByColumn Then
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCustServCallTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each CustomerCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CustomerCol Is GridTemplateColumn Then
                Dim CustomerClmn As GridTemplateColumn = TryCast(CustomerCol, GridTemplateColumn)
                CustomerClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
