'================================================================================================================================
' Purpose : To reconcile credit card payments.

'   Who             When           What
'' --------        -------        -------
''  Karthik         04-Nov-15       Intial
''
''  Karthik         05-Jul-16       Revisit.
'' ================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class Account_CreditCardRecon
    Inherits System.Web.UI.Page
    Dim l_conn_str As New ConnString
    Dim con As New OracleConnection
    Dim wsBackStage As New wsBackStage
    Dim cmd As New OracleCommand

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Dim rcbBankAcc As RadComboBox = TryCast(ucBankAccForGrid.FindControl("rcbBankAcc"), RadComboBox)
        rcbBankAcc.OnClientSelectedIndexChanged = "rcbBankAcc_OnClientSelectedIndexChanged"
        rcbBankAcc.OnClientBlur = "rcbBankAcc_OnClientBlur"
        rcbBankAcc.OnClientDropDownOpening = "rcbBankAcc_OnClientDropDownOpening"
        rcbBankAcc.TabIndex = 1
        Dim hfReconFlag As HiddenField = TryCast(ucBankAccForGrid.FindControl("hfReconFlag"), HiddenField)
        Dim hfAccType As HiddenField = TryCast(ucBankAccForGrid.FindControl("hfAccType"), HiddenField)
        hfReconFlag.Value = "Y"
        hfAccType.Value = "CREDIT_CARD"
        con.ConnectionString = l_conn_str.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        If Not Page.IsPostBack Then
            rgChkRegister.DataSource = String.Empty
            rgChkRegister.Rebind()
            rdpDateFrom.SelectedDate = Date.Today
            rdpDateTo.SelectedDate = Date.Today
        End If

    End Sub

    Protected Sub rgChkRegister_BatchEditCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridBatchEditingEventArgs) Handles rgChkRegister.BatchEditCommand
        For Each GridBatchEditingCommand In e.Commands
            Dim newValues As Hashtable = GridBatchEditingCommand.NewValues
            UpdateCheckRegister(newValues("chk_reg_id"), IIf(newValues("RECONCILIATION_DATE").ToString <> "", Format(newValues("RECONCILIATION_DATE"), "dd-MMM-yyyy"), ""))
        Next
        BindCheckRegister()
    End Sub

    Protected Sub rgChkRegister_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgChkRegister.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgChkRegister.AllowFilteringByColumn = True
            ClearFilterExpression(rgChkRegister)
            rgChkRegister.Rebind()
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgChkRegister.AllowFilteringByColumn = False
            rgChkRegister.Rebind()
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgChkRegister)
        End If
        If e.CommandName <> "Update" Then
            BindCheckRegister()
        End If
    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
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

    Protected Sub rgChkRegister_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgChkRegister.PreRender
        If rgChkRegister.DataSource Is Nothing Then
            rgChkRegister.DataSource = String.Empty
            rgChkRegister.Rebind()
        End If
        If rgChkRegister.MasterTableView.GetColumn("CHK_DATE").CurrentFilterValue = "" Then
            rgChkRegister.MasterTableView.GetColumn("CHK_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgChkRegister.MasterTableView.GetColumn("CHECK_AMOUNT").CurrentFilterValue = "" Then
            rgChkRegister.MasterTableView.GetColumn("CHECK_AMOUNT").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgChkRegister.MasterTableView.GetColumn("MEMO").CurrentFilterValue = "" Then
            rgChkRegister.MasterTableView.GetColumn("MEMO").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgChkRegister.MasterTableView.GetColumn("RECONCILIATION_DATE").CurrentFilterValue = "" Then
            rgChkRegister.MasterTableView.GetColumn("RECONCILIATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgChkRegister.MasterTableView.GetColumn("FID_SSN").CurrentFilterValue = "" Then
            rgChkRegister.MasterTableView.GetColumn("FID_SSN").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgChkRegister.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgChkRegister.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgChkRegister.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterValue = "" Then
            rgChkRegister.MasterTableView.GetColumn("FIRST_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If

        If rgChkRegister.AllowFilteringByColumn Then
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgChkRegister.AllowFilteringByColumn Then
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgChkRegister.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lbRecClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rbScreen_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbScreen.Click
        BindCheckRegister()
    End Sub

    Protected Sub BindCheckRegister()
        Dim query As String
        Dim where As String = ""
        Dim daCkhReg As New OracleDataAdapter
        Dim dtChkReg As New DataTable

        If hfBnkAccId.Value <> "" And rdpDateFrom.SelectedDate.ToString <> "" And rdpDateTo.SelectedDate.ToString <> "" And rcbReconType.SelectedValue.ToString <> "" Then
            If rcbReconType.SelectedValue = "CLEARED" Then
                where = " AND cr.reconciliation_date IS NOT NULL " & _
                        " AND cr.reconciliation_date BETWEEN '" & Format(rdpDateFrom.SelectedDate, "dd-MMM-yyyy") & "' AND '" & Format(rdpDateTo.SelectedDate, "dd-MMM-yyyy") & "'"
            ElseIf rcbReconType.SelectedValue = "OUTSTANDING" Then
                where = " AND cr.reconciliation_date IS NULL " & _
                        " AND cr.chk_date BETWEEN '" & Format(rdpDateFrom.SelectedDate, "dd-MMM-yyyy") & "' AND '" & Format(rdpDateTo.SelectedDate, "dd-MMM-yyyy") & "'"
            ElseIf rcbReconType.SelectedValue = "VOID" Then
                where = " AND cr.chk_void_date IS NOT NULL " & _
                        " AND cr.chk_void_date BETWEEN '" & Format(rdpDateFrom.SelectedDate, "dd-MMM-yyyy") & "' AND '" & Format(rdpDateTo.SelectedDate, "dd-MMM-yyyy") & "'"
            Else
                where = " AND cr.chk_date BETWEEN '" & Format(rdpDateFrom.SelectedDate, "dd-MMM-yyyy") & "' AND '" & Format(rdpDateTo.SelectedDate, "dd-MMM-yyyy") & "'"
            End If
        End If

        query = " SELECT " & _
                    " cr.chk_reg_id " & _
                    " ,cr.chk_date " & _
                    " ,NVL(cr.amount_chk, 0)  check_amount " & _
                    " ,cr.memo " & _
                    " ,cr.reconciliation_date " & _
                    " ,p.fid_ssn " & _
                    " ,p.name " & _
                    " ,p.first_name " & _
                " FROM " & _
                    " check_register cr " & _
                    " JOIN parties p ON(p.pty_id=cr.pty_id) " & _
                    " JOIN check_status cs ON (cs.chk_status_id=cr.chk_status_id AND cs.chk_status='PRINTED' ) " & _
                " WHERE " & _
                    " cr.bnk_acc_id = " & hfBnkAccId.Value & _
                    " AND cr.chk_reg_type = 'PAYMENT'" & where & _
                " ORDER BY " & _
                    " cr.chk_number "
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            daCkhReg.SelectCommand = cmd
            daCkhReg.Fill(dtChkReg)
            rgChkRegister.DataSource = dtChkReg
            rgChkRegister.Rebind()
        Catch ex As Exception
            ramPayChkRecon.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dtChkReg.Dispose()
            daCkhReg.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub UpdateCheckRegister(ByVal chk_reg_id As String, ByVal recon_date As String)
        Dim ErrMsg As OracleParameter
        Dim query As String
        query = "BEGIN" & _
                    " UPDATE " & _
                        " check_register cr " & _
                            " SET " & _
                        " cr.reconciliation_date = '" & recon_date & "'" & _
                            " WHERE " & _
                        " cr.chk_reg_id = " & chk_reg_id & ";" & _
                        " :P_MESSAGE := 'SUCCESS' ; " & _
                " EXCEPTION " & _
                    " WHEN OTHERS THEN " & _
                            " :P_MESSAGE := 'ERR===== ' || SQLERRM ; " & _
                            " ROLLBACK ; " & _
                " END ; "
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 4000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            If ErrMsg.Value <> "SUCCESS" Then
                ramPayChkRecon.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            ramPayChkRecon.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub
    
    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfReportName.Value)
    End Sub
End Class
