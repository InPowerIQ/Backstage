'=====================================================================================
'' Purpose : ACA Work Queue.
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Karthik              10-Oct-2016           Initial.
''
''  Karthik              09-Nov-2016           Changed width of rauManualFile to fix alignment issue.
''
''  Karthik              11-Nov-2016           Changed query in BindWorkQueue subroutine as it errors out in oracle11G, given alias name in all queries.
''
''  Karthik              14-Nov-2016           Exposed timestamp for status date in rgStatusHistory.
''
''  Karthik              21-Nov-2016           Called transfer procedure while updating the status, Removed allow_transform_flag validation.
''
''  Karthik              28-Nov-2016           Fixed issue with grid height, added filter constraint in rgErrors and added .rcbDisabled style
''
''  Karthik              09-Dec-2016           Exposed all records in show all option (RAW_DATA - NEW, ERROR, VALID_WARN, VALID were not exposed before)
''
''  Karthik              05-Jan-2017           Added option to show warnings in 'CANCELLED' and 'TRANSFERRED' status.
''
''  Karthik              06-Jan-2017           Added admin warning validation.
''
''  Karthik              11-Jan-2017           Exposed Val Req ID.
''
''  Karthik              16-Jan-2017           Removed JOIN of aca_group_addl_info in the query.
''
''  KKSri                17-Jan-2017           Fixed for optmization
''
''  Karthik              18-Jan-2017           Implemented F8 option.
''
'' Divya V              03-Mar-2020            Cloud Migration - Changed Varchar as char with size 2000
'=====================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.IO
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic
Imports ClosedXML.Excel

