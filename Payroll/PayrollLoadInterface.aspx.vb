'================================================================================================================================
' Purpose : To Load Payroll Interface

'  Who              When            What
''--------        -------         -------
'' Siddharth      17-Aug-2015      Intial
'' Bala           06-Oct-2015      Added New Model Changes (PayrollDetailModel)    
'' Siddharth      11-Nov-2015      Implemented the Show filter option and filtering accept the both uppercase, lowercase.
'' Ramsekar.K     30-Mar-2016      Implemented welcome screen rebind. Restrict rebind in Employee Records grid, while rowclick.
''                                 Remove unwanted codes.
'' Palani R       01-Aug-2016      if records in rgPayInterDetails grid only visible the Excel option
'' Ramsekar.K     24-Aug-2016      Implement Label to show “import file must be in CSV format”. While Click Error Button, 
''                                 show error messages before Save. In Export To Excel shows SSN, Last name, first name and error text Column.
'' Saranya A      25-Mar-2020      Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
''================================================================================================================================
' Grid used.
'
' 1. rgPayLoadInterface - EntityDataSource - edsPayrlLoadInterface.
'=================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Util.Transactions

Partial Class Payroll_payrollLoadInterface
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim msg As OracleParameter

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsPayrlLoadInterface.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "PayrollDetailModel")
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsLoadError.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGroup.OnClientSelectedIndexChanged = "rcbGroup_OnClientSelectedIndexChanged"
        rcbGroup.OnClientTextChange = "rcbGroup_OnClientTextChange"

        TryCast(ucEmployeeRecords.FindControl("rgPayInterDetails"), RadGrid).MasterTableView.GetColumn("GRP_NUM").Visible = False

        If Not Page.IsPostBack Then
            Session("connectionObject") = con
        End If

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
    End Sub

    Protected Sub edsPayrlLoadInterface_Selecting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceSelectingEventArgs) Handles edsPayrlLoadInterface.Selecting
        If e.DataSource.Where <> String.Empty Then
            e.DataSource.Where += " AND "
        End If

        If hfGroupId.Value <> "" Then
            e.DataSource.Where += "it.GRP_ID =" + hfGroupId.Value
        Else
            e.DataSource.Where += "it.GRP_ID=0"
        End If

        If rgPayLoadInterface.MasterTableView.FilterExpression <> "" Then
            e.DataSource.Where = l_connstr.GenerateWhereClause(rgPayLoadInterface, e.DataSource.Where).ToUpper
        End If
    End Sub

    Protected Sub rgPayLoadInterface_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPayLoadInterface.ItemCommand
        If e.CommandName = "RowClick" Then
            TryCast(ucEmployeeRecords.FindControl("hfPayInterHdrID"), HiddenField).Value = rgPayLoadInterface.MasterTableView.DataKeyValues(rgPayLoadInterface.SelectedItems(0).ItemIndex)("PAY_INTER_LOAD_HDR_ID")
            TryCast(ucEmployeeRecords.FindControl("rgPayInterDetails"), RadGrid).Rebind()
        End If

        If e.CommandName = "ShowFilter" Then
            rgPayLoadInterface.AllowFilteringByColumn = True
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).CommandName = "RemoveFilter"
            rgPayLoadInterface.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgPayLoadInterface.AllowFilteringByColumn = False
            PayInterfaceClearFilter(rgPayLoadInterface)
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).CommandName = "ShowFilter"
            rgPayLoadInterface.Rebind()
        ElseIf e.CommandName = "ClearFilter" Or e.CommandName = "Filter" Then
            rgPayLoadInterface.MasterTableView.FilterExpression = ""
            PayInterfaceClearFilter(rgPayLoadInterface)
            rgPayLoadInterface.Rebind()
            rgPayLoadInterface.AllowFilteringByColumn = True
        End If
    End Sub

    Protected Sub PayInterfaceClearFilter(filtergrid As RadGrid)
        For Each LoadCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf LoadCol Is GridColumn Then
                Dim LoadInterClmn As GridColumn = TryCast(LoadCol, GridColumn)
                LoadInterClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgPayLoadInterface_PreRender(sender As Object, e As System.EventArgs) Handles rgPayLoadInterface.PreRender
        If rgPayLoadInterface.MasterTableView.Items.Count <> 0 And rgPayLoadInterface.MasterTableView.IsItemInserted <> True Then
            If rgPayLoadInterface.SelectedIndexes.Count = 0 And rgPayLoadInterface.EditIndexes.Count = 0 Then
                rgPayLoadInterface.SelectedIndexes.Add(0)
                rgPayLoadInterface.MasterTableView.Items(0).Selected = True
                rgPayLoadInterface.Items(0).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgPayLoadInterface.MasterTableView.Items.Count = 0 Then
            TryCast(ucEmployeeRecords.FindControl("hfPayInterHdrID"), HiddenField).Value = ""
            TryCast(ucEmployeeRecords.FindControl("rgPayInterDetails"), RadGrid).Rebind()
        End If

        If rgPayLoadInterface.AllowFilteringByColumn Then
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgPayLoadInterface.AllowFilteringByColumn Then
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterHdrFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgPayLoadInterface.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkPayInterLoadClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub rbProcess_Click(sender As Object, e As System.EventArgs) Handles rbProcess.Click
        If ruDownload.UploadedFiles.Count <> 0 And hfGroupId.Value <> "" Then

            Dim FName As String = ruDownload.UploadedFiles.Item(0).FileName
            Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
            For splchrindex = 0 To SplChr.Length - 1
                FName = FName.Replace(SplChr(splchrindex), "_")
            Next

            Dim uploadAttachFile As UploadedFile = ruDownload.UploadedFiles.Item(0)
            Dim strFilePath As String = Session("blob_dir") & FName
            uploadAttachFile.SaveAs(strFilePath, True)

            If Session("connectionObject").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                    Session("connectionObject").Open()
                    Session("PayLoadtransObject") = Session("connectionObject").BeginTransaction()
                End If
            End If

            Try
                Dim sQuery As String = " DECLARE " & _
                                                " l_message                   VARCHAR2(4000) ; " & _
                                                " l_pay_inter_load_hdr_id	    NUMBER ; " & _
                                                " l_count                     NUMBER ; " & _
                                        " BEGIN " & _
                                                " IF :P_FILE_NAME IS NOT NULL THEN " & _
                                                     " pay_load_pkg.import_payroll_emp " & _
                                                " (  " & _
                                                     " P_FILE_NAME     =>  :P_FILE_NAME " & _
                                                     " , P_GRP_ID      =>  :P_GRP_ID " & _
                                                     " , P_PAY_INTER_LOAD_HDR_ID => l_pay_inter_load_hdr_id " & _
                                                     " , P_MESSAGE     =>  l_message " & _
                                                     " ) ;   " & _
                                                     " IF l_message <> 'SUCCESS' THEN " & _
                                                          " :P_MESSAGE := l_message ; " & _
                                                          " RETURN ; " & _
                                                     " ELSE " & _
                                            " SELECT " & _
                                                     " COUNT(*) " & _
                                              " INTO " & _
                                                     " l_count " & _
                                              " FROM " & _
                                                     " pay_inter_load_details pd " & _
                                                     " , pay_inter_load_errors pe " & _
                                             " WHERE " & _
                                                     " pd.pay_inter_load_det_id = pe.pay_inter_load_det_id " & _
                                                     " AND pd.pay_inter_load_hdr_id = l_pay_inter_load_hdr_id ; " & _
                               " IF l_count = 0 THEN " & _
                                     " :P_MESSAGE := l_message ; " & _
                                     " RETURN ; " & _
                              " ELSE " & _
                                     " :P_MESSAGE :='IMPORTED SUCCESSFULLY, AND HAS ' || l_count || ' ERROR RECORDS.' ; " & _
                                     " RETURN ; " & _
                           " END IF ; " & _
                           " END IF ; " & _
                " END IF ; " & _
                    " EXCEPTION " & _
                           " WHEN OTHERS THEN " & _
                           " :P_MESSAGE := 'ERROR : ' || SQLERRM; " & _
                           " ROLLBACK ; " & _
                " END ;"

                cmd = New OracleCommand(sQuery, Session("connectionObject"))
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar).Value = FName
                cmd.Parameters.Add("P_GRP_ID", OracleType.Int32).Value = hfGroupId.Value

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                cmd.Transaction = Session("PayLoadtransObject")
                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()

                If msg.Value <> "" Then
                    ramLoadInterface.Alert(msg.Value.ToString.Replace("""", "'"))
                End If
            Catch ex As Exception
                ramLoadInterface.Alert(ex.Message.Replace("""", "'"))
                cmd.Dispose()
            Finally
                cmd.Dispose()
            End Try
            rgPayLoadInterface.Rebind()
        End If
    End Sub

    Protected Sub rtbSave_Click(sender As Object, e As System.EventArgs) Handles rbSave.Click
        If rgPayLoadInterface.MasterTableView.Items.Count > 0 Then

            If Session("connectionObject").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                    Session("connectionObject").Open()
                    Session("PayLoadtransObject") = Session("connectionObject").BeginTransaction()
                End If
            End If

            Try
                Dim Commit As String = " DECLARE " & _
                                         " BEGIN " & _
                                        " UPDATE " & _
                                                 " pay_inter_load_hdrs " & _
                                           " SET " & _
                                                 " status = 'PROCESSED' " & _
                                         " WHERE " & _
                                                 " pay_inter_load_hdr_id = :PAY_INTER_LOAD_HDR_ID ; " & _
                                                 " :P_MESSAGE := 'Process Saved Successfully' ; " & _
                                         " END ; "

                cmd = New OracleCommand(Commit, Session("connectionObject"))
                cmd.Parameters.Add("PAY_INTER_LOAD_HDR_ID", OracleType.Int32, 10).Value = rgPayLoadInterface.SelectedValue

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                cmd.Transaction = Session("PayLoadtransObject")
                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()

                If msg.Value <> "Process Saved Successfully" Then
                    Session("PayLoadtransObject").Rollback()
                    Session("connectionObject").Close()
                Else
                    Session("PayLoadtransObject").Commit()
                    Session("connectionObject").Close()
                End If

                If msg.Value <> "" Then
                    ramLoadInterface.Alert(msg.Value.ToString.Replace("""", "'"))
                End If

            Catch ex As Exception
                ramLoadInterface.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
            End Try
            rgPayLoadInterface.Rebind()
        End If
    End Sub

    Protected Sub rbDiscard_Click(sender As Object, e As System.EventArgs) Handles rbDiscard.Click
        If rgPayLoadInterface.MasterTableView.Items.Count > 0 Then

            If Session("connectionObject").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                    Session("connectionObject").Open()
                    Session("PayLoadtransObject") = Session("connectionObject").BeginTransaction()
                End If
            End If

            Session("PayLoadtransObject").Rollback()
            Session("connectionObject").Close()

            Try
                Session("connectionObject").Open()
                Session("PayLoadtransObject") = Session("connectionObject").BeginTransaction()
                Dim Commit As String = " DECLARE " & _
                                         " BEGIN " & _
                                        " UPDATE " & _
                                                 " pay_inter_load_hdrs " & _
                                           " SET " & _
                                                 " status = 'PROCESSED' " & _
                                         " WHERE " & _
                                                 " pay_inter_load_hdr_id = :PAY_INTER_LOAD_HDR_ID ; " & _
                                                 " :P_MESSAGE := 'Process Discarded Successfully' ; " & _
                                         " END ; "

                cmd = New OracleCommand(Commit, Session("connectionObject"))
                cmd.Parameters.Add("PAY_INTER_LOAD_HDR_ID", OracleType.Int32, 10).Value = rgPayLoadInterface.SelectedValue

                msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(msg)

                cmd.Transaction = Session("PayLoadtransObject")
                cmd.ExecuteNonQuery()

                msg.Value = msg.Value.ToString().Trim()

                If msg.Value <> "Process Discarded Successfully" Then
                    Session("PayLoadtransObject").Rollback()
                    Session("connectionObject").Close()
                Else
                    Session("PayLoadtransObject").Commit()
                    Session("connectionObject").Close()
                End If

                If msg.Value <> "" Then
                    ramLoadInterface.Alert(msg.Value.ToString.Replace("""", "'"))
                End If

            Catch ex As Exception
                ramLoadInterface.Alert(ex.Message.Replace("""", "'"))
            Finally
                cmd.Dispose()
            End Try
            rgPayLoadInterface.Rebind()
        End If
    End Sub

    Protected Sub btnRebind_Click(sender As Object, e As System.EventArgs) Handles btnRebind.Click
        rwError.VisibleOnPageLoad = True
        BindLoadError()
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgPayLoadInterface.MasterTableView.GetColumn("TIME_STAMP").CurrentFilterValue = "" Then
            rgPayLoadInterface.MasterTableView.GetColumn("TIME_STAMP").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgPayLoadInterface.MasterTableView.GetColumn("FILE_NAME").CurrentFilterValue = "" Then
            rgPayLoadInterface.MasterTableView.GetColumn("FILE_NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPayLoadInterface.MasterTableView.GetColumn("COMMENTS").CurrentFilterValue = "" Then
            rgPayLoadInterface.MasterTableView.GetColumn("COMMENTS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgPayLoadInterface.MasterTableView.GetColumn("STATUS").CurrentFilterValue = "" Then
            rgPayLoadInterface.MasterTableView.GetColumn("STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rbtnLoad_Click(sender As Object, e As System.EventArgs) Handles rbtnLoad.Click
        rgPayLoadInterface.Rebind()
        Dim rcbGroup As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)

        If rcbGroup.SelectedValue = "" Then
            hfGroupId.Value = ""
            TryCast(ucEmployeeRecords.FindControl("hfPayInterHdrID"), HiddenField).Value = ""
            rgPayLoadInterface.Rebind()
            TryCast(ucEmployeeRecords.FindControl("rgPayInterDetails"), RadGrid).Rebind()
        End If
        If Session("connectionObject").state = System.Data.ConnectionState.Open Then
            Session("PayLoadtransObject").Rollback()
            Session("connectionObject").Close()
        End If
       
    End Sub

    Public Sub BindLoadError()
        Dim daLoad As New OracleDataAdapter
        Dim dsLoad As New System.Data.DataSet

        Try

            If Session("connectionObject").ToString = "System.Data.OracleClient.OracleConnection" Then
                If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                    Session("connectionObject").Open()
                    Session("PayLoadtransObject") = Session("connectionObject").BeginTransaction()
                End If
            End If

            Dim Query As String = " SELECT " & _
                                            " 	pild.pay_inter_load_det_id " & _
                                            " 	, pild.fid_ssn " & _
                                            " 	, pild.last_name " & _
                                            " 	, pild.first_name " & _
                                            " 	, pile.error_text " & _
                                            " FROM " & _
                                            " 	pay_inter_load_details pild " & _
                                            " 	JOIN pay_inter_load_errors pile ON ( pile.pay_inter_load_det_id = pild.pay_inter_load_det_id ) " & _
                                            " WHERE " & _
                                            "   pild.pay_inter_load_hdr_id = :P_PAY_INTER_LOAD_HDR_ID " & _
                                            " ORDER BY " & _
                                            "   pild.pay_inter_load_det_id "

            cmd = New OracleCommand(Query, Session("connectionObject"))
            cmd.Transaction = Session("PayLoadtransObject")
            cmd.Parameters.Add("P_PAY_INTER_LOAD_HDR_ID", OracleType.VarChar, 10).Value = rgPayLoadInterface.SelectedValue
            daLoad.SelectCommand = cmd
            daLoad.Fill(dsLoad)
            rgLoadError.DataSource = dsLoad
            rgLoadError.DataBind()

        Catch ex As Exception
            ramLoadInterface.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            dsLoad.Dispose()
            daLoad.Dispose()
            cmd.Dispose()
        End Try

    End Sub

    Protected Sub rgLoadError_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgLoadError.ItemCommand
        If e.CommandName = "ExportToExcel" Then
            BindLoadError()
            rgLoadError.AlternatingItemStyle.BackColor = Drawing.Color.Empty
        End If
    End Sub

    Protected Sub rgLoadError_PreRender(sender As Object, e As System.EventArgs) Handles rgLoadError.PreRender
        If rgLoadError.MasterTableView.Items.Count <> 0 And rgLoadError.MasterTableView.IsItemInserted <> True Then
            If rgLoadError.SelectedIndexes.Count = 0 And rgLoadError.EditIndexes.Count = 0 Then
                rgLoadError.SelectedIndexes.Add(0)
                rgLoadError.MasterTableView.Items(0).Selected = True
            End If
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

End Class
