

'========================================================================
' Purpose : To Admin Model in the ReviewRatings
''=======================================================================
''=======================================================================
''    Who                When            What
'' -----------         -----------    ----------------------
'' k.k. Premkumar         23-Jun-2015    Initial 
'' k.k. premKumar         21-sep-2015 ClientKeypress & showfilter & hide filter new inserted   
''
''Vigneshwari          06-Oct-2015           Change the Entity AdminModel to AdmPayrollHRModel
'' Ramsekar.K           02-Nov-15        Filter Condition - Upper and Lower Case.
''
'' Malathy              08-Jun-2016         Revisit
''=======================================================================
''Grid Used
'' 1. rgReviewRatings  - EntityDataSource - edsReviewRatings
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ReviewRating
    Inherits System.Web.UI.Page
    Dim l_ConnStr As New ConnString
    Dim CGCkey As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsReviewRatings.ConnectionString = l_ConnStr.GetConnString(Session("UserName"), Session("login_Pwd"), Session("login_db"), "AdminPayrollHRModel")
    End Sub

    Protected Sub rgReviewRatings_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReviewRatings.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                CGCkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("REV_RATING_ID").ToString
            End If
        End If

        If e.CommandName = "RabindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            CGCkey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgReviewRatings.AllowFilteringByColumn = False
            ClearFilterExpression(rgReviewRatings)
            rgReviewRatings.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgReviewRatings.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgReviewRatings.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgReviewRatings.AllowFilteringByColumn = True
            ClearFilterExpression(rgReviewRatings)
            rgReviewRatings.Rebind()
            TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReviewRatings.AllowFilteringByColumn = False
            rgReviewRatings.Rebind()
            TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgReviewRatings)
        End If

    End Sub

    Protected Sub rgReviewRatings_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReviewRatings.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            'Hide edit and delete button while insert/edit
            If rgReviewRatings.EditIndexes.Count > 0 Or rgReviewRatings.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditReviewRatings").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteReviewRatings").Controls(0), ImageButton).Visible = False
                End If
            End If

            'Hide add new record button while edit 
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkReviewRatings"), LinkButton)
                lnkinsBtn.Text = "Edit Review Rating : " + DataBinder.Eval(e.Item.DataItem, "REV_RATING_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
            End If

            'Hide add new record button while insert
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkReviewRatings"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem Then
                If e.Item.IsInEditMode And rgReviewRatings.MasterTableView.IsItemInserted Then
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbReviewRatings"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
                End If
                If e.Item.IsInEditMode And Not rgReviewRatings.MasterTableView.IsItemInserted Then    '' Update
                    Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    TryCast(e.Item.FindControl("rtbReviewRatings"), RadTextBox).Focus()
                    TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                    TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If
        End If

    End Sub

    Protected Sub rgReviewRatings_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReviewRatings.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgReviewRatings_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReviewRatings.ItemInserted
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

    Protected Sub rgReviewRatings_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReviewRatings.ItemUpdated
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgReviewRatings.MasterTableView.GetColumn("REV_RATING_CODE").CurrentFilterValue = "" Then
            rgReviewRatings.MasterTableView.GetColumn("REV_RATING_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgReviewRatings.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgReviewRatings.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsReviewRatings_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReviewRatings.Inserted
        If e.Exception Is Nothing Then
            CGCkey = DirectCast(e.Entity, AdminPayrollHRModel.REVIEW_RATINGS).REV_RATING_ID
        End If
    End Sub

    Protected Sub edsReviewRatings_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReviewRatings.Inserting
        Dim l_REVRATINGCODE = TryCast(e.Entity, AdminPayrollHRModel.REVIEW_RATINGS)
        If l_REVRATINGCODE IsNot Nothing Then
            l_REVRATINGCODE.REV_RATING_CODE = l_REVRATINGCODE.REV_RATING_CODE.ToUpper
            l_REVRATINGCODE.DESCRIPTION = l_REVRATINGCODE.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub edsReviewRatings_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReviewRatings.Selecting
        If rgReviewRatings.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgReviewRatings, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsReviewRatings_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsReviewRatings.Updated
        If e.Exception Is Nothing Then
            CGCkey = DirectCast(e.Entity, AdminPayrollHRModel.REVIEW_RATINGS).REV_RATING_ID
        End If
    End Sub

    Protected Sub edsReviewRatings_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsReviewRatings.Updating
        Dim l_REVRATINGCODE = TryCast(e.Entity, AdminPayrollHRModel.REVIEW_RATINGS)
        If l_REVRATINGCODE IsNot Nothing Then
            l_REVRATINGCODE.REV_RATING_CODE = l_REVRATINGCODE.REV_RATING_CODE.ToUpper
            l_REVRATINGCODE.DESCRIPTION = l_REVRATINGCODE.DESCRIPTION.ToUpper
        End If
    End Sub

    Protected Sub rgReviewRatings_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReviewRatings.PreRender
        If CGCkey = "" Then
            If rgReviewRatings.Items.Count > 0 And rgReviewRatings.EditIndexes.Count = 0 And Not rgReviewRatings.MasterTableView.IsItemInserted And rgReviewRatings.SelectedIndexes.Count = 0 Then
                rgReviewRatings.Items(0).Selected = True
                rgReviewRatings.SelectedIndexes.Add(0)
                rgReviewRatings.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgReviewRatings.MasterTableView.FindItemByKeyValue("REV_RATING_ID", Convert.ToInt32(CGCkey)) IsNot Nothing Then
                rgReviewRatings.MasterTableView.FindItemByKeyValue("REV_RATING_ID", Convert.ToInt32(CGCkey)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgReviewRatings.AllowFilteringByColumn Then
                TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgReviewRatings.AllowFilteringByColumn Then
                TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReviewRatings.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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

    Protected Sub Admin_ReviewRating_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

