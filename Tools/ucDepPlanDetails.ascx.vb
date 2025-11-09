'=====================================================================================
'' Purpose : To get Plans Details in Enrollment

''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar            14-Nov-2014           Initial
''  Shahithya            17-Sep-2015             RadComboBox Changes (Added Filter="Startswith" Property) 
'' Mohanapriya           28-Mar-2020           Changed to Char datatype for the output oracle parameter for cloud migration
'====================================================================================
'' Grid Used 
'' 1. rgDepPlanDetails - EntityDatasource - edsDepPlanDetails , edsEnrollTermEvents
''
'====================================================================================
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Data

Partial Class Tools_ucDepPlanDetails
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_plnInsert As String
    Dim TermDate As String
    Dim l_ErrorMsg As String = ""

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        edsDepPlanDetails.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        edsEnrollTermEvents.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "EmploymentModel")
        sdsDepPlnEnrollTermEvents.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))


        hfDepPlnInsert.Value = ""

        If Request("Context") = "View" Then
            rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("DeleteCommandColumn").Visible = False
            rgDepPlanDetails.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        End If
    End Sub

    Protected Sub rgDepPlanDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDepPlanDetails.ItemCommand

        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)

            Dim newValues As Hashtable = argument.NewValues
            newValues.Remove("PLANS.PLN_NUM")
            newValues.Remove("PLANS.TERMINATION_DATE")
            newValues.Remove("PLANS.DESCRIPTION")
            newValues.Remove("ENROLL_TERM_EVENTS.DESCRIPTION")
            newValues.Remove("PLANS.GRAND_FATHERED_PLAN_FLAG")
            newValues.Remove("PLANS.EFFECTIVE_DATE")
            newValues.Remove("PLANS.NON_BILLABLE_FLAG")

        End If
        Dim Rcb As RadComboBox = TryCast(e.Item.FindControl("rcbDepPlanEnrollTerm"), RadComboBox)
        If e.CommandName = "Update" Then

            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)

            Dim newValues As Hashtable = argument.NewValues
            Dim oldValues As Hashtable = argument.OldValues
            TermDate = oldValues("TERMINATION_DATE")
            newValues.Remove("PLANS.PLN_NUM")
            newValues.Remove("PLANS.TERMINATION_DATE")
            newValues.Remove("PLANS.DESCRIPTION")
            newValues.Remove("ENROLL_TERM_EVENTS.DESCRIPTION")
            newValues.Remove("PLANS.GRAND_FATHERED_PLAN_FLAG")
            newValues.Remove("PLANS.EFFECTIVE_DATE")
            newValues.Remove("PLANS.NON_BILLABLE_FLAG")
        End If
        If e.CommandName = "ShowFilter" Then
            rgDepPlanDetails.AllowFilteringByColumn = True
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).CommandName = "RemoveFilter"
            rgDepPlanDetails.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDepPlanDetails.AllowFilteringByColumn = False
            DepPlnClearFilter(rgDepPlanDetails)
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).CommandName = "ShowFilter"
            rgDepPlanDetails.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            DepPlnClearFilter(rgDepPlanDetails)
            rgDepPlanDetails.Rebind()
            rgDepPlanDetails.AllowFilteringByColumn = True
        End If

    End Sub

    Protected Sub rgDepPlanDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDepPlanDetails.ItemDataBound


        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgDepPlanDetails.MasterTableView.IsItemInserted Then    '' Insert
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim ucDepPlanSearch As UserControl = TryCast(item.FindControl("ucDepPlanSearch"), UserControl)
                TryCast(ucDepPlanSearch.FindControl("hfDepPlanGrpID"), HiddenField).Value = hfDepEmpGrpID.Value
            End If
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim imgPtyAttachment As ImageButton = TryCast(dataitem.FindControl("imgPtyAttachment"), ImageButton)
            Dim cmditem As GridCommandItem = DirectCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)


            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataitem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure want to delete the Plan - {0}?');", TryCast(dataitem.FindControl("lblDepPlanNum"), Label).Text)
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
                lnkinsbtn.Style.Add("Cursor", "default")
            ElseIf rgDepPlanDetails.MasterTableView.Items.Count = 0 Then
            End If
        End If
    End Sub

    Protected Sub rgDepPlanDetails_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDepPlanDetails.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If Page.ToString.Contains("enroll_aspx") Then
                Page.GetType().InvokeMember("post_term_claims", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, Nothing)
            End If
        End If
    End Sub

    Protected Sub rgDepPlanDetails_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgDepPlanDetails.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If Page.ToString.Contains("enroll_aspx") Then
                Page.GetType().InvokeMember("post_term_claims", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, Nothing)
            End If
        End If
    End Sub

    Protected Sub rgDepPlanDetails_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDepPlanDetails.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        Else
            If Page.ToString.Contains("enroll_aspx") Then
                Page.GetType().InvokeMember("post_term_claims", Reflection.BindingFlags.InvokeMethod, Nothing, Me.Page, Nothing)
            End If
        End If
    End Sub

    Protected Sub rgDepPlanDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDepPlanDetails.PreRender

        If rgDepPlanDetails.MasterTableView.Items.Count <> 0 And rgDepPlanDetails.SelectedIndexes.Count = 0 Then
            rgDepPlanDetails.SelectedIndexes.Add(0)
            rgDepPlanDetails.MasterTableView.Items(0).Selected = True
            rgDepPlanDetails.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgDepPlanDetails.MasterTableView.Items.Count = 0 Then
            Dim ucDepNetworks As UserControl = TryCast(rgDepPlanDetails.NamingContainer.NamingContainer.FindControl("ucDepNetworks"), UserControl)

        End If

        If rgDepPlanDetails.AllowFilteringByColumn Then
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDepPlanDetails.AllowFilteringByColumn Then
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDepPlanDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkDepPlnClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Public Sub imgbtnFindPlan_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)

        If rgDepPlanDetails.MasterTableView.IsItemInserted = True Then
            Dim ucDepPlanSearch As UserControl = TryCast(TryCast(sender, ImageButton).NamingContainer.FindControl("ucDepPlanSearch"), UserControl)
            TryCast(ucDepPlanSearch.FindControl("hfDepPlanGrpID"), HiddenField).Value = hfDepEmpGrpID.Value
        End If
    End Sub

    Protected Sub edsDepPlanDetails_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDepPlanDetails.Inserted
        If e.Exception Is Nothing Then

            Dim grp_ins_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).GRP_INS_ID
            Dim plnId As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_ID
            Dim PLN_PRT_ID As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_PRT_ID
            Dim EFFECTIVE_DATE As Date = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).EFFECTIVE_DATE
            Dim pty_id As Int32 = hfDepPlnPtyID.Value
            Dim Rel_code As String = hfDepRelCode.Value
            Dim Grp_id As Int32 = hfDepEmpGrpID.Value
            Dim CobraFlag As String = hfDepPlnCobraFlag.Value
            dep_pln_prt_insert(grp_ins_id, plnId, PLN_PRT_ID, EFFECTIVE_DATE, pty_id, Rel_code, Grp_id, CobraFlag)

        End If
    End Sub



    Protected Sub dep_pln_prt_insert(ByVal grp_ins_id As Int32, ByVal Pln_id As Int32, ByVal Pln_prt_id As Int32, ByVal Effective_date As Date, ByVal pty_id As Int32, ByVal RelCode As String, ByVal Grp_id As Int32, ByVal cobarFlag As String)
        Dim Errmsg As OracleParameter
        Try
            Dim Query As String = " DECLARE " & _
                                                  " l_count NUMBER ; " & _
                                  " BEGIN " & _
                                                  " /* For this event to happen, the group must has chosen TPA Administered COBRA option */ " & _
                                                  " IF cobra_pkg.grp_has_tpa_cobra(:P_GRP_ID) = ecs_pkg.const_true THEN " & _
                                                       " /* Only Spouse or a dependent who is a student */ " & _
                                                       " IF :P_REL_CODE = 'SPOUSE' " & _
                                                          " AND cobra_pkg.cobra_allowed_plan(:P_PLN_ID) = ecs_pkg.const_true THEN " & _
                                                          " /* See if there was a initial report for this person */ " & _
                                                          " SELECT " & _
                                                                        " COUNT(*) " & _
                                                          " INTO " & _
                                                                        " l_count " & _
                                                          " FROM " & _
                                                                        " cobra_outbound_letters cl " & _
                                                                        " , cobra_letter_types clt " & _
                                                          " WHERE " & _
                                                                        " cl.grp_ins_id = :P_GRP_INS_ID " & _
                                                                        " AND cl.cbr_let_id = clt.cbr_let_id  " & _
                                                                        " AND cl.recipient_pty_id = :P_PTY_ID " & _
                                                                        " AND clt.cbr_let_code = 'COBRA_INIT' ; " & _
                                                   " IF l_count = 0 THEN " & _
                                                     " cobra_pkg.cbr_ins_event(p_grp_ins_id => :P_GRP_INS_ID " & _
                                                                            " , p_pln_prt_id => :P_PLN_PRT_ID " & _
                                                                            " , p_cobra_flag => :P_COBRA_FLAG " & _
                                                                            " , p_event_date => :P_EFFECTIVE_DATE) ; " & _
                                                   " END IF ; " & _
                                                " END IF ; " & _
                                             " END IF ; " & _
                                             " :P_MESSAGE := 'SUCCESS'; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                "  ROLLBACK ; " & _
                                                "  DELETE FROM plan_participants WHERE pln_prt_id = :P_PLN_PRT_ID ;" & _
                                " END  ;"

            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = Pln_id
            cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = Grp_id
            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Int32).Value = grp_ins_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = pty_id
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = Effective_date
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = Pln_prt_id
            cmd.Parameters.Add("P_REL_CODE", OracleType.VarChar).Value = RelCode
            cmd.Parameters.Add("P_COBRA_FLAG", OracleType.VarChar).Value = cobarFlag
            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)

            cmd.ExecuteNonQuery()
            con.Close()
            Errmsg.Value = Errmsg.Value.ToString().Trim()
            If Errmsg.Value <> "SUCCESS" Then
                l_plnInsert = Errmsg.Value
            Else
                l_plnInsert = "SUCCESS"
            End If
        Catch ex As Exception
            l_plnInsert = ex.Message.ToString
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Protected Sub edsDepPlanDetails_Selected(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectedEventArgs) Handles edsDepPlanDetails.Selected
        edsDepPlanDetails.Where = ""
    End Sub

    Protected Sub edsDepPlanDetails_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsDepPlanDetails.Selecting


        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If hfDepPlnPtyID.Value <> "" And hfDepEmpGrpInsID.Value <> "" Then
            e.DataSource.Where += String.Format("it.PTY_ID = {0} AND it.GRP_INS_ID = {1}", hfDepPlnPtyID.Value, hfDepEmpGrpInsID.Value)

        Else
            e.DataSource.Where += String.Format("it.PTY_ID = {0} AND it.GRP_INS_ID = {1}", "0", "0")
        End If

        If rgDepPlanDetails.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgDepPlanDetails, e.DataSource.Where).ToUpper
        End If

    End Sub

    Protected Sub edsDepPlanDetails_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsDepPlanDetails.Updated

    End Sub

    Protected Sub dep_pln_prt_update(ByVal grp_ins_id As Int32, ByVal Pln_id As Int32, ByVal Pln_prt_id As Int32, ByVal Termination_Date As Date, ByVal pty_id As Int32, ByVal RelCode As String, ByVal Grp_id As Int32, ByVal cobarFlag As String, ByVal oldTerm As String, ByVal EventCode As String)
        Dim Errmsg As OracleParameter
        Try
            Dim Query As String = " DECLARE " & _
                                            " l_term_date_new date ; " & _
                                            " l_term_date_old date ; " & _
                                  " BEGIN " & _
                                            " l_term_date_new := :P_TERMINATION_DATE ; " & _
                                            " l_term_date_old := :P_OLD_TERM_DATE ; " & _
                                            " IF cobra_pkg.grp_has_tpa_cobra(:P_GRP_ID) = ecs_pkg.const_true THEN " & _
                                                        " /* Only Spouse or a dependent who is a student */ " & _
                                                        " /* Added on 01-30-04 by Peru for allowing letter generation for Child based on Events.*/ " & _
                                                " IF (:P_REL_CODE = 'SPOUSE' OR cobra_pkg.dep_is_student(:P_PTY_ID)=ecs_pkg.const_true OR " & _
                                                     " cobra_pkg.dep_allowed_letter(:P_EVENT_CODE) = ecs_pkg.const_true ) " & _
                                                     " AND  cobra_pkg.cobra_allowed_plan(:P_PLN_ID) = ecs_pkg.const_true THEN " & _
                                                         " IF l_term_date_new IS NOT NULL " & _
                                                             " AND l_term_date_new <> NVL(l_term_date_old, ecs_pkg.infinite_date) THEN " & _
                                                                " /* See if this record is terminated */ " & _
                                                                " /* Criteria - old value is different from the new value */ " & _
                                                                " /* Schedule letter for the event */ " & _
                                                                " cobra_pkg.cbr_term_event(p_grp_ins_id => :P_GRP_INS_ID " & _
                                                                                       " , p_pln_prt_id => :P_PLN_PRT_ID " & _
                                                                                       " , p_cobra_flag => :P_COBRA_FLAG " & _
                                                                                       " , p_event_code => :P_EVENT_CODE " & _
                                                                                       " , p_event_date => :P_TERMINATION_DATE) ; " & _
                                                        " END IF ; " & _
                                                " END IF ; " & _
                                            " END IF ;  " & _
                                            " :P_MESSAGE := 'SUCCESS'; " & _
                                " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                "  ROLLBACK ; " & _
                                 " END;  "



            con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PLN_ID", OracleType.Int32).Value = Pln_id
            cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = Grp_id
            cmd.Parameters.Add("P_GRP_INS_ID", OracleType.Int32).Value = grp_ins_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Int32).Value = pty_id
            cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = Termination_Date
            cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Int32).Value = Pln_prt_id
            cmd.Parameters.Add("P_REL_CODE", OracleType.VarChar).Value = RelCode
            cmd.Parameters.Add("P_COBRA_FLAG", OracleType.VarChar).Value = cobarFlag
            If EventCode <> "" Then
                cmd.Parameters.Add("P_EVENT_CODE", OracleType.VarChar).Value = EventCode
            Else
                cmd.Parameters.Add("P_EVENT_CODE", OracleType.VarChar).Value = DBNull.Value
            End If

            If oldTerm <> "" Then
                cmd.Parameters.Add("P_OLD_TERM_DATE", OracleType.DateTime).Value = Convert.ToDateTime(oldTerm)
            Else
                cmd.Parameters.Add("P_OLD_TERM_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)

            cmd.ExecuteNonQuery()
            con.Close()
            Errmsg.Value = Errmsg.Value.ToString().Trim()
            If Errmsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(Errmsg.Value)
                l_ErrorMsg = Errmsg.Value
            Else
                l_ErrorMsg = ""
            End If
        Catch ex As Exception
            l_plnInsert = ex.Message.ToString
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub DepPlnClearFilter(filtergrid As RadGrid)
        For Each DepPlncol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf DepPlncol Is GridTemplateColumn Then
                Dim DepPlnClumn As GridTemplateColumn = TryCast(DepPlncol, GridTemplateColumn)
                DepPlnClumn.CurrentFilterValue = String.Empty
            End If
        Next

    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.PLN_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.GRAND_FATHERED_PLAN_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.EFFECTIVE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.TERMINATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("PLANS.NON_BILLABLE_FLAG").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("ENR_TRM_EVT_ID").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("ENROLL_TERM_EVENTS.DESCRIPTION").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("CREATED_BY").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("CREATION_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("LAST_UPDATED_BY").CurrentFilterFunction = GridKnownFunction.StartsWith
        rgDepPlanDetails.MasterTableView.Columns.FindByUniqueName("LAST_UPDATE_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo

    End Sub

    Protected Sub edsDepPlanDetails_Updating(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsDepPlanDetails.Updating
        If e.Exception Is Nothing Then


            Dim grp_ins_id As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).GRP_INS_ID
            Dim plnId As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_ID
            Dim PLN_PRT_ID As Int32 = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).PLN_PRT_ID
            Dim Termination_Date As Date = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).TERMINATION_DATE
            Dim pty_id As Int32 = hfDepPlnPtyID.Value
            Dim Rel_code As String = hfDepRelCode.Value
            Dim Grp_id As Int32 = hfDepEmpGrpID.Value
            Dim CobraFlag As String = hfDepPlnCobraFlag.Value
            Dim Enr_trm_evt_id As Int32
            If DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).ENR_TRM_EVT_ID IsNot Nothing Then
                Enr_trm_evt_id = DirectCast(e.Entity, EmploymentModel.PLAN_PARTICIPANTS).ENR_TRM_EVT_ID
            Else
                Enr_trm_evt_id = Nothing
            End If

            Dim EventCode As String

            If Enr_trm_evt_id = Nothing Then
                EventCode = ""
            Else

                Try
                    con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
                    con.Open()
                    Dim EventQuery As String = "SELECT event_code FROM enroll_term_events WHERE enr_trm_evt_id = " & Enr_trm_evt_id & " "

                    cmd = New OracleCommand(EventQuery, con)
                    EventCode = cmd.ExecuteScalar.ToString()

                Catch ex As Exception
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
            Dim OldTerm As String
            If TermDate <> "" Then
                OldTerm = TermDate
            Else
                OldTerm = ""
            End If

            dep_pln_prt_update(grp_ins_id, plnId, PLN_PRT_ID, Termination_Date, pty_id, Rel_code, Grp_id, CobraFlag, OldTerm, EventCode)

            If l_ErrorMsg <> "" Then
                e.Cancel = True
            End If
        End If
    End Sub
End Class
