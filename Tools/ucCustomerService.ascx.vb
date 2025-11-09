'================================================================================================================================
' Purpose : To add Customer Service calls.
'
' Modification history
'
' Who              When           What
''--------        -------        -------
''Siddharth      10-Dec-15        Intial
''Siddharth      15-Oct-15        While saving it shows Object reference error. I fixed that problem.
''Siddharth      08-Feb-16        Fixed the Claim column update problem.
''Siddharth      25-Mar-16        In ucAccumulatorQuery.ascx page removed the RadWindow.
''                                In this page we load the ucAccumulatorQuery.ascx page to inside the RadWindow.
''Mohanapriya    28-Mar-20        Changed to Char datatype for the output oracle parameter for cloud migration
''================================================================================================================================
' Grid used
' 1. rgCustServiceCalls - EntityDataSource - edsCustomerService, edsCustServiceCallTyps, edsClaimHdrs
' 2. rgAccumSummary     - SqlDataSource    - sdsAccumulator
' 3. rgPlanDoc          - SqlDataSource    - sdsPlanDocs 
'================================================================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO

Partial Class Tools_WebUserControl
    Inherits System.Web.UI.UserControl
    Dim l_GridMode As String = ""
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim Attachcon As New OracleConnection
    Dim l_connstr As New ConnString
    Dim CallTypeCode As String = ""
    Dim orgid As String = ""
    Dim CallTime As String = ""
    Dim Report_file_name As New OracleParameter
    Dim strFilePath As String
    Dim allow_CustomerService As String = ""
    Dim l_cust_service As String

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        edsCustomerService.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        edsCustService.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        edsCustServiceCallTyps.ConnectionString = l_connstr.GetConnString(Session("username"), Session("login_pwd"), Session("login_db"), "CustServiceModel")
        sdsAccumulator.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsMember.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsPlanDocs.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsEmpty.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        rcbYear.Text = ""

        If rcbYear.Items.Count = 0 Then
            For Year As Integer = DateAndTime.Now().Year To 2002 Step -1
                rcbYear.Items.Add(New RadComboBoxItem(Year.ToString(), Year.ToString()))
            Next
        End If

        '--Using this if the user has Customer Service role means, allowed to access only Customer Service Tab --'
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con

            cmd.CommandText = " SELECT " & _
                                           " COUNT(*) " & _
                                " FROM " & _
                                           " user_role_privs  u " & _
                               " WHERE " & _
                                          " username = USER " & _
                                          " AND granted_role in ('ECS_CUSTOMER_SERVICE') " & _
                                          " AND NOT EXISTS (SELECT 1 FROM user_role_privs WHERE username = u.username AND  " & _
                                            "  granted_role IN ('ECS_SUPER_USER', 'ECS_ENROLL_FULL', 'ECS_ENROLL_ADMN')) "

            con.Open()
            allow_CustomerService = cmd.ExecuteScalar.ToString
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

        If Request("Context") = "View" And allow_CustomerService <> "0" Then
            rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustEditColumn").Visible = True
            rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustDeletecolumn").Visible = True
        ElseIf Request("Context") = "View" And allow_CustomerService = "0" Then
            rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustEditColumn").Visible = False
            rgCustServiceCalls.MasterTableView.Columns.FindByUniqueName("CustDeletecolumn").Visible = False
        End If
        '----------- End Customer Service role ------------'


        TryCast(ucAccumulatorQuery.FindControl("rbFind"), RadButton).Enabled = False
        TryCast(ucAccumulatorQuery.FindControl("rbSearch"), RadButton).Enabled = False
    End Sub

    Protected Sub rgCustServiceCalls_ItemDataBound(sender As Object, e As Telerik.Web.UI.GridItemEventArgs) Handles rgCustServiceCalls.ItemDataBound

        If TypeOf e.Item Is GridEditableItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim cmditem As GridCommandItem = DirectCast(rgCustServiceCalls.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

            If rgCustServiceCalls.EditIndexes.Count > 0 Or rgCustServiceCalls.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataitem("CustEditColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataitem("CustDeletecolumn").Controls(0), ImageButton).Visible = False
                End If
            End If

            '--If  Current user and after inserting the records, that record 24 hrs expired means do not allowed to edit the Below columns --- '
            Dim rtbContactInfo As RadTextBox = DirectCast(e.Item.FindControl("rtbContactInfo"), RadTextBox)
            Dim lblContact As Label = DirectCast(e.Item.FindControl("lblContact"), Label)
            Dim rtbProviderName As RadTextBox = DirectCast(e.Item.FindControl("rtbProviderName"), RadTextBox)
            Dim lblProVider As Label = DirectCast(e.Item.FindControl("lblProVider"), Label)
            Dim rtbCalledBy As RadTextBox = DirectCast(e.Item.FindControl("rtbCalledBy"), RadTextBox)
            Dim lblCall As Label = DirectCast(e.Item.FindControl("lblCall"), Label)
            Dim rtbResComment As RadTextBox = DirectCast(e.Item.FindControl("rtbResComment"), RadTextBox)
            Dim lblResolvecmt As Label = DirectCast(e.Item.FindControl("lblResolvecmt"), Label)
            Dim rtbRepComments As RadTextBox = CType(dlCustService.FindControl("rtbRepComments"), RadTextBox)
            Dim lblCs As Label = DirectCast(e.Item.FindControl("lblCs"), Label)
            Dim rcbClaim As RadComboBox = DirectCast(e.Item.FindControl("rcbClaim"), RadComboBox)
            Dim lblClaims As Label = DirectCast(e.Item.FindControl("lblClaims"), Label)



            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Edit Customer Service Call: " + DataBinder.Eval(e.Item.DataItem, "CUST_SERVICE_CALL_TYPES.CST_CALL_TYP_CODE").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")

                Dim l_Orguserid As String = ""

                Try
                    con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con

                    cmd.CommandText = String.Format(" SELECT " & _
                                                             " ECS_PKG.GET_ORG_USR_ID('{0}') " & _
                                                      " FROM " & _
                                                            " dual ", Session("UserName").ToString.ToUpper)
                    con.Open()
                    l_Orguserid = cmd.ExecuteScalar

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

                orgid = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CS_ORG_USR_ID").ToString
                CallTime = Format(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CALL_TIME"), "MM-dd-yyyy")

                If orgid = l_Orguserid And CallTime = DateAndTime.Now.ToString("MM-dd-yyyy") Then
                    rtbContactInfo.Visible = True
                    rtbProviderName.Visible = True
                    rtbCalledBy.Visible = True
                    rcbClaim.Visible = True
                    rtbResComment.Visible = True
                    lblContact.Visible = False
                    lblProVider.Visible = False
                    lblCall.Visible = False
                    lblClaims.Visible = False
                    lblResolvecmt.Visible = False
                Else
                    rtbContactInfo.Visible = False
                    rtbProviderName.Visible = False
                    rtbCalledBy.Visible = False
                    rcbClaim.Visible = False
                    rtbResComment.Visible = False
                    lblContact.Visible = True
                    lblProVider.Visible = True
                    lblCall.Visible = True
                    lblClaims.Visible = True
                    lblResolvecmt.Visible = True
                End If
                '-------- End manage_cust_call_editing ------------- '


                '-- IF the user has SUPER_USER, CLAIM_SUPERVISOR, CLAIM_ADMIN means do not allow to Change the Call Type column --'
                Dim rcbCalltype As RadComboBox = DirectCast(e.Item.FindControl("rcbCalltype"), RadComboBox)
                Dim lblCustCallTypes As Label = DirectCast(e.Item.FindControl("lblCustCallTypes"), Label)
                Dim l_allow_change As String = ""

                Try
                    con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con

                    cmd.CommandText = " SELECT " & _
                                                   " COUNT(*) " & _
                                        " FROM " & _
                                                   " user_role_privs  u " & _
                                       " WHERE " & _
                                                  " username = USER " & _
                                                  " AND granted_role in ('ECS_SUPER_USER', 'ECS_CLAIM_SUPERVISOR', 'ECS_CLAIM_ADMIN') "

                    con.Open()
                    l_allow_change = cmd.ExecuteScalar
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

                If l_allow_change > 0 Then
                    rcbCalltype.Visible = True
                    lblCustCallTypes.Visible = False
                Else
                    lblCustCallTypes.Visible = True
                    rcbCalltype.Visible = False
                End If
                '-- End Manage Customer Service role --'
            End If

            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmditem.FindControl("AddNewRecordButton"), Button).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmditem.FindControl("InitInsertButton"), LinkButton)
                lnkinsBtn.Text = "Add Customer Service Call"
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If

        If Request("Context") = "View" And allow_CustomerService <> "" Then
            If allow_CustomerService = 0 Then
                BindViewPage(rgCustServiceCalls, "Customer Service")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgCustServiceCalls.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_CALL_TYP_ID").FindControl("rcbCalltype"), RadComboBox).Focus()
                TryCast(item.FindControl("PerformInsertButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgCustServiceCalls.MasterTableView.IsItemInserted Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(item("CST_CALL_TYP_ID").FindControl("rcbCalltype"), RadComboBox).Focus()
                TryCast(item.FindControl("UpdateButton"), ImageButton).TabIndex = 19
                TryCast(item.FindControl("CancelButton"), ImageButton).TabIndex = 20
                TryCast(item.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        End If
    End Sub

    Protected Sub rgCustServiceCalls_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgCustServiceCalls.ItemCommand
        l_GridMode = e.CommandName

        If e.CommandName = "PerformInsert" Then
            Dim rtbRepComment As RadTextBox = DirectCast(dlCustService.Items(0).FindControl("rtbRepComment"), RadTextBox)
            edsCustomerService.InsertParameters("CS_REP_COMMENT").DefaultValue = rtbRepComment.Text
        ElseIf e.CommandName = "Update" Then
            Dim rtbRepComment As RadTextBox = DirectCast(dlCustService.Items(0).FindControl("rtbRepComment"), RadTextBox)
            edsCustomerService.UpdateParameters("CS_REP_COMMENT").DefaultValue = rtbRepComment.Text
        End If

        If e.CommandName = "Edit" Then
            edsCustService.WhereParameters(0).DefaultValue = rgCustServiceCalls.MasterTableView.DataKeyValues(e.Item.ItemIndex)("CST_CALL_ID").ToString
            dlCustService.EditItemIndex = 0
            dlCustService.DataBind()
        ElseIf e.CommandName = "InitInsert" Then
            dlCustService.DataSourceID = sdsEmpty.ID
            dlCustService.EditItemIndex = 0
            dlCustService.DataBind()
        Else
            dlCustService.EditItemIndex = -1
            dlCustService.DataSourceID = edsCustService.ID
            dlCustService.DataBind()
        End If
        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            rgCustServiceCalls.ClientSettings.Selecting.AllowRowSelect = False
            rgCustServiceCalls.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgCustServiceCalls.ClientSettings.Selecting.AllowRowSelect = True
            rgCustServiceCalls.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                l_cust_service = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("CST_CALL_ID").ToString
            End If
        End If

        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            l_cust_service = ""
        End If

        If e.CommandName = "Edit" Then
            If rgCustServiceCalls.MasterTableView.DataKeyValues(e.Item.ItemIndex)("CLM_HDR_ID") IsNot Nothing Then
                hfClmHdrID.Value = (rgCustServiceCalls.MasterTableView.DataKeyValues(e.Item.ItemIndex)("CLM_HDR_ID").ToString)
            End If
        End If
    End Sub

    Protected Sub rcbMember_ItemDataBound(sender As Object, e As Telerik.Web.UI.RadComboBoxItemEventArgs) Handles rcbMember.ItemDataBound
        Dim rcbMember As RadComboBox = TryCast(sender, RadComboBox)
        Dim dataSourceRow As DataRowView = DirectCast(e.Item.DataItem, DataRowView)
        e.Item.Attributes.Add("first_name", dataSourceRow("first_name").ToString())
        e.Item.Attributes.Add("Gender", dataSourceRow("Gender").ToString())
        e.Item.Attributes.Add("LastName", dataSourceRow("LastName").ToString())
        e.Item.Attributes.Add("birth_date", dataSourceRow("birth_date").ToString())
        e.Item.Attributes.Add("marital_status", dataSourceRow("marital_status").ToString())
        e.Item.Attributes.Add("fid_ssn", dataSourceRow("fid_ssn").ToString())
    End Sub

    Protected Sub rcbMember_SelectedIndexChanged(sender As Object, e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbMember.SelectedIndexChanged
        If hfCustPartyID.Value <> "" Then
            rgCustServiceCalls.Rebind()
        End If

        Dim l_other_cvg As String = ""

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con

            cmd.CommandText = " SELECT " & _
                                           " COUNT(*) " & _
                                " FROM " & _
                                           " party_other_coverages " & _
                               " WHERE " & _
                                          " pty_id = " & rcbMember.SelectedValue & "" & _
                                          " AND OTHER_COVERAGE_TYPE IN ('MEDICARE', 'STUDENT', 'DISABILITY', 'LATE_ENTRY', 'OTHER')"
            con.Open()
            l_other_cvg = cmd.ExecuteScalar()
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

        If l_other_cvg > 0 Then
            rtbOthCvg.Visible = True
        Else
            rtbOthCvg.Visible = False
        End If
    End Sub

    Protected Sub edsCustomerService_Inserted(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustomerService.Inserted
        If e.Exception Is Nothing Then
            l_cust_service = TryCast(e.Entity, CustServiceModel.CUSTOMER_SERVICE_CALLS).CST_CALL_ID
        End If

        If hfClmHdrID.Value <> "" Then
            TryCast(e.Entity, CustServiceModel.CUSTOMER_SERVICE_CALLS).CLM_HDR_ID = hfClmHdrID.Value
        End If
    End Sub

    Protected Sub edsCustomerService_Inserting(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangingEventArgs) Handles edsCustomerService.Inserting
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            cmd.Connection = con

            cmd.CommandText = String.Format(" SELECT " & _
                                                     " ecs_pkg.get_org_usr_id('{0}') " & _
                                              " FROM " & _
                                                     " dual ", Session("UserName").ToString.ToUpper)
            con.Open()
            TryCast(e.Entity, CustServiceModel.CUSTOMER_SERVICE_CALLS).CS_ORG_USR_ID = cmd.ExecuteScalar()
            TryCast(e.Entity, CustServiceModel.CUSTOMER_SERVICE_CALLS).CALL_TIME = DateAndTime.Now.ToString("MM-dd-yyyy hh:mm:ss tt")
            TryCast(e.Entity, CustServiceModel.CUSTOMER_SERVICE_CALLS).EMP_PTY_ID = hfCustPartyID.Value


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

    Protected Sub rbAccumulator_OnClick(sender As Object, e As System.EventArgs)
        TryCast(ucAccumulatorQuery.FindControl("rwAccumQuery"), RadWindow).VisibleOnPageLoad = True
    End Sub

    Protected Sub dlCustService_ItemDataBound(sender As Object, e As System.Web.UI.WebControls.DataListItemEventArgs) Handles dlCustService.ItemDataBound
        If orgid <> "" Then

            If e.Item.ItemType = ListItemType.EditItem Or e.Item.ItemType = ListItemType.AlternatingItem Then
                Dim rtbRepComment As RadTextBox = TryCast(e.Item.FindControl("rtbRepComment"), RadTextBox)
                Dim rtbReprenComment As RadTextBox = TryCast(e.Item.FindControl("rtbReprenComment"), RadTextBox)

                Dim l_Orguserid As String = ""

                Try
                    con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
                    cmd.Connection = con

                    cmd.CommandText = String.Format(" SELECT " & _
                                                             " ECS_PKG.GET_ORG_USR_ID('{0}') " & _
                                                      " FROM " & _
                                                            " dual ", Session("UserName").ToString.ToUpper)
                    con.Open()
                    l_Orguserid = cmd.ExecuteScalar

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


                If orgid = l_Orguserid And CallTime = DateAndTime.Now.ToString("MM-dd-yyyy") Then
                    rtbRepComment.ReadOnly = False
                Else
                    rtbRepComment.ReadOnly = True
                End If
            End If

        End If
    End Sub

    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Try
            'Open Database Connecton
            Attachcon.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", Attachcon)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)
            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()
        Catch ex As Exception
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type = 'text/javascript'>alert(Problem in viewing details. Please contact administrator);</script>", False)
        Finally
            cmd.Dispose()
            'Close database connections
            Attachcon.Close()
        End Try

        If File.Exists(strFilePath & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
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

        If File.Exists(strFilePath & Report_file_name.Value) Then
            Response.TransmitFile(strFilePath & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    Protected Sub rgPlanDoc_ItemCommand(sender As Object, e As Telerik.Web.UI.GridCommandEventArgs) Handles rgPlanDoc.ItemCommand
        If e.CommandName = "ViewAttach" Then
            Dim att_id As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString
            ViewAttachments(att_id)
        End If
    End Sub

    Protected Sub rgCustServiceCalls_ItemDeleted(sender As Object, e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgCustServiceCalls.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgCustServiceCalls_ItemInserted(sender As Object, e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgCustServiceCalls.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If

    End Sub

    Protected Sub rgCustServiceCalls_ItemUpdated(sender As Object, e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgCustServiceCalls.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)

        DirectCast(cmdItem.FindControl("AddNewRecordButton"), Button).Visible = False
        lnkinsBtn.OnClientClick = "return false"
        lnkinsBtn.Text = "Customer Service Call"
        lnkinsBtn.Style.Add("Cursor", "default")
    End Sub

    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        If Page.Request.Params("__EVENTTARGET") IsNot Nothing Then
            If Not Page.Request.Params("__EVENTTARGET").Contains("rgCustServiceCalls") Then
                If hfCustPartyID.Value <> "" Then
                    If rcbMember.SelectedItem IsNot Nothing Then
                        rcbMember_SelectedIndexChanged(rcbMember, New Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs(rcbMember.SelectedItem.Text, "", rcbMember.SelectedValue, ""))
                        rgCustServiceCalls.Rebind()
                    End If
                End If
            End If
        End If
    End Sub

    Protected Sub edsCustomerService_Updated(sender As Object, e As System.Web.UI.WebControls.EntityDataSourceChangedEventArgs) Handles edsCustomerService.Updated
        If e.Exception Is Nothing Then
            l_cust_service = TryCast(e.Entity, CustServiceModel.CUSTOMER_SERVICE_CALLS).CST_CALL_ID
        End If

        If hfClmHdrID.Value <> "" Then
            hfClmHdrID.Value = TryCast(e.Entity, CustServiceModel.CUSTOMER_SERVICE_CALLS).CLM_HDR_ID
        End If
    End Sub

    Protected Sub rgCustServiceCalls_PreRender(sender As Object, e As System.EventArgs) Handles rgCustServiceCalls.PreRender
        If l_cust_service = "" Then
            If rgCustServiceCalls.MasterTableView.Items.Count <> 0 And rgCustServiceCalls.MasterTableView.IsItemInserted <> True Then
                If rgCustServiceCalls.SelectedIndexes.Count = 0 And rgCustServiceCalls.EditIndexes.Count = 0 Then
                    rgCustServiceCalls.SelectedIndexes.Add(0)
                    rgCustServiceCalls.MasterTableView.Items(0).Selected = True
                    rgCustServiceCalls.Items(0).FireCommandEvent("RowClick", "")
                End If
            End If
        Else
            If rgCustServiceCalls.MasterTableView.FindItemByKeyValue("CST_CALL_ID", Convert.ToInt32(l_cust_service)) IsNot Nothing Then
                rgCustServiceCalls.MasterTableView.FindItemByKeyValue("CST_CALL_ID", Convert.ToInt32(l_cust_service)).Selected = True
                rgCustServiceCalls.MasterTableView.FindItemByKeyValue("CST_CALL_ID", Convert.ToInt32(l_cust_service)).FireCommandEvent("RowClick", "")
            End If
        End If
    End Sub
End Class
