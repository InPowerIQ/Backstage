'==========================================================================
'' Purpose: Online Waive Reasons.
''     Who                    When                   What
'' -------------        -------------------       ------------
'' Nivetha P           12-Mar-2020            Initial
''
'==========================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Groups_OnlineWaiveReasons
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim onl_wav_rsn_id As String
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsOnlineWaiveReasons.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

    End Sub
    Public Sub ClearFilterExpression(filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub rgOnlineWaiveReasons_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgOnlineWaiveReasons.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgOnlineWaiveReasons As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton)

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkOnlineShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOnlineFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOnlineWaiveReasons"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkOnlineWaiveReasons"), LinkButton).Style.Add("Cursor", "default")
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkOnlineWaiveReasons As LinkButton = DirectCast(cmdItem.FindControl("lnkOnlineWaiveReasons"), LinkButton)
                lnkOnlineWaiveReasons.Text = "Edit Online Waive Reasons : " + DataBinder.Eval(e.Item.DataItem, "DESCRIPTION".ToString)
                lnkOnlineWaiveReasons.OnClientClick = "return false"
                lnkOnlineWaiveReasons.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkOnlineFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkOnlineShowFilter"), LinkButton).Visible = False

            Else
                btnDelete.OnClientClick = String.Format("return confirm('Are you sure want to delete the Online Waive Reasons - {0}');", TryCast(dataItem.FindControl("lblDescription"), Label).Text)
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgOnlineWaiveReasons.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbDescription"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgOnlineWaiveReasons.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbDescription"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If rgOnlineWaiveReasons.EditIndexes.Count > 0 Or rgOnlineWaiveReasons.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    btnDelete.Visible = False
                End If
            End If
        End If
    End Sub

    Protected Sub rgOnlineWaiveReasons_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgOnlineWaiveReasons.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                onl_wav_rsn_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("onl_wav_rsn_id").ToString
            End If
        End If
        If e.CommandName = "ShowFilter" Then
            rgOnlineWaiveReasons.AllowFilteringByColumn = True
            ClearFilterExpression(rgOnlineWaiveReasons)
            rgOnlineWaiveReasons.Rebind()
            TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgOnlineWaiveReasons.AllowFilteringByColumn = False
            rgOnlineWaiveReasons.Rebind()
            TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).CommandName = "ShowFilter"


        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgOnlineWaiveReasons)
        End If
        If e.CommandName = "Sort" Then
            rgOnlineWaiveReasons.Rebind()
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgOnlineWaiveReasons.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgOnlineWaiveReasons.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If e.CommandName = "InitInsert" Then
            rgOnlineWaiveReasons.AllowFilteringByColumn = False
            ClearFilterExpression(rgOnlineWaiveReasons)
            rgOnlineWaiveReasons.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_description As String = ""
            Dim l_displayseq As String = ""
            Dim l_displayflag As String = ""
            Dim l_mode As String = ""
            Dim l_onl_wav_rsn_id As String = ""
            Dim cbDispFlag As CheckBox = DirectCast(e.Item.FindControl("cbDispFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_displayseq = TryCast(e.Item.FindControl("rntbDisplaySeq"), RadNumericTextBox).Value
                l_displayflag = IIf(cbDispFlag.Checked = True, "Y", "N")
                l_onl_wav_rsn_id = ""
                l_mode = "INSERT"
            ElseIf e.CommandName = "Update" Then
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_displayseq = TryCast(e.Item.FindControl("rntbDisplaySeq"), RadNumericTextBox).Value
                l_displayflag = IIf(cbDispFlag.Checked = True, "Y", "N")
                l_onl_wav_rsn_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("onl_wav_rsn_id").ToString
                l_mode = "UPDATE"
            Else
                l_description = ""
                l_displayseq = ""
                l_displayflag = ""
                l_onl_wav_rsn_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("onl_wav_rsn_id").ToString
                l_mode = "DELETE"
            End If
            rgOnlineWaiveReasons_Insert_Update_Delete(l_onl_wav_rsn_id, l_description, l_displayflag, l_displayseq, l_mode)
        End If
    End Sub
    Protected Sub rgOnlineWaiveReasons_Insert_Update_Delete(ByVal l_onl_wav_rsn_id As String, ByVal l_description As String, ByVal l_displayflag As String, ByVal l_displayseq As String, ByVal l_mode As String)
        Dim errMsg, OnlineWaiveReasons As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            query = " DECLARE                                                                                                                                               " &
                             " l_err_point NUMBER := 0 ;                                                                                                                   " &
                        " BEGIN                                                                                                                                                     " &
                            " IF :P_MODE = 'INSERT' THEN                                                                                                           " &
                                     " l_err_point :=1 ;                                                                                                                            " &
                                 " INSERT INTO online_waive_reasons                                                                                                " &
                                    " (                                                                                                                                                    " &
                                    " description                                                                                                                                     " &
                                    " , display_flag                                                                                                                                 " &
                                    " , display_seq                                                                                                                                  " &
                                    " )                                                                                                                                                    " &
                                 " VALUES                                                                                                                                          " &
                                   " (                                                                                                                                                     " &
                                   " :P_DESCRIPTION                                                                                                                         " &
                                   " , :P_DISPLAY_FLAG                                                                                                                    " &
                                   " , :P_DISPLAY_SEQ                                                                                                                       " &
                                   " )                                                                                                                                                     " &
                                    " RETURNING onl_wav_rsn_id INTO :P_ONL_WAV_RSN_ID;                                                     " &
                           " ELSIF :P_MODE = 'UPDATE' THEN                                                                                                    " &
                                           " l_err_point := 2 ;                                                                                                                     " &
                                           " UPDATE                                                                                                                               " &
                                                " online_waive_reasons                                                                                                        " &
                                           " SET                                                                                                                                       " &
                                               " description     =  :P_DESCRIPTION                                                                                   " &
                                               " , display_flag  =  :P_DISPLAY_FLAG                                                                                " &
                                               " , display_seq   =  :P_DISPLAY_SEQ                                                                                  " &
                                           " WHERE                                                                                                                                 " &
                                              " onl_wav_rsn_id = :P_ONL_WAV_RSN_ID ;                                                                        " &
                            " ELSIF :P_MODE = 'DELETE' THEN                                                                                                    " &
                                           "  l_err_point := 3 ;                                                                                                                        " &
                                           " DELETE FROM online_waive_reasons WHERE onl_wav_rsn_id = :P_ONL_WAV_RSN_ID ;          " &
                             " END IF ;                                                                                                                                                        " &
                            " :P_MESSAGE := 'SUCCESS' ;                                                                                                                         " &
                  " EXCEPTION                                                                                                                                                            " &
                                     " WHEN OTHERS THEN                                                                                                                         " &
                                     " :P_MESSAGE := 'ERROR ' || l_err_point || ' ONLINE WAIVE REASONS-  ' || SQLERRM ;                    " &
                                     " ROLLBACK ;                                                                                                                                        " &
                   " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            OnlineWaiveReasons = New OracleParameter("P_ONL_WAV_RSN_ID", OracleType.Number, 10)
            OnlineWaiveReasons.Direction = ParameterDirection.InputOutput
            If l_onl_wav_rsn_id = "" Then
                OnlineWaiveReasons.Value = DBNull.Value
            Else
                OnlineWaiveReasons.Value = l_onl_wav_rsn_id
            End If
            cmd.Parameters.Add(OnlineWaiveReasons)
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = l_description
            cmd.Parameters.Add("P_DISPLAY_FLAG", OracleType.VarChar, 1).Value = l_displayflag
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 5).Value = IIf(l_displayflag = "", DBNull.Value, l_displayseq)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    onl_wav_rsn_id = OnlineWaiveReasons.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception

            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))

        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgOnlineWaiveReasons_PreRender(sender As Object, e As EventArgs) Handles rgOnlineWaiveReasons.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If onl_wav_rsn_id = "" Then
                If rgOnlineWaiveReasons.Items.Count > 0 And rgOnlineWaiveReasons.EditIndexes.Count = 0 And Not rgOnlineWaiveReasons.MasterTableView.IsItemInserted And rgOnlineWaiveReasons.SelectedIndexes.Count = 0 Then
                    rgOnlineWaiveReasons.Items(0).Selected = True
                    rgOnlineWaiveReasons.SelectedIndexes.Add(0)
                End If
            Else
                If rgOnlineWaiveReasons.MasterTableView.FindItemByKeyValue("onl_wav_rsn_id", Convert.ToDecimal(onl_wav_rsn_id)) IsNot Nothing Then
                    rgOnlineWaiveReasons.MasterTableView.FindItemByKeyValue("onl_wav_rsn_id", Convert.ToDecimal(onl_wav_rsn_id)).Selected = True
                End If
            End If


            If rgOnlineWaiveReasons.AllowFilteringByColumn Then
                TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).CommandName = "RemoveFilter"
                TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineFilter"), LinkButton).Visible = True
            ElseIf Not rgOnlineWaiveReasons.AllowFilteringByColumn Then
                TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgOnlineWaiveReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkOnlineFilter"), LinkButton).Visible = False

            End If
        End If
    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgOnlineWaiveReasons.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgOnlineWaiveReasons.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgOnlineWaiveReasons.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgOnlineWaiveReasons.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class

