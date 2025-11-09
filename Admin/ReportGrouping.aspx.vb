'========================================================================
''Purpose : To add Report Grouping

''Who             When           What
''--------        -------        -----------------------
''Shahithya       15-Sep-14      Initial 
''Shahithya       24-Aug-15      ConnectionStrings -Changes 
''Bala            16-Sep-15      Added in OnClientKeyPressing for (rcbTreaties) combo box.
''Shahithya       05-Oct-2015    Model Name = AdmGeneralModel
''
''  Malathy       02-Nov-2015    show filter, hide filter 
''                               Filter case sensitive changes   
''
''poorna.K        13-Sep-2016    Add StyleSheeet
''M.Ushanandhini  19-Dec-2016    Revisit
''=======================================================================================
' Grid Used
' 1. rgRptGrp  - EntityDataSource - edsReportGrouping
' 2. rgTreatyRptGrp - EntityDataSource - edsTreatyRptGrp, edsTreaties
''=======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ReportGrouping
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_TrtyRepGrp As String
    Dim con As New OracleConnection
    ' Dim cmd As New OracleCommand

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
        End If
        hfSaveChang.Value = ""
        edsReportGrouping.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
        edsTreatyRptGrp.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
        sdsTreaties.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgRptGrp_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRptGrp.ItemCommand
        'For row click while inserting  
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgRptGrp.ClientSettings.Selecting.AllowRowSelect = False
            rgRptGrp.ClientSettings.EnablePostBackOnRowClick = False
            rgTreatyRptGrp.ClientSettings.Selecting.AllowRowSelect = False
            rgTreatyRptGrp.ClientSettings.EnablePostBackOnRowClick = False
            rgTreatyRptGrp.Rebind()
        Else
            rgRptGrp.ClientSettings.Selecting.AllowRowSelect = True
            rgRptGrp.ClientSettings.EnablePostBackOnRowClick = True
        End If

        ''For row click while updating
        If e.CommandName = "RowClick" Then
            rgTreatyRptGrp.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgRptGrp.AllowFilteringByColumn = True
            ClearFilterExpression(rgRptGrp)
            rgRptGrp.Rebind()
            TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgRptGrp.AllowFilteringByColumn = False
            ClearFilterExpression(rgRptGrp)
            rgRptGrp.Rebind()
            TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRptGrp)
            rgRptGrp.Rebind()
            rgRptGrp.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgRptGrp_PreRender(sender As Object, e As System.EventArgs) Handles rgRptGrp.PreRender
        If rgRptGrp.EditItems.Count <> 0 Then
            rgRptGrp.SelectedIndexes.Add(rgRptGrp.EditItems.Item(0).ItemIndex)
            rgRptGrp.MasterTableView.Items(rgRptGrp.EditItems.Item(0).ItemIndex).Selected = True
            rgRptGrp.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgRptGrp.MasterTableView.Items.Count <> 0 And rgRptGrp.SelectedIndexes.Count = 0 And rgRptGrp.EditIndexes.Count = 0 And Not rgRptGrp.MasterTableView.IsItemInserted Then
            rgRptGrp.SelectedIndexes.Add(0)
            rgRptGrp.MasterTableView.Items(0).Selected = True
            rgRptGrp.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            rgTreatyRptGrp.Rebind()
        Else
            rgTreatyRptGrp.Rebind()
        End If

        If rgRptGrp.EditItems.Count <> 0 Then
            rgRptGrp.SelectedIndexes.Add(rgRptGrp.EditItems.Item(0).ItemIndex)
            rgRptGrp.MasterTableView.Items(rgRptGrp.EditItems.Item(0).ItemIndex).Selected = True
            rgRptGrp.EditItems.Item(0).FireCommandEvent("RowClick", "")
            rgTreatyRptGrp.Rebind()
        End If

        If rgRptGrp.EditIndexes.Count = 1 Then
            rgRptGrp.ClientSettings.Selecting.AllowRowSelect = False
            rgRptGrp.ClientSettings.EnablePostBackOnRowClick = False
            rgTreatyRptGrp.ClientSettings.Selecting.AllowRowSelect = False
            rgTreatyRptGrp.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgRptGrp.MasterTableView.IsItemInserted Then
            rgTreatyRptGrp.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgRptGrp.AllowFilteringByColumn Then
                TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgRptGrp.AllowFilteringByColumn Then
                TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRptClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub

    Protected Sub rgTreatyRptGrp_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgTreatyRptGrp.ItemCommand
        If e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_TrtyRepGrp = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("TRY_REP_GRP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_TrtyRepGrp = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgTreatyRptGrp.AllowFilteringByColumn = True
            ClearFilterExpression(rgTreatyRptGrp)
            rgTreatyRptGrp.Rebind()
            TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgTreatyRptGrp.AllowFilteringByColumn = False
            rgTreatyRptGrp.Rebind()
            TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgTreatyRptGrp)

        ElseIf e.CommandName = "InitInsert" Then
            hfSaveChang.Value = "Treaty"
            rgTreatyRptGrp.AllowFilteringByColumn = False
            ClearFilterExpression(rgTreatyRptGrp)
            rgTreatyRptGrp.MasterTableView.ClearSelectedItems()
        End If
    End Sub

    Protected Sub rgTreatyRptGrp_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgTreatyRptGrp.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("TryRptEdit").Controls(0), ImageButton).Visible = False
            End If

            ''To hide edit and delete button  while editing
            If rgTreatyRptGrp.EditIndexes.Count > 0 Or rgTreatyRptGrp.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("TryRptEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("TryRptDelete").Controls(0), ImageButton).Visible = False
                End If
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Treaties"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If

        'For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgTreatyRptGrp.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbTreaties"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgTreatyRptGrp_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgTreatyRptGrp.ItemInserted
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

    Protected Sub rgTreatyRptGrp_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgTreatyRptGrp.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsTreatyRptGrp_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsTreatyRptGrp.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgTreatyRptGrp.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgTreatyRptGrp, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.REP_GRP_ID=" & If(rgRptGrp.SelectedValue Is Nothing, "0", rgRptGrp.SelectedValue)
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgTreatyRptGrp.MasterTableView.GetColumn("TREATIES.DESCRIPTION").CurrentFilterValue = "" Then
            rgTreatyRptGrp.MasterTableView.GetColumn("TREATIES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgTreatyRptGrp.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgTreatyRptGrp.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgTreatyRptGrp.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgTreatyRptGrp.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub edsTreatyRptGrp_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTreatyRptGrp.Inserted
        If e.Exception Is Nothing Then
            l_TrtyRepGrp = TryCast(e.Entity, AdmGeneralModel.TREATY_REPORT_GROUPINGS).TRY_REP_GRP_ID
        End If
    End Sub

    Protected Sub edsTreatyRptGrp_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsTreatyRptGrp.Updated
        If e.Exception Is Nothing Then
            l_TrtyRepGrp = TryCast(e.Entity, AdmGeneralModel.TREATY_REPORT_GROUPINGS).TRY_REP_GRP_ID
        End If
    End Sub

    Protected Sub edsReportGrouping_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReportGrouping.Selecting
        If rgRptGrp.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRptGrp, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgTreatyRptGrp_PreRender(sender As Object, e As System.EventArgs) Handles rgTreatyRptGrp.PreRender
        If l_TrtyRepGrp = "" Then
            If rgTreatyRptGrp.MasterTableView.Items.Count <> 0 And rgTreatyRptGrp.MasterTableView.IsItemInserted <> True Then
                If rgTreatyRptGrp.SelectedIndexes.Count = 0 And rgTreatyRptGrp.EditIndexes.Count = 0 Then
                    rgTreatyRptGrp.SelectedIndexes.Add(0)
                    rgTreatyRptGrp.MasterTableView.Items(0).Selected = True
                    rgTreatyRptGrp.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgTreatyRptGrp.MasterTableView.FindItemByKeyValue("TRY_REP_GRP_ID", Convert.ToInt32(l_TrtyRepGrp)) IsNot Nothing Then
                rgTreatyRptGrp.MasterTableView.FindItemByKeyValue("TRY_REP_GRP_ID", Convert.ToInt32(l_TrtyRepGrp)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgTreatyRptGrp.AllowFilteringByColumn Then
                TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgTreatyRptGrp.AllowFilteringByColumn Then
                TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgTreatyRptGrp.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf Col Is GridBoundColumn Then
                Dim Clmn As GridBoundColumn = TryCast(Col, GridBoundColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
