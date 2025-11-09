'========================================================================
''Purpose : To add Dependents in Enrollment

''Who             When           What
''--------        -------        -----------------------
''Shahithya       14-Nov-2014      Initial 
''Shahithya       24-Aug-2015      ConnectionStrings -Changes 
''Shahithya       17-Sep-2015      RadComboBox Changes (Added Filter="Startswith" Property)
''Shahithya       02-Nov-2015      Filter MixedCase Changes
''Shahithya       16-Nov-2015      To Change Grid Created Function
'' Kavikumar      04-Mar-2016      Row Click Event fired in Prerender
''Mohanapriya     28-Mar-2020      Changed to Char datatype for the output oracle parameter for cloud migration
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web.Services

Partial Class Tools_ucDependents
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg As New OracleParameter
    Dim l_errmsg As String
    Dim mode As String = ""
    Dim l_relationship As String
    Dim l_Realtion_type_id As String
    Dim l_Relation_type_code As String
    Dim depalert As String = ""
    Dim DepRel As String = ""
    Dim l_Depen As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsDependent.ConnectionString = l_ConnStr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollPartyModel")
        sdsRelat.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsGroups.asmx"))

        If Request("Context") = "View" Then
            rgDependents.MasterTableView.Columns.FindByUniqueName("DepenEdit").Visible = False
            rgDependents.MasterTableView.Columns.FindByUniqueName("DepDeleteColumn").Visible = False
        End If
    End Sub

    Protected Sub rgDependents_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDependents.ItemCommand
        Dim dep_pty_id As Int32

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim rcbRelationship As RadComboBox = TryCast(editItem.FindControl("rcbRelationship"), RadComboBox)

            If Not TryCast(editItem.FindControl("rcbRelationship"), RadComboBox) Is Nothing Then
                l_Realtion_type_id = rcbRelationship.SelectedValue
                l_Relation_type_code = rcbRelationship.SelectedItem.Text
            End If


        ElseIf e.CommandName = "Delete" Then
            dep_pty_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString
        End If
        If e.CommandName = "InitInsert" Then
            Dim relativet_type_id As String = ""
        ElseIf e.CommandName = "Delete" Then
            manage_dependent_delete(dep_pty_id)
        End If

        If e.CommandName = "ShowFilter" Then
            rgDependents.AllowFilteringByColumn = True
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).CommandName = "RemoveFilter"
            rgDependents.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDependents.AllowFilteringByColumn = False
            DepenClearFilter(rgDependents)
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).CommandName = "ShowFilter"
            rgDependents.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgDependents.MasterTableView.FilterExpression = ""
            DepenClearFilter(rgDependents)
            rgDependents.Rebind()
            rgDependents.AllowFilteringByColumn = True
        End If

        ''To highlight the record while insert and edit.
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Depen = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Depen = ""
        End If

    End Sub

    Protected Sub DepenClearFilter(filtergrid As RadGrid)
        For Each DepeCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf DepeCol Is GridTemplateColumn Then
                Dim DepeClumn As GridTemplateColumn = TryCast(DepeCol, GridTemplateColumn)
                DepeClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgDependents_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDependents.ItemDataBound
        If TypeOf e.Item Is GridDataInsertItem Then
            Dim InsertItem As GridDataInsertItem = TryCast(e.Item, GridDataInsertItem)
            Dim rtbInstFidSSN As RadTextBox = TryCast(InsertItem.FindControl("rtbInstFidSSN"), RadTextBox)
            Dim rtbInstLstNme As RadTextBox = TryCast(InsertItem.FindControl("rtbInstLstNme"), RadTextBox)
            rtbInstFidSSN.Text = hfEmpSSN.Value
            rtbInstLstNme.Text = hfEmpLstName.Value
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("DepenEdit").Controls(0), ImageButton)

            Dim Relat As Integer
            If e.Item.ItemIndex > -1 Then
                Relat = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString()


                Try

                    Dim Relationship As String = "SELECT " & _
                                                    " rt.rel_code " & _
                                                " FROM " & _
                                                    " party_relationships pr " & _
                                                    " JOIN relationship_types rt on (pr.rel_typ_id=rt.rel_typ_id) " & _
                                                " WHERE " & _
                                                    " pr.related_pty_id = " & Relat
                    con.Open()
                    cmd = New OracleCommand(Relationship, con)
                    l_relationship = cmd.ExecuteScalar.ToString
                Catch ex As Exception
                Finally
                    con.Close()
                    cmd.Dispose()
                End Try
                If Not TryCast(dataItem.FindControl("lblRelaship"), Label) Is Nothing Then
                    Dim lblRelaship As Label = TryCast(dataItem.FindControl("lblRelaship"), Label)
                    lblRelaship.Text = l_relationship
                End If

            End If

            If e.Item.ItemIndex >= 0 Then
                Dim imgDepNotes As ImageButton = TryCast(dataItem.FindControl("imgDepNotes"), ImageButton)
                imgDepNotes.OnClientClick = String.Format("return imgDepNotes_OnClientClick('{0}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString())
                Dim imgDepAttach As ImageButton = TryCast(dataItem.FindControl("imgDepAttach"), ImageButton)
                imgDepAttach.OnClientClick = String.Format("return imgDepAttach_OnClientClick(this ,'{0}' ,'{1}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PTY_ID").ToString(), e.Item.ItemIndex)
            End If

            If e.Item.IsInEditMode Then
                Dim rcbRelationship As RadComboBox
                rcbRelationship = TryCast(dataItem.FindControl("rcbRelationship"), RadComboBox)
                If Not rcbRelationship Is Nothing Then
                    If e.Item.ItemIndex <> -1 Then
                        If Not rcbRelationship.FindItemByText(l_relationship) Is Nothing Then
                            rcbRelationship.FindItemByText(l_relationship).Selected = True
                        End If

                    End If
                End If

                Dim rdpDOB As RadDatePicker = TryCast(dataItem.FindControl("rdpDOB"), RadDatePicker)
                rdpDOB.MaxDate = Date.Today
            End If

            ''To hide edit and delete button  while editing
            If rgDependents.EditIndexes.Count > 0 Or rgDependents.MasterTableView.IsItemInserted Then

                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DepDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If


            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem.FindControl("imgDepAttach"), ImageButton).Visible = False
                TryCast(dataItem.FindControl("imgDepNotes"), ImageButton).Visible = False
                TryCast(dataItem.FindControl("imgCobra"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Text = "Edit Dependent : " + l_relationship
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkDepLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkDepClearFilter"), LinkButton).Visible = False
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DepDeleteColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Dependent - {0}?');", TryCast(dataItem.FindControl("lblRelaship"), Label).Text)
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkDepLnkFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkDepClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

        End If


        ''For Tab key Purpose while inserting 
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDependents.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rcbRelationship"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 32
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 33
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        ''For Tab key Purpose while updating
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDependents.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 32
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 33
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgDependents, "Dependents")
        End If
    End Sub

    Protected Sub edsDependent_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDependent.Inserted
        Dim principal_pty_id As Int32 = hfDepPtyid.Value
        Dim related_pty_id As Int32
        Dim l_Parties = TryCast(e.Entity, EnrollPartyModel.PARTIES)
        If Not l_Parties Is Nothing Then
            related_pty_id = DirectCast(e.Entity, EnrollPartyModel.PARTIES).PTY_ID
        End If

        ' Calling Named Routines post_insert
        post_insert(hfDepPtyid.Value, related_pty_id, l_Realtion_type_id)

        If e.Exception Is Nothing Then
            l_Depen = TryCast(e.Entity, EnrollPartyModel.PARTIES).PTY_ID
        End If

    End Sub

    Protected Sub edsDependent_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDependent.Inserting
        Dim l_ptyDep = TryCast(e.Entity, EnrollPartyModel.PARTIES)
        If l_ptyDep IsNot Nothing Then
            l_ptyDep.PTY_TYPE = "PER"
        End If
        Dim DependantId As String = l_ptyDep.PTY_ID.ToString
    End Sub

    Public Sub post_insert(ByVal p_principal_pty_id As String, ByVal p_related_pty_id As String, ByVal p_rel_typ_id As String)
        Try
            Dim sQuery As String = "BEGIN " & _
                                            " /* Insert a record in Party Usages */ " & _
                                            " pty_pkg.insert_ins_pty_usage(:P_RELATED_PTY_ID) ; " & _
                                            " /* Create Relationship record  */ " & _
                                            " pty_pkg.manage_relationship(:P_PRINCIPAL_PTY_ID,:P_RELATED_PTY_ID,:P_REL_TYP_ID) ; " & _
                                   " END; "


            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PRINCIPAL_PTY_ID", OracleType.Int32).Value = p_principal_pty_id
            cmd.Parameters.Add("P_RELATED_PTY_ID", OracleType.Int32).Value = p_related_pty_id
            cmd.Parameters.Add("P_REL_TYP_ID", OracleType.Int32).Value = p_rel_typ_id
            cmd.ExecuteNonQuery()
            con.Close()
        Catch ex As Exception
            If ex.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Function manage_dependent_delete(ByVal p_dependent_pty_id As String) As String
        Try
            Dim sQuery As String = "DECLARE " & _
                                         "l_cnt number ; " & _
                                   "BEGIN " & _
                                            " /* First check if the user has been setup with any plan */ " & _
                                        " SELECT " & _
                                            " COUNT(*) " & _
                                        " INTO " & _
                                            " l_cnt " & _
                                        " FROM " & _
                                            " plan_participants " & _
                                        " WHERE " & _
                                            " pty_id = :P_RELATED_PTY_ID ; " & _
                                        " IF l_cnt > 0 THEN " & _
                                            " :P_MESSAGE := 'Please remove this user from the plans' ; " & _
                                            " ROLLBACK ; " & _
                                            " RETURN ; " & _
                                        " ELSE " & _
                                            " /* Cascade delete the references */ " & _
                                                " /* Relationships */ " & _
                                        " DELETE " & _
                                        " FROM " & _
                                             " party_relationships " & _
                                        " WHERE " & _
                                            " related_pty_id = :P_RELATED_PTY_ID ; " & _
                                        " DELETE " & _
                                        " FROM " & _
                                             " party_usages " & _
                                        " WHERE " & _
                                            " pty_id = :P_RELATED_PTY_ID ; " & _
                                        " END IF ; " & _
                                     " :P_MESSAGE :='SUCCESS'; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                    " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_RELATED_PTY_ID", OracleType.Int32).Value = p_dependent_pty_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            con.Close()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            l_errmsg = ErrMsg.Value

        Catch ex As Exception
            l_errmsg = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_errmsg
    End Function

    Public Sub post_update(ByVal p_principal_pty_id As String, ByVal p_related_pty_id As String, ByVal p_rel_typ_id As String)
        Try
            Dim sQuery As String = "BEGIN " & _
                                            " /* Create Relationship record */ " & _
                                            " pty_pkg.manage_relationship(:P_PRINCIPAL_PTY_ID,:P_RELATED_PTY_ID, :P_REL_TYP_ID) ; " & _
                                   " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PRINCIPAL_PTY_ID", OracleType.Int32).Value = p_principal_pty_id
            cmd.Parameters.Add("P_RELATED_PTY_ID", OracleType.Int32).Value = p_related_pty_id
            cmd.Parameters.Add("P_REL_TYP_ID", OracleType.Int32).Value = p_rel_typ_id
            cmd.ExecuteNonQuery()
            con.Close()
        Catch ex As Exception
            If ex.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub edsDependent_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDependent.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
            If rgDependents.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_ConnStr.GenerateWhereClause(rgDependents, e.DataSource.Where).ToUpper
            End If
        End If

        If hfDepPtyid.Value <> "" Then
            ''e.DataSource.Where += "it.PTY_ID=" + hfDepPtyid.Value
            e.DataSource.Where += "EXISTS(SELECT pr.related_pty_id FROM PARTY_RELATIONSHIPS AS pr WHERE pr.PRINCIPAL_PTY_ID =" & hfDepPtyid.Value & " AND pr.related_pty_id = it.pty_id)"
        Else
            e.DataSource.Where += "it.PTY_ID=0"
        End If
    End Sub


    Protected Sub edsDependent_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDependent.Updated
        Dim principal_pty_id As Int32 = hfDepPtyid.Value
        Dim related_pty_id As Int32
        Dim l_Parties = TryCast(e.Entity, EnrollPartyModel.PARTIES)
        If Not l_Parties Is Nothing Then
            related_pty_id = DirectCast(e.Entity, EnrollPartyModel.PARTIES).PTY_ID
        End If

        ' Calling Named Routines post_update
        post_update(hfDepPtyid.Value, related_pty_id, l_Realtion_type_id)

        If e.Exception Is Nothing Then
            l_Depen = TryCast(e.Entity, EnrollPartyModel.PARTIES).PTY_ID
        End If

    End Sub

    Protected Sub rgDependents_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDependents.PreRender
        If l_Depen = "" Then
            If rgDependents.MasterTableView.Items.Count <> 0 And rgDependents.SelectedIndexes.Count = 0 And rgDependents.EditIndexes.Count = 0 And Not rgDependents.MasterTableView.IsItemInserted Then
                rgDependents.SelectedIndexes.Add(0)
                rgDependents.MasterTableView.Items(0).Selected = True
                rgDependents.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgDependents.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(l_Depen)) IsNot Nothing Then
                rgDependents.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(l_Depen)).Selected = True
                rgDependents.MasterTableView.FindItemByKeyValue("PTY_ID", Convert.ToInt32(l_Depen)).FireCommandEvent("RowClick", "")
            End If
        End If
     
        If rgDependents.AllowFilteringByColumn Then
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDependents.AllowFilteringByColumn Then
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepLnkFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDependents.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepClearFilter"), LinkButton).Visible = False
        End If

        'If rgDependents.EditItems.Count <> 0 Then
        '    rgDependents.SelectedIndexes.Add(rgDependents.EditItems.Item(0).ItemIndex)
        '    rgDependents.MasterTableView.Items(rgDependents.EditItems.Item(0).ItemIndex).Selected = True
        '    rgDependents.EditItems.Item(0).FireCommandEvent("RowClick", "")
        'End If

        If rgDependents.EditIndexes.Count = 1 Or rgDependents.MasterTableView.IsItemInserted Then
            rgDependents.ClientSettings.Selecting.AllowRowSelect = False
            rgDependents.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgDependents.ClientSettings.Selecting.AllowRowSelect = True
            rgDependents.ClientSettings.EnablePostBackOnRowClick = True
        End If

    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
        lnkAddBtn.Text = heading
        lnkAddBtn.OnClientClick = "return false"
        lnkAddBtn.Style.Add("Cursor", "default")
        'Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        'Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
        'DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
        'lnkinsBtn.OnClientClick = "return false"
        'lnkinsBtn.Text = "Dependent"
        'lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgDependents_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDependents.ItemInserted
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

    Protected Sub rgDependents_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDependents.ItemUpdated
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

    Protected Sub rgDependents_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDependents.ItemDeleted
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
        rgDependents.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(2).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(3).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(5).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(7).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(8).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(9).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDependents.Columns(10).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDependents.Columns(11).CurrentFilterFunction = GridKnownFunction.EqualTo
    End Sub

End Class
