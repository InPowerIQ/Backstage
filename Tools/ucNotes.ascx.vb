'=====================================================================================================
'' Purpose : To ADD and VIEW Notes from all screens in Backstage Apllications based on the Context
''
'=====================================================================================================
'' Following Parameter value should be assigned in calling programs :
''
''Parameters:
''        hfContextId                    -        
''        hfGrpId                        -  
''        hfPlnClmInfoId                 -  
''        hfProviderPtyId                -
''        hfPtyId                        -  
''        hfClmHdrID                     -  
''        hfBnkAccID                     -
''        hfExecFlag                     -
'====================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' --------------------------------------------------------------------------------------------------
'' Notes.ascx                                              Siddharth
'' 
''===================================================================================================
'' Modification History :
''
''   Who                    When                   What  
'' --------------------------------------------------------------------------------------------------
'' Siddharth              13-Apr-2015           Initial
'' Anandhi                18-Sep-2015           Fixed Radcombobox tab and enter key issue
'' Siddharth              04-Nov-2015           Fixed the comment Linkbutton issues.
'' Siddharth              05-Nov-2015           Fixed the comment Linkbutton issues for IE browser.
'' Siddharth              11-Nov-2015           Changed the script in lnkCSComment_OnClientClick event.
'' Siddharth              24-Nov-2015           Fixed the comments saving problem.
'' Siddharth              03-May-2016           Implemented the show filter option.
'' Siddharth              28-Jun-2016           Item_Command changed 'PLN_CLM_INFO_ID' to 'PLN_CLM_INFO' for saving problem.
''
''Vijayalakshmi.R.S       01-Sep-2016           To preview the letter
''=====================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Tools_ucNotes
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_where, l_order, errMsg, window_title, usr_can_mode As New OracleParameter
    Dim FilterExpression As String = ""
    Dim TelerikReport As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        sdsNotes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsNotTypes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If hfContextId.Value <> "" Then
            Try
                con.Open()
                cmd = New OracleCommand("backstage_pkg.mng_notes_set_param", con)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CONTEXT", OracleType.VarChar).Value = IIf(hfContextId.Value = "", DBNull.Value, hfContextId.Value)
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = IIf(hfGrpID.Value = "", DBNull.Value, hfGrpID.Value)
                cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number).Value = IIf(hfPlnClmInfoId.Value = "", DBNull.Value, hfPlnClmInfoId.Value)
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = IIf(hfPtyID.Value = "", DBNull.Value, hfPtyID.Value)
                cmd.Parameters.Add("P_PROVIDER_PTY_ID", OracleType.Number).Value = IIf(hfProviderPtyId.Value = "", DBNull.Value, hfProviderPtyId.Value)
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(hfClmHdrID.Value = "", DBNull.Value, hfClmHdrID.Value)
                cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = IIf(hfBnkAccID.Value = "", DBNull.Value, hfBnkAccID.Value)
                cmd.Parameters.Add("P_EXEC_FLAG", OracleType.VarChar).Value = IIf(hfExecFlag.Value = "", DBNull.Value, hfExecFlag.Value)

                l_where = New OracleParameter("P_WHERE_STR", OracleType.VarChar, 4000)
                l_where.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_where)

                l_order = New OracleParameter("P_ORDER_BY", OracleType.VarChar, 4000)
                l_order.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_order)

                window_title = New OracleParameter("P_WINDOW_TITLE", OracleType.VarChar, 4000)
                window_title.Direction = ParameterDirection.Output
                cmd.Parameters.Add(window_title)

                usr_can_mode = New OracleParameter("P_USER_CAN_MODIFY", OracleType.VarChar, 4000)
                usr_can_mode.Direction = ParameterDirection.Output
                cmd.Parameters.Add(usr_can_mode)

                errMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
                errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(errMsg)

                cmd.ExecuteNonQuery()

                If errMsg.Value = "SUCCESS" Then
                    sdsNotes.SelectCommand = sdsNotes.SelectCommand & IIf(l_where.Value <> "", " WHERE " & l_where.Value, "") & IIf(l_order.Value <> "", " ORDER BY " & l_order.Value, "")

                    sdsType.SelectCommand = sdsType.SelectCommand & " WHERE " & l_where.Value & "ORDER BY nt.not_type_code"
                    rgNotes.ClientSettings.ClientEvents.OnCommand = "rgNotes_OnCommand"
                    rgNotes.DataSourceID = sdsNotes.ID
                    rgNotes.DataBind()
                    rwNotes.VisibleOnPageLoad = True
                    rwNotes.Title = "Notes for " + window_title.Value

                ElseIf errMsg.Value = "NO_CONTEXT_EXISTS" Then
                    rgNotes.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                    rgNotes.DataSource = String.Empty
                    rgNotes.DataBind()
                    lblErrMsg.Text = "Invalid Context"
                Else
                    rgNotes.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                    rgNotes.DataSourceID = String.Empty
                    rgNotes.DataBind()
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in loading Notes. Please contact Administrator")
                End If

            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If

        If hfShowNotFilter.Value <> "YES" Then
            If rgNotes.MasterTableView.GetItems(GridItemType.FilteringItem).Length > 0 Then
                rgNotes.MasterTableView.GetItems(GridItemType.FilteringItem)(0).Visible = False
            Else
                rgNotes.AllowFilteringByColumn = True
            End If
        Else
            If rgNotes.MasterTableView.GetItems(GridItemType.FilteringItem).Length = 0 Then
                rgNotes.AllowFilteringByColumn = True
            End If
        End If
    End Sub

    Protected Sub rcbFilterType_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbFilterType As RadComboBox = TryCast(sender, RadComboBox)

        If rcbFilterType.SelectedValue <> "" Then
            rgNotes.Columns(1).CurrentFilterValue = rcbFilterType.SelectedValue
            FilterExpression = rcbFilterType.SelectedValue
            rgNotes.MasterTableView.FilterExpression = "(it[""typ_code""].ToString().StartsWith(""" & rcbFilterType.SelectedValue & """))"
            rgNotes.Rebind()
        Else
            rgNotes.MasterTableView.FilterExpression = ""
            rgNotes.Rebind()
        End If
    End Sub

    Protected Sub rgNotes_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgNotes.ItemCommand
        Dim l_grp_id As String = ""
        Dim l_clm_hdr_id As String = ""
        Dim l_pty_id As String = ""
        Dim l_bnk_acc_id As String = ""
        Dim l_pln_clm_info_id As String = ""

        '-----Using NotesEntry procedure to save the records-----'
        If e.CommandName = "PerformInsert" Then
            Dim editItem As GridEditFormItem = TryCast(e.Item, GridEditFormItem)
            Dim rdpEffDate As RadDatePicker = TryCast(editItem.FindControl("rdpEffDate"), RadDatePicker)
            Dim rdpReviewDate As RadDatePicker = TryCast(editItem.FindControl("rdpReviewDate"), RadDatePicker)
            Dim rdpTermDate As RadDatePicker = TryCast(editItem.FindControl("rdpTermDate"), RadDatePicker)
            Dim rtbComment As RadTextBox = TryCast(editItem.FindControl("rtbComment"), RadTextBox)
            Dim rcbNotType As RadComboBox = TryCast(editItem.FindControl("rcbNotType"), RadComboBox)

            If hfContextId.Value = "GRP_ID" Then
                l_grp_id = hfGrpID.Value
            ElseIf hfContextId.Value = "CLM_HDR_ID" Then
                l_clm_hdr_id = hfClmHdrID.Value
            ElseIf hfContextId.Value = "BNK_ACC_ID" Then
                l_bnk_acc_id = hfBnkAccID.Value
            ElseIf hfContextId.Value = "PLN_CLM_INFO" Then
                l_pln_clm_info_id = hfPlnClmInfoId.Value
            ElseIf hfContextId.Value = "PTY_ID" Then
                l_pty_id = hfPtyID.Value
            End If

            If rcbNotType.SelectedValue <> "" And rtbComment.Text <> "" Then
                NotesEntry(rdpEffDate.SelectedDate, rdpReviewDate.SelectedDate, rtbComment.Text, l_grp_id, rcbNotType.SelectedValue, l_clm_hdr_id, l_bnk_acc_id, l_pln_clm_info_id, l_pty_id, rdpTermDate.SelectedDate.ToString)
            End If
        End If
        '-----Using NotesEntry procedure to save the records-----'

        If e.CommandName = "Update" Then
            Dim editItem As GridEditFormItem = TryCast(e.Item, GridEditFormItem)
            Dim rdpTermDate As RadDatePicker = TryCast(editItem.FindControl("rdpTermDate"), RadDatePicker)
            Dim not_id As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("not_id").ToString
            If rdpTermDate.SelectedDate IsNot Nothing Then
                UpdateNote(not_id, rdpTermDate.SelectedDate)
            End If
        End If

        If e.CommandName = "Page" Then
            rgNotes.AllowFilteringByColumn = False
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfShowNotFilter.Value = "NOFILTER"
            NotesClearFilter(rgNotes)
            rgNotes.MasterTableView.ClearSelectedItems()
            rgNotes.MasterTableView.IsFilterItemExpanded = False
        End If

        If e.CommandName = "ShowFilter" Then
            rgNotes.AllowFilteringByColumn = True
        ElseIf e.CommandName = "RemoveFilter" Then
            rgNotes.AllowFilteringByColumn = False
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Or e.CommandName = "Cancel" Then
            rgNotes.MasterTableView.IsFilterItemExpanded = False
        End If

        If e.CommandName = "Sort" Then
            If hfShowNotFilter.Value = "" Then
                rgNotes.MasterTableView.IsFilterItemExpanded = False
            End If
        End If
    End Sub

    Protected Sub rgNotes_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgNotes.ItemDataBound

       
        'Assign Default value for rdpEffDate and rdpReviewDate 
        If TypeOf e.Item Is GridEditFormInsertItem Then
            Dim editdataItem As GridEditFormItem = TryCast(e.Item, GridEditFormItem)
            Dim rdpEffDate As RadDatePicker = TryCast(e.Item.FindControl("rdpEffDate"), RadDatePicker)
            Dim rdpReviewDate As RadDatePicker = TryCast(e.Item.FindControl("rdpReviewDate"), RadDatePicker)
            rdpEffDate.SelectedDate = DateAndTime.Now.ToString("MM-dd-yyyy")
            rdpReviewDate.SelectedDate = DateAndTime.Now.ToString("MM-dd-yyyy")
            rdpEffDate.Focus()
            If TryCast(editdataItem.FindControl("PerformInsert"), ImageButton) IsNot Nothing Then
                TryCast(editdataItem.FindControl("PerformInsert"), ImageButton).TabIndex = 88
                TryCast(editdataItem.FindControl("imgCancel"), ImageButton).TabIndex = 89
                TryCast(editdataItem.FindControl("imgCancel"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataitem("NoteEditColumn").Controls(0), ImageButton)

            '------------- Start manage update --------------'
            Dim term_date As String = DataBinder.Eval(e.Item.DataItem, "term_date").ToString
            Dim created_by As String = DataBinder.Eval(e.Item.DataItem, "created_by").ToString
            Dim NotesEdit As ImageButton = TryCast(dataitem("NoteEditColumn").Controls(0), ImageButton)

            Dim Termed_by As String = DataBinder.Eval(e.Item.DataItem, "Termed_by").ToString
            If hfExecFlag.Value = "N" Then
                If term_date = "" Then
                    If usr_can_mode.Value = "Y" Or created_by = Session("Username") Then
                        rgNotes.MasterTableView.GetColumn("NoteEditColumn").Visible = True
                    Else
                        TryCast(dataitem("NoteEditColumn").Controls(0), ImageButton).Visible = False
                    End If
                Else
                    TryCast(dataitem("NoteEditColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            '------------- End manage update --------------'

            If Not e.Item.IsInEditMode Then
                Dim lblCSCmt As Label = TryCast(e.Item.FindControl("lblCSCmt"), Label)
                Dim lnkCSComment As LinkButton = TryCast(e.Item.FindControl("lnkCSComment"), LinkButton)

                If lnkCSComment.Text <> "" Then
                    lnkCSComment.Attributes.Add("Comment", DataBinder.Eval(e.Item.DataItem, "COMMENTS").ToString)

                    Dim Comment As String = DataBinder.Eval(e.Item.DataItem, "COMMENTS").ToString

                    If Comment.Length > 30 Then
                        lnkCSComment.Text = Comment.Substring(0, 30) + " ..."
                        lblCSCmt.Visible = False
                    Else
                        lnkCSComment.Visible = False
                        lblCSCmt.Visible = True
                    End If
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkNotesCmdItmTxt As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                lnkNotesCmdItmTxt.Text = "Add Note "
                DirectCast(cmdItem.FindControl("lnkNotesFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkNoteClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                lnkNotesCmdItmTxt.OnClientClick = "return false"
                lnkNotesCmdItmTxt.Style.Add("Cursor", "default")
            End If

            If rgNotes.EditIndexes.Count > 0 Then
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Text = "Edit Note: "
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkNotesFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkNoteClearFilter"), LinkButton).Visible = False
            End If
            If rgNotes.EditIndexes.Count > 0 Or rgNotes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If
        End If
    End Sub

    Private Sub UpdateNote(ByVal p_not_id As String, ByVal p_termination_date As String)
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("not_pkg.update_notes", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_NOT_ID", OracleType.Number).Value = p_not_id
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = p_termination_date
            cmd.ExecuteNonQuery()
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
    End Sub

    Private Sub NotesEntry(ByVal p_effective_date As String, ByVal p_review_date As String, ByVal p_comments As String, ByVal p_grp_id As String, ByVal p_not_type_id As String, ByVal p_clm_hdr_id As String, ByVal p_bnk_acc_id As String, ByVal p_pln_clm_info_id As String, ByVal p_pty_id As String, ByVal p_termination_date As String)
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Try
            con.Open()
            cmd = New OracleCommand("not_pkg.notes_entry", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(p_effective_date = "", DBNull.Value, p_effective_date)
            cmd.Parameters.Add("P_REVIEW_DATE", OracleType.DateTime).Value = IIf(p_review_date = "", DBNull.Value, p_review_date)
            cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar).Value = IIf(p_comments = "", DBNull.Value, p_comments)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = IIf(p_grp_id = "", DBNull.Value, p_grp_id)
            cmd.Parameters.Add("P_NOT_TYPE_ID", OracleType.Number).Value = IIf(p_not_type_id = "", DBNull.Value, p_not_type_id)
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(p_clm_hdr_id = "", DBNull.Value, p_clm_hdr_id)
            cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number).Value = IIf(p_bnk_acc_id = "", DBNull.Value, p_bnk_acc_id)
            cmd.Parameters.Add("P_PLN_CLM_INFO_ID", OracleType.Number).Value = IIf(p_pln_clm_info_id = "", DBNull.Value, p_pln_clm_info_id)
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number).Value = IIf(p_pty_id = "", DBNull.Value, p_pty_id)
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = IIf(p_termination_date = "", DBNull.Value, p_termination_date)
            cmd.ExecuteNonQuery()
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
    End Sub

    Protected Sub rgNotes_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgNotes.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgNotes_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgNotes.ItemInserted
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

    Protected Sub rgNotes_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgNotes.ItemUpdated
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

    Protected Sub rgNotes_PreRender(sender As Object, e As System.EventArgs) Handles rgNotes.PreRender
        If rgNotes.MasterTableView.Items.Count <> 0 And rgNotes.MasterTableView.IsItemInserted <> True Then
            If rgNotes.SelectedIndexes.Count = 0 And rgNotes.EditIndexes.Count = 0 Then
                rgNotes.SelectedIndexes.Add(0)
                rgNotes.MasterTableView.Items(0).Selected = True
            End If
        End If

        If hfShowNotFilter.Value = "YES" Then
            rgNotes.AllowFilteringByColumn = True
            If rgNotes.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNotesFilter"), LinkButton).Visible = False
                TryCast(rgNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHideFltr"), LinkButton).Visible = True
            End If

        ElseIf hfShowNotFilter.Value = "NOFILTER" Then
            If rgNotes.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNotesFilter"), LinkButton).Visible = False
            End If
        Else
            If rgNotes.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkNotesFilter"), LinkButton).Visible = True
                TryCast(rgNotes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHideFltr"), LinkButton).Visible = False
            End If
        End If

        If rgNotes.EditIndexes.Count = 1 Or rgNotes.MasterTableView.IsItemInserted Then
            rgNotes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgNotes.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub NotesClearFilter(filtergrid As RadGrid)
        For Each NoteCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf NoteCol Is GridBoundColumn Then
                Dim NoteClmn As GridBoundColumn = TryCast(NoteCol, GridBoundColumn)
                NoteClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub lnkNoteFilter_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lnkAttachFilter As LinkButton = TryCast(sender, LinkButton)
        rgNotes.AllowFilteringByColumn = True
        Dim lnkHideFltr As LinkButton = TryCast(lnkAttachFilter.NamingContainer.FindControl("lnkHideFltr"), LinkButton)
        lnkHideFltr.Visible = True
        hfShowNotFilter.Value = "YES"
        rgNotes.Rebind()
        rwNotes.VisibleOnPageLoad = True
    End Sub

    Protected Sub lnkHideFltr_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lnkHideFltr As LinkButton = TryCast(sender, LinkButton)
        rgNotes.AllowFilteringByColumn = False
        Dim lnkAttachFilter As LinkButton = TryCast(lnkHideFltr.NamingContainer.FindControl("lnkNotesFilter"), LinkButton)
        lnkAttachFilter.Visible = True
        lnkHideFltr.Visible = False
        hfShowNotFilter.Value = "NO"
        rgNotes.Rebind()
        rwNotes.VisibleOnPageLoad = True
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgNotes.MasterTableView.GetColumn("context").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("context").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgNotes.MasterTableView.GetColumn("action_type").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("action_type").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgNotes.MasterTableView.GetColumn("eff_date").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("eff_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgNotes.MasterTableView.GetColumn("term_date").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("term_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgNotes.MasterTableView.GetColumn("comments").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("comments").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgNotes.MasterTableView.GetColumn("context_desc").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("context_desc").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgNotes.MasterTableView.GetColumn("Description").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("Description").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgNotes.MasterTableView.GetColumn("Review_date").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("Review_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgNotes.MasterTableView.GetColumn("creation_date").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("creation_date").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        If rgNotes.MasterTableView.GetColumn("created_by").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("created_by").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgNotes.MasterTableView.GetColumn("Termed_by").CurrentFilterValue = "" Then
            rgNotes.MasterTableView.GetColumn("Termed_by").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        TelerikReport.ShowBlobDirFile(hfParam.Value)
    End Sub
End Class
