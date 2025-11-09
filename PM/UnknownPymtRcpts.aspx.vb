'=====================================================================================
'' Purpose : To create unknown payment receipts.

''   Who                    When                    What  
'' ----------              -----------             -------
'' Balkis,                 13-July-2016             Initial
'' Santhi
''
''Nathiya                 22-Mar-2018               Added new Payment Type (CREDITCARD).
''
'' Sridevi                  14-Mar-2019             Changed report calling procedure
''
''Miranda,Mohana          07-Apr-2020                Changed to Char datatype for the output oracle parameter for cloud migration
'=========================================================================================================================================================

Imports System.Data.OracleClient
Imports System.Data
Imports Telerik.Web.UI

Partial Class PM_UnknownPymtRcpts
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        TryCast(ucReceiptBatch.FindControl("hfMode"), HiddenField).Value = "Claim"
        edsReceipts.ConnectionString = l_connStr.GetConnString(Session("Username"), Session("login_pwd"), Session("login_db"), "PMReceiptModel")
    End Sub

    Protected Sub rgReceipts_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReceipts.ItemCommand

        If e.CommandName = "ShowFilter" Then
            rgReceipts.AllowFilteringByColumn = True
            ReceiptClearFilter(rgReceipts)

            rgReceipts.Rebind()
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf e.CommandName = "RemoveFilter" Then
            rgReceipts.AllowFilteringByColumn = False
            rgReceipts.Rebind()
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "ShowFilter"

        ElseIf e.CommandName = "ClearFilter" Then
            rgReceipts.MasterTableView.FilterExpression = ""
            ReceiptClearFilter(rgReceipts)
            rgReceipts.DataSourceID = edsReceipts.ID
            rgReceipts.Rebind()

        ElseIf e.CommandName = "RebindGrid" Then
            rgReceipts.Rebind()
        End If
    End Sub

    Protected Sub ReceiptClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridTemplateColumn Then
                Dim Clumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Clumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgReceipts_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgReceipts.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim imgBtnAttach As ImageButton = TryCast(e.Item.FindControl("imgbtnAttach"), ImageButton)
            imgBtnAttach.OnClientClick = String.Format("return imgbtnAttach_OnClientClick(this, '{0}','{1}');", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("PM_REC_ID"))
        End If
    End Sub

    Protected Sub rgReceipts_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgReceipts.PreRender

        If rgReceipts.AllowFilteringByColumn Then
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "RemoveFilter"

        ElseIf Not rgReceipts.AllowFilteringByColumn Then
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReceipts.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkQueClearFilter"), LinkButton).Visible = False
        End If
    End Sub


    Protected Sub edsReceipts_Selecting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsReceipts.Selecting

        If hfRcptBatID.Value = "" Then
            e.DataSource.Where = "it.PM_REC_ID=0"
        End If

        If hfRcptBatID.Value <> "" Then
            If rgReceipts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where = l_connStr.GenerateWhereClause(rgReceipts, e.DataSource.Where).ToUpper
            End If

            If rgReceipts.MasterTableView.FilterExpression <> "" Then
                e.DataSource.Where += " AND it.PM_REC_BCH_ID= " & hfRcptBatID.Value & " AND (it.STATUS = 'NEW' OR it.STATUS = 'VERIFIED') AND it.OPEN_AMOUNT > 0 "
            Else
                e.DataSource.Where = " it.PM_REC_BCH_ID= " & hfRcptBatID.Value & " AND (it.STATUS = 'NEW' OR it.STATUS = 'VERIFIED') AND it.OPEN_AMOUNT > 0 "
            End If
        End If
    End Sub

    Protected Sub btnRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebind.Click
        If hfMode.Value = "Create_Record" Then
            hfMode.Value = ""
            Dim con As New OracleConnection
            Dim cmd As New OracleCommand
            Dim errMsg As OracleParameter

            Try
                con.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
                Dim AttQuery As String = " SELECT count(*) FROM attachments WHERE pm_rec_id = " & rgReceipts.MasterTableView.GetSelectedItems(0).GetDataKeyValue("PM_REC_ID")
                con.Open()
                cmd = New OracleCommand(AttQuery, con)
                Dim count As String = cmd.ExecuteScalar.ToString
                If count = 0 Then
                    RadAjaxManager.GetCurrent(Me).Alert("Cannot Forward this Receipt, because this receipt doesn't have an attachment.")
                Else
                    Dim query As String = " DECLARE " & _
                                                " l_old_receipt_amount  NUMBER ; " & _
                                                " l_payment_type        VARCHAR2(10); " & _
                                                " l_document_num        VARCHAR2(20); " & _
                                                " l_pm_rec_bch_id       number; " & _
                                                " l_era_flag	        VARCHAR2(1); " & _
                                                " l_ins_car_id	        number; " & _
                                                " l_grp_id	            number; " & _
                                                " l_pm_ins_car_id	    number; " & _
                                                " l_new_pm_rec_id       NUMBER ; " & _
                                                " l_exp_file_name       VARCHAR2(4000) ; " & _
                                                " l_edi_era_id	        NUMBER ; " & _
                                                " l_session_id	        NUMBER ; " & _
                                                " l_att_typ_id          NUMBER ; " & _
                                                " l_msg                 VARCHAR2(4000) ; " & _
                                                " l_dest_file_name      VARCHAR2(100) ; " & _
                                         " BEGIN " & _
                                                " SELECT " & _
                                                        " amount " & _
                                                        " ,payment_type " & _
                                                        " ,document_num " & _
                                                        " ,pm_rec_bch_id  " & _
                                                        " ,era_flag " & _
                                                        " ,ins_car_id " & _
                                                        " ,grp_id " & _
                                                        " ,pm_ins_car_id " & _
                                                " INTO " & _
                                                        " l_old_receipt_amount " & _
                                                        " ,l_payment_type " & _
                                                        " ,l_document_num " & _
                                                        " ,l_pm_rec_bch_id " & _
                                                        " ,l_era_flag " & _
                                                        " ,l_ins_car_id " & _
                                                        " ,l_grp_id " & _
                                                        " ,l_pm_ins_car_id " & _
                                                " FROM " & _
                                                        " pm_receipts " & _
                                                " WHERE	" & _
                                                        " pm_rec_id = :P_PM_REC_ID ; " & _
                                                " " & _
                                                " /* Checking whether the whole amount need to be seperated */ " & _
                                                " /*    If Yes, Just Update old receipt status to REQ_FWD */ " & _
                                                " /*    Else, Create New receipt and copy correspondences */ " & _
                                                " IF l_old_receipt_amount = :P_AMOUNT THEN " & _
                                                "   /* Update old receipt status to REQ_FWD */" & _
                                                "   UPDATE pm_receipts SET status = 'REQ_FWD' WHERE pm_rec_id = :P_PM_REC_ID ; " & _
                                                " ELSE " & _
                                                    " /* Create New receipt */ " & _
                                                    " INSERT INTO " & _
                                                            " pm_receipts( " & _
                                                                    " payment_type " & _
                                                                    " , document_num " & _
                                                                    " , pm_rec_bch_id " & _
                                                                    " , amount " & _
                                                                    " , status " & _
                                                                    " , era_flag " & _
                                                                    " , ins_car_id " & _
                                                                    " , grp_id " & _
                                                                    " , pm_ins_car_id " & _
                                                            " ) " & _
                                                            " VALUES ( " & _
                                                                    " l_payment_type " & _
                                                                    " , l_document_num " & _
                                                                    " , l_pm_rec_bch_id " & _
                                                                    " , :P_AMOUNT " & _
                                                                    " , 'REQ_FWD' " & _
                                                                    " , l_era_flag " & _
                                                                    " , l_ins_car_id " & _
                                                                    " , l_grp_id " & _
                                                                    " , l_pm_ins_car_id " & _
                                                            " ) " & _
                                                    " RETURNING " & _
                                                        " pm_rec_id " & _
                                                    " INTO " & _
                                                        " l_new_pm_rec_id ; " & _
                                                    " " & _
                                                    " /* Reducing the seperated amount from Old receipt */ " & _
                                                    " UPDATE " & _
                                                            " pm_receipts " & _
                                                    " SET " & _
                                                            " amount = amount - :P_AMOUNT " & _
                                                    " WHERE " & _
                                                            " pm_rec_id = :P_PM_REC_ID ; " & _
                                                    " /* Correspondence copying - Attachment part */ " & _
                                                    " FOR att_rec IN ( " & _
                                                        " SELECT att_id, description, att_typ_id FROM attachments WHERE pm_rec_id = :P_PM_REC_ID " & _
                                                    " ) " & _
                                                    " LOOP " & _
                                                        " l_exp_file_name := NULL ; " & _
                                                        " /* -- Exporting attachment to BLOB DIR */ " & _
                                                        " att_pkg.export_attachment(att_rec.att_id, l_exp_file_name) ; " & _
                                                        " /* -- Importing attachment to the new receipt */ " & _
                                                        " att_pkg.import_attachment ( " & _
                                                            " P_FILE_NAME	    => l_exp_file_name " & _
                                                            " , P_DESCRIPTION	=> att_rec.description " & _
                                                            " , P_ATT_TYP_ID	=> att_rec.att_typ_id " & _
                                                            " , P_PM_REC_ID	    => l_new_pm_rec_id " & _
                                                        " ) ; " & _
                                                    " END LOOP ; " & _
                                                    " " & _
                                                    " /* Correspondence copying - ERA Part */ " & _
                                                    " BEGIN " & _
                                                    "   SELECT edi_era_id INTO l_edi_era_id FROM edi_eras WHERE pm_rec_id = :P_PM_REC_ID ; " & _
                                                    " EXCEPTION " & _
                                                    "   WHEN OTHERS THEN " & _
                                                    "       l_edi_era_id := NULL ; " & _
                                                    " END ; " & _
                                                    " IF l_edi_era_id IS NOT NULL THEN " & _
                                                    "   SELECT userenv('sessionid') INTO l_session_id FROM DUAL ; " & _
                                                    "   /* -- Running telerik report for ERA and storing in Blob Dir */ " & _
                                                    "   telerik_rep_pkg.run_trdx_report( " & _
                                                    "       P_DB_USER_ID		    => :P_DB_USER_ID " & _
                                                    "       , P_DB_NAME		        => :P_DB_NAME " & _
                                                    "       , P_DB_PASSWORD		    => :P_DB_PASSWORD " & _
                                                    "       , P_REPORT_NAME		    => 'Report_ERA' " & _
                                                    "       , P_PARAM_LIST		    => '+P_EDI_ERA_ID=' || l_edi_era_id " & _
                                                    "       , P_RPT_SOURCE          => 'BS'" & _
                                                    "       , P_DEST_FILE_FORMAT	=> 'PDF' " & _
                                                    "       , P_MESSAGE		        => l_msg " & _
                                                    "       , P_DEST_FILE_NAME      => l_dest_file_name " & _
                                                    "   ) ; " & _
                                                    "   IF l_msg <> 'SUCCESS' THEN " & _
                                                    "       :P_MESSAGE := 'PROBLEM IN CREATING ERA REPORT - ' || l_msg ; " & _
                                                    "       RETURN ; " & _
                                                    "   END IF ; " & _
                                                    "   SELECT att_typ_id INTO l_att_typ_id FROM attachment_types WHERE att_typ_code = 'CLM_CORRES' ; " & _
                                                    "   /* -- Importing attachment to the new receipt */ " & _
                                                    "   att_pkg.import_attachment ( " & _
                                                    "       P_FILE_NAME	        => l_dest_file_name " & _
                                                    "       , P_DESCRIPTION	    => 'ERA Claim Correspondence' " & _
                                                    "       , P_ATT_TYP_ID	    => l_att_typ_id " & _
                                                    "       , P_PM_REC_ID	    => l_new_pm_rec_id " & _
                                                    "   ) ; " & _
                                                    " END IF ; " & _
                                                " END IF ; " & _
                                                " :P_MESSAGE := 'SUCCESS' ; " & _
                                            " EXCEPTION " & _
                                                " WHEN OTHERS THEN " & _
                                                    " :P_MESSAGE := SQLERRM; " & _
                                                    " ROLLBACK ; " & _
                                            " END ; "

                    cmd = New OracleCommand(query, con)
                    cmd.CommandType = CommandType.Text
                    cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = rgReceipts.MasterTableView.GetSelectedItems(0).GetDataKeyValue("PM_REC_ID")
                    cmd.Parameters.Add("P_AMOUNT", OracleType.Double, 15).Value = rntbSepAmt.Text
                    cmd.Parameters.Add("P_DB_USER_ID", OracleType.VarChar, 40).Value = Session("UserName")
                    cmd.Parameters.Add("P_DB_NAME", OracleType.VarChar, 40).Value = Session("login_db")
                    cmd.Parameters.Add("P_DB_PASSWORD", OracleType.VarChar, 40).Value = Session("login_pwd")
                    errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                    errMsg.Direction = ParameterDirection.Output
                    cmd.Parameters.Add(errMsg)
                    cmd.ExecuteNonQuery()
                    errMsg.Value = errMsg.Value.ToString().Trim()
                    If errMsg.Value <> "SUCCESS" Then
                        RadAjaxManager.GetCurrent(Me).Alert(errMsg.ToString.Replace("""", "'"))
                    Else
                        RadAjaxManager.GetCurrent(Me).Alert("Forwarded successfully")
                    End If
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
                ramUnknownPymtRcpts.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        rgReceipts.Rebind()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgReceipts.MasterTableView.GetColumn("INS_CARR_NAME").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("INS_CARR_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("GRP_NAME").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("GRP_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("PAYMENT_TYPE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("ERA_FLAG").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ERA_FLAG").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("DOCUMENT_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReceipts.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("OPEN_AMOUNT").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReceipts.MasterTableView.GetColumn("ACCOUNTING_MEMO").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("ACCOUNTING_MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("BILLING_MEMO").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("PM_REC_BCH_DATE").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("PM_REC_BCH_DATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReceipts.MasterTableView.GetColumn("PM_REC_BCH_DESC").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("PM_REC_BCH_DESC").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("INS_CARR_ADDRESS_1").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("INS_CARR_ADDRESS_1").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("INS_CARR_ADDRESS_2").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("INS_CARR_ADDRESS_2").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("INS_CARR_CITY").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("INS_CARR_CITY").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("INS_CARR_STATE").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("INS_CARR_STATE").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgReceipts.MasterTableView.GetColumn("INS_CARR_ZIP").CurrentFilterValue = "" Then
            rgReceipts.MasterTableView.GetColumn("INS_CARR_ZIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
