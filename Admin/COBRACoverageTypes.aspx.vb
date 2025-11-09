''================================================================================================================================
' Purpose : To add COBRA Coverage Types.

' Who                        When           What
''--------                   -------        -------
''Siddharth                 08-Sep-14      Intial
''
''Bala                      16-Sep-15      Added in OnClientKeyPressing for (rcbSubset,rcbCoverage) combo box.
''Shahithya                 05-Oct-2015    Model Name = GeneralModel
''
''Saravanan Thangaraj       02-Nov-2015     implemented Show filter and Filter insensitive Implemented
''Vignesh                   12-Sep-2016    Added Stylesheet Link.
''================================================================================================================================
' Grid used
' 1. rgCobraCoverageTypes - EntityDataSource - edsCobraCoverageTypes, edsCoverageTypes

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_COBRA_Coverage_Types
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_CvgTypes As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsCobraCoverageTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        edsCoverageTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgCobraCoverageTypes.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCobraCoverageTypes.Columns(2).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgCobraCoverageTypes.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgCobraCoverageTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCobraCoverageTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_CvgTypes = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CBR_GRP_CVG_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_CvgTypes = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgCobraCoverageTypes.AllowFilteringByColumn = True
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCobraCoverageTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCobraCoverageTypes.AllowFilteringByColumn = False
            ClearFilter(rgCobraCoverageTypes)
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCobraCoverageTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgCobraCoverageTypes)
            rgCobraCoverageTypes.Rebind()
            rgCobraCoverageTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgCobraCoverageTypes.Rebind()
        End If
    End Sub

    Protected Sub rgCobraCoverageTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCobraCoverageTypes.ItemDataBound
      

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgCobraCoverageTypes.EditIndexes.Count > 0 Or rgCobraCoverageTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit COBRA Coverage Type: " + DataBinder.Eval(e.Item.DataItem, "COVERAGE_TYPES.CVG_TYP_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add COBRA Coverage Type"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCobraCoverageTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCobraCoverageTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsCobraCoverageTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_CobraCoverageTpes = TryCast(e.Entity, GeneralModel.COBRA_GROUP_CVG_TYPES)
        If l_CobraCoverageTpes IsNot Nothing Then
            l_CobraCoverageTpes.CVG_TYP_ID = l_CobraCoverageTpes.CVG_TYP_ID
            l_CobraCoverageTpes.CVG_TYP_ID_SUBSET_OF = l_CobraCoverageTpes.CVG_TYP_ID_SUBSET_OF
        End If
    End Sub

    Protected Sub rgCobraCoverageTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCobraCoverageTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCobraCoverageTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCobraCoverageTypes.ItemInserted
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

    Protected Sub rgCobraCoverageTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCobraCoverageTypes.ItemUpdated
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

    Protected Sub edsCobraCoverageTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCobraCoverageTypes.Inserted
        If e.Exception Is Nothing Then
            l_CvgTypes = TryCast(e.Entity, GeneralModel.COBRA_GROUP_CVG_TYPES).CBR_GRP_CVG_TYP_ID
        End If
    End Sub

    Protected Sub edsCobraCoverageTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCobraCoverageTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgCobraCoverageTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgCobraCoverageTypes, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub edsCobraCoverageTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCobraCoverageTypes.Updated
        If e.Exception Is Nothing Then
            l_CvgTypes = TryCast(e.Entity, GeneralModel.COBRA_GROUP_CVG_TYPES).CBR_GRP_CVG_TYP_ID
        End If
    End Sub

    Protected Sub rgCobraCoverageTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCobraCoverageTypes.PreRender
        If l_CvgTypes = "" Then
            If rgCobraCoverageTypes.MasterTableView.Items.Count <> 0 And rgCobraCoverageTypes.MasterTableView.IsItemInserted <> True Then
                If rgCobraCoverageTypes.SelectedIndexes.Count = 0 And rgCobraCoverageTypes.EditIndexes.Count = 0 Then
                    rgCobraCoverageTypes.SelectedIndexes.Add(0)
                    rgCobraCoverageTypes.MasterTableView.Items(0).Selected = True
                    rgCobraCoverageTypes.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgCobraCoverageTypes.MasterTableView.FindItemByKeyValue("CBR_GRP_CVG_TYP_ID", Convert.ToInt32(l_CvgTypes)) IsNot Nothing Then
                rgCobraCoverageTypes.MasterTableView.FindItemByKeyValue("CBR_GRP_CVG_TYP_ID", Convert.ToInt32(l_CvgTypes)).Selected = True
            End If
        End If
        If rgCobraCoverageTypes.AllowFilteringByColumn Then
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCobraCoverageTypes.AllowFilteringByColumn Then
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCobraCoverageTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
