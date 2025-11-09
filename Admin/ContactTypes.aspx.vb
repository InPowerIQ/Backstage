''================================================================================================================================
' Purpose : To add Contact Types.

' Who             When           What
''--------        -------        -------
''Siddharth       13-Aug-14      Intial
''
''Shahithya       05-Oct-2015    Model Name = AdmGeneralModel
''
''  Malathy       02-Nov-2015   show filter, hide filter 
''                              Filter case sensitive changes   
''
'' Poorna.K       13-Sep-2016    Add StyleSheet
''
'' K.K.PremKumar    30-nov-2016  Revisit 
''================================================================================================================================
' Grid used
' 1. rgContactTypes - EntityDataSource - edsContactTypes

''================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ContactTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ConType As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsContactTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgContactTypes.MasterTableView.GetColumn("CON_TYP_CODE").CurrentFilterValue = "" Then
            rgContactTypes.MasterTableView.GetColumn("CON_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgContactTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgContactTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgContactTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContactTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ConType = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CON_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ConType = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgContactTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgContactTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgContactTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgContactTypes)
            rgContactTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgContactTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgContactTypes)
            rgContactTypes.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgContactTypes.AllowFilteringByColumn = False
            rgContactTypes.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgContactTypes)
        End If
    End Sub

    Protected Sub rgContactTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgContactTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgContactTypes.EditIndexes.Count > 0 Or rgContactTypes.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ContactTypeEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("ContactTypeDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Contact Type: " + DataBinder.Eval(e.Item.DataItem, "CON_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Contact Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgContactTypes.MasterTableView.IsItemInserted Then     '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CON_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgContactTypes.MasterTableView.IsItemInserted Then     '' Updated
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CON_TYP_CODE").FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsContactTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_ContactTypes = TryCast(e.Entity, AdmGeneralModel.CONTACT_TYPES)
        If l_ContactTypes IsNot Nothing Then
            l_ContactTypes.CON_TYP_CODE = l_ContactTypes.CON_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgContactTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgContactTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgContactTypes.ItemInserted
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

    Protected Sub rgContactTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgContactTypes.ItemUpdated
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

    Protected Sub edsContactTypes_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsContactTypes.Inserted
        If e.Exception Is Nothing Then
            l_ConType = TryCast(e.Entity, AdmGeneralModel.CONTACT_TYPES).CON_TYP_ID
        End If
    End Sub

    Protected Sub edsContactTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsContactTypes.Selecting
        If rgContactTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgContactTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsContactTypes_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsContactTypes.Updated
        If e.Exception Is Nothing Then
            l_ConType = TryCast(e.Entity, AdmGeneralModel.CONTACT_TYPES).CON_TYP_ID
        End If
    End Sub

    Protected Sub rgContactTypes_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgContactTypes.PreRender
        If l_ConType = "" Then
            If rgContactTypes.MasterTableView.Items.Count <> 0 And rgContactTypes.MasterTableView.IsItemInserted <> True Then
                If rgContactTypes.SelectedIndexes.Count = 0 And rgContactTypes.EditIndexes.Count = 0 Then
                    rgContactTypes.SelectedIndexes.Add(0)
                    rgContactTypes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgContactTypes.MasterTableView.FindItemByKeyValue("CON_TYP_ID", Convert.ToInt32(l_ConType)) IsNot Nothing Then
                rgContactTypes.MasterTableView.FindItemByKeyValue("CON_TYP_ID", Convert.ToInt32(l_ConType)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgContactTypes.AllowFilteringByColumn Then
                TryCast(rgContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgContactTypes.AllowFilteringByColumn Then
                TryCast(rgContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgContactTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

