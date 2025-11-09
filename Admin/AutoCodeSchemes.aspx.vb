'=====================================================================================
'' Purpose : To get Admin/AutoCode Schemes

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            17-Oct-2014           Initial

''  Yogesh              10-Oct-2015           Changed the entity container name.
''
''  Palani R            17-Jun-2016             Revisit
'====================================================================================
''
'' Grid Used
'' 1.rgRuleSchemes         - EntityDatasource   - edsRuleSchemes
'' 2.rgBenfitsBenfitCode   - EntityDatasource   - edsBenfitsBenefitCodes
'' 3.rgBenefitsRules       - EntityDatasource   - edsBenefitsRules
'' 4.rgRange               - EntityDatasource   - edsRange
'' 5.rgRangeRules          - EntityDatasource   - edsRangeRules
'' 6.rgRangeBenefitCodes   - EntityDatasource   - edsRangeBenfitcodeCodes, edsBenCode
''
'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_AutocodeSchemes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim RuleSchmeKey As String = ""
    Dim RangeRuleKey As String = ""
    Dim RangeBencodeKey As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsRuleSchemes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsRange.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsRangeRules.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsRangeBenfitcodeCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsBenfitsBenefitCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsBenefitsRules.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")
        edsBenCode.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ClaimCodesEntities")

        hfRangeBenEdit.Value = ""
        hfRangeRuleEdit.Value = ""
    End Sub

    Protected Sub rgRuleSchemes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRuleSchemes.ItemCommand
        If e.CommandName = "RowClick" Then
            rgBenfitsBenfitCode.Rebind()
            If Page.IsPostBack = True Then
                rgRangeRules.Rebind()
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgRuleSchemes.AllowFilteringByColumn = True
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRuleSchemes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRuleSchemes.AllowFilteringByColumn = False
            AutoCodeClearFilter(rgRuleSchemes)
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRuleSchemes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AutoCodeClearFilter(rgRuleSchemes)
            rgRuleSchemes.Rebind()
            rgRuleSchemes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgRuleSchemes.Rebind()
        End If
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RuleSchmeKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BEN_SCH_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            RuleSchmeKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            AutoCodeClearFilter(rgRuleSchemes)
            rgRuleSchemes.AllowFilteringByColumn = False
            rgRuleSchemes.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRangeBenEdit.Value = "YES"
            hfRangeRuleEdit.Value = "YES"
        End If

    End Sub

    Protected Sub rgRuleSchemes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRuleSchemes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgRuleSchemes.EditIndexes.Count > 0 Or rgRuleSchemes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkRuleSchmeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRuleSchemeClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Edit Rule Scheme : " + DataBinder.Eval(e.Item.DataItem, "BEN_SCH_CODE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRuleSchmeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRuleSchemeClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsbtn.Text = "Add Rule Scheme "
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRuleSchemes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("BEN_SCH_CODE").FindControl("rtbSchemeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRuleSchemes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("BEN_SCH_CODE").FindControl("rtbSchemeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgRuleSchemes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRuleSchemes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRuleSchemes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRuleSchemes.ItemInserted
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

    Protected Sub rgRuleSchemes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRuleSchemes.ItemUpdated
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

    Protected Sub edsRange_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRange.Selecting
        If rgRange.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRange, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgRangeRules_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRangeRules.ItemCommand
        If e.CommandName = "RowClick" Then
            rgRangeBenefitCodes.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgRangeRules.AllowFilteringByColumn = True
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRangeRules.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRangeRules.AllowFilteringByColumn = False
            AutoCodeClearFilter(rgRangeRules)
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRangeRules.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AutoCodeClearFilter(rgRangeRules)
            rgRangeRules.Rebind()
            rgRangeRules.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgRangeRules.Rebind()
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRangeRuleEdit.Value = "YES"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RangeRuleKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BEN_RUL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            RangeRuleKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            AutoCodeClearFilter(rgRangeRules)
            rgRangeRules.AllowFilteringByColumn = False
            rgRangeRules.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRangeRuleEdit.Value = "YES"
        End If

    End Sub

    Protected Sub rgRangeRules_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRangeRules.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgRangeRules.EditIndexes.Count > 0 Or rgRangeRules.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRangeRulesShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRangeRulesClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsbtn.Text = "Edit Range Rules : " + DataBinder.Eval(e.Item.DataItem, "RANGE_FROM").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRangeRulesShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRangeRulesClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsbtn.Text = "Add Range Rules"
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRangeRules.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("RANGE_FROM").FindControl("rtbRangeFrom"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRangeRules.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("RANGE_FROM").FindControl("rtbRangeFrom"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgRangeRules_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRangeRules.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRangeRules_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRangeRules.ItemInserted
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

    Protected Sub rgRangeRules_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRangeRules.ItemUpdated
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

    Protected Sub edsRangeRules_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRangeRules.Inserted
        If e.Exception Is Nothing Then
            RangeRuleKey = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_RULES).BEN_RUL_ID
        End If
    End Sub

    Protected Sub rgRangeBenefitCodes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRangeBenefitCodes.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgRangeBenefitCodes.AllowFilteringByColumn = True
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRangeBenefitCodes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRangeBenefitCodes.AllowFilteringByColumn = False
            AutoCodeClearFilter(rgRangeBenefitCodes)
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRangeBenefitCodes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AutoCodeClearFilter(rgRangeBenefitCodes)
            rgRangeBenefitCodes.Rebind()
            rgRangeBenefitCodes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgRangeBenefitCodes.Rebind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfRangeBenEdit.Value = "YES"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RangeBencodeKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BEN_RUL_COD_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            RangeBencodeKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            AutoCodeClearFilter(rgRangeBenefitCodes)
            rgRangeBenefitCodes.AllowFilteringByColumn = False
            rgRangeBenefitCodes.Rebind()
        End If

    End Sub

    Protected Sub rgRangeBenefitCodes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgRangeBenefitCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgRangeBenefitCodes.EditIndexes.Count > 0 Or rgRangeBenefitCodes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkRangeBenCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRangeBenCodeClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Edit Benefit Code : " + DataBinder.Eval(e.Item.DataItem, "BENEFIT_CODES.BEN_CODE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRangeBenCodeShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkRangeBenCodeClearFilter"), LinkButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsbtn.Text = "Add Benefit Code "
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRangeBenefitCodes.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("BENEFIT_CODES.BEN_CODE").FindControl("rcbBenCode"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRangeBenefitCodes.MasterTableView.IsItemInserted Then    '' Update
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("BENEFIT_CODES.BEN_CODE").FindControl("rcbBenCode"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgRangeBenefitCodes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRangeBenefitCodes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRangeBenefitCodes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRangeBenefitCodes.ItemInserted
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

    Protected Sub rgRangeBenefitCodes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRangeBenefitCodes.ItemUpdated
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

    Protected Sub rgRange_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRange.ItemCommand
        If e.CommandName = "RowClick" Then
            rgRangeRules.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgRange.AllowFilteringByColumn = True
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRange.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRange.AllowFilteringByColumn = False
            AutoCodeClearFilter(rgRange)
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRange.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AutoCodeClearFilter(rgRange)
            rgRange.Rebind()
            rgRange.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgRange.Rebind()
        End If

    End Sub

    Protected Sub rgRangeRules_PreRender(sender As Object, e As System.EventArgs) Handles rgRangeRules.PreRender
        If RangeRuleKey = "" Then
            If rgRangeRules.MasterTableView.Items.Count <> 0 And rgRangeRules.SelectedIndexes.Count = 0 And rgRangeRules.EditIndexes.Count = 0 And Not rgRangeRules.MasterTableView.IsItemInserted Then
                rgRangeRules.SelectedIndexes.Add(0)
                rgRangeRules.MasterTableView.Items(0).Selected = True
                rgRangeRules.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRangeRules.MasterTableView.FindItemByKeyValue("BEN_RUL_ID", Convert.ToInt32(RangeRuleKey)) IsNot Nothing Then
                rgRangeRules.MasterTableView.FindItemByKeyValue("BEN_RUL_ID", Convert.ToInt32(RangeRuleKey)).Selected = True
                rgRangeRules.MasterTableView.FindItemByKeyValue("BEN_RUL_ID", Convert.ToInt32(RangeRuleKey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgRangeRules.EditItems.Count <> 0 Then
            rgRangeRules.SelectedIndexes.Add(rgRangeRules.EditItems.Item(0).ItemIndex)
            rgRangeRules.MasterTableView.Items(rgRangeRules.EditItems.Item(0).ItemIndex).Selected = True
            rgRangeRules.EditItems.Item(0).FireCommandEvent("RowClick", "")

        End If

        If rgRangeRules.EditIndexes.Count = 1 Or rgRangeRules.MasterTableView.IsItemInserted Then
            rgRangeRules.ClientSettings.Selecting.AllowRowSelect = False
            rgRangeRules.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRangeRules.ClientSettings.Selecting.AllowRowSelect = True
            rgRangeRules.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgRangeRules.AllowFilteringByColumn Then
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRangeRules.AllowFilteringByColumn Then
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRangeRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeRulesClearFilter"), LinkButton).Visible = False
        End If
        If rgRangeRules.MasterTableView.Items.Count = 0 Or rgRangeRules.MasterTableView.IsItemInserted Then
            rgRangeBenefitCodes.Rebind()
        End If
    End Sub

    Protected Sub rgRange_PreRender(sender As Object, e As System.EventArgs) Handles rgRange.PreRender
        If rgRange.MasterTableView.Items.Count <> 0 And rgRange.SelectedIndexes.Count = 0 Then
            rgRange.SelectedIndexes.Add(0)
            rgRange.MasterTableView.Items(0).Selected = True
            rgRange.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

        End If

        If rgRange.AllowFilteringByColumn Then
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRange.AllowFilteringByColumn Then
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRange.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub AutoCodeClearFilter(filtergrid As RadGrid)
        For Each Autocol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Autocol Is GridTemplateColumn Then
                Dim AutoClumn As GridTemplateColumn = TryCast(Autocol, GridTemplateColumn)
                AutoClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgRuleSchemes_PreRender(sender As Object, e As System.EventArgs) Handles rgRuleSchemes.PreRender
        If RuleSchmeKey = "" Then
            If rgRuleSchemes.MasterTableView.Items.Count <> 0 And rgRuleSchemes.SelectedIndexes.Count = 0 And rgRuleSchemes.EditIndexes.Count = 0 And Not rgRuleSchemes.MasterTableView.IsItemInserted Then
                rgRuleSchemes.SelectedIndexes.Add(0)
                rgRuleSchemes.MasterTableView.Items(0).Selected = True
                rgRuleSchemes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgRuleSchemes.MasterTableView.FindItemByKeyValue("BEN_SCH_ID", Convert.ToInt32(RuleSchmeKey)) IsNot Nothing Then
                rgRuleSchemes.MasterTableView.FindItemByKeyValue("BEN_SCH_ID", Convert.ToInt32(RuleSchmeKey)).Selected = True
                rgRuleSchemes.MasterTableView.FindItemByKeyValue("BEN_SCH_ID", Convert.ToInt32(RuleSchmeKey)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgRuleSchemes.EditItems.Count <> 0 Then
            rgRuleSchemes.SelectedIndexes.Add(rgRuleSchemes.EditItems.Item(0).ItemIndex)
            rgRuleSchemes.MasterTableView.Items(rgRuleSchemes.EditItems.Item(0).ItemIndex).Selected = True
            rgRuleSchemes.EditItems.Item(0).FireCommandEvent("RowClick", "")

        End If

        If rgRuleSchemes.EditIndexes.Count = 1 Or rgRuleSchemes.MasterTableView.IsItemInserted Then
            rgRuleSchemes.ClientSettings.Selecting.AllowRowSelect = False
            rgRuleSchemes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRuleSchemes.ClientSettings.Selecting.AllowRowSelect = True
            rgRuleSchemes.ClientSettings.EnablePostBackOnRowClick = True

        End If
        If rgRuleSchemes.MasterTableView.Items.Count = 0 Or rgRuleSchemes.MasterTableView.IsItemInserted Then
            rgRangeRules.Rebind()
            rgBenfitsBenfitCode.Rebind()
        End If
        If rgRuleSchemes.AllowFilteringByColumn Then
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRuleSchemes.AllowFilteringByColumn Then
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchmeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRuleSchemes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRuleSchemeClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsBenefitsRules_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBenefitsRules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgBenefitsRules.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgBenefitsRules, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.BEN_ID=" & If(rgBenfitsBenfitCode.SelectedValue Is Nothing, "0", rgBenfitsBenfitCode.SelectedValue)
    End Sub

    Protected Sub edsRangeBenfitcodeCodes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRangeBenfitcodeCodes.Inserted
        If e.Exception Is Nothing Then
            RangeBencodeKey = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_RULE_CODES).BEN_RUL_COD_ID
        End If
    End Sub

    Protected Sub edsRangeBenfitcodeCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRangeBenfitcodeCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRangeBenefitCodes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgRangeBenefitCodes, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.BEN_RUL_ID=" & If(rgRangeRules.SelectedValue Is Nothing, "0", rgRangeRules.SelectedValue)
    End Sub

    Protected Sub edsRangeRules_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRangeRules.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRangeRules.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgRangeRules, e.DataSource.Where).ToUpper
            End If
        End If

        If rgRange.SelectedValue IsNot Nothing And rgRuleSchemes.SelectedValue IsNot Nothing Then
            e.DataSource.Where += String.Format("it.BEN_RUL_TYP_ID = {0} AND it.BEN_SCH_ID = {1}", rgRange.SelectedValue, rgRuleSchemes.SelectedValue)

        Else
            e.DataSource.Where += String.Format("it.BEN_RUL_TYP_ID = {0} AND it.BEN_SCH_ID = {1}", "0", "0")
        End If
    End Sub

    Protected Sub edsBenfitsBenefitCodes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsBenfitsBenefitCodes.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgBenfitsBenfitCode.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgBenfitsBenfitCode, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "EXISTS(SELECT brc.ben_id  FROM benefit_rule_codes AS brc JOIN benefit_rules As br ON ( brc.ben_rul_id = br.ben_rul_id ) WHERE  brc.ben_id = it.ben_id  AND  br.ben_sch_id = " & If(rgRuleSchemes.SelectedValue Is Nothing, "0", rgRuleSchemes.SelectedValue) & ")"

    End Sub

    Protected Sub rgBenfitsBenfitCode_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBenfitsBenfitCode.ItemCommand
        If e.CommandName = "RowClick" Then
            rgBenefitsRules.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgBenfitsBenfitCode.AllowFilteringByColumn = True
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgBenfitsBenfitCode.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBenfitsBenfitCode.AllowFilteringByColumn = False
            AutoCodeClearFilter(rgBenfitsBenfitCode)
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgBenfitsBenfitCode.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AutoCodeClearFilter(rgBenfitsBenfitCode)
            rgBenfitsBenfitCode.Rebind()
            rgBenfitsBenfitCode.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgBenfitsBenfitCode.Rebind()
        End If
    End Sub

    Protected Sub rgBenfitsBenfitCode_PreRender(sender As Object, e As System.EventArgs) Handles rgBenfitsBenfitCode.PreRender
        If rgBenfitsBenfitCode.MasterTableView.Items.Count <> 0 And rgBenfitsBenfitCode.SelectedIndexes.Count = 0 Then
            rgBenfitsBenfitCode.SelectedIndexes.Add(0)
            rgBenfitsBenfitCode.MasterTableView.Items(0).Selected = True
            rgBenfitsBenfitCode.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgBenfitsBenfitCode.MasterTableView.Items.Count = 0 Then
            rgBenefitsRules.Rebind()
        End If

        If rgBenfitsBenfitCode.AllowFilteringByColumn Then
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBenfitsBenfitCode.AllowFilteringByColumn Then
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenfitsBenfitCode.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenCodeClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgBenefitsRules_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBenefitsRules.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBenefitsRules.AllowFilteringByColumn = True
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgBenefitsRules.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgBenefitsRules.AllowFilteringByColumn = False
            AutoCodeClearFilter(rgBenefitsRules)
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgBenfitsBenfitCode.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AutoCodeClearFilter(rgBenefitsRules)
            rgBenefitsRules.Rebind()
            rgBenefitsRules.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgBenefitsRules.Rebind()
        End If

    End Sub

    Protected Sub rgBenefitsRules_PreRender(sender As Object, e As System.EventArgs) Handles rgBenefitsRules.PreRender
        If rgBenefitsRules.MasterTableView.Items.Count <> 0 And rgBenefitsRules.SelectedIndexes.Count = 0 Then
            rgBenefitsRules.SelectedIndexes.Add(0)
            rgBenefitsRules.MasterTableView.Items(0).Selected = True
        End If

        If rgBenefitsRules.AllowFilteringByColumn Then
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgBenefitsRules.AllowFilteringByColumn Then
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBeruleShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBenefitsRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBenRuleClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rgRangeBenefitCodes_PreRender(sender As Object, e As System.EventArgs) Handles rgRangeBenefitCodes.PreRender
        If RangeBencodeKey = "" Then
            If rgRangeBenefitCodes.MasterTableView.Items.Count <> 0 And rgRangeBenefitCodes.SelectedIndexes.Count = 0 And rgRangeBenefitCodes.EditIndexes.Count = 0 And Not rgRangeBenefitCodes.MasterTableView.IsItemInserted Then
                rgRangeBenefitCodes.SelectedIndexes.Add(0)
                rgRangeBenefitCodes.MasterTableView.Items(0).Selected = True
                rgRangeBenefitCodes.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRangeBenefitCodes.MasterTableView.FindItemByKeyValue("BEN_RUL_COD_ID", Convert.ToInt32(RangeBencodeKey)) IsNot Nothing Then
                rgRangeBenefitCodes.MasterTableView.FindItemByKeyValue("BEN_RUL_COD_ID", Convert.ToInt32(RangeBencodeKey)).Selected = True
                rgRangeBenefitCodes.MasterTableView.FindItemByKeyValue("BEN_RUL_COD_ID", Convert.ToInt32(RangeBencodeKey)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgRangeBenefitCodes.AllowFilteringByColumn Then
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRangeBenefitCodes.AllowFilteringByColumn Then
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRangeBenefitCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRangeBenCodeClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsRuleSchemes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRuleSchemes.Inserted
        If e.Exception Is Nothing Then
            RuleSchmeKey = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_RULE_SCHEMES).BEN_SCH_ID
        End If
    End Sub

    Protected Sub edsRuleSchemes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsRuleSchemes.Selecting
        If rgRuleSchemes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgRuleSchemes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsRuleSchemes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRuleSchemes.Updated
        If e.Exception Is Nothing Then
            RuleSchmeKey = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_RULE_SCHEMES).BEN_SCH_ID
        End If
    End Sub

    Protected Sub edsRangeRules_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRangeRules.Updated
        If e.Exception Is Nothing Then
            RangeRuleKey = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_RULES).BEN_RUL_ID
        End If
    End Sub

    Protected Sub edsRangeBenfitcodeCodes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsRangeBenfitcodeCodes.Updated
        If e.Exception Is Nothing Then
            RangeBencodeKey = DirectCast(e.Entity, ClaimCodeModel.BENEFIT_RULE_CODES).BEN_RUL_COD_ID
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgRuleSchemes.MasterTableView.GetColumn("BEN_SCH_CODE").CurrentFilterValue = "" Then
            rgRuleSchemes.MasterTableView.GetColumn("BEN_SCH_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRuleSchemes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRuleSchemes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRuleSchemes.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgRuleSchemes.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRuleSchemes.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgRuleSchemes.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgRuleSchemes.MasterTableView.GetColumn("COMMENTS").CurrentFilterValue = "" Then
            rgRuleSchemes.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenfitsBenfitCode.MasterTableView.GetColumn("BEN_CODE").CurrentFilterValue = "" Then
            rgBenfitsBenfitCode.MasterTableView.GetColumn("BEN_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenfitsBenfitCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgBenfitsBenfitCode.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenefitsRules.MasterTableView.GetColumn("BENEFIT_RULES.BENEFIT_RULE_TYPES.DESCRIPTION").CurrentFilterValue = "" Then
            rgBenefitsRules.MasterTableView.GetColumn("BENEFIT_RULES.BENEFIT_RULE_TYPES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenefitsRules.MasterTableView.GetColumn("BENEFIT_RULES.RANGE_FROM").CurrentFilterValue = "" Then
            rgBenefitsRules.MasterTableView.GetColumn("BENEFIT_RULES.RANGE_FROM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgBenefitsRules.MasterTableView.GetColumn("BENEFIT_RULES.RANGE_TO").CurrentFilterValue = "" Then
            rgBenefitsRules.MasterTableView.GetColumn("BENEFIT_RULES.RANGE_TO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRange.MasterTableView.GetColumn("BEN_RUL_TYP_CODE").CurrentFilterValue = "" Then
            rgRange.MasterTableView.GetColumn("BEN_RUL_TYP_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRange.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRange.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRangeRules.MasterTableView.GetColumn("RANGE_FROM").CurrentFilterValue = "" Then
            rgRangeRules.MasterTableView.GetColumn("RANGE_FROM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRangeRules.MasterTableView.GetColumn("RANGE_TO").CurrentFilterValue = "" Then
            rgRangeRules.MasterTableView.GetColumn("RANGE_TO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRangeBenefitCodes.MasterTableView.GetColumn("BENEFIT_CODES.BEN_CODE").CurrentFilterValue = "" Then
            rgRangeBenefitCodes.MasterTableView.GetColumn("BENEFIT_CODES.BEN_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRangeBenefitCodes.MasterTableView.GetColumn("BENEFIT_CODES.DESCRIPTION").CurrentFilterValue = "" Then
            rgRangeBenefitCodes.MasterTableView.GetColumn("BENEFIT_CODES.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
