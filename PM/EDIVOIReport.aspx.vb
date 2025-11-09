'==========================================================================
'' Purpose: To do EDI VOI Report
'' Who                    When               What
''-----                 ---------          ----------
''Santhi                9-Jun-2016         Initial
''
''Balkis                14-Jul-2016        Modify the Query for showing the Student Count and Response Pending Count
''
''Santhi                15-Jul-2016        Added Date of Birth and Policy Number in InComplete Excel
''
''Santhi                19-Jul-2016        Changed Query for showing Carrier Name and added Subscriber Name in BindIncompleteExcel function
''                                         changed BindIncompleteGrid query     
''
'' Santhi               22-Jul-2016        Changed the BindIncompleteGrid query for Performance Enhancement.
''
'' Santhi               02-Aug-2016        Changed the BindIncompleteGrid and BindIncompleteExcel function queries for adding request_for_date.
''
'' Santhi               13-Sep-2016        Added Columns in Incomplete Tab Such as Batch Totals, Incomplete Totals and Complete columns and changed  Query in
''                                         BindInCompleteGrid and BindIncompleteExcel functions.
''
'' Santhi               16-Sep-2016        Change the Query for BindIncompleteGrid function and added new column for Complete Totals(Batch, User).
''
'' Santhi               12-Oct-2016        Changed the BindReportExcel function for Showing Carrier Name, Policy Number column and changed the Insurance Status, for SelfPay
''                                          show status as UNBILLABLE and for Rejected show status as NEED FOLLOW UP
''
'' Balkis               13-Sep-2017         Modified query in BindReportExcel() function to show caller notes.
'' 
'' Gayathri D           16-Apr-2018         Modified query in BindReportExcel() function to show Reason column next to Insurance Status column, for Selfpay  . 
''
'' Jusmitha             22-Jun-2018         Moved the cbShowAll inside the rgReport grid.
''
'' Poorna K             09-Apr-2020         Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                          To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''=========================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data

