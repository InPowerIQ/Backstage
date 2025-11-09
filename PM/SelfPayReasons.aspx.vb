'===================================================================
'' Purpose : Self Pay Reasons   Setup
''==================================================================
''   Who                    When                        What
''  --------                ------------              --------------
''  Sruthi G            23-Apr-2018                 Initial
''
'' Sruthi   G           21-June-2019                Fixed connection String issue
''
'' KKSri                25-Mar-2020                 Change datatype from 'varchar' to char for oracleparameters with OUTPUT
''
''==================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI

Partial Class PM_SelfPayReasons
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim selfPayReasID As String
    Dim l_connstr As New ConnString
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsSelfPayReasons.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rgSelfPayReasons_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSelfpayReasons.ItemCommand
        Dim edititem As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim mode, SelfPayReasonsID, SelfPayReasonsCode, SelPayReasons As String
        If e.CommandName = "RebindGrid" Then
            rgSelfpayReasons.Rebind()
        End If
        If e.CommandName = "PerformInsert" Then
            mode = "INSERT"
            SelfPayReasonsCode = TryCast(edititem.FindControl("rtbSelfPayReasonsCode"), RadTextBox).Text
            SelPayReasons = TryCast(edititem.FindControl("rtbSelfPayReasons"), RadTextBox).Text
            Insert_Update_Delete("", SelfPayReasonsCode, SelPayReasons, mode)
        ElseIf e.CommandName = "Delete" Then
            SelfPayReasonsID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("selfpay_rea_id").ToString
            mode = "DELETE"
            Insert_Update_Delete(SelfPayReasonsID, "", "", mode)
        End If
        If e.CommandName = "ShowFilter" Then
            rgSelfpayReasons.AllowFilteringByColumn = True
            SelfPayReasonsClearFilter(rgSelfpayReasons)
            rgSelfpayReasons.Rebind()
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfpayReasonsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfPayreasonsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgSelfpayReasons.AllowFilteringByColumn = False
            rgSelfpayReasons.Rebind()
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfPayreasonsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfPayreasonsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            SelfPayReasonsClearFilter(rgSelfpayReasons)
        End If
    End Sub

    Private Sub Insert_Update_Delete(ByVal SelfPayReasonsID As String, ByVal SelfPayReasonsCode As String, ByVal SelfPayReasons As String, ByVal mode As String)
        Dim l_OracleConnStr As New ConnString
        Dim ErrMsg, SelfPayReaID As New OracleParameter
        Dim query As String = ""

        Try
            con.ConnectionString = (l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            query = " DECLARE" & _
                           " l_err_point    NUMBER := 0 ;" & _
                    " BEGIN " & _
                        " IF :P_MODE = 'INSERT' THEN " & _
                            " l_err_point := 1 ; " & _
                            " INSERT INTO " &
                                " selfpay_reasons ( " & _
                                    " reason_code " & _
                                    " , reason " & _
                                " ) " & _
                                " VALUES( " & _
                                    "  :P_REASON_CODE " & _
                                    " , :P_REASON " & _
                                " )" & _
                                " RETURNING " & _
                                    " selfpay_rea_id " & _
                                " INTO " & _
                                    " :P_SELFPAY_REA_ID ; " & _
                        " ELSIF :P_MODE = 'DELETE' THEN " & _
                            " l_err_point := 2 ; " & _
                            " DELETE FROM selfpay_reasons WHERE selfpay_rea_id = :P_SELFPAY_REA_ID ; " & _
                        " END IF ; " & _
                        " :P_MESSAGE := 'SUCCESS' ;" & _
                    " EXCEPTION " & _
                        " WHEN OTHERS THEN" & _
                            " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN SELFPAY_REASONS - ' || SQLERRM ; " & _
                            " ROLLBACK ;" & _
                    " END ; "
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            SelfPayReaID = New OracleParameter("P_SELFPAY_REA_ID", OracleType.Number, 10)
            SelfPayReaID.Direction = Data.ParameterDirection.InputOutput

            If mode = "DELETE" Then
                SelfPayReaID.Value = SelfPayReasonsID
            Else
                SelfPayReaID.Value = DBNull.Value
            End If
            cmd.Parameters.Add(SelfPayReaID)

            cmd.Parameters.Add("P_REASON_CODE", OracleType.VarChar, 20).Value = IIf(SelfPayReasonsCode <> "", SelfPayReasonsCode, DBNull.Value)
            cmd.Parameters.Add("P_REASON", OracleType.VarChar, 125).Value = IIf(SelfPayReasons <> "", SelfPayReasons, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)   ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrMsg.Value.ToString())
            Else
                rgSelfpayReasons.Rebind()
                If mode = "DELETE" Then
                    selfPayReasID = ""
                Else
                    selfPayReasID = SelfPayReaID.Value
                End If
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString().Replace("""", "'"))
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
    End Try
    End Sub

    Protected Sub rgSelfPayReasons_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSelfpayReasons.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        If TypeOf e.Item Is GridDataItem Then

            Dim cmdItem As GridCommandItem = DirectCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)

            If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
            End If

            If rgSelfpayReasons.EditIndexes.Count > 0 Or rgSelfpayReasons.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                End If
            End If
            rgSelfpayReasons.MasterTableView.GetColumn("EditCommandColumn").Visible = False

            If rgSelfpayReasons.EditIndexes.Count > 0 Or rgSelfpayReasons.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("Delete").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                Dim LinkButton As LinkButton = DirectCast(cmdItem.FindControl("lbSelfPayReason"), LinkButton)
                DirectCast(cmdItem.FindControl("ibSelfPayReasons"), ImageButton).Visible = False
                LinkButton.Text = "Add Self Pay Reason"
                LinkButton.OnClientClick = "return false"
                LinkButton.Style.Add("Cursor", "none")
                rgSelfpayReasons.MasterTableView.GetColumn("EditCommandColumn").Visible = True
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgSelfpayReasons.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbSelfPayReasonsCode As RadTextBox = TryCast(edititem.FindControl("rtbSelfPayReasonsCode"), RadTextBox)
                rtbSelfPayReasonsCode.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

        End If
    End Sub
    Protected Sub SelfPayReasonsClearFilter(ByVal filterGrid As RadGrid)
        For Each ProviderCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf ProviderCol Is GridTemplateColumn Then
                Dim ProviderClmn As GridTemplateColumn = TryCast(ProviderCol, GridTemplateColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
            If TypeOf ProviderCol Is GridBoundColumn Then
                Dim ProviderClmn As GridBoundColumn = TryCast(ProviderCol, GridBoundColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    Protected Sub rgSelfPayReasons_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSelfpayReasons.PreRender
        If selfPayReasID <> "" Then
            If rgSelfpayReasons.MasterTableView.FindItemByKeyValue("selfpay_rea_id", Convert.ToDecimal(selfPayReasID)) IsNot Nothing Then
                rgSelfpayReasons.MasterTableView.FindItemByKeyValue("selfpay_rea_id", Convert.ToDecimal(selfPayReasID)).Selected = True
            End If
        ElseIf rgSelfpayReasons.SelectedValue Is Nothing And rgSelfpayReasons.Items.Count > 0 Then
            rgSelfpayReasons.MasterTableView.Items(0).Selected = True
        End If

        If rgSelfpayReasons.AllowFilteringByColumn Then
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfPayreasonsShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfPayreasonsShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgSelfpayReasons.AllowFilteringByColumn Then
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfPayreasonsShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfpayreasonsShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSelfpayReasons.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkSelfPayreasonsClearFilter"), LinkButton).Visible = False
        End If
    End Sub
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

