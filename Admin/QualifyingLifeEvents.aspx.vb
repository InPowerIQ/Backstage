''================================================================================================================================
' Purpose : To add Qualifying Life Events

' Who                     When           What
''--------              -------        -------
''Siddharth             25-sep-14        Intial   
''Bala                  16-Sep-15        Added in OnClientKeyPressing for combo box.
''Shahithya             06-Oct-2015      Model Name = GeneralModel
''
''Saravanan Thangaraj   02-Nov-2015     implemented Show filter and Filter insensitive Implemented
''Vignesh               12-Sep-2016     Added Stylesheet Link.
''================================================================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data

Partial Class Admin_QualifyingLifeEvents
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_QualLifeEvntsInsertedCount As String = ""
    Dim l_QualLifeEvntsUpdatedCount As String = ""
    Dim QleCode As String
    Dim ErrMsg As String = ""
    Dim l_QualEvent As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsQualLifeEvnts.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "GeneralModel")
    End Sub

    Protected Sub lblQleErrMsg_OnPreRender(sender As Object, e As System.EventArgs)
        Dim lblQleErrMsg As Label = TryCast(sender, Label)
        If QleCode <> "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(QleCode + " - Qle Code already exists.")
        End If
    End Sub

    Protected Sub rgQualLifeEvnts_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgQualLifeEvnts.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_QualEvent = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("QLE_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_QualEvent = ""
        End If
        If e.CommandName = "ShowFilter" Then
            rgQualLifeEvnts.AllowFilteringByColumn = True
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgQualLifeEvnts.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgQualLifeEvnts.AllowFilteringByColumn = False
            ClearFilter(rgQualLifeEvnts)
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgQualLifeEvnts.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgQualLifeEvnts)
            rgQualLifeEvnts.Rebind()
            rgQualLifeEvnts.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgQualLifeEvnts.Rebind()
        End If
    End Sub

    Protected Sub rgQualLifeEvnts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgQualLifeEvnts.ItemDataBound
       
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgQualLifeEvnts.EditIndexes.Count > 0 Or rgQualLifeEvnts.MasterTableView.IsItemInserted Then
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
                linInsBtn.Text = "Edit Qualifying Life Event : " + DataBinder.Eval(e.Item.DataItem, "QLE_CODE").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Qualifying Life Event"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgQualLifeEvnts.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgQualLifeEvnts.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsQualLifeEvnts_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsQualLifeEvnts.Inserted
        If e.Exception Is Nothing Then
            l_QualEvent = TryCast(e.Entity, GeneralModel.QUALIFYING_LIFE_EVENTS).QLE_ID
        End If
    End Sub

    Protected Sub edsQualLifeEvnts_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsQualLifeEvnts.Inserting
        Dim l_QualLifeEvntsInsert = TryCast(e.Entity, GeneralModel.QUALIFYING_LIFE_EVENTS)

        If l_QualLifeEvntsInsert IsNot Nothing Then

            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim QualLifeEvntsInsertedCount As String = "SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                               " qualifying_life_events " & _
                                                              " WHERE " & _
                                                                               " QLE_CODE = '" & l_QualLifeEvntsInsert.QLE_CODE.Trim.ToUpper & "' "

                cmd = New OracleCommand(QualLifeEvntsInsertedCount, con)
                l_QualLifeEvntsInsertedCount = cmd.ExecuteScalar()
                If l_QualLifeEvntsInsertedCount <> 0 Then
                    ErrMsg = "Qualifying Life Events already exists."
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

    Protected Sub edsQualLifeEvnts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsQualLifeEvnts.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgQualLifeEvnts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgQualLifeEvnts, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub edsQualLifeEvnts_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsQualLifeEvnts.Updated
        If e.Exception Is Nothing Then
            l_QualEvent = TryCast(e.Entity, GeneralModel.QUALIFYING_LIFE_EVENTS).QLE_ID
        End If
    End Sub

    Protected Sub edsQualLifeEvnts_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsQualLifeEvnts.Updating
        Dim l_QualLifeEventsUpdate = TryCast(e.Entity, GeneralModel.QUALIFYING_LIFE_EVENTS)
        Dim QLE_ID As String = ""

        If l_QualLifeEventsUpdate IsNot Nothing Then
            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            Try
                con.Open()
                Dim QualLifeEvntsUpdatedCount As String = "SELECT  " & _
                                                                              " COUNT(*) " & _
                                                              " FROM " & _
                                                                              " qualifying_life_events " & _
                                                             " WHERE " & _
                                                                              " QLE_CODE = '" & l_QualLifeEventsUpdate.QLE_CODE.Trim.ToUpper & "' " & _
                                                                              " AND QLE_ID <> " & l_QualLifeEventsUpdate.QLE_ID
                cmd = New OracleCommand(QualLifeEvntsUpdatedCount, con)
                l_QualLifeEvntsUpdatedCount = cmd.ExecuteScalar()
                If l_QualLifeEvntsUpdatedCount <> 0 Then
                    ErrMsg = "Qualifying Life Events already exists."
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

    Protected Sub rgQualLifeEvnts_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgQualLifeEvnts.ItemDeleted
        Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
        QleCode = TryCast(dataitem.FindControl("lblQleCode"), Label).Text
        If Not e.Exception Is Nothing Then
            If e.Exception.InnerException.Message.Contains("ORA-02292") Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert("Cannot delete the record - '" + QleCode + "', since it has dependency.")
            End If
        End If
    End Sub

    Protected Sub rgQualLifeEvnts_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgQualLifeEvnts.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        QleCode = TryCast(edititem.FindControl("rtbQleCode"), RadTextBox).Text.ToUpper
        If l_QualLifeEvntsInsertedCount <> 0 Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
        End If
    End Sub

    Protected Sub rgQualLifeEvnts_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgQualLifeEvnts.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        QleCode = TryCast(edititem.FindControl("rtbQleCode"), RadTextBox).Text.ToUpper
        If l_QualLifeEvntsUpdatedCount <> 0 Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        rgQualLifeEvnts.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgQualLifeEvnts.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgQualLifeEvnts.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgQualLifeEvnts.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgQualLifeEvnts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgQualLifeEvnts.PreRender
        If l_QualEvent = "" Then
            If rgQualLifeEvnts.MasterTableView.Items.Count <> 0 And rgQualLifeEvnts.MasterTableView.IsItemInserted <> True Then
                If rgQualLifeEvnts.SelectedIndexes.Count = 0 And rgQualLifeEvnts.EditIndexes.Count = 0 Then
                    rgQualLifeEvnts.SelectedIndexes.Add(0)
                    rgQualLifeEvnts.MasterTableView.Items(0).Selected = True
                    rgQualLifeEvnts.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgQualLifeEvnts.MasterTableView.FindItemByKeyValue("QLE_ID", Convert.ToInt32(l_QualEvent)) IsNot Nothing Then
                rgQualLifeEvnts.MasterTableView.FindItemByKeyValue("QLE_ID", Convert.ToInt32(l_QualEvent)).Selected = True
            End If
        End If

        If rgQualLifeEvnts.AllowFilteringByColumn Then
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgQualLifeEvnts.AllowFilteringByColumn Then
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgQualLifeEvnts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
