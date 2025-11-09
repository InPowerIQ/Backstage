''=======================================================================================================
''
'   Who                 When                Purpose
''  --------            -------             ------
''  Shankari            02-Nov-15           Filter Changes - Upper Case
''  Vignesh             12-Sep-16           Added Stylesheet Link.

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_ACAReportingSetup
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ACA_REP_STA_ID As String
    Dim l_ACA_COV_ID As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsACAReport.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        edsACACoverage.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
    End Sub


    Protected Sub rgACARepStatus_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACARepStatus.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ACA_REP_STA_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_REP_STA_ID").ToString

            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ACA_REP_STA_ID = ""

        End If

        If e.CommandName = "PerformInsert" Then
            If Not TryCast(e.Item.FindControl("chinsDisplayFlag"), CheckBox) Is Nothing Then
                edsACAReport.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chinsDisplayFlag"), CheckBox).Checked = True, "Y", "N")
            End If

            If Not TryCast(e.Item.FindControl("chinsExcludeRepFlg"), CheckBox) Is Nothing Then
                edsACAReport.InsertParameters("EXCLUDE_REPORT_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chinsExcludeRepFlg"), CheckBox).Checked = True, "Y", "N")
            End If

        ElseIf e.CommandName = "Update" Then
            If Not TryCast(e.Item.FindControl("chbDisplayFlag"), CheckBox) Is Nothing Then
                edsACAReport.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chbDisplayFlag"), CheckBox).Checked = True, "Y", "N")
            End If

            If Not TryCast(e.Item.FindControl("chExcludeRepFlg"), CheckBox) Is Nothing Then
                edsACAReport.UpdateParameters("EXCLUDE_REPORT_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chExcludeRepFlg"), CheckBox).Checked = True, "Y", "N")
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgACARepStatus.AllowFilteringByColumn = True
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgACARepStatus.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACARepStatus.AllowFilteringByColumn = False
            ACAReportClrFiltr(rgACARepStatus)
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgACARepStatus.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ACAReportClrFiltr(rgACARepStatus)
            rgACARepStatus.Rebind()
            rgACARepStatus.AllowFilteringByColumn = True

        End If

        If e.CommandName = "RowClick" Then
            rgACARepStatus.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            rgACARepStatus.MasterTableView.IsItemInserted = False
            If rgACARepStatus.EditItems.Count > 0 Then
                rgACARepStatus.EditItems(0).Edit = False
            End If
            rgACARepStatus.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgACARepStatus.Rebind()
        End If


    End Sub
    Protected Sub ACAReportClrFiltr(ByVal filtergrid As RadGrid)
        For Each ACARepCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf ACARepCol Is GridBoundColumn Then
                Dim ACARepClumn As GridBoundColumn = TryCast(ACARepCol, GridBoundColumn)
                ACARepClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgACARepStatus_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgACARepStatus.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing

            If rgACARepStatus.EditIndexes.Count > 0 Or rgACARepStatus.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("ACAReportEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteExclude").Controls(0), ImageButton).Visible = False
                End If
            End If



            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit ACA Report Setup  : " + DataBinder.Eval(e.Item.DataItem, "STATUS_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACAReportShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACAReportClrFiltr"), LinkButton).Visible = False
            End If


            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkACAReportShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACAReportClrFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If

        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACARepStatus.MasterTableView.IsItemInserted Then
            Dim Item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(Item.FindControl("rtbStatusCode"), RadTextBox).Focus()
            TryCast(Item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
            TryCast(Item.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(Item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACARepStatus.MasterTableView.IsItemInserted Then
            Dim Item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(Item.FindControl("rtbStatusCode"), RadTextBox).Focus()
            TryCast(Item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(Item.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(Item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If


    End Sub


    Protected Sub rgACARepStatus_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgACARepStatus.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub


    Protected Sub rgACARepStatus_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACARepStatus.ItemInserted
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


    Protected Sub rgACARepStatus_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACARepStatus.ItemUpdated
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


    Protected Sub rgACARepStatus_PreRender(sender As Object, e As System.EventArgs) Handles rgACARepStatus.PreRender

        If l_ACA_REP_STA_ID <> "" Then

            If rgACARepStatus.MasterTableView.FindItemByKeyValue("ACA_REP_STA_ID", Convert.ToInt32(l_ACA_REP_STA_ID)) IsNot Nothing Then
                rgACARepStatus.MasterTableView.FindItemByKeyValue("ACA_REP_STA_ID", Convert.ToInt32(l_ACA_REP_STA_ID)).Selected = True
            End If
        End If


        If rgACARepStatus.AllowFilteringByColumn Then
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgACARepStatus.AllowFilteringByColumn Then
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgACARepStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACAReportClrFiltr"), LinkButton).Visible = False
        End If

    End Sub
    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgACARepStatus.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgACARepStatus.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgACARepStatus.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgACARepStatus.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith


        rgACACoverages.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgACACoverages.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgACACoverages.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgACACoverages.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith

    End Sub



    Protected Sub edsACAReport_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACAReport.Inserted
        If e.Exception Is Nothing Then
            l_ACA_REP_STA_ID = TryCast(e.Entity, GeneralModel.ACA_REPORT_STATUS).ACA_REP_STA_ID

        End If
    End Sub


    Protected Sub edsACAReport_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACAReport.Updated
        If e.Exception Is Nothing Then
            l_ACA_REP_STA_ID = TryCast(e.Entity, GeneralModel.ACA_REPORT_STATUS).ACA_REP_STA_ID
        End If
    End Sub


    Protected Sub rgACACoverages_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACACoverages.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancle" Then
            If e.Item.ItemIndex <> -1 Then
                l_ACA_COV_ID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_COV_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ACA_COV_ID = ""
        End If

        If e.CommandName = "PerformInsert" Then
            If Not TryCast(e.Item.FindControl("chinsDisplay"), CheckBox) Is Nothing Then
                edsACACoverage.InsertParameters("DISPLAY_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chinsDisplay"), CheckBox).Checked = True, "Y", "N")
            End If

            If Not TryCast(e.Item.FindControl("chinsExcludeRepFlg"), CheckBox) Is Nothing Then
                edsACACoverage.InsertParameters("EXCLUDE_REPORT_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chinsExcludeRepFlg"), CheckBox).Checked = True, "Y", "N")
            End If

        ElseIf e.CommandName = "Update" Then
            If Not TryCast(e.Item.FindControl("chDisplay"), CheckBox) Is Nothing Then
                edsACACoverage.UpdateParameters("DISPLAY_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chDisplay"), CheckBox).Checked = True, "Y", "N")
            End If

            If Not TryCast(e.Item.FindControl("chExclude"), CheckBox) Is Nothing Then
                edsACACoverage.UpdateParameters("EXCLUDE_REPORT_FLAG").DefaultValue = IIf(TryCast(e.Item.FindControl("chExclude"), CheckBox).Checked = True, "Y", "N")
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgACACoverages.AllowFilteringByColumn = True
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).CommandName = "RemoveFilter"
            rgACACoverages.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgACACoverages.AllowFilteringByColumn = False
            ACAReportClrFiltr(rgACACoverages)
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).CommandName = "ShowFilter"
            rgACACoverages.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ACAReportClrFiltr(rgACACoverages)
            rgACACoverages.Rebind()
            rgACACoverages.AllowFilteringByColumn = True

        End If
        If e.CommandName = "RowClick" Then
            rgACACoverages.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            rgACACoverages.MasterTableView.IsItemInserted = False
            If rgACACoverages.EditItems.Count > 0 Then
                rgACACoverages.EditItems(0).Edit = False
            End If

            rgACARepStatus.Rebind()
        End If

        If e.CommandName = "RebindGrid" Then
            rgACACoverages.Rebind()
        End If

    End Sub


    Protected Sub rgACACoverages_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgACACoverages.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'hide edit and delete imagebutton while editing
            If rgACACoverages.EditIndexes.Count > 0 Or rgACACoverages.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditACACoverage").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteACACoverage").Controls(0), ImageButton).Visible = False
                End If
            End If


            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit ACACoverage : " + DataBinder.Eval(e.Item.DataItem, "ACA_CVG_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACACoverageShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACACoverageClrFiltr"), LinkButton).Visible = False
            End If






            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkACACoverageShwFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkACACoverageClrFiltr"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
            End If




        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgACACoverages.MasterTableView.IsItemInserted Then
            Dim Item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(Item.FindControl("rtbCode"), RadTextBox).Focus()
            TryCast(Item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
            TryCast(Item.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(Item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgACACoverages.MasterTableView.IsItemInserted Then
            Dim Item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(Item.FindControl("rtbCode"), RadTextBox).Focus()
            TryCast(Item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
            TryCast(Item.FindControl("CancelButton"), ImageButton).TabIndex = 6
            TryCast(Item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

    End Sub

    Protected Sub rgACACoverages_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgACACoverages.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub


    Protected Sub rgACACoverages_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgACACoverages.ItemInserted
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


    Protected Sub rgACACoverages_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgACACoverages.ItemUpdated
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


    Protected Sub rgACACoverages_PreRender(sender As Object, e As System.EventArgs) Handles rgACACoverages.PreRender
        If l_ACA_COV_ID <> "" Then

            If rgACACoverages.MasterTableView.FindItemByKeyValue("ACA_COV_ID", Convert.ToInt32(l_ACA_COV_ID)) IsNot Nothing Then
                rgACACoverages.MasterTableView.FindItemByKeyValue("ACA_COV_ID", Convert.ToInt32(l_ACA_COV_ID)).Selected = True
            End If
        End If


        If rgACACoverages.AllowFilteringByColumn Then
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).Text = "Hide Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgACACoverages.AllowFilteringByColumn Then
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageShwFiltr"), LinkButton).Text = "Show Filter"
            TryCast(rgACACoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkACACoverageClrFiltr"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsACAReport_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACAReport.Selecting
        If rgACARepStatus.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgACARepStatus, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub edsACACoverage_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsACACoverage.Selecting
        If rgACACoverages.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgACACoverages, e.DataSource.Where).ToUpper
        End If
    End Sub
    Protected Sub edsACACoverage_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACACoverage.Inserted
        If e.Exception Is Nothing Then
            l_ACA_COV_ID = TryCast(e.Entity, GeneralModel.ACA_COVERAGES).ACA_COV_ID
        End If
    End Sub


    Protected Sub edsACACoverage_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsACACoverage.Updated
        If e.Exception Is Nothing Then
            l_ACA_COV_ID = TryCast(e.Entity, GeneralModel.ACA_COVERAGES).ACA_COV_ID
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
