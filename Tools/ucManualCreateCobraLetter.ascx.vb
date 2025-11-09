'' Purpose : To  Cobra/Cobra Letters

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  12-10-2015           Initial (Using this usercontrol for CobraLetter Page)
'' Yogesh                   28-01-2016           Fix the alignment issue, provided sorting in grids.

Imports System.Data
Imports System.Data.OracleClient
Imports Telerik.Web.UI
Partial Class Tools_ucManualCreateCobraLetter
    Inherits System.Web.UI.UserControl
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsEmployees.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsDependants.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsEvents.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Dim rcbGroup As RadComboBox = TryCast(ucCobraGroup.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.AutoPostBack = True
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"
        AddHandler rcbGroup.SelectedIndexChanged, AddressOf rcbGroup_SelectedIndexChanged

        '' Added by Yogesh on 02-12-2016
        TryCast(ucCobraGroup.FindControl("hfCobraAdmin"), HiddenField).Value = "T"
    End Sub
    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        rgEmployees.MasterTableView.GetColumn("SSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEmployees.MasterTableView.GetColumn("LastName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEmployees.MasterTableView.GetColumn("FirstName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgEmployees.MasterTableView.GetColumn("DOB").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgEmployees.MasterTableView.GetColumn("HireDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgEmployees.MasterTableView.GetColumn("TermDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgEmployees.MasterTableView.GetColumn("Event").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

        rgDependants.MasterTableView.GetColumn("DEPSSN").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgDependants.MasterTableView.GetColumn("DEPNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgDependants.MasterTableView.GetColumn("FNAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        rgDependants.MasterTableView.GetColumn("DEPDOB").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        rgDependants.MasterTableView.GetColumn("DEPRELATIONSHIP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith

    End Sub
    Protected Sub rcbGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbCobraGroups As RadComboBox = TryCast(sender, RadComboBox)
        If TryCast(sender, RadComboBox).SelectedValue <> "" Then
            rtbGrpsName.Text = hfCobraGroupName.Value
            rcbCobraGroups.Focus()
            rgEmployees.Rebind()
        Else
            rgEmployees.Rebind()
        End If
    End Sub

    Protected Sub rgEmployees_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgEmployees.ItemCommand
        If e.CommandName = "RowClick" Then
            rgDependants.Rebind()
        End If
        If e.CommandName = "ShowFilter" Then
            rgEmployees.AllowFilteringByColumn = True
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgEmployees.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgEmployees.AllowFilteringByColumn = False
            EmpClearFilter(rgEmployees)
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgEmployees.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpClearFilter(rgEmployees)
            rgEmployees.Rebind()
            rgEmployees.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub EmpClearFilter(ByVal filtergrid As RadGrid)
        For Each EmpCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf EmpCol Is GridColumn Then
                Dim EmpClumn As GridColumn = TryCast(EmpCol, GridColumn)
                EmpClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgEmployees_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgEmployees.PreRender
        If rgEmployees.MasterTableView.Items.Count > 0 And rgEmployees.SelectedIndexes.Count = 0 Then
            rgEmployees.SelectedIndexes.Add(0)
            rgEmployees.MasterTableView.Items(0).Selected = True
            rgEmployees.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
        If rgEmployees.MasterTableView.Items.Count = 0 Then
            rgDependants.Rebind()
        End If

        If rgEmployees.AllowFilteringByColumn Then
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgEmployees.AllowFilteringByColumn Then
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgEmployees.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraEmpClearFilter"), LinkButton).Visible = False
        End If


    End Sub

    Protected Sub rgDependants_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDependants.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgDependants.AllowFilteringByColumn = True
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgDependants.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgDependants.AllowFilteringByColumn = False
            EmpClearFilter(rgDependants)
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).CommandName = "ShowFilter"
            rgDependants.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            EmpClearFilter(rgDependants)
            rgDependants.Rebind()
            rgDependants.AllowFilteringByColumn = True
        End If
    End Sub
    '' Commented by Yogesh on 15-Feb-2016

    'Protected Sub EmpClearFilter(ByVal filtergrid As RadGrid)
    '    For Each DepCol As GridColumn In filtergrid.MasterTableView.Columns
    '        If TypeOf DepCol Is GridTemplateColumn Then
    '            Dim DepClumn As GridTemplateColumn = TryCast(DepCol, GridTemplateColumn)
    '            DepClumn.CurrentFilterValue = String.Empty
    '        End If
    '    Next
    'End Sub

    Protected Sub rgDependants_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDependants.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            TryCast(e.Item.FindControl("cbDepCobra"), CheckBox).Checked = (rgEmployees.MasterTableView.GetSelectedItems(0).GetDataKeyValue("cobra_flag") = "Y")
        End If
    End Sub

    Protected Sub rgDependants_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDependants.PreRender
        If rgDependants.MasterTableView.Items.Count > 0 And rgDependants.SelectedIndexes.Count = 0 Then
            rgDependants.SelectedIndexes.Add(0)
            rgDependants.MasterTableView.Items(0).Selected = True
            ''   rgDependants.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
        If rgDependants.AllowFilteringByColumn Then
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgDependants.AllowFilteringByColumn Then
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgDependants.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkCobraDepClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rbCreateLetter_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateLetter.Click
        '' Dim l_validateMessage As String
        Dim ErrorMsg As OracleParameter
        Dim l_sqlconnstr As New ConnString
        ''   Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim grpInsID As String = ""
        Dim ptyRelID As String = "0"
        Dim EventDate As String = ""
        Dim EventCode As String = ""

        EventDate = Format(rdpDate.SelectedDate, "MM-dd-yyyy")
        EventCode = IIf(rcbEvents.SelectedValue = "", "NULL", rcbEvents.SelectedValue)

        For Each item As GridDataItem In rgEmployees.SelectedItems
            If grpInsID = "" Then
                grpInsID = item.GetDataKeyValue("grp_ins_id")
            Else
                grpInsID = grpInsID & "," & item.GetDataKeyValue("grp_ins_id")
            End If
        Next


        For Each item As GridDataItem In rgDependants.SelectedItems
            If ptyRelID = "" Then
                ptyRelID = item.GetDataKeyValue("pty_rel_id")
            Else
                ptyRelID = ptyRelID & "," & item.GetDataKeyValue("pty_rel_id")
            End If
        Next

        Try
            Dim CreateManualLetter As String = " DECLARE " & _
                                                        " l_prev_rec NUMBER ; " & _
                                                        " l_prt_pty_id NUMBER := 0  ; " & _
                                                        " l_pln_prt_id  plan_participants.pln_prt_id%type := Null; " & _
                                                " BEGIN " & _
                                                        " FOR pty_rec IN ( " & _
                                                                            " SELECT grp_ins_id, pty_id FROM group_insured WHERE grp_ins_id IN (" & grpInsID & ") " & _
                                                                        " ) " & _
                                                        " LOOP " & _
                                                            " BEGIN " & _
                                                                " cobra_pkg.sch_cobra_letter(p_grp_ins_id => pty_rec.grp_ins_id " & _
                                                                        " , p_pln_prt_id => NULL " & _
                                                                        " , p_event_code => :P_EVENT_CODE " & _
                                                                        " , p_event_date => :P_EVENT_DATE); " & _
                                                            " EXCEPTION " & _
                                                                " WHEN OTHERS THEN " & _
                                                                    " :P_MESSAGE := SQLERRM ; " & _
                                                                    " ROLLBACK ; " & _
                                                                    " RETURN ; " & _
                                                            " END ; " & _
                                                " /* -- Generate dependent letters only when when options 'FAMILY'   */  " & _
                                                            " IF '" & rcbLetterCreation.SelectedValue & "' = 'EF' " & _
                                                                                                                    " THEN " & _
                                                " /* -- Create letters for SPOUSE only.  */  " & _
                                                                    "  FOR rec IN (  " & _
                                                                                    " SELECT " & _
                                                                                            " pp.pty_id, max(pp.pln_prt_id) pp_pln_prt_id " & _
                                                                                    " FROM " & _
                                                                                            " Plan_participants pp   " & _
                                                                                            " ,Party_relationships pr " & _
                                                                                            " ,relationship_types rt  " & _
                                                                                    " WHERE " & _
                                                                                            " pr.principal_pty_id = pty_rec.pty_id " & _
                                                                                            " AND pp.pty_id = pr.RELATED_PTY_ID " & _
                                                                                            " AND rt.rel_typ_id = pr.rel_typ_id " & _
                                                                                            " AND rt.rel_code ='SPOUSE' " & _
                                                                                            " AND cobra_pkg.cobra_allowed_plan(pp.pln_id) = ecs_pkg.const_true  " & _
                                                                                    " GROUP BY " & _
                                                                                                " pp.pty_id " & _
                                                                                    " ) " & _
                                                                                " LOOP " & _
                                                                                        " IF l_prt_pty_id <> rec.pty_id THEN   " & _
                                                "  /* -- qms$forms_errors.push(   'rec.pp_pln_prt_id' ||rec.pp_pln_prt_id ); */ " & _
                                                "  /*  --Check if the party has any cobra allowd plans, unless let user massage  */  " & _
                                                                                                " IF  rec.pp_pln_prt_id IS NOT NULL " & _
                                                                                                                                    " THEN  " & _
                                                                                                    " BEGIN " & _
                                                                                                            " cobra_pkg.sch_cobra_letter(" & _
                                                                                                                                        " p_grp_ins_id => pty_rec.grp_ins_id " & _
                                                                                                                                        " , p_pln_prt_id => rec.pp_pln_prt_id " & _
                                                                                                                                        " , p_event_code => :P_EVENT_CODE " & _
                                                                                                                                        " , p_event_date => :P_EVENT_DATE); " & _
                                                                                                    " EXCEPTION " & _
                                                                                                        " WHEN OTHERS THEN " & _
                                                                                                            " :P_MESSAGE := SQLERRM ; " & _
                                                                                                            " ROLLBACK ; " & _
                                                                                                            " RETURN ; " & _
                                                                                                    " END ; " & _
                                                                                                "  END IF; " & _
                                                                                        " ELSE " & _
                                                                                                " l_prt_pty_id  :=  rec.pty_id   ;  " & _
                                                                                        " END IF; " & _
                                                                                " END LOOP ;  " & _
                                                                " END IF; " & _
                                                            " END LOOP ; " & _
                                                "  /* -- Check if event code is for dependent  */  " & _
                                                        " IF '" & rcbLetterCreation.SelectedValue & "' = 'EE' THEN " & _
                                                                                        " FOR pty_rel_rec IN ( " & _
                                                                                                                " SELECT pr.principal_pty_id, pr.related_pty_id, p.fid_ssn FROM party_relationships pr JOIN parties p ON (p.pty_id = pr.related_pty_id) WHERE pr.pty_rel_id IN (" & ptyRelID & ") " & _
                                                                                                            " )   " & _
                                                                                        " LOOP " & _
                                                " /* --Be sure the dependants are belong to the correct the insured  person  */ " & _
                                                                        " IF ( :P_EMP_PTY_ID = pty_rel_rec.principal_pty_id) " & _
                                                                                                                            " THEN " & _
                                                " /* --Make sure if the dependent person is in correct group insured. */ " & _
                                                " /* COBRA_FLAG value is copied from Employee to Dependant, hence the values are same all the same */ " & _
                                                " /* Therefore, removing the following IF condition */ " & _
                                                " /*IF ((:P_COBRA_FLAG = 'Y' AND :P_COBRA_FLAG ='Y') OR (:P_COBRA_FLAG  = 'N' AND :P_COBRA_FLAG ='N') ) THEN*/ " & _
                                                " /* --Get the pln_prt_id for the given depedant and cobra allowed plans */ " & _
                                                " /* --Consider  the latest pln_prt id -- Peru --12/30/2008 */ " & _
                                                    " FOR rec IN ( " & _
                                                                    " SELECT " & _
                                                                            " max(pln_prt_id)  pln_prt_id " & _
                                                                    " FROM " & _
                                                                            " Plan_participants " & _
                                                                    " WHERE " & _
                                                                            " pty_id = pty_rel_rec.related_pty_id  " & _
                                                                            " AND cobra_pkg.cobra_allowed_plan(pln_id) = ecs_pkg.const_true " & _
                                                                            " /* -- ORDER BY effective_date DESC */ " & _
                                                                " ) " & _
                                                    " LOOP " & _
                                                        " l_pln_prt_id  := rec.pln_prt_id ; " & _
                                                    " END LOOP ; " & _
                                                        " /* --Check if the party has any cobra allowd plans, unless let user massage */ " & _
                                                        " IF l_pln_prt_id IS NOT NULL " & _
                                                        " THEN " & _
                                                            " BEGIN " & _
                                                                " cobra_pkg.sch_cobra_letter(p_grp_ins_id => :P_EMP_GRP_INS_ID " & _
                                                                                    " , p_pln_prt_id => l_pln_prt_id " & _
                                                                                    " , p_event_code => :P_EVENT_CODE " & _
                                                                                    " , p_event_date => :P_EVENT_DATE); " & _
                                                            " EXCEPTION " & _
                                                                " WHEN OTHERS THEN " & _
                                                                    " :P_MESSAGE := SQLERRM ; " & _
                                                                    " ROLLBACK ; " & _
                                                                    " RETURN ; " & _
                                                            " END ; " & _
                                                        " ELSE " & _
                                                            " :P_MESSAGE := 'No Cobra allowed plans for the ssn: ' || pty_rel_rec.fid_ssn ; " & _
                                                            " ROLLBACK ; " & _
                                                            " RETURN ; " & _
                                                        " END IF; " & _
                                                " /*ELSE*/ " & _
                                                    " /*:P_MESSAGE := 'Wrong Dependant Selection for SSN: ' || pty_rel_rec.fid_ssn ;*/ " & _
                                                " /*END IF;*/ " & _
                                            " ELSE " & _
                                                " :P_MESSAGE :='Wrong Dependant and Employee selection for the SSN: ' || pty_rel_rec.fid_ssn ;   " & _
                                                " ROLLBACK ; " & _
                                                " RETURN ; " & _
                                            " END IF; " & _
                                        " END LOOP ; " & _
                                            " END IF;    " & _
                                        " COMMIT ; " & _
                                    "  /* --qms$forms_errors.push('Letters Scheduled for the selected members') ; */ " & _
                                     " :P_MESSAGE :='SUCCESS'; " & _
                                " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                " END; "

            con.Open()
            cmd = New OracleCommand(CreateManualLetter, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_EMP_PTY_ID", OracleType.Number, 10).Value = rgEmployees.MasterTableView.DataKeyValues(rgEmployees.SelectedItems(0).ItemIndex)("pty_id")
            cmd.Parameters.Add("P_EMP_GRP_INS_ID", OracleType.Number, 10).Value = rgEmployees.MasterTableView.DataKeyValues(rgEmployees.SelectedItems(0).ItemIndex)("grp_ins_id")
            If EventDate <> "" Then
                cmd.Parameters.Add("P_EVENT_DATE", OracleType.DateTime).Value = CDate(EventDate)
            Else
                cmd.Parameters.Add("P_EVENT_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_EVENT_CODE", OracleType.VarChar, 10).Value = EventCode

            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()

            If ErrorMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Letters Scheduled for the selected members")
            End If

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub btnCobraRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnCobraRebind.Click
        rtbGrpsName.Text = hfCobraGroupName.Value
        rgEmployees.Rebind()
    End Sub

    
End Class