Partial Class PM_EDIVOIReport
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim RptKey As String
    Dim cbShowAllIsChecked As Boolean = False

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsInComplete.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsBatch.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsReport.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        If Not Page.IsPostBack Then
            Dim Month As String = Today.ToString("MMM").ToUpper()
            rcbMonth.Items.FindItemByText(Month).Selected = True
            rtbYear.Text = Today.ToString("yyyy")
            BindBatchGrid()
        End If

        If Page.IsPostBack Then
            Dim cmdItem As GridCommandItem = DirectCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            cbShowAllIsChecked = DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox).Checked
        End If
    End Sub

    Protected Sub rtsVOIReport_TabClick(sender As Object, e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsVOIReport.TabClick
        If rtsVOIReport.SelectedTab.Value = "CreateBatch" Then
            BindBatchGrid()
        ElseIf rtsVOIReport.SelectedTab.Value = "Incomplete" Then
            BindInCompleteGrid()
        ElseIf rtsVOIReport.SelectedTab.Value = "Report" Then
            TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = False
            BindReportGrid()
        End If
    End Sub

    Protected Sub rbGetRecord_Click(sender As Object, e As System.EventArgs) Handles rbGetRecord.Click
        If rtsVOIReport.SelectedTab.Value = "CreateBatch" Then
            BindBatchGrid()
        ElseIf rtsVOIReport.SelectedTab.Value = "Incomplete" Then
            BindInCompleteGrid()
        ElseIf rtsVOIReport.SelectedTab.Value = "Report" Then
            BindReportGrid()
        End If
    End Sub

    Protected Sub BindBatchGrid()
        If rcbMonth.SelectedValue <> "" And rtbYear.Text <> "" Then
            sdsBatch.SelectCommand = " SELECT " & _
                                                " g.grp_num " & _
                                                " , g.name " & _
                                                " , g.grp_id " & _
                                                " , (SELECT" & _
                                                        " COUNT(*) " & _
                                                " FROM " & _
                                                        " vw_portal_select_stu vpss " & _
                                                " WHERE " & _
                                                        " vpss.grp_id = g.grp_id " & _
                                                        " AND vpss.sel_for_active = 'Y'	" & _
                                                        " AND vpss.sport_id IS NOT NULL ) ins_count" & _
                                        " FROM " & _
                                                " groups    g " & _
                                                " JOIN group_amd_billing_info   gabi    ON  ( gabi.grp_id = g.grp_id ) " & _
                                        " WHERE " & _
                                                " g.school_flag = 'Y' " & _
                                                " AND gabi.ads_270_batch_flag = 'Y' " & _
                                                " AND edi_voi_pkg.edi_ready_to_batch (g.grp_id,'" & rcbMonth.SelectedValue & "', " & rtbYear.Text & ") = 'TRUE' " & _
                                                " AND NOT EXISTS (SELECT 1 FROM edi_rpt_voi_batches ervb WHERE ervb.grp_id = g.grp_id AND TRUNC(batch_date, 'MONTH') = TO_DATE('01-" & rcbMonth.SelectedValue & "-" & rtbYear.Text & "'))" & _
                                        " ORDER By " & _
                                                " g.grp_num,g.name"

            rgBatch.DataSourceID = sdsBatch.ID
            rgBatch.Rebind()
        Else
            rgBatch.DataSourceID = ""
            rgBatch.DataSource = String.Empty
        End If
    End Sub

    Protected Sub rgBatch_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgBatch.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgBatch.AllowFilteringByColumn = True
            TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).CommandName = "RemoveFilter"
            BindBatchGrid()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgBatch.AllowFilteringByColumn = False
            ClearFilter(rgBatch)
            TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).CommandName = "ShowFilter"
            BindBatchGrid()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgBatch)
            BindBatchGrid()
        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Sort" Or e.CommandName = "Filter" Then
            BindBatchGrid()
        End If
    End Sub

    Protected Sub rgBatch_PreRender(sender As Object, e As System.EventArgs) Handles rgBatch.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgBatch.AllowFilteringByColumn Then
                TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgBatch.AllowFilteringByColumn Then
                TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowBatFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgBatch.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrBatFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rbCreateBatch_Click(sender As Object, e As System.EventArgs) Handles rbCreateBatch.Click
        Dim message As New OracleParameter
        Dim l_grp_id As String = "|"
        If rgBatch.MasterTableView.GetSelectedItems.Length <> 0 Then
            For Each item As GridDataItem In rgBatch.SelectedItems
                l_grp_id = l_grp_id & item.GetDataKeyValue("grp_id") & "|"
            Next
        End If

        If rcbMonth.SelectedValue <> "" And rtbYear.Text <> "" Then
            Dim Report_month As Date = "01-" & rcbMonth.SelectedValue & "-" & rtbYear.Text
            Try
                con.Open()
                cmd = New OracleCommand("EDI_VOI_PKG.EDI_CREATE_RPT_BAT", con)
                cmd.CommandType = CommandType.StoredProcedure
                If l_grp_id <> "" Then
                    cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 4000).Value = l_grp_id
                Else
                    cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 4000).Value = DBNull.Value
                End If
                cmd.Parameters.Add("P_REPORT_MONTH", OracleType.DateTime).Value = Report_month
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()

                message.Value = message.Value.ToString().Trim()
                If message.Value <> "SUCCESS" Then
                    ramVOIReport.Alert(message.Value.ToString.Replace("""", "'"))
                Else
                    BindBatchGrid()
                End If
            Catch ex As Exception
                ramVOIReport.Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
    End Sub

    Protected Sub BindInCompleteGrid()
        If rcbMonth.SelectedValue <> "" And rtbYear.Text <> "" Then
            sdsInComplete.SelectCommand = " SELECT " & _
                                                " vvrt.grp_id " & _
                                                " , vvrt.name " & _
                                                " , vvrt.grp_num " & _
                                                " , vvrt.ini_bat_req " & _
                                                " , vvrt.ini_edi_not_avail " & _
                                                " , vvrt.ini_no_ins_map " & _
                                                " , vvrt.bat_pending " & _
                                                " , vvrt.edi_incomp " & _
                                                " , vvrt.edi_not_avail " & _
                                                " , vvrt.no_ins_map " & _
                                                " , vvrt.complete " & _
                                                " , vvrt.request_for_date " & _
                                                " , batch_complete" & _
                                                " , user_complete " & _
                                            " FROM " & _
                                                " vw_voi_report_totals vvrt " & _
                                            " WHERE " & _
                                                " vvrt.request_for_date = TO_DATE('01-" & rcbMonth.SelectedValue & "-" & rtbYear.Text & "')" & _
                                            " ORDER BY " & _
                                                " vvrt.name "

            rgInComplete.DataSourceID = sdsInComplete.ID
            rgInComplete.Rebind()
        Else
            rgInComplete.DataSourceID = ""
            rgInComplete.DataSource = String.Empty
        End If
    End Sub

    Protected Sub rgInComplete_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgInComplete.ItemCommand
        If e.CommandName = "ShowFilter" Then
            rgInComplete.AllowFilteringByColumn = True
            TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).CommandName = "RemoveFilter"
            BindInCompleteGrid()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgInComplete.AllowFilteringByColumn = False
            ClearFilter(rgInComplete)
            TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).CommandName = "ShowFilter"
            BindInCompleteGrid()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgInComplete)
            BindInCompleteGrid()
        ElseIf e.CommandName = "RebindGrid" Or e.CommandName = "Sort" Or e.CommandName = "Filter" Then
            BindInCompleteGrid()
        End If
        If e.CommandName = "ViewExcel" Then
            BindIncompleteExcel()
        End If
    End Sub

    Protected Sub rgInComplete_PreRender(sender As Object, e As System.EventArgs) Handles rgInComplete.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgInComplete.AllowFilteringByColumn Then
                TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgInComplete.AllowFilteringByColumn Then
                TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowIncompFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgInComplete.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrIncompFilter"), LinkButton).Visible = False
            End If
        End If
    End Sub

    Protected Sub rgInComplete_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgInComplete.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim lnkCount As LinkButton = TryCast(e.Item.FindControl("lnkCount"), LinkButton)
            lnkCount.OnClientClick = String.Format("return lnkCount_OnClientClick(this,'{0}');", e.Item.ItemIndex)
        End If
    End Sub

    Protected Sub BindIncompleteExcel()
        Dim dtExcel As New Data.DataTable
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim style As String = "<style>.text {mso-number-format:\@; } </style>"
        Dim GrpName As String = rgInComplete.MasterTableView.GetSelectedItems(0).GetDataKeyValue("name")
        Dim GrpNum As String = rgInComplete.MasterTableView.GetSelectedItems(0).GetDataKeyValue("grp_num")
        Dim GrpId As String = rgInComplete.MasterTableView.GetSelectedItems(0).GetDataKeyValue("grp_id")
        Try
            con.Open()

            Dim query As String = " SELECT " & _
                                         " sii.primary_insured_name || ', ' || sii.primary_insured_first_name                       ""Subscriber Name"" " & _
                                         " , sii.policy_number				                                                        ""Policy Number"" " & _
                                         " , sii.insurance_carrier                                                                  ""Insurance Carrier"" " & _
                                         " , sii.amd_ext_car_look_id " & _
                                  " FROM " & _
                                         " edi_voi_work_queue evwq " & _
                                         " JOIN student_insurance_info      sii     ON (sii.stu_ins_info_id = evwq.stu_ins_info_id) " & _
                                  " WHERE " & _
                                         " evwq.grp_id = " & GrpId & _
                                         " AND evwq.source = 'NO_INS_MAPPING' " & _
                                         " AND evwq.complete_flag = 'N' " & _
                                         " AND TRUNC(evwq.request_for_date) = TO_DATE('01-" & rcbMonth.SelectedValue & "-" & rtbYear.Text & "')" & _
                                  " ORDER BY " & _
                                         " 1,2 "
            cmd = New OracleCommand(query, con)
            dtExcel.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            Dim dgExcelGrid As New DataGrid()
            dgExcelGrid.DataSource = dtExcel
            '   Get the HTML for the control.
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.BackColor = Drawing.Color.White
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.Caption = "<div align='center' style='font-size: 12pt'><b>No Insurance Mapping Records</b></div><div align='center' style='font-size: 12pt'><b>" + GrpName + "</b></div>"
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()
            dgExcelGrid.RenderControl(hw)

            '   Write the HTML back to the browser.
            Response.AddHeader("content-disposition", "attachment; filename=" + GrpNum + "_No Ins Mapping_" + rcbMonth.SelectedValue + "_" + rtbYear.Text + ".xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString)
            Response.Write(tw.ToString())
            Response.End()

        Catch ex As Exception
            ramVOIReport.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            If CBool(con.State) Then
                dtExcel.Clear()
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    Protected Sub BindReportGrid()
        Dim wherecond As String = ""
        If rcbMonth.SelectedValue <> "" And rtbYear.Text <> "" Then
            Dim cbShowAll As String = TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked
            If cbShowAll = True Then
                wherecond = ""
            Else
                wherecond = " AND edi.status = 'NEW' "
            End If


            sdsReport.SelectCommand = " SELECT " &
                                                " g.grp_num " &
                                                " , g.name " &
                                                " , g.grp_id " &
                                                " , edi.edi_rpt_voi_bat_id " &
                                                " , edi.status " &
                                                " , edi.sent_date " &
                                                " , (SELECT " &
                                                        " COUNT(*) " &
                                                " FROM " &
                                                        " vw_portal_select_stu vpss " &
                                                " WHERE " &
                                                        " vpss.grp_id = g.grp_id " &
                                                        " AND vpss.sel_for_active = 'Y'	" &
                                                        " AND vpss.sport_id IS NOT NULL ) ins_count" &
                                                " , ou.username account_manager " &
                                        " FROM " &
                                                " edi_rpt_voi_batches           edi " &
                                                " JOIN groups                   g       ON (g.grp_id = edi.grp_id ) " &
                                                " JOIN group_amd_billing_info   gabi    ON (gabi.grp_id = g.grp_id) " &
                                                " LEFT JOIN organization_users  ou      ON (ou.org_usr_id = gabi.acc_mgr_org_usr_id) " &
                                        " WHERE " &
                                                " TRUNC(edi.batch_date,'MONTH')=TO_DATE('01-" & rcbMonth.SelectedValue & "-" & rtbYear.Text & "')" &
                                                wherecond &
                                        " ORDER By " &
                                                " edi.status ASC "
            rgReport.DataSourceID = sdsReport.ID
            rgReport.Rebind()
        Else
            rgReport.DataSourceID = sdsReport.ID
            rgReport.Rebind()
        End If
    End Sub
    Protected Sub cbShowAll_OnCheckedChanged(sender As Object, e As EventArgs)
        BindReportGrid()
    End Sub
    Protected Sub rgReport_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgReport.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Or e.CommandName = "RowClick" Then
            If e.Item.ItemIndex <> -1 Then
                RptKey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("edi_rpt_voi_bat_id").ToString
            End If
            BindReportGrid()
            rgReport.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgReport.ClientSettings.Selecting.AllowRowSelect = True
        End If
        If e.CommandName = "ShowFilter" Then
            rgReport.AllowFilteringByColumn = True
            TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).CommandName = "RemoveFilter"
            BindReportGrid()

        ElseIf e.CommandName = "RemoveFilter" Then
            rgReport.AllowFilteringByColumn = False
            ClearFilter(rgReport)
            TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).CommandName = "ShowFilter"
            BindReportGrid()

        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilter(rgReport)
            BindReportGrid()
        ElseIf e.CommandName = "Sort" Or e.CommandName = "Filter" Then
            BindReportGrid()
        ElseIf e.CommandName = "RebindGrid" Then
            RptKey = ""
            BindReportGrid()
        End If
        If e.CommandName = "EligReport" Then
            BindReportExcel()
        End If
        If e.CommandName = "Update" Then
            Dim message As New OracleParameter

            Try
                con.Open()
                Dim query As String = " BEGIN " & _
                                            " UPDATE " & _
                                                    " edi_rpt_voi_batches " & _
                                            " SET " & _
                                                    " status = :P_STATUS " & _
                                                    " , sent_date = :P_SENT_DATE " & _
                                            " WHERE " & _
                                                    " edi_rpt_voi_bat_id = :P_EDI_RPT_VOI_BAT_ID ; " & _
                                      " :P_MESSAGE := 'SUCCESS' ; " & _
                                      " EXCEPTION " & _
                                            " WHEN OTHERS THEN " & _
                                                " :P_MESSAGE := SQLERRM ; " & _
                                                " ROLLBACK ; " & _
                                      " END ; "
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = DirectCast(e.Item.FindControl("rcbStatus"), RadComboBox).SelectedValue
                If DirectCast(e.Item.FindControl("rdpSentDate"), RadDatePicker).SelectedDate Is Nothing Then
                    cmd.Parameters.Add("P_SENT_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_SENT_DATE", OracleType.DateTime).Value = DirectCast(e.Item.FindControl("rdpSentDate"), RadDatePicker).SelectedDate
                End If
                cmd.Parameters.Add("P_EDI_RPT_VOI_BAT_ID", OracleType.VarChar, 20).Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("edi_rpt_voi_bat_id")
                message = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                message.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(message)
                cmd.ExecuteNonQuery()

                message.Value = message.Value.ToString().Trim()
                If message.Value <> "SUCCESS" Then
                    ramVOIReport.Alert(message.Value.ToString.Replace("""", "'"))
                Else
                    BindReportGrid()
                End If
            Catch ex As Exception
                ramVOIReport.Alert(ex.Message.Replace("""", "'"))
                cmd.Dispose()
                con.Close()
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            RptKey = ""
        End If

    End Sub

    Protected Sub rgReport_PreRender(sender As Object, e As System.EventArgs) Handles rgReport.PreRender
        If RptKey = "" Then
            If rgReport.Items.Count > 0 And rgReport.EditIndexes.Count = 0 And rgReport.SelectedIndexes.Count = 0 Then
                rgReport.Items(0).Selected = True
                rgReport.SelectedIndexes.Add(0)
            End If
        Else
            If rgReport.MasterTableView.FindItemByKeyValue("edi_rpt_voi_bat_id", Convert.ToDecimal(RptKey)) IsNot Nothing Then
                rgReport.MasterTableView.FindItemByKeyValue("edi_rpt_voi_bat_id", Convert.ToDecimal(RptKey)).Selected = True
            End If
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgReport.AllowFilteringByColumn Then
                TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgReport.AllowFilteringByColumn Then
                TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkShowRepFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkClrRepFilter"), LinkButton).Visible = False
            End If
        End If
        TryCast(rgReport.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllIsChecked
    End Sub

    Protected Sub rgReport_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgReport.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim lnkExport As LinkButton = TryCast(e.Item.FindControl("lnkExport"), LinkButton)
            lnkExport.OnClientClick = String.Format("return lnkExport_OnClientClick(this,'{0}');", e.Item.ItemIndex)

            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If rgReport.EditIndexes.Count > 0 Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            If e.Item.IsInEditMode Then
                Dim editItem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(e.Item.FindControl("rcbStatus"), RadComboBox).Focus()
                TryCast(editItem.FindControl("UpdateButton"), ImageButton).TabIndex = 12
                TryCast(editItem.FindControl("CancelButton"), ImageButton).TabIndex = 13
                TryCast(editItem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

    End Sub

    Protected Sub BindReportExcel()
        Dim dtExcel As New Data.DataTable
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim style As String = "<style>.text {mso-number-format:\@; } </style>"
        Dim GrpName As String = rgReport.MasterTableView.GetSelectedItems(0).GetDataKeyValue("name")
        Dim GrpNum As String = rgReport.MasterTableView.GetSelectedItems(0).GetDataKeyValue("grp_num")
        Dim edi_rpt_voi_bat_id As String = rgReport.MasterTableView.GetSelectedItems(0).GetDataKeyValue("edi_rpt_voi_bat_id")
        Try
            con.Open()

            Dim query As String = " SELECT " & _
                                        " stu.student_id                                                                ""Student ID"" " & _
                                        " , trim(pty.name)  " & _
                                        " || DECODE(pty.suffix, NULL, NULL, ' ' || trim(pty.suffix) )   " & _
                                        " || decode(pty.first_name, null, '', ', ')  " & _
                                        " || trim(pty.first_name )   " & _
                                        " || DECODE(pty.middle_initial, NULL, NULL, ' ' || trim(pty.middle_initial))    ""Student Name"" " & _
                                        " , ss.description                                                              ""Sport""  " & _
                                        " , TO_CHAR (pty.birth_date, 'MM-DD-YYYY')                                      ""Date Of Birth""  " & _
                                        " , DECODE (ads_bill_pay_option, 'SELFPAY', 'UNBILLABLE', " & _
                                            " DECODE (ervd.ins_status " & _
                                            " , 'REJECTED', 'NEED FOLLOW UP' " & _
                                            " , ervd.ins_status" & _
                                            " ))                                                                        ""Insurance Status""  " & _
                                        " , sr.reason					                                                ""Reason""  " & _
                                        " , ervd.id_card_front_flag                                                     ""ID Card-Front""  " & _
                                        " , ervd.id_card_back_flag                                                      ""ID Card-Back""  " & _
                                        " , TO_CHAR (ervd.last_active_date, 'MM-DD-YYYY')                               ""Last Active Date""  " & _
                                        " , sii.insurance_carrier                                                       ""Carrier Name"" " & _
                                        " , sii.policy_number                                                           ""Policy Number"" " & _
                                        " , ( SELECT response_memo FROM edi_voi_work_queue WHERE edi_voi_work_que_id = seh.edi_voi_work_que_id ) ""Caller Notes"" " & _
                                " FROM " & _
                                        " edi_rpt_voi_details               ervd " & _
                                        " JOIN edi_rpt_voi_batches          ervb   ON (ervb.edi_rpt_voi_bat_id = ervd.edi_rpt_voi_bat_id) " & _
                                        " JOIN students                     stu    ON (stu.stu_id = ervd.stu_id)  " & _
                                        " JOIN parties                      pty    ON (pty.pty_id = stu.pty_id)   " & _
                                        " JOIN student_sports               ss     ON (ss.sport_id = stu.sport_id)  " & _
                                        " LEFT JOIN selfpay_reasons         sr     ON (sr.selfpay_rea_id = stu.ads_selfpay_rea_id)" & _
                                        " LEFT JOIN " & _
                                            " (sii_elig_histories                      seh " & _
                                            " JOIN student_insurance_info    sii      ON (sii.stu_ins_info_id = seh.stu_ins_info_id) " & _
                                            " )         ON (seh.sii_elig_hist_id = ervd.sii_elig_hist_id) " & _
                                    " WHERE " & _
                                            " ervd.edi_rpt_voi_bat_id = " & edi_rpt_voi_bat_id & _
                                    " ORDER BY " & _
                                            " 2 "

            cmd = New OracleCommand(query, con)
            dtExcel.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            Dim dgExcelGrid As New DataGrid()
            dgExcelGrid.DataSource = dtExcel
                    '   Get the HTML for the control.
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.BackColor = Drawing.Color.White
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.Caption = "<div align='center' style='font-size: 12pt'><b>" + GrpName + "</b></div>"
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()
            dgExcelGrid.RenderControl(hw)

                    '   Write the HTML back to the browser.
            Response.AddHeader("content-disposition", "attachment; filename=" + GrpNum + "_" + rcbMonth.SelectedValue + "_" + rtbYear.Text + ".xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString)
            Response.Write(tw.ToString())
            Response.End()

        Catch ex As Exception
            ramVOIReport.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            If CBool(con.State) Then
                dtExcel.Clear()
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub

    Protected Sub ClearFilter(ByVal filtergrid As RadGrid)
        For Each Col As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf Col Is GridBoundColumn Then
                Dim column As GridBoundColumn = TryCast(Col, GridBoundColumn)
                column.CurrentFilterValue = String.Empty
            End If
            If TypeOf Col Is GridTemplateColumn Then
                Dim Temcolumn As GridTemplateColumn = TryCast(Col, GridTemplateColumn)
                Temcolumn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgBatch.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgBatch.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatch.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgBatch.MasterTableView.GetColumn("name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgBatch.MasterTableView.GetColumn("ins_count").CurrentFilterValue = "" Then
            rgBatch.MasterTableView.GetColumn("ins_count").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgInComplete.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgInComplete.MasterTableView.GetColumn("ini_no_ins_map").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("ini_no_ins_map").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("ini_edi_not_avail").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("ini_edi_not_avail").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("ini_bat_req").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("ini_bat_req").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("no_ins_map").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("no_ins_map").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("edi_not_avail").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("edi_not_avail").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("bat_pending").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("bat_pending").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("edi_incomp").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("edi_incomp").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("batch_complete").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("batch_complete").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgInComplete.MasterTableView.GetColumn("user_complete").CurrentFilterValue = "" Then
            rgInComplete.MasterTableView.GetColumn("user_complete").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgReport.MasterTableView.GetColumn("grp_num").CurrentFilterValue = "" Then
            rgReport.MasterTableView.GetColumn("grp_num").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReport.MasterTableView.GetColumn("name").CurrentFilterValue = "" Then
            rgReport.MasterTableView.GetColumn("name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReport.MasterTableView.GetColumn("ins_count").CurrentFilterValue = "" Then
            rgReport.MasterTableView.GetColumn("ins_count").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgReport.MasterTableView.GetColumn("account_manager").CurrentFilterValue = "" Then
            rgReport.MasterTableView.GetColumn("account_manager").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgReport.MasterTableView.GetColumn("sent_date").CurrentFilterValue = "" Then
            rgReport.MasterTableView.GetColumn("sent_date").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
