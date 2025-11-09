'' Purpose : To set maintain Guardian Eligible Export Status.
''----------------------------------------------------------------
''      Who             When            What
'   ----------      ----------      -----------
''  Poorna K        02-Feb-2017     Initial
''  Poorna K        10-May-2017     Changed Number to Varchar datatype of Guardian Group Num
''
''  Madan S         30-Jun-2017     Added Validate button
'' 
''  Madan S         11-Jul-17       Hide validate and Generate button while insert and edit mode is open
''
''  Poorna K        01-Aug-2017     Rebind Grid when report is generated.
''
''  Nishanthi D     03-Apr-2018     Remove the Generate File Column
'' 
''  Nandhini R      13-Jun-2018     Changed the Export Status Column to Status and added a new field (TERMINATED) in Status Combobox,
''                                  Uncommented Generate File Column  
''
''  Nandhini R      14-Jun-2018     To enable Generate file option for all status
''
''  R.MANOHARAN     07-Apr-2020     Change the datatype of oracle parameter from 'varchar' into 'char'  – Oracle Migration
''--------------------------------------------------------------------------------------------------------------------------------------

Imports System.Web.Services
Imports System.IO
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data


Partial Class Groups_GuardianEligibleExportStatus
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim GuarEligExpStatus As String = ""
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim cbShowAllIsChecked As Boolean = False

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        sdsGuarExpStatus.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Page.IsPostBack Then
            Dim cmdItem As GridCommandItem = DirectCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            cbShowAllIsChecked = DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox).Checked
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim l_connstr As New ConnString
        Dim matchStr As String = ""
        If HttpContext.Current.Session("USerName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" AND (gn.grp_num LIKE '{0}' OR gn.name LIKE '{0}')", matchStr)

        If context("matchStr").ToString <> "" Then

            query = "SELECT  " &
                                " gn.grp_id " &
                                " , gn.grp_num " &
                                " , gn.name " &
                    " FROM " &
                                " groups gn " &
                    " WHERE " &
                                " NOT EXISTS ( " &
                                "               SELECT  1  " &
                                "               FROM    guardian_eligible_groups  geg " &
                                "               WHERE   geg.grp_id = gn.grp_id " &
                                " ) " &
                                EnterKeyCond &
                    " ORDER BY gn.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try
                con.Open()
                daGrp.Fill(dtGrp)

                For Each dtrow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtrow("grp_num").ToString()
                    itemData.Value = dtrow("grp_id").ToString()
                    itemData.Attributes("name") = dtrow("name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dtGrp.Dispose()
                daGrp.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If rgGuardEligExpStatus.MasterTableView.GetColumn("GRP_NUM").CurrentFilterValue = "" Then
            rgGuardEligExpStatus.MasterTableView.GetColumn("GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGuardEligExpStatus.MasterTableView.GetColumn("NAME").CurrentFilterValue = "" Then
            rgGuardEligExpStatus.MasterTableView.GetColumn("NAME").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgGuardEligExpStatus.MasterTableView.GetColumn("GUAR_GRP_NUM").CurrentFilterValue = "" Then
            rgGuardEligExpStatus.MasterTableView.GetColumn("GUAR_GRP_NUM").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgGuardEligExpStatus.MasterTableView.GetColumn("EXPORT_STATUS").CurrentFilterValue = "" Then
            rgGuardEligExpStatus.MasterTableView.GetColumn("EXPORT_STATUS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
    End Sub

    Protected Sub rgGuardEligExpStatus_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGuardEligExpStatus.ItemCommand
        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                GuarEligExpStatus = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GUAR_ELIG_GRP_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Then
            GuarEligExpStatus = ""
        End If

        If e.CommandName = "ShowFilter" Then
            rgGuardEligExpStatus.AllowFilteringByColumn = True
            ClearFilterExpression(rgGuardEligExpStatus)
            rgGuardEligExpStatus.Rebind()
        ElseIf e.CommandName = "RemoveFilter" Then
            rgGuardEligExpStatus.AllowFilteringByColumn = False
            rgGuardEligExpStatus.Rebind()
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgGuardEligExpStatus)
        End If

        If e.CommandName = "InitInsert" Then
            rgGuardEligExpStatus.AllowFilteringByColumn = False
            ClearFilterExpression(rgGuardEligExpStatus)
            rgGuardEligExpStatus.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            Dim l_guargrpnum As String = ""
            Dim l_exportstatus As String = ""
            Dim l_grpid As String = ""
            Dim l_guar_elig_grp_id As String = ""
            Dim l_mode As String = ""

            If e.CommandName = "PerformInsert" Then
                l_guargrpnum = TryCast(e.Item.FindControl("rtbguargrpnum"), RadTextBox).Text
                l_exportstatus = TryCast(e.Item.FindControl("rcbStatus"), RadComboBox).SelectedValue
                l_grpid = TryCast(e.Item.FindControl("rcbGroupNum"), RadComboBox).SelectedValue
                l_guar_elig_grp_id = ""
                l_mode = "INSERT"
            End If
            If e.CommandName = "Update" Then
                l_guargrpnum = TryCast(e.Item.FindControl("rtbguargrpnum"), RadTextBox).Text
                l_exportstatus = TryCast(e.Item.FindControl("rcbStatus"), RadComboBox).SelectedValue
                l_guar_elig_grp_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("GUAR_ELIG_GRP_ID").ToString
                l_mode = "UPDATE"
            End If
            GuadElig_Insert_Update(l_guargrpnum, l_exportstatus, l_grpid, l_guar_elig_grp_id, l_mode)
        End If
    End Sub

    Protected Sub GuadElig_Insert_Update(ByVal l_guargrpnum As String, ByVal l_exportstatus As String, ByVal l_grpid As String, ByVal l_guar_elig_grp_id As String, ByVal l_mode As String)
        Dim errMsg, Guargrpid As New OracleParameter
        Dim query As String = ""
        Try
            con.Open()
            query = " BEGIN " &
                        " IF :P_MODE = 'INSERT'  THEN " &
                            " INSERT INTO  guardian_eligible_groups ( " &
                                    "  guar_grp_num " &
                                    " ,export_status " &
                                    " ,grp_id " &
                            " )" &
                            " VALUES ( " &
                                    "   :P_GUAR_GRP_NUM " &
                                    " , :P_EXPORT_STATUS " &
                                    " , :P_GRP_ID " &
                                " ) " &
                            " RETURNING guar_elig_grp_id INTO :P_GUAR_ELIG_GRP_ID ; " &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                            " UPDATE" &
                                   " guardian_eligible_groups " &
                            " SET " &
                                    "  guar_grp_num   = :P_GUAR_GRP_NUM " &
                                    " ,export_status  = :P_EXPORT_STATUS" &
                            " WHERE " &
                                    " guar_elig_grp_id = :P_GUAR_ELIG_GRP_ID ; " &
                            " END IF ; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                        " :P_MESSAGE := 'ERROR IN GUARDIAN ELIGIBLE GROUPS - ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            Guargrpid = New OracleParameter("P_GUAR_ELIG_GRP_ID", OracleType.Number, 10)
            Guargrpid.Direction = ParameterDirection.InputOutput
            If l_guar_elig_grp_id = "" Then
                Guargrpid.Value = DBNull.Value
            Else
                Guargrpid.Value = l_guar_elig_grp_id
            End If
            cmd.Parameters.Add(Guargrpid)
            cmd.Parameters.Add("P_GUAR_GRP_NUM", OracleType.VarChar, 8).Value = l_guargrpnum
            cmd.Parameters.Add("P_EXPORT_STATUS", OracleType.VarChar, 20).Value = l_exportstatus
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 20).Value = IIf(l_grpid <> "", l_grpid, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = l_mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If l_mode = "INSERT" Or l_mode = "UPDATE" Then
                    GuarEligExpStatus = Guargrpid.Value.ToString
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try

    End Sub

    Public Sub ClearFilterExpression(ByVal filterGrid As RadGrid)
        For Each FundCol As GridColumn In filterGrid.MasterTableView.Columns
            If TypeOf FundCol Is GridColumn Then
                Dim ProviderClmn As GridColumn = TryCast(FundCol, GridColumn)
                ProviderClmn.CurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub rgGuardEligExpStatus_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgGuardEligExpStatus.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmdItem As GridCommandItem = DirectCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            Dim lblExpStatus As Label = DirectCast(dataItem.FindControl("lblExportStatus"), Label)

            Dim rbGenerate As RadButton = TryCast(e.Item.FindControl("rbGenerate"), RadButton)
            rbGenerate.Attributes.Add("Rowindex", e.Item.ItemIndex)

            Dim rbValidate As RadButton = TryCast(e.Item.FindControl("rbValidate"), RadButton)
            rbValidate.Attributes.Add("Rowindex", e.Item.ItemIndex)

            'If Not e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
            '    If lblExpStatus.Text = "NOT_STARTED" Or lblExpStatus.Text = "TERMINATED" Then
            '        rbGenerate.Visible = False
            '    Else
            '        rbGenerate.Visible = True
            '    End If
            'End If

            If rgGuardEligExpStatus.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditCommand").Controls(0), ImageButton).Visible = False
                End If
            End If

            If rgGuardEligExpStatus.EditIndexes.Count > 0 Or rgGuardEligExpStatus.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditCommand").Controls(0), ImageButton).Visible = False
                    DirectCast(dataItem.FindControl("rbGenerate"), RadButton).Visible = False
                    DirectCast(dataItem.FindControl("rbValidate"), RadButton).Visible = False
                End If
            End If
            ''hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(dataItem.FindControl("rbGenerate"), RadButton).Visible = False
                DirectCast(dataItem.FindControl("rbValidate"), RadButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkGuardGroup"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).OnClientClick = "return false"
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkGuardGrpShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkGuardGrpClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox).Visible = False
                DirectCast(cmdItem.FindControl("lblShowAll"), Label).Visible = False
            End If

            '' hide add button When Edit and show imagebutton
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(dataItem.FindControl("rbGenerate"), RadButton).Visible = False
                DirectCast(dataItem.FindControl("rbValidate"), RadButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkGuardGroup"), LinkButton)
                lnkinsBtn.Text = "Edit Group"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
                TryCast(DirectCast(e.Item, GridEditableItem)("GUAR_GRP_NUM").FindControl("rtbguargrpnum"), RadTextBox).Focus()
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Style.Add("Cursor", "default")
                DirectCast(cmdItem.FindControl("lnkGuardGrpShowHideFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkGuardGrpClearFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("cbShowAll"), CheckBox).Visible = False
                DirectCast(cmdItem.FindControl("lblShowAll"), Label).Visible = False
            End If

            ''For Tab Key purpose while inserting
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgGuardEligExpStatus.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(DirectCast(e.Item, GridEditableItem)("GRP_NUM").FindControl("rcbGroupNum"), RadComboBox).Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            ''For Tab Key Purpose while updating
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgGuardEligExpStatus.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(DirectCast(e.Item, GridEditableItem)("GUAR_GRP_NUM").FindControl("rtbguargrpnum"), RadTextBox).Focus()
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 4
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 5
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgGuardEligExpStatus_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgGuardEligExpStatus.PreRender
        If GuarEligExpStatus = "" Then
            If rgGuardEligExpStatus.MasterTableView.Items.Count > 0 And rgGuardEligExpStatus.SelectedIndexes.Count = 0 And Not rgGuardEligExpStatus.MasterTableView.IsItemInserted Then
                rgGuardEligExpStatus.MasterTableView.Items(0).Selected = True
                rgGuardEligExpStatus.SelectedIndexes.Add(0)
            End If
        Else
            If rgGuardEligExpStatus.MasterTableView.FindItemByKeyValue("GUAR_ELIG_GRP_ID", Convert.ToDecimal(GuarEligExpStatus)) IsNot Nothing Then
                rgGuardEligExpStatus.MasterTableView.FindItemByKeyValue("GUAR_ELIG_GRP_ID", Convert.ToDecimal(GuarEligExpStatus)).Selected = True
            End If
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If rgGuardEligExpStatus.AllowFilteringByColumn Then
                TryCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardGrpShowHideFilter"), LinkButton).Text = "Hide Filter"
                TryCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardGrpShowHideFilter"), LinkButton).CommandName = "RemoveFilter"

            ElseIf Not rgGuardEligExpStatus.AllowFilteringByColumn Then
                TryCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardGrpShowHideFilter"), LinkButton).CommandName = "ShowFilter"
                TryCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardGrpShowHideFilter"), LinkButton).Text = "Show Filter"
                TryCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkGuardGrpClearFilter"), LinkButton).Visible = False
            End If
        End If

        If hfReport.Value = "Y" Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToReport();", True)
        End If

        TryCast(rgGuardEligExpStatus.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("cbShowAll"), CheckBox).Checked = cbShowAllIsChecked
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function ViewAttach(ByVal grpid As String, ByVal status As String) As String
        Dim report_filname, ErrMsg As New OracleParameter
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("guardian_pkg.mng_guard_elig_exp", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grpid
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 20).Value = status
            report_filname = New OracleParameter("P_FILE_NAME", OracleType.Char, 400)
            report_filname.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(report_filname)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            report_filname.Value = report_filname.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = result + "|" + report_filname.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GuardianValidation(ByVal grpid As String) As String
        Dim report_filname, ErrMsg As New OracleParameter
        Dim con As New OracleConnection
        Dim l_constr As New ConnString
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"

        Try
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("guardian_pkg.mng_guard_val_err", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_GRP_ID", OracleType.VarChar, 45).Value = grpid
            report_filname = New OracleParameter("P_FILE_NAME", OracleType.Char, 400)
            report_filname.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(report_filname)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            report_filname.Value = report_filname.Value.ToString().Trim()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value.ToString = "SUCCESS" Then
                result = result + "|" + report_filname.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Protected Sub ViewAttachments(ByVal result As String)
        Dim _filename As String
        Dim strfilepath = Session("blob_dir")

        If File.Exists(strfilepath & result) Then
            _filename = result
        Else
            _filename = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _filename)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_filename, 4)) = ".txt" Then
            Response.ContentType = "application/txt"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(strfilepath & result) Then
            Response.TransmitFile(strfilepath & result)
        End If
        hfFile.Value = ""
        Response.End()
    End Sub

    Protected Sub btnViewAttach_Click(sender As Object, e As System.EventArgs) Handles btnViewAttach.Click
        ViewAttachments(hfFile.Value)
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    Public Sub cbShowAll_OnCheckedChanged()
        If cbShowAllIsChecked = True Then
            sdsGuarExpStatus.SelectParameters.Add("P_SHOW_ALL", "Y")
        Else
            sdsGuarExpStatus.SelectParameters.Add("P_SHOW_ALL", "N")
        End If
        rgGuardEligExpStatus.DataSourceID = sdsGuarExpStatus.ID
        rgGuardEligExpStatus.Rebind()
    End Sub
End Class