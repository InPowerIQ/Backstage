
'================================================================================================================================
' Purpose : To add SuperBill Files Formats.

' Who                         When           What
''--------                  -------        -------
'' Yogesh                  06-Mar-15        Intial

'' Yogesh                  11-Sep-15        Add show and hide filter option. 
''
'' Jeyashree               09-Oct-15        Added Page_Unload Event  
''
'' Jaiyanthi               02-Nov-2015      Filter Set to Not Case Sensitive,set Show Filte-Hide Filter 
''
'' Jaiyanthi               13-Nov-2015      While filtering if we click add means, Hide the filter
''
'' Vijaya Vaishnavi.J.M    13-Sep-2016      Add StyleSheet
''================================================================================================================================
' Grid used
' 1. rgSuperBillFiles - EntityDataSource - edsSupBillFiles
' 2. PMModel-to Change-PMAdmin VB.side Only
''================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class SuperbillFiles
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim sbfid As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsSupBillFiles.ConnectionString = l_sqlConnStr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "PMAdminModel")
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgSuperBillFiles.MasterTableView.GetColumn("FORMAT_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSuperBillFiles.MasterTableView.GetColumn("FILE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgSuperBillFiles.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub
    Protected Sub BilClearFilter(ByVal filtergrid As RadGrid)
        For Each BilCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf BilCol Is GridTemplateColumn Then
                Dim BilClumn As GridTemplateColumn = TryCast(BilCol, GridTemplateColumn)
                BilClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub rgSuperBillFiles_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSuperBillFiles.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                sbfid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("SBF_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            sbfid = ""
        End If


        If e.CommandName = "InitInsert" Then
            rgSuperBillFiles.AllowFilteringByColumn = False
            BilClearFilter(rgSuperBillFiles)
            rgSuperBillFiles.MasterTableView.ClearSelectedItems()

        End If



        If e.CommandName = "ShowFilter" Then
            rgSuperBillFiles.AllowFilteringByColumn = True
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSuperBillFiles.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSuperBillFiles.AllowFilteringByColumn = False
            BilClearFilter(rgSuperBillFiles)
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgSuperBillFiles.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            BilClearFilter(rgSuperBillFiles)
            rgSuperBillFiles.Rebind()
            rgSuperBillFiles.AllowFilteringByColumn = True
        End If
    End Sub
    Protected Sub rgSuperBillFiles_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSuperBillFiles.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgSuperBillFiles.EditIndexes.Count > 0 Or rgSuperBillFiles.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("SupBillFileEditCmdClmn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("SupBilFileDelCmdClmn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("lnkBillCmdItmTxt"), LinkButton).Text = "Edit SuperBill File : " + DataBinder.Eval(e.Item.DataItem, "FORMAT_NAME").ToString
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBillShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBillClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBillCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkBillCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBillShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkBillClearFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkBillCmdItmTxt"), LinkButton).OnClientClick = "return false"
                DirectCast(cmditem.FindControl("lnkBillCmdItmTxt"), LinkButton).Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSuperBillFiles.MasterTableView.IsItemInserted Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbFrmtName As RadTextBox = TryCast(editItem("FORMAT_NAME").FindControl("rtbFrmtName"), RadTextBox)
                rtbFrmtName.Focus()
                TryCast(editItem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgSuperBillFiles.MasterTableView.IsItemInserted Then
            Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            Dim rtbFrmtName As RadTextBox = TryCast(editItem("FORMAT_NAME").FindControl("rtbFrmtName"), RadTextBox)
            rtbFrmtName.Focus()
            TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
            TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 5
            TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub rgSuperBillFiles_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgSuperBillFiles.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If

    End Sub

    Protected Sub rgSuperBillFiles_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgSuperBillFiles.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If
    End Sub

    Protected Sub rgSuperBillFiles_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgSuperBillFiles.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message)
            End If
        End If

    End Sub

    Protected Sub edsSupBillFiles_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsSupBillFiles.Selecting
        If rgSuperBillFiles.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_sqlConnStr.GenerateWhereClause(rgSuperBillFiles, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsSupBillFiles_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsSupBillFiles.Inserted, edsSupBillFiles.Updated
        If e.Exception Is Nothing Then
            sbfid = DirectCast(e.Entity, PMAdmin.SUPERBILL_FILES).SBF_ID
        End If
    End Sub

    Protected Sub edsSupBillFiles_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSupBillFiles.Inserting
        Dim l_SuperBillFile = TryCast(e.Entity, PMAdmin.SUPERBILL_FILES)
        If l_SuperBillFile.COMMENTS <> "" Then
            l_SuperBillFile.COMMENTS = l_SuperBillFile.COMMENTS.ToUpper.Trim
        End If
    End Sub

    Protected Sub edsSupBillFiles_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsSupBillFiles.Updating
        Dim l_SuperBillFile = TryCast(e.Entity, PMAdmin.SUPERBILL_FILES)
        If l_SuperBillFile.COMMENTS <> "" Then
            l_SuperBillFile.COMMENTS = l_SuperBillFile.COMMENTS.ToUpper.Trim
        End If
    End Sub

    Protected Sub rgSuperBillFiles_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSuperBillFiles.PreRender
        If sbfid = "" Then
            If rgSuperBillFiles.Items.Count > 0 And rgSuperBillFiles.EditIndexes.Count = 0 And Not rgSuperBillFiles.MasterTableView.IsItemInserted And rgSuperBillFiles.SelectedIndexes.Count = 0 Then
                rgSuperBillFiles.Items(0).Selected = True
                rgSuperBillFiles.SelectedIndexes.Add(0)
                rgSuperBillFiles.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgSuperBillFiles.MasterTableView.FindItemByKeyValue("SBF_ID", Convert.ToInt32(sbfid)) IsNot Nothing Then
                rgSuperBillFiles.MasterTableView.FindItemByKeyValue("SBF_ID", Convert.ToInt32(sbfid)).Selected = True
            End If

        End If

        If rgSuperBillFiles.AllowFilteringByColumn Then
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSuperBillFiles.AllowFilteringByColumn Then
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSuperBillFiles.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkBillClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
