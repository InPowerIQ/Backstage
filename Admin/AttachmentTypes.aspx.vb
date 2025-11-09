''================================================================================================================================
' Purpose : To add Attachment Types.

' Who             When           What
''--------        -------        -------
''Siddharth       19-Aug-14      Intial

''================================================================================================================================
' Grid used
' 1. rgAttachmentTypes - EntityDataSource - edsAttachmentTypes
''================================================================================================================================
'' Modification History:
''
''   Who              When           What
''  --------        ---------       -------
''Shahithya       06-Oct-2015    Model Name = AdmGeneralModel
''
''  Malathy       02-Nov-2015    show filter, hide filter 
''                               Filter case sensitive changes  
''
''Poorna.K        13-Sep-2016    Add StyleSheeet
''
''
''Sarojini.M      18-Mar-2023    Add App_Stu_Profile_Flag Column in AttachementTypes

''================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data

Partial Class Admin_AttachmentTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim AttachmentTypes As String
    Dim l_AttachmentTypesInserted As String = ""
    Dim l_AttachmentTypesUpdated As String = ""
    Dim l_AttachmentTypesInsertedCount As String = ""
    Dim l_AttachmentTypesUpdatedcount As String = ""
    Dim l_Attachment As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsAttachmentTypes.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub lblAttachmentErrMsg_OnPreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lblAttachmentErrMsg As Label = TryCast(sender, Label)
        If AttachmentTypes <> "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(AttachmentTypes + " - Type already exists")
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgAttachmentTypes.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachmentTypes.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachmentTypes.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachmentTypes.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachmentTypes.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgAttachmentTypes_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAttachmentTypes.ItemCommand
        Dim CbHierarchy As CheckBox = DirectCast(e.Item.FindControl("CbHierarchy"), CheckBox)
        Dim CbSecureFlag As CheckBox = DirectCast(e.Item.FindControl("CbSecureFlag"), CheckBox)
        Dim CbAppStuProfileFlag As CheckBox = DirectCast(e.Item.FindControl("CbAppStuProfileFlag"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsAttachmentTypes.InsertParameters("SHOW_IN_HIERARCHY").DefaultValue = IIf(CbHierarchy.Checked = True, "Y", "N")
            edsAttachmentTypes.InsertParameters("SECURE_FLAG").DefaultValue = IIf(CbSecureFlag.Checked = True, "Y", "N")
            edsAttachmentTypes.InsertParameters("APP_STU_PROFILE_FLAG").DefaultValue = IIf(CbAppStuProfileFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsAttachmentTypes.UpdateParameters("SHOW_IN_HIERARCHY").DefaultValue = IIf(CbHierarchy.Checked = True, "Y", "N")
            edsAttachmentTypes.UpdateParameters("SECURE_FLAG").DefaultValue = IIf(CbSecureFlag.Checked = True, "Y", "N")
            edsAttachmentTypes.UpdateParameters("APP_STU_PROFILE_FLAG").DefaultValue = IIf(CbAppStuProfileFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Attachment = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ATT_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Attachment = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgAttachmentTypes.AllowFilteringByColumn = True
            ClearFilterExpression(rgAttachmentTypes)
            rgAttachmentTypes.Rebind()
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAttachmentTypes.AllowFilteringByColumn = False
            rgAttachmentTypes.Rebind()
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgAttachmentTypes)
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAttachmentTypes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("AttachmentTypeEditColumn").Controls(0), ImageButton)

            ''To hide edit and delete button  while editing
            If rgAttachmentTypes.EditIndexes.Count > 0 Or rgAttachmentTypes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("AttachmentTypeDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Attachment Type: " + DataBinder.Eval(e.Item.DataItem, "ATT_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Attachment Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAttachmentTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ATT_TYP_CODE").FindControl("rtbType"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAttachmentTypes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("ATT_TYP_CODE").FindControl("rtbType"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAttachmentTypes.Inserted
        If e.Exception Is Nothing Then
            l_Attachment = TryCast(e.Entity, AdmGeneralModel.ATTACHMENT_TYPES).ATT_TYP_ID
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAttachmentTypes.Inserting
        Dim l_AttachmentTypesInsert = TryCast(e.Entity, AdmGeneralModel.ATTACHMENT_TYPES)

        If l_AttachmentTypesInsert IsNot Nothing Then

            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim AttachmentTypesInsertedCount As String = "SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                               " attachment_types " & _
                                                              " WHERE " & _
                                                                               " ATT_TYP_CODE = '" & l_AttachmentTypesInsert.ATT_TYP_CODE.Trim.ToUpper & "' "

                cmd = New OracleCommand(AttachmentTypesInsertedCount, con)
                l_AttachmentTypesInsertedCount = cmd.ExecuteScalar()
                If l_AttachmentTypesInsertedCount <> 0 Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAttachmentTypes.Selecting
        If rgAttachmentTypes.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgAttachmentTypes, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAttachmentTypes.Updated
        If e.Exception Is Nothing Then
            l_Attachment = TryCast(e.Entity, AdmGeneralModel.ATTACHMENT_TYPES).ATT_TYP_ID
        End If
    End Sub

    Protected Sub edsAttachmentTypes_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAttachmentTypes.Updating
        Dim l_AttachmentTypesUpdated = TryCast(e.Entity, AdmGeneralModel.ATTACHMENT_TYPES)

        If l_AttachmentTypesUpdated IsNot Nothing Then

            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim AttachmentUpdate As String = "SELECT  " & _
                                                                              " COUNT(*) " & _
                                                              " FROM " & _
                                                                              " attachment_types " & _
                                                              " WHERE " & _
                                                                              " ATT_TYP_CODE = '" & l_AttachmentTypesUpdated.ATT_TYP_CODE.Trim.ToUpper & "' " & _
                                                                              " AND ATT_TYP_ID <> " & l_AttachmentTypesUpdated.ATT_TYP_ID
                cmd = New OracleCommand(AttachmentUpdate, con)
                l_AttachmentTypesUpdatedcount = cmd.ExecuteScalar()
                If l_AttachmentTypesUpdatedcount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

    End Sub

    Protected Sub rgAttachmentTypes_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAttachmentTypes.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        AttachmentTypes = TryCast(dataitem.FindControl("lblType"), Label).Text
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot delete the record - '" + AttachmentTypes + "', since it has dependency.")
            End If
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAttachmentTypes.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        AttachmentTypes = TryCast(edititem.FindControl("rtbType"), RadTextBox).Text.ToUpper
        If l_AttachmentTypesInsertedCount <> 0 Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
        End If
    End Sub

    Protected Sub rgAttachmentTypes_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAttachmentTypes.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        AttachmentTypes = TryCast(edititem.FindControl("rtbType"), RadTextBox).Text.ToUpper
        If l_AttachmentTypesUpdatedcount <> 0 Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
        End If
    End Sub

    Protected Sub rgAttachmentTypes_PreRender(sender As Object, e As System.EventArgs) Handles rgAttachmentTypes.PreRender
        If l_Attachment = "" Then
            If rgAttachmentTypes.MasterTableView.Items.Count <> 0 And rgAttachmentTypes.MasterTableView.IsItemInserted <> True Then
                If rgAttachmentTypes.SelectedIndexes.Count = 0 And rgAttachmentTypes.EditIndexes.Count = 0 Then
                    rgAttachmentTypes.SelectedIndexes.Add(0)
                    rgAttachmentTypes.MasterTableView.Items(0).Selected = True
                    rgAttachmentTypes.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgAttachmentTypes.MasterTableView.FindItemByKeyValue("ATT_TYP_ID", Convert.ToInt32(l_Attachment)) IsNot Nothing Then
                rgAttachmentTypes.MasterTableView.FindItemByKeyValue("ATT_TYP_ID", Convert.ToInt32(l_Attachment)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgAttachmentTypes.AllowFilteringByColumn Then
                TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgAttachmentTypes.AllowFilteringByColumn Then
                TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgAttachmentTypes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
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
