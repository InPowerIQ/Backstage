'========================================================================================================================
'' Purpose : To get Admin/Group Customer Service Call Types

''  Who              When                What  
''----------        -----------         -------
'' Siddharth        17-Sep-2014         Initial
''
'' Shahithya        05-Oct-2015         Model Name = AdmGeneralModel
''
''  Malathy         02-Nov-2015         show filter, hide filter 
''                                      Filter case sensitive changes  
''
''Poorna.K          13-Sep-2016         Add StyleSheeet
'========================================================================================================================
' Grid used
' 1. rgGrpCusService - EntityDataSource - edsCusServiceCallType, edsOrgUsers

'========================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_GrpCustServicesCallTypes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim GrpCusServiceTypeCode As String
    Dim l_GrpCusServiceInsertedcount As String = ""
    Dim l_GrpCusServiceUpdatedCount As String = ""
    Dim ErrMsg As String = ""
    Dim l_GrpCustService As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsCusServiceCallType.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
        edsOrgUsers.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "AdmGeneralModel")
    End Sub

    Protected Sub lblTypeCodeErrMsg_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lblTypeCodeErrMsg As Label = TryCast(sender, Label)
        If GrpCusServiceTypeCode <> "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(GrpCusServiceTypeCode + " - Type Code already exists")
        End If
    End Sub

    Protected Sub rgGrpCusService_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGrpCusService.ItemCommand
        Dim cbResolutionFlag As CheckBox = DirectCast(e.Item.FindControl("cbResolutionFlag"), CheckBox)
        If e.CommandName = "PerformInsert" Then
            edsCusServiceCallType.InsertParameters("NEEDS_RESOLUTION_FLAG").DefaultValue = IIf(cbResolutionFlag.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsCusServiceCallType.UpdateParameters("NEEDS_RESOLUTION_FLAG").DefaultValue = IIf(cbResolutionFlag.Checked = True, "Y", "N")
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_GrpCustService = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CST_CALL_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_GrpCustService = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgGrpCusService.AllowFilteringByColumn = True
            ClearFilterExpression(rgGrpCusService)
            rgGrpCusService.Rebind()
            TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGrpCusService.AllowFilteringByColumn = False
            rgGrpCusService.Rebind()
            TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGrpCusService)
        End If
    End Sub

    Protected Sub rgGrpCusService_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgGrpCusService.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("GrpCusServiceEditColumn").Controls(0), ImageButton)

            ''To hide edit and delete button  while editing
            If rgGrpCusService.EditIndexes.Count > 0 Or rgGrpCusService.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("GrpCusServiceDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit Group Customer Service Call Type: " + DataBinder.Eval(e.Item.DataItem, "CST_CALL_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Add Group Customer Service Call Type"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmditem.FindControl("lnkImgShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkImgClearFilter"), LinkButton).Visible = False

            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGrpCusService.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_CALL_TYP_CODE").FindControl("rtbTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGrpCusService.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_CALL_TYP_CODE").FindControl("rtbTypeCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsCusServiceCallType_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCusServiceCallType.Inserted
        If e.Exception Is Nothing Then
            l_GrpCustService = TryCast(e.Entity, AdmGeneralModel.CUST_SERVICE_CALL_TYPES).CST_CALL_TYP_ID
        End If
    End Sub

    Protected Sub edsCusServiceCallType_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCusServiceCallType.Inserting

        Dim l_GrpCusServiceInsert = TryCast(e.Entity, AdmGeneralModel.CUST_SERVICE_CALL_TYPES)
        If l_GrpCusServiceInsert IsNot Nothing Then

            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim GrpCusServiceInsertedcount As String = "SELECT  " & _
                                                                             " COUNT(*) " & _
                                                             " FROM " & _
                                                                             " cust_service_call_types " & _
                                                            " WHERE " & _
                                                                             " CST_CALL_TYP_CODE =  '" & l_GrpCusServiceInsert.CST_CALL_TYP_CODE.Trim.ToUpper & "' " & _
                                                                              " AND CS_TYPE = 'GROUP'" & " "

                cmd = New OracleCommand(GrpCusServiceInsertedcount, con)
                l_GrpCusServiceInsertedcount = cmd.ExecuteScalar()
                If l_GrpCusServiceInsertedcount <> 0 Then
                    ErrMsg = "Customer Service Call Types already exists."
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

    Protected Sub edsCusServiceCallType_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsCusServiceCallType.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "

            If rgGrpCusService.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgGrpCusService, e.DataSource.Where).ToUpper
            End If

        End If
        e.DataSource.Where += " it.cs_type = 'GROUP' "
    End Sub

    Protected Sub edsCusServiceCallType_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCusServiceCallType.Updated
        If e.Exception Is Nothing Then
            l_GrpCustService = TryCast(e.Entity, AdmGeneralModel.CUST_SERVICE_CALL_TYPES).CST_CALL_TYP_ID
        End If
    End Sub

    Protected Sub edsCusServiceCallType_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCusServiceCallType.Updating
        Dim l_GrpCusServiceUpdate = TryCast(e.Entity, AdmGeneralModel.CUST_SERVICE_CALL_TYPES)

        If l_GrpCusServiceUpdate IsNot Nothing Then
            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim GrpCusServiceUpdate As String = "SELECT  " & _
                                                                              " COUNT(*) " & _
                                                              " FROM " & _
                                                                              " cust_service_call_types " & _
                                                              " WHERE " & _
                                                                              " CST_CALL_TYP_CODE = '" & l_GrpCusServiceUpdate.CST_CALL_TYP_CODE.Trim.ToUpper & "' " & _
                                                                              " AND CST_CALL_TYP_ID <> " & l_GrpCusServiceUpdate.CST_CALL_TYP_ID
                cmd = New OracleCommand(GrpCusServiceUpdate, con)
                l_GrpCusServiceUpdatedCount = cmd.ExecuteScalar()
                If l_GrpCusServiceUpdatedCount <> "0" Then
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

    Protected Sub rgGrpCusService_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgGrpCusService.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        GrpCusServiceTypeCode = TryCast(dataitem.FindControl("lblTypeCode"), Label).Text
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot delete the record - '" + GrpCusServiceTypeCode + "', since it has dependency.")
            End If
        End If
    End Sub

    Protected Sub rgGrpCusService_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgGrpCusService.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        GrpCusServiceTypeCode = TryCast(edititem.FindControl("rtbTypeCode"), RadTextBox).Text.ToUpper
        If l_GrpCusServiceInsertedcount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
        End If
    End Sub

    Protected Sub rgGrpCusService_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgGrpCusService.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        GrpCusServiceTypeCode = TryCast(edititem.FindControl("rtbTypeCode"), RadTextBox).Text.ToUpper
        If l_GrpCusServiceUpdatedCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgGrpCusService.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgGrpCusService.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgGrpCusService.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgGrpCusService.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgGrpCusService_PreRender(sender As Object, e As System.EventArgs) Handles rgGrpCusService.PreRender
        If l_GrpCustService = "" Then
            If rgGrpCusService.MasterTableView.Items.Count <> 0 And rgGrpCusService.MasterTableView.IsItemInserted <> True Then
                If rgGrpCusService.SelectedIndexes.Count = 0 And rgGrpCusService.EditIndexes.Count = 0 Then
                    rgGrpCusService.SelectedIndexes.Add(0)
                    rgGrpCusService.MasterTableView.Items(0).Selected = True
                    rgGrpCusService.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgGrpCusService.MasterTableView.FindItemByKeyValue("CST_CALL_TYP_ID", Convert.ToInt32(l_GrpCustService)) IsNot Nothing Then
                rgGrpCusService.MasterTableView.FindItemByKeyValue("CST_CALL_TYP_ID", Convert.ToInt32(l_GrpCustService)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgGrpCusService.AllowFilteringByColumn Then
                TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgGrpCusService.AllowFilteringByColumn Then
                TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgGrpCusService.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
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
