'=====================================================================================
'' Purpose : Setup DSM-5 Codes

''   Who                    When                What  
'' ----------            -----------           -------
'' Vigneshwari            05- Jun-2015          Initial
''
'' Jaiyanthi             11-Sep-2015            Set show Filter and Hide Filter
'' Saravanan Thangaraj   02-Oct-2015            Changed the Entity Model 'PMModel' as  'PMAdminModel'
''
'' Prasanna              09-Oct-2015            Added Page_Unload Event  
''
'' Jaiyanthi              02-Nov-2015            Filter Set to Not Case Sensitive,Show Filte-Hide Filter Width changed.
''
'' Jaiyanthi            13-Nov-2015             While filtering if we click add means, Hide the filter
''
''Vijaya Vaishnavi.J.M   13-Sep-2016            Add StyleSheet
''
'' Vignesh Babu.S.S     29-Dec-2016             To add F8 option in "rgCounDSM5" RadGrid
''                                              To select row before delete in "rgCounDSM5_OnCommand" client side                                                
'====================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class PM_CounDSM5
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim DSMKey As String


    '' Modified By Vignesh Babu.S.S on 12-29-2016 To call RedirectToWelcomeScreen function 
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        '' If session is time out, Redirect to WelcomeScreen.aspx
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        edsCounDSM5.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
    End Sub

    Protected Sub rgCounDSM5_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCounDSM5.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                DSMKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("COUN_DSM5_ID").ToString
            End If
        End If


        If e.CommandName = "InitInsert" Then
            rgCounDSM5.AllowFilteringByColumn = False
            ClearFilterExpression(rgCounDSM5)
            rgCounDSM5.MasterTableView.ClearSelectedItems()

        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            DSMKey = ""
        End If
        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgCounDSM5.ClientSettings.Selecting.AllowRowSelect = False
            rgCounDSM5.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgCounDSM5.ClientSettings.Selecting.AllowRowSelect = True
        End If
        Dim cmdItem As GridCommandItem = DirectCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If e.CommandName = "ShowFilter" Then
            rgCounDSM5.AllowFilteringByColumn = True
            ClearFilterExpression(rgCounDSM5)
            rgCounDSM5.Rebind()
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgCounDSM5.AllowFilteringByColumn = False
            rgCounDSM5.Rebind()
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgCounDSM5)
        End If
    End Sub

    Protected Sub rgCounDSM5_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgCounDSM5.ItemDataBound

        '' Added By Vignesh Babu.S.S on 12-30-2016 
        '' To Hide Delete Column while inserting
        If rgCounDSM5.MasterTableView.IsItemInserted Then
            If TypeOf e.Item Is GridDataItem Then
                Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("column").Controls(0), ImageButton).Visible = False
                End If
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)


            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkDSM5"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkDSM5"), LinkButton).Style.Add("Cursor", "default")
            End If


            '' Visible Edit column only in edit mode

            If e.Item.IsInEditMode Then

                rgCounDSM5.MasterTableView.GetColumn("DSMEditCmdClm").Visible = True
            Else
                rgCounDSM5.MasterTableView.GetColumn("DSMEditCmdClm").Visible = False

            End If

            If rgCounDSM5.EditIndexes.Count > 0 Or rgCounDSM5.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    Dim imgEdit As ImageButton = TryCast(dataitem("DSMEditCmdClm").Controls(0), ImageButton)
                    imgEdit.Visible = False
                End If
            End If


            If TypeOf e.Item Is GridDataItem Then

                If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCounDSM5.MasterTableView.IsItemInserted Then
                    Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                    Dim rtbICD9 As RadTextBox = TryCast(edititem("ICD9").FindControl("rtbICD9"), RadTextBox)
                    rtbICD9.Focus()
                    TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                    TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

                End If
            End If

        End If
    End Sub

    Protected Sub rgCounDSM5_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCounDSM5.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)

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

    Protected Sub rgCounDSM5_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCounDSM5.ItemDeleted

        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    '' Modified By Vignesh Babu.S.S on 12-29-2016 To Add conditional statement
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgCounDSM5.MasterTableView.GetColumn("ICD9").CurrentFilterValue = "" Then
            rgCounDSM5.MasterTableView.GetColumn("ICD9").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCounDSM5.MasterTableView.GetColumn("ICD10").CurrentFilterValue = "" Then
            rgCounDSM5.MasterTableView.GetColumn("ICD10").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgCounDSM5.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgCounDSM5.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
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

    Protected Sub rgCounDSM5_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgCounDSM5.PreRender
        If DSMKey = "" Then
            If rgCounDSM5.Items.Count > 0 And rgCounDSM5.EditIndexes.Count = 0 And Not rgCounDSM5.MasterTableView.IsItemInserted And rgCounDSM5.SelectedIndexes.Count = 0 Then
                rgCounDSM5.Items(0).Selected = True
                rgCounDSM5.SelectedIndexes.Add(0)
                rgCounDSM5.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgCounDSM5.MasterTableView.FindItemByKeyValue("COUN_DSM5_ID", Convert.ToInt32(DSMKey)) IsNot Nothing Then
                rgCounDSM5.MasterTableView.FindItemByKeyValue("COUN_DSM5_ID", Convert.ToInt32(DSMKey)).Selected = True
            End If
        End If
        If rgCounDSM5.AllowFilteringByColumn Then
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgCounDSM5.AllowFilteringByColumn Then
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgCounDSM5.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub edsCounDSM5_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCounDSM5.Inserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True

            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If

        Else
            DSMKey = DirectCast(e.Entity, PMAdmin.COUNSELING_DSM5_CODES).COUN_DSM5_ID

        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub edsCounDSM5_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCounDSM5.Selecting
        If rgCounDSM5.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgCounDSM5, e.DataSource.Where).ToUpper
        End If
    End Sub

    '' Added By Vignesh Babu.S.S on 12-29-2016
    Protected Sub rbGetRecord_Click(sender As Object, e As System.EventArgs) Handles rbGetRecord.Click
        If rgCounDSM5.MasterTableView.GetItems(GridItemType.FilteringItem).Length >= 1 Then
            For Each item As GridFilteringItem In rgCounDSM5.MasterTableView.GetItems(GridItemType.FilteringItem)
                item.FireCommandEvent("Filter", New Pair("", ""))
            Next
        End If
    End Sub

End Class
