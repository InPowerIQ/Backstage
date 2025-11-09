''================================================================================================================================
' Purpose : To add OtherCoverage

'    Who             When           What
'' --------        -------        -------
'' Siddharth       14-Nov-14      Intial
''
'' Siddharth       02-Nov-14      Fixed the show filter alignment issues and fixed the filtering allows uppercase, lowercase
''
'' Shahithya       16-Nov-2015    To Change Grid Created function
''================================================================================================================================
' Grid used
' 1. rgOtherCoverage - EntityDataSource - edsOtherCoverage, edsPlanType

''================================================================================================================================

Imports Telerik.Web.UI

Partial Class Tools_ucOtherCoverage
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim OtherCvgType As String = ""
    Dim l_OthCvg As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsOtherCoverage.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        edsPlanType.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")

        lblErrMsg.Text = ""
        If Request("Context") = "View" Then
            rgOtherCoverage.MasterTableView.Columns.FindByUniqueName("OtherCvgDeletecolumn").Visible = False
            rgOtherCoverage.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgOtherCoverage_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOtherCoverage.ItemCommand
        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim newValues As Hashtable = argument.NewValues
            newValues("PRIMARY_FLAG") = IIf(newValues("PRIMARY_FLAG") = "true", "Y", "N")
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                l_OthCvg = argument.NewValues("PLAN_TYPES.PLN_TYP_CODE")
                Dim oldValues As Hashtable = argument.OldValues
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("PLAN_TYPES.PLN_TYP_CODE")
                newValues.Add("PLN_TYP_ID", l_OthCvg)
            End If
        End If

        If e.CommandName = "RebindGrid" Then

        End If

        If e.CommandName = "ShowFilter" Then
            rgOtherCoverage.AllowFilteringByColumn = True
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).CommandName = "RemoveFilter"
            rgOtherCoverage.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgOtherCoverage.AllowFilteringByColumn = False
            OthCvgClearFilter(rgOtherCoverage)
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).CommandName = "ShowFilter"
            rgOtherCoverage.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            OthCvgClearFilter(rgOtherCoverage)
            rgOtherCoverage.Rebind()
            rgOtherCoverage.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub OthCvgClearFilter(filtergrid As RadGrid)
        For Each Plncvgcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Plncvgcol Is GridTemplateColumn Then
                Dim CvgClumn As GridTemplateColumn = TryCast(Plncvgcol, GridTemplateColumn)
                CvgClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgOtherCoverage_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgOtherCoverage.ItemDataBound
        If TypeOf e.Item Is GridCommandItem Then
            Dim cmditem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmditem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsbtn.Text = "Other Coverage"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("OtherCvgDeletecolumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete the Coverage Type - {0}?');", TryCast(dataitem.FindControl("lblCvgType"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgOtherCoverage_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgOtherCoverage.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgOtherCoverage_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgOtherCoverage.ItemInserted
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

    Protected Sub rgOtherCoverage_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgOtherCoverage.ItemUpdated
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

    Protected Sub rgOtherCoverage_PreRender(sender As Object, e As System.EventArgs) Handles rgOtherCoverage.PreRender
        Dim rcbPlanType As RadComboBox = TryCast(rgOtherCoverage.MasterTableView.GetBatchEditorContainer("PLAN_TYPES.PLN_TYP_CODE"), Panel).FindControl("rcbPlanTyp")
        rcbPlanType.DataSourceID = "edsPlanType"
        rcbPlanType.DataTextField = "PLN_TYP_CODE"
        rcbPlanType.DataValueField = "PLN_TYP_ID"
        rcbPlanType.DataBind()

        If rgOtherCoverage.AllowFilteringByColumn Then
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgOtherCoverage.AllowFilteringByColumn Then
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgOtherCoverage.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOthCvgClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsOtherCoverage_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsOtherCoverage.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.PTY_ID=" & If(hfOtherCvgID.Value = "", "0", hfOtherCvgID.Value)

        If rgOtherCoverage.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgOtherCoverage, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgOtherCoverage.Columns(0).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgOtherCoverage.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgOtherCoverage.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgOtherCoverage.Columns(3).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgOtherCoverage.Columns(4).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgOtherCoverage.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub
End Class
