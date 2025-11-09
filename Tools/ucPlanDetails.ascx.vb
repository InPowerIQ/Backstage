'========================================================================================
'' Purpose : To get Plans Details in Enrollment

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            14-Nov-2014           Initial
''
'====================================================================================
'' Grid Used 
'' 1. rgPlanDetails - EntityDatasource - edsPlanDetails , edsEnrollTermEvents
''
'====================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data

Partial Class Tools_ucPlanDetails
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim drFlxPlan As OracleDataReader
    Dim FlxCleanValidation As String = ""
    Dim l_Amount As String
    Dim l_Validatetermdate As String

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsPlanDetails.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        sdsPlnPrtEnrollTermEvents.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfPlnTermVal.Value = ""
        hfPlnEffDateVal.Value = ""

        If Request("Context") = "View" Then
            rgPlanDetails.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgPlanDetails.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgPlanDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanDetails.ItemCommand
        Dim item As GridEditableItem = TryCast(e.Item, GridEditableItem)
        Dim rgPlanDetails As RadGrid = TryCast(sender, RadGrid)

        Dim ucLocations As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucLocations"), UserControl)
        Dim ucCoverages As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucCoverages"), UserControl)
        Dim ucNetworks As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucNetworks"), UserControl)
        TryCast(ucCoverages.FindControl("hfCvgPlnID"), HiddenField).Value = hfSelPlanID.Value
        TryCast(ucNetworks.FindControl("hfNetPlnID"), HiddenField).Value = hfSelPlanID.Value

        If e.CommandName = "RowClick" Then

            TryCast(FindControl("hfSelPlanID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_ID")
            TryCast(FindControl("hfPlnPartID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_PRT_ID")
            TryCast(ucLocations.FindControl("hfLocPlnPrtID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_PRT_ID")
            TryCast(ucCoverages.FindControl("hfCvgPlnPartID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_PRT_ID")
            TryCast(ucNetworks.FindControl("hfNetPlnPartID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_PRT_ID")
            TryCast(ucNetworks.FindControl("hfNetPlnID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_ID")
            TryCast(FindControl("hfPlnID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_ID")
            TryCast(ucCoverages.FindControl("hfCvgPlnID"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_ID")
            TryCast(ucLocations.FindControl("hfLocPlnId"), HiddenField).Value = rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("PLN_ID")
            If (rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("TERMINATION_DATE")) IsNot Nothing Then
                TryCast(ucLocations.FindControl("hfLocPlnPrtTermDate"), HiddenField).Value = Format(Convert.ToDateTime(rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("TERMINATION_DATE")), "MM/dd/yyyy")
                TryCast(ucNetworks.FindControl("hfNetPlnPrtTermDate"), HiddenField).Value = Format(Convert.ToDateTime(rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("TERMINATION_DATE")), "MM/dd/yyyy")
                TryCast(ucCoverages.FindControl("hfCvgPlnPrtTermDate"), HiddenField).Value = Format(Convert.ToDateTime(rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("TERMINATION_DATE")), "MM/dd/yyyy")
            Else
                TryCast(ucLocations.FindControl("hfLocPlnPrtTermDate"), HiddenField).Value = ""
                TryCast(ucNetworks.FindControl("hfNetPlnPrtTermDate"), HiddenField).Value = ""
                TryCast(ucCoverages.FindControl("hfCvgPlnPrtTermDate"), HiddenField).Value = ""
                If Not TryCast(rgPlanDetails.MasterTableView.Items(rgPlanDetails.MasterTableView.GetSelectedItems(0).ItemIndex)("PLANS.TERMINATION_DATE").FindControl("lblplnTermdate"), Label) Is Nothing Then
                    TryCast(ucNetworks.FindControl("hfNetPlnTermDate"), HiddenField).Value = Format(Convert.ToDateTime(TryCast(rgPlanDetails.MasterTableView.Items(rgPlanDetails.MasterTableView.GetSelectedItems(0).ItemIndex)("PLANS.TERMINATION_DATE").FindControl("lblplnTermdate"), Label).Text), "MM/dd/yyyy")
                    TryCast(ucLocations.FindControl("hfLocPlnTermDate"), HiddenField).Value = Format(Convert.ToDateTime(TryCast(rgPlanDetails.MasterTableView.Items(rgPlanDetails.MasterTableView.GetSelectedItems(0).ItemIndex)("PLANS.TERMINATION_DATE").FindControl("lblplnTermdate"), Label).Text), "MM/dd/yyyy")
                    TryCast(ucCoverages.FindControl("hfCvgPlnTermDate"), HiddenField).Value = Format(Convert.ToDateTime(TryCast(rgPlanDetails.MasterTableView.Items(rgPlanDetails.MasterTableView.GetSelectedItems(0).ItemIndex)("PLANS.TERMINATION_DATE").FindControl("lblplnTermdate"), Label).Text), "MM/dd/yyyy")
                End If
            End If
            TryCast(ucLocations.FindControl("hfLocPlnPrtEffDate"), HiddenField).Value = Format(Convert.ToDateTime(rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("EFFECTIVE_DATE")), "MM/dd/yyyy")
            TryCast(ucNetworks.FindControl("hfNetEffDate"), HiddenField).Value = Format(Convert.ToDateTime(rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("EFFECTIVE_DATE")), "MM/dd/yyyy")
            TryCast(ucCoverages.FindControl("hfCvgPlnPrtEffDate"), HiddenField).Value = Format(Convert.ToDateTime(rgPlanDetails.MasterTableView.DataKeyValues(rgPlanDetails.SelectedItems(0).ItemIndex)("EFFECTIVE_DATE")), "MM/dd/yyyy")

            TryCast(ucLocations.FindControl("rgLocations"), RadGrid).Rebind()
            TryCast(ucCoverages.FindControl("rgCoverages"), RadGrid).Rebind()
            TryCast(ucNetworks.FindControl("rgNetworks"), RadGrid).Rebind()


        End If
        Dim l_enrTrmEvt_id As String = ""
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim l_plans As String = ""

            Dim newValues As Hashtable = argument.NewValues
            If Not argument.NewValues Is Nothing Then
                l_plans = argument.NewValues("PLANS.PLN_NUM")

                newValues.Remove("PLANS.PLN_NUM")
                newValues.Add("PLN_ID", l_plans)
            End If
            newValues.Remove("PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE")
            ''  newValues.Remove("PLANS.PLN_NUM")
            newValues.Remove("PLANS.TERMINATION_DATE")
            newValues.Remove("PLANS.DESCRIPTION")
            newValues.Remove("ENROLL_TERM_EVENTS.DESCRIPTION")
            newValues.Remove("PLANS.GRAND_FATHERED_PLAN_FLAG")
            newValues.Remove("PLANS.EFFECTIVE_DATE")
            newValues.Remove("PLANS.NON_BILLABLE_FLAG")

        End If
        If hfPlanRow.Value = "INSERT" Then
            TryCast(FindControl("hfSelPlanID"), HiddenField).Value = ""
            TryCast(FindControl("hfPlnPartID"), HiddenField).Value = ""
            TryCast(ucLocations.FindControl("hfLocPlnPrtID"), HiddenField).Value = ""
            TryCast(ucCoverages.FindControl("hfCvgPlnPartID"), HiddenField).Value = ""
            TryCast(ucNetworks.FindControl("hfNetPlnPartID"), HiddenField).Value = ""

            TryCast(ucLocations.FindControl("hfLocPlnPrtTermDate"), HiddenField).Value = ""
            TryCast(ucLocations.FindControl("hfLocPlnTermDate"), HiddenField).Value = ""
            TryCast(ucLocations.FindControl("hfLocPlnPrtEffDate"), HiddenField).Value = ""

            TryCast(ucNetworks.FindControl("hfNetEffDate"), HiddenField).Value = ""
            TryCast(ucNetworks.FindControl("hfNetPlnPrtTermDate"), HiddenField).Value = ""
            TryCast(ucNetworks.FindControl("hfNetPlnTermDate"), HiddenField).Value = ""

            TryCast(ucCoverages.FindControl("hfCvgPlnPrtEffDate"), HiddenField).Value = ""
            TryCast(ucCoverages.FindControl("hfCvgPlnPrtTermDate"), HiddenField).Value = ""
            TryCast(ucCoverages.FindControl("hfCvgPlnTermDate"), HiddenField).Value = ""

            TryCast(ucLocations.FindControl("rgLocations"), RadGrid).Rebind()
            TryCast(ucCoverages.FindControl("rgCoverages"), RadGrid).Rebind()
            TryCast(ucNetworks.FindControl("rgNetworks"), RadGrid).Rebind()
        End If

        If e.CommandName = "Update" Then

            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim oldValues As Hashtable = argument.OldValues

            Dim newValues As Hashtable = argument.NewValues
            If argument.NewValues IsNot Nothing Then
                newValues.Remove("ENROLL_TERM_EVENTS.DESCRIPTION")
                newValues.Remove("PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE")

                newValues.Remove("PLANS.PLN_NUM")
                newValues.Remove("PLANS.TERMINATION_DATE")
                newValues.Remove("PLANS.DESCRIPTION")
                newValues.Remove("PLANS.GRAND_FATHERED_PLAN_FLAG")
                newValues.Remove("PLANS.EFFECTIVE_DATE")
                newValues.Remove("PLANS.NON_BILLABLE_FLAG")
            End If

        End If


        If e.CommandName = "ShowFilter" Then
            rgPlanDetails.AllowFilteringByColumn = True
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPlanDetails.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPlanDetails.AllowFilteringByColumn = False
            PlnClearFilter(rgPlanDetails)
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).CommandName = "ShowFilter"
            rgPlanDetails.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            PlnClearFilter(rgPlanDetails)
            rgPlanDetails.Rebind()
            rgPlanDetails.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub rgPlanDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgPlanDetails.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgPlanDetails.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim ucPlanSearch As UserControl = TryCast(item.FindControl("ucPlanSearch"), UserControl)
            End If

            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Plan - {0}?');", TryCast(dataitem.FindControl("lblPlanNum"), Label).Text)
            End If
        End If

        If TypeOf e.Item Is GridCommandItem Then
            Dim cmditem As GridCommandItem = TryCast(e.Item, GridCommandItem)
            Dim lnkinsbtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
            If Request("Context") = "View" Then
                DirectCast(cmditem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibCancelChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmditem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                DirectCast(cmditem.FindControl("lbCancelChanges"), LinkButton).Visible = False

                lnkinsbtn.Text = "Plan"
                lnkinsbtn.OnClientClick = "return false"
                lnkinsbtn.Style.Add("cursor", "default")
            ElseIf rgPlanDetails.MasterTableView.Items.Count = 0 Then
            End If
        End If
    End Sub

    Protected Sub rgPlanDetails_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgPlanDetails.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanDetails_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgPlanDetails.ItemInserted
        Dim ucLocations As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucLocations"), UserControl)
        Dim ucCoverages As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucCoverages"), UserControl)
        Dim ucNetworks As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucNetworks"), UserControl)

        Dim rgCoverages As RadGrid = TryCast(ucCoverages.FindControl("rgCoverages"), RadGrid)
        
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgPlanDetails_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgPlanDetails.ItemUpdated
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


    Protected Sub rgPlanDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgPlanDetails.PreRender
        Dim combobox As RadComboBox = TryCast(rgPlanDetails.MasterTableView.GetBatchEditorContainer("ENR_TRM_EVT_ID"), Panel).FindControl("rcbPlanEnrollTerm")

        combobox.DataSourceID = sdsPlnPrtEnrollTermEvents.ID
        combobox.DataTextField = "event_code"
        combobox.DataValueField = "enr_trm_evt_id"

        If rgPlanDetails.MasterTableView.Items.Count <> 0 And hfPlanRow.Value = "" And rgPlanDetails.SelectedIndexes.Count = 0 Then
            rgPlanDetails.SelectedIndexes.Add(0)
            rgPlanDetails.MasterTableView.Items(0).Selected = True
            rgPlanDetails.MasterTableView.Items(0).FireCommandEvent("RowClick", "")

        End If

        Dim ucLocations As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucLocations"), UserControl)
        Dim ucCoverages As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucCoverages"), UserControl)
        Dim ucNetworks As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucNetworks"), UserControl)

        If rgPlanDetails.MasterTableView.Items.Count = 0 Then
            TryCast(ucLocations.FindControl("hfLocPlnPrtID"), HiddenField).Value = ""
            TryCast(ucCoverages.FindControl("hfCvgPlnPartID"), HiddenField).Value = ""
            TryCast(ucNetworks.FindControl("hfNetPlnPartID"), HiddenField).Value = ""
            TryCast(ucNetworks.FindControl("hfNetPlnID"), HiddenField).Value = ""
            TryCast(ucCoverages.FindControl("hfCvgPlnID"), HiddenField).Value = ""
            TryCast(ucLocations.FindControl("rgLocations"), RadGrid).Rebind()
            TryCast(ucCoverages.FindControl("rgCoverages"), RadGrid).Rebind()
            TryCast(ucNetworks.FindControl("rgNetworks"), RadGrid).Rebind()
        End If

        If rgPlanDetails.AllowFilteringByColumn Then
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPlanDetails.AllowFilteringByColumn Then
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPlnClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub edsPlanDetails_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanDetails.Inserted
        If e.Exception Is Nothing Then


            'Dim PlanDetailsProcedure As New PlanDetailsProcedure
            Dim pln_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_ID
            Dim grp_id As Int32 = hfEmpGrpID.Value
            Dim grp_ins_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).GRP_INS_ID
            Dim pty_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PTY_ID
            Dim eff_date As Date = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).EFFECTIVE_DATE
            Dim pln_prt_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_PRT_ID
            ''   Dim CobraFlag As Char = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).GROUP_INSURED.COBRA_FLAG
            emp_post_insert(pln_id, grp_id, grp_ins_id, pty_id, Convert.ToDateTime(eff_date), pln_prt_id)
            Dim ucLocations As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucLocations"), UserControl)
            Dim ucCoverages As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucCoverages"), UserControl)
            Dim ucNetworks As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucNetworks"), UserControl)
            TryCast(ucLocations.FindControl("hfLocPlnPrtID"), HiddenField).Value = pln_prt_id
            TryCast(ucCoverages.FindControl("hfCvgPlnPartID"), HiddenField).Value = pln_prt_id
            TryCast(ucNetworks.FindControl("hfNetPlnPartID"), HiddenField).Value = pln_prt_id

        End If
    End Sub

    Protected Sub emp_post_insert(ByVal pln_id As Int32, ByVal grp_id As Int32, ByVal grp_ins_id As Int32, ByVal pty_id As Int32, ByVal eff_date As Date, ByVal pln_prt_id As Int32)
        Dim Errmsg As OracleParameter
        Try

            Dim sQuery As String = " DECLARE " & _
                                                    " l_count  NUMBER ; " & _
                                                    " l_obj_cls_value_count   NUMBER := 0 ; " & _
                                                    " l_cobra_flag VARCHAR2(1) ; " & _
                                  " BEGIN " & _
                                                    " IF cobra_pkg.grp_has_tpa_cobra( :P_GRP_ID ) = ecs_pkg.const_true THEN " & _
                                                      " IF Cobra_pkg.cobra_allowed_plan( :P_PLN_ID )  = ecs_pkg.const_true THEN  " & _
                                                      " SELECT " & _
                                                                    " COUNT(*) " & _
                                                      " INTO " & _
                                                                    " l_count " & _
                                                      " FROM " & _
                                                                    " cobra_outbound_letters cl " & _
                                                                    " , cobra_letter_types clt " & _
                                                      " WHERE " & _
                                                                    " cl.grp_ins_id = :P_GRP_INS_ID " & _
                                                                    " AND cl.cbr_let_id = clt.cbr_let_id " & _
                                                                    " AND cl.recipient_pty_id = :P_PTY_ID " & _
                                                                    " AND clt.cbr_let_code = 'COBRA_INIT' ; " & _
                                                      " SELECT " & _
                                                                    "   count(*) " & _
                                                      " INTO " & _
                                                                    " l_obj_cls_value_count " & _
                                                      " FROM " & _
                                                                    " object_class_instances  oci " & _
                                                                    " ,object_class_values    ocv " & _
                                                                    "  ,object_classifications oc " & _
                                                                    " ,reporting_locations    rl " & _
                                                      " WHERE " & _
                                                                    "  rl.grp_id = :P_GRP_ID " & _
                                                                    " AND oci.obj_val_id = ocv.obj_val_id " & _
                                                                    " AND ocv.obj_cls_id = oc.obj_cls_id " & _
                                                                    " AND oc.name = 'CBR_NO_INITIAL_LETTER' " & _
                                                                    " AND rl.rep_loc_id = oci.rep_loc_id " & _
                                                                    " AND TRUNC(SYSDATE) BETWEEN oci.effective_date AND NVl(oci.termination_date, TRUNC(SYSDATE))   " & _
                                                                    " AND ocv.obj_cls_value ='YES' ; " & _
                                                                    "  /* IF :group_insured.cobra_flag = 'N' AND l_count = 0 THEN */ " & _
                                                                    " SELECT " & _
                                                                                     " GI.COBRA_FLAG " & _
                                                                    " INTO " & _
                                                                                     " l_cobra_flag " & _
                                                                    " FROM " & _
                                                                                     " GROUP_INSURED GI " & _
                                                                    " WHERE " & _
                                                                                     " GI.GRP_INS_ID= :P_GRP_INS_ID ; " & _
                                                                " IF l_cobra_flag = 'N' AND l_count = 0 AND l_obj_cls_value_count = 0 THEN " & _
                                                                     " cobra_pkg.sch_cobra_letter(p_grp_ins_id => :P_GRP_INS_ID " & _
                                                                                                     " , p_pln_prt_id => :P_PLN_PRT_ID " & _
                                                                                                     " , p_event_code => 'ENROLL_REG' " & _
                                                                                                     " , p_event_date => :P_EFFECTIVE_DATE ) ; " & _
                                                               " END IF ;  " & _
                                                            " END IF ; " & _
                                                         " END IF ; " & _
                                                                    " :P_MESSAGE :='SUCCESS'; " & _
                                                                    " EXCEPTION " & _
                                                                        " WHEN OTHERS THEN " & _
                                                                            " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                                            " ROLLBACK ; " & _
                                      " END; "


            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = pln_id
            cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = grp_id
            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Int32).Value = grp_ins_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = pty_id
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = eff_date
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = pln_prt_id
            Errmsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)
            cmd.ExecuteNonQuery()
            con.Close()
            If Errmsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(Errmsg.Value)
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub edsPlanDetails_Inserting(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlanDetails.Inserting
        If e.Exception Is Nothing Then

            Dim pln_prt_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_PRT_ID
            Dim pln_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_ID

        End If
    End Sub

    Protected Sub edsPlanDetails_Updating(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsPlanDetails.Updating
        If e.Exception Is Nothing Then


            Dim Enr_trm_evt_id As String
            Dim Term_Date As String
            Dim pln_prt_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_PRT_ID
            Dim pln_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_ID
            Dim grp_ins_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).GRP_INS_ID

            If DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).ENR_TRM_EVT_ID Is Nothing Then
                Enr_trm_evt_id = ""
            Else

                Enr_trm_evt_id = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).ENR_TRM_EVT_ID
            End If

            If DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).TERMINATION_DATE IsNot Nothing Then
                Term_Date = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).TERMINATION_DATE
            Else
                Term_Date = ""
            End If

            Dim Eff_Date As Date = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).EFFECTIVE_DATE

            terminate_plan_participants(pln_prt_id, pln_id, grp_ins_id, Term_Date, Enr_trm_evt_id)


            If l_Validatetermdate <> "SUCCESS" Then
                e.Cancel = True
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(l_Validatetermdate)
            End If
        End If
    End Sub


    Protected Sub terminate_plan_participants(ByVal l_pln_prt_id As Int32, ByVal l_pln_id As Int32, ByVal l_grp_ins_id As Int32, ByVal Term_date As String, ByVal l_enr_trm_evt_id As String)
        Dim ErrMsg As OracleParameter
        Try

            Dim termQuery As String = " DECLARE " & _
                                                        " l_response varchar2(10) ; " & _
                                                        " l_db_date date ; " & _
                                     " BEGIN " & _
                                                        " /* Check if a term date is entered now */  " & _
                                                        " if :P_TERMINATION_DATE IS NOT NULL then " & _
                                                         " SELECT " & _
                                                                       " TERMINATION_DATE " & _
                                                         " INTO " & _
                                                                       " l_db_date " & _
                                                         " FROM " & _
                                                                       " PLAN_PARTICIPANTS " & _
                                                         " WHERE " & _
                                                                       " PLN_PRT_ID = :P_PLN_PRT_ID; " & _
                                                         " if :P_TERMINATION_DATE <> nvl(l_db_date, ecs_pkg.infinite_date) then " & _
                                                                       " /* Terminate all dependents as well */ " & _
                                                            " pln_pkg.terminate_emp_dep(:P_GRP_INS_ID, " & _
                                                                                      " :P_PLN_ID, " & _
                                                                                      " :P_PLN_PRT_ID, " & _
                                                                                      " :P_TERMINATION_DATE, " & _
                                                                                      " :P_ENR_TRM_EVT_ID) ; " & _
                                                         " end if ; " & _
                                                    " end if ; " & _
                                                    " :P_MESSAGE :='SUCCESS'; " & _
                                                         " EXCEPTION " & _
                                                             " WHEN OTHERS THEN " & _
                                                                            " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                                            "  ROLLBACK ; " & _
                                    " END ; "
            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(termQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = l_pln_prt_id
            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = l_pln_id
            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Int32).Value = l_grp_ins_id
            If Term_date <> "" Then
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Term_date
            Else
                cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            If l_enr_trm_evt_id = "" Then
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Int32).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ENR_TRM_EVT_ID", OracleType.Int32).Value = l_enr_trm_evt_id
            End If

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()
            con.Close()
            If ErrMsg.Value <> "SUCCESS" Then
                l_Validatetermdate = ErrMsg.Value
            Else
                l_Validatetermdate = "SUCCESS"
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)

        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Public Sub imgbtnFindPlan_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        If rgPlanDetails.MasterTableView.IsItemInserted = True Then
            Dim ucPlanSearch As UserControl = TryCast(TryCast(sender, ImageButton).NamingContainer.FindControl("ucPlanSearch"), UserControl)
            TryCast(ucPlanSearch.FindControl("hfPlanSeaGrpID"), HiddenField).Value = hfEmpGrpID.Value
        End If
    End Sub

    Protected Sub edsPlanDetails_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsPlanDetails.Updated
        If e.Exception Is Nothing Then
            Dim pln_prt_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_PRT_ID
            Dim ucLocations As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucLocations"), UserControl)
            Dim ucCoverages As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucCoverages"), UserControl)
            Dim ucNetworks As UserControl = TryCast(rgPlanDetails.NamingContainer.NamingContainer.FindControl("ucNetworks"), UserControl)
            TryCast(ucLocations.FindControl("hfLocPlnPrtID"), HiddenField).Value = pln_prt_id
            TryCast(ucCoverages.FindControl("hfCvgPlnPartID"), HiddenField).Value = pln_prt_id
            TryCast(ucNetworks.FindControl("hfNetPlnPartID"), HiddenField).Value = pln_prt_id
        End If
    End Sub

    Protected Sub PlnClearFilter(filtergrid As RadGrid)
        For Each Plncol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Plncol Is GridTemplateColumn Then
                Dim PlnClumn As GridTemplateColumn = TryCast(Plncol, GridTemplateColumn)
                PlnClumn.CurrentFilterValue = String.Empty
            End If
        Next

    End Sub

    Protected Sub edsPlanDetails_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPlanDetails.Selecting

        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If hfSelPtyID.Value <> "" And hfEmpGrpInsID.Value <> "" Then
            e.DataSource.Where += String.Format("it.PTY_ID = {0} AND it.GRP_INS_ID = {1}", hfSelPtyID.Value, hfEmpGrpInsID.Value)

        Else
            e.DataSource.Where += String.Format("it.PTY_ID = {0} AND it.GRP_INS_ID = {1}", "0", "0")
        End If

        If rgPlanDetails.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPlanDetails, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub edsPlanDetails_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsPlanDetails.Selected
        edsPlanDetails.Where = ""
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.PLN_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.GRAND_FATHERED_PLAN_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.NON_BILLABLE_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.PLAN_FUNDING_TYPES.PLN_FND_TYP_CODE").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("ENROLL_TERM_EVENTS.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("CREATED_BY").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("CREATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("LAST_UPDATED_BY").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgPlanDetails.MasterTableView.Columns.FindByUniqueName("LAST_UPDATE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo

    End Sub
End Class
