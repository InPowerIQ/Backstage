'' ===============================================================================================================================================================================
'' ===============================================================================================================================================================================
''  Purpose:  To Insert the Coverages for the Plans
''
''  Parameters:1. hfCoveragevTypId        - "PLN_ID" 
''===============================================================================================================================================================================
'' Modification History:
'' 
''
''  Who             When            What
'' --------         ---------       ------------------------------------------
''
'' Sethupathi        23-Mar-2015     User Control for Displaying Coverages Based on Plans
'' Anandhi           02-Oct-2015     Model Name = SetupPlanModel
'' KaviKumar        30-Oct-2015     Chaged CommanItemTemplate For Filtering
''=============================================================================================================================================================================
Imports Telerik.Web.UI

Partial Class Tools_ucPlanCoverages
    Inherits System.Web.UI.UserControl
    Dim l_Coverage As String = ""
    Dim l_ConnStr As New ConnString

    Protected Sub page_load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        lblCoverageErrMsg.Text = ""
        edsCoverage.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlanModel")
        edsCoverageTypes.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "SetupPlanModel")

        If Request("Context") = "View" Then
            rgPlanCoverages.MasterTableView.Columns.FindByUniqueName("CoverageDelete").Visible = False
            rgPlanCoverages.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgPlanCoverages_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanCoverages.ItemCommand
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                l_Coverage = argument.NewValues("COVERAGE_TYPES.CVG_TYP_CODE")
                Dim oldValues As Hashtable = argument.OldValues
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("COVERAGE_TYPES.CVG_TYP_CODE")
                newValues.Add("CVG_TYP_ID", l_Coverage)
            End If
        End If

        If e.CommandName = "RebindGrid" Then

        End If

        If e.CommandName = "ShowFilter" Then
            rgPlanCoverages.AllowFilteringByColumn = True
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPlanCoverages.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlanCoverages.AllowFilteringByColumn = False
            PlnCvgClearFilter(rgPlanCoverages)
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).CommandName = "ShowFilter"
            rgPlanCoverages.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PlnCvgClearFilter(rgPlanCoverages)
            rgPlanCoverages.Rebind()
            rgPlanCoverages.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub PlnCvgClearFilter(filtergrid As RadGrid)
        For Each Plncvgcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Plncvgcol Is GridTemplateColumn Then
                Dim CvgClumn As GridTemplateColumn = TryCast(Plncvgcol, GridTemplateColumn)
                CvgClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPlanCoverages_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanCoverages.ItemDataBound
        'To select first record
        If rgPlanCoverages.MasterTableView.Items.Count <> 0 And rgPlanCoverages.MasterTableView.IsItemInserted <> True Then
            If rgPlanCoverages.SelectedIndexes.Count = 0 And rgPlanCoverages.EditIndexes.Count = 0 Then
                rgPlanCoverages.SelectedIndexes.Add(0)
                rgPlanCoverages.MasterTableView.Items(0).Selected = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("CoverageDelete").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Coverage - {0}?');", TryCast(dataitem.FindControl("lblCvgType"), Label).Text)
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Add Coverages"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsBtn.Text = "Coverages"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If



    End Sub

    Protected Sub rgPlanCoverages_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanCoverages.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))

            End If

        End If
    End Sub

    Protected Sub rgPlanCoverages_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanCoverages.ItemInserted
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


    Protected Sub edsCoverage_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCoverage.Selecting
        If hfCoveragevTypId.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it.PLN_ID = " + hfCoveragevTypId.Value
        Else
            e.DataSource.Where = "it.PLN_ID = 0"
        End If

        If rgPlanCoverages.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgPlanCoverages, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgPlanCoverages_PreRender(sender As Object, e As System.EventArgs) Handles rgPlanCoverages.PreRender
        If rgPlanCoverages.AllowFilteringByColumn Then
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlanCoverages.AllowFilteringByColumn Then
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanCoverages.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnCvgClearFilter"), LinkButton).Visible = False
        End If
    End Sub


    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgPlanCoverages.MasterTableView.Columns(0).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub
End Class




