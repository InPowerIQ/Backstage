
'========================================================================
''Purpose : To add Contact Information Types 

''Who             When           What
''--------        -------        ----------------------
''Shahithya       13-Aug-14      Initial   
''
''Shahithya       05-Oct-2015    Model Name = AdmGeneralModel
''
''Malathy         02-Nov-2015    show filter, hide filter 
''                               Filter case sensitive changes   
''
''Poorna.K        13-Sep-2016   Add StyleSheeet
''
'' K.K.PremKumar    30-Nov-2016     Revisit
''=======================================================================
' Grid Used
' 1. rgContactInfoTypes  - EntityDataSource - edsContactInfoTypes
''=======================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Admin_ContactInfoTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim l_ConInfo As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsContactInfoTypes.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub rgContactInfoTypes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgContactInfoTypes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_ConInfo = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("INF_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_ConInfo = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgContactInfoTypes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgContactInfoTypes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgContactInfoTypes.AllowFilteringByColumn = False
            ClearFilterExpression(rgContactInfoTypes)
            rgContactInfoTypes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgContactInfoTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgContactInfoTypes)
            rgContactInfoTypes.Rebind()
          
        ElseIf e.CommandName = "RemoveFilter" Then
            rgContactInfoTypes.AllowFilteringByColumn = False
            rgContactInfoTypes.Rebind()
           
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgContactInfoTypes)
        End If
    End Sub

    Protected Sub rgContactInfoTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgContactInfoTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgContactInfoTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("ContactInfoTypesEdit").Controls(0), ImageButton)

            '' To hide edit and delete button while editing
            If rgContactInfoTypes.EditIndexes.Count > 0 Or rgContactInfoTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("ContactDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Contact Info Type : " + DataBinder.Eval(e.Item.DataItem, "INF_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Contact Info Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgContactInfoTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbConInTyCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgContactInfoTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbConInTyCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    ''To pass the value to tables without space for inserting and updating funtion
    Protected Sub edsContactInfoTypes_CUDFunction(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs)
        Dim l_ContactInfoTypes = TryCast(e.Entity, AdmGeneralModel.CONTACT_INFO_TYPES)
        If l_ContactInfoTypes IsNot Nothing Then
            l_ContactInfoTypes.INF_TYP_CODE = l_ContactInfoTypes.INF_TYP_CODE.Trim
        End If
    End Sub

    Protected Sub rgContactInfoTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgContactInfoTypes.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactInfoTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgContactInfoTypes.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgContactInfoTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgContactInfoTypes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgContactInfoTypes.MasterTableView.GetColumn("INF_TYP_CODE").CurrentFilterValue = "" Then
            rgContactInfoTypes.MasterTableView.GetColumn("INF_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgContactInfoTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgContactInfoTypes.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub edsContactInfoTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsContactInfoTypes.Inserted
        If e.Exception Is Nothing Then
            l_ConInfo = TryCast(e.Entity, AdmGeneralModel.CONTACT_INFO_TYPES).INF_TYP_ID
        End If
    End Sub

    Protected Sub edsContactInfoTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsContactInfoTypes.Selecting
        If rgContactInfoTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgContactInfoTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsContactInfoTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsContactInfoTypes.Updated
        If e.Exception Is Nothing Then
            l_ConInfo = TryCast(e.Entity, AdmGeneralModel.CONTACT_INFO_TYPES).INF_TYP_ID
        End If
    End Sub

    Protected Sub rgContactInfoTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgContactInfoTypes.PreRender
        If l_ConInfo = "" Then
            If rgContactInfoTypes.MasterTableView.Items.Count <> 0 And rgContactInfoTypes.MasterTableView.IsItemInserted <> True Then
                If rgContactInfoTypes.SelectedIndexes.Count = 0 And rgContactInfoTypes.EditIndexes.Count = 0 Then
                    rgContactInfoTypes.SelectedIndexes.Add(0)
                    rgContactInfoTypes.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgContactInfoTypes.MasterTableView.FindItemByKeyValue("INF_TYP_ID", Convert.ToInt32(l_ConInfo)) IsNot Nothing Then
                rgContactInfoTypes.MasterTableView.FindItemByKeyValue("INF_TYP_ID", Convert.ToInt32(l_ConInfo)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgContactInfoTypes.AllowFilteringByColumn Then
                TryCast(rgContactInfoTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgContactInfoTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgContactInfoTypes.AllowFilteringByColumn Then
                TryCast(rgContactInfoTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgContactInfoTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgContactInfoTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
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
