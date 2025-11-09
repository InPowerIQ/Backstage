'' Purpose : To  Payroll/Generate ACH Files

''      Who                   When                What  
''   ----------             -----------           -------
''  Palani                  04-09-2015           Initial
''  Palani                  02-11-2015           Closed the connection string in Page_unload event
''  Ramsekar.K              11-11-2015           EnablePostBackOnRowClick ="False" and allowsorting.
''  Palani R                04-05-2016           Revisit and Format Mask implemented in Involuntary and Others column in ACHDetails.
''  Palani R                26-07-2016           Changed Export Excel Format to Xlsx and add <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
''  Palani R                02-09-2016           Remove the Export To Excel option when rgACHdetails count = 0.
''  Balkis                  03-21-2017           Added AsyncPostBackTimeout property for RadScriptManager.
''  Saranya A               25-Mar-2020          Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 

Imports Telerik.Web.UI
Imports System.Data.OracleClient

Partial Class Payroll_GenerateACHFiles
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        sdsACHTotal.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsACHDetails.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim con As New OracleConnection(l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand
        Dim achFileCount As String

        Try
            con.Open()
            Dim achFileBatchCount As String = "  SELECT " & _
                                                       "  COUNT(*) AchFileBatchCount" & _
                                               " FROM " & _
                                                       " ach_file_batches " & _
                                               " WHERE " & _
                                                       " status = 'NEW' "

            cmd = con.CreateCommand
            cmd = New OracleCommand(achFileBatchCount, con)
            achFileCount = cmd.ExecuteScalar().ToString

            If CInt(achFileCount) = 0 Then
                Dim PopQuery As String = " SELECT " & _
                                                 " ach_entity_id " & _
                                                 " , (SELECT ach_entity_code FROM ach_entities WHERE ach_entity_id = vaf.ach_entity_id) ach_entity_code " & _
                                                 " , ach_origin_id " & _
                                                 " , ach_origin_name " & _
                                                 " , SUM(CASE " & _
                                                               " WHEN grouping_multiply_factor * SIGN(amount) = 1 THEN ABS(amount) " & _
                                                               " END) db_amount " & _
                                                 " , SUM(CASE " & _
                                                               " WHEN grouping_multiply_factor * SIGN(amount) = -1 THEN ABS(amount) " & _
                                                               " END) cr_amount " & _
                                        " FROM " & _
                                                " vw_ach_file_txns vaf " & _
                                        " WHERE " & _
                                                " vaf.pay_hdr_id IS NOT NULL " & _
                                        " GROUP BY " & _
                                                " ach_entity_id " & _
                                                " , ach_origin_id " & _
                                                " , ach_origin_name "

                sdsACHTotal.SelectCommand = PopQuery
                rgACHTotal.DataSourceID = sdsACHTotal.ID
                rgACHTotal.DataBind()

            ElseIf CInt(achFileCount) > 0 Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("There are ACH files with NEW Status. Please contact administrator to check/update the status")
            End If
        Catch ex As Exception
            ramGenerateACH.Alert(ex.Message.Replace("""", "'"))
        Finally
            con.Close()
            cmd.Dispose()
        End Try

    End Sub

    Protected Sub rgACHTotal_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACHTotal.ItemCommand
        If e.CommandName = "RowClick" Then
            sdsACHDetails.SelectParameters("P_ACH_ENTITY_ID").DefaultValue = rgACHTotal.MasterTableView.DataKeyValues(e.Item.ItemIndex)("ach_entity_id")
            sdsACHDetails.SelectParameters("P_ACH_ORIGIN_ID").DefaultValue = rgACHTotal.MasterTableView.DataKeyValues(e.Item.ItemIndex)("ach_origin_id")
            sdsACHDetails.SelectParameters("P_ACH_ORIGIN_NAME").DefaultValue = rgACHTotal.MasterTableView.DataKeyValues(e.Item.ItemIndex)("ach_origin_name")
            rgACHDetails.Rebind()
        End If

    End Sub

    Protected Sub rgACHTotal_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACHTotal.PreRender
        If rgACHTotal.MasterTableView.Items.Count > 0 And rgACHTotal.SelectedIndexes.Count = 0 Then
            rgACHTotal.SelectedIndexes.Add(0)
            rgACHTotal.MasterTableView.Items(0).Selected = True
            rgACHTotal.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgACHTotal.MasterTableView.Items.Count = 0 Then
            rgACHDetails.Rebind()
        End If

    End Sub

    Protected Sub rbGenerateACH_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGenerateACH.Click
        Dim ErrorMsg As OracleParameter
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            Dim createACHQuery As String = " BEGIN " & _
                                                  " /* -- Populate ACH Record in table acf_file_batchs and ach_file_details table */ " & _
                                                   " ach_file_pkg.ach_pop_file_batch; " & _
                                                   " /* -- Generate ACH file and send the files to end user via email */ " & _
                                                   " ach_file_pkg.ach_generate_file; " & _
                                                   " /* -- Save the record */ " & _
                                                   " COMMIT; " & _
                                                   " :P_MESSAGE :='SUCCESS'; " & _
                                        " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
                                                        " ROLLBACK; " & _
                                        " END; "

            con.Open()
            cmd = New OracleCommand(createACHQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()

            If ErrorMsg.Value = "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("ACH files have been generated. Please see in your Email Inbox.")
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            'RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in ACH files generated")
            ramGenerateACH.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rgACHTotal.Rebind()
    End Sub

    Protected Sub rbGeneratePOS_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbGeneratePOS.Click
        Dim ErrorMsg As OracleParameter
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(Session("userName"), Session("login_pwd"), Session("login_db")))
        Dim cmd As New OracleCommand

        Try
            Dim createPOSQuery As String = " BEGIN " & _
                                                    " /* --Generate postive pay files */ " & _
                                                    " pos_pay_pkg.POS_PAY_CREATE; " & _
                                                    " :P_MESSAGE :='SUCCESS'; " & _
                                            " EXCEPTION " & _
                                                    " WHEN OTHERS THEN " & _
                                                        " :P_MESSAGE := 'Contact Administartor : ' || SQLERRM ; " & _
                                                        " ROLLBACK; " & _
                                            " END; "
            con.Open()
            cmd = New OracleCommand(createPOSQuery, con)
            cmd.CommandType = Data.CommandType.Text
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()

            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()

            If ErrorMsg.Value = "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Postive Pay files have been generated. Please see in your Email Inbox.")
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ErrorMsg.Value.ToString.Replace("""", "'"))
            End If

        Catch ex As Exception
            'RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in Postive Pay files generated")
            ramGenerateACH.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rgACHDetails.Rebind()
    End Sub

    Protected Sub rgACHDetails_ExportCellFormatting(ByVal sender As Object, ByVal e As Telerik.Web.UI.ExportCellFormattingEventArgs) Handles rgACHDetails.ExportCellFormatting
        If e.FormattedColumn.UniqueName = "refno" Then
            e.Cell.Style("mso-number-format") = Math.Round(0.0)
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Protected Sub rgACHDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgACHDetails.ItemCommand
        If e.CommandName = "ExportToExcel" Then
            rgACHDetails.AllowSorting = False
            rgACHDetails.AlternatingItemStyle.BackColor = Drawing.Color.Empty
            rgACHDetails.ExportSettings.FileName = "ACH_DETAILS_" + Format(Date.Now, "MM-dd-yyyy")
            rgACHDetails.MasterTableView.ExportToExcel()
            '' Added by Palani on 12-Aug-2016 
            If rgACHDetails.MasterTableView.Items.Count = 0 Then
                rgACHDetails.ExportSettings.ExportOnlyData = False
            Else
                rgACHDetails.ExportSettings.ExportOnlyData = True
            End If
        End If
    End Sub

    Protected Sub rgACHDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgACHDetails.PreRender
        If rgACHDetails.MasterTableView.Items.Count > 0 And rgACHDetails.SelectedIndexes.Count = 0 Then
            rgACHDetails.SelectedIndexes.Add(0)
            rgACHDetails.MasterTableView.Items(0).Selected = True
            rgACHDetails.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
        If rgACHDetails.MasterTableView.Items.Count = 0 Then
            TryCast(rgACHDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ExportToExcelButton"), ImageButton).Visible = False
        Else
            TryCast(rgACHDetails.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("ExportToExcelButton"), ImageButton).Visible = True
        End If
    End Sub
End Class
