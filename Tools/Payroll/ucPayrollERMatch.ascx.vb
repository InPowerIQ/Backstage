''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                           Menu Name                           Created By
'' ------------------           --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''
''================================================================================================================================
''
''Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''  Saranya.K       13-Mar-14       Intial
''  Uma             11-Aug-15       combobox, Grid functionality & Alignments
''  Uma             07-Oct-15       Made Changes for loading usercontrol Ondemand
''  Saranya.R       02-Nov-15        Made changes for multiple filter conditions
''  Kavikumar       09-Nov-15       To Fix the Issue Group Context missing
'' Yogesh R         11-Mar-16       Rework
'' Saranya. A       01-Sep-16      GL Num column into right align
'' Ramsekar.K       15-Sep-16       Remove Style - background-color.
''
'' Vignesh Babu.S.S 02-Dec-16       To Set Grid Min Height Value 
''================================================================================================================================


Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Tools_Payroll_ucPayrollERMatch
    Inherits System.Web.UI.UserControl
    Dim Year As String
    Dim l_connstr As New ConnString
    Dim dataItem As GridDataItem
    Dim ERmatckkey As String = ""
    Dim RuleKey As String = ""
    Dim YTDKey As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsClientMatchDetails.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsClientMatchHdrs.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsYTDLimits.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")
        edsWorkClientPayrollGL.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayDedERMatchModel")

        hfSaveERChanges.Value = ""

    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgERMatch.MasterTableView.GetColumn("MATCH_CODE").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("MATCH_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("DRAFT_FLAG").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("DRAFT_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgERMatch.MasterTableView.GetColumn("MATCH_TYPE").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("MATCH_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgERMatch.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.GL_NUMBER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("CLIENT_PAYROLL_GL.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("CAPTION_401K").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("CAPTION_401K").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("CATEGORY_401K").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("CATEGORY_401K").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("OPT_REPORT_FIELD_1").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("OPT_REPORT_FIELD_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("OPT_REPORT_FIELD_2").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("OPT_REPORT_FIELD_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgERMatch.MasterTableView.GetColumn("OPT_REPORT_FIELD_3").CurrentFilterValue = "" Then
            rgERMatch.MasterTableView.GetColumn("OPT_REPORT_FIELD_3").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgRules.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterValue = "" Then
            rgRules.MasterTableView.GetColumn("DISPLAY_ORDER").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRules.MasterTableView.GetColumn("RULE_TYPE").CurrentFilterValue = "" Then
            rgRules.MasterTableView.GetColumn("RULE_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRules.MasterTableView.GetColumn("FIELD_TYPE").CurrentFilterValue = "" Then
            rgRules.MasterTableView.GetColumn("FIELD_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRules.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterValue = "" Then
            rgRules.MasterTableView.GetColumn("PERCENTAGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgYTDLimits.MasterTableView.GetColumn("TAX_YEAR").CurrentFilterValue = "" Then
            rgYTDLimits.MasterTableView.GetColumn("TAX_YEAR").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgYTDLimits.MasterTableView.GetColumn("MAX_LIMIT_AMOUNT").CurrentFilterValue = "" Then
            rgYTDLimits.MasterTableView.GetColumn("MAX_LIMIT_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If


    End Sub

    Protected Sub ClearERMatchFilterFunction(ByVal filtergrid As RadGrid)
        For Each GridCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf GridCol Is GridTemplateColumn Then
                Dim TemplaClmn As GridTemplateColumn = TryCast(GridCol, GridTemplateColumn)
                TemplaClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgERMatch_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgERMatch.PreRender
        If rgERMatch.AllowFilteringByColumn Then
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgERMatch.AllowFilteringByColumn Then
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
        If ERmatckkey = "" Then
            If rgERMatch.MasterTableView.Items.Count <> 0 And rgERMatch.SelectedItems.Count = 0 And Not rgERMatch.MasterTableView.IsItemInserted Then
                rgERMatch.SelectedIndexes.Add(0)
                rgERMatch.Items(0).Selected = True
                rgERMatch.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgERMatch.MasterTableView.FindItemByKeyValue("CLI_MCH_HDR_ID", Convert.ToInt32(ERmatckkey)) IsNot Nothing Then
                rgERMatch.MasterTableView.FindItemByKeyValue("CLI_MCH_HDR_ID", Convert.ToInt32(ERmatckkey)).Selected = True
            End If
        End If


        If rgERMatch.EditIndexes.Count = 1 Or rgERMatch.MasterTableView.IsItemInserted Then
            rgERMatch.ClientSettings.Selecting.AllowRowSelect = False
            rgERMatch.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgERMatch.ClientSettings.Selecting.AllowRowSelect = True
            rgERMatch.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If rgERMatch.MasterTableView.IsItemInserted Or rgERMatch.MasterTableView.Items.Count = 0 Then
            rgRules.Rebind()
            rgYTDLimits.Rebind()
        End If

        If Request("Context") = "View" Then
            BindViewPages(rgERMatch, "ER Match")
        End If
    End Sub

    Protected Sub rgERMatch_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgERMatch.ItemCommand

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgERMatch.ClientSettings.Scrolling.FrozenColumnsCount = 3
            rgERMatch.ClientSettings.Scrolling.ScrollLeft = True
        End If

        If e.CommandName = "RowClick" Then
            rgRules.Rebind()
            rgYTDLimits.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgERMatch.AllowFilteringByColumn = True
            ClearERMatchFilterFunction(rgERMatch)
            rgERMatch.Rebind()
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgERMatch.AllowFilteringByColumn = False
            rgERMatch.Rebind()
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearERMatchFilterFunction(rgERMatch)
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim chkDraftFlag As CheckBox = DirectCast(e.Item.FindControl("chkDraftFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
                edsClientMatchHdrs.InsertParameters("DRAFT_FLAG").DefaultValue = IIf(chkDraftFlag.Checked, "Y", "N")
                edsClientMatchHdrs.UpdateParameters("DRAFT_FLAG").DefaultValue = IIf(chkDraftFlag.Checked, "Y", "N")
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ERmatckkey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_MCH_HDR_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            ERmatckkey = ""

        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveERChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfSaveERChanges.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearERMatchFilterFunction(rgERMatch)
            rgERMatch.AllowFilteringByColumn = False
            rgERMatch.Rebind()
        End If
    End Sub

    Protected Sub rgERMatch_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgERMatch.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgERMatch.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgERMatch.EditIndexes.Count > 0 Or rgERMatch.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditERMatch").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteERMatch").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                rgERMatch.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit ER Match: " + DataBinder.Eval(e.Item.DataItem, "MATCH_CODE").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                rgERMatch.ClientSettings.Scrolling.FrozenColumnsCount = 0
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgERMatch.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("MATCH_CODE").FindControl("rtbMatchCode"), RadTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgERMatch.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 11
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgERMatch_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgERMatch.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException Is Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
    End Sub

    Protected Sub rgERMatch_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgERMatch.ItemInserted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException Is Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
                e.ExceptionHandled = True
                e.KeepInInsertMode = True
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If

        End If
        hfSaveERChanges.Value = ""
    End Sub

    Protected Sub rgERMatch_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgERMatch.ItemUpdated
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException Is Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
                e.ExceptionHandled = True
                e.KeepInEditMode = True
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
        hfSaveERChanges.Value = ""
    End Sub

    Protected Sub rgRules_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRules.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgRules.AllowFilteringByColumn = True
            ClearERMatchFilterFunction(rgRules)
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgRules.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRules.AllowFilteringByColumn = False
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgRules.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearERMatchFilterFunction(rgRules)
        End If

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                RuleKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_MCH_DET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            RuleKey = ""
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveERChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfSaveERChanges.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearERMatchFilterFunction(rgRules)
            rgRules.AllowFilteringByColumn = False
            rgRules.Rebind()
        End If

        If rgRules.MasterTableView.IsItemInserted Or rgRules.EditIndexes.Count = 1 Then
            rgRules.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRules.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub rgRules_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRules.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgRules.EditIndexes.Count > 0 Or rgRules.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditRules").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteRules").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Rule: " + DataBinder.Eval(e.Item.DataItem, "DISPLAY_ORDER").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRules.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISPLAY_ORDER").FindControl("rntbDisplayOrder"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 105
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 106
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRules.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("DISPLAY_ORDER").FindControl("rntbDisplayOrder"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 105
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 106
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub rgRules_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRules.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException Is Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
    End Sub

    Protected Sub rgRules_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRules.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        hfSaveERChanges.Value = ""
    End Sub

    Protected Sub rgRules_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRules.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        hfSaveERChanges.Value = ""
    End Sub

    Protected Sub rgRules_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRules.PreRender
        If RuleKey = "" Then
            If rgRules.MasterTableView.Items.Count <> 0 And rgRules.SelectedItems.Count = 0 And rgRules.EditIndexes.Count = 0 And Not rgRules.MasterTableView.IsItemInserted Then
                rgRules.SelectedIndexes.Add(0)
                rgRules.Items(0).Selected = True
            End If
        Else
            If rgRules.MasterTableView.FindItemByKeyValue("CLI_MCH_DET_ID", Convert.ToInt32(RuleKey)) IsNot Nothing Then
                rgRules.MasterTableView.FindItemByKeyValue("CLI_MCH_DET_ID", Convert.ToInt32(RuleKey)).Selected = True
            End If
        End If

        If rgRules.AllowFilteringByColumn Then
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgRules.AllowFilteringByColumn Then
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If Request("Context") = "View" Then
            BindViewPages(rgRules, "Rules")
        End If

        If rgRules.MasterTableView.IsItemInserted Or rgRules.EditIndexes.Count = 1 Then
            rgRules.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRules.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub edsClientMatchHdrs_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientMatchHdrs.Inserted
        If e.Exception Is Nothing Then
            ERmatckkey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_HDRS).CLI_MCH_HDR_ID
        End If
    End Sub

    Protected Sub edsClientMatchHdrs_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientMatchHdrs.Inserting
        Dim l_ColumnName = TryCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_HDRS)
        If l_ColumnName.CAPTION_401K IsNot Nothing Then
            l_ColumnName.CAPTION_401K = l_ColumnName.CAPTION_401K.Trim.ToUpper
        End If
        If l_ColumnName.CATEGORY_401K IsNot Nothing Then
            l_ColumnName.CATEGORY_401K = l_ColumnName.CATEGORY_401K.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsClientMatchHdrs_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsClientMatchHdrs.Updating
        Dim l_ColumnName = TryCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_HDRS)
        If l_ColumnName.CAPTION_401K IsNot Nothing Then
            l_ColumnName.CAPTION_401K = l_ColumnName.CAPTION_401K.Trim.ToUpper

        End If
        If l_ColumnName.CATEGORY_401K IsNot Nothing Then
            l_ColumnName.CATEGORY_401K = l_ColumnName.CATEGORY_401K.Trim.ToUpper
        End If
    End Sub

    Protected Sub edsClientMatchHdrs_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientMatchHdrs.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgERMatch.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgERMatch, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLIENT_PAY_INFO_ID=" & If(hfPayInfoIdERMatch.Value = "", "0", hfPayInfoIdERMatch.Value)
    End Sub

    Protected Sub edsClientMatchDetails_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientMatchDetails.Inserted
        If e.Exception Is Nothing Then
            RuleKey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_DETAILS).CLI_MCH_DET_ID
        End If
    End Sub

    Protected Sub edsClientMatchDetails_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsClientMatchDetails.Selected
        edsClientMatchDetails.Where = ""
    End Sub

    Protected Sub edsClientMatchDetails_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsClientMatchDetails.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgRules.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgRules, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLI_MCH_HDR_ID=" & If(rgERMatch.SelectedValue Is Nothing, "0", rgERMatch.SelectedValue)

    End Sub

    Protected Sub edsYTDLimits_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsYTDLimits.Inserted
        If e.Exception Is Nothing Then
            YTDKey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_YTD_LIMITS).CLI_MCH_YTD_LMT_ID
        End If
    End Sub

    Protected Sub edsYTDLimits_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsYTDLimits.Inserting
        TryCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_YTD_LIMITS).TAX_YEAR = Year
    End Sub

    Protected Sub edsYTDLimits_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsYTDLimits.Selected
        edsYTDLimits.Where = ""
    End Sub

    Protected Sub edsYTDLimits_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsYTDLimits.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgYTDLimits.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgYTDLimits, e.DataSource.Where).ToUpper
            End If
        End If
        e.DataSource.Where += "it.CLI_MCH_HDR_ID=" & If(rgERMatch.SelectedValue Is Nothing, "0", rgERMatch.SelectedValue)
    End Sub

    Protected Sub rgYTDLimits_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgYTDLimits.ItemCommand
        If e.CommandName = "PerformInsert" Then
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim rntbYear As RadNumericTextBox = TryCast(editItem.FindControl("rntbYear"), RadNumericTextBox)
            Year = rntbYear.Text
        End If

        If e.CommandName = "ShowFilter" Then
            rgYTDLimits.AllowFilteringByColumn = True
            ClearERMatchFilterFunction(rgYTDLimits)
            rgYTDLimits.Rebind()
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgYTDLimits.AllowFilteringByColumn = False
            rgYTDLimits.Rebind()
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearERMatchFilterFunction(rgYTDLimits)
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfSaveERChanges.Value = "yes"
        ElseIf e.CommandName = "Cancel" Then
            hfSaveERChanges.Value = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                YTDKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CLI_MCH_YTD_LMT_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            YTDKey = ""
        End If

        If e.CommandName = "InitInsert" Then
            ClearERMatchFilterFunction(rgYTDLimits)
            rgYTDLimits.AllowFilteringByColumn = False
            rgYTDLimits.Rebind()
        End If
    End Sub

    Protected Sub rgYTDLimits_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgYTDLimits.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            dataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgYTDLimits.EditIndexes.Count > 0 Or rgYTDLimits.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditYTDLimits").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteYTDLimits").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button When Edit
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit YTD Limit: " + DataBinder.Eval(e.Item.DataItem, "TAX_YEAR").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkShowFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton)
                lnkShowFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")

            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgYTDLimits.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("TAX_YEAR").FindControl("rntbYear"), RadNumericTextBox).Focus()
                TryCast(edititem("MAX_LIMIT_AMOUNT").FindControl("rntbMaxLimitAmt"), RadNumericTextBox).Text = 0
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 203
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 204
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgYTDLimits.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem("MAX_LIMIT_AMOUNT").FindControl("rntbMaxLimitAmt"), RadNumericTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 203
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 204
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgYTDLimits_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgYTDLimits.ItemDeleted
        If Not e.Exception Is Nothing Then
            If Not e.Exception.InnerException Is Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
                e.ExceptionHandled = True
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
    End Sub

    Protected Sub rgYTDLimits_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgYTDLimits.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        hfSaveERChanges.Value = ""
    End Sub

    Protected Sub rgYTDLimits_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgYTDLimits.ItemUpdated
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                e.KeepInEditMode = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
        hfSaveERChanges.Value = ""
    End Sub

    Protected Sub rgYTDLimits_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgYTDLimits.PreRender
        If YTDKey = "" Then
            If rgYTDLimits.MasterTableView.Items.Count <> 0 And rgYTDLimits.SelectedItems.Count = 0 And rgYTDLimits.EditIndexes.Count = 0 And Not rgYTDLimits.MasterTableView.IsItemInserted Then
                rgYTDLimits.SelectedIndexes.Add(0)
                rgYTDLimits.Items(0).Selected = True
            End If
        Else
            If rgYTDLimits.MasterTableView.FindItemByKeyValue("CLI_MCH_YTD_LMT_ID", Convert.ToInt32(YTDKey)) IsNot Nothing Then
                rgYTDLimits.MasterTableView.FindItemByKeyValue("CLI_MCH_YTD_LMT_ID", Convert.ToInt32(YTDKey)).Selected = True
            End If
        End If

        If rgYTDLimits.AllowFilteringByColumn Then
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgYTDLimits.AllowFilteringByColumn Then
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgYTDLimits.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If

        If rgYTDLimits.MasterTableView.IsItemInserted Or rgYTDLimits.EditIndexes.Count = 1 Then
            rgYTDLimits.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgYTDLimits.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If Request("Context") = "View" Then
            BindViewPages(rgYTDLimits, "YTD Limits")
        End If
    End Sub

    Protected Sub edsClientMatchHdrs_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientMatchHdrs.Updated
        If e.Exception Is Nothing Then
            ERmatckkey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_HDRS).CLI_MCH_HDR_ID
        End If
    End Sub

    Protected Sub edsClientMatchDetails_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsClientMatchDetails.Updated
        If e.Exception Is Nothing Then
            RuleKey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_DETAILS).CLI_MCH_DET_ID
        End If
    End Sub

    Protected Sub edsYTDLimits_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsYTDLimits.Updated
        If e.Exception Is Nothing Then
            YTDKey = DirectCast(e.Entity, PayDedERMatchModel.CLIENT_MATCH_YTD_LIMITS).CLI_MCH_YTD_LMT_ID
        End If
    End Sub

    Public Sub BindViewPages(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim InitInsertButton As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        InitInsertButton.Text = heading
        InitInsertButton.OnClientClick = "return false"
        InitInsertButton.Style.Add("Cursor", "default")

        rgERMatch.MasterTableView.Columns.FindByUniqueName("EditERMatch").Visible = False
        rgERMatch.MasterTableView.Columns.FindByUniqueName("DeleteERMatch").Visible = False
        rgRules.MasterTableView.Columns.FindByUniqueName("EditRules").Visible = False
        rgRules.MasterTableView.Columns.FindByUniqueName("DeleteRules").Visible = False
        rgYTDLimits.MasterTableView.Columns.FindByUniqueName("EditYTDLimits").Visible = False
        rgYTDLimits.MasterTableView.Columns.FindByUniqueName("DeleteYTDLimits").Visible = False
    End Sub
End Class
