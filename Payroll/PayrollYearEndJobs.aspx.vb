'' Purpose : To  Payroll/EmployeeHRInfo

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  02-09-2015           Initial
''  Palani                  02-11-2015           Closed the connection string in Page_unload event
''  Palani                  13-11-2015           To implement the sorting and filtering option in rgSchedules.
''  Palani                  21-Apr-2016          To fixed alignment issue in small monitor.
''  M.Ushanandhini          13-Sep-2016          To add Stylesheet
''  Saranya A               25-Mar-2020          Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration
Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Payroll_PayrollYearEndJobs
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsPaySchedules.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
    End Sub

    Protected Sub rbPayPeriods_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbPayPeriods.Click
        sdsPaySchedules.SelectParameters("P_PAYROLL_YEAR").DefaultValue = rtbYear.Text
        rgSchedules.Rebind()
    End Sub

    Protected Sub rgSchedules_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgSchedules.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgSchedules.AllowFilteringByColumn = True
            PayYearEndClearFilter(rgSchedules)
            rgSchedules.Rebind()

            TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).CommandName = "RemoveFilter"
            rgSchedules.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgSchedules.AllowFilteringByColumn = False
            PayYearEndClearFilter(rgSchedules)
            rgSchedules.Rebind()

            TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            PayYearEndClearFilter(rgSchedules)
            rgSchedules.Rebind()
            rgSchedules.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub PayYearEndClearFilter(ByVal filtergrid As RadGrid)
        For Each PayYrCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf PayYrCol Is GridBoundColumn Then
                Dim PayYrClumn As GridBoundColumn = TryCast(PayYrCol, GridBoundColumn)
                PayYrClumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgSchedules_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgSchedules.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then

            If rgSchedules.MasterTableView.Items.Count >= 0 Then
                e.Item.Selected = True
            End If
        End If
    End Sub

    Protected Sub rbGenerateSch_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGenerateSch.Click
        Dim ErrorMsg As OracleParameter
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim clientPrcID As String = ""

        For Each item As GridDataItem In rgSchedules.SelectedItems
            If clientPrcID = "" Then
                clientPrcID = item.GetDataKeyValue("CLIENT_PRC_ID")
            Else
                clientPrcID = clientPrcID & "," & item.GetDataKeyValue("CLIENT_PRC_ID")
            End If
        Next

        If clientPrcID <> "" Then
            Try
                Dim schduleQuery As String = " DECLARE " &
                                                        " l_count 		    NUMBER := 0 ; " &
                                                        " l_payroll_year 	NUMBER ; " &
                                                        " l_client_prc_id 	NUMBER; " &
                                                        " l_period_start_date 	DATE;	" &
                                                        " l_period_end_date 	DATE;" &
                                                        " l_system_check_date 	DATE;" &
                                                        " l_pay_period_number_MTD NUMBER;" &
                                                        " l_pay_period_number_YTD NUMBER; " &
                                                        " l_cursor              SYS_REFCURSOR ; " &
                                            " BEGIN  " &
                                                    " l_payroll_year := :P_YEAR +1 ; " &
                                                    " OPEN l_cursor FOR " &
                                                    " SELECT " &
                                                                " client_prc_id " &
                                                                " , period_start_date " &
                                                                " , period_end_date " &
                                                                " , system_check_date " &
                                                                " , pay_period_number_MTD " &
                                                                " , pay_period_number_YTD " &
                                                    " FROM " &
                                                                " client_batch_pay_sch_view " &
                                                    " WHERE " &
                                                                " client_prc_id IN ( " & clientPrcID & " )" &
                                                                " AND payroll_year = :P_YEAR;" &
                                                    " LOOP " &
                                                            " FETCH l_cursor " &
                                                            " INTO l_client_prc_id, l_period_start_date, l_period_end_date, l_system_check_date, l_pay_period_number_MTD, l_pay_period_number_YTD ; " &
                                                            " EXIT WHEN l_cursor% NOTFOUND ; " &
                                                            " l_count := l_count + 1 ; " &
                                        " /* -- pay_year_end_job_pkg.pop_grp_bat_pay_sch( :payroll_schedule.client_prc_id,l_payroll_year ) ; */ " &
                                                            " pay_sch_pkg.pop_payroll_schedule( " &
                                                                                        " P_CLIENT_PRC_ID         =>  l_client_prc_id " &
                                                                                        " ,P_INITIAL_OR_RENEWAL   =>  'RENEWAL' " &
                                                                                        " ,P_PERIOD_START_DATE    =>  l_period_start_date " &
                                                                                        " ,P_PERIOD_END_DATE      =>  l_period_end_date " &
                                                                                        " ,P_SYSTEM_CHECK_DATE    =>  l_system_check_date  " &
                                                                                        " ,P_MTD_NUMBER           =>  l_pay_period_number_MTD " &
                                                                                        " ,P_YTD_NUMBER           =>  l_pay_period_number_YTD " &
                                                                                    " ); " &
                                                            " COMMIT ;  " &
                                                    " END LOOP ; " &
                                                    " CLOSE l_cursor ; " &
                                                    " IF l_count > 0 THEN " &
                                                        " :P_MESSAGE :='Payroll Scheduled created '; " &
                                                    " END IF ; " &
                                        " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                            " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " &
                                                            " ROLLBACK ; " &
                                        " END; "

                con.Open()
                cmd = New OracleCommand(schduleQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_YEAR", OracleType.Number, 4).Value = rtbYear.Text
                ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrorMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrorMsg)
                cmd.ExecuteNonQuery()
                ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()
                ramPaySchedules.Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
                rgSchedules.Rebind()
            Catch ex As Exception
                ramPaySchedules.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgSchedules.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSchedules.MasterTableView.GetColumn("prc_code").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("prc_code").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSchedules.MasterTableView.GetColumn("payroll_name").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("payroll_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgSchedules.MasterTableView.GetColumn("days_to_process").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("days_to_process").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedules.MasterTableView.GetColumn("system_check_date").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("system_check_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedules.MasterTableView.GetColumn("days_to_debit").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("days_to_debit").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedules.MasterTableView.GetColumn("period_start_date").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("period_start_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedules.MasterTableView.GetColumn("period_end_date").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("period_end_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedules.MasterTableView.GetColumn("total_pay_periods").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("total_pay_periods").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedules.MasterTableView.GetColumn("pay_period_number_mtd").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("pay_period_number_mtd").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgSchedules.MasterTableView.GetColumn("pay_period_number_ytd").CurrentFilterValue = "" Then
            rgSchedules.MasterTableView.GetColumn("pay_period_number_ytd").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgSchedules_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgSchedules.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgSchedules.AllowFilteringByColumn Then
                TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).CommandName = "RemoveFilter"
            ElseIf Not rgSchedules.AllowFilteringByColumn Then
                TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrShowFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgSchedules.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayYrClearFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub
End Class
