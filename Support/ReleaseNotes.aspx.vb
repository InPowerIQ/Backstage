'========================================================================
' Purpose : Release notes
''=======================================================================
''=======================================================================
'    Who             When           What
''  --------        ------        ----------------------
''   Jeyashree       20-Oct-15      Initial 
''   Yogesh          02-Nov-15      Fixed the upper and lower case in filter, adjust the show filter alignment, added page_unload 
''   Ramsekar.K      08-Dec-15      Order By to Column RELEASE_DATE. Restrict enterkey, ToolTip and Alignment Issue Fixed. Fix the Validation message for Attachment.
''   Prem Kumar k.k        13-May-16      Change Date Format and add please select release date
''   Divya Priya      12-Sep-16        To Add Style Sheet
''  Prem Kumar K.K.   15-Dec-16     To Changed ucAttachment to ucClientAttachment
''  ======================================================================
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data.OracleClient

Partial Class Support_ReleaseNotes
    Inherits System.Web.UI.Page
    Dim l_connString As New ConnString
    Dim ReleaseNote As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsReleaseNotes.ConnectionString = l_connString.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "SupportModel")
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
    End Sub

    'Protected Sub btnAttachment_Click(sender As Object, e As System.EventArgs) Handles btnAttachment.Click
    '    TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True

    '    Dim selectedItem As String = rgReleaseNotes.MasterTableView.FindItemByKeyValue("RELEASE_NOTE_ID", Convert.ToInt32(TryCast(ucClientAttachments.FindControl("hfReleaseNotId"), HiddenField).Value)).ItemIndex
    '    Dim windowTit As String = String.Format("Attachments - Release Date: {0} / Description: {1} ", Format(rgReleaseNotes.MasterTableView.DataKeyValues(selectedItem)("RELEASE_DATE"), "MM-dd-yyyy"), rgReleaseNotes.MasterTableView.DataKeyValues(selectedItem)("DESCRIPTION"))
    '    TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Title = windowTit
    'End Sub

    Protected Sub rgReleaseNotes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReleaseNotes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ReleaseNote = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RELEASE_NOTE_ID").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            ReleaseNote = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgReleaseNotes.AllowFilteringByColumn = True
            ClearFilterExpression(rgReleaseNotes)
            rgReleaseNotes.Rebind()
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgReleaseNotes.AllowFilteringByColumn = False
            rgReleaseNotes.Rebind()
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgReleaseNotes)
        End If

        If e.CommandName = "InitInsert" Then
            rgReleaseNotes.AllowFilteringByColumn = False
            ClearFilterExpression(rgReleaseNotes)
            rgReleaseNotes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then

            Dim cbCorporateFlag As CheckBox = TryCast(e.Item.FindControl("cbCorporateFlag"), CheckBox)
            Dim cbADSFlag As CheckBox = TryCast(e.Item.FindControl("cbADSFlag"), CheckBox)
            Dim cbEMRFlag As CheckBox = TryCast(e.Item.FindControl("cbEMRFlag"), CheckBox)
            Dim cbCounselFlag As CheckBox = TryCast(e.Item.FindControl("cbCounselFlag"), CheckBox)
            Dim cbConfidentialFlag As CheckBox = TryCast(e.Item.FindControl("cbConfidentialFlag"), CheckBox)

            edsReleaseNotes.InsertParameters("CORPORATE_FLAG").DefaultValue = IIf(cbCorporateFlag.Checked, "Y", "N")
            edsReleaseNotes.InsertParameters("ADS_FLAG").DefaultValue = IIf(cbADSFlag.Checked, "Y", "N")
            edsReleaseNotes.InsertParameters("EMR_FLAG").DefaultValue = IIf(cbEMRFlag.Checked, "Y", "N")
            edsReleaseNotes.InsertParameters("COUNSEL_FLAG").DefaultValue = IIf(cbCounselFlag.Checked, "Y", "N")
            edsReleaseNotes.InsertParameters("CONFIDENTIAL_FLAG").DefaultValue = IIf(cbConfidentialFlag.Checked, "Y", "N")

            edsReleaseNotes.UpdateParameters("CORPORATE_FLAG").DefaultValue = IIf(cbCorporateFlag.Checked, "Y", "N")
            edsReleaseNotes.UpdateParameters("ADS_FLAG").DefaultValue = IIf(cbADSFlag.Checked, "Y", "N")
            edsReleaseNotes.UpdateParameters("EMR_FLAG").DefaultValue = IIf(cbEMRFlag.Checked, "Y", "N")
            edsReleaseNotes.UpdateParameters("COUNSEL_FLAG").DefaultValue = IIf(cbCounselFlag.Checked, "Y", "N")
            edsReleaseNotes.UpdateParameters("CONFIDENTIAL_FLAG").DefaultValue = IIf(cbConfidentialFlag.Checked, "Y", "N")

        End If
    End Sub

    Protected Sub rgReleaseNotes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgReleaseNotes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            ''Added new image button while select image the row to be selected
            Dim imgBtnAttach As ImageButton = DirectCast(dataItem.FindControl("imgbtnAttach"), ImageButton)
            imgBtnAttach.OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this,'{0}');", e.Item.ItemIndex)

           
            Dim cmdItem As GridCommandItem = DirectCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If rgReleaseNotes.EditIndexes.Count > 0 Or rgReleaseNotes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommand").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteCommand").Controls(0), ImageButton).Visible = False
                    DirectCast(dataItem.FindControl("imgbtnAttach"), ImageButton).Visible = False
                End If
            End If

            '' Displaying edited role
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton).Text = "Edit Release Note : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(dataItem.FindControl("imgbtnAttach"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddfillindocs"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgReleaseNotes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rdpReleaseDate As RadDatePicker = TryCast(edititem("RELEASE_DATE").FindControl("rdpReleaseDate"), RadDatePicker)
                rdpReleaseDate.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgReleaseNotes.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rdpReleaseDate As RadDatePicker = TryCast(edititem("RELEASE_DATE").FindControl("rdpReleaseDate"), RadDatePicker)
                rdpReleaseDate.Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 9
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 10
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgReleaseNotes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgReleaseNotes.ItemDeleted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
        End If
    End Sub

    Protected Sub rgReleaseNotes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgReleaseNotes.ItemInserted
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
        End If
    End Sub

    Protected Sub rgReleaseNotes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgReleaseNotes.ItemUpdated
        If Not e.Exception Is Nothing Then
            e.ExceptionHandled = True
            RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
        End If
    End Sub

    Protected Sub rgReleaseNotes_PreRender(sender As Object, e As System.EventArgs) Handles rgReleaseNotes.PreRender
        If ReleaseNote = "" Then
            If rgReleaseNotes.MasterTableView.Items.Count <> 0 And rgReleaseNotes.SelectedIndexes.Count = 0 And rgReleaseNotes.EditIndexes.Count = 0 And Not rgReleaseNotes.MasterTableView.IsItemInserted Then
                rgReleaseNotes.SelectedIndexes.Add(0)
                rgReleaseNotes.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgReleaseNotes.MasterTableView.FindItemByKeyValue("RELEASE_NOTE_ID", Convert.ToInt32(ReleaseNote)) IsNot Nothing Then
                rgReleaseNotes.MasterTableView.FindItemByKeyValue("RELEASE_NOTE_ID", Convert.ToInt32(ReleaseNote)).Selected = True
            End If
        End If

        If rgReleaseNotes.EditIndexes.Count = 1 Or rgReleaseNotes.MasterTableView.IsItemInserted Then
            rgReleaseNotes.ClientSettings.Selecting.AllowRowSelect = False
            rgReleaseNotes.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgReleaseNotes.ClientSettings.Selecting.AllowRowSelect = True
            rgReleaseNotes.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgReleaseNotes.AllowFilteringByColumn Then
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgReleaseNotes.AllowFilteringByColumn Then
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReleaseNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender

        If rgReleaseNotes.MasterTableView.GetColumn("RELEASE_DATE").CurrentFilterValue = "" Then
            rgReleaseNotes.MasterTableView.GetColumn("RELEASE_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReleaseNotes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgReleaseNotes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReleaseNotes.MasterTableView.GetColumn("LONG_DESCRIPTION").CurrentFilterValue = "" Then
            rgReleaseNotes.MasterTableView.GetColumn("LONG_DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsReleaseNotes_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReleaseNotes.Selecting
        If rgReleaseNotes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connString.GenerateWhereClause(rgReleaseNotes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Support_ReleaseNotes_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
