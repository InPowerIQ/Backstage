''======================================================================
'' Purpose :  To add Plan types 

'' Who               When           What
''--------           ---------      -------------------------------------
''Santhi             08-Aug-14      Initial
''
''Shahithya          05-Oct-2015    Model Name = AdmGeneralModel
''
''Saranya. A         24-Jun-2016    Revisit
''
''Santhi             13-Mar-2017    Changed the Table Name in edsPlanTypes_Inserted and edsPlanTypes_Updated 
''                                  function and put PLN_TYP_ID, if CommandName as 'RowClick'

'' Surya K           31-Dec-2018    Added Allow Digital ID cards? column

'' Surya K           12-Feb-2019    Hided Allow Digital ID cards? column
''
'' Ragavi M          16-Sep-2022    Added DISPLAY_SEQ column in rgPlanTypes

''=======================================================================
' Grid Used
' 1. rgPlanTypes  - EntityDataSource - edsPlanTypes
''=======================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_PlanTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim PTkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsPlanTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each PlanTypescol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf PlanTypescol Is GridTemplateColumn Then
                Dim PlanTypesClmn As GridTemplateColumn = TryCast(PlanTypescol, GridTemplateColumn)
                PlanTypesClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPlanTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanTypes.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim cbIdcardFlag As CheckBox = DirectCast(e.Item.FindControl("cbIdcardFlag"), CheckBox)
            edsPlanTypes.InsertParameters("ALLOW_DIGITAL_ID_CARD_FLAG").DefaultValue = IIf(cbIdcardFlag.Checked = True, "Y", "N")

            edsPlanTypes.UpdateParameters("ALLOW_DIGITAL_ID_CARD_FLAG").DefaultValue = IIf(cbIdcardFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                PTkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PLN_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            PTkey = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgPlanTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgPlanTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgPlanTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgPlanTypes)
            rgPlanTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPlanTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgPlanTypes)
            rgPlanTypes.Rebind()
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlanTypes.AllowFilteringByColumn = False
            rgPlanTypes.Rebind()
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgPlanTypes)
        End If
    End Sub

    Protected Sub rgPlanTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgPlanTypes.EditIndexes.Count > 0 Or rgPlanTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("PlanTypeEdit").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("PlanDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Plan Type: " + DataBinder.Eval(e.Item.DataItem, "PLN_TYP_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If

            'For Tab key Purpose while inserting 
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlanTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPlanCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgPlanTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbPlanCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgPlanTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanTypes.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlanTypes.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsPlanTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanTypes.Inserted
        If e.Exception Is Nothing Then
            PTkey = DirectCast(e.Entity, AdmGeneralModel.PLAN_TYPES).PLN_TYP_ID
        End If
    End Sub

    Protected Sub edsPlanTypes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlanTypes.Selecting
        If rgPlanTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPlanTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsPlanTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanTypes.Updated
        If e.Exception Is Nothing Then
            PTkey = DirectCast(e.Entity, AdmGeneralModel.PLAN_TYPES).PLN_TYP_ID
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPlanTypes.MasterTableView.GetColumn("PLN_TYP_CODE").CurrentFilterValue = "" Then
            rgPlanTypes.MasterTableView.GetColumn("PLN_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPlanTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgPlanTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgPlanTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgPlanTypes.PreRender
        If PTkey = "" Then
            If rgPlanTypes.Items.Count > 0 And rgPlanTypes.EditIndexes.Count = 0 And Not rgPlanTypes.MasterTableView.IsItemInserted And rgPlanTypes.SelectedIndexes.Count = 0 Then
                rgPlanTypes.Items(0).Selected = True
                rgPlanTypes.SelectedIndexes.Add(0)
                rgPlanTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgPlanTypes.MasterTableView.FindItemByKeyValue("PLN_TYP_ID", Convert.ToInt32(PTkey)) IsNot Nothing Then
                rgPlanTypes.MasterTableView.FindItemByKeyValue("PLN_TYP_ID", Convert.ToInt32(PTkey)).Selected = True
            End If
        End If

        If rgPlanTypes.AllowFilteringByColumn Then
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlanTypes.AllowFilteringByColumn Then
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
