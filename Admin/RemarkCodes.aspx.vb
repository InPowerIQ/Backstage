'' Purpose : To  add Remark codes

''      Who                   When                What  
''   ----------             -----------           -------
''  Sahimeenal K            10-Apr-2020           Initial
'==========================================================================
Imports System.Data
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Partial Class Admin_RemarkCodes
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim cig_rem_cod_id As String
    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsRemarkCodes.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
    End Sub
    Public Sub ClearFilterExpression(filterGrid As RadGrid)
        For Each remarkCodeCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf remarkCodeCol Is GridTemplateColumn Then
                Dim remarkCodeClmn As GridTemplateColumn = TryCast(remarkCodeCol, GridTemplateColumn)
                remarkCodeClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Private Sub rgRemarkCodes_ItemDataBound(sender As Object, e As GridItemEventArgs) Handles rgRemarkCodes.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgRemarkCodes As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim imgDelete As ImageButton = TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton)

            '' to hide the new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkInsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddReamrkCodes"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkAddReamrkCodes"), LinkButton).Style.Add("cursor", "default")
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddRemarkCodes As LinkButton = DirectCast(cmdItem.FindControl("lnkAddReamrkCodes"), LinkButton)
                lnkAddRemarkCodes.Text = "Edit Remark Code : " + DataBinder.Eval(e.Item.DataItem, "REMARK_CODE".ToString)
                lnkAddRemarkCodes.OnClientClick = "return false"
                lnkAddRemarkCodes.Style.Add("cursor", "default")
                DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkShowFilter"), LinkButton).Visible = False
            Else
                imgDelete.OnClientClick = String.Format("return confirm('Are you sure you want to delete the Code - {0}?');", TryCast(dataItem.FindControl("lblCode"), Label).Text)
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRemarkCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            ''For tab key purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRemarkCodes.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 3
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If rgRemarkCodes.EditIndexes.Count > 0 Or rgRemarkCodes.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    imgDelete.Visible = False
                End If
            End If
        End If
    End Sub
    Private Sub rgRemarkCodes_ItemCommand(sender As Object, e As GridCommandEventArgs) Handles rgRemarkCodes.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                cig_rem_cod_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("cig_rem_cod_id").ToString()
            End If
        End If
        If e.CommandName = "ShowFilter" Then
            rgRemarkCodes.AllowFilteringByColumn = True
            ClearFilterExpression(rgRemarkCodes)
            rgRemarkCodes.Rebind()
            TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgRemarkCodes.AllowFilteringByColumn = False
            rgRemarkCodes.Rebind()
            TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRemarkCodes)
        End If

        If e.CommandName = "Sort" Then
            rgRemarkCodes.Rebind()
        End If

        ''Not to select other rows when insert or update operation is performed in patricular row
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgRemarkCodes.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgRemarkCodes.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "InitInsert" Then
            rgRemarkCodes.AllowFilteringByColumn = False
            ClearFilterExpression(rgRemarkCodes)
            rgRemarkCodes.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_remarkcode As String = ""
            Dim l_description As String = ""
            Dim l_cig_rem_cod_id As String = ""
            Dim l_mode As String = ""
            If e.CommandName = "PerformInsert" Then
                l_remarkcode = TryCast(e.Item.FindControl("rtbCode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_cig_rem_cod_id = ""
                l_mode = "INSERT"
            ElseIf e.CommandName = "Update" Then
                l_remarkcode = TryCast(e.Item.FindControl("rtbCode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbDescription"), RadTextBox).Text
                l_cig_rem_cod_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("cig_rem_cod_id").ToString
                l_mode = "UPDATE"
            Else
                l_remarkcode = ""
                l_description = ""
                l_cig_rem_cod_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("cig_rem_cod_id").ToString
                l_mode = "DELETE"
            End If
            RemarkCodes_Insert_Update_Delete(l_cig_rem_cod_id, l_remarkcode, l_description, l_mode)
        End If
    End Sub
    Protected Sub RemarkCodes_Insert_Update_Delete(ByVal l_cig_rem_cod_id As String, ByVal l_remarkcode As String, ByVal l_description As String, ByVal l_mode As String)
        Dim errMsg, CigRemCodId As New OracleParameter
        Dim query = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()

            query = " DECLARE                                                   " &
                    "           l_err_point NUMBER := 0  ;                      " &
                    " BEGIN                                                     " &
                    "           IF :P_MODE = 'INSERT' THEN                      " &
                    "                   l_err_point := 1 ;                      " &
                                        " INSERT INTO cigna_remark_codes(       " &
                                        "        remark_code                    " &
                                        "        , payer_eob_message            " &
                                        " )                                     " &
                                        " VALUES(                               " &
                                        "       :P_REMARK_CODE                  " &
                                        "       , :P_DESCRIPTION                " &
                                        " )                                     " &
                                        " RETURNING cig_rem_cod_id INTO :P_CIG_REM_COD_ID ; " &
                    "           ELSIF :P_MODE = 'UPDATE' THEN                           " &
                    "                   l_err_point := 2 ;                              " &
                                        " UPDATE                                        " &
                                        "    cigna_remark_codes                         " &
                                        " SET                                           " &
                                        "     remark_code = :P_REMARK_CODE              " &
                                        "     , payer_eob_message = :P_DESCRIPTION      " &
                                        " WHERE                                         " &
                                        "       cig_rem_cod_id = :P_CIG_REM_COD_ID ;    " &
                    "           ELSIF :P_MODE = 'DELETE' THEN                           " &
                    "                   IF :P_CIG_REM_COD_ID IS NOT NULL THEN           " &
                    "                       l_err_point :=3 ;                           " &
                    "                       DELETE FROM cigna_remark_codes WHERE cig_rem_cod_id = :P_CIG_REM_COD_ID ; " &
                    "                   END IF ;                                        " &
                    "           END IF ;                                                " &
                    "   :P_MESSAGE := 'SUCCESS' ;                                       " &
                    " EXCEPTION                                                         " &
                    "       WHEN OTHERS THEN                                            " &
                    "           :P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE REMARK CODES - ' || SQLERRM ; " &
                    "       ROLLBACK ;                                                                            " &
                    " END ;                                                                                       "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            CigRemCodId = New OracleParameter("P_CIG_REM_COD_ID", OracleType.Number, 10)
            CigRemCodId.Direction = ParameterDirection.InputOutput
            If l_cig_rem_cod_id = "" Then
                CigRemCodId.Value = DBNull.Value
            Else
                CigRemCodId.Value = l_cig_rem_cod_id
            End If
            cmd.Parameters.Add(CigRemCodId)
            cmd.Parameters.Add("P_REMARK_CODE", OracleType.VarChar, 80).Value = l_remarkcode
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 80).Value = l_description
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    cig_rem_cod_id = CigRemCodId.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    Private Sub rgRemarkCodes_PreRender(sender As Object, e As EventArgs) Handles rgRemarkCodes.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If cig_rem_cod_id = "" Then
                If rgRemarkCodes.Items.Count > 0 And rgRemarkCodes.EditIndexes.Count = 0 And Not rgRemarkCodes.MasterTableView.IsItemInserted And rgRemarkCodes.SelectedIndexes.Count = 0 Then
                    rgRemarkCodes.Items(0).Selected = True
                    rgRemarkCodes.SelectedIndexes.Add(0)
                End If
            Else
                If rgRemarkCodes.MasterTableView.FindItemByKeyValue("cig_rem_cod_id", Convert.ToDecimal(cig_rem_cod_id)) IsNot Nothing Then
                    rgRemarkCodes.MasterTableView.FindItemByKeyValue("cig_rem_cod_id", Convert.ToDecimal(cig_rem_cod_id)).Selected = True
                End If
            End If
            If rgRemarkCodes.AllowFilteringByColumn Then
                TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "RemoveFilter"
                TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = True
            ElseIf Not rgRemarkCodes.AllowFilteringByColumn Then
                TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgRemarkCodes.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
            End If
        End If

    End Sub
    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs)
        If rgRemarkCodes.MasterTableView.GetColumn("REMARK_CODE").CurrentFilterFunction = "" Then
            rgRemarkCodes.MasterTableView.GetColumn("REMARK_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRemarkCodes.MasterTableView.GetColumn("PAYER_EOB_MESSAGE").CurrentFilterFunction = "" Then
            rgRemarkCodes.MasterTableView.GetColumn("PAYER_EOB_MESSAGE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
