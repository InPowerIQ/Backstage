'=====================================================================================
'' Purpose : To get Admin/ Student Classifications

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            24-sep-2014           Initial
''
'' Shahithya             06-Oct-2015           Model Name = GeneralModel
''
'' Saravanan Thangaraj   02-Nov-2015           implemented Show filter and Filter insensitive Implemented
''
'' Vignesh               12-Sep-2016           Added Stylesheet Link.
'' 
'' Arantxa               20-Dec-2016           Revisit
'====================================================================================
'' Grid Used
'' 1.rgStudClass - EntityDatasource  -  edsStudClass

'====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class StudentClassifications
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_StudClassInsert As String = ""
    Dim l_StudClassInsertCount As String = ""
    Dim Description As String = ""
    Dim l_StudClassUpdate As String = ""
    Dim l_StudClassUpdateCount As String = ""
    Dim StuClsId As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        edsStudClass.ConnectionString = l_connstr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgStudClass_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgStudClass.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                StuClsId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("STU_CLASS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            StuClsId = ""
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgStudClass.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgStudClass.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgStudClass.AllowFilteringByColumn = False
            ClearFilter(rgStudClass)
            rgStudClass.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "ShowFilter" Then
            rgStudClass.AllowFilteringByColumn = True
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgStudClass.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgStudClass.AllowFilteringByColumn = False
            ClearFilter(rgStudClass)
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgStudClass.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgStudClass)
            rgStudClass.Rebind()
            rgStudClass.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgStudClass.Rebind()
        End If
    End Sub

    Protected Sub rgStudClass_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgStudClass.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgStudClass.EditIndexes.Count > 0 Or rgStudClass.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Student Classification : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add Student Classification"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgStudClass.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("DESCRIPTION").FindControl("rtbDescription"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgStudClass.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("DESCRIPTION").FindControl("rtbDescription"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridEditableItem Then
            If e.Item.OwnerTableView.IsItemInserted And e.Item.IsInEditMode Then
                TryCast(TryCast(e.Item, GridEditableItem).FindControl("rntbDispSeq"), RadNumericTextBox).Value = 0
            End If
        End If
    End Sub

    Protected Sub rgStudClass_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgStudClass.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgStudClass_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgStudClass.ItemInserted
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Description = TryCast(editItem.FindControl("rtbDescription"), RadTextBox).Text.ToUpper
        If l_StudClassInsertCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramStudClass.Alert(Description + " - Student Classification already exists")
        End If

    End Sub

    Protected Sub edsStudClass_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStudClass.Inserted
        If e.Exception Is Nothing Then
            StuClsId = DirectCast(e.Entity, GeneralModel.STUDENT_CLASSIFICATIONS).STU_CLASS_ID
        End If
    End Sub

    Protected Sub edsStudClass_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsStudClass.Inserting
        Dim l_StudClassInsert = TryCast(e.Entity, GeneralModel.STUDENT_CLASSIFICATIONS)
        If l_StudClassInsert IsNot Nothing Then
            Try
                con.Open()
                Dim StudClassInsertCount As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " student_classifications " & _
                                                              " WHERE " & _
                                                                               " DESCRIPTION = '" & l_StudClassInsert.DESCRIPTION.Trim.ToUpper & "' " & _
                                                                              "AND CLASS_TYPE = '" & l_StudClassInsert.CLASS_TYPE & "'"
                cmd = New OracleCommand(StudClassInsertCount, con)
                l_StudClassInsertCount = cmd.ExecuteScalar()
                If l_StudClassInsertCount <> "0" Then
                    ramStudClass.Alert("Student Class already existis")
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramStudClass.Alert(ex.Message.Replace("""", "'"))
            Finally
                con.Dispose()
                con.Close()
            End Try
        End If

    End Sub

    Protected Sub rgStudClass_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgStudClass.ItemUpdated
        Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Description = TryCast(editItem.FindControl("rtbDescription"), RadTextBox).Text.ToUpper
        If l_StudClassUpdateCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            ramStudClass.Alert(Description + " - Student Classification already exists")
        End If
    End Sub

    Protected Sub edsStudClass_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsStudClass.Selecting
        If e.DataSource.Where <> String.Empty Then
            If rgStudClass.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgStudClass, e.DataSource.Where).ToUpper
            End If
        End If
    End Sub

    Protected Sub edsStudClass_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsStudClass.Updated
        If e.Exception Is Nothing Then
            StuClsId = DirectCast(e.Entity, GeneralModel.STUDENT_CLASSIFICATIONS).STU_CLASS_ID
        End If
    End Sub

    Protected Sub edsStudClass_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsStudClass.Updating
        Dim l_StudClassUpdate = TryCast(e.Entity, GeneralModel.STUDENT_CLASSIFICATIONS)
        If l_StudClassUpdate IsNot Nothing Then
            l_StudClassUpdate.STU_CLASS_ID = l_StudClassUpdate.STU_CLASS_ID
            Try
                con.Open()
                Dim StudClassUpdateCount As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " student_classifications " & _
                                                              " WHERE " & _
                                                                               " DESCRIPTION = '" & l_StudClassUpdate.DESCRIPTION.Trim.ToUpper & "' " & _
                                                                              "AND CLASS_TYPE = '" & l_StudClassUpdate.CLASS_TYPE & "' " & _
                                                                              "AND STU_CLASS_ID <> " & l_StudClassUpdate.STU_CLASS_ID
                cmd = New OracleCommand(StudClassUpdateCount, con)
                l_StudClassUpdateCount = cmd.ExecuteScalar
                If l_StudClassUpdateCount <> "0" Then
                    ramStudClass.Alert("Student Class already existis")
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramStudClass.Alert(ex.Message.Replace("""", "'"))
                con.Close()
                cmd.Dispose()

            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgStudClass.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgStudClass.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgStudClass.MasterTableView.GetColumn("CLASS_TYPE").CurrentFilterValue = "" Then
            rgStudClass.MasterTableView.GetColumn("CLASS_TYPE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgStudClass.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgStudClass.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub rgStudClass_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgStudClass.PreRender
        If StuClsId = "" Then
            If rgStudClass.MasterTableView.Items.Count <> 0 And rgStudClass.SelectedIndexes.Count = 0 And rgStudClass.EditIndexes.Count = 0 And Not rgStudClass.MasterTableView.IsItemInserted Then
                rgStudClass.SelectedIndexes.Add(0)
                rgStudClass.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgStudClass.MasterTableView.FindItemByKeyValue("STU_CLASS_ID", Convert.ToInt32(StuClsId)) IsNot Nothing Then
                rgStudClass.MasterTableView.FindItemByKeyValue("STU_CLASS_ID", Convert.ToInt32(StuClsId)).Selected = True
            End If
        End If
        If rgStudClass.EditItems.Count <> 0 Then
            rgStudClass.SelectedIndexes.Add(rgStudClass.EditItems.Item(0).ItemIndex)
            rgStudClass.MasterTableView.Items(rgStudClass.EditItems.Item(0).ItemIndex).Selected = True
        End If
        If rgStudClass.AllowFilteringByColumn Then
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgStudClass.AllowFilteringByColumn Then
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgStudClass.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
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
