''================================================================================================================================
''================================================================================================================================
' This user control is being called from the following pages:
'' Page Name                 Menu Name                           Created By
'' ------------------       --------------------------------     ------------------------------------------
'' PayrollClientInfo.aspx              Payroll                              Saranya
''================================================================================================================================

' NEED TO USE THESE FUNCTIONALITY TO YOUR PAGE WHILE USING THIS USER CONTROL

' ' Start for ucAltKeys
'        TryCast(ucAltKeys.FindControl("hfAltKeyContextID"), HiddenField).Value = "PTY_ID" ' Need to pass which type of foreign key need to be use
'        TryCast(ucAltKeys.FindControl("hfObjectType"), HiddenField).Value = "PARTY" ' Need to pass the which object_type_code need to be use 
'        TryCast(ucAltKeys.FindControl("hfAltKeyContextValue"), HiddenField).Value = hfSelPtyID.Value
' End ucAltKeys

'END
''================================================================================================================================

''Modification History:
''
''
'  Who             When           What
''--------        -------        -------
''
'' Siddharth      25-Nov-2014      Intial
''
'' Anandhi        01-Oct-2015     Model Name = ucAltKeysModel
''
'' Siddharth      16-oct-2015     Changed the RadcomboBox (rcbValue) functionality to client side.
''
'' Siddharth      02-Nov-2015     Fixed the show filter alignment issues and fixed the filtering allows uppercase, lowercase.
''
'' Shahithya      12-Nov-2015     To Clear filter while inserting the record.
''
'' Shahithya      16-Nov-2015     To Change Grid Created function
''
'' Ramsekar K     16-Sep-2016     Remove Style background-color.
''
'' Shabitha S     08-Nov-2016     Fixed Grid height issue for browser window height. 
''================================================================================================================================
Imports Telerik.Web.UI
''Imports System.Data.OracleClient ''Commented by anandhi
Imports System.Data

