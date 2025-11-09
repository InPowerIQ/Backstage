'=====================================================================================
'' Purpose : To get Admin/Customer Service Response Code

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            15-Oct-2014           Initial
''
''  Revathy               07-Oct-15            Made Change of Admin Model in to AdmClaimsModel
''
'' Saranya. A             21-Jun-2016    Revisit
'====================================================================================
'' Grid Used
'' 1.rgCustServResponseCode  - EntityDatasource - edsCustServResponseCode
''
'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_CustomerServiceResponseCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim Custservid As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsCustServResponseCode.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmClaimsModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each CustServResponseCodecol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf CustServResponseCodecol Is GridTemplateColumn Then
                Dim CustServResponseCodeClmn As GridTemplateColumn = TryCast(CustServResponseCodecol, GridTemplateColumn)
                CustServResponseCodeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgCustServResponseCode_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCustServResponseCode.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Custservid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CST_RESP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            Custservid = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCustServResponseCode.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgCustServResponseCode.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgCustServResponseCode.AllowFilteringByColumn = False
            ClearFilterExpression(rgCustServResponseCode)
            rgCustServResponseCode.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgCustServResponseCode.AllowFilteringByColumn = True
            ClearFilterExpression(rgCustServResponseCode)
            rgCustServResponseCode.Rebind()
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCustServResponseCode.AllowFilteringByColumn = False
            rgCustServResponseCode.Rebind()
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCustServResponseCode)
        End If
    End Sub

    Protected Sub rgCustServResponseCode_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCustServResponseCode.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCustServResponseCode.EditIndexes.Count > 0 Or rgCustServResponseCode.MasterTableView.IsItemInserted Then
                Dim imgedit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgedit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Cutomer Service Response Code: " + DataBinder.Eval(e.Item.DataItem, "CST_RESPONSE_CODE").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
         
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCustServResponseCode.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_RESPONSE_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCustServResponseCode.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_RESPONSE_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub edsCustServResponseCode_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustServResponseCode.Inserted
        If e.Exception Is Nothing Then
            Custservid = DirectCast(e.Entity, AdmClaimsModel.CUST_SERVICE_RESPONSE_CODES).CST_RESP_ID
        End If
    End Sub

    Protected Sub edsCustServResponseCode_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCustServResponseCode.Selecting
        If rgCustServResponseCode.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCustServResponseCode, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCustServResponseCode_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustServResponseCode.Updated
        If e.Exception Is Nothing Then
            Custservid = DirectCast(e.Entity, AdmClaimsModel.CUST_SERVICE_RESPONSE_CODES).CST_RESP_ID
        End If
    End Sub

    Protected Sub rgCustServResponseCode_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCustServResponseCode.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCustServResponseCode_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCustServResponseCode.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCustServResponseCode_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCustServResponseCode.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgCustServResponseCode.MasterTableView.GetColumn("CST_RESPONSE_CODE").CurrentFilterValue = "" Then
            rgCustServResponseCode.MasterTableView.GetColumn("CST_RESPONSE_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgCustServResponseCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCustServResponseCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgCustServResponseCode_PreRender(sender As Object, e As System.EventArgs) Handles rgCustServResponseCode.PreRender
        If Custservid = "" Then
            If rgCustServResponseCode.MasterTableView.Items.Count <> 0 And rgCustServResponseCode.SelectedIndexes.Count = 0 And rgCustServResponseCode.EditIndexes.Count = 0 And Not rgCustServResponseCode.MasterTableView.IsItemInserted Then
                rgCustServResponseCode.SelectedIndexes.Add(0)
                rgCustServResponseCode.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgCustServResponseCode.MasterTableView.FindItemByKeyValue("CST_RESP_ID", Convert.ToInt32(Custservid)) IsNot Nothing Then
                rgCustServResponseCode.MasterTableView.FindItemByKeyValue("CST_RESP_ID", Convert.ToInt32(Custservid)).Selected = True
            End If
        End If

        If rgCustServResponseCode.AllowFilteringByColumn Then
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCustServResponseCode.AllowFilteringByColumn Then
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCustServResponseCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
