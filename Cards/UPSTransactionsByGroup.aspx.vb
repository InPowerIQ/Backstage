'================================================================================================================================
' Purpose : To Create the UPS Transactions by Group 

'     Who             When          What
'' --------        -------        -------
''  Revathi.G      20-Oct-15      Intial
''  Revathi.G      02-Nov-2015    To change the Filter Condition for Upper and Lower Case  
''  Saranya. A     07-Jan-2016    Added validation and changes in query resolve problem in create transaction
''  Vignesh        12-Sep-2016    Added Stylesheet Link.
''  Dhivyalakshmi S  06-Jan-2019   Added a new column MemberID in GetParticipants().
''  Divya V          31-Mar-2020   Cloud Migration - Changed Varchar as char with size 2000
'' ================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Partial Class Cards_UPSTransactionsByGroup
    Inherits System.Web.UI.Page
    Dim l_sqlConnStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsPlanParticipants.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "Group_SelectedIndexChange"
        rcbGroup.OnClientDropDownClosed = "Group_DropDownClosed"
        rcbGroup.TabIndex = "1"
        rcbGroup.Focus()

        If Not Page.IsPostBack Then
            rgParticipants.DataSource = ""
            rgParticipants.Rebind()
        End If
        rbCreateTxns.Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
    End Sub

    Protected Sub GetParticipants()
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        If hfGrpID.Value <> "" And rdpAsOfDate.SelectedDate.ToString <> "" Then
            Try
                Dim Query As String = " SELECT " & _
                                               "     pp.pln_prt_id" & _
                                               "    , p.name" & _
                                               "    , p.middle_initial" & _
                                               "    , p.first_name" & _
                                               "    , p.fid_ssn" & _
                                               "    , p.member_id             " & _
                                               "    , TO_CHAR(pp.effective_date,'MM-dd-RRRR') effective_date " & _
                                               "    , TO_CHAR(pp.termination_date,'MM-dd-RRRR') termination_date " & _
                                               "  FROM" & _
                                               "        plan_participants pp " & _
                                               "        JOIN parties       	p   ON (p.pty_id = pp.pty_id)" & _
                                               "  WHERE" & _
                                               "       ' " & Format(rdpAsOfDate.SelectedDate, "dd-MMM-yyyy").ToString & " '  between trunc(effective_date) and trunc(nvl(termination_date,ecs_pkg.infinite_date))" & _
                                               "        AND pp.pln_id in " & _
                                               "            ( " & _
                                               "            SELECT " & _
                                               "                    pln_id " & _
                                               "            FROM  " & _
                                               "                    plans " & _
                                               "            WHERE " & _
                                               "                    pln_typ_id IN" & _
                                               "                        (" & _
                                               "                        SELECT " & _
                                               "                                pln_typ_id " & _
                                               "                        FROM " & _
                                               "                                txn_plan_types " & _
                                               "                        WHERE " & _
                                               "                                txn_type = 'U'" & _
                                               "                        )" & _
                                               "                        AND id_card_flag = 'Y'" & _
                                               "                        AND grp_id = " & hfGrpID.Value &
                                               "             )" & _
                                               "            AND pp.grp_ins_id in " & _
                                               "            (" & _
                                               "                SELECT " & _
                                               "                        grp_ins_id" & _
                                               "                FROM " & _
                                               "                        plan_participants" & _
                                               "                WHERE  " & _
                                               "                        nvl(DECODE(" & hfRepLocID.Value & ",0,NULL," & hfRepLocID.Value & "), bil_pkg.get_prt_bil_rep_loc(pln_prt_id, '" & Format(rdpAsOfDate.SelectedDate, "dd-MMM-yyyy").ToString & "')) = bil_pkg.get_prt_bil_rep_loc(pln_prt_id, '" & Format(rdpAsOfDate.SelectedDate, "dd-MMM-yyyy").ToString & "')" & _
                                               "                        AND grp_ins_id in " & _
                                               "                        (" & _
                                               "                            SELECT grp_ins_id " & _
                                               "                            FROM   group_insured" & _
                                               "                            WHERE  grp_id = " & hfGrpID.Value &
                                               "                        )" & _
                                               "            )" & _
                                               "   ORDER BY    " & _
                                               "       p.fid_ssn, p.dep_id"

                con.Open()
                sdsPlanParticipants.SelectCommand = Query
                rgParticipants.DataSourceID = sdsPlanParticipants.ID
                rgParticipants.DataBind()
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Finally
                con.Close()
            End Try
        Else
            rgParticipants.DataSourceID = ""
            rgParticipants.DataSource = String.Empty
            rgParticipants.Rebind()

        End If
    End Sub

    Protected Sub rbGetParticipants_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetParticipants.Click
        GetParticipants()
    End Sub

    Protected Sub btnRebindData_Click(sender As Object, e As System.EventArgs) Handles btnRebindData.Click
        GetParticipants()
    End Sub

    Protected Sub rbCreateTxns_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbCreateTxns.Click
        Dim l_msg As OracleParameter
        Dim successmsg As String = ""
        Dim Pln_Prt_Id As String = ""
        For Each Item As GridDataItem In rgParticipants.SelectedItems
            If Pln_Prt_Id = "" Then
                Pln_Prt_Id = Item.GetDataKeyValue("PLN_PRT_ID")
            Else
                Pln_Prt_Id = Pln_Prt_Id & "," & Item.GetDataKeyValue("PLN_PRT_ID")
            End If
        Next

        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.Open()
        Try
            Dim SQuery As String =
                                 " DECLARE " & _
                                          " l_pln_typ_id		    plan_types.pln_typ_id%TYPE; " & _
                                          " l_pln_typ_code		    plan_types.pln_typ_code%TYPE; " & _
                                          " l_eff_date		        date; " & _
                                          " l_user			        varchar2(100); " & _
                                          " l_effdt			        date; " & _
                                          " l_trmdt			        date; " & _
                                          " l_principal_pty_id	    parties.pty_id%TYPE; " & _
                                          " l_cobra_flag		    varchar2(1); " & _
                                          " l_pln_id			    NUMBER ; " & _
                                          " l_pty_id			    NUMBER ; " & _
                                          " l_grp_ins_id		    NUMBER ; " & _
                                          " l_pln_part_eff_date		DATE ; " & _
                                          " l_pln_part_term_date	DATE ; " & _
                                          " l_pty_fid_ssn           VARCHAR2(20) ;" & _
                                          " l_cursor                SYS_REFCURSOR ; " & _
                              " BEGIN " & _
                              " SELECT USER INTO l_user FROM dual ; " & _
                              " 	OPEN l_cursor FOR " & _
                               " 		SELECT " & _
                               " 			pp.pln_id " & _
                               " 			, pp.pty_id " & _
                               " 			, pp.grp_ins_id " & _
                               " 			, pp.effective_date " & _
                               "            , pp.termination_date " & _
                               "            , p.fid_ssn" & _
                               " 		FROM " & _
                               " 			plan_participants pp " & _
                               "            JOIN  parties     p ON (p.pty_id = pp.pty_id) " & _
                               " 		WHERE " & _
                               " 			pp.pln_prt_id IN (" & Pln_Prt_Id & ") ; " & _
                               " 	    LOOP " & _
                               " 		FETCH l_cursor INTO l_pln_id, l_pty_id, l_grp_ins_id, l_pln_part_eff_date, l_pln_part_term_date, l_pty_fid_ssn ; " & _
                               " 		EXIT WHEN l_cursor%NOTFOUND ; " & _
                               " 		/* Get the Plan Type ID */ " & _
                               " 			SELECT " & _
                               " 				pt.pln_typ_id " & _
                               "                , pt.pln_typ_code " & _
                               " 			INTO	 " & _
                               " 				l_pln_typ_id      " & _
                               "                , l_pln_typ_code " & _
                               " 			FROM " & _
                               " 				plans		p " & _
                               "                JOIN plan_types	pt	ON (pt.pln_typ_id = p.pln_typ_id) " & _
                               " 			WHERE " & _
                               " 				p.pln_id = l_pln_id  ; " & _
                               " 		/* Get the original eff date */ " & _
                               " 				l_eff_date  := card_pkg.get_orig_cvg_eff_dt(l_pty_id,l_pln_typ_code) ; " & _
                               "                 IF l_eff_date IS NULL THEN " & _
                               "                          l_eff_date := l_pln_part_eff_date ; " & _
                               "                 END IF ; " & _
                               " 				/* If this party exists in ups txns with out batch id */ " & _
                               "                BEGIN " & _
                               " 				SELECT " & _
                               " 					effdt " & _
                               "                    , trmdt " & _
                               " 				INTO  " & _
                               "                        l_effdt " & _
                               "                        , l_trmdt " & _
                               " 			    FROM " & _
                               "                        ups_txns " & _
                               " 				WHERE " & _
                               " 					pty_id  = l_pty_id  " & _
                               "                    AND pln_typ_id = l_pln_typ_id " & _
                               "                    AND crd_bat_id is null ; " & _
                               "              IF ( trunc(l_effdt) <> trunc(l_eff_date) OR " & _
                               "                trunc(nvl(l_trmdt,ecs_pkg.infinite_date)) <> trunc(nvl(l_pln_part_term_date,ecs_pkg.infinite_date)) ) THEN " & _
                               "                :P_MESSAGE := 'Un processed UPS txn exists for this party '||l_pty_fid_ssn||' with different effective or termination date' ; " & _
                               "                 ROLLBACK ; " & _
                               "                 RETURN ; " & _
                               " 			END IF; " & _
                               " 		EXCEPTION " & _
                               " 			WHEN NO_DATA_FOUND THEN " & _
                               "                    /* Get the employee details (employee pty id, and the cobra flag) */ " & _
                               " 			SELECT " & _
                               "                        pty_id " & _
                               "                        , cobra_flag " & _
                               " 			INTO " & _
                               " 				       l_principal_pty_id " & _
                               "                       , l_cobra_flag " & _
                               " 			FROM " & _
                               " 				      group_insured " & _
                               "			WHERE " & _
                               " 				        grp_ins_id = l_grp_ins_id ; " & _
                               "            /* Insert ups txns */ " & _
                               "                card_pkg.ups_insert( " & _
                               "                                     p_ins_pty_id		=> l_pty_id " & _
                               "                                     ,p_pln_typ_id		=> l_pln_typ_id " & _
                               "                                     ,p_prin_pty_id		=> l_principal_pty_id " & _
                               "                                     ,p_grp_ins_id 		=> l_grp_ins_id " & _
                               "                                     ,p_eff_date    	=> l_eff_date " & _
                               "                                     ,p_trm_date  		=> l_pln_part_term_date " & _
                               "                                     ,p_cobra_flag 		=> l_cobra_flag " & _
                               "                                     ,p_add_change_flag	=> 'A' " & _
                                                                " ); " & _
                               "		END; " & _
                               " 	END LOOP ; " & _
                               "    CLOSE l_cursor ; " & _
                               "    COMMIT ; " & _
                               "   :P_MESSAGE := 'UPS Transactions Created Successfully.' ; " & _
                               "   EXCEPTION " & _
                               "   WHEN OTHERS THEN " & _
                               "   :P_MESSAGE := 'ERR In CARD_TXNS == ' || SQLERRM ; " & _
                               "    ROLLBACK ; " & _
                               "   END; "

            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text
            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_msg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_msg)
            cmd.ExecuteNonQuery()
            l_msg.Value = l_msg.Value.ToString().Trim()
            If l_msg.Value.ToString <> "SUCCESS" Then
                successmsg = l_msg.Value.ToString
                ramUPSTransactionsByGroup.Alert(l_msg.Value)
            End If
        Catch ex As Exception
            ramUPSTransactionsByGroup.Alert(ex.Message.ToString)
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If successmsg = "UPS Transactions Created Successfully." Then
            TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).SelectedValue = ""
            TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox).Text = ""
            rcbReportingLocation.Text = ""
            rdpAsOfDate.Clear()
            rtbDescription.Text = ""
            rtbGrpName.Text = ""
            hfGrpID.Value = ""
            hfRepLocID.Value = 0
            rgParticipants.DataSourceID = ""
            rgParticipants.DataSource = String.Empty
            rgParticipants.Rebind()
        End If
    End Sub

    Protected Sub rgParticipants_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgParticipants.PreRender
        If rgParticipants.MasterTableView.Items.Count <> 0 And rgParticipants.SelectedItems.Count = 0 Then
            rgParticipants.SelectedIndexes.Add(0)
            rgParticipants.Items(0).Selected = True
            rgParticipants.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
