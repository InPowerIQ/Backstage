'=====================================================================================
'' Purpose : To Update EDI Claim Ref and NPF Amount for CIGNA EDI Claims
''
''       Who              When                What  
''     ----------       -----------           -------
''      Ramsekar.K      17-May-2016           Initial
''
''      Sahimeenal K    25-Mar-2020           To change the datatype of oracleParameter VarChar to Char
''====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Claims_CignaEDIClaimsNPF
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim clmDetID As String
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim ErrMsg As OracleParameter
    Dim daEDI As New OracleDataAdapter
    Dim dsEDI As New System.Data.DataSet

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        sdsClaimHdrs.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsClaimDetails.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            rgEDIDownload.DataSource = ""
            rgEDIDownload.Rebind()
        End If
        rbShowNPF.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub btnClick_Click(sender As Object, e As System.EventArgs) Handles btnClick.Click
        rdfClaimHdrs.Rebind()

        If hfFrmTypCode.Value = "UB92" Then
            rgClaimDetails.MasterTableView.GetColumn("EditClaims").Visible = False
        ElseIf hfFrmTypCode.Value = "HCFA" Then
            rgClaimDetails.MasterTableView.GetColumn("EditClaims").Visible = True
        Else
            rgClaimDetails.MasterTableView.GetColumn("EditClaims").Visible = False
        End If
    End Sub

    Protected Sub rdfClaimHdrs_ItemCommand(sender As Object, e As Telerik.Web.UI.RadDataFormCommandEventArgs) Handles rdfClaimHdrs.ItemCommand

        If e.CommandName = "Update" Then
            If TypeOf e.DataFormItem Is RadDataFormEditableItem Then
                Dim edititem As RadDataFormEditableItem = DirectCast(e.DataFormItem, RadDataFormEditableItem)
                Dim rntbHdrNPFAmount As RadNumericTextBox = TryCast(edititem.FindControl("rntbHdrNPFAmount"), RadNumericTextBox)
                Dim rtbEdiClaimRef As RadTextBox = TryCast(edititem.FindControl("rtbEdiClaimRef"), RadTextBox)
                If hfFrmTypCode.Value = "UB92" Then
                    UpdateClaimHdrs(hfClmHdrId.Value, rntbHdrNPFAmount.Text, rtbEdiClaimRef.Text)
                Else
                    UpdateClaimEDIHdrs(hfClmHdrId.Value, rtbEdiClaimRef.Text)
                End If
            End If
        End If

    End Sub

    Protected Sub rdfClaimHdrs_ItemCreated(sender As Object, e As Telerik.Web.UI.RadDataFormItemEventArgs) Handles rdfClaimHdrs.ItemCreated
        If TypeOf e.Item Is RadDataFormEditableItem Then
            Dim DataformItem As RadDataFormDataItem = DirectCast(e.Item, RadDataFormDataItem)

            If hfFrmTypCode.Value = "UB92" Then
                TryCast(DataformItem.FindControl("lblNPFAmount"), Label).Visible = True
                TryCast(DataformItem.FindControl("rntbHdrNPFAmount"), RadNumericTextBox).Visible = True
                TryCast(DataformItem.FindControl("lblrfvHdrNPFAmount"), Label).Visible = True
                TryCast(DataformItem.FindControl("rfvHdrNPFAmount"), RequiredFieldValidator).Visible = True
                rgClaimDetails.MasterTableView.GetColumn("repriced_rate").Visible = False
                rgClaimDetails.Visible = False
            ElseIf hfFrmTypCode.Value = "HCFA" Then
                rgClaimDetails.MasterTableView.GetColumn("repriced_rate").Visible = True
                TryCast(DataformItem.FindControl("lblNPFAmount"), Label).Visible = False
                TryCast(DataformItem.FindControl("rntbHdrNPFAmount"), RadNumericTextBox).Visible = False
                TryCast(DataformItem.FindControl("lblrfvHdrNPFAmount"), Label).Visible = False
                TryCast(DataformItem.FindControl("rfvHdrNPFAmount"), RequiredFieldValidator).Visible = False
                rgClaimDetails.Visible = True
            Else
                rgClaimDetails.Visible = False
            End If
        End If
    End Sub

    Protected Sub rdfClaimHdrs_PreRender(sender As Object, e As System.EventArgs) Handles rdfClaimHdrs.PreRender
        If rdfClaimHdrs.Items.Count > 0 Then
            rdfClaimHdrs.Items(0).FireCommandEvent("Edit", "")
            rdfClaimHdrs.Rebind()
            rgClaimDetails.Rebind()
        End If
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    Protected Sub UpdateClaimHdrs(ByVal clmHdrId As String, ByVal rntbHdrNPFAmount As String, ByVal rtbEdiClaimRef As String)

        Try
            Dim updateQuery As String = " DECLARE " & _
                                                " l_count NUMBER ; " & _
                                                " BEGIN " & _
                                                        " UPDATE claim_hdrs SET edi_claim_ref = :P_EDI_CLM_REF WHERE clm_hdr_id = :P_CLM_HDR_ID; " & _
                                                            "     SELECT " & _
                                                            "         COUNT(*) " & _
                                                            "     INTO " & _
                                                            "         l_count " & _
                                                            "     FROM " & _
                                                            "         claim_npf " & _
                                                            "     WHERE " & _
                                                            "         clm_hdr_id = :P_CLM_HDR_ID ; " & _
                                                            "     IF l_count = 0 THEN " & _
                                                            "         INSERT INTO claim_npf(clm_hdr_id, repriced_rate) " & _
                                                            "             VALUES (:P_CLM_HDR_ID, :P_REPRICED_RATE) ; " & _
                                                            "     ELSE " & _
                                                            "         UPDATE claim_npf SET repriced_rate = :P_REPRICED_RATE " & _
                                                            "         WHERE clm_hdr_id = :P_CLM_HDR_ID ; " & _
                                                            "     END IF ;" & _
                                                "	:P_MESSAGE := 'SUCCESS'; " & _
                                                " EXCEPTION " & _
                                                    "   WHEN OTHERS THEN " & _
                                                    "       :P_MESSAGE := 'Error in Updating - ' || SQLERRM ; " & _
                                                    "       ROLLBACK; " & _
                                                " END; "

            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(updateQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrId
            cmd.Parameters.Add("P_EDI_CLM_REF", OracleType.VarChar, 50).Value = rtbEdiClaimRef
            cmd.Parameters.Add("P_REPRICED_RATE", OracleType.Number, 12).Value = rntbHdrNPFAmount

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                ramCignaEDIClaims.Alert(ErrMsg.Value.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramCignaEDIClaims.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    Protected Sub UpdateClaimEDIHdrs(ByVal clmHdrId As String, ByVal rtbEdiClaimRef As String)
        Try
            Dim updateQuery As String = " DECLARE " & _
                                                " BEGIN " & _
                                                        " UPDATE claim_hdrs SET edi_claim_ref = :P_EDI_CLM_REF WHERE clm_hdr_id = :P_CLM_HDR_ID; " & _
                                                "	:P_MESSAGE := 'SUCCESS'; " & _
                                                " EXCEPTION " & _
                                                    "   WHEN OTHERS THEN " & _
                                                    "       :P_MESSAGE := 'Error in Updating - ' || SQLERRM ; " & _
                                                    "       ROLLBACK ;" & _
                                                " END; "

            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(updateQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrId
            cmd.Parameters.Add("P_EDI_CLM_REF", OracleType.VarChar, 50).Value = rtbEdiClaimRef

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                ramCignaEDIClaims.Alert(ErrMsg.Value.Replace("""", "'"))
            End If

        Catch ex As Exception
            ramCignaEDIClaims.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgClaimDetails_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimDetails.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                clmDetID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Then
            clmDetID = ""
        End If

        If e.CommandName = "Update" Then
            If hfFrmTypCode.Value = "HCFA" Then
                Dim clmDetKey As String = Convert.ToInt32(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString)
                Dim rntbNPFAmount As RadNumericTextBox = TryCast(e.Item.FindControl("rntbNPFAmount"), RadNumericTextBox)
                UpdateDetailsNPFAmount(clmDetKey, rntbNPFAmount.Value)
            End If
        End If

        If e.CommandName = "ShowFilter" Then
            rgClaimDetails.AllowFilteringByColumn = True
            ClearFilterExpression(rgClaimDetails)
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
            rgClaimDetails.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgClaimDetails.AllowFilteringByColumn = False
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            rgClaimDetails.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgClaimDetails)
        End If
    End Sub

    Protected Sub rgClaimDetails_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimDetails.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgClaimDetails.EditIndexes.Count > 0 Or rgClaimDetails.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditClaims").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("lblHCFANPF"), Label).Text = "Edit Claim Details : " + DataBinder.Eval(e.Item.DataItem, "entered_prc_code").ToString
                Dim lnkShowHideFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkShowHideFilter"), LinkButton)
                lnkShowHideFilter.Visible = False
                Dim lnkClearFilter As LinkButton = DirectCast(cmdItem.FindControl("lnkClearFilter"), LinkButton)
                lnkClearFilter.Visible = False
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgClaimDetails.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgClaimDetails_PreRender(sender As Object, e As System.EventArgs) Handles rgClaimDetails.PreRender
        If clmDetID = "" Then
            If rgClaimDetails.Items.Count > 0 And rgClaimDetails.EditIndexes.Count = 0 And Not rgClaimDetails.MasterTableView.IsItemInserted And rgClaimDetails.SelectedIndexes.Count = 0 Then
                rgClaimDetails.Items(0).Selected = True
                rgClaimDetails.SelectedIndexes.Add(0)
            End If
        Else
            If rgClaimDetails.MasterTableView.FindItemByKeyValue("clm_det_id", Convert.ToDecimal(clmDetID)) IsNot Nothing Then
                rgClaimDetails.MasterTableView.FindItemByKeyValue("clm_det_id", Convert.ToDecimal(clmDetID)).Selected = True
            End If
        End If

        If rgClaimDetails.EditIndexes.Count = 1 Then
            rgClaimDetails.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgClaimDetails.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If rgClaimDetails.AllowFilteringByColumn Then
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgClaimDetails.AllowFilteringByColumn Then
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowHideFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgClaimDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each clmDetCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf clmDetCol Is GridTemplateColumn Then
                Dim clmDetColm As GridTemplateColumn = TryCast(clmDetCol, GridTemplateColumn)
                clmDetColm.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-25-2020 By Sahimeenal K
    Protected Sub UpdateDetailsNPFAmount(ByVal clmDetKey As String, ByVal rntbNPFAmount As String)

        Try
            Dim updateQuery As String = " DECLARE " & _
                                                " l_count NUMBER ; " & _
                                                " BEGIN " & _
                                                "     SELECT " & _
                                                "         COUNT(*) " & _
                                                "     INTO " & _
                                                "         l_count " & _
                                                "     FROM " & _
                                                "         claim_detail_npf " & _
                                                "     WHERE " & _
                                                "         clm_det_id = :P_CLM_DET_ID ; " & _
                                                "     IF l_count = 0 THEN " & _
                                                "         INSERT INTO claim_detail_npf(clm_det_id, repriced_rate) " & _
                                                "             VALUES (:P_CLM_DET_ID, :P_REPRICED_RATE) ; " & _
                                                "     ELSE " & _
                                                "         UPDATE claim_detail_npf SET repriced_rate = :P_REPRICED_RATE " & _
                                                "         WHERE clm_det_id = :P_CLM_DET_ID ; " & _
                                                "     END IF ; " & _
                                                "     :P_MESSAGE := 'SUCCESS'; " & _
                                                " EXCEPTION " & _
                                                "   WHEN OTHERS THEN " & _
                                                "       :P_MESSAGE := 'Error in Updating - ' || SQLERRM ; " & _
                                                "        ROLLBACK ;" & _
                                                " END;  "

            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(updateQuery, con)
            cmd.CommandType = Data.CommandType.Text

            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.Number, 10).Value = clmDetKey
            cmd.Parameters.Add("P_REPRICED_RATE", OracleType.Number, 10).Value = rntbNPFAmount

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            rgClaimDetails.EditIndexes.Clear()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                ramCignaEDIClaims.Alert(ErrMsg.Value.Replace("""", "'"))
            Else
                clmDetID = clmDetKey
            End If

        Catch ex As Exception
            ramCignaEDIClaims.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbShowNPF_Click(sender As Object, e As System.EventArgs) Handles rbShowNPF.Click
        Dim ctrlNum, patientName, svcLine, procCD, repricedRate As New OracleParameter
        Dim count As String
        Dim rtbEdiClaimRef As RadTextBox = TryCast(rdfClaimHdrs.Items(0).FindControl("rtbEdiClaimRef"), RadTextBox)

        If hfFrmTypCode.Value = "HCFA" Then
            Try
                Dim query As String = " SELECT " & _
                                               " COUNT(*) " & _
                                      " FROM " & _
                                               " edi_med " & _
                                      " WHERE " & _
                                               " ctrl_num = '" & rtbEdiClaimRef.Text & "'"

                con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                count = cmd.ExecuteScalar

                If count = 0 Then
                    ramCignaEDIClaims.Alert("EDI# not found")
                Else
                    pop_HCFA_Data()
                End If

            Catch ex As Exception
                ramCignaEDIClaims.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        ElseIf hfFrmTypCode.Value = "UB92" Then
            Try
                Dim query As String = " SELECT " & _
                                          " COUNT(*) " & _
                                 " FROM " & _
                                          " edi_ub92 " & _
                                 " WHERE " & _
                                          " ctrl_num = '" & rtbEdiClaimRef.Text & "'"

                con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                count = cmd.ExecuteScalar

                If count = 0 Then
                    ramCignaEDIClaims.Alert("EDI# not found")
                Else
                    pop_UB92_Data()
                End If

            Catch ex As Exception
                ramCignaEDIClaims.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub pop_HCFA_Data()
        Dim rtbEdiClaimRef As RadTextBox = TryCast(rdfClaimHdrs.Items(0).FindControl("rtbEdiClaimRef"), RadTextBox)
        Try
            Dim HCFAQuery As String = " SELECT " & _
                                            " 	ctrl_num " & _
                                            " 	, pat_last_name || ', ' || pat_first_name patient_name " & _
                                            " 	, svc_line " & _
                                            " 	, proc_cd " & _
                                            " 	, repriced_rate " & _
                                            " FROM " & _
                                            " 	edi_med " & _
                                            " WHERE " & _
                                            " 	ctrl_num = " & rtbEdiClaimRef.Text

            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(HCFAQuery, con)

            daEDI.SelectCommand = cmd
            daEDI.Fill(dsEDI)

            rgEDIDownload.DataSource = dsEDI
            rgEDIDownload.Rebind()

        Catch ex As Exception
            ramCignaEDIClaims.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dsEDI.Dispose()
            daEDI.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub pop_UB92_Data()
        Dim rtbEdiClaimRef As RadTextBox = TryCast(rdfClaimHdrs.Items(0).FindControl("rtbEdiClaimRef"), RadTextBox)
        Try
            Dim UBQuery As String = " SELECT " & _
                                            " 	ctrl_num " & _
                                            " 	, pat_last_name || ', ' || pat_first_name patient_name " & _
                                            " 	, svc_line " & _
                                            " 	, proc_cd " & _
                                            " 	, repriced_rate " & _
                                            " FROM  " & _
                                            " 	edi_ub92 " & _
                                            " WHERE  " & _
                                            " 	ctrl_num = " & rtbEdiClaimRef.Text & _
                                            " 	AND svc_line = 1 "

            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(UBQuery, con)

            daEDI.SelectCommand = cmd
            daEDI.Fill(dsEDI)

            rgEDIDownload.DataSource = dsEDI
            rgEDIDownload.Rebind()

        Catch ex As Exception
            ramCignaEDIClaims.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dsEDI.Dispose()
            daEDI.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgClaimDetails.MasterTableView.GetColumn("dos_from").CurrentFilterValue = "" Then
            rgClaimDetails.MasterTableView.GetColumn("dos_from").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgClaimDetails.MasterTableView.GetColumn("dos_to").CurrentFilterValue = "" Then
            rgClaimDetails.MasterTableView.GetColumn("dos_to").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgClaimDetails.MasterTableView.GetColumn("entered_prc_code").CurrentFilterValue = "" Then
            rgClaimDetails.MasterTableView.GetColumn("entered_prc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgClaimDetails.MasterTableView.GetColumn("amount_charged").CurrentFilterValue = "" Then
            rgClaimDetails.MasterTableView.GetColumn("amount_charged").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgClaimDetails.MasterTableView.GetColumn("repriced_rate").CurrentFilterValue = "" Then
            rgClaimDetails.MasterTableView.GetColumn("repriced_rate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
