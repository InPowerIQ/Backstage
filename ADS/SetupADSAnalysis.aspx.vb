'' Purpose : To Create ADS Category, Goals and Similars, Group Information and ADS Comments  for Risk Analysis

''      Who                                 When                What  
''   ----------                          -----------           -------
''  Palani,Prem,Ramsekar,Saranya. A       04-18-2016          Initial
''
''  Surendar.R                            09-13-2016          To add style sheet
''
'' Sruthi G                               03-27-2020          Cloud Migration

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Partial Class ADS_SetupADSAnalysis
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand

    '' Added by Palani - Begin
    Dim AdsCatID As String = ""
    Dim AdsProCatID As String = ""
    Dim AdsCatCode As String = ""
    Dim ProcCode As String = ""
    Dim CatCode As String = ""

    '' Added by Prem - Begin
    Dim edititem As GridEditableItem
    Dim CatKey As String
    Dim rcbGroup As RadComboBox

    '' Added by Ramsekar - Begin
    Dim ADSGrpKey As String = ""

    '' Added by Saranya - Begin
    Dim Commentskey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        '' Added by Palani - Begin
        edsCategories.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAnalysisModel")
        edsProCategory.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "ADSAnalysisModel")
        hfCategory.Value = ""
        '' Added by Palani - End

        '' Added by Prem - Begin
        edsADSGoalSimilar.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSAnalysisModel")
        sdsGoalCategories.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsSimilarCategories.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsADSSimilar.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSAnalysisModel")
        sdsGroup.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rcbCopyGroup.OnClientSelectedIndexChanged = "rcbCopyGroup_OnClientSelectedIndexChanged"

        '' Added by Prem - End

        '' Added by Saranya - Begin
        edsADSComments.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSAnalysisModel")
        '' Added by Saranya - End

        '' Added by Ramsekar - Begin
        edsADSGroupInfo.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ADSAnalysisModel")
        TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "Y"
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbGroup_SelectedIndexChanged
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_SelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        rcbGroup.AutoPostBack = True
        rcbGroup.Focus()
        '' Added by Ramsekar - End
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgGroupInfo.MasterTableView.GetColumn("CLASS_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgGroupInfo.MasterTableView.GetColumn("RECIPIENT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgGroupInfo.MasterTableView.GetColumn("RECIPIENT_EMAIL").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgGroupInfo.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgADSComments.MasterTableView.GetColumn("AREA").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgADSComments.MasterTableView.GetColumn("RECORD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgADSComments.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgGoal.MasterTableView.GetColumn("ADS_CATEGORIES.CATEGORY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSimilar.MasterTableView.GetColumn("ADS_CATEGORIES.CATEGORY_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgGoal.MasterTableView.GetColumn("UNITS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgSimilar.MasterTableView.GetColumn("UNITS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ADSAnalysisCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ADSAnalysisCol Is GridTemplateColumn Then
                Dim ADSAnalysisClmn As GridTemplateColumn = TryCast(ADSAnalysisCol, GridTemplateColumn)
                ADSAnalysisClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rtsADSAnalysis_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsADSAnalysis.TabClick

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    '' Added by Palani - Begin
    Protected Sub edsCategories_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCategories.Selecting
        If rgADSCategory.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgADSCategory, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsCategories_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCategories.Inserting
        DirectCast(e.Entity, ADSAnalysisModel.ADS_CATEGORIES).CATEGORY_CODE = CatCode
    End Sub

    Protected Sub edsCategories_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCategories.Updating
        DirectCast(e.Entity, ADSAnalysisModel.ADS_CATEGORIES).CATEGORY_CODE = CatCode
    End Sub

    Protected Sub edsCategories_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCategories.Inserted
        If e.Exception Is Nothing Then
            AdsCatID = DirectCast(e.Entity, ADSAnalysisModel.ADS_CATEGORIES).ADS_CAT_ID
        End If
    End Sub

    Protected Sub edsCategories_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCategories.Updated
        If e.Exception Is Nothing Then
            AdsCatID = DirectCast(e.Entity, ADSAnalysisModel.ADS_CATEGORIES).ADS_CAT_ID
        End If
    End Sub

    Protected Sub rgADSCategory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgADSCategory.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            CatCode = TryCast(dataitem.FindControl("rtbCatCode"), RadTextBox).Text.ToUpper
        End If

        If e.CommandName = "RowClick" Then
            AdsCatID = ""
            rgPrcCategory.Rebind()
        End If

        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblCatCode As Label = TryCast(dataitem.FindControl("lblCatCode"), Label)
                AdsCatCode = lblCatCode.Text
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgADSCategory.AllowFilteringByColumn = True
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgADSCategory.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgADSCategory.AllowFilteringByColumn = False
            ClearFilterExpression(rgADSCategory)
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgADSCategory.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgADSCategory)
            rgADSCategory.Rebind()
            rgADSCategory.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgADSCategory.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfCategory.Value = "YES"
        End If

        If e.CommandName = "InitInsert" Then
            rgADSCategory.AllowFilteringByColumn = False
            ClearFilterExpression(rgADSCategory)
            rgADSCategory.MasterTableView.ClearSelectedItems()
            rgPrcCategory.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgADSCategory.ClientSettings.Selecting.AllowRowSelect = False
            rgADSCategory.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgADSCategory.ClientSettings.EnablePostBackOnRowClick = True
            rgADSCategory.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AdsCatID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_CAT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AdsCatID = ""
        End If
    End Sub

    Protected Sub rgADSCategory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgADSCategory.PreRender
        If AdsCatID = "" Then
            If rgADSCategory.MasterTableView.Items.Count > 0 And rgADSCategory.SelectedIndexes.Count = 0 And rgADSCategory.EditIndexes.Count = 0 And Not rgADSCategory.MasterTableView.IsItemInserted Then
                rgADSCategory.SelectedIndexes.Add(0)
                rgADSCategory.MasterTableView.Items(0).Selected = True
                rgADSCategory.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgADSCategory.MasterTableView.FindItemByKeyValue("ADS_CAT_ID", Convert.ToInt32(AdsCatID)) IsNot Nothing Then
                rgADSCategory.MasterTableView.FindItemByKeyValue("ADS_CAT_ID", Convert.ToInt32(AdsCatID)).Selected = True
            End If
        End If

        If rgADSCategory.EditItems.Count <> 0 Then
            rgADSCategory.SelectedIndexes.Add(rgADSCategory.EditItems.Item(0).ItemIndex)
            rgADSCategory.MasterTableView.Items(rgADSCategory.EditItems.Item(0).ItemIndex).Selected = True
            rgADSCategory.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgADSCategory.MasterTableView.Items.Count = 0 Then
            rgPrcCategory.Rebind()
        End If

        If rgADSCategory.AllowFilteringByColumn Then
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgADSCategory.AllowFilteringByColumn Then
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCatClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgADSCategory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgADSCategory.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgADSCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCatCode").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgADSCategory.EditIndexes.Count > 0 Or rgADSCategory.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)

                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                Dim LnkCatShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkCatShowFilter"), LinkButton)
                LnkCatShowFilter.Visible = False
                Dim lnkCatClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkCatClearFilter"), LinkButton)
                lnkCatClearFilter.Visible = False
                InitInsertButton.OnClientClick = "return false"
                InitInsertButton.Style.Add("Cursor", "default")

                If rgADSCategory.EditIndexes.Count > 0 Then
                    If rgADSCategory.EditIndexes(0) = e.Item.ItemIndex Then
                        InitInsertButton.Text = "Edit Category: " + AdsCatCode
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgADSCategory.MasterTableView.IsItemInserted Then     '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgADSCategory.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgADSCategory_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgADSCategory.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgADSCategory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgADSCategory.ItemInserted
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

    Protected Sub rgADSCategory_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgADSCategory.ItemUpdated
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

    Protected Sub edsProCategory_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsProCategory.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgPrcCategory.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgPrcCategory, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.ADS_CAT_ID = " & If(rgADSCategory.SelectedValue Is Nothing, "0", rgADSCategory.SelectedValue)
    End Sub

    Protected Sub edsProCategory_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProCategory.Inserted
        If e.Exception Is Nothing Then
            AdsProCatID = DirectCast(e.Entity, ADSAnalysisModel.ADS_PROC_CATEGORIES).ADS_PROC_CAT_ID
        End If
    End Sub

    Protected Sub edsProCategory_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsProCategory.Updated
        If e.Exception Is Nothing Then
            AdsProCatID = DirectCast(e.Entity, ADSAnalysisModel.ADS_PROC_CATEGORIES).ADS_PROC_CAT_ID
        End If
    End Sub

    Protected Sub rgPrcCategory_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPrcCategory.PreRender
        If AdsProCatID = "" Then
            If rgPrcCategory.MasterTableView.Items.Count > 0 And rgPrcCategory.EditItems.Count = 0 And rgPrcCategory.SelectedIndexes.Count = 0 And Not rgPrcCategory.MasterTableView.IsItemInserted Then
                rgPrcCategory.SelectedIndexes.Add(0)
                rgPrcCategory.MasterTableView.Items(0).Selected = True
                rgPrcCategory.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPrcCategory.MasterTableView.FindItemByKeyValue("ADS_PROC_CAT_ID", Convert.ToInt32(AdsProCatID)) IsNot Nothing Then
                rgPrcCategory.MasterTableView.FindItemByKeyValue("ADS_PROC_CAT_ID", Convert.ToInt32(AdsProCatID)).Selected = True
            End If
        End If

        If rgPrcCategory.EditIndexes.Count <> 0 Then
            rgPrcCategory.SelectedIndexes.Add(rgPrcCategory.EditItems.Item(0).ItemIndex)
            rgPrcCategory.MasterTableView.Items(rgPrcCategory.EditItems.Item(0).ItemIndex).Selected = True
            rgPrcCategory.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

        If rgPrcCategory.AllowFilteringByColumn Then
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPrcCategory.AllowFilteringByColumn Then
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgPrcCategory_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPrcCategory.ItemCommand
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)

        If e.CommandName = "Edit" Then
            If TypeOf e.Item Is GridDataItem Then
                Dim lblCatCode As Label = TryCast(dataitem.FindControl("lblPrcCode"), Label)
                ProcCode = lblCatCode.Text
            End If
        End If

        Dim rcbProcCodes As RadComboBox = TryCast(e.Item.FindControl("rcbProcCodes"), RadComboBox)

        If e.CommandName = "PerformInsert" Then
            edsProCategory.InsertParameters("PRC_ID").DefaultValue = rcbProcCodes.SelectedValue
        ElseIf e.CommandName = "Update" Then
            edsProCategory.UpdateParameters("PRC_ID").DefaultValue = rcbProcCodes.SelectedValue
        End If

        If e.CommandName = "ShowFilter" Then
            rgPrcCategory.AllowFilteringByColumn = True
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPrcCategory.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPrcCategory.AllowFilteringByColumn = False
            ClearFilterExpression(rgPrcCategory)
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkProcCatShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgPrcCategory.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPrcCategory)
            rgPrcCategory.Rebind()
            rgPrcCategory.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgPrcCategory.Rebind()
        End If

        If e.CommandName = "InitInsert" Then
            rgPrcCategory.AllowFilteringByColumn = False
            ClearFilterExpression(rgPrcCategory)
            rgPrcCategory.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPrcCategory.ClientSettings.Selecting.AllowRowSelect = False
            rgPrcCategory.ClientSettings.EnablePostBackOnRowClick = False
        ElseIf e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgPrcCategory.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AdsProCatID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_PROC_CAT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            AdsProCatID = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfCategory.Value = "YES"
        End If

    End Sub

    Protected Sub rgPrcCategory_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPrcCategory.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgPrcCategory.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("Delete").Controls(0), ImageButton)

            If rgPrcCategory.EditIndexes.Count > 0 Or rgPrcCategory.MasterTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim InitInsertButton As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                InitInsertButton.OnClientClick = "return false"
                InitInsertButton.Style.Add("Cursor", "default")
                Dim lnkProcCatShowFilter As LinkButton = DirectCast(cmditem.FindControl("lnkProcCatShowFilter"), LinkButton)
                lnkProcCatShowFilter.Visible = False
                Dim lnkProcCatClearFilter As LinkButton = DirectCast(cmditem.FindControl("lnkProcCatClearFilter"), LinkButton)
                lnkProcCatClearFilter.Visible = False

                If rgPrcCategory.EditIndexes.Count > 0 Then
                    If rgPrcCategory.EditIndexes(0) = e.Item.ItemIndex Then
                        InitInsertButton.Text = "Edit Procedure Code: " + ProcCode
                    End If
                End If

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPrcCategory.MasterTableView.IsItemInserted Then  '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPrcCategory.MasterTableView.IsItemInserted Then  '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub

    Protected Sub rgPrcCategory_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPrcCategory.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPrcCategory_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPrcCategory.ItemInserted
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

    Protected Sub rgPrcCategory_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPrcCategory.ItemUpdated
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getProcedureCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim l_sqlconnstr As New ConnString
        Dim ProcQuery As String = ""
        Dim l_SortExperssion As String

        If context("matchStr") <> "" Then
            l_SortExperssion = context("matchStr").ToString.ToUpper & "%"
        Else
            l_SortExperssion = "%"
        End If

        If context("matchStr") <> "" Then
            ProcQuery = " SELECT " & _
                                " pc.prc_id " & _
                                " , pc.prc_code " & _
                                " , pc.prc_type " & _
                                " , pc.description " & _
                        " FROM " & _
                                " procedure_codes pc" & _
                        " WHERE " & _
                                " pc.prc_code LIKE '" & l_SortExperssion & "'"

            Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            Dim cmd As New OracleCommand(ProcQuery, con)
            Dim daProc As New OracleDataAdapter(cmd)
            Dim dtProc As New DataTable()
            Try
                Dim items As New Generic.List(Of RadComboBoxItem)
                con.Open()
                daProc.Fill(dtProc)
                For Each dtRow As DataRow In dtProc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Value = dtRow("prc_id").ToString()
                    itemData.Text = dtRow("prc_code").ToString()
                    itemData.Attributes("prcCode") = dtRow("prc_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtProc.Dispose()
                daProc.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Added by Palani - End


    '' Added by Prem - Begin
    Protected Sub rbCopyGoal_Click(sender As Object, e As System.EventArgs) Handles rbCopyGoal.Click
        Dim Errmsg As OracleParameter
        Try
            Dim Goalquery As String = " Begin" & _
                                       "  /* -- Delete the Goals already in Destination Table */ " & _
                                       "  DELETE FROM  " & _
                                        " 		ads_goal_similar " & _
                                        " 	WHERE " & _
                                        " 	grp_id = :P_DEST_GRP_ID " & _
                                        " 	AND record_type = 'GOAL' ; " & _
                                        "  " & _
                                        " 	/* Insert the records in the Destination Group */ " & _
                                        " 	INSERT INTO " & _
                                        " 	ads_goal_similar ( " & _
                                        " 	record_type " & _
                                        " 	, units " & _
                                        " 	, grp_id " & _
                                        " 	, ads_cat_id " & _
                                        " 			) " & _
                                        " 	SELECT " & _
                                        " 	record_type " & _
                                        " 	, units " & _
                                        " 	, :P_DEST_GRP_ID " & _
                                        " 	, ads_cat_id " & _
                                        " 	FROM " & _
                                        " 		ads_goal_similar " & _
                                        " 	WHERE " & _
                                        " 			grp_id = :P_SRC_GRP_ID " & _
                                        " 	AND record_type = 'GOAL' ; " & _
                                        "  " & _
                                        " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                        " 	WHEN OTHERS THEN " & _
                                        " 		:P_MESSAGE := SQLERRM ; " & _
                                        " 		ROLLBACK ; " & _
                                        " END ; "


            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(Goalquery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = rcbCopyGroup.SelectedValue
            cmd.Parameters.Add("P_SRC_GRP_ID", OracleType.Number, 10).Value = hfGroupID.Value
            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)
            cmd.ExecuteNonQuery()
            Errmsg.Value = Errmsg.Value.ToString().Trim()

            If Errmsg.Value = "SUCCESS" Then
                ramSetupADSAnalysis.Alert("The Goal has been copied successfully.")
                rgGoal.Rebind()
            Else
                'RadAjaxManager.GetCurrent(Me.Page).Alert(Errmsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            'RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub rbCopySimilar_Click(sender As Object, e As System.EventArgs) Handles rbCopySimilar.Click
        Dim Errmsg As OracleParameter
        Try
            Dim SimilarQuary As String =
                                        " BEGIN " & _
                                        " 	/* -- Delete the Similar already in Destination Table */ " & _
                                        " 	DELETE FROM  " & _
                                        " 		ads_goal_similar " & _
                                        " 	WHERE " & _
                                        " 		grp_id = :P_DEST_GRP_ID " & _
                                        " 		AND record_type = 'SIMILAR' ; " & _
                                        "  " & _
                                        " 	/* Insert the records in the Destination Group */ " & _
                                        " 	INSERT INTO " & _
                                        " 		ads_goal_similar ( " & _
                                        " 			record_type " & _
                                        " 			, units " & _
                                        " 			, grp_id " & _
                                        " 			, ads_cat_id " & _
                                        " 			) " & _
                                        " 		SELECT " & _
                                        " 			record_type " & _
                                        " 			, units " & _
                                        " 			, :P_DEST_GRP_ID " & _
                                        " 			, ads_cat_id " & _
                                        " 		FROM " & _
                                        " 			ads_goal_similar " & _
                                        " 		WHERE " & _
                                        " 			grp_id = :P_SRC_GRP_ID " & _
                                        " 			AND record_type = 'SIMILAR' ; " & _
                                        "  " & _
                                        " 	:P_MESSAGE := 'SUCCESS' ; " & _
                                        " EXCEPTION " & _
                                        " 	WHEN OTHERS THEN " & _
                                        " 		:P_MESSAGE := SQLERRM ; " & _
                                        " 		ROLLBACK ; " & _
                                        " END ; "
            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(SimilarQuary, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DEST_GRP_ID", OracleType.Number, 10).Value = rcbCopyGroup.SelectedValue
            cmd.Parameters.Add("P_SRC_GRP_ID", OracleType.Number, 10).Value = hfGroupID.Value
            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)
            cmd.ExecuteNonQuery()
            Errmsg.Value = Errmsg.Value.ToString().Trim()
            If Errmsg.Value = "SUCCESS" Then
                ramSetupADSAnalysis.Alert("The Similar has been copied successfully.")
                rgSimilar.Rebind()
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(Errmsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgGoal_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGoal.ItemCommand
        If e.CommandName = "PerformInsert" Then
            '     edsADSGoalSimilar.InsertParameters("ADS_CAT_ID").DefaultValue = TryCast(e.Item.FindControl("rcbCategory"), RadComboBox).SelectedValue
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                CatKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_GOAL_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CatKey = ""
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgGoal.AllowFilteringByColumn = True
            ClearFilterExpression(rgGoal)
            rgGoal.Rebind()
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGoal.AllowFilteringByColumn = False
            rgGoal.Rebind()
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGoal)
        End If
        If e.CommandName = "InitInsert" Then
            rgGoal.AllowFilteringByColumn = False
            ClearFilterExpression(rgGoal)
            rgGoal.MasterTableView.ClearSelectedItems()

        End If
    End Sub

    Protected Sub rgGoal_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGoal.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgGoal.EditIndexes.Count > 0 Or rgGoal.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditcategoryCode").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCategoryCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            '  hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then '' Edit
                DirectCast(cmdItem.FindControl("lnkAddGoal"), LinkButton).Text = "Edit Category: " + DataBinder.Eval(e.Item.DataItem, "ADS_CATEGORIES.CATEGORY_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddGoal"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddGoal"), LinkButton).Style.Add("Cursor", "default")
            End If

            'hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then '' Insert
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddGoal"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddGoal"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGoal.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbCategory As RadComboBox = TryCast(edititem("ADS_CATEGORIES.CATEGORY_CODE").FindControl("rcbCategory"), RadComboBox)
                    rcbCategory.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If

    End Sub

    Protected Sub rgGoal_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGoal.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGoal_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGoal.ItemInserted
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

    Protected Sub rgGoal_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGoal.ItemUpdated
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

    Protected Sub rgGoal_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGoal.PreRender
        If CatKey = "" Then
            If rgGoal.MasterTableView.Items.Count <> 0 And rgGoal.SelectedItems.Count = 0 And Not rgGoal.MasterTableView.IsItemInserted And rgGoal.EditIndexes.Count = 0 Then
                rgGoal.Items(0).Selected = True
                rgGoal.SelectedIndexes.Add(0)
            End If
        Else
            If rgGoal.MasterTableView.FindItemByKeyValue("ADS_GOAL_ID", Convert.ToInt32(CatKey)) IsNot Nothing Then
                rgGoal.MasterTableView.FindItemByKeyValue("ADS_GOAL_ID", Convert.ToInt32(CatKey)).Selected = True
            End If
        End If

        If rgGoal.EditIndexes.Count = 1 Or rgGoal.MasterTableView.IsItemInserted Then
            rgGoal.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgGoal.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If rgGoal.AllowFilteringByColumn Then
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgGoal.AllowFilteringByColumn Then
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgGoal.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsADSSimilar_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsADSSimilar.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgSimilar.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgSimilar, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.GRP_ID=" & If(hfGroupID.Value = "", "0", hfGroupID.Value) + " AND it.RECORD_TYPE = 'SIMILAR' "
    End Sub

    Protected Sub edsADSGoalSimilar_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsADSGoalSimilar.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgGoal.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgGoal, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.GRP_ID=" & If(hfGroupID.Value = "", "0", hfGroupID.Value) + " AND it.RECORD_TYPE = 'GOAL' "
    End Sub

    Protected Sub rgSimilar_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSimilar.ItemCommand
        If e.CommandName = "PerformInsert" Then
            '     edsADSGoalSimilar.InsertParameters("ADS_CAT_ID").DefaultValue = TryCast(e.Item.FindControl("rcbCategory"), RadComboBox).SelectedValue
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                CatKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_GOAL_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CatKey = ""
        End If

        Dim cmdItem As GridCommandItem = DirectCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgSimilar.AllowFilteringByColumn = True
            ClearFilterExpression(rgSimilar)
            rgSimilar.Rebind()
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSimilar.AllowFilteringByColumn = False
            rgSimilar.Rebind()
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSimilar)
        End If
        If e.CommandName = "InitInsert" Then
            rgSimilar.AllowFilteringByColumn = False
            ClearFilterExpression(rgSimilar)
            rgSimilar.MasterTableView.ClearSelectedItems()

        End If
    End Sub

    Protected Sub rgSimilar_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSimilar.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing

            If rgSimilar.EditIndexes.Count > 0 Or rgSimilar.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditcategoryCode").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCategoryCode").Controls(0), ImageButton).Visible = False
                End If
            End If

            '  hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then '' Edit
                DirectCast(cmdItem.FindControl("lnkAddsimilar"), LinkButton).Text = "Edit Category: " + DataBinder.Eval(e.Item.DataItem, "ADS_CATEGORIES.CATEGORY_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddsimilar"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddsimilar"), LinkButton).Style.Add("Cursor", "default")
            End If

            'hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then '' Insert
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkAddsimilar"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddsimilar"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridDataItem Then
                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGoal.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rcbCategory As RadComboBox = TryCast(edititem("ADS_CATEGORIES.CATEGORY_CODE").FindControl("rcbCategory"), RadComboBox)
                    rcbCategory.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
            End If
        End If
    End Sub

    Protected Sub rgSimilar_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSimilar.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSimilar_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSimilar.ItemInserted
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

    Protected Sub rgSimilar_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSimilar.ItemUpdated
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

    Protected Sub rgSimilar_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSimilar.PreRender
        If CatKey = "" Then
            If rgSimilar.MasterTableView.Items.Count <> 0 And rgSimilar.SelectedItems.Count = 0 And Not rgSimilar.MasterTableView.IsItemInserted And rgSimilar.EditIndexes.Count = 0 Then
                rgSimilar.Items(0).Selected = True
                rgSimilar.SelectedIndexes.Add(0)
            End If
        Else
            If rgSimilar.MasterTableView.FindItemByKeyValue("ADS_GOAL_ID", Convert.ToInt32(CatKey)) IsNot Nothing Then
                rgSimilar.MasterTableView.FindItemByKeyValue("ADS_GOAL_ID", Convert.ToInt32(CatKey)).Selected = True
            End If
        End If

        If rgSimilar.EditIndexes.Count = 1 Or rgSimilar.MasterTableView.IsItemInserted Then
            rgSimilar.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSimilar.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If rgSimilar.AllowFilteringByColumn Then
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSimilar.AllowFilteringByColumn Then
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSimilar.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    '' Added by Prem - End


    '' Added by Ramsekar  - Begin

    Protected Sub rcbGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        rgGroupInfo.Rebind()
        rgGoal.Rebind()
        rgSimilar.Rebind()
    End Sub

    Protected Sub rgGroupInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGroupInfo.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ADSGrpKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_GRP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ADSGrpKey = ""
        End If
    End Sub

    Protected Sub rgGroupInfo_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGroupInfo.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGroupInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgGroupInfo.EditIndexes.Count > 0 Or rgGroupInfo.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("Edit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Group Info : " + DataBinder.Eval(e.Item.DataItem, "CLASS_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGroupInfo.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CLASS_CODE").FindControl("rtbClassCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGroupInfo.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("CLASS_CODE").FindControl("rtbClassCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgGroupInfo_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGroupInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgGroupInfo_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGroupInfo.ItemInserted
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

    Protected Sub rgGroupInfo_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGroupInfo.ItemUpdated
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

    Protected Sub rgGroupInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGroupInfo.PreRender
        If ADSGrpKey = "" Then
            If rgGroupInfo.MasterTableView.Items.Count > 0 And rgGroupInfo.EditIndexes.Count = 0 And Not rgGroupInfo.MasterTableView.IsItemInserted And rgGroupInfo.SelectedIndexes.Count = 0 Then
                rgGroupInfo.Items(0).Selected = True
                rgGroupInfo.SelectedIndexes.Add(0)
            End If
        Else
            If rgGroupInfo.MasterTableView.FindItemByKeyValue("ADS_GRP_ID", Convert.ToInt32(ADSGrpKey)) IsNot Nothing Then
                rgGroupInfo.MasterTableView.FindItemByKeyValue("ADS_GRP_ID", Convert.ToInt32(ADSGrpKey)).Selected = True
            End If
        End If

        If rgGroupInfo.EditIndexes.Count = 1 Or rgGroupInfo.MasterTableView.IsItemInserted Then
            rgGroupInfo.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgGroupInfo.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgGroupInfo.MasterTableView.Items.Count > 0 Then
            Dim cmdItem As GridCommandItem = DirectCast(rgGroupInfo.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
            lnkinsBtn.Style.Add("Cursor", "default")
            lnkinsBtn.OnClientClick = "return false"
            lnkinsBtn.Text = "Group Info"
        End If
    End Sub

    Protected Sub edsADSGroupInfo_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsADSGroupInfo.Inserted
        If e.Exception Is Nothing Then
            ADSGrpKey = DirectCast(e.Entity, ADSAnalysisModel.ADS_ANALYSIS_GROUP_INFO).ADS_GRP_ID
        End If
    End Sub

    Protected Sub edsADSGroupInfo_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsADSGroupInfo.Inserting
        Dim groupInfo = DirectCast(e.Entity, ADSAnalysisModel.ADS_ANALYSIS_GROUP_INFO)
        If groupInfo IsNot Nothing Then
            If groupInfo.CLASS_CODE IsNot Nothing Then
                groupInfo.CLASS_CODE = groupInfo.CLASS_CODE.Trim.ToUpper
            End If
        End If
    End Sub

    Protected Sub edsADSGroupInfo_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsADSGroupInfo.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If
        e.DataSource.Where += "it.GRP_ID=" & If(hfGroupID.Value = "", "0", hfGroupID.Value)
    End Sub

    Protected Sub edsADSGroupInfo_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsADSGroupInfo.Updated
        If e.Exception Is Nothing Then
            ADSGrpKey = DirectCast(e.Entity, ADSAnalysisModel.ADS_ANALYSIS_GROUP_INFO).ADS_GRP_ID
        End If
    End Sub

    Protected Sub edsADSGroupInfo_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsADSGroupInfo.Updating
        Dim groupInfo = DirectCast(e.Entity, ADSAnalysisModel.ADS_ANALYSIS_GROUP_INFO)
        If groupInfo IsNot Nothing Then
            If groupInfo.CLASS_CODE IsNot Nothing Then
                groupInfo.CLASS_CODE = groupInfo.CLASS_CODE.Trim.ToUpper
            End If
        End If
    End Sub
    '' Added by Ramsekar  - End


    '' Added by Saranya. A - Begin

    Protected Sub edsADSComments_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsADSComments.Inserted
        If e.Exception Is Nothing Then
            Commentskey = DirectCast(e.Entity, ADSAnalysisModel.ADS_COMMENTS).ADS_COMMENT_ID
        End If
    End Sub

    Protected Sub edsADSComments_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsADSComments.Selecting
        If rgADSComments.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgADSComments, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsADSComments_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsADSComments.Updated
        If e.Exception Is Nothing Then
            Commentskey = DirectCast(e.Entity, ADSAnalysisModel.ADS_COMMENTS).ADS_COMMENT_ID
        End If
    End Sub

    Protected Sub rgADSComments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgADSComments.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                Commentskey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ADS_COMMENT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            Commentskey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgADSComments.ClientSettings.Selecting.AllowRowSelect = False
            rgADSComments.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgADSComments.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgADSComments.AllowFilteringByColumn = False
            ClearFilterExpression(rgADSComments)
            rgADSComments.MasterTableView.ClearSelectedItems()
        End If


        If e.CommandName = "ShowFilter" Then
            rgADSComments.AllowFilteringByColumn = True
            ClearFilterExpression(rgADSComments)
            rgADSComments.Rebind()
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgADSComments.AllowFilteringByColumn = False
            rgADSComments.Rebind()
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgADSComments)
        End If

    End Sub

    Protected Sub rgADSComments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgADSComments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgADSComments.EditIndexes.Count > 0 Or rgADSComments.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditComments").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteComments").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddADSComments"), LinkButton).Text = "Edit Comments : " + DataBinder.Eval(e.Item.DataItem, "AREA").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("lnkAddADSComments"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddADSComments"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddADSComments"), LinkButton)
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgADSComments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbArea As RadComboBox = TryCast(edititem("AREA").FindControl("rcbArea"), RadComboBox)
                rcbArea.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgADSComments.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbArea As RadComboBox = TryCast(edititem("AREA").FindControl("rcbArea"), RadComboBox)
                rcbArea.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgADSComments_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgADSComments.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgADSComments_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgADSComments.ItemInserted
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

    Protected Sub rgADSComments_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgADSComments.ItemUpdated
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

    Protected Sub rgADSComments_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgADSComments.PreRender
        If Commentskey = "" Then
            If rgADSComments.Items.Count > 0 And rgADSComments.EditIndexes.Count = 0 And Not rgADSComments.MasterTableView.IsItemInserted And rgADSComments.SelectedIndexes.Count = 0 Then
                rgADSComments.Items(0).Selected = True
                rgADSComments.SelectedIndexes.Add(0)
            End If
        Else
            If rgADSComments.MasterTableView.FindItemByKeyValue("ADS_COMMENT_ID", Convert.ToInt32(Commentskey)) IsNot Nothing Then
                rgADSComments.MasterTableView.FindItemByKeyValue("ADS_COMMENT_ID", Convert.ToInt32(Commentskey)).Selected = True
            End If
        End If

        If rgADSComments.AllowFilteringByColumn Then
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgADSComments.AllowFilteringByColumn Then
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgADSComments.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    
End Class

'' Added by Saranya. A - End




