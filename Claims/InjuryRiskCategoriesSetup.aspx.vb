'==========================================================================
'' Purpose: Injury Risk Categories.
'' Who                    When               What
'' -----                 ---------          ----------
'' Gayathiri             23-Jan-2019         Initial
''
'' Sahimeenal K          30-Mar-2020         To change the datatype of oracleParameter VarChar to Char
'==========================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Claims_InjuryRiskCategoriesSetup
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim inj_ris_cat_id As String


    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsRiskCategories.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

    End Sub

    Public Sub ClearFilterExpression(filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgRiskCategories_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRiskCategories.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rgRiskCategories As RadGrid = TryCast(sender, RadGrid)
            Dim cmdItem As GridCommandItem = DirectCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
            Dim btnDelete As ImageButton = TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton)

            ' hide add new record button.
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkRiskShowFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRiskFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRiskCategories"), LinkButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("lnkRiskCategories"), LinkButton).Style.Add("Cursor", "default")
            End If


            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkRiskCategories As LinkButton = DirectCast(cmdItem.FindControl("lnkRiskCategories"), LinkButton)
                lnkRiskCategories.Text = "Edit Injury Risk Category :  " + DataBinder.Eval(e.Item.DataItem, "RISK_CODE".ToString)
                lnkRiskCategories.OnClientClick = "return false"
                lnkRiskCategories.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkRiskFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkRiskShowFilter"), LinkButton).Visible = False

            Else
                btnDelete.OnClientClick = String.Format("return confirm('Are you sure you want to delete the Injury Risk Category - {0}?');", TryCast(dataItem.FindControl("lblRiskCode"), Label).Text)
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRiskCategories.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbRiskCode"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            'For Tab key Purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRiskCategories.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item.FindControl("rtbRiskCode"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 5
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 6
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If rgRiskCategories.EditIndexes.Count > 0 Or rgRiskCategories.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    btnDelete.Visible = False
                End If
            End If
        End If
    End Sub

    Protected Sub rgRiskCategories_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRiskCategories.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                inj_ris_cat_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("inj_ris_cat_id").ToString
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgRiskCategories.AllowFilteringByColumn = True
            ClearFilterExpression(rgRiskCategories)
            rgRiskCategories.Rebind()
            TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgRiskCategories.AllowFilteringByColumn = False
            rgRiskCategories.Rebind()
            TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRiskCategories)
        End If

        If e.CommandName = "Sort" Then
            rgRiskCategories.Rebind()
        End If

        ''Not to select other rows when insert or edit operation is performed in a particular row
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgRiskCategories.ClientSettings.Selecting.AllowRowSelect = False

        Else
            rgRiskCategories.ClientSettings.Selecting.AllowRowSelect = True

        End If
        If e.CommandName = "InitInsert" Then
            rgRiskCategories.AllowFilteringByColumn = False
            ClearFilterExpression(rgRiskCategories)
            rgRiskCategories.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_riskcode As String = ""
            Dim l_description As String = ""
            Dim l_displayflag As String = ""
            Dim l_displayseq As String = ""
            Dim l_risk_cat_id As String = ""
            Dim l_mode As String = ""
            Dim cbRiskDispFlag As CheckBox = DirectCast(e.Item.FindControl("cbRiskDispFlag"), CheckBox)
            If e.CommandName = "PerformInsert" Then
                l_riskcode = TryCast(e.Item.FindControl("rtbriskcode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbdescription"), RadTextBox).Text
                l_displayflag = IIf(cbRiskDispFlag.Checked = True, "Y", "N")
                l_displayseq = TryCast(e.Item.FindControl("rntbdisplayseq"), RadNumericTextBox).Value
                l_risk_cat_id = ""
                l_mode = "INSERT"
            ElseIf e.CommandName = "Update" Then
                l_riskcode = TryCast(e.Item.FindControl("rtbriskcode"), RadTextBox).Text
                l_description = TryCast(e.Item.FindControl("rtbdescription"), RadTextBox).Text
                l_displayflag = IIf(cbRiskDispFlag.Checked = True, "Y", "N")
                l_displayseq = TryCast(e.Item.FindControl("rntbdisplayseq"), RadNumericTextBox).Value
                l_risk_cat_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("inj_ris_cat_id").ToString
                l_mode = "UPDATE"

            Else
                l_riskcode = ""
                l_description = ""
                l_displayflag = ""
                l_displayseq = ""
                l_risk_cat_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("inj_ris_cat_id").ToString
                l_mode = "DELETE"
            End If
            RiskCategories_Insert_Update_Delete(l_risk_cat_id, l_riskcode, l_description, l_displayflag, l_displayseq, l_mode)
        End If
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-30-2020 By Sahimeenal K
    Protected Sub RiskCategories_Insert_Update_Delete(ByVal l_risk_cat_id As String, ByVal l_riskcode As String, ByVal l_description As String, ByVal l_displayflag As String, ByVal l_displayseq As String, ByVal l_mode As String)
        Dim errMsg, RiskCateId As New OracleParameter
        Dim query As String = ""
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()

            query = " DECLARE " &
                            "l_err_point NUMBER := 0 ; " &
                    " BEGIN                                                                          " &
                        " IF :P_MODE = 'INSERT' THEN " &
                                " l_err_point := 1 ;" &
                                    " INSERT INTO injury_risk_categories " & _
                                    " (" &
                                        " risk_code                      " &
                                        " , description " &
                                        " , display_flag " &
                                        " , display_seq " &
                                    " ) " &
                                    " VALUES " & _
                                    " ( " &
                                        " :P_RISK_CODE " &
                                        " , :P_DESCRIPTION " &
                                        " , :P_DISPLAY_FLAG " &
                                        " , :P_DISPLAY_SEQ " &
                                    " ) " &
                                " RETURNING INJ_RIS_CAT_ID INTO :P_INJ_RIS_CAT_ID ; " &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                                " l_err_point := 2 ;" &
                                    " UPDATE" &
                                        " injury_risk_categories " &
                                    " SET " &
                                        " risk_code   = :P_RISK_CODE " &
                                        " , description      = :P_DESCRIPTION " &
                                        " , display_flag     = :P_DISPLAY_FLAG " &
                                        " , display_seq  	= :P_DISPLAY_SEQ " &
                                    " WHERE " &
                                        " inj_ris_cat_id = :P_INJ_RIS_CAT_ID ; " &
                        " ELSIF :P_MODE = 'DELETE' THEN " &
                                " l_err_point := 3 ; " &
                                    " DELETE FROM injury_risk_categories WHERE inj_ris_cat_id = :P_INJ_RIS_CAT_ID ; " &
                        " END IF ; " &
                " :P_MESSAGE := 'SUCCESS' ; " &
            " EXCEPTION " &
                    " WHEN OTHERS THEN " &
                    " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE INJURY RISK CATEGORIES-  ' || SQLERRM ; " &
                    " ROLLBACK ; " &
            " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            RiskCateId = New OracleParameter("P_INJ_RIS_CAT_ID", OracleType.Number, 10)
            RiskCateId.Direction = ParameterDirection.InputOutput
            If l_risk_cat_id = "" Then
                RiskCateId.Value = DBNull.Value
            Else
                RiskCateId.Value = l_risk_cat_id
            End If
            cmd.Parameters.Add(RiskCateId)
            cmd.Parameters.Add("P_RISK_CODE", OracleType.VarChar, 20).Value = l_riskcode
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = l_description
            cmd.Parameters.Add("P_DISPLAY_FLAG", OracleType.VarChar, 1).Value = l_Displayflag
            cmd.Parameters.Add("P_DISPLAY_SEQ", OracleType.Number, 3).Value = IIf(l_displayseq = "", DBNull.Value, l_displayseq)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    inj_ris_cat_id = RiskCateId.Value.ToString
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

    Protected Sub rgRiskCategories_PreRender(sender As Object, e As System.EventArgs) Handles rgRiskCategories.PreRender

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If inj_ris_cat_id = "" Then
                If rgRiskCategories.Items.Count > 0 And rgRiskCategories.EditIndexes.Count = 0 And Not rgRiskCategories.MasterTableView.IsItemInserted And rgRiskCategories.SelectedIndexes.Count = 0 Then
                    rgRiskCategories.Items(0).Selected = True
                    rgRiskCategories.SelectedIndexes.Add(0)
                End If
            Else
                If rgRiskCategories.MasterTableView.FindItemByKeyValue("inj_ris_cat_id", Convert.ToDecimal(inj_ris_cat_id)) IsNot Nothing Then
                    rgRiskCategories.MasterTableView.FindItemByKeyValue("inj_ris_cat_id", Convert.ToDecimal(inj_ris_cat_id)).Selected = True
                End If
            End If

            If rgRiskCategories.AllowFilteringByColumn Then
                TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).CommandName = "RemoveFilter"
                TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskFilter"), LinkButton).Visible = True
            ElseIf Not rgRiskCategories.AllowFilteringByColumn Then
                TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgRiskCategories.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkRiskFilter"), LinkButton).Visible = False

            End If

        End If
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgRiskCategories.MasterTableView.GetColumn("RISK_CODE").CurrentFilterValue = "" Then
            rgRiskCategories.MasterTableView.GetColumn("RISK_CODE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRiskCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterValue = "" Then
            rgRiskCategories.MasterTableView.GetColumn("DESCRIPTION").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRiskCategories.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterValue = "" Then
            rgRiskCategories.MasterTableView.GetColumn("DISPLAY_SEQ").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class


