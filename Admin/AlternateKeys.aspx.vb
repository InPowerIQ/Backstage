'=====================================================================================
'' Purpose : To get Admin/Alternate Keys

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            02-sep-2014           Initial
''
''  Shahithya            05-Oct-2015           Model Name = GeneralModel
''
''  Saravanan Thangaraj  02-Nov-2015           Filter insensitive Implemented
''
''  Vignesh              12-Sep-2016           Added Stylesheet Link.
'=====================================================================================
'' Grid Used
'' 1.rgObjectType     -  EntityDataSource  - edsObjectType
'' 2.rgAlternatekey   -  EntityDataSource  - edsAltkeys
'' 3.rgKeyvalues      -  EntityDataSource  - edsKeyvalue
''
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Admin_Alternate_Keys
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_objectTypeInsert As String = ""
    Dim l_objectTypeInsertCount As String = ""
    Dim l_objectTypeUpdate As String = ""
    Dim l_objectTypeUpdateCount As String = ""
    Dim ObjectType As String = ""
    Dim AltkeyName As String = ""
    Dim l_AlternateInsertcount As String = ""
    Dim l_AlternateUpdaetcount As String = ""
    Dim l_KeyvalueInsertcount As String = ""
    Dim l_KeyvalueUpdatecount As String = ""
    Dim keyValue As String = ""
    Dim ObjTypKeyValue As String = ""
    Dim AltKeyvalue As String = ""
    Dim EditKeyValue As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsObjectType.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        edsAltkeys.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        edsKeyvalue.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "GeneralModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        hfObjEditValue.Value = ""
        hfKeyValueEdit.Value = ""
    End Sub

    Protected Sub rgObjectType_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgObjectType.ItemCommand


        If e.CommandName = "RowClick" Then
            rgAlternatekey.Rebind()

        End If


        If e.CommandName = "ShowFilter" Then
            rgObjectType.AllowFilteringByColumn = True
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgObjectType.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgObjectType.AllowFilteringByColumn = False
            AltKeysClearFilter(rgObjectType)
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgObjectType.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AltKeysClearFilter(rgObjectType)
            rgObjectType.Rebind()
            rgObjectType.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgObjectType.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                ObjTypKeyValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OBJ_TYP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            ObjTypKeyValue = ""
        End If
    End Sub

    Protected Sub rgObjectType_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgObjectType.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgObjectType.EditIndexes.Count > 0 Or rgObjectType.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkObjTypShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkObjTypClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Edit Object Type : " + DataBinder.Eval(e.Item.DataItem, "OBJ_TYP_CODE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")

            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkObjTypShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkObjTypClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Add Object Type"
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgObjectType.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("OBJ_TYP_CODE").FindControl("rtbObjectType"), RadTextBox).Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgObjectType.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("OBJ_TYP_CODE").FindControl("rtbObjectType"), RadTextBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
    End Sub

    Protected Sub AltKeysClearFilter(filtergrid As RadGrid)
        For Each Altcol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Altcol Is GridTemplateColumn Then
                Dim AltkeyClumn As GridTemplateColumn = TryCast(Altcol, GridTemplateColumn)
                AltkeyClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub edsObjectType_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsObjectType.Inserted
        If e.Exception Is Nothing Then
            ObjTypKeyValue = DirectCast(e.Entity, GeneralModel.OBJECT_TYPES).OBJ_TYP_ID
        End If

    End Sub

    Protected Sub edsObjectType_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsObjectType.Inserting
        Dim l_objectTypeInsert = TryCast(e.Entity, GeneralModel.OBJECT_TYPES)
        If l_objectTypeInsert IsNot Nothing Then
            Try
                con.Open()
                Dim ObjectTypeInsert As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " object_types " & _
                                                              " WHERE " & _
                                                                               " OBJ_TYP_CODE = '" & l_objectTypeInsert.OBJ_TYP_CODE.Trim.ToUpper & "' "
                cmd = New OracleCommand(ObjectTypeInsert, con)
                l_objectTypeInsertCount = cmd.ExecuteScalar()
                If l_objectTypeInsertCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramAlternatekeys.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsObjectType_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsObjectType.Selecting
        If rgObjectType.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgObjectType, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub edsObjectType_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsObjectType.Updated
        If e.Exception Is Nothing Then
            ObjTypKeyValue = DirectCast(e.Entity, GeneralModel.OBJECT_TYPES).OBJ_TYP_ID
        End If
    End Sub

    Protected Sub edsObjectType_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsObjectType.Updating
        Dim l_objectTypeUpdate = TryCast(e.Entity, GeneralModel.OBJECT_TYPES)
        If l_objectTypeUpdate IsNot Nothing Then
            Try
                con.Open()
                Dim ObjectTypeUpdate As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " object_types " & _
                                                              " WHERE " & _
                                                                               " OBJ_TYP_CODE = '" & l_objectTypeUpdate.OBJ_TYP_CODE.Trim.ToUpper & "' " & _
                                                                               "AND OBJ_TYP_ID <> " & l_objectTypeUpdate.OBJ_TYP_ID

                cmd = New OracleCommand(ObjectTypeUpdate, con)
                l_objectTypeUpdateCount = cmd.ExecuteScalar()
                If l_objectTypeUpdateCount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramAlternatekeys.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgObjectType_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgObjectType.ItemDeleted
        If e.Exception IsNot Nothing Then
            ObjTypKeyValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OBJ_TYP_ID").ToString
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgObjectType_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgObjectType.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        ObjectType = TryCast(edititem.FindControl("rtbObjectType"), RadTextBox).Text
        If l_objectTypeInsertCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramAlternatekeys.Alert(ObjectType.ToUpper + " - Object Type already exists")
        End If
    End Sub

    Protected Sub rgObjectType_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgObjectType.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        ObjectType = TryCast(edititem.FindControl("rtbObjectType"), RadTextBox).Text

        If l_objectTypeUpdateCount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            ramAlternatekeys.Alert(ObjectType.ToUpper + " - Object Type already exists")
        End If
    End Sub


    Protected Sub rgAlternatekey_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAlternatekey.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim rgAltkeys As RadGrid = TryCast(sender, RadGrid)

        Dim cbRequired As CheckBox = TryCast(e.Item.FindControl("cbRequired"), CheckBox)
        Dim cbUnique As CheckBox = TryCast(e.Item.FindControl("cbUnique"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsAltkeys.InsertParameters("REQUIRED").DefaultValue = IIf(cbRequired.Checked = True, "Y", "N")
            edsAltkeys.InsertParameters("UNIQUE_PER_OBJECT").DefaultValue = IIf(cbUnique.Checked = True, "Y", "N")
            rgObjectType.ClientSettings.Selecting.AllowRowSelect = False
            rgObjectType.ClientSettings.Selecting.AllowRowSelect = False
        ElseIf e.CommandName = "update" Then
            edsAltkeys.UpdateParameters("REQUIRED").DefaultValue = IIf(cbRequired.Checked = True, "Y", "N")
            edsAltkeys.UpdateParameters("UNIQUE_PER_OBJECT").DefaultValue = IIf(cbUnique.Checked = True, "Y", "N")
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfObjEditValue.Value = "YES"
        End If


        If e.CommandName = "RowClick" Then
            rgKeyvalues.Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgAlternatekey.AllowFilteringByColumn = True
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAlternatekey.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAlternatekey.AllowFilteringByColumn = False
            AltKeysClearFilter(rgAlternatekey)
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgAlternatekey.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AltKeysClearFilter(rgAlternatekey)
            rgAlternatekey.Rebind()
            rgAlternatekey.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgAlternatekey.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                AltKeyvalue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OBJ_CLS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            AltKeyvalue = ""
        End If

    End Sub

    Protected Sub rgAlternatekey_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAlternatekey.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''hide edit and delete button while editing
            If rgAlternatekey.EditIndexes.Count > 0 Or rgAlternatekey.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linInsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkAltKeyShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAltKeyClearFilter"), LinkButton).Visible = False
                linInsBtn.Text = "Edit Alternate Key : " + DataBinder.Eval(e.Item.DataItem, "NAME").ToString
                linInsBtn.OnClientClick = "return false"
                linInsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkAltKeyShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkAltKeyClearFilter"), LinkButton).Visible = False
                linkinsBtn.Text = "Add  Alternate Key"
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("Cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgAlternatekey.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgAlternatekey.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("NAME").FindControl("rtbName"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgAlternatekey_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAlternatekey.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsAltkeys_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAltkeys.Inserted

        If e.Exception Is Nothing Then
            AltKeyvalue = DirectCast(e.Entity, GeneralModel.OBJECT_CLASSIFICATIONS).OBJ_CLS_ID
        End If
    End Sub

    Protected Sub edsAltkeys_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAltkeys.Inserting
        Dim l_Alternatekeysinsert = TryCast(e.Entity, GeneralModel.OBJECT_CLASSIFICATIONS)
        If l_Alternatekeysinsert IsNot Nothing Then
            Try
                con.Open()
                Dim AlternateInsertcount As String = " SELECT  " & _
                                                                               " COUNT(*) " & _
                                                               " FROM " & _
                                                                              " object_classifications " & _
                                                              " WHERE " & _
                                                                               " NAME = '" & l_Alternatekeysinsert.NAME.Trim.ToUpper & "' " & _
                                                                              "AND OBJ_TYP_ID =" & l_Alternatekeysinsert.OBJ_TYP_ID
                cmd = New OracleCommand(AlternateInsertcount, con)
                l_AlternateInsertcount = cmd.ExecuteScalar()
                If l_AlternateInsertcount <> 0 Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramAlternatekeys.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub edsAltkeys_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsAltkeys.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgAlternatekey.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgAlternatekey, e.DataSource.Where).ToUpper
            End If
        End If


        e.DataSource.Where += "it.OBJ_TYP_ID=" & If(rgObjectType.SelectedValue Is Nothing, "0", rgObjectType.SelectedValue)
    End Sub

    Protected Sub edsAltkeys_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsAltkeys.Updated
        If e.Exception Is Nothing Then
            AltKeyvalue = DirectCast(e.Entity, GeneralModel.OBJECT_CLASSIFICATIONS).OBJ_CLS_ID
        End If
    End Sub

    Protected Sub edsAltkeys_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsAltkeys.Updating
        Dim l_Alternatekeysupdate = TryCast(e.Entity, GeneralModel.OBJECT_CLASSIFICATIONS)
        If l_Alternatekeysupdate IsNot Nothing Then

            Try
                con.Open()
                Dim AlternateUpdatecount As String = "SELECT  " & _
                                                                              " COUNT(*) " & _
                                                              " FROM " & _
                                                                              " object_classifications " & _
                                                              " WHERE " & _
                                                                              " NAME = '" & l_Alternatekeysupdate.NAME.Trim.ToUpper & "' " & _
                                                                              " AND OBJ_CLS_ID <> " & l_Alternatekeysupdate.OBJ_CLS_ID &
                                                                               "AND OBJ_TYP_ID = " & l_Alternatekeysupdate.OBJ_TYP_ID

                cmd = New OracleCommand(AlternateUpdatecount, con)
                l_AlternateUpdaetcount = cmd.ExecuteScalar()
                If l_AlternateUpdaetcount <> 0 Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramAlternatekeys.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub rgAlternatekey_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAlternatekey.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)

        If l_AlternateInsertcount <> "0" Then
            AltkeyName = TryCast(edititem.FindControl("rtbName"), RadTextBox).Text.ToUpper
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramAlternatekeys.Alert(AltkeyName + " - Alternate Key already exists")
        End If
    End Sub

    Protected Sub rgAlternatekey_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAlternatekey.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        If l_AlternateUpdaetcount <> "0" Then
            AltkeyName = TryCast(edititem.FindControl("rtbName"), RadTextBox).Text.ToUpper
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            ramAlternatekeys.Alert(AltkeyName + " - Alternate Key already exists")
        End If
    End Sub

    Protected Sub rgKeyvalues_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgKeyvalues.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgKeyvalues.AllowFilteringByColumn = True
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgKeyvalues.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgKeyvalues.AllowFilteringByColumn = False
            AltKeysClearFilter(rgKeyvalues)
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgKeyvalues.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AltKeysClearFilter(rgKeyvalues)
            rgKeyvalues.Rebind()
            rgKeyvalues.AllowFilteringByColumn = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgKeyvalues.Rebind()
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfKeyValueEdit.Value = "YES"
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                EditKeyValue = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OBJ_VAL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            EditKeyValue = ""

        End If
    End Sub

    Protected Sub rgKeyvalues_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgKeyvalues.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgKeyvalues.EditIndexes.Count > 0 Or rgKeyvalues.MasterTableView.IsItemInserted Then
                Dim imgedit As ImageButton = TryCast(dataitem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgedit.Visible = False
                    TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False

                End If
            End If
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkKeyValueShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkKeyValueClearFilter"), LinkButton).Visible = False
                linkinsbtn.Text = "Edit Key Value : " + DataBinder.Eval(e.Item.DataItem, "OBJ_CLS_VALUE").ToString
                linkinsbtn.OnClientClick = "return false"
                linkinsbtn.Style.Add("cursor", "default")
            End If
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim linisbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmditem.FindControl("lnkKeyValueShowFilter"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lnkKeyValueClearFilter"), LinkButton).Visible = False
                linisbtn.Text = "Add Key value"
                linisbtn.OnClientClick = "return false"
                linisbtn.Style.Add("cursor", "default")

            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgKeyvalues.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("OBJ_CLS_VALUE").FindControl("rtbKeyvalue"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgKeyvalues.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("OBJ_CLS_VALUE").FindControl("rtbKeyvalue"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub edsKeyvalue_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsKeyvalue.Inserted
        If e.Exception Is Nothing Then
            EditKeyValue = DirectCast(e.Entity, GeneralModel.OBJECT_CLASS_VALUES).OBJ_VAL_ID
        End If
    End Sub

    Protected Sub edsKeyvalue_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsKeyvalue.Inserting
        Dim l_keyvalueInsert = TryCast(e.Entity, GeneralModel.OBJECT_CLASS_VALUES)
        If l_keyvalueInsert IsNot Nothing Then
            Try
                con.Open()
                Dim KeyvalueInsertcount As String = " SELECT  " & _
                                                                      " COUNT(*) " & _
                                                               " FROM " & _
                                                                      " object_class_values " & _
                                                              " WHERE " & _
                                                                      " OBJ_CLS_VALUE ='" & l_keyvalueInsert.OBJ_CLS_VALUE.Trim.ToUpper & "' " & _
                                                                       "AND OBJ_CLS_ID =" & l_keyvalueInsert.OBJ_CLS_ID

                cmd = New OracleCommand(KeyvalueInsertcount, con)
                l_KeyvalueInsertcount = cmd.ExecuteScalar()
                If l_KeyvalueInsertcount <> "0" Then
                    e.Cancel = True
                End If

            Catch ex As Exception
                ramAlternatekeys.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()

            End Try
        End If
    End Sub

    Protected Sub rgKeyvalues_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgKeyvalues.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub edsKeyvalue_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsKeyvalue.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgKeyvalues.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connstr.GenerateWhereClause(rgKeyvalues, e.DataSource.Where).ToUpper
            End If
        End If


        e.DataSource.Where += "it.OBJ_CLS_ID=" & If(rgAlternatekey.SelectedValue Is Nothing, "0", rgAlternatekey.SelectedValue)
    End Sub

    Protected Sub edsKeyvalue_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsKeyvalue.Updated
        If e.Exception Is Nothing Then
            EditKeyValue = DirectCast(e.Entity, GeneralModel.OBJECT_CLASS_VALUES).OBJ_VAL_ID
        End If
    End Sub

    Protected Sub edsKeyvalue_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsKeyvalue.Updating
        Dim l_keyvalueUpdate = TryCast(e.Entity, GeneralModel.OBJECT_CLASS_VALUES)
        If l_keyvalueUpdate IsNot Nothing Then
            Try
                con.Open()
                Dim KeyvalueUpdatecount As String = " SELECT  " & _
                                                                      " COUNT(*) " & _
                                                               " FROM " & _
                                                                      " object_class_values " & _
                                                              " WHERE " & _
                                                                      " OBJ_CLS_VALUE = '" & l_keyvalueUpdate.OBJ_CLS_VALUE.Trim.ToUpper & "' " & _
                                                                      " AND OBJ_VAL_ID <> " & l_keyvalueUpdate.OBJ_VAL_ID & _
                                                                      " AND OBJ_CLS_ID = " & l_keyvalueUpdate.OBJ_CLS_ID

                cmd = New OracleCommand(KeyvalueUpdatecount, con)
                l_KeyvalueUpdatecount = cmd.ExecuteScalar()
                If l_KeyvalueUpdatecount <> "0" Then
                    e.Cancel = True
                End If
            Catch ex As Exception
                ramAlternatekeys.Alert(ex.Message)
            Finally
                cmd.Dispose()
                con.Close()

            End Try
        End If
    End Sub

    Protected Sub rgKeyvalues_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgKeyvalues.ItemInserted
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        keyValue = TryCast(edititem.FindControl("rtbKeyvalue"), RadTextBox).Text.ToUpper
        If l_KeyvalueInsertcount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            ramAlternatekeys.Alert(keyValue + " - Key value already exists")
        End If
    End Sub

    Protected Sub rgKeyvalues_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgKeyvalues.ItemUpdated
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        keyValue = TryCast(edititem.FindControl("rtbKeyvalue"), RadTextBox).Text.ToUpper
        If l_KeyvalueUpdatecount <> "0" Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            ramAlternatekeys.Alert(keyValue + " - Key value already exists")
        End If
    End Sub


    Protected Sub rgAlternatekey_PreRender(sender As Object, e As System.EventArgs) Handles rgAlternatekey.PreRender
        If AltKeyvalue = "" Then
            If rgAlternatekey.MasterTableView.Items.Count <> 0 And rgAlternatekey.SelectedIndexes.Count = 0 And rgAlternatekey.EditIndexes.Count = 0 And Not rgAlternatekey.MasterTableView.IsItemInserted Then
                rgAlternatekey.SelectedIndexes.Add(0)
                rgAlternatekey.MasterTableView.Items(0).Selected = True
                rgAlternatekey.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
                rgKeyvalues.Rebind()
            End If
        Else
            If rgAlternatekey.MasterTableView.FindItemByKeyValue("OBJ_CLS_ID", Convert.ToInt32(AltKeyvalue)) IsNot Nothing Then
                rgAlternatekey.MasterTableView.FindItemByKeyValue("OBJ_CLS_ID", Convert.ToInt32(AltKeyvalue)).Selected = True
                rgAlternatekey.MasterTableView.FindItemByKeyValue("OBJ_CLS_ID", Convert.ToInt32(AltKeyvalue)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgAlternatekey.EditItems.Count <> 0 Then
            rgAlternatekey.SelectedIndexes.Add(rgAlternatekey.EditItems.Item(0).ItemIndex)
            rgAlternatekey.MasterTableView.Items(rgAlternatekey.EditItems.Item(0).ItemIndex).Selected = True
            rgKeyvalues.Rebind()
        End If
        If rgAlternatekey.MasterTableView.IsItemInserted Or rgAlternatekey.MasterTableView.Items.Count = 0 Then
            rgKeyvalues.Rebind()
        End If

        If rgAlternatekey.AllowFilteringByColumn Then
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAlternatekey.AllowFilteringByColumn Then
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAlternatekey.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyClearFilter"), LinkButton).Visible = False
        End If

        If rgAlternatekey.EditIndexes.Count = 1 Or rgAlternatekey.MasterTableView.IsItemInserted Then
            rgAlternatekey.ClientSettings.Selecting.AllowRowSelect = False
            rgAlternatekey.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAlternatekey.ClientSettings.Selecting.AllowRowSelect = True
            rgAlternatekey.ClientSettings.EnablePostBackOnRowClick = True

        End If
    End Sub



    Protected Sub rgObjectType_PreRender(sender As Object, e As System.EventArgs) Handles rgObjectType.PreRender

        If ObjTypKeyValue = "" Then


            If rgObjectType.MasterTableView.Items.Count <> 0 And rgObjectType.SelectedIndexes.Count = 0 And rgObjectType.EditIndexes.Count = 0 And Not rgObjectType.MasterTableView.IsItemInserted Then
                rgObjectType.SelectedIndexes.Add(0)
                rgObjectType.MasterTableView.Items(0).Selected = True
                rgObjectType.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgObjectType.MasterTableView.FindItemByKeyValue("OBJ_TYP_ID", Convert.ToInt32(ObjTypKeyValue)) IsNot Nothing Then
                rgObjectType.MasterTableView.FindItemByKeyValue("OBJ_TYP_ID", Convert.ToInt32(ObjTypKeyValue)).Selected = True
                rgObjectType.MasterTableView.FindItemByKeyValue("OBJ_TYP_ID", Convert.ToInt32(ObjTypKeyValue)).FireCommandEvent("RowClick", "")
            End If
        End If
        If rgObjectType.EditItems.Count <> 0 Then
            rgObjectType.SelectedIndexes.Add(rgObjectType.EditItems.Item(0).ItemIndex)
            rgObjectType.MasterTableView.Items(rgObjectType.EditItems.Item(0).ItemIndex).Selected = True
            rgObjectType.EditItems.Item(0).FireCommandEvent("RowClick", "")
            rgAlternatekey.Rebind()

        End If


        If rgObjectType.MasterTableView.IsItemInserted Then
            rgAlternatekey.Rebind()
        End If

        If rgObjectType.EditIndexes.Count = 1 Or rgObjectType.MasterTableView.IsItemInserted Then
            rgObjectType.ClientSettings.Selecting.AllowRowSelect = False
            rgObjectType.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgObjectType.ClientSettings.Selecting.AllowRowSelect = True
            rgObjectType.ClientSettings.EnablePostBackOnRowClick = True

        End If
        If rgObjectType.AllowFilteringByColumn Then
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgObjectType.AllowFilteringByColumn Then
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgObjectType.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkObjTypClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgObjectType.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgObjectType.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAlternatekey.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAlternatekey.Columns(2).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgAlternatekey.Columns(3).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgKeyvalues.Columns(1).CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
    End Sub

    Protected Sub rgKeyvalues_PreRender(sender As Object, e As System.EventArgs) Handles rgKeyvalues.PreRender

        If EditKeyValue = "" Then
            If rgKeyvalues.MasterTableView.Items.Count <> 0 And rgKeyvalues.SelectedIndexes.Count = 0 And rgKeyvalues.EditIndexes.Count = 0 And Not rgKeyvalues.MasterTableView.IsItemInserted Then
                rgKeyvalues.SelectedIndexes.Add(0)
                rgKeyvalues.MasterTableView.Items(0).Selected = True
                rgKeyvalues.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

            End If
        Else
            If rgKeyvalues.MasterTableView.FindItemByKeyValue("OBJ_VAL_ID", Convert.ToInt32(EditKeyValue)) IsNot Nothing Then
                rgKeyvalues.MasterTableView.FindItemByKeyValue("OBJ_VAL_ID", Convert.ToInt32(EditKeyValue)).Selected = True
                rgKeyvalues.MasterTableView.FindItemByKeyValue("OBJ_VAL_ID", Convert.ToInt32(EditKeyValue)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgKeyvalues.AllowFilteringByColumn Then
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgKeyvalues.AllowFilteringByColumn Then
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgKeyvalues.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkKeyValueClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class