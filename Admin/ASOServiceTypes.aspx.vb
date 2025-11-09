'=====================================================================================
'' Purpose : To Create ASO Service Types.

''   Who                    When                What  
'' ----------            -----------           -------
''  Yogesh               01-Dec-2014           Initial
''  Ramsekar             16-Sep-2015           Added OnClientKeyPressing for ComboBox 
'' ''Sethupathi          07-oct-2015          AdminASOModel
'' Ramsekar.K            02-Nov-2015          Filter Condition - All Cases.
''
'' Malathy              06-Jul-2016           Revisit
'======================================================================================
'' Grid Used 
''1.rgASOServiceTypes - EntityDatasource -  edsASOServiceTypes, edsGLAccount
''
'=======================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Admin_ASOServiceTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim astid As String = ""

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsASOServiceTypes.ConnectionString = l_connstr.GetConnString(Session("userName"), Session("login_pwd"), Session("login_db"), "AdminASOModel")
        edsGLAccount.ConnectionString = l_connstr.GetConnString(Session("userName"), Session("login_pwd"), Session("login_db"), "AdminASOModel")
    End Sub

    Protected Sub rgASOServiceTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgASOServiceTypes.ItemCommand
        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim rgASOServiceTypes As RadGrid = TryCast(sender, RadGrid)
            Dim CbASODraft As CheckBox = DirectCast(e.Item.FindControl("CbASODraft"), CheckBox)
            Dim CbPayDraft As CheckBox = DirectCast(e.Item.FindControl("CbPayDraft"), CheckBox)
            Dim CbDocReq As CheckBox = DirectCast(e.Item.FindControl("CbDocReq"), CheckBox)
            Dim CbPaidOut As CheckBox = DirectCast(e.Item.FindControl("CbPaidOut"), CheckBox)
            Dim CbSysDef As CheckBox = DirectCast(e.Item.FindControl("CbSysDef"), CheckBox)
            Dim CbFeeCalc As CheckBox = DirectCast(e.Item.FindControl("CbFeeCalc"), CheckBox)

            If e.CommandName = "PerformInsert" Then
                edsASOServiceTypes.InsertParameters("DEF_DRAFT_BY_EDAS").DefaultValue = IIf(CbASODraft.Checked = True, "Y", "N")
                edsASOServiceTypes.InsertParameters("DEF_DRAFT_BY_PAYROLL_PROVIDER").DefaultValue = IIf(CbPayDraft.Checked = True, "Y", "N")
                edsASOServiceTypes.InsertParameters("DEF_DOCUMENT_REQUIRED").DefaultValue = IIf(CbDocReq.Checked = True, "Y", "N")
                edsASOServiceTypes.InsertParameters("DEF_PAID_OUT").DefaultValue = IIf(CbPaidOut.Checked = True, "Y", "N")
                edsASOServiceTypes.InsertParameters("SYSTEM_DEFINED").DefaultValue = IIf(CbSysDef.Checked = True, "Y", "N")
                edsASOServiceTypes.InsertParameters("DEF_INCLUDE_FOR_FEE_CALC").DefaultValue = IIf(CbFeeCalc.Checked = True, "Y", "N")
            ElseIf e.CommandName = "Update" Then
                edsASOServiceTypes.UpdateParameters("DEF_DRAFT_BY_EDAS").DefaultValue = IIf(CbASODraft.Checked = True, "Y", "N")
                edsASOServiceTypes.UpdateParameters("DEF_DRAFT_BY_PAYROLL_PROVIDER").DefaultValue = IIf(CbPayDraft.Checked = True, "Y", "N")
                edsASOServiceTypes.UpdateParameters("DEF_DOCUMENT_REQUIRED").DefaultValue = IIf(CbDocReq.Checked = True, "Y", "N")
                edsASOServiceTypes.UpdateParameters("DEF_PAID_OUT").DefaultValue = IIf(CbPaidOut.Checked = True, "Y", "N")
                edsASOServiceTypes.UpdateParameters("SYSTEM_DEFINED").DefaultValue = IIf(CbSysDef.Checked = True, "Y", "N")
                edsASOServiceTypes.UpdateParameters("DEF_INCLUDE_FOR_FEE_CALC").DefaultValue = IIf(CbFeeCalc.Checked = True, "Y", "N")
            End If
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                astid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("AST_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            astid = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgASOServiceTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgASOServiceTypes)
            rgASOServiceTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgASOServiceTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgASOServiceTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "ShowFilter" Then
            rgASOServiceTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgASOServiceTypes)
            rgASOServiceTypes.Rebind()
            TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgASOServiceTypes.AllowFilteringByColumn = False
            rgASOServiceTypes.Rebind()
            TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgASOServiceTypes)
        End If
    End Sub

    Protected Sub rgASOServiceTypes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgASOServiceTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgASOServiceTypes.EditIndexes.Count > 0 Or rgASOServiceTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("ASOEditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("ASODeleteCommandClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkASOServiceType"), LinkButton)
                lnkinsBtn.Text = "Edit ASO Service Code : " + DataBinder.Eval(e.Item.DataItem, "ASO_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If


            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkASOServiceType"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgASOServiceTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rntbSeq As RadNumericTextBox = TryCast(item("DEF_SEQ_NUM").FindControl("rntbSeq"), RadNumericTextBox)
                rntbSeq.Text = "0"
                TryCast(item("DEF_ADVANCE_DRAFT_DAYS").FindControl("rntbDraftDays"), RadNumericTextBox).Text = "0"
                rntbSeq.Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 13
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 14
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgASOServiceTypes.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 13
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 14
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgASOServiceTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgASOServiceTypes.PreRender
        If astid = "" Then
            If rgASOServiceTypes.Items.Count > 0 And rgASOServiceTypes.EditIndexes.Count = 0 And Not rgASOServiceTypes.MasterTableView.IsItemInserted And rgASOServiceTypes.SelectedIndexes.Count = 0 Then
                rgASOServiceTypes.Items(0).Selected = True
                rgASOServiceTypes.SelectedIndexes.Add(0)
                rgASOServiceTypes.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgASOServiceTypes.MasterTableView.FindItemByKeyValue("AST_ID", Convert.ToInt32(astid)) IsNot Nothing Then
                rgASOServiceTypes.MasterTableView.FindItemByKeyValue("AST_ID", Convert.ToInt32(astid)).Selected = True
            End If

        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgASOServiceTypes.AllowFilteringByColumn Then
                TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgASOServiceTypes.AllowFilteringByColumn Then
                TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgASOServiceTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgASOServiceTypes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgASOServiceTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgASOServiceTypes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgASOServiceTypes.ItemInserted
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

    Protected Sub rgASOServiceTypes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgASOServiceTypes.ItemUpdated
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

    Protected Sub edsASOServiceTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsASOServiceTypes.Selecting
        If rgASOServiceTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgASOServiceTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsASOServiceTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsASOServiceTypes.Inserted, edsASOServiceTypes.Updated
        If e.Exception Is Nothing Then
            astid = DirectCast(e.Entity, AdminASOModel.ASO_SERVICE_TYPES).AST_ID
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgASOServiceTypes.MasterTableView.GetColumn("DEF_SEQ_NUM").CurrentFilterValue = "" Then
            rgASOServiceTypes.MasterTableView.GetColumn("DEF_SEQ_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgASOServiceTypes.MasterTableView.GetColumn("ASO_CODE").CurrentFilterValue = "" Then
            rgASOServiceTypes.MasterTableView.GetColumn("ASO_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServiceTypes.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterValue = "" Then
            rgASOServiceTypes.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.GL_ACCOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServiceTypes.MasterTableView.GetColumn("DEF_ADVANCE_DRAFT_DAYS").CurrentFilterValue = "" Then
            rgASOServiceTypes.MasterTableView.GetColumn("DEF_ADVANCE_DRAFT_DAYS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgASOServiceTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgASOServiceTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgASOServiceTypes.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.DESCRIPTION").CurrentFilterValue = "" Then
            rgASOServiceTypes.MasterTableView.GetColumn("INTERFACE_ACCOUNTS.DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
