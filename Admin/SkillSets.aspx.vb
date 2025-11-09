'========================================================================
' Purpose : To Admin Model in the edsSkillSets
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar       16-March-2015    Initial 
'' P.Revathy            08-24-2015       Changes For Connection String
'' k.k. premKumar       21-sep-2015      ClientKeypress & showfilter & hide filter new inserted
''
'' Malathy              07-Oct-2015      Changed AdminModel to AdminPayrollHRModel
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
'' Ramsekar.K           08-Jun-16        Revisit Page.    
''=======================================================================
''Grid Used
'' 1. edsSkillSets  - EntityDataSource - edsSkillSets
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_SkillSets
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim skilkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsSkillSets.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub rgSkillSets_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSkillSets.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgSkillSets.EditIndexes.Count > 0 Or rgSkillSets.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditSkillSets").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteSkillSets").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Skill Sets : " + DataBinder.Eval(e.Item.DataItem, "SKILL_SET_CODE").ToString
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
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If
            
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSkillSets.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem("SKILL_SET_CODE").FindControl("rtbSkillSetCode"), RadTextBox).Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSkillSets.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgSkillSets.MasterTableView.GetColumn("SKILL_SET_CODE").CurrentFilterValue = "" Then
            rgSkillSets.MasterTableView.GetColumn("SKILL_SET_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSkillSets.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgSkillSets.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgSkillSets_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSkillSets.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSkillSets_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSkillSets.ItemInserted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgSkillSets_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSkillSets.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsSkillSets_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSkillSets.Inserted
        If e.Exception Is Nothing Then
            skilkey = DirectCast(e.Entity, AdminPayrollHRModel.SKILL_SETS).SKILL_SET_ID
        End If
    End Sub

    Protected Sub edsSkillSets_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSkillSets.Selecting
        If rgSkillSets.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgSkillSets, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSkillSets_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSkillSets.Updated
        If e.Exception Is Nothing Then
            skilkey = DirectCast(e.Entity, AdminPayrollHRModel.SKILL_SETS).SKILL_SET_ID
        End If
    End Sub

    Protected Sub rgSkillSets_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSkillSets.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                skilkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SKILL_SET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            skilkey = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgSkillSets.AllowFilteringByColumn = True
            ClearFilterExpression(rgSkillSets)
            rgSkillSets.Rebind()
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSkillSets.AllowFilteringByColumn = False
            rgSkillSets.Rebind()
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSkillSets)
        End If

        If e.CommandName = "InitInsert" Then
            ClearFilterExpression(rgSkillSets)
            rgSkillSets.AllowFilteringByColumn = False
            rgSkillSets.Rebind()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each SkillSetCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf SkillSetCol Is GridTemplateColumn Then
                Dim SkillSetClmn As GridTemplateColumn = TryCast(SkillSetCol, GridTemplateColumn)
                SkillSetClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgSkillSets_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSkillSets.PreRender
        If skilkey = "" Then
            If rgSkillSets.Items.Count > 0 And rgSkillSets.EditIndexes.Count = 0 And Not rgSkillSets.MasterTableView.IsItemInserted And rgSkillSets.SelectedIndexes.Count = 0 Then
                rgSkillSets.Items(0).Selected = True
                rgSkillSets.SelectedIndexes.Add(0)
            End If
        Else
            If rgSkillSets.MasterTableView.FindItemByKeyValue("SKILL_SET_ID", Convert.ToInt32(skilkey)) IsNot Nothing Then
                rgSkillSets.MasterTableView.FindItemByKeyValue("SKILL_SET_ID", Convert.ToInt32(skilkey)).Selected = True
            End If
        End If

        If rgSkillSets.EditIndexes.Count = 1 Or rgSkillSets.MasterTableView.IsItemInserted Then
            rgSkillSets.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSkillSets.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgSkillSets.AllowFilteringByColumn Then
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSkillSets.AllowFilteringByColumn Then
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSkillSets.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Admin_SkillSets_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
