'=====================================================================================
'' Purpose : Enrollment
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Kavikumar              28-Aug-2015         Initial
'' 
'' Yogesh R               29-Mar-2016          Rework

'' M.Ushanandhini         13-Sep-2016        To add Stylesheet
''
'' Balkis                 29-Dec-2016        Correct the spelling for word "services".
''
'' Balkis                 26-Jul-2017        Modified named routine(by Sridevi) in rbAttach_Click event to fix the issue while selecting more than 1000 groups.
''
'' Saranya A              25-Mar-2020        Change the datatype of oracleparameter from 'varchar' into 'char' for Oracle Migration 
'=====================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Configuration

Partial Class Payroll_BulkAttachmentsOperation
    Inherits System.Web.UI.Page
    Dim l_connstr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim strFilePath As String

    Protected Sub Payroll_BulkAttachmentsOperation_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPayroll.asmx"))
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsServices.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAdminService.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsGroups.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsEmpty.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAttachTyps.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsGetAttach.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsDeleteAttachType.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        strFilePath = Session("blob_dir")

        If IsPostBack = False Then
            rgGroups.DataSourceID = sdsEmpty.ID
            rgService.DataSourceID = sdsEmpty.ID
        End If

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If

        If hfAdmServId.Value = "" Then
            rgGetAttachment.DataSourceID = sdsEmpty.ID
        End If
    End Sub

    Protected Sub rcbServices_ItemDataBound(sender As Object, e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbServices.ItemDataBound

        TryCast(e.Item.FindControl("cbSelect"), CheckBox).Attributes.Add("onclick", String.Format("return Cobra_clicked(this, '{0}', '{1}','{2}');", e.Item.Index, e.Item.Value, e.Item.Text))
    End Sub

    Protected Sub rbClearSelection_Click(sender As Object, e As System.EventArgs) Handles rbClearSelection.Click
        rgGetAttachment.DataSourceID = sdsEmpty.ID
        rgGroups.DataSourceID = sdsEmpty.ID
        rgService.DataSourceID = sdsEmpty.ID
        rgGetAttachment.Rebind()
        rgGroups.Rebind()
        rgService.Rebind()
        rcbServices.ClearSelection()
        rcbServices.Text = ""
        TryCast(rcbServices.Controls(2).FindControl("cbSelect"), CheckBox).Checked = False
        rcbAttachmentTyp.ClearSelection()
        rcbDeleteAttchType.ClearSelection()
        rtbDeleteAttachDesc.Text = ""
        rtbAttchDesc.Text = ""
        rtbDeleteDesc.Text = ""
        rtbState.Text = ""
        rtbCopyDescription.Text = ""
    End Sub

    Protected Sub btnAdmServ_Click(sender As Object, e As System.EventArgs) Handles btnAdmServ.Click
        If hfAdmServId.Value <> "" Then
            sdsAdminService.SelectCommand = "SELECT adm_serv_id , adm_serv_code , description FROM admin_services  WHERE adm_serv_id IN ( " & hfAdmServId.Value & " ) ORDER BY adm_serv_code"
            rgService.DataSourceID = sdsAdminService.ID
            rgService.MasterTableView.DataSourceID = sdsAdminService.ID
            rgService.Rebind()
        End If
    End Sub

    Protected Sub rbGetGroups_Click(sender As Object, e As System.EventArgs) Handles rbGetGroups.Click
        Dim StateText As String = ""

        If rtbState.Text <> "" Then
            StateText = "'" + rtbState.Text.ToUpper + "'"
        Else
            StateText = "NULL"
        End If

        sdsGroups.SelectCommand = " WITH group_states AS " & _
                                " ( " & _
                                         " SELECT " & _
                                                    " rl.grp_id " & _
                                                    " , a.state " & _
                                         " FROM " & _
                                                    " reporting_locations	rl " & _
                                                    " , addresses 		a " & _
                                                    " , address_types	aat " & _
                                         " WHERE " & _
                                                    " rl.rep_loc_id = a.rep_loc_id " & _
                                                    " AND a.add_type_id = aat.add_type_id " & _
                                                    " AND aat.add_type_Code = 'BILLTO' " & _
                                                    " AND a.active_flag = 'Y' " & _
                                                    " AND a.effective_date <= NVL(a.termination_date, a.effective_date) " & _
                                         " UNION " & _
                                         " SELECT " & _
                                                    " DISTINCT cpi.grp_id, ps.state_code state " & _
                                         " FROM " & _
                                                    " payroll_states 		ps " & _
                                                    " , client_tax_info 	cti " & _
                                                    " , tax_type_codes 	ttc " & _
                                                    " , client_payroll_info 	cpi " & _
                                         " WHERE " & _
                                                    " ps.payroll_state_id = cti.payroll_state_id " & _
                                                    " AND cti.tax_typ_id = ttc.tax_typ_id " & _
                                                    " AND ttc.tax_typ_code = 'SIT' " & _
                                                    " AND cpi.client_pay_info_id = cti.client_pay_info_id " & _
                                " ) " & _
                                " SELECT " & _
                                            " *  " & _
                                " FROM " & _
                                            " ( " & _
                                                     " SELECT DISTINCT " & _
                                                            " grp.grp_id " & _
                                                            " , grp.grp_num " & _
                                                            " , grp.name		grp_name " & _
                                                            " , ( " & _
                                                                    " SELECT " & _
                                                                                 " state " & _
                                                                    " FROM " & _
                                                                                 " group_states " & _
                                                                    " WHERE " & _
                                                                                 " grp_id = grp.grp_id " & _
                                                                                 " AND " & _
                                                                                          " ( " & _
                                                                                           " (state =  " & StateText & " AND " & StateText & " IS NOT NULL) " & _
                                                                                          " OR " & _
                                                                                           " ( " & StateText & " IS NULL AND rownum < 2) " & _
                                                                                          " ) " & _
                                                                " ) state " & _
                                                     " FROM " & _
                                                                " groups 					grp " & _
                                                                " , group_admin_services 	gas " & _
                                                                " , admin_services		ads " & _
                                                     " WHERE " & _
                                                               " gas.grp_id = grp.grp_id  " & _
                                                               " AND ads.adm_serv_id = gas.adm_serv_id " & _
                                                               " AND " & _
                                                                        " ( " & _
                                                                         " TRUNC(sysdate) BETWEEN gas.effective_date AND NVL(gas.termination_date, ecs_pkg.infinite_date) " & _
                                                                        " OR " & _
                                                                         " gas.effective_date > TRUNC(sysdate) " & _
                                                                           " ) " & _
                                                               " AND ads.adm_serv_id IN ( " & hfAdmServId.Value & ") " & _
                                            " ) mtab " & _
                                " WHERE " & _
                                            " mtab.state IS NOT NULL " & _
                                 " ORDER BY grp_name  "

        rgGroups.DataSourceID = sdsGroups.ID
        rgGroups.MasterTableView.DataSourceID = sdsGroups.ID
        rgGroups.Rebind()
    End Sub

    Protected Sub rbAttach_Click(sender As Object, e As System.EventArgs) Handles rbAttach.Click
        Dim fName As String = ""
        Dim l_fileName As String = ""
        If ruAttachment.UploadedFiles.Count > 0 Then
            fName = ruAttachment.UploadedFiles.Item(0).FileName
            Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
            For splchrindex = 0 To SplChr.Length - 1
                fName = fName.Replace(SplChr(splchrindex), "_")
            Next
        End If

        Dim uploadAttachFile As UploadedFile = ruAttachment.UploadedFiles.Item(0)
        l_fileName = strFilePath & fName
        uploadAttachFile.SaveAs(l_fileName, True)

        Dim CopyAttachDesc As String = rtbCopyDescription.Text.ToUpper
        Dim ErrMsg As OracleParameter
        Dim result As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ValTermResult As String = ""
        Dim Query As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))

        Try
            con.Open()
            Query = " DECLARE   " & _
                        "  l_vclob CLOB := empty_clob() ; " & _
                        " FUNCTION get_clob RETURN CLOB IS" & _
                           "  l_clob CLOB := empty_clob() ; " & _
                        " BEGIN " & _
                           "  l_clob := '" & hfSelectGrpId.Value & "'; " & _
                            " RETURN l_clob ; " & _
                        " END ; " & _
                        " BEGIN " & _
                            " l_vclob := get_clob ; " & _
                            "     FOR rec IN (SELECT grp_id from groups where regexp_instr(l_vclob, grp_id) > 0) " & _
                            "     LOOP " & _
                            "           att_pkg.import_attachment ( p_file_name => '" & fName & "'" & _
                                                                                        " , p_description => '" & CopyAttachDesc & "'" & _
                                                                                        ", p_att_typ_id => " & rcbAttachmentTyp.SelectedValue & _
                                                                                        " , p_grp_id =>  rec.grp_id ); " & _
                            "     END LOOP ; " & _
                            " :P_MESSAGE :='SUCCESS'; " & _
                            " EXCEPTION " & _
                                    " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                        " END; "
         
            cmd = New OracleCommand(Query, con)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                ramBulkAttach.Alert(ErrMsg.Value)
            Else
                ValTermResult = "SUCCESS"
                ramBulkAttach.Alert("File(s) attached successfully for selected Groups")
                'rgGroups.DataSourceID = sdsEmpty.ID
                'rgGroups.Rebind()
            End If
        Catch ex As Exception
            ramBulkAttach.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            con.Close()
            con.Dispose()
        End Try
    End Sub

    Protected Sub rbGetAttach_Click(sender As Object, e As System.EventArgs) Handles rbGetAttach.Click
        GeAttachMent()
    End Sub

    Protected Sub rgGetAttachment_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGetAttachment.ItemCommand
        If e.CommandName = "Sort" Then
            GeAttachMent()
        End If
    End Sub

    Protected Sub GeAttachMent()
        Dim StateText As String = ""

        If rtbState.Text <> "" Then
            StateText = "'" + rtbState.Text.ToUpper + "'"
        Else
            StateText = "''"
        End If

        sdsGetAttach.SelectCommand = " WITH group_states AS( " & _
                                                                " SELECT " & _
                                                                            " a.state " & _
                                                                            " , rl.grp_id " & _
                                                            " FROM " & _
                                                                            " reporting_locations	rl " & _
                                                                            " JOIN addresses		a	ON	( rl.rep_loc_id = a.rep_loc_id ) " & _
                                                                            " JOIN address_types	aat	ON	( a.add_type_id = aat.add_type_id ) " & _
                                                            " WHERE " & _
                                                                            " aat.add_type_Code = 'BILLTO' " & _
                                                                            " AND a.active_flag = 'Y' " & _
                                                                            " AND a.effective_date <= NVL(a.termination_date, a.effective_date) " & _
                                                            " UNION " & _
                                                                    " SELECT " & _
                                                                        " DISTINCT ps.state_code state " & _
                                                                        " , cpi.grp_id " & _
                                                                    " FROM " & _
                                                                        " payroll_states 			ps " & _
                                                                        " JOIN client_tax_info		cti	ON	( ps.payroll_state_id = cti.payroll_state_id ) " & _
                                                                        " JOIN tax_type_codes 		ttc	ON	( cti.tax_typ_id = ttc.tax_typ_id ) " & _
                                                                        " JOIN client_payroll_info 	cpi	ON	( cpi.client_pay_info_id = cti.client_pay_info_id ) " & _
                                                                    " WHERE " & _
                                                                        " ttc.tax_typ_code = 'SIT' " & _
                                                          " ) " & _
                                                                            " SELECT  " & _
                                                                                            " *  " & _
                                                                            " FROM " & _
                                                                                            " ( " & _
                                                                                                    " SELECT " & _
                                                                                                                    " a.att_id " & _
                                                                                                                    " , a.description " & _
                                                                                                                    " , g.grp_num " & _
                                                                                                                    " , g.name " & _
                                                                                                                    " , g.grp_id " & _
                                                                                                                    " , a.file_path " & _
                                                                                                                    " , a.creation_date " & _
                                                                                                                    " , ( " & _
                                                                                                                            " SELECT " & _
                                                                                                                                        " state " & _
                                                                                                                            " FROM " & _
                                                                                                                                        " group_states gs " & _
                                                                                                                            " WHERE " & _
                                                                                                                                         " gs.grp_id = g.grp_id " & _
                                                                                                                             " AND " & _
                                                                                                                                        " ( " & _
                                                                                                                                                " ( gs.state = " & StateText & " AND " & StateText & " IS NOT NULL ) " & _
                                                                                                                                                        " OR " & _
                                                                                                                                            " ( " & StateText & " IS NULL AND rownum < 2 ) " & _
                                                                                                                                        " ) " & _
                                                                                                                    " ) state " & _
                                                                                                    " FROM " & _
                                                                                                                    " attachments a " & _
                                                                                                                    " JOIN groups g	ON	( g.grp_id = a.grp_id ) " & _
                                                                                                    " WHERE " & _
                                                                                                                    " a.att_typ_id =  " & rcbDeleteAttchType.SelectedValue & " " & _
                                                                                                                    " AND g.grp_id IN " & _
                                                                                                                    " ( " & _
                                                                                                                             " SELECT " & _
                                                                                                                                        " grp.grp_id " & _
                                                                                                                             " FROM " & _
                                                                                                                                        " groups 				grp " & _
                                                                                                                                        " JOIN group_admin_services	gas	ON	( gas.grp_id = grp.grp_id ) " & _
                                                                                                                                        " JOIN admin_services			ads	ON	( ads.adm_serv_id = gas.adm_serv_id ) " & _
                                                                                                                             " WHERE " & _
                                                                                                                                        " ads.adm_serv_id IN ( " & hfAdmServId.Value & " ) " & _
                                                                                                                                " AND " & _
                                                                                                                                        " ( " & _
                                                                                                                                        " TRUNC(sysdate) BETWEEN gas.effective_date AND NVL(gas.termination_date, ecs_pkg.infinite_date) " & _
                                                                                                                                        " OR " & _
                                                                                                                                        " gas.effective_date > TRUNC(sysdate) " & _
                                                                                                                                        " ) " & _
                                                                                                                    " ) " & _
                                                                                                                         " AND a.description LIKE '%' || '" & rtbDeleteDesc.Text.ToUpper & "' ||'%' " & _
                                                                                            " ) " & _
                                                                            " WHERE state IS NOT NULL " & _
                                                                            " ORDER BY name "

        rgGetAttachment.DataSourceID = sdsGetAttach.ID
        rgGetAttachment.MasterTableView.DataSourceID = sdsGetAttach.ID
        rgGetAttachment.Rebind()
    End Sub

    Protected Sub rgGetAttachment_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgGetAttachment.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem = TryCast(e.Item, GridDataItem)
            If e.Item.ItemIndex >= 0 Then
                Dim ibViewAttachment As ImageButton = TryCast(dataItem.FindControl("ibViewAttachment"), ImageButton)
                ibViewAttachment.OnClientClick = String.Format("return ibViewAttachment_OnClientClick('{0}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString())
            End If
        End If
    End Sub

    Protected Sub btnViewAttach_Click(sender As Object, e As System.EventArgs) Handles btnViewAttach.Click
        ViewAttachments(hfAttId.Value)
    End Sub

    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim ViewFileName As New OracleParameter

        Try
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            ViewFileName = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            ViewFileName.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ViewFileName)
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type = 'text/javascript'>alert(Problem in viewing details. Please contact administrator);</script>", False)
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        ViewFileName.Value = ViewFileName.Value.ToString().Trim()

        If File.Exists(strFilePath & ViewFileName.Value) Then
            _FileName = ViewFileName.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(strFilePath & ViewFileName.Value) Then
            Response.TransmitFile(strFilePath & ViewFileName.Value)
        End If
        Response.End()
    End Sub

    Protected Sub rbDelete_Click(sender As Object, e As System.EventArgs) Handles rbDelete.Click

        Dim Errmsg As OracleParameter

        Try
            Dim DeleteQuery As String = " BEGIN " & _
                                                    " DELETE FROM attachments WHERE att_id IN(" & hfDeleteAttId.Value & ") ; " & _
                                                     " :P_MESSAGE :='SUCCESS'; " & _
                                         " EXCEPTION " & _
                                                 " WHEN OTHERS THEN " & _
                                                      " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " & _
                                                             "  ROLLBACK ; " & _
                                        " END; "


            con.Open()
            cmd = New OracleCommand(DeleteQuery, con)
            cmd.CommandType = Data.CommandType.Text
            Errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            Errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Errmsg)
            cmd.ExecuteNonQuery()

            Errmsg.Value = Errmsg.Value.ToString().Trim()

            If Errmsg.Value <> "SUCCESS" Then
                ramBulkAttach.Alert(Errmsg.Value.Replace("""", "'"))
            Else
                GeAttachMent()
            End If
        Catch ex As Exception
            ramBulkAttach.Alert(ex.Message.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rgService_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgService.ItemCommand
        If e.CommandName = "Sort" Then
            btnAdmServ_Click(btnAdmServ, New System.EventArgs)
        End If

    End Sub

    Protected Sub rgGroups_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgGroups.ItemCommand
        If e.CommandName = "Sort" Then
            rbGetGroups_Click(rbGetGroups, New System.EventArgs)
        End If
    End Sub
End Class