Partial Class Tools_ucAltKeys
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim l_AltKey As String
    Dim l_Obj_Val_Id As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsObjClsInstance.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "ucAltKeysModel")
        sdsObjClassification.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        If Request("Context") = "View" Then
            rgAltKeys.MasterTableView.Columns.FindByUniqueName("AltKeyDeletecolumn").Visible = False
        End If
    End Sub

    Protected Sub rgAltKeys_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAltKeys.ItemCommand
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                l_Obj_Val_Id = argument.NewValues("OBJECT_CLASS_VALUES.OBJ_CLS_VALUE")
                Dim oldValues As Hashtable = argument.OldValues
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME")
                newValues.Remove("OBJECT_CLASS_VALUES.OBJ_CLS_VALUE")
                newValues.Add("OBJ_VAL_ID", l_Obj_Val_Id)
            End If

            If Not edsObjClsInstance.InsertParameters(hfAltKeyContextID.Value) Is Nothing Then
                edsObjClsInstance.InsertParameters(hfAltKeyContextID.Value).DefaultValue = hfAltKeyContextValue.Value
            Else
                edsObjClsInstance.InsertParameters.Add(hfAltKeyContextID.Value, Data.DbType.Int32, hfAltKeyContextValue.Value)
            End If
        ElseIf e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            If Not argument.NewValues Is Nothing Then
                Dim oldValues As Hashtable = argument.OldValues
                Dim newValues As Hashtable = argument.NewValues
                newValues.Remove("OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME")
                newValues.Remove("OBJECT_CLASS_VALUES.OBJ_CLS_VALUE")
            End If

        ElseIf e.CommandName = "ShowFilter" Then
            rgAltKeys.AllowFilteringByColumn = True
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).CommandName = "RemoveFilter"
            rgAltKeys.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAltKeys.AllowFilteringByColumn = False
            AltClearFilter(rgAltKeys)
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).CommandName = "ShowFilter"
            rgAltKeys.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            AltClearFilter(rgAltKeys)
            rgAltKeys.Rebind()
            rgAltKeys.AllowFilteringByColumn = True
        ElseIf e.CommandName = "InitInsert" Then
            rgAltKeys.AllowFilteringByColumn = False
            AltClearFilter(rgAltKeys)
            rgAltKeys.MasterTableView.ClearSelectedItems()
            rgAltKeys.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_AltKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("OBJ_INS_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_AltKey = ""
        End If
    End Sub

    Protected Sub rgAltKeys_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAltKeys.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("AltKeyDeletecolumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Alt Key - {0}?');", TryCast(dataitem.FindControl("lblName"), Label).Text)
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                lnkinsBtn.Text = "Add Alt Keys"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton).Visible = False
                lnkinsBtn.Text = "Alt Keys"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If
    End Sub

    Protected Sub rgAltKeys_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAltKeys.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAltKeys_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAltKeys.ItemInserted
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

    Protected Sub rgAltKeys_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAltKeys.ItemUpdated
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

    Protected Sub edsObjClsInstance_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsObjClsInstance.Selecting
        If hfAltKeyContextID.Value <> "" And hfAltKeyContextValue.Value <> "" Then
            If e.DataSource.Where <> String.Empty Then
                e.DataSource.Where += " AND "
            End If
            e.DataSource.Where += "it." + hfAltKeyContextID.Value + "=" & hfAltKeyContextValue.Value

        ElseIf hfAltKeyContextID.Value <> "" And hfAltKeyContextValue.Value = "" Then
            If e.DataSource.Where = String.Empty Then
                e.DataSource.Where += "it." + hfAltKeyContextID.Value + "=0"
            End If
        End If

        If rgAltKeys.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgAltKeys, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgAltKeys.MasterTableView.GetColumn("OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME").CurrentFilterValue = "" Then
            rgAltKeys.MasterTableView.GetColumn("OBJECT_CLASS_VALUES.OBJECT_CLASSIFICATIONS.NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgAltKeys.MasterTableView.GetColumn("OBJECT_CLASS_VALUES.OBJ_CLS_VALUE").CurrentFilterValue = "" Then
            rgAltKeys.MasterTableView.GetColumn("OBJECT_CLASS_VALUES.OBJ_CLS_VALUE").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgAltKeys.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterValue = "" Then
            rgAltKeys.MasterTableView.GetColumn("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAltKeys.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterValue = "" Then
            rgAltKeys.MasterTableView.GetColumn("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgAltKeys.MasterTableView.GetColumn("NOTES").CurrentFilterValue = "" Then
            rgAltKeys.MasterTableView.GetColumn("NOTES").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub AltClearFilter(ByVal filtergrid As RadGrid)
        For Each AltCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AltCol Is GridTemplateColumn Then
                Dim AltClumn As GridTemplateColumn = TryCast(AltCol, GridTemplateColumn)
                AltClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgAltKeys_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAltKeys.PreRender
        If rgAltKeys.AllowFilteringByColumn Then
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgAltKeys.AllowFilteringByColumn Then
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgAltKeys.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAltKeyClearFilter"), LinkButton).Visible = False
        End If

        If l_AltKey = "" Then
            If rgAltKeys.MasterTableView.Items.Count <> 0 And rgAltKeys.MasterTableView.IsItemInserted <> True Then
                If rgAltKeys.SelectedIndexes.Count = 0 And rgAltKeys.EditIndexes.Count = 0 Then
                    rgAltKeys.SelectedIndexes.Add(0)
                    rgAltKeys.MasterTableView.Items(0).Selected = True
                End If
            End If
        Else
            If rgAltKeys.MasterTableView.FindItemByKeyValue("OBJ_INS_ID", Convert.ToInt32(l_AltKey)) IsNot Nothing Then
                rgAltKeys.MasterTableView.FindItemByKeyValue("OBJ_INS_ID", Convert.ToInt32(l_AltKey)).Selected = True
            End If
        End If
    End Sub

    Protected Sub edsObjClsInstance_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsObjClsInstance.Updated
        If TryCast(e.Entity, ucAltKeyModel.OBJECT_CLASS_INSTANCES) IsNot Nothing Then
            l_AltKey = TryCast(e.Entity, ucAltKeyModel.OBJECT_CLASS_INSTANCES).OBJ_INS_ID
        End If
    End Sub

    Protected Sub edsObjClsInstance_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsObjClsInstance.Inserted
        If TryCast(e.Entity, ucAltKeyModel.OBJECT_CLASS_INSTANCES) IsNot Nothing Then
            l_AltKey = TryCast(e.Entity, ucAltKeyModel.OBJECT_CLASS_INSTANCES).OBJ_INS_ID
        End If
    End Sub

    Protected Sub edsObjClsInstance_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsObjClsInstance.Updating
        If TryCast(e.Entity, ucAltKeyModel.OBJECT_CLASS_INSTANCES).TERMINATION_DATE Is Nothing Then
            TryCast(e.Entity, ucAltKeyModel.OBJECT_CLASS_INSTANCES).TERMINATION_DATE = Nothing
        End If
    End Sub
End Class
