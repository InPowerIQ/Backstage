


'========================================================================
' Purpose : To Admin Model in the Skill Set Rating
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         23-Jun-2015    Initial 
''   
'' P.Revathy             08-24-2015    Changes Made For Connection 
'' k.k. premKumar         21-sep-2015 ClientKeypress & showfilter & hide filter new inserted
''
''Malathy                   07-Oct-2015       Changed AdminModel to AdminPayrollHRModel
''Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
''
'' Malathy              08-Jun-2016     Revisit
''=======================================================================
''Grid Used
'' 1. rgSkillSetRating  - EntityDataSource - edsSkillSetRating
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_SkillSetRating
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim srkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsSkillSetRating.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub rgSkillSetRating_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSkillSetRating.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                srkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SKILL_SET_RATE_ID").ToString
            End If
        End If

        If e.CommandName = "RabindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            srkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgSkillSetRating.AllowFilteringByColumn = False
            ClearFilterExpression(rgSkillSetRating)
            rgSkillSetRating.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgSkillSetRating.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgSkillSetRating.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgSkillSetRating.AllowFilteringByColumn = True
            ClearFilterExpression(rgSkillSetRating)
            rgSkillSetRating.Rebind()
            TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSkillSetRating.AllowFilteringByColumn = False
            rgSkillSetRating.Rebind()
            TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgSkillSetRating)
        End If

    End Sub

    Protected Sub rgSkillSetRating_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSkillSetRating.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgSkillSetRating.EditIndexes.Count > 0 Or rgSkillSetRating.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditSkillSetRating").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteSkillSetRating").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddSkillsetRating"), LinkButton)
                lnkinsBtn.Text = "Edit Skill Rating Code : " + DataBinder.Eval(e.Item.DataItem, "SKILL_SET_RATE_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddSkillsetRating"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgSkillSetRating.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbSkillSetRatingCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgSkillSetRating.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbSkillSetRatingCode"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgSkillSetRating.MasterTableView.GetColumn("SKILL_SET_RATE_CODE").CurrentFilterValue = "" Then
            rgSkillSetRating.MasterTableView.GetColumn("SKILL_SET_RATE_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgSkillSetRating.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgSkillSetRating.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgSkillSetRating_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSkillSetRating.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgSkillSetRating_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSkillSetRating.ItemInserted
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

    Protected Sub rgSkillSetRating_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSkillSetRating.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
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

    Protected Sub edsSkillSetRating_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSkillSetRating.Inserted
        If e.Exception Is Nothing Then
            srkey = DirectCast(e.Entity, AdminPayrollHRModel.SKILL_SET_RATINGS).SKILL_SET_RATE_ID
        End If
    End Sub

    Protected Sub edsSkillSetRating_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSkillSetRating.Inserting
        Dim l_SkillSetRating = TryCast(e.Entity, AdminPayrollHRModel.SKILL_SET_RATINGS)
        If l_SkillSetRating IsNot Nothing Then
            l_SkillSetRating.SKILL_SET_RATE_CODE = l_SkillSetRating.SKILL_SET_RATE_CODE.ToUpper
            l_SkillSetRating.DESCRIPTION = l_SkillSetRating.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsSkillSetRating_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSkillSetRating.Selecting
        If rgSkillSetRating.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgSkillSetRating, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSkillSetRating_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSkillSetRating.Updated
        If e.Exception Is Nothing Then
            srkey = DirectCast(e.Entity, AdminPayrollHRModel.SKILL_SET_RATINGS).SKILL_SET_RATE_ID
        End If
    End Sub

    Protected Sub edsSkillSetRating_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSkillSetRating.Updating
        Dim l_SkillSetRating = TryCast(e.Entity, AdminPayrollHRModel.SKILL_SET_RATINGS)
        If l_SkillSetRating IsNot Nothing Then
            l_SkillSetRating.SKILL_SET_RATE_CODE = l_SkillSetRating.SKILL_SET_RATE_CODE.ToUpper
            l_SkillSetRating.DESCRIPTION = l_SkillSetRating.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgSkillSetRating_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSkillSetRating.PreRender
        If srkey = "" Then
            If rgSkillSetRating.Items.Count > 0 And rgSkillSetRating.EditIndexes.Count = 0 And Not rgSkillSetRating.MasterTableView.IsItemInserted And rgSkillSetRating.SelectedIndexes.Count = 0 Then
                rgSkillSetRating.Items(0).Selected = True
                rgSkillSetRating.SelectedIndexes.Add(0)
                rgSkillSetRating.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSkillSetRating.MasterTableView.FindItemByKeyValue("SKILL_SET_RATE_ID", Convert.ToInt32(srkey)) IsNot Nothing Then
                rgSkillSetRating.MasterTableView.FindItemByKeyValue("SKILL_SET_RATE_ID", Convert.ToInt32(srkey)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgSkillSetRating.AllowFilteringByColumn Then
                TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgSkillSetRating.AllowFilteringByColumn Then
                TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgSkillSetRating.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each Col As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clmn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Admin_SkillSetRating_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
