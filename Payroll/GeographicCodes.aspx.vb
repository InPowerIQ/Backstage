''========================================================================
' Purpose : To enter the Geographic Codes
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' Revathi.G            18-Mar-15        Initial 
'' Revathi.G            02-Nov-15        To change the Filter Condition for Upper and Lower Case   
'' Saranya.A            13-Nov-15        Fix Alignment issue and Filter Problem
'' Saranya.A            31-Mar-16        Revisit with new documentation
'' M.Ushanandhini       13-Sep-2016      To add Stylesheet
''=======================================================================
''Grid Used
'' 1. rgGeographicCodes  - EntityDataSource - edsGeographicCodes
''
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Payroll_GeographicCodes
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim GCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        ''Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsGeographicCodes.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
    End Sub

    Protected Sub rgGeographicCodes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGeographicCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                GCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("MT_GEO_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            GCkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgGeographicCodes.ClientSettings.Selecting.AllowRowSelect = False
            rgGeographicCodes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgGeographicCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgGeographicCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgGeographicCodes)
            rgGeographicCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgGeographicCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgGeographicCodes)
            rgGeographicCodes.Rebind()
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGeographicCodes.AllowFilteringByColumn = False
            rgGeographicCodes.Rebind()
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGeographicCodes)
        End If

    End Sub

    Protected Sub rgGeographicCodes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGeographicCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgGeographicCodes.EditIndexes.Count > 0 Or rgGeographicCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditGeographicCodes").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteGeographicCodes").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkGeographicCodes"), LinkButton).Text = "Edit Geographic Code : " + DataBinder.Eval(e.Item.DataItem, "GEO_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkGeographicCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkGeographicCodes"), LinkButton).Style.Add("Cursor", "default")
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkGeographicCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkGeographicCodes"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGeographicCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbGeoCode As RadTextBox = TryCast(edititem("GEO_CODE").FindControl("rtbGeoCode"), RadTextBox)
                rtbGeoCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGeographicCodes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbGeoCode As RadTextBox = TryCast(edititem("GEO_CODE").FindControl("rtbGeoCode"), RadTextBox)
                rtbGeoCode.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgGeographicCodes.MasterTableView.GetColumn("GEO_CODE").CurrentFilterValue = "" Then
            rgGeographicCodes.MasterTableView.GetColumn("GEO_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgGeographicCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgGeographicCodes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub edsGeographicCodes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGeographicCodes.Inserted
        If e.Exception Is Nothing Then
            GCkey = DirectCast(e.Entity, PayrollDetailModel.GEOGRAPHIC_CODES).MT_GEO_ID
        End If
    End Sub

    Protected Sub edsGeographicCodes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsGeographicCodes.Inserting
        Dim l_GeoCode = TryCast(e.Entity, PayrollDetailModel.GEOGRAPHIC_CODES)
        If l_GeoCode IsNot Nothing Then
            l_GeoCode.DESCRIPTION = l_GeoCode.DESCRIPTION.Trim.ToUpper
            l_GeoCode.GEO_CODE = l_GeoCode.GEO_CODE.Trim.ToUpper
        End If
       
    End Sub

    Protected Sub edsGeographicCodes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsGeographicCodes.Selecting
        If rgGeographicCodes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgGeographicCodes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsGeographicCodes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsGeographicCodes.Updated
        If e.Exception Is Nothing Then
            GCkey = DirectCast(e.Entity, PayrollDetailModel.GEOGRAPHIC_CODES).MT_GEO_ID
        End If
    End Sub
    Protected Sub edsGeographicCodes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsGeographicCodes.Updating
        Dim l_GeoCode = TryCast(e.Entity, PayrollDetailModel.GEOGRAPHIC_CODES)

        If l_GeoCode IsNot Nothing Then
            l_GeoCode.DESCRIPTION = l_GeoCode.DESCRIPTION.Trim.ToUpper
            l_GeoCode.GEO_CODE = l_GeoCode.GEO_CODE.Trim.ToUpper
        End If
    End Sub

    Protected Sub rgGeographicCodes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGeographicCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGeographicCodes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGeographicCodes.ItemInserted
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

    Protected Sub rgGeographicCodes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGeographicCodes.ItemUpdated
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

    Protected Sub rgGeographicCodes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGeographicCodes.PreRender
        If GCkey = "" Then
            If rgGeographicCodes.Items.Count > 0 And rgGeographicCodes.EditIndexes.Count = 0 And Not rgGeographicCodes.MasterTableView.IsItemInserted And rgGeographicCodes.SelectedIndexes.Count = 0 Then
                rgGeographicCodes.Items(0).Selected = True
                rgGeographicCodes.SelectedIndexes.Add(0)
                rgGeographicCodes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgGeographicCodes.MasterTableView.FindItemByKeyValue("MT_GEO_ID", Convert.ToInt32(GCkey)) IsNot Nothing Then
                rgGeographicCodes.MasterTableView.FindItemByKeyValue("MT_GEO_ID", Convert.ToInt32(GCkey)).Selected = True
            End If
        End If
        If rgGeographicCodes.AllowFilteringByColumn Then
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgGeographicCodes.AllowFilteringByColumn Then
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGeographicCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each GeographicCodesCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf GeographicCodesCol Is GridTemplateColumn Then
                Dim GeographicCodesClmn As GridTemplateColumn = TryCast(GeographicCodesCol, GridTemplateColumn)
                GeographicCodesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
