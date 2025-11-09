'================================================================================================================================
'      Who                  When           What
''   --------              -------         -------
'' Mohanapriya            27-Mar-20     Changed to Char datatype for the output oracle parameter for cloud migration

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data
Imports System.IO
Partial Class Tools_ucFlexPlanParticipants
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim l_FlxDateValidate As String
    Dim l_ValidateRemark As String
    Dim l_Amount As String
    Dim l_validate As String
    Dim l_validateAmount As String
    Dim FlxCleanValidation As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsFlex.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        edsparticipant.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EnrollFlexModel")
        sdsContriButionFlxType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))

        If Request("Context") = "View" Then
            rgFlex.MasterTableView.Columns.FindByUniqueName("FlexEditColumn").Visible = False
            rgFlex.MasterTableView.Columns.FindByUniqueName("DeleteCommandcolumn").Visible = False
            rgparticipant.MasterTableView.Columns.FindByUniqueName("ParticipantEditColumn").Visible = False
            rgparticipant.MasterTableView.Columns.FindByUniqueName("DeleteCommandcolumn").Visible = False
        End If
    End Sub

    Protected Sub rgparticipant_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgparticipant.ItemCommand
        Dim cbAuto As CheckBox = DirectCast(e.Item.FindControl("cbAuto"), CheckBox)

        If e.CommandName = "PerformInsert" Then
            edsparticipant.InsertParameters("AUTO_GENERATED_FLAG").DefaultValue = IIf(cbAuto.Checked = True, "Y", "N")
        ElseIf e.CommandName = "Update" Then
            edsparticipant.InsertParameters("AUTO_GENERATED_FLAG").DefaultValue = IIf(cbAuto.Checked = True, "Y", "N")
        End If

    End Sub

    Protected Sub rgFlex_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgFlex.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgFlex.EditIndexes.Count > 0 Or rgFlex.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("FlexEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandcolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsBtn.Text = "Edit Contribution  : " + DataBinder.Eval(e.Item.DataItem, "FLEX_BENEFIT_TYPES.FLX_BEN_TYPE").ToString
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Contribution  "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
            If Request("Context") = "View" Then
                BindViewFlxPage(rgFlex, "Flex")
            End If
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgFlex.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE").FindControl("rcbFlexType"), RadComboBox).Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 106
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 107
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgFlex.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("AMOUNT").FindControl("rtbAmount"), RadNumericTextBox).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 106
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 107
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))

        End If
    End Sub

    Protected Sub rgFlex_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgFlex.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub


    Protected Sub rgFlex_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgFlex.ItemInserted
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


    Protected Sub rgparticipant_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgparticipant.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim lblCount As Label = TryCast(e.Item.FindControl("lblRowCount"), Label)
            lblCount.Text = e.Item.ItemIndex + 1

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(sender.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgparticipant.EditIndexes.Count > 0 Or rgparticipant.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("ParticipantEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("DeleteCommandcolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim linkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                linkinsBtn.Text = "Edit Contribution Accruals  : " + DataBinder.Eval(e.Item.DataItem, "FLEX_BENEFIT_TYPES.FLX_BEN_TYPE").ToString
                linkinsBtn.OnClientClick = "return false"
                linkinsBtn.Style.Add("cursor", "default")
            ElseIf e.Item.OwnerTableView.IsItemInserted = False Then

            End If

            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Contribution Accruals "
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgparticipant.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("FLEX_BENEFIT_TYPES.FLX_BEN_TYPE").FindControl("rcbParticipantFlxType"), RadComboBox).Focus()
            TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 206
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 207
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If
        If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgparticipant.MasterTableView.IsItemInserted Then
            Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            TryCast(item("CONTRIBUTION_DATE").FindControl("rdpContributionDate"), RadDatePicker).Focus()
            TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 206
            TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 207
            TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
        End If

        If Request("Context") = "View" Then
            BindViewPage(rgparticipant, "Participant")
        End If
    End Sub

    Protected Sub rgparticipant_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgparticipant.ItemInserted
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

    Protected Sub rgparticipant_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgparticipant.ItemUpdated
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


    Protected Sub rgparticipant_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgparticipant.PreRender

        If rgparticipant.MasterTableView.Items.Count <> 0 And rgparticipant.SelectedIndexes.Count = 0 And rgparticipant.EditIndexes.Count = 0 And Not rgparticipant.MasterTableView.IsItemInserted Then
            rgparticipant.SelectedIndexes.Add(0)
            rgparticipant.MasterTableView.Items(0).Selected = True
        End If

        If rgparticipant.EditItems.Count <> 0 Then
            rgparticipant.SelectedIndexes.Add(rgparticipant.EditItems.Item(0).ItemIndex)
            rgparticipant.MasterTableView.Items(rgparticipant.EditItems.Item(0).ItemIndex).Selected = True
        End If

        If rgparticipant.EditIndexes.Count = 1 Then
            rgparticipant.ClientSettings.Selecting.AllowRowSelect = False
            rgparticipant.ClientSettings.EnablePostBackOnRowClick = False
        End If

    End Sub

    Protected Sub edsFlex_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsFlex.Updated
      
    End Sub

    Protected Sub Cleanup_contributions(ByVal l_part_termDate As Date, ByVal l_Effective_date As Date, ByVal Pln_prt_id As Integer, ByVal flx_ben_id As Integer, ByVal amount As Integer, ByVal OldTermDate As String, ByVal OldEffDate As String, ByVal OldAmount As String)
        Dim ErrMsg As OracleParameter
        Try
            Dim Clean As String = " DECLARE " & _
                                                " l_old_term_date date ; " & _
                                                " l_old_eff_date  date ; " & _
                                                " l_pln_term_date date ; " & _
                                                " l_old_amount    number ; " & _
                                                " l_tot_cont_amt  number; " & _
                                                " l_tot_paid_amt  number; " & _
                                                " l_count         number; " & _
                " BEGIN " & _
                        " /* This routine will update the amount if changed */ " & _
                        " /* Delete contribution records when retro-actively terminated */ " & _
                        " /* Delete contribution record */ " & _
                        " l_old_term_date := :P_OLD_TERM_DATE ; " & _
                        " /* Check if the termination date changed */ " & _
                        " IF NVL(:P_TERMINATION_DATE, ecs_pkg.infinite_date) <>  " & _
                             " NVL(l_old_term_date, ecs_pkg.infinite_date) THEN " & _
                                " /* Do not allow removing of a termination date */ " & _
                                " IF :P_TERMINATION_DATE IS NULL THEN " & _
                                    " :P_MESSAGE := 'Can not undo a termination date' ; " & _
                                    " RETURN ; " & _
                                " ELSE " & _
                                    " /* Delete any MBI Debit Card Txns for this Plan Participant for FSA  begin  kksri added on 09-26-2006  */ " & _
                                    " DELETE FROM " & _
                                       "  mbi_elig_txn_events     mete " & _
                                    " WHERE " & _
                                        " mete.prt_con_id IN ( " & _
                                            " SELECT " & _
                                                     " pc.prt_con_id " & _
                                              " FROM " & _
                                                     " participant_contributions   pc " & _
                                                     " , flex_benefit_types        fbt " & _
                                             " WHERE " & _
                                                     " pc.pln_prt_id = :P_PLN_PRT_ID " & _
                                                     " AND pc.flx_ben_id = :P_FLX_BEN_ID " & _
                                                     " AND pc.auto_generated_flag = 'Y' " & _
                                                     " AND EXISTS ( " & _
                                                                    " SELECT " & _
                                                                       "  1 " & _
                                                                    " FROM " & _
                                                                        " plan_payroll_schedules  pps " & _
                                                                    " WHERE  " & _
                                                                        " pps.pln_pay_id = pc.pln_pay_id " & _
                                                                        " AND pps.calendar_date > TRUNC(:P_TERMINATION_DATE) " & _
                                                                    " ) " & _
                                                    " AND pc.flx_ben_id = fbt.flx_ben_id " & _
                                                    " AND fbt.mbi_plan_type = 'FSA' ); " & _
                            " /* Delete any MBI Debit Card Txns for this Plan Participant for FSA  end  kksri added on 09-26-2006  */ " & _
                            " /* Delete all payroll contributions made after the term date */ " & _
                                     " DELETE FROM participant_contributions pc " & _
                                        " WHERE pln_prt_id = :P_PLN_PRT_ID " & _
                                              " AND flx_ben_id = :P_FLX_BEN_ID " & _
                                              " AND auto_generated_flag = 'Y'  " & _
                                              " AND EXISTS (    SELECT 1 FROM plan_payroll_schedules " & _
                                                              " WHERE pln_pay_id = pc.pln_pay_id " & _
                                                                     " AND calendar_date > TRUNC(:P_TERMINATION_DATE)) ; " & _
                                " END IF ; " & _
                        " END IF ; " & _
                        " l_old_eff_date := :P_OLD_EFF_DATE ; " & _
                        " /* Check if the termination date changed */ " & _
                        " IF NVL(:P_EFFECTIVE_DATE, ecs_pkg.infinite_date) <> " & _
                             " NVL(l_old_eff_date, ecs_pkg.infinite_date) THEN " & _
                                " /* Do not allow removing of a termination date */ " & _
                                " IF :P_EFFECTIVE_DATE IS NULL THEN " & _
                                    " :P_MESSAGE := 'Can not undo a effective date' ; " & _
                                    " RETURN ; " & _
                                    " ROLLBACK ; " & _
                                " ELSE " & _
                                    " /* Delete any MBI Debit Card Txns for this Plan Participant for FSA  begin  kksri added on 09-26-2006 */ " & _
                                        " DELETE FROM " & _
                                            " mbi_elig_txn_events     mete " & _
                                        "  WHERE " & _
                                            "  mete.prt_con_id IN ( " & _
                                                                    " SELECT " & _
                                                                             " pc.prt_con_id " & _
                                                                    "  FROM  " & _
                                                                             "  participant_contributions   pc " & _
                                                                             " , flex_benefit_types        fbt " & _
                                                                     " WHERE " & _
                                                                             " pc.pln_prt_id = :P_PLN_PRT_ID " & _
                                                                             " AND pc.flx_ben_id = :P_FLX_BEN_ID " & _
                                                                             " AND pc.auto_generated_flag = 'Y' " & _
                                                                             " AND EXISTS ( " & _
                                                                                            " SELECT " & _
                                                                                                " 1 " & _
                                                                                            " FROM " & _
                                                                                                " plan_payroll_schedules  pps " & _
                                                                                            " WHERE " & _
                                                                                                " pps.pln_pay_id = pc.pln_pay_id " & _
                                                                                                " AND pps.calendar_date < TRUNC(:P_EFFECTIVE_DATE) " & _
                                                                                         " ) " & _
                                                                            " AND pc.flx_ben_id = fbt.flx_ben_id " & _
                                                                            " AND fbt.mbi_plan_type = 'FSA' " & _
                                                                    " ); " & _
                " /* Delete any MBI Debit Card Txns for this Plan Participant for FSA end  ksri added on 09-26-2006 */ " & _
                " /* Delete all payroll contributions made after the term date */ " & _
                                    " DELETE FROM participant_contributions pc " & _
                                    " WHERE pln_prt_id = :P_PLN_PRT_ID " & _
                                        " AND flx_ben_id = :P_FLX_BEN_ID " & _
                                        " AND auto_generated_flag = 'Y' " & _
                                        " AND EXISTS ( " & _
                                                      " SELECT 1 FROM plan_payroll_schedules " & _
                                                      " WHERE pln_pay_id = pc.pln_pay_id " & _
                                                      " AND calendar_date < TRUNC(:P_EFFECTIVE_DATE)) ; " & _
                               " END IF ; " & _
                     " END IF ; " & _
                   "  /* update contribution amount */ " & _
                    " l_old_amount := :P_OLD_AMOUNT ; " & _
                    " /* Check if the termination date changed  */ " & _
                    " IF NVL(:P_AMOUNT, 0) <> NVL(l_old_amount, 0) THEN " & _
                        " /* Delete all payroll contributions made after the term date */ " & _
                        " SELECT pln.termination_date " & _
                                " INTO   l_pln_term_date " & _
                        " FROM   plan_participants pp, plans pln " & _
                        " WHERE  pp.pln_prt_id = :P_PLN_PRT_ID " & _
                                    " AND    pp.pln_id     = pln.pln_id; " & _
                        " SELECT count(*) " & _
                                " INTO   l_count " & _
                        " FROM   participant_contributions pc " & _
                        " WHERE  pln_prt_id = :P_PLN_PRT_ID " & _
                                " AND    flx_ben_id = :P_FLX_BEN_ID " & _
                                " AND    EXISTS (SELECT 1 FROM plan_payroll_schedules " & _
                                                " WHERE pln_pay_id = pc.pln_pay_id " & _
                                                    " AND  trunc(calendar_date) between :P_EFFECTIVE_DATE " & _
                                                    " and  nvl(:P_TERMINATION_DATE,l_pln_term_date) ); " & _
                        " l_tot_cont_amt :=  :P_AMOUNT * l_count; " & _
                        " l_tot_paid_amt :=   flex_pkg.get_flx_ben_paid (:P_PLN_PRT_ID,:P_FLX_BEN_ID,:P_EFFECTIVE_DATE, nvl (:P_TERMINATION_DATE,l_pln_term_date)+90); " & _
                        " IF l_tot_cont_amt >= l_tot_paid_amt then " & _
                           " UPDATE participant_contributions pc " & _
                              " SET amount = :P_AMOUNT " & _
                            " WHERE pln_prt_id = :P_PLN_PRT_ID " & _
                              " AND flx_ben_id = :P_FLX_BEN_ID " & _
                              " AND TRUNC(contribution_date) <= TRUNC(:P_TERMINATION_DATE) " & _
                              " AND auto_generated_flag = 'Y' ; " & _
                        " ELSE " & _
                            " :P_MESSAGE := 'Contribution ('||to_char(l_tot_cont_amt)||') should be greater than or equal to Claims paid so far ('||to_char(l_tot_paid_amt)||')' ; " & _
                            " RETURN; " & _
                            " ROLLBACK ; " & _
                        " END IF; " & _
                    " END IF ; " & _
                        " :P_MESSAGE :='SUCCESS'; " & _
            " EXCEPTION " & _
                " WHEN OTHERS THEN " & _
                    " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " & _
                    " ROLLBACK ; " & _
         " END ; "
            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(Clean, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = l_part_termDate

            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = l_Effective_date
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = Pln_prt_id

            cmd.Parameters.Add("P_FLX_BEN_ID", OracleType.Int32).Value = flx_ben_id

            cmd.Parameters.Add("P_AMOUNT", OracleType.Number).Value = amount

            If OldTermDate = "" Then
                cmd.Parameters.Add("P_OLD_TERM_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OLD_TERM_DATE", OracleType.DateTime).Value = CDate(OldTermDate)
            End If


            If OldEffDate = "" Then
                cmd.Parameters.Add("P_OLD_EFF_DATE", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OLD_EFF_DATE", OracleType.DateTime).Value = CDate(OldEffDate)
            End If


            cmd.Parameters.Add("P_OLD_AMOUNT", OracleType.Int32).Value = OldAmount

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString <> "SUCCESS" Then
                l_validate = ErrMsg.Value
            Else
                l_validate = "SUCCESS"
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub


    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Text = "Customer Service Call"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Public Sub BindViewFlxPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Text = "Customer Service Call"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub rgFlex_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgFlex.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else

           
            If l_validate <> "SUCCESS" Then
                e.KeepInEditMode = True
                e.ExceptionHandled = True

            End If
        End If
    End Sub

    Protected Sub edsFlex_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsFlex.Updating
        Dim parttermDate As Date
        If DirectCast(e.Entity, EnrollFlexModel.PART_CONTRIBUTION_AMOUNTS).TERMINATION_DATE IsNot Nothing Then
            parttermDate = DirectCast(e.Entity, EnrollFlexModel.PART_CONTRIBUTION_AMOUNTS).TERMINATION_DATE
        Else
            parttermDate = Nothing
        End If

        Dim partEffDate As Date = DirectCast(e.Entity, EnrollFlexModel.PART_CONTRIBUTION_AMOUNTS).EFFECTIVE_DATE
        Dim pln_prt_id As Int32 = DirectCast(e.Entity, EnrollFlexModel.PART_CONTRIBUTION_AMOUNTS).PLN_PRT_ID
        Dim Flx_ben_id As Int32 = DirectCast(e.Entity, EnrollFlexModel.PART_CONTRIBUTION_AMOUNTS).FLX_BEN_ID
        Dim Amount As Int32 = DirectCast(e.Entity, EnrollFlexModel.PART_CONTRIBUTION_AMOUNTS).AMOUNT

        Dim OldAmount As String
        Dim FlxOldTermDate As String
        Dim FlxOldEffDate As String

        If hfOldAmount.Value <> "" Then
            OldAmount = hfOldAmount.Value
        Else
            OldAmount = ""
        End If

        If hfoldFlxTermDate.Value <> "" Then
            FlxOldTermDate = hfoldFlxTermDate.Value
        Else
            FlxOldTermDate = ""
        End If

        If hfoldFlxEffDate.Value <> "" Then
            FlxOldEffDate = hfoldFlxEffDate.Value
        Else
            FlxOldEffDate = ""
        End If
        'validate_contribution_amount(pln_prt_id, Amount, Flx_ben_id)


        Cleanup_contributions(parttermDate, partEffDate, pln_prt_id, Flx_ben_id, Amount, FlxOldTermDate, FlxOldEffDate, OldAmount)
     


        If l_validate <> "SUCCESS" Then
            e.Cancel = True
            RadAjaxManager.GetCurrent(Me.Page).Alert(l_validate)
            e.ExceptionHandled = True
        End If

    End Sub

    Protected Sub rgFlex_PreRender(sender As Object, e As System.EventArgs) Handles rgFlex.PreRender
        If rgFlex.MasterTableView.Items.Count <> 0 And rgFlex.SelectedIndexes.Count = 0 And rgFlex.EditIndexes.Count = 0 And Not rgFlex.MasterTableView.IsItemInserted Then
            rgFlex.SelectedIndexes.Add(0)
            rgFlex.MasterTableView.Items(0).Selected = True
            rgFlex.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgFlex.EditItems.Count <> 0 Then
            rgFlex.SelectedIndexes.Add(rgFlex.EditItems.Item(0).ItemIndex)
            rgFlex.MasterTableView.Items(rgFlex.EditItems.Item(0).ItemIndex).Selected = True
            rgFlex.EditItems.Item(0).FireCommandEvent("RowClick", "")
        End If

    End Sub
End Class

