''================================================================================================================================
' Purpose : To add COBRA Letter Types.

' Who                       When           What
''--------                  -------        -------
''Siddharth                 29-Aug-14      Intial
''Shahithya                 05-Oct-2015    Model Name = GeneralModel
''
''Saravanan Thangaraj       02-Nov-2015    implemented Show filter and Filter insensitive Implemented
''Vignesh                   12-Sep-2016    Added Stylesheet Link.
''Abinaya B                 02-Jul-2020    Added two columns (Trdx Name and Calling Type) & added Show All? option inside the grid.
''================================================================================================================================
' Grid used
' 1. rgCobraLetterTypes - EntityDataSurce - edsCobraLetterTypes
' 2. DlCobraletterTypes - EntityDataSource - edsCobraLtrTyp

''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_COBRALetterTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_GridMode As String = ""
    Dim l_Cob_Letter As String
    Dim cbShowAllChk As Boolean = False

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsCobraLetterTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        edsCobraLtrTyp.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        sdsEmpty.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgCobraLetterTypes.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCobraLetterTypes.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCobraLetterTypes.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCobraLetterTypes.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCobraLetterTypes.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgCobraLetterTypes.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgCobraLetterTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCobraLetterTypes.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgCobraLetterTypes.EditIndexes.Count > 0 Or rgCobraLetterTypes.MasterTableView.IsItemInserted Then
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
                linInsBtn.Text = "Edit COBRA Letter Type: " + DataBinder.Eval(e.Item.DataItem, "CBR_LET_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add COBRA Letter Type"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCobraLetterTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CBR_LET_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCobraLetterTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CBR_LET_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsCobraLetterTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCobraLetterTypes.Inserted
        If e.Exception Is Nothing Then
            l_Cob_Letter = TryCast(e.Entity, GeneralModel.COBRA_LETTER_TYPES).CBR_LET_ID
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsCobraLetterTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCobraLetterTypes.Inserting
        Dim l_CobraLetterTypes = TryCast(e.Entity, GeneralModel.COBRA_LETTER_TYPES)
        If l_CobraLetterTypes IsNot Nothing Then
            l_CobraLetterTypes.CBR_LET_CODE = l_CobraLetterTypes.CBR_LET_CODE.Trim
        End If
    End Sub

    Protected Sub rgCobraLetterTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCobraLetterTypes.ItemCommand
        cbShowAllChk = TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowall"), CheckBox).Checked
        l_GridMode = e.CommandName
        If e.CommandName = "PerformInsert" Then
            Dim rtbContactDetails As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbContactDetails"), RadTextBox)
            Dim rtbSignature As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbSignature"), RadTextBox)
            Dim rtbTitle As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbTitle"), RadTextBox)
            Dim rtbCheck As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbCheck"), RadTextBox)
            edsCobraLetterTypes.InsertParameters("CONTACT_DETAILS").DefaultValue = rtbContactDetails.Text
            edsCobraLetterTypes.InsertParameters("SIGNATURE").DefaultValue = rtbSignature.Text
            edsCobraLetterTypes.InsertParameters("TITLE").DefaultValue = rtbTitle.Text
            edsCobraLetterTypes.InsertParameters("CHECK_PAYABLE_TO").DefaultValue = rtbCheck.Text
        ElseIf e.CommandName = "Update" Then
            Dim rtbContactDetails As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbContactDetails"), RadTextBox)
            Dim rtbSignature As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbSignature"), RadTextBox)
            Dim rtbTitle As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbTitle"), RadTextBox)
            Dim rtbCheck As RadTextBox = DirectCast(DlCobraletterTypes.Items(0).FindControl("rtbCheck"), RadTextBox)
            edsCobraLetterTypes.UpdateParameters("CONTACT_DETAILS").DefaultValue = rtbContactDetails.Text
            edsCobraLetterTypes.UpdateParameters("SIGNATURE").DefaultValue = rtbSignature.Text
            edsCobraLetterTypes.UpdateParameters("TITLE").DefaultValue = rtbTitle.Text
            edsCobraLetterTypes.UpdateParameters("CHECK_PAYABLE_TO").DefaultValue = rtbCheck.Text
        End If

        If e.CommandName = "Edit" Then
            edsCobraLtrTyp.WhereParameters(0).DefaultValue = rgCobraLetterTypes.MasterTableView.DataKeyValues(e.Item.ItemIndex)("CBR_LET_ID").ToString
            DlCobraletterTypes.EditItemIndex = 0
            DlCobraletterTypes.DataBind()
        ElseIf e.CommandName = "InitInsert" Then
            DlCobraletterTypes.DataSourceID = sdsEmpty.ID
            DlCobraletterTypes.EditItemIndex = 0
            DlCobraletterTypes.DataBind()
        Else
            DlCobraletterTypes.EditItemIndex = -1
            DlCobraletterTypes.DataSourceID = edsCobraLtrTyp.ID
            DlCobraletterTypes.DataBind()
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgCobraLetterTypes.ClientSettings.Selecting.AllowRowSelect = False
            rgCobraLetterTypes.ClientSettings.EnablePostBackOnRowClick = False

        Else
            rgCobraLetterTypes.ClientSettings.Selecting.AllowRowSelect = True
            rgCobraLetterTypes.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Cob_Letter = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CBR_LET_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Cob_Letter = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgCobraLetterTypes.AllowFilteringByColumn = True
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgCobraLetterTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCobraLetterTypes.AllowFilteringByColumn = False
            ClearFilter(rgCobraLetterTypes)
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgCobraLetterTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgCobraLetterTypes)
            rgCobraLetterTypes.Rebind()
            rgCobraLetterTypes.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgCobraLetterTypes.Rebind()
        End If
    End Sub

    Protected Sub rgCobraLetterTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCobraLetterTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCobraLetterTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCobraLetterTypes.ItemInserted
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

    Protected Sub rgCobraLetterTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCobraLetterTypes.ItemUpdated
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

    Protected Sub edsCobraLetterTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCobraLetterTypes.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgCobraLetterTypes.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgCobraLetterTypes, e.DataSource.Where).ToUpper
            End If
        End If
        If cbShowAllChk = True Then
            e.DataSource.Where += ""
        Else
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += "AND EXISTS(SELECT ete.cbr_let_id FROM enroll_term_events AS ete WHERE ete.cbr_let_id = it.cbr_let_id)"
            Else
                e.DataSource.Where += " EXISTS(SELECT ete.cbr_let_id FROM enroll_term_events AS ete WHERE ete.cbr_let_id = it.cbr_let_id)"
            End If
        End If
    End Sub

    Protected Sub edsCobraLetterTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCobraLetterTypes.Updated
        If e.Exception Is Nothing Then
            l_Cob_Letter = TryCast(e.Entity, GeneralModel.COBRA_LETTER_TYPES).CBR_LET_ID
        End If
    End Sub

    Protected Sub rgCobraLetterTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCobraLetterTypes.PreRender
        TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowall"), CheckBox).Checked = cbShowAllChk
        If l_Cob_Letter = "" Then
            If l_GridMode <> "Edit" Then
                If rgCobraLetterTypes.MasterTableView.Items.Count <> 0 And rgCobraLetterTypes.MasterTableView.IsItemInserted <> True Then
                    If rgCobraLetterTypes.SelectedIndexes.Count = 0 And rgCobraLetterTypes.EditIndexes.Count = 0 Then
                        rgCobraLetterTypes.SelectedIndexes.Add(0)
                        rgCobraLetterTypes.MasterTableView.Items(0).Selected = True
                        rgCobraLetterTypes.Items(0).FireCommandEvent("RowClick", "")
                    End If
                End If
            End If
        Else
            If rgCobraLetterTypes.MasterTableView.FindItemByKeyValue("CBR_LET_ID", Convert.ToInt32(l_Cob_Letter)) IsNot Nothing Then
                rgCobraLetterTypes.MasterTableView.FindItemByKeyValue("CBR_LET_ID", Convert.ToInt32(l_Cob_Letter)).Selected = True
                rgCobraLetterTypes.MasterTableView.FindItemByKeyValue("CBR_LET_ID", Convert.ToInt32(l_Cob_Letter)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgCobraLetterTypes.AllowFilteringByColumn Then
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCobraLetterTypes.AllowFilteringByColumn Then
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCobraLetterTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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
    Protected Sub cbShowall_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs)
        cbShowAllChk = TryCast(sender, CheckBox).Checked
        rgCobraLetterTypes.DataBind()
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub


End Class

