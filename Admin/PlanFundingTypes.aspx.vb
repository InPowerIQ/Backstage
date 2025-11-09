'========================================================================
''Purpose : To add Plan Funding Types

''Who             When           What
''--------        -------        -----------------------
''Shahithya       21-Aug-14      Initial 
''
''Shahithya       05-Oct-2015    Model Name = AdmGeneralModel
''
''Malathy       02-Nov-2015      show filter, hide filter 
''                               Filter case sensitive changes   
''
''Poorna.K      13-Sep-2016      Add StyleSheeet
'' 
'' PremKumarK.k.    30-Nov-2016  Revisit
' Grid Used
' 1. rgPlanFundingTypes  - EntityDataSource - edsPlanFundingTypes
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PlanFundingTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_PlnFundType As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsPlanFundingTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub rgPlanFundingTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanFundingTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_PlnFundType = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLN_FND_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_PlnFundType = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPlanFundingTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPlanFundingTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPlanFundingTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlanFundingTypes)
            rgPlanFundingTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPlanFundingTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgPlanFundingTypes)
            rgPlanFundingTypes.Rebind()
            TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlanFundingTypes.AllowFilteringByColumn = False
            rgPlanFundingTypes.Rebind()
            TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPlanFundingTypes)
        End If
    End Sub

    Protected Sub rgPlanFundingTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanFundingTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            ''To hide edit and delete button  while editing
            If rgPlanFundingTypes.EditIndexes.Count > 0 Or rgPlanFundingTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("PlanFundingTypesEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("PlanDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Plan Funding Type : " + DataBinder.Eval(e.Item.DataItem, "PLN_FND_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Plan Funding Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlanFundingTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPlFunCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlanFundingTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPlFunCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsPlanFundingTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_PlanFundingTypes = TryCast(e.Entity, AdmGeneralModel.PLAN_FUNDING_TYPES)
        If l_PlanFundingTypes IsNot Nothing Then
            l_PlanFundingTypes.PLN_FND_TYP_CODE = l_PlanFundingTypes.PLN_FND_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgPlanFundingTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanFundingTypes.ItemInserted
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

    Protected Sub rgPlanFundingTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlanFundingTypes.ItemUpdated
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

    Protected Sub rgPlanFundingTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanFundingTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgPlanFundingTypes.MasterTableView.GetColumn("PLN_FND_TYP_CODE").CurrentFilterValue = "" Then
            rgPlanFundingTypes.MasterTableView.GetColumn("PLN_FND_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgPlanFundingTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPlanFundingTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgPlanFundingTypes.MasterTableView.GetColumn("CREATED_BY").CurrentFilterValue = "" Then
            rgPlanFundingTypes.MasterTableView.GetColumn("CREATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlanFundingTypes.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterValue = "" Then
            rgPlanFundingTypes.MasterTableView.GetColumn("CREATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPlanFundingTypes.MasterTableView.GetColumn("LAST_UPDATED_BY").CurrentFilterValue = "" Then
            rgPlanFundingTypes.MasterTableView.GetColumn("LAST_UPDATED_BY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlanFundingTypes.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterValue = "" Then
            rgPlanFundingTypes.MasterTableView.GetColumn("LAST_UPDATE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub edsPlanFundingTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanFundingTypes.Inserted
        If e.Exception Is Nothing Then
            l_PlnFundType = TryCast(e.Entity, AdmGeneralModel.PLAN_FUNDING_TYPES).PLN_FND_ID
        End If
    End Sub

    Protected Sub edsPlanFundingTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlanFundingTypes.Selecting
        If rgPlanFundingTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPlanFundingTypes, e.DataSource.Where).ToUpper
            e.DataSource.Where = e.DataSource.Where.Replace("IT.LAST_UPDATE_DATE", "TRUNCATETIME(IT.LAST_UPDATE_DATE)")
            e.DataSource.Where = e.DataSource.Where.Replace("IT.CREATION_DATE", "TRUNCATETIME(IT.CREATION_DATE)")
        End If
    End Sub

    Protected Sub edsPlanFundingTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanFundingTypes.Updated
        If e.Exception Is Nothing Then
            l_PlnFundType = TryCast(e.Entity, AdmGeneralModel.PLAN_FUNDING_TYPES).PLN_FND_ID
        End If
    End Sub

    Protected Sub rgPlanFundingTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgPlanFundingTypes.PreRender
        If l_PlnFundType = "" Then
            If rgPlanFundingTypes.MasterTableView.Items.Count <> 0 And rgPlanFundingTypes.MasterTableView.IsItemInserted <> True Then
                If rgPlanFundingTypes.SelectedIndexes.Count = 0 And rgPlanFundingTypes.EditIndexes.Count = 0 Then
                    rgPlanFundingTypes.SelectedIndexes.Add(0)
                    rgPlanFundingTypes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgPlanFundingTypes.MasterTableView.FindItemByKeyValue("PLN_FND_ID", Convert.ToInt32(l_PlnFundType)) IsNot Nothing Then
                rgPlanFundingTypes.MasterTableView.FindItemByKeyValue("PLN_FND_ID", Convert.ToInt32(l_PlnFundType)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgPlanFundingTypes.AllowFilteringByColumn Then
                TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgPlanFundingTypes.AllowFilteringByColumn Then
                TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgPlanFundingTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridColumn Then
                Dim Clmn As GridColumn = TryCast(Col, GridColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
