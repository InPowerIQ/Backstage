'================================================================================================================================
' Purpose : To add Benefit Verifications.

' Who              When           What
''--------        -------        -------
''Siddharth                     Intial

''================================================================================================================================
' Grid used
' 1. rgBenefit - EntityDataSource - edsBenefitVerifications, edsAccLevel, edsResponseCodes, edsBenefitCodes, edsPosCode.

'================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Drawing

Partial Class Tools_ucBenefitVerification
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_Current_Ben_ver_id As String
    Dim Ben_id, Ben_code, Count As New OracleParameter
    Dim l_Proc_code As String = ""
    Dim l_Pos_code As String = ""
    Dim l_Dxcodes As String = ""
    Dim allow_benefit As String = ""
    Dim l_Benefit As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        edsAccLevel.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        edsBenefitCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        edsBenefitVerifications.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        sdsPosCode.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        edsResponseCodes.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        sdsCsSuggBenCodes.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con

            cmd.CommandText = " SELECT " & _
                                           " COUNT(*) " & _
                                " FROM " & _
                                           " user_role_privs  u " & _
                               " WHERE " & _
                                          " username = USER " & _
                                          " AND granted_role in ('ECS_CUSTOMER_SERVICE') " & _
                                          " AND NOT EXISTS (SELECT 1 FROM user_role_privs WHERE username = u.username AND  " & _
                                            "  granted_role IN ('ECS_SUPER_USER', 'ECS_ENROLL_FULL', 'ECS_ENROLL_ADMN')) "

            con.Open()
            allow_benefit = cmd.ExecuteScalar.ToString
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If Request("Context") = "View" And allow_benefit <> "0" Then
            rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitEditColumn").Visible = True
            rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitDeletecolumn").Visible = True
        ElseIf Request("Context") = "View" And allow_benefit = "0" Then
            rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitEditColumn").Visible = False
            rgBenefit.MasterTableView.Columns.FindByUniqueName("BenefitDeletecolumn").Visible = False
        End If
    End Sub

    Protected Sub edsBenefitVerifications_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenefitVerifications.Inserted
        l_Current_Ben_ver_id = TryCast(e.Entity, CustServiceModel.CUST_BENEFIT_VERIFICATIONS).BEN_VER_ID


        hfProcCode.Value = DirectCast(e.Entity, CustServiceModel.CUST_BENEFIT_VERIFICATIONS).ENTERED_PROC_CODE
        hfPosCode.Value = DirectCast(e.Entity, CustServiceModel.CUST_BENEFIT_VERIFICATIONS).ENTERED_POS_CODE
        hfDxCodes.Value = DirectCast(e.Entity, CustServiceModel.CUST_BENEFIT_VERIFICATIONS).ENTERED_DX_CODE
        l_Benefit = TryCast(e.Entity, CustServiceModel.CUST_BENEFIT_VERIFICATIONS).BEN_VER_ID

        Dim rcbSuggBenCode As RadComboBox = TryCast(rgBenefit.MasterTableView.GetInsertItem().FindControl("rcbSuggBenCode"), RadComboBox)

        Try
            Dim sQuery As String = " DECLARE " & _
                                                   " l_rel_code	relationship_types.rel_code%TYPE ; " & _
                                                   " l_age               NUMBER ; " & _
                                                   " l_pln_clm_info_id   NUMBER ; " & _
                                                   " l_ben_sch_id        NUMBER ; " & _
                                                   " l_cnt               NUMBER ; " & _
                                                   " l_gender           VARCHAR2(5) ;" & _
                                       " BEGIN " & _
                                                   " DELETE FROM cs_sugg_ben_codes WHERE ben_ver_id = :P_BEN_VER_ID; " & _
                                                   " /* Find the age of the party */ " & _
                                                   " l_age := bil_pkg.get_age_pty ( :P_CUST_PTY_ID, TRUNC(SYSDATE)); " & _
                                                   " /* Get the Current Medical Plan ID for this party */ " & _
                                                      " FOR rec IN  " & _
                                                                    " (SELECT " & _
                                                                              " pci.pln_clm_info_id " & _
                                                                              " , pci.ben_sch_id " & _
                                                                       " FROM " & _
                                                                              " plan_participants            pp " & _
                                                                              " , plans                      p " & _
                                                                              " , plan_types                 pt " & _
                                                                              " , plan_claim_info            pci " & _
                                                                      " WHERE " & _
                                                                              " pp.pty_id = :P_CUST_PTY_ID " & _
                                                                              " AND pp.pln_id = p.pln_id " & _
                                                                              " AND p.pln_typ_id = pt.pln_typ_id " & _
                                                                              " AND pt.pln_typ_code = 'MEDICAL' " & _
                                                                              " AND p.pln_id = pci.pln_id " & _
                                                                              " AND pp.effective_date <= NVL(pp.termination_date, pp.effective_date) " & _
                                                                              " AND TRUNC(SYSDATE) BETWEEN pp.effective_date AND NVL(pp.termination_date, p.termination_date) " & _
                                                                   " ORDER BY " & _
                                                                              " pp.effective_date DESC ) LOOP " & _
                                                                              " l_pln_clm_info_id := rec.pln_clm_info_id ; " & _
                                                                              " l_ben_sch_id := rec.ben_sch_id ; " & _
                                                                              " EXIT; " & _
                                                              " END LOOP rec; " & _
                                                                              " IF :P_CUST_PTY_ID = :P_PTY_ID THEN " & _
                                                                                         " l_rel_code := 'SELF' ; " & _
                                                                                  " ELSE " & _
                                                                                         " SELECT rt.rel_code INTO l_rel_code " & _
                                                                                         " FROM party_relationships pr, relationship_types rt " & _
                                                                                         " WHERE pr.principal_pty_id = :P_PTY_ID " & _
                                                                                         " AND pr.related_pty_id = :P_CUST_PTY_ID " & _
                                                                                         " AND pr.rel_typ_id = rt.rel_typ_id ; " & _
                                                                              " END IF ; " & _
                                            " SELECT pty.gender INTO l_gender FROM parties pty WHERE pty.pty_id = :P_PTY_ID ; " & _
                                            " ben_rul_pkg.cs_benefit_coder " & _
                                                                             " ( P_BEN_VER_ID      => :P_BEN_VER_ID " & _
                                                                             " , P_PRC_CODE        => :P_PROC_CODE " & _
                                                                             " , P_POS_CODE        => :P_POS_CODE " & _
                                                                             " , P_DX_CODE         => :P_DX_CODES " & _
                                                                             " , P_AGE             => l_age " & _
                                                                             " , P_GENDER          => l_gender " & _
                                                                             " , P_REL_CODE        => l_rel_code " & _
                                                                             " , P_PLN_CLM_INFO_ID => l_pln_clm_info_id " & _
                                                                             " , P_BEN_SCH_ID      => l_ben_sch_id); " & _
                                                                  " /* If there is only one benefit code, update the benefit code */ " & _
                                                                                " SELECT " & _
                                                                                         " count(*) " & _
                                                                                  " INTO " & _
                                                                                         " l_cnt " & _
                                                                                  " FROM " & _
                                                                                         " cs_sugg_ben_codes " & _
                                                                                 " WHERE " & _
                                                                                         " ben_ver_id = :P_BEN_VER_ID ; " & _
                                                                                 " IF l_cnt = 1 THEN " & _
                                                                                         " SELECT " & _
                                                                                                  " csbc.ben_id " & _
                                                                                                  " , bc.ben_code " & _
                                                                                           " INTO " & _
                                                                                                  " :P_BEN_ID " & _
                                                                                                  " , :P_BEN_CODE " & _
                                                                                           " FROM " & _
                                                                                                  " cs_sugg_ben_codes csbc " & _
                                                                                                  " , benefit_codes bc " & _
                                                                                          " WHERE " & _
                                                                                                  " ben_ver_id = :P_BEN_VER_ID " & _
                                                                                                  " AND bc.ben_id = csbc.ben_id ; " & _
                                                                                " END IF ; " & _
                                      " /* Apply color to the button based on the count */ " & _
                                      " :P_CLR_CNT := l_cnt ; " & _
                            " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " ROLLBACK ; " & _
                                      " END ; "

            con.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CUST_PTY_ID", OracleType.Int32).Value = hfPtyID.Value
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = hfEmpPtyId.Value
            cmd.Parameters.Add("P_BEN_VER_ID", OracleType.Int32).Value = l_Current_Ben_ver_id
            cmd.Parameters.Add("P_PROC_CODE", OracleType.VarChar).Value = IIf(hfProcCode.Value = "", DBNull.Value, hfProcCode.Value)
            cmd.Parameters.Add("P_POS_CODE", OracleType.VarChar).Value = IIf(hfPosCode.Value = "", DBNull.Value, hfPosCode.Value)
            cmd.Parameters.Add("P_DX_CODES", OracleType.VarChar).Value = IIf(hfDxCodes.Value = "", DBNull.Value, hfDxCodes.Value)


            Ben_id = New OracleParameter("P_BEN_ID", OracleType.Int32, 10)
            Ben_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Ben_id)

            Ben_code = New OracleParameter("P_BEN_CODE", OracleType.VarChar, 10)
            Ben_code.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Ben_code)

            Count = New OracleParameter("P_CLR_CNT", OracleType.Int32, 20)
            Count.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Count)

            cmd.ExecuteNonQuery()

            If Ben_id.Value.ToString <> "" Then
                If Not rcbSuggBenCode Is Nothing Then
                    If Not rcbSuggBenCode.FindItemByValue(Ben_id.Value) Is Nothing Then
                        rcbSuggBenCode.FindItemByValue(Ben_id.Value).Selected = True
                    End If
                End If
            End If

            If Count.Value > 0 Then
                rcbSuggBenCode.BackColor = Drawing.Color.Yellow
            Else
                rcbSuggBenCode.BackColor = Drawing.Color.Red
            End If

            con.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rtbDxCode_TextChanged(sender As Object, e As System.EventArgs)
        If rgBenefit.EditItems.Count = 0 Then
            Dim rtbDxCode As RadTextBox = TryCast(sender, RadTextBox)
            For Each item As GridEditableItem In rgBenefit.MasterTableView.GetItems(GridItemType.EditItem)
                item.FireCommandEvent("PerformInsert", String.Empty)
            Next

            For Each item As GridDataItem In rgBenefit.MasterTableView.Items
                If item.GetDataKeyValue("BEN_VER_ID") = l_Current_Ben_ver_id Then
                    item.Edit = True
                    item.FireCommandEvent("Edit", String.Empty)
                    For Each Edititem As GridEditableItem In rgBenefit.MasterTableView.GetItems(GridItemType.EditItem)
                        TryCast(Edititem.FindControl("CancelButton"), ImageButton).CommandName = "Delete"
                    Next
                    Exit For
                End If
            Next
        Else
            Dim rtbDxCode As RadTextBox = TryCast(sender, RadTextBox)
            Dim ben_id As String = rgBenefit.MasterTableView.DataKeyValues(TryCast(TryCast(sender, RadTextBox).NamingContainer, GridDataItem).ItemIndex)("BEN_VER_ID")
            Dim rcbPosCode As RadComboBox = TryCast(rtbDxCode.NamingContainer.FindControl("rcbPosCode"), RadComboBox)
            Dim rtbProcCode As RadTextBox = TryCast(rtbDxCode.NamingContainer.FindControl("rtbProcCode"), RadTextBox)
            Dim rcbSuggBenCode As RadComboBox = TryCast(rtbDxCode.NamingContainer.FindControl("rcbSuggBenCode"), RadComboBox)
            Pop_cs_sugg_ben_codes(ben_id, rcbPosCode.SelectedValue, rtbDxCode.Text, rtbProcCode.Text)
        End If
    End Sub

    Protected Sub rgBenefit_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBenefit.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_Benefit = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("BEN_VER_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_Benefit = ""
        End If
    End Sub

    Protected Sub rgBenefit_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgBenefit.ItemDataBound
        If TypeOf e.Item Is GridEditableItem Then
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim rcbSuggBenCode As RadComboBox = TryCast(editItem.FindControl("rcbSuggBenCode"), RadComboBox)

            If Count.Value > 0 Then
                rcbSuggBenCode.BackColor = Color.Yellow
                e.Item.Cells(9).ForeColor = Color.Yellow
            Else
                e.Item.Cells(9).BackColor = Color.Transparent
                rcbSuggBenCode.BorderColor = Color.Transparent
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim cmditem As GridCommandItem = DirectCast(rgBenefit.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            ''To hide edit and delete button  while editing
            If rgBenefit.EditIndexes.Count > 0 Or rgBenefit.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("BenefitEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("BenefitDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Benefit Verification: "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Benefit Verification"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

            End If
        End If

        For Each item As GridDataItem In rgBenefit.MasterTableView.Items
            Dim cmditem As GridCommandItem = DirectCast(rgBenefit.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If item.GetDataKeyValue("BEN_VER_ID") = l_Current_Ben_ver_id Then
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Benefit Verification"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        Next


        If Request("Context") = "View" And allow_benefit <> "" Then
            If allow_benefit = 0 Then
                BindViewPage(rgBenefit, "Benefit Verification")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgBenefit.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
                TryCast(item("QUESTION").FindControl("rtbQuestn"), RadTextBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 86
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 87
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgBenefit.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("QUESTION").FindControl("rtbQuestn"), RadTextBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 86
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 87
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Text = "Benefit Verification"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub btnHidderMore_Click(sender As Object, e As System.EventArgs) Handles btnHidderMore.Click
        rgBenefit.Rebind()
    End Sub

    Private Sub Pop_cs_sugg_ben_codes(ByVal Ben_ver_id As String, ByVal pos_code As String, ByVal Dx_code As String, ByVal proc_code As String)
        Dim rcbSuggBenCode As New RadComboBox

        If rgBenefit.MasterTableView.GetItems(GridItemType.EditItem).Length > 0 Then
            rcbSuggBenCode = TryCast(rgBenefit.MasterTableView.GetItems(GridItemType.EditItem)(0).FindControl("rcbSuggBenCode"), RadComboBox)
        End If


        Try
            Dim sQuery As String = " DECLARE " & _
                                                   " l_rel_code	relationship_types.rel_code%TYPE ; " & _
                                                   " l_age               NUMBER ; " & _
                                                   " l_pln_clm_info_id   NUMBER ; " & _
                                                   " l_ben_sch_id        NUMBER ; " & _
                                                   " l_cnt               NUMBER ; " & _
                                                   " l_gender           VARCHAR2(5) ;" & _
                                       " BEGIN " & _
                                                   " DELETE FROM cs_sugg_ben_codes WHERE ben_ver_id = :P_BEN_VER_ID; " & _
                                                   " /* Find the age of the party */ " & _
                                                   " l_age := bil_pkg.get_age_pty ( :P_CUST_PTY_ID, TRUNC(SYSDATE)); " & _
                                                   " /* Get the Current Medical Plan ID for this party */ " & _
                                                      " FOR rec IN  " & _
                                                                    " (SELECT " & _
                                                                              " pci.pln_clm_info_id " & _
                                                                              " , pci.ben_sch_id " & _
                                                                       " FROM " & _
                                                                              " plan_participants            pp " & _
                                                                              " , plans                      p " & _
                                                                              " , plan_types                 pt " & _
                                                                              " , plan_claim_info            pci " & _
                                                                      " WHERE " & _
                                                                              " pp.pty_id = :P_CUST_PTY_ID " & _
                                                                              " AND pp.pln_id = p.pln_id " & _
                                                                              " AND p.pln_typ_id = pt.pln_typ_id " & _
                                                                              " AND pt.pln_typ_code = 'MEDICAL' " & _
                                                                              " AND p.pln_id = pci.pln_id " & _
                                                                              " AND pp.effective_date <= NVL(pp.termination_date, pp.effective_date) " & _
                                                                              " AND TRUNC(SYSDATE) BETWEEN pp.effective_date AND NVL(pp.termination_date, p.termination_date) " & _
                                                                   " ORDER BY " & _
                                                                              " pp.effective_date DESC ) LOOP " & _
                                                                              " l_pln_clm_info_id := rec.pln_clm_info_id ; " & _
                                                                              " l_ben_sch_id := rec.ben_sch_id ; " & _
                                                                              " EXIT; " & _
                                                              " END LOOP rec; " & _
                                                                              " IF :P_CUST_PTY_ID = :P_PTY_ID THEN " & _
                                                                                         " l_rel_code := 'SELF' ; " & _
                                                                                  " ELSE " & _
                                                                                         " SELECT rt.rel_code INTO l_rel_code " & _
                                                                                         " FROM party_relationships pr, relationship_types rt " & _
                                                                                         " WHERE pr.principal_pty_id = :P_PTY_ID " & _
                                                                                         " AND pr.related_pty_id = :P_CUST_PTY_ID " & _
                                                                                         " AND pr.rel_typ_id = rt.rel_typ_id ; " & _
                                                                              " END IF ; " & _
                                            " SELECT pty.gender INTO l_gender FROM parties pty WHERE pty.pty_id = :P_PTY_ID ; " & _
                                            " ben_rul_pkg.cs_benefit_coder " & _
                                                                             " ( P_BEN_VER_ID      => :P_BEN_VER_ID " & _
                                                                             " , P_PRC_CODE        => :P_PROC_CODE " & _
                                                                             " , P_POS_CODE        => :P_POS_CODE " & _
                                                                             " , P_DX_CODE         => :P_DX_CODES " & _
                                                                             " , P_AGE             => l_age " & _
                                                                             " , P_GENDER          => l_gender " & _
                                                                             " , P_REL_CODE        => l_rel_code " & _
                                                                             " , P_PLN_CLM_INFO_ID => l_pln_clm_info_id " & _
                                                                             " , P_BEN_SCH_ID      => l_ben_sch_id); " & _
                                                                  " /* If there is only one benefit code, update the benefit code */ " & _
                                                                                " SELECT " & _
                                                                                         " count(*) " & _
                                                                                  " INTO " & _
                                                                                         " l_cnt " & _
                                                                                  " FROM " & _
                                                                                         " cs_sugg_ben_codes " & _
                                                                                 " WHERE " & _
                                                                                         " ben_ver_id = :P_BEN_VER_ID ; " & _
                                                                                 " IF l_cnt = 1 THEN " & _
                                                                                         " SELECT " & _
                                                                                                  " csbc.ben_id " & _
                                                                                                  " , bc.ben_code " & _
                                                                                           " INTO " & _
                                                                                                  " :P_BEN_ID " & _
                                                                                                  " , :P_BEN_CODE " & _
                                                                                           " FROM " & _
                                                                                                  " cs_sugg_ben_codes csbc " & _
                                                                                                  " , benefit_codes bc " & _
                                                                                          " WHERE " & _
                                                                                                  " ben_ver_id = :P_BEN_VER_ID " & _
                                                                                                  " AND bc.ben_id = csbc.ben_id ; " & _
                                                                                " END IF ; " & _
                                      " /* Apply color to the button based on the count */ " & _
                                      " :P_CLR_CNT := l_cnt ; " & _
                            " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " ROLLBACK ; " & _
                                      " END ; "

            con.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CUST_PTY_ID", OracleType.Int32).Value = hfPtyID.Value
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = hfEmpPtyId.Value
            cmd.Parameters.Add("P_BEN_VER_ID", OracleType.Int32).Value = Ben_ver_id
            cmd.Parameters.Add("P_PROC_CODE", OracleType.VarChar).Value = proc_code
            cmd.Parameters.Add("P_POS_CODE", OracleType.VarChar).Value = pos_code
            cmd.Parameters.Add("P_DX_CODES", OracleType.VarChar).Value = Dx_code


            Ben_id = New OracleParameter("P_BEN_ID", OracleType.Int32, 10)
            Ben_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Ben_id)

            Ben_code = New OracleParameter("P_BEN_CODE", OracleType.VarChar, 10)
            Ben_code.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Ben_code)

            Count = New OracleParameter("P_CLR_CNT", OracleType.Int32, 20)
            Count.Direction = ParameterDirection.Output
            cmd.Parameters.Add(Count)

            cmd.ExecuteNonQuery()

            If Ben_id.Value.ToString <> "" Then
                If Not rcbSuggBenCode Is Nothing Then
                    If Not rcbSuggBenCode.FindItemByValue(Ben_id.Value) Is Nothing Then
                        rcbSuggBenCode.FindItemByValue(Ben_id.Value).Selected = True
                    End If
                End If
            End If

            If Count.Value > 0 Then
                rcbSuggBenCode.BackColor = Drawing.Color.Yellow
            Else
                rcbSuggBenCode.BackColor = Drawing.Color.Red
            End If

            con.Close()
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub edsBenefitVerifications_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsBenefitVerifications.Updated
        l_Benefit = TryCast(e.Entity, CustServiceModel.CUST_BENEFIT_VERIFICATIONS).BEN_VER_ID
    End Sub

    Protected Sub rgBenefit_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgBenefit.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBenefit_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgBenefit.ItemInserted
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

    Protected Sub rgBenefit_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgBenefit.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgBenefit_PreRender(sender As Object, e As System.EventArgs) Handles rgBenefit.PreRender
        If l_Benefit = "" Then
            If rgBenefit.MasterTableView.Items.Count <> 0 And rgBenefit.MasterTableView.IsItemInserted <> True Then
                If rgBenefit.SelectedIndexes.Count = 0 And rgBenefit.EditIndexes.Count = 0 Then
                    rgBenefit.SelectedIndexes.Add(0)
                    rgBenefit.MasterTableView.Items(0).Selected = True
                    rgBenefit.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgBenefit.MasterTableView.FindItemByKeyValue("BEN_VER_ID", Convert.ToInt32(l_Benefit)) IsNot Nothing Then
                rgBenefit.MasterTableView.FindItemByKeyValue("BEN_VER_ID", Convert.ToInt32(l_Benefit)).Selected = True
            End If
        End If
    End Sub
End Class