Partial Class ACA_ACAWorkQueue
    Inherits System.Web.UI.Page
    Dim l_conn_str As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim acaValReqId As String
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsACAWorkQueue.ConnectionString = l_conn_str.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsReportingYear.ConnectionString = l_conn_str.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_conn_str.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            Dim dtCurrentYear As New DataTable
            Dim daCurrentYear As New OracleDataAdapter
            Try
                Dim query = " SELECT " & _
                                " ary.aca_rep_year_id " & _
                            " FROM " & _
                                " aca_reporting_year ary " & _
                            " WHERE " & _
                                " ary.current_year_flag = 'Y' "

                con.Open()
                cmd = New OracleCommand(query, con)
                daCurrentYear.SelectCommand = cmd
                daCurrentYear.Fill(dtCurrentYear)
                If dtCurrentYear.Rows.Count = 1 Then
                    hfCurrentYearID.Value = dtCurrentYear.Rows(0)("aca_rep_year_id")
                    rcbRepYear.SelectedValue = hfCurrentYearID.Value
                ElseIf dtCurrentYear.Rows.Count = 0 Then
                    hfCurrentYearID.Value = 0
                    ramACAWorkQueue.Alert("The Current Year is not assigned. Please contact Administrator.")
                Else
                    hfCurrentYearID.Value = 0
                    ramACAWorkQueue.Alert("The Current Year is assigned for more than one record. Please contact Administrator.")
                End If
            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
            Finally
                cmd.Dispose()
                con.Close()
            End Try
            BindWorkQueue()
        End If
    End Sub

    Protected Sub BindWorkQueue()
        Dim wherCond As String = ""
        If cbShowAll.Checked Then
            wherCond = ""
        Else
            wherCond = " AND ((avr.source_type = 'RAW_DATA' AND avr.status IN ('SUBMITTED','LOCKED')) OR (avr.source_type = 'MANUAL' AND avr.status IN ('NEW','ERROR','VALID_WARN','SUBMITTED','LOCKED'))) "
        End If
        sdsACAWorkQueue.SelectCommand = " WITH group_batch_count AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                " ap123.grp_id " & _
                                                " , COUNT(*) batch_count " & _
                                            " FROM " & _
                                                " aca_1095b_part1_2_3 ap123 " & _
                                            " WHERE " & _
                                                " ap123.aca_rep_year_id = :P_ACA_REP_YEAR_ID " & _
                                                " AND ap123.last_aca_upl_irs_bch_id IS NOT NULL " & _
                                            " GROUP BY " & _
                                                " ap123.grp_id " & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                                " ap1.grp_id " & _
                                                " , COUNT(*) batch_count " & _
                                            " FROM " & _
                                                " aca_1095c_part1 ap1 " & _
                                            " WHERE " & _
                                                " ap1.aca_rep_year_id = :P_ACA_REP_YEAR_ID " & _
                                                " AND ap1.last_aca_upl_irs_bch_id IS NOT NULL " & _
                                            " GROUP BY " & _
                                                " ap1.grp_id " & _
                                        " ) " & _
                                            " SELECT " & _
                                            " avr.aca_val_req_id " & _
                                            ", avr.source_type " & _
                                            ", TRUNC(avr.upload_date) upload_date " & _
                                            ", avr.file_type " & _
                                            ", avr.status " & _
                                            ", TRUNC(avr.status_date) status_date " & _
                                            ", avr.employment_file_name " & _
                                            ", avr.payroll_file_name " & _
                                            ", avr.benefits_file_name " & _
                                            ", avr.dependents_file_name " & _
                                            ", avr.excel_file_name " & _
                                            ", avr.manual_file_name " & _
                                            ", g.grp_id " & _
                                            ", g.grp_num " & _
                                            ", g.name " & _
                                            ", avr.last_update_date " & _
                                            ", pu.username " & _
                                            ", CASE WHEN avr.last_updated_by = 'PORTAL' THEN pu.username ELSE avr.last_updated_by END user_name " & _
                                            ", CASE WHEN " & _
                                                " (avr.status = 'CANCELLED' " & _
                                                " OR (avr.status = 'TRANSFERRED' " & _
                                                " AND (SELECT " & _
                                                            " COUNT(*) " & _
                                                        " FROM " & _
                                                            " group_batch_count gbc " & _
                                                        " WHERE " & _
                                                            " gbc.grp_id = avr.grp_id) > 0)) " & _
                                                    " THEN 'N' ELSE 'Y' END allow_edit_flag " & _
                                            ", (SELECT COUNT(*) FROM aca_plan_b_upload apbu WHERE apbu.aca_val_req_id = avr.aca_val_req_id) plan_b_count " & _
                                            ", CASE WHEN ((SELECT COUNT(*) FROM aca_val_req_alerts avra WHERE avra.aca_val_req_id = avr.aca_val_req_id) <> 0) THEN 'Y' ELSE 'N' END status_in_error " & _
                                            ", CASE WHEN " & _
                                                    " ((SELECT " & _
                                                        " COUNT(*) " & _
                                                    " FROM " & _
                                                        " aca_val_req_alerts avra " & _
                                                    " WHERE " & _
                                                        " avra.aca_val_req_id = avr.aca_val_req_id " & _
                                                        " AND avra.alert_type = 'WARNING' " & _
                                                        " AND avra.source = 'ADMIN') <> 0) " & _
                                                " THEN 'Y' ELSE 'N' END      admin_warning_flag " & _
                                        " FROM " & _
                                            " aca_val_requests avr " & _
                                            " JOIN groups g ON (g.grp_id = avr.grp_id) " & _
                                            " LEFT JOIN " & _
                                               " ( " & _
                                                   " portal_sessions ps " & _
                                                   " JOIN portal_users pu ON (pu.port_user_id = ps.port_user_id) " & _
                                                " ) ON (ps.port_session_id = avr.port_session_id) " & _
                                        " WHERE " & _
                                            " avr.aca_rep_year_id = :P_ACA_REP_YEAR_ID " & wherCond & _
                                        " ORDER BY " & _
                                            " avr.status_date "
        rgACAWorkQueue.Rebind()
    End Sub

    Protected Sub lnk_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lnkFile As LinkButton = DirectCast(sender, LinkButton)
        Dim item As GridDataItem = DirectCast(lnkFile.NamingContainer, GridDataItem)
        Dim acaValReqID As String = item.GetDataKeyValue("ACA_VAL_REQ_ID").ToString
        Dim filename As String = lnkFile.Text
        Dim fileType As String
        If lnkFile.ID.ToString.Contains("lnkEmpData") Then
            fileType = "employment_data"
        ElseIf lnkFile.ID.ToString.Contains("lnkPayData") Then
            fileType = "payroll_data"
        ElseIf lnkFile.ID.ToString.Contains("lnkBenData") Then
            fileType = "benefits_data"
        ElseIf lnkFile.ID.ToString.Contains("lnkDepData") Then
            fileType = "dependents_data"
        ElseIf lnkFile.ID.ToString.Contains("lnkExcelFile") Then
            fileType = "excel_file"
        Else
            fileType = "manual_data"
        End If
        downloadFile(acaValReqID, fileType, filename)
    End Sub

    Private Sub downloadFile(ByVal aca_val_req_id As String, ByVal fileType As String, ByVal fileName As String)
        Try
            Dim dQuery As String = " SELECT " & _
                                        fileType & _
                                    " FROM " & _
                                        " aca_val_requests avr " & _
                                    " WHERE " & _
                                        " avr.aca_val_req_id = " & aca_val_req_id

            Dim dr As OracleDataReader
            con.Open()
            cmd = New OracleCommand(dQuery, con)
            dr = cmd.ExecuteReader
            dr.Read()

            Response.Clear()
            Response.Buffer = True
            Response.AddHeader("Content-Disposition", "attachment;filename=" & fileName & "")
            Response.ContentType = "application/octet-stream"
            If Not fileName.ToString.Split(".")(1).ToUpper = "XLSX" Then
                Response.AddHeader("Content-Length", dr(0).ToString.Length)
                Response.Write(dr(0).ToString)
            Else
                Response.Charset = ""
                Response.Cache.SetCacheability(HttpCacheability.NoCache)
                Response.BinaryWrite(DirectCast(dr(0), Byte()))
            End If
            dr.Close()
            Response.End()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub imgIntFile_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim ErrMsg, FileName As OracleParameter
        Try
            con.Open()
            cmd = New OracleCommand("ACA_PLN_B_PKG.ACA_EXP_PLAN_B_FILE", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number).Value = rcbRepYear.SelectedValue
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = rgACAWorkQueue.MasterTableView.DataKeyValues(rgACAWorkQueue.SelectedItems(0).ItemIndex)("grp_id")
            FileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 2000)
            FileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(FileName)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            FileName.Value = FileName.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value = "SUCCESS" Then
                wsBackStage.ShowBlobDirFile(FileName.Value)
            Else
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If acaValReqId = "" Then
            If rgACAWorkQueue.Items.Count > 0 And rgACAWorkQueue.EditIndexes.Count = 0 And rgACAWorkQueue.SelectedIndexes.Count = 0 Then
                rgACAWorkQueue.Items(0).Selected = True
                rgACAWorkQueue.SelectedIndexes.Add(0)
            End If
        Else
            If rgACAWorkQueue.MasterTableView.FindItemByKeyValue("ACA_VAL_REQ_ID", Convert.ToDecimal(acaValReqId)) IsNot Nothing Then
                rgACAWorkQueue.MasterTableView.FindItemByKeyValue("ACA_VAL_REQ_ID", Convert.ToDecimal(acaValReqId)).Selected = True
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgACAWorkQueue_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACAWorkQueue.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Or e.CommandName = "Update" Then
            If e.Item.ItemIndex <> -1 Then
                acaValReqId = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_VAL_REQ_ID").ToString
                e.Item.Selected = True
                rgACAWorkQueue.SelectedIndexes.Add(e.Item.ItemIndex)
            End If
        End If

        If e.CommandName = "Update" Then
            Dim ErrMsg As OracleParameter
            Dim query As String = " DECLARE " & _
                                        " l_err_point NUMBER := 0 ; " & _
                                    " BEGIN " & _
                                        " /* -- Populate ACA Native Tables */ " & _
                                        " IF :P_STATUS = 'TRANSFERRED' THEN " & _
                                            " l_err_point := 1 ; " & _
                                            " aca_pln_b_pkg.aca_pop_native_table(:P_ACA_VAL_REQ_ID, :P_MESSAGE); " & _
                                            " IF :P_MESSAGE <> 'SUCCESS' THEN " & _
                                                " ROLLBACK ; " & _
                                                " RETURN ; " & _
                                            " END IF ; " & _
                                        " END IF ; " & _
                                    " l_err_point := 2 ; " & _
                                    " /* -- Update the status */ " & _
                                    " UPDATE " & _
                                        " aca_val_requests avr " & _
                                    " SET " & _
                                        " avr.status = :P_STATUS " & _
                                        " , avr.status_date = SYSDATE " & _
                                    " WHERE " & _
                                        " avr.aca_val_req_id = :P_ACA_VAL_REQ_ID ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE :=  'ERROR ' || l_err_point || ' - ' || SQLERRM ; " & _
                                            " ROLLBACK ; " & _
                                    " END ; "


            Try
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.Parameters.Add("P_STATUS", OracleType.VarChar).Value = TryCast(e.Item.FindControl("rcbStatus"), RadComboBox).SelectedValue.ToString
                cmd.Parameters.Add("P_ACA_VAL_REQ_ID", OracleType.Number).Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("ACA_VAL_REQ_ID")
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()

                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                If ErrMsg.Value.ToString <> "SUCCESS" Then
                    ramACAWorkQueue.Alert(ErrMsg.Value.ToString.Replace("""", "'"))
                    e.Canceled = True
                End If
            Catch ex As Exception
                ramACAWorkQueue.Alert(ex.Message.ToString.Replace("""", "'"))
                e.Canceled = True
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If

        If e.CommandName = "RebindGrid" Then
            acaValReqId = ""
        End If

        If e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgACAWorkQueue)
        End If
        BindWorkQueue()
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

    Protected Sub rgACAWorkQueue_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgACAWorkQueue.ItemDataBound
        If e.Item.IsInEditMode Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rcbStatus As RadComboBox = TryCast(dataItem.FindControl("rcbStatus"), RadComboBox)
            Dim status As String = rgACAWorkQueue.MasterTableView.DataKeyValues(e.Item.ItemIndex)("status").ToString
            Dim source_type As String = rgACAWorkQueue.MasterTableView.DataKeyValues(e.Item.ItemIndex)("source_type").ToString
            If status = "NEW" Or status = "VALID_WARN" Or status = "ERROR" Then
                rcbStatus.FindItemByValue("VALID").Enabled = False
                rcbStatus.FindItemByValue("LOCKED").Enabled = False
                rcbStatus.FindItemByValue("TRANSFERRED").Enabled = False
                If status = "NEW" Then
                    rcbStatus.FindItemByValue("ERROR").Enabled = False
                    rcbStatus.FindItemByValue("VALID_WARN").Enabled = False
                    rcbStatus.FindItemByValue("SUBMITTED").Enabled = False
                ElseIf status = "ERROR" Then
                    rcbStatus.FindItemByValue("NEW").Enabled = False
                    rcbStatus.FindItemByValue("VALID_WARN").Enabled = False
                    rcbStatus.FindItemByValue("SUBMITTED").Enabled = False
                Else
                    rcbStatus.FindItemByValue("NEW").Enabled = False
                    rcbStatus.FindItemByValue("ERROR").Enabled = False
                    If source_type = "RAW_DATA" Then
                        rcbStatus.FindItemByValue("SUBMITTED").Enabled = False
                    End If
                End If
            Else
                rcbStatus.FindItemByValue("NEW").Enabled = False
                rcbStatus.FindItemByValue("VALID_WARN").Enabled = False
                rcbStatus.FindItemByValue("ERROR").Enabled = False
                If status = "VALID" Then
                    rcbStatus.FindItemByValue("SUBMITTED").Enabled = False
                    rcbStatus.FindItemByValue("LOCKED").Enabled = False
                    rcbStatus.FindItemByValue("TRANSFERRED").Enabled = False
                Else
                    If status = "TRANSFERRED" Then
                        rcbStatus.FindItemByValue("SUBMITTED").Enabled = False
                        rcbStatus.FindItemByValue("LOCKED").Enabled = False
                    End If
                    rcbStatus.FindItemByValue("VALID").Enabled = False
                End If
            End If
            rcbStatus.Focus()
        End If

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)

            ''To hide edit and delete button  while editing
            If rgACAWorkQueue.EditIndexes.Count > 0 Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                End If
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 2
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 3
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            ''To hide edit button if allow_edit_flag is 'N'
            If rgACAWorkQueue.MasterTableView.DataKeyValues(e.Item.ItemIndex)("allow_edit_flag").ToString = "N" Then
                TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
            End If

            TryCast(e.Item.FindControl("imgIntFile"), ImageButton).OnClientClick = String.Format("return lnk_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("lnkEmpData"), LinkButton).OnClientClick = String.Format("return lnk_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("lnkPayData"), LinkButton).OnClientClick = String.Format("return lnk_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("lnkBenData"), LinkButton).OnClientClick = String.Format("return lnk_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("lnkDepData"), LinkButton).OnClientClick = String.Format("return lnk_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("lnkExcelFile"), LinkButton).OnClientClick = String.Format("return lnk_OnClientClick(this,'{0}')", e.Item.ItemIndex)
            TryCast(e.Item.FindControl("lnkManData"), LinkButton).OnClientClick = String.Format("return lnk_OnClientClick(this,'{0}')", e.Item.ItemIndex)

            If rgACAWorkQueue.MasterTableView.DataKeyValues(e.Item.ItemIndex)("plan_b_count") = 0 Then
                TryCast(e.Item.FindControl("imgIntFile"), ImageButton).Visible = False
            End If

            Dim imgHistory As ImageButton = TryCast(e.Item.FindControl("imgHistory"), ImageButton)
            If Not imgHistory Is Nothing Then
                TryCast(e.Item.FindControl("imgHistory"), ImageButton).OnClientClick = String.Format("return imgHistory_OnClientClick(this,'{0}');", e.Item.ItemIndex)
            End If

            Dim lnkError As LinkButton = TryCast(e.Item.FindControl("lnkError"), LinkButton)
            Dim lblStatus As Label = TryCast(e.Item.FindControl("lblStatus"), Label)

            If Not lnkError Is Nothing Then
                If rgACAWorkQueue.MasterTableView.DataKeyValues(e.Item.ItemIndex)("status_in_error") = "N" Then
                    lnkError.Visible = False
                Else
                    lblStatus.Visible = False
                    lnkError.OnClientClick = String.Format("return lnkError_OnClientClick(this,'{0}');", e.Item.ItemIndex)
                End If
            End If
        End If
    End Sub

    Protected Sub rgACAWorkQueue_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACAWorkQueue.PreRender
        If rgACAWorkQueue.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("UPLOAD_DATE").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("UPLOAD_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("STATUS_DATE").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("STATUS_DATE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("USER_NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("USER_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("EMPLOYMENT_FILE_NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("EMPLOYMENT_FILE_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("PAYROLL_FILE_NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("PAYROLL_FILE_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("BENEFITS_FILE_NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("BENEFITS_FILE_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("DEPENDENTS_FILE_NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("DEPENDENTS_FILE_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("EXCEL_FILE_NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("EXCEL_FILE_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("MANUAL_FILE_NAME").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("MANUAL_FILE_NAME").CurrentFilterFunction = GridKnownFunction.StartsWith
        End If
        If rgACAWorkQueue.MasterTableView.GetColumn("ACA_VAL_REQ_ID").CurrentFilterValue = "" Then
            rgACAWorkQueue.MasterTableView.GetColumn("ACA_VAL_REQ_ID").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If
        If rgACAWorkQueue.EditIndexes.Count = 1 Then
            rgACAWorkQueue.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgACAWorkQueue.ClientSettings.Selecting.AllowRowSelect = True
        End If
    End Sub

    Protected Sub cbShowAll_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles cbShowAll.CheckedChanged, rcbRepYear.SelectedIndexChanged
        BindWorkQueue()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStatusHistory(ByVal p_aca_val_req_id As String) As Generic.List(Of StatusHistory)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim StatusHistList As New Generic.List(Of StatusHistory)
        Dim l_stat_hist As New StatusHistory
        Dim dtStatHist As New DataTable
        Dim daStatHist As New OracleDataAdapter

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_stat_hist = New StatusHistory
            l_stat_hist.ErrMsg = "Session Expired"
            StatusHistList.Add(l_stat_hist)
            Return StatusHistList
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim query As String = " SELECT " & _
                                    " avrh.status " & _
                                    ", avrh.status_date " & _
                                    ", CASE WHEN avrh.last_updated_by = 'PORTAL' THEN pu.username ELSE avrh.last_updated_by END user_name " & _
                                " FROM " & _
                                    " aca_val_req_history avrh " & _
                                    " LEFT JOIN " & _
                                               " ( " & _
                                                   " portal_sessions ps " & _
                                                   " JOIN portal_users pu ON (pu.port_user_id = ps.port_user_id) " & _
                                                " ) ON (ps.port_session_id = avrh.port_session_id) " & _
                                " WHERE " & _
                                    " avrh.aca_val_req_id = :P_ACA_VAL_REQ_ID " & _
                                " ORDER BY " & _
                                    " avrh.status_date desc "
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_ACA_VAL_REQ_ID", OracleType.Number).Value = p_aca_val_req_id
            daStatHist.SelectCommand = cmd
            daStatHist.Fill(dtStatHist)

            For Each drStatHist As DataRow In dtStatHist.Rows
                l_stat_hist = New StatusHistory
                l_stat_hist.status = drStatHist("status").ToString
                l_stat_hist.status_date = Format(drStatHist("status_date"), "MM-dd-yyyy HH:mm:ss tt").ToString
                l_stat_hist.user_name = drStatHist("user_name").ToString
                l_stat_hist.ErrMsg = "SUCCESS"
                StatusHistList.Add(l_stat_hist)
            Next
        Catch ex As Exception
            l_stat_hist = New StatusHistory
            l_stat_hist.ErrMsg = ex.Message.ToString.Replace("""", "'")
            StatusHistList.Add(l_stat_hist)
        Finally
            daStatHist.Dispose()
            dtStatHist.Clear()
            cmd.Dispose()
            con.Close()
        End Try

        Return StatusHistList
    End Function

    Public Class StatusHistory
        Private _status As String
        Private _status_date As String
        Private _user_name As String
        Private _ErrMsg As String

        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property status_date As String
            Get
                Return Me._status_date
            End Get
            Set(ByVal value As String)
                If Me._status_date <> value Then
                    Me._status_date = value
                End If
            End Set
        End Property

        Public Property user_name As String
            Get
                Return Me._user_name
            End Get
            Set(ByVal value As String)
                If Me._user_name <> value Then
                    Me._user_name = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetErrors(ByVal p_aca_val_req_id As String, ByVal pageIndex As Int16, ByVal pageSize As Int16, ByVal sortExp As String, ByVal filterExplist As List(Of GridFilterExpression)) As Generic.List(Of Errors)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim ErrorList As New Generic.List(Of Errors)
        Dim l_error As New Errors
        Dim dtError As New DataTable
        Dim daError As New OracleDataAdapter
        Dim fromRecNo, toRecNo As Integer
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            l_error = New Errors
            l_error.ErrMsg = "Session Expired"
            ErrorList.Add(l_error)
            Return ErrorList
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        sortExp = " ORDER BY " & If(sortExp = String.Empty, " alert_type, source, column_name, column_data ", sortExp)

        For Each expression As GridFilterExpression In filterExplist
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Dim query As String = " SELECT * FROM ( " & _
                                    " SELECT " & _
                                        " q.* " & _
                                        " , ROW_NUMBER() OVER ( " & sortExp & " ) rnum " & _
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " & _
                                    " FROM ( " & _
                                        " SELECT " & _
                                            " avra.record_identifier " & _
                                            ", avra.source " & _
                                            ", avra.column_name " & _
                                            ", avra.column_data " & _
                                            ", avra.alert_type " & _
                                            ", avra.alert_message " & _
                                            ", avra.warn_override_sign " & _
                                        " FROM " & _
                                            " aca_val_req_alerts avra " & _
                                        " WHERE " & _
                                            " avra.aca_val_req_id = :P_ACA_VAL_REQ_ID " & _
                                    " ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper & _
                                " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_ACA_VAL_REQ_ID", OracleType.Number).Value = p_aca_val_req_id
            daError.SelectCommand = cmd
            daError.Fill(dtError)

            For Each drErrHist As DataRow In dtError.Rows
                l_error = New Errors
                l_error.Source = drErrHist("source").ToString
                l_error.record_identifier = drErrHist("record_identifier").ToString
                l_error.column_name = drErrHist("column_name").ToString
                l_error.column_data = drErrHist("column_data").ToString
                l_error.alert_type = drErrHist("alert_type").ToString
                l_error.alert_message = drErrHist("alert_message").ToString
                l_error.warn_override_sign = drErrHist("warn_override_sign").ToString
                l_error.RowCount = drErrHist("rows_count").ToString
                l_error.ErrMsg = "SUCCESS"
                ErrorList.Add(l_error)
            Next
        Catch ex As Exception
            l_error = New Errors
            l_error.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ErrorList.Add(l_error)
        Finally
            daError.Dispose()
            dtError.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return ErrorList
    End Function

    Public Class Errors
        Private _record_identifier As String
        Private _Source As String
        Private _column_name As String
        Private _column_data As String
        Private _alert_type As String
        Private _alert_message As String
        Private _warn_override_sign As String
        Private _RowCount As String
        Private _ErrMsg As String

        Public Property record_identifier As String
            Get
                Return Me._record_identifier
            End Get
            Set(ByVal value As String)
                If Me._record_identifier <> value Then
                    Me._record_identifier = value
                End If
            End Set
        End Property

        Public Property Source As String
            Get
                Return Me._Source
            End Get
            Set(ByVal value As String)
                If Me._Source <> value Then
                    Me._Source = value
                End If
            End Set
        End Property

        Public Property column_name As String
            Get
                Return Me._column_name
            End Get
            Set(ByVal value As String)
                If Me._column_name <> value Then
                    Me._column_name = value
                End If
            End Set
        End Property

        Public Property column_data As String
            Get
                Return Me._column_data
            End Get
            Set(ByVal value As String)
                If Me._column_data <> value Then
                    Me._column_data = value
                End If
            End Set
        End Property

        Public Property alert_type As String
            Get
                Return Me._alert_type
            End Get
            Set(ByVal value As String)
                If Me._alert_type <> value Then
                    Me._alert_type = value
                End If
            End Set
        End Property

        Public Property warn_override_sign As String
            Get
                Return Me._warn_override_sign
            End Get
            Set(ByVal value As String)
                If Me._warn_override_sign <> value Then
                    Me._warn_override_sign = value
                End If
            End Set
        End Property

        Public Property alert_message As String
            Get
                Return Me._alert_message
            End Get
            Set(ByVal value As String)
                If Me._alert_message <> value Then
                    Me._alert_message = value
                End If
            End Set
        End Property

        Public Property RowCount As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)> _
    Public Shared Function ValidateRequests(ByVal p_grp_id As String, ByVal p_rep_year_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString
        Dim dtValReq As New DataTable
        Dim daValReq As New OracleDataAdapter
        Dim retMsg As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "Session Expired"
        End If

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        Dim query As String = " SELECT " & _
                                    " avr.status " & _
                                    ", avr.last_updated_by " & _
                                    ", avr.source_type " & _
                                    ", (SELECT " & _
                                            " SUM(batch_count) " & _
                                        " FROM " & _
                                            " (SELECT " & _
                                                " COUNT(*) batch_count " & _
                                            " FROM " & _
                                                " aca_1095b_part1_2_3 ap123 " & _
                                            " WHERE " & _
                                                " ap123.grp_id = :P_GRP_ID " & _
                                                " AND ap123.aca_rep_year_id = :P_REP_YEAR_ID " & _
                                                " AND ap123.last_aca_upl_irs_bch_id IS NOT NULL " & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                                " COUNT(*) batch_count " & _
                                            " FROM " & _
                                                " aca_1095c_part1 ap1 " & _
                                            " WHERE " & _
                                                " ap1.grp_id = :P_GRP_ID " & _
                                                " AND ap1.aca_rep_year_id = :P_REP_YEAR_ID " & _
                                                " AND ap1.last_aca_upl_irs_bch_id IS NOT NULL)) batch_count " & _
                                " FROM " & _
                                    " aca_val_requests avr " & _
                                " WHERE " & _
                                    " avr.grp_id = :P_GRP_ID " & _
                                    " AND avr.aca_rep_year_id = :P_REP_YEAR_ID " & _
                                    " AND avr.status <> 'CANCELLED' "

        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = p_grp_id
            cmd.Parameters.Add("P_REP_YEAR_ID", OracleType.Number).Value = p_rep_year_id
            daValReq.SelectCommand = cmd
            daValReq.Fill(dtValReq)

            If dtValReq.Rows.Count = 0 Then
                retMsg = "NO_REQ"
            Else
                If dtValReq.Rows(0)("status") = "LOCKED" Then
                    If dtValReq.Rows(0)("source_type") = "RAW_DATA" Then
                        retMsg = "There is a 'RAW_DATA' request exists which is locked by '" + dtValReq.Rows(0)("last_updated_by") + "' will be 'CANCELLED'. Are you sure you want to continue?"
                    Else
                        retMsg = "There is a 'MANUAL' request exists which is locked by '" + dtValReq.Rows(0)("last_updated_by") + "' will be deleted. Are you sure you want to continue?"
                    End If
                ElseIf dtValReq.Rows(0)("status") = "TRANSFERRED" Then
                    If dtValReq.Rows(0)("batch_count") = 0 Then
                        If dtValReq.Rows(0)("source_type") = "RAW_DATA" Then
                            retMsg = "TRANSFERRED|The previous 'RAW_DATA' request is 'TRANSFERRED' which will be changed to 'CANCELLED'. Are you sure you want to continue?|This action will delete all the files and is not revertible. Are you sure you want to continue?"
                        Else
                            retMsg = "TRANSFERRED|The previous 'MANUAL' request is 'TRANSFERRED' which will be changed to 'CANCELLED'. Are you sure you want to continue?|This action will delete all the files and is not revertible. Are you sure you want to continue?"
                        End If
                    Else
                        If dtValReq.Rows(0)("source_type") = "RAW_DATA" Then
                            retMsg = "IRS|The previous 'RAW_DATA' request has been reported already to IRS. Cannot create new request."
                        Else
                            retMsg = "IRS|The previous 'MANUAL' request has been reported already to IRS. Cannot create new request."
                        End If
                    End If
                Else
                    If dtValReq.Rows(0)("source_type") = "RAW_DATA" Then
                        retMsg = "The previous 'RAW_DATA' request's status will be changed to 'CANCELLED'. Are you sure you want to continue?"
                    Else
                        retMsg = "The previous 'MANUAL' request will be deleted. Are you sure you want to continue?"
                    End If
                End If
            End If
        Catch ex As Exception
            Return "ERROR|" & ex.Message.ToString.Replace("""", "'")
        Finally
            daValReq.Dispose()
            dtValReq.Clear()
            cmd.Dispose()
            con.Close()
        End Try

        Return "SUCCESS|" & retMsg
    End Function

    Protected Sub rbUploadManFile_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim fName As String = rauManualFile.UploadedFiles.Item(0).FileName
        Dim l_file_name As String = Session("blob_dir") & fName
        Dim uploadedFile As UploadedFile = rauManualFile.UploadedFiles.Item(0)
        uploadedFile.SaveAs(l_file_name, True)
        Dim ErrMsg As OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("ACA_VAL_PKG.ACA_CREATE_VAL_REQ", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_FILE_TYPE", OracleType.VarChar).Value = "TEXT"
            cmd.Parameters.Add("P_SOURCE_TYPE", OracleType.VarChar).Value = "MANUAL"
            cmd.Parameters.Add("P_EMAIL", OracleType.VarChar).Value = rtbEmailId.Text.ToString.Trim
            cmd.Parameters.Add("P_ACA_REP_YEAR_ID", OracleType.Number).Value = rcbRepYearManUpload.SelectedValue
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = hfGrpID.Value
            cmd.Parameters.Add("P_MANUAL_FILE_NAME", OracleType.VarChar).Value = fName
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me).Alert(ErrMsg.Value.ToString.Replace("""", "'"))
            ElseIf rtbEmailId.Text <> "" Then
                RadAjaxManager.GetCurrent(Me).Alert("Your request has been submitted and an email will be sent when the validation results are available.")
                acaValReqId = rgACAWorkQueue.SelectedItems(0).OwnerTableView.DataKeyValues(rgACAWorkQueue.SelectedItems(0).ItemIndex)("ACA_VAL_REQ_ID")
                BindWorkQueue()
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me).Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND (g.grp_num like '{0}' OR g.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " & _
                             " g.grp_id " & _
                             " , g.grp_num " & _
                             " , g.name " & _
                             " , agai.email_id " & _
                      " FROM " & _
                             " groups g " & _
                             " JOIN aca_group_addl_info agai ON (agai.grp_id = g.grp_id) " & _
                     " WHERE " & _
                            " EXISTS ( " & _
                                " SELECT " & _
                                    " 1 " & _
                                " FROM " & _
                                    " aca_reporting_info ari " & _
                                " WHERE " & _
                                    " ari.grp_id = g.grp_id " & _
                                    " AND ari.active_flag = 'Y' ) " & _
                            EnterKeyCond & _
                    " ORDER BY " & _
                             " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of wsBackStage.ComboBoxItem)
                con.Open()
                daGrp.Fill(dtGrp)
                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("email_id") = dtRow("email_id").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrp.Clear()
                daGrp.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub rbHiddenErrorExport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenErrorExport.Click
        Dim daError As New OracleDataAdapter
        Dim dtError As New DataTable

        Dim query As String = " SELECT " & _
                                            " avra.alert_type " & _
                                            ", avra.source " & _
                                            ", avra.record_identifier " & _
                                            ", avra.column_name " & _
                                            ", avra.column_data " & _
                                            ", avra.alert_message " & _
                                        " FROM " & _
                                            " aca_val_req_alerts avra " & _
                                        " WHERE " & _
                                            " avra.aca_val_req_id = :P_ACA_VAL_REQ_ID " & _
                                        " ORDER BY " & _
                                            " avra.alert_type, avra.source, avra.column_name, avra.column_data "

        Try
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_ACA_VAL_REQ_ID", OracleType.Number).Value = rgACAWorkQueue.MasterTableView.DataKeyValues(rgACAWorkQueue.SelectedItems(0).ItemIndex)("ACA_VAL_REQ_ID")
            daError.SelectCommand = cmd
            daError.Fill(dtError)

            dtError.Columns("alert_type").ColumnName = "Alert Type"
            dtError.Columns("source").ColumnName = "Source"
            dtError.Columns("record_identifier").ColumnName = "Record Identifier"
            dtError.Columns("column_name").ColumnName = "Column Name"
            dtError.Columns("column_data").ColumnName = "Column Data"
            dtError.Columns("alert_message").ColumnName = "Alert Message"

            Dim wb As New XLWorkbook
            wb.Worksheets.Add("Error(s) or Warning(s)").FirstRow.Merge.Cell(1, 1).SetValue(String.Format("Reporting Year - {0}, Group Num - {1}", rcbRepYear.Text, rgACAWorkQueue.MasterTableView.DataKeyValues(rgACAWorkQueue.SelectedItems(0).ItemIndex)("grp_num"))).Style.Font.Bold = True
            wb.Worksheets.Worksheet("Error(s) or Warning(s)").Cell(3, 1).InsertTable(dtError)
            Response.Clear()
            Response.Buffer = True
            Response.Charset = ""
            Response.ContentType = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
            Response.AddHeader("content-disposition", "attachment;filename=Error_Warning_" & rgACAWorkQueue.MasterTableView.DataKeyValues(rgACAWorkQueue.SelectedItems(0).ItemIndex)("grp_num") & "_" & rcbRepYear.Text & ".xlsx")
            Using MyMemoryStream As New MemoryStream()
                wb.SaveAs(MyMemoryStream)
                MyMemoryStream.WriteTo(Response.OutputStream)
                Response.Flush()
                Response.End()
            End Using
        Catch ex As Exception
            ramACAWorkQueue.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dtError.Clear()
            daError.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbGetRecord_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGetRecord.Click
        ClearFilterExpression(rgACAWorkQueue)

        Dim rcbSourceTypeValue = TryCast(rgACAWorkQueue.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbSourceType"), RadComboBox).SelectedValue
        rgACAWorkQueue.MasterTableView.GetColumn("SOURCE_TYPE").CurrentFilterValue = rcbSourceTypeValue
        If rcbSourceTypeValue = "All" Then
            rgACAWorkQueue.MasterTableView.GetColumn("SOURCE_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
        Else
            rgACAWorkQueue.MasterTableView.GetColumn("SOURCE_TYPE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        Dim rcbFileTypeValue = TryCast(rgACAWorkQueue.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbFileType"), RadComboBox).SelectedValue
        rgACAWorkQueue.MasterTableView.GetColumn("FILE_TYPE").CurrentFilterValue = rcbFileTypeValue
        If rcbFileTypeValue = "All" Then
            rgACAWorkQueue.MasterTableView.GetColumn("FILE_TYPE").CurrentFilterFunction = GridKnownFunction.NoFilter
        Else
            rgACAWorkQueue.MasterTableView.GetColumn("FILE_TYPE").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        Dim rcbStatusFilterValue = TryCast(rgACAWorkQueue.MasterTableView.GetItems(GridItemType.FilteringItem)(0).FindControl("rcbStatusFilter"), RadComboBox).SelectedValue
        rgACAWorkQueue.MasterTableView.GetColumn("STATUS").CurrentFilterValue = rcbStatusFilterValue
        If rcbStatusFilterValue = "All" Then
            rgACAWorkQueue.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = GridKnownFunction.NoFilter
        Else
            rgACAWorkQueue.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = GridKnownFunction.EqualTo
        End If

        For Each item As GridFilteringItem In rgACAWorkQueue.MasterTableView.GetItems(GridItemType.FilteringItem)
            item.FireCommandEvent("Filter", New Pair("", ""))
        Next
    End Sub
End Class
