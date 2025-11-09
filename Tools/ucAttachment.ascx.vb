'======================================================================================================
'' Purpose : To ADD and VIEW Attachment from all screens in Backstage Apllications based on the Context
''
'=====================================================================================================
'' Following Parameter value should be assigned in calling programs :
''
''Parameters:
''        hfCurrentContextAttchmtId      -        
''        hfGrpId                        -  Group ID to  add attachment for Groups  and to retrieve Group Num,Name for Plan & Party Attachments
''        hfPlnId                        -  To add and retrieve Plan Attachments
''        hfPtyId                        -  To add and retrieve Party Attachments
''        hfOutCorId                     -  To add and retrieve  Attachments
''        hfLetId                        -
''        hfClmHdrId                     -
''        hfReplocid                     -  To add and retrieve Reporting Location Attachments
''        hfTryId                        -  To add and retrieve Treaties Attachments
''        hfGrpASOTxnId  
''        hfComRecHdrId  
''        hfRefRecId  
''        hfPortOthrLnkId  
''        hfEmpPayInfoId  
''        hfClntPayInfoId  
''        hfCommgrpId  
''        hfGrpComDocId  
''        hfReleaseNotId  
''        hfPMRecId                     -  To add and retrieve PM Receipt Attachments
''        hfPMInvRecId                  -  To add and retrieve Invoice Receipt Attachments
''        hfPmARQueueTxnId              -  To add and retrieve AR Attachments
''        hfShowHierarchy 
'================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' SetUpPlans.aspx                  SetUpPlans             Dhamu,Balkis,Shahithya  
'' SetupGroups.aspx                 Setup Groups           Anandhi
'' Enroll.aspx                      Enrollment             Kavi,Anandhi,Siddharth
'' 
''================================================================================================
'' Modification History :
''
''   Who                    When                What  
'' -------------------------------------------------------------------------------------------
''  Anandhi              28-Oct-2014            Initial
''  Shahithya            24-Aug-2015            ConnectionStrings -Changes 
''  Anandhi              17-Sep-2015            Dropdown Tab and Enter Key changes
''  Anandhi              12-Oct-2015            To change Grid Alignment
''  Vijayalakshmi        22-Oct-2015            Added a script function in radwindow closing event.
''  Anandhi              2                      Added Show Filter and Hide Filter functionality and rowselect while clicking View Button
'' , Kavi                                       Added hfPmARQueueTxnId Hidden Field for Adding AR Attachments
''
'' Malathy              08-Sep-2016             To change EDI Image click function for download edi image
''
'' Malathy              12-Sep-2016             Fixed EDI Image downloading problem
''
'' Malathy              14-Sep-2016             Added Loading Panel for generate the report.
''
'' Dhamu                09-Sep-2016             To Hide Filter Option for Em Fix
''
'' S.Sathish Kumar,      14-Sep-2020            Added Trdx Report Calling in GetAttachmentEDIImage().
'' Sharan M.R
''================================================================================================  

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Configuration

Partial Class ucAttachment
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim Attachcon As New OracleConnection
    Dim ClmAttachCon As New OracleConnection
    Dim cmd As New OracleCommand
    Dim errMsg, DeleteErrMsg, UpdateErrMsg, GroupName, PlanName, PartyName, EnableEDIButton, l_where, l_OrderBy, usr_mng_att, WindowTitle, Report_file_name As New OracleParameter
    Dim strFilePath As String
    Dim l_ConnStr As New ConnString
    Dim FilterExpression As String = ""
    Dim lblErrorMsg As New Label
    Dim ShowFilter As String = ""
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        lblErrMsg.Text = ""
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Attachcon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        ClmAttachCon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAttachment.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAttachmentType.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        sdsAttType.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        strFilePath = Session("blob_dir")
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")

        If hfCurrentContextAttchmtId.Value <> "" Then
            Try
                Attachcon.Open()
                cmd = New OracleCommand("backstage_pkg.mng_attach_set_param", Attachcon)
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CONTEXT_COL", OracleType.VarChar, 60).Value = hfCurrentContextAttchmtId.Value
                cmd.Parameters.Add("P_SHOW_IN_HIERARCHY", OracleType.VarChar, 1).Value = hfShowHierarchy.Value
                cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(hfGrpId.Value = "", DBNull.Value, hfGrpId.Value)
                cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(hfPlnId.Value = "", DBNull.Value, hfPlnId.Value)
                cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(hfPtyId.Value = "", DBNull.Value, hfPtyId.Value)
                cmd.Parameters.Add("P_OUT_COR_ID", OracleType.Number, 10).Value = IIf(hfOutCorId.Value = "", DBNull.Value, hfOutCorId.Value)
                cmd.Parameters.Add("P_LET_ID", OracleType.Number, 10).Value = IIf(hfLetId.Value = "", DBNull.Value, hfLetId.Value)
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = IIf(hfClmHdrId.Value = "", DBNull.Value, hfClmHdrId.Value)
                cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(hfReplocid.Value = "", DBNull.Value, hfReplocid.Value)
                cmd.Parameters.Add("P_TRY_ID", OracleType.Number, 10).Value = IIf(hfTryId.Value = "", DBNull.Value, hfTryId.Value)
                cmd.Parameters.Add("P_GRP_ASO_TXN_ID", OracleType.Number, 10).Value = IIf(hfGrpASOTxnId.Value = "", DBNull.Value, hfGrpASOTxnId.Value)
                cmd.Parameters.Add("P_COMM_REC_HDR_ID", OracleType.Number, 10).Value = IIf(hfComRecHdrId.Value = "", DBNull.Value, hfComRecHdrId.Value)
                cmd.Parameters.Add("P_REF_REC_ID", OracleType.Number, 10).Value = IIf(hfRefRecId.Value = "", DBNull.Value, hfRefRecId.Value)
                cmd.Parameters.Add("P_PORT_OTHER_LINK_ID", OracleType.Number, 10).Value = IIf(hfPortOthrLnkId.Value = "", DBNull.Value, hfPortOthrLnkId.Value)
                cmd.Parameters.Add("P_EMP_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(hfEmpPayInfoId.Value = "", DBNull.Value, hfEmpPayInfoId.Value)
                cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(hfClntPayInfoId.Value = "", DBNull.Value, hfClntPayInfoId.Value)
                cmd.Parameters.Add("P_COMM_GRP_ID", OracleType.Number, 10).Value = IIf(hfCommgrpId.Value = "", DBNull.Value, hfCommgrpId.Value)
                cmd.Parameters.Add("P_GRP_COMP_DOC_ID", OracleType.Number, 10).Value = IIf(hfGrpComDocId.Value = "", DBNull.Value, hfGrpComDocId.Value)
                cmd.Parameters.Add("P_RELEASE_NOTE_ID", OracleType.Number, 10).Value = IIf(hfReleaseNotId.Value = "", DBNull.Value, hfReleaseNotId.Value)
                cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = IIf(hfPMRecId.Value = "", DBNull.Value, hfPMRecId.Value)
                cmd.Parameters.Add("P_PM_INV_REC_ID", OracleType.Number, 10).Value = IIf(hfPmInvRecId.Value = "", DBNull.Value, hfPmInvRecId.Value)
                cmd.Parameters.Add("P_BAC_MEN_ID", OracleType.Number, 10).Value = IIf(hfBacMenId.Value = "", DBNull.Value, hfBacMenId.Value)
                cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = IIf(hfPmARQueueTxnId.Value = "", DBNull.Value, hfPmARQueueTxnId.Value)
                GroupName = New OracleParameter("P_GRP_CONTEXT", OracleType.VarChar, 250)
                GroupName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(GroupName)

                PlanName = New OracleParameter("P_PLN_CONTEXT", OracleType.VarChar, 250)
                PlanName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(PlanName)

                PartyName = New OracleParameter("P_PTY_CONTEXT", OracleType.VarChar, 250)
                PartyName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(PartyName)

                EnableEDIButton = New OracleParameter("P_ENABLE_EDI_BUTTON", OracleType.VarChar, 250)
                EnableEDIButton.Direction = ParameterDirection.Output
                cmd.Parameters.Add(EnableEDIButton)

                l_where = New OracleParameter("P_WHERE_STR", OracleType.VarChar, 4000)
                l_where.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_where)

                l_OrderBy = New OracleParameter("P_ORDER_BY", OracleType.VarChar, 4000)
                l_OrderBy.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_OrderBy)

                usr_mng_att = New OracleParameter("P_USER_CAN_MANAGE_ATT", OracleType.VarChar, 4000)
                usr_mng_att.Direction = ParameterDirection.Output
                cmd.Parameters.Add(usr_mng_att)

                WindowTitle = New OracleParameter("P_WINDOW_TITLE", OracleType.VarChar, 4000)
                WindowTitle.Direction = ParameterDirection.Output
                cmd.Parameters.Add(WindowTitle)

                errMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
                errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(errMsg)
                cmd.ExecuteNonQuery()

                If errMsg.Value = "SUCCESS" Then


                    Dim Query As String = sdsAttachment.SelectCommand
                    Query = Query & l_where.Value & "ORDER BY " & l_OrderBy.Value
                    sdsAttachment.SelectCommand = Query
                    sdsAttType.SelectCommand = sdsAttType.SelectCommand & "at.att_typ_id IN (select att_typ_id from attachments WHERE " & l_where.Value & " ) ORDER BY  at.att_typ_code"

                    If GroupName.Value.ToString <> "" Then
                        trGrpAttchmt.Visible = True
                        lblGrpName.Text = GroupName.Value
                    Else
                        trGrpAttchmt.Visible = False
                    End If

                    If PlanName.Value.ToString <> "" Then
                        lblPlanName.Text = PlanName.Value
                        trPlnAttchmt.Style.Add("display", "inline")
                    Else
                        trPlnAttchmt.Style.Add("display", "none")
                    End If

                    If PartyName.Value.ToString <> "" Then
                        lblPtyName.Text = PartyName.Value
                        trPtyAttchmt.Visible = True
                    Else
                        trPtyAttchmt.Visible = False
                    End If

                    If EnableEDIButton.Value = "Y" Then
                        rbEDIImage.Visible = True
                    End If

                    If hfShowAccumulator.Value = "SHOW_ACCUM" Then
                        rgAttachment.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                    End If

                    rgAttachment.ClientSettings.ClientEvents.OnCommand = "rgAttachment_OnCommand"
                    If hfShowAttFilter.Value <> "YES" Then
                        rgAttachment.DataSourceID = sdsAttachment.ID
                        rgAttachment.DataBind()
                    Else
                        rgAttachment.Rebind()
                    End If
                 

                ElseIf errMsg.Value = "NO_CONTEXT_EXISTS" Then
                    rgAttachment.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                    rgAttachment.DataSource = String.Empty
                    rgAttachment.DataBind()
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Invalid Context")
                Else
                    rgAttachment.MasterTableView.CommandItemDisplay = GridCommandItemDisplay.None
                    rgAttachment.DataSource = String.Empty
                    rgAttachment.DataBind()
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in loading Attachments. Please contact Administrator")
                End If

            Catch ex As Exception
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in loading Attachments. Please contact Administrator")
                Attachcon.Close()
                cmd.Dispose()
            Finally
                Attachcon.Close()
                cmd.Dispose()
            End Try
        End If

        If hfShowAttFilter.Value <> "YES" Then
            If rgAttachment.MasterTableView.GetItems(GridItemType.FilteringItem).Length > 0 Then
                rgAttachment.MasterTableView.GetItems(GridItemType.FilteringItem)(0).Visible = False
            Else
                rgAttachment.AllowFilteringByColumn = True
            End If
        Else
            If rgAttachment.MasterTableView.GetItems(GridItemType.FilteringItem).Length = 0 Then
                rgAttachment.AllowFilteringByColumn = True
            End If
        End If

    End Sub

    Protected Sub rcbFltrAttType_OnSelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs)
        Dim rcbFilterAttType As RadComboBox = TryCast(sender, RadComboBox)

        If rcbFilterAttType.SelectedValue <> "" Then
            rgAttachment.Columns(0).CurrentFilterValue = rcbFilterAttType.SelectedValue
            ''     hfFilterExpression.Value = rcbFilterAttType.SelectedValue
            rgAttachment.MasterTableView.FilterExpression += "(it[""attachment_type""].ToString().StartsWith(""" & rcbFilterAttType.SelectedValue & """))"
            rgAttachment.Rebind()
        Else
            rgAttachment.MasterTableView.FilterExpression = ""
            rgAttachment.Rebind()
        End If
    End Sub

    Protected Sub rgAttachment_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAttachment.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            Dim att_desc As String = DataBinder.Eval(e.Item.DataItem, "att_desc").ToString
            Dim attID As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString()
            Dim context_column As String = DataBinder.Eval(e.Item.DataItem, "context_column").ToString

            If TypeOf e.Item Is GridEditableItem And rgAttachment.MasterTableView.IsItemInserted = False Then
                Dim item As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rcbAttType As RadComboBox = TryCast(item.FindControl("rcbAttType"), RadComboBox)
            End If

            If e.Item.ItemIndex >= 0 Then
                Dim ibViewAttachment As ImageButton = TryCast(dataItem.FindControl("ibViewAttachment"), ImageButton)
                ibViewAttachment.OnClientClick = String.Format("return ibViewAttachment_OnClientClick('{0}','{1}')", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString(), e.Item.ItemIndex)
            End If

            If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                Dim cmdItem As GridCommandItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                ''  If hfShowAccumulator.Value <> "SHOW_ACCUM" Then
                '' hide add button and show edited field
                If rgAttachment.EditIndexes.Count > 0 Then
                    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                    lnkinsBtn.Text = "Edit Attachment: "
                    lnkinsBtn.OnClientClick = "return false"
                    lnkinsBtn.Style.Add("Cursor", "default")
                    DirectCast(cmdItem.FindControl("lnkAttachFilter"), LinkButton).Visible = False
                    DirectCast(cmdItem.FindControl("lnkAttClearFilter"), LinkButton).Visible = False
                    TryCast(dataItem("EditAttachCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("AttachmtDeleteColumn").Controls(0), ImageButton).Visible = False
                    ' hide add new record button and show add linkbutton.
                    'ElseIf e.Item.OwnerTableView.IsItemInserted Then
                    '    DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                    '    Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                    '    DirectCast(cmdItem.FindControl("lnkAttachFilter"), LinkButton).Visible = False
                    '    DirectCast(cmdItem.FindControl("lnkAttClearFilter"), LinkButton).Visible = False
                    '    lnkinsBtn.Text = "Attachment for " + WindowTitle.Value
                    '    lnkinsBtn.OnClientClick = "return false"
                    '    lnkinsBtn.Style.Add("Cursor", "default")
                End If
            End If

            If context_column <> "" Then
                If context_column <> hfCurrentContextAttchmtId.Value Or usr_mng_att.Value = "N" Then
                    TryCast(dataItem("EditAttachCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("AttachmtDeleteColumn").Controls(0), ImageButton).Visible = False
                ElseIf context_column = hfCurrentContextAttchmtId.Value And usr_mng_att.Value = "Y" And hfShowAccumulator.Value = "SHOW_ACCUM" Then
                    TryCast(dataItem("EditAttachCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("AttachmtDeleteColumn").Controls(0), ImageButton).Visible = False
                ElseIf context_column = hfCurrentContextAttchmtId.Value And usr_mng_att.Value = "Y" And Request("Context") <> "View" Then
                    rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").Visible = True
                    rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").Visible = True
                ElseIf context_column = hfCurrentContextAttchmtId.Value And usr_mng_att.Value = "Y" And Request("Context") = "View" Then
                    If hfShowAccumulator.Value = "SHOW_CUST" Then
                        rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").Visible = True
                        rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").Visible = True
                    End If
                End If
            End If


            If rgAttachment.EditIndexes.Count > 0 Or rgAttachment.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataItem("EditAttachCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("AttachmtDeleteColumn").Controls(0), ImageButton).Visible = False
                End If
            End If

        ElseIf TypeOf e.Item Is GridEditFormItem Then
            Dim editdataItem As GridEditFormItem = TryCast(e.Item, GridEditFormItem)
            Dim rcbAttType As RadComboBox = TryCast(editdataItem.FindControl("rcbAttType"), RadComboBox)
            Dim rtbAttTypeDesc As RadTextBox = TryCast(editdataItem.FindControl("rtbAttTypeDesc"), RadTextBox)
            Dim chkEditPortalViewFlag As CheckBox = TryCast(editdataItem.FindControl("chkEditPortalViewFlag"), CheckBox)
            Dim portal_view_flag As String = DataBinder.Eval(e.Item.DataItem, "portal_view_flag").ToString
            Dim ruAttachment As RadAsyncUpload = TryCast(editdataItem.FindControl("ruAttachment"), RadAsyncUpload)

            If chkEditPortalViewFlag IsNot Nothing Then
                chkEditPortalViewFlag.Checked = IIf(portal_view_flag = "Y", True, False)
            End If

            If rcbAttType IsNot Nothing Then
                TryCast(editdataItem.FindControl("rcbAttType"), RadComboBox).Focus()
                If rcbAttType.SelectedItem IsNot Nothing Then
                    rcbAttType.Focus()
                    If TryCast(rcbAttType.SelectedItem.FindControl("lblAttTypeDescItem"), Label) IsNot Nothing Then
                        rtbAttTypeDesc.Text = TryCast(rcbAttType.SelectedItem.FindControl("lblAttTypeDescItem"), Label).Text
                    End If
                End If
            End If

            If TryCast(editdataItem.FindControl("PerformInsert"), ImageButton) IsNot Nothing Then
                TryCast(editdataItem.FindControl("PerformInsert"), ImageButton).TabIndex = 554
                TryCast(editdataItem.FindControl("insCancel"), ImageButton).TabIndex = 555
                TryCast(editdataItem.FindControl("insCancel"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If
        ElseIf TypeOf e.Item Is GridCommandItem Then
            Dim cmdItem As GridCommandItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("InitInsertButton"), LinkButton)
                DirectCast(cmdItem.FindControl("lnkAttachFilter"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAttClearFilter"), LinkButton).Visible = False
                lnkinsBtn.Text = "Attachment for " + WindowTitle.Value
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If
        End If
    End Sub

    Protected Sub rgAttachment_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAttachment.ItemCommand
        Dim GrpId As String = ""
        Dim l_pln_id As String = ""
        Dim l_pty_id As String = ""
        Dim l_out_cor_id As String = ""
        Dim l_let_id As String = ""
        Dim l_clm_hdr_id As String = ""
        Dim l_rep_loc_id As String = ""
        Dim l_try_id As String = ""
        Dim l_grp_aso_txn_id As String = ""
        Dim l_comm_rec_hdr_id As String = ""
        Dim l_ref_rec_id As String = ""
        Dim l_port_other_link_id As String = ""
        Dim l_emp_pay_info_id As String = ""
        Dim l_client_pay_info_id As String = ""
        Dim l_comm_grp_id As String = ""
        Dim l_grp_comp_doc_id As String = ""
        Dim l_release_note_id As String = ""
        Dim l_pm_rec_id As String = ""
        Dim l_pm_inv_rec_id As String = ""
        Dim l_bac_men_id As String = ""
        Dim l_FileName As String = ""
        Dim l_Pm_AR_queue_txn_id As String = ""

        If e.CommandName = "RowClick" Then
            If EnableEDIButton.Value = "Y" Then
                rbEDIImage.Style.Add("display", "")
            End If
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Edit" Then
            hfShowAttFilter.Value = "NOFILTER"
            AttachClearFilter(rgAttachment)
            rgAttachment.MasterTableView.ClearSelectedItems()
            rgAttachment.MasterTableView.IsFilterItemExpanded = False
        End If

        If e.CommandName = "ShowFilter" Then
            rgAttachment.AllowFilteringByColumn = True
        ElseIf e.CommandName = "RemoveFilter" Then
            rgAttachment.AllowFilteringByColumn = False
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim att_id As String = ""
            Dim editItem As GridEditableItem = TryCast(e.Item, GridEditableItem)
            Dim lnkinsBtn As LinkButton = DirectCast(editItem.FindControl("InitInsertButton"), LinkButton)
            Dim rauAttachment As RadAsyncUpload = TryCast(editItem.FindControl("ruAttachment"), RadAsyncUpload)
            Dim rtbAttDesc As RadTextBox = TryCast(editItem.FindControl("rtbAttDesc"), RadTextBox)
            Dim rcbAttType As RadComboBox = TryCast(editItem.FindControl("rcbAttType"), RadComboBox)
            If e.CommandName = "PerformInsert" Then

            Else
                att_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_id").ToString
            End If

            If e.CommandName = "PerformInsert" Then
                Try
                    Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
                    If rauAttachment.UploadedFiles.Count > 0 Then
                        Dim fName As String = rauAttachment.UploadedFiles.Item(0).FileName
                        Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
                        For splchrindex = 0 To SplChr.Length - 1
                            fName = fName.Replace(SplChr(splchrindex), "_")
                        Next

                        Dim uploadAttachFile As UploadedFile = rauAttachment.UploadedFiles.Item(0)
                        l_FileName = strFilePath & fName
                        uploadAttachFile.SaveAs(l_FileName, True)

                        If hfCurrentContextAttchmtId.Value = "PTY_ID" Then
                            l_pty_id = hfPtyId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "GRP_ID" Then
                            GrpId = hfGrpId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "REP_LOC_ID" Then
                            l_rep_loc_id = hfReplocid.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "PLN_ID" Then
                            l_pln_id = hfPlnId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "TRY_ID" Then
                            l_try_id = hfTryId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "COMM_REC_HDR_ID" Then
                            l_comm_rec_hdr_id = hfComRecHdrId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "OUT_COR_ID" Then
                            l_out_cor_id = hfOutCorId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "LET_ID" Then
                            l_let_id = hfLetId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "CLM_HDR_ID" Then
                            l_clm_hdr_id = hfClmHdrId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "PORT_OTHER_LINK_ID" Then
                            l_port_other_link_id = hfPortOthrLnkId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "GRP_ASO_TXN_ID" Then
                            l_grp_aso_txn_id = hfGrpASOTxnId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "REF_REC_ID" Then
                            l_ref_rec_id = hfRefRecId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "EMP_PAY_INFO_ID" Then
                            l_emp_pay_info_id = hfEmpPayInfoId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "CLIENT_PAY_INFO_ID" Then
                            l_client_pay_info_id = hfClntPayInfoId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "COMM_GRP_ID" Then
                            l_comm_grp_id = hfCommgrpId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "GRP_COMP_DOC_ID" Then
                            l_grp_comp_doc_id = hfGrpComDocId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "PM_REC_ID" Then
                            l_pm_rec_id = hfPMRecId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "RELEASE_NOTE_ID" Then
                            l_release_note_id = hfReleaseNotId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "PM_INV_REC_ID" Then
                            l_pm_inv_rec_id = hfPmInvRecId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "BAC_MEN_ID" Then
                            l_bac_men_id = hfBacMenId.Value
                        ElseIf hfCurrentContextAttchmtId.Value = "PM_AR_QUEUE_TXN_ID" Then
                            l_Pm_AR_queue_txn_id = hfPmARQueueTxnId.Value
                        End If
                        AttachDocument(fName, rtbAttDesc.Text, rcbAttType.SelectedValue, GrpId, l_pln_id, l_pty_id, l_out_cor_id, l_let_id, l_clm_hdr_id, l_rep_loc_id, l_try_id, l_grp_aso_txn_id, l_comm_rec_hdr_id, l_ref_rec_id, l_port_other_link_id, l_emp_pay_info_id, l_client_pay_info_id, l_comm_grp_id, l_grp_comp_doc_id, l_release_note_id, l_pm_rec_id, l_pm_inv_rec_id, l_bac_men_id, l_Pm_AR_queue_txn_id)
                    Else
                        e.Canceled = True
                    End If

                Catch fntfx As FileNotFoundException
                    RadAjaxManager.GetCurrent(Me.Page).Alert("File has not attached")
                    e.Canceled = True
                Catch ex As Exception
                    e.Canceled = True
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
                End Try
            ElseIf e.CommandName = "Update" Then
                Dim rcbEditAttType As RadComboBox = TryCast(editItem.FindControl("rcbAttType"), RadComboBox)
                Dim rtbEditAttDesc As RadTextBox = TryCast(editItem.FindControl("rtbAttDesc"), RadTextBox)
                Dim chkEditPortalViewFlag As CheckBox = TryCast(editItem.FindControl("chkEditPortalViewFlag"), CheckBox)
                UpdateAttachment(att_id, rcbEditAttType.SelectedValue, rtbAttDesc.Text, IIf(chkEditPortalViewFlag.Checked = True, "Y", "N"))
            ElseIf e.CommandName = "Delete" Then
                RemoveAttachment(att_id)
            End If
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Or e.CommandName = "Cancel" Then
            rgAttachment.MasterTableView.IsFilterItemExpanded = False
        End If

        If e.CommandName = "Sort" Then
            If hfShowAttFilter.Value = "" Then
                rgAttachment.MasterTableView.IsFilterItemExpanded = False
            End If
        End If
        rwAttachment.VisibleOnPageLoad = True
    End Sub

    ''Function to add Attachment based on the context 
    Private Sub AttachDocument(ByVal p_file_name As String, ByVal p_desc As String, ByVal p_att_typ_id As String, ByVal GrpId As String, ByVal PlnId As String, ByVal PtyId As String, ByVal OutCorId As String, ByVal LetId As String, ByVal ClmHdrId As String, ByVal RepLocId As String, ByVal TryId As String, ByVal GrpASOTxnId As String, ByVal ComRecHdrId As String, ByVal RefRecId As String, ByVal PortOthrLnkId As String, ByVal EmpPayInfoId As String, ByVal ClntPayInfoId As String, ByVal CommgrpId As String, ByVal GrpComDocId As String, ByVal ReleaseNotId As String, ByVal PmRecId As String, ByVal PmInvRecId As String, ByVal bac_men_id As String, ByVal pm_ar_queue_txn_id As String)

        Try
            Attachcon.Open()
            cmd = New OracleCommand("att_pkg.import_attachment", Attachcon)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 60).Value = p_file_name
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = p_desc
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = p_att_typ_id
            cmd.Parameters.Add("P_PTY_ID", OracleType.Number, 10).Value = IIf(PtyId = "", DBNull.Value, PtyId)
            cmd.Parameters.Add("P_PLN_ID", OracleType.Number, 10).Value = IIf(PlnId = "", DBNull.Value, PlnId)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = IIf(GrpId = "", DBNull.Value, GrpId)
            cmd.Parameters.Add("P_OUT_COR_ID", OracleType.Number, 10).Value = IIf(OutCorId = "", DBNull.Value, OutCorId)
            cmd.Parameters.Add("P_LET_ID", OracleType.Number, 10).Value = IIf(LetId = "", DBNull.Value, LetId)
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = IIf(ClmHdrId = "", DBNull.Value, ClmHdrId)
            cmd.Parameters.Add("P_REP_LOC_ID", OracleType.Number, 10).Value = IIf(RepLocId = "", DBNull.Value, RepLocId)
            cmd.Parameters.Add("P_TRY_ID", OracleType.Number, 10).Value = IIf(TryId = "", DBNull.Value, TryId)
            cmd.Parameters.Add("P_GRP_ASO_TXN_ID", OracleType.Number, 10).Value = IIf(GrpASOTxnId = "", DBNull.Value, GrpASOTxnId)
            cmd.Parameters.Add("P_COMM_REC_HDR_ID", OracleType.Number, 10).Value = IIf(ComRecHdrId = "", DBNull.Value, ComRecHdrId)
            cmd.Parameters.Add("P_REF_REC_ID", OracleType.Number, 10).Value = IIf(RefRecId = "", DBNull.Value, RefRecId)
            cmd.Parameters.Add("P_PORT_OTHER_LINK_ID", OracleType.Number, 10).Value = IIf(PortOthrLnkId = "", DBNull.Value, PortOthrLnkId)
            cmd.Parameters.Add("P_EMP_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(EmpPayInfoId = "", DBNull.Value, EmpPayInfoId)
            cmd.Parameters.Add("P_CLIENT_PAY_INFO_ID", OracleType.Number, 10).Value = IIf(ClntPayInfoId = "", DBNull.Value, ClntPayInfoId)
            cmd.Parameters.Add("P_COMM_GRP_ID", OracleType.Number, 10).Value = IIf(CommgrpId = "", DBNull.Value, CommgrpId)
            cmd.Parameters.Add("P_GRP_COMP_DOC_ID", OracleType.Number, 10).Value = IIf(GrpComDocId = "", DBNull.Value, GrpComDocId)
            cmd.Parameters.Add("P_RELEASE_NOTE_ID", OracleType.Number, 10).Value = IIf(ReleaseNotId = "", DBNull.Value, ReleaseNotId)
            cmd.Parameters.Add("P_PM_REC_ID", OracleType.Number, 10).Value = IIf(PmRecId = "", DBNull.Value, PmRecId)
            cmd.Parameters.Add("P_PM_INV_REC_ID", OracleType.Number, 10).Value = IIf(PmInvRecId = "", DBNull.Value, PmInvRecId)
            cmd.Parameters.Add("P_BAC_MEN_ID", OracleType.Number, 10).Value = IIf(bac_men_id = "", DBNull.Value, bac_men_id)
            cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = IIf(pm_ar_queue_txn_id = "", DBNull.Value, pm_ar_queue_txn_id)
            cmd.ExecuteNonQuery()

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
            cmd.Dispose()
            Attachcon.Close()
        Finally
            cmd.Dispose()
            Attachcon.Close()
        End Try

    End Sub

    ''Code to update Attachment 
    Private Sub UpdateAttachment(ByVal p_att_id As String, ByVal p_att_typ_id As String, ByVal p_desc As String, ByVal p_portal_view_flag As String)

        Try
            Attachcon.Open()
            cmd = New OracleCommand("backstage_pkg.upd_backstage_attach", Attachcon)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = p_att_id
            cmd.Parameters.Add("P_ATT_TYP_ID", OracleType.Number, 10).Value = p_att_typ_id
            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 60).Value = p_desc
            cmd.Parameters.Add("P_PORTAL_VIEW_FLAG", OracleType.VarChar, 1).Value = p_portal_view_flag
            UpdateErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
            UpdateErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(UpdateErrMsg)
            cmd.ExecuteNonQuery()

            If UpdateErrMsg.Value = "SUCCESS" Then
                lblErrMsg.Text = ""
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in updating Attachment. Please contact Administrator.")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in updating Attachment. Please contact Administrator.")
            cmd.Dispose()
            Attachcon.Close()
        Finally
            cmd.Dispose()
            Attachcon.Close()
        End Try
    End Sub

    ''Function to delete Attachment 
    Private Sub RemoveAttachment(ByVal l_AttID As String)
        Try
            Attachcon.Open()
            cmd = New OracleCommand("att_pkg.delete_attachment", Attachcon)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 10).Value = l_AttID
            DeleteErrMsg = New OracleParameter("P_MESSAGE", OracleType.VarChar, 250)
            DeleteErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(DeleteErrMsg)
            cmd.ExecuteNonQuery()

            If DeleteErrMsg.Value <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in deleting Attachment. Please contact Administrator")
            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in deleting Attachment. Please contact Administrator.")
            cmd.Dispose()
            Attachcon.Close()
        Finally
            cmd.Dispose()
            Attachcon.Close()
        End Try

    End Sub

    ''Function to View Attachment 
    'Private Sub ViewAttachments(ByVal att_id As String)
    '    Dim _FileName As String
    '    Try
    '        'Open Database Connecton
    '        Attachcon.Open()
    '        'Call Oracle Store Procedure to retrieve attachments
    '        cmd = New OracleCommand("att_pkg.export_attachment", Attachcon)
    '        cmd.CommandType = Data.CommandType.StoredProcedure
    '        'Set the INPUT and OUTPUT Parameters
    '        cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
    '        Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.VarChar, 200)
    '        Report_file_name.Direction = Data.ParameterDirection.Output
    '        cmd.Parameters.Add(Report_file_name)
    '        cmd.ExecuteNonQuery()
    '    Catch ex As Exception
    '        RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in viewing details. Please contact administrator")
    '        _FileName = Server.MapPath("EmptyFile.txt")
    '    Finally
    '        cmd.Dispose()
    '        'Close database connections
    '        Attachcon.Close()
    '    End Try

    '    If File.Exists(strFilePath & Report_file_name.Value) Then
    '        _FileName = Report_file_name.Value
    '    Else
    '        _FileName = Server.MapPath("EmptyFile.txt")
    '    End If
    '    Response.Clear()
    '    Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
    '    If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
    '        Response.ContentType = "application/pdf"
    '    Else
    '        Response.ContentType = "application/octet-stream"
    '    End If

    '    If File.Exists(strFilePath & Report_file_name.Value) Then
    '        Response.TransmitFile(strFilePath & Report_file_name.Value)
    '    End If
    '    Response.End()
    'End Sub

    Protected Sub btnEDIImage_Click(sender As Object, e As System.EventArgs) Handles btnEDIImage.Click
        'If hfClmHdrId.Value <> "" Then
        '    Dim pMessage, pFileName As New OracleParameter
        '    Dim l_FileName As String = ""
        '    Try
        '        Dim sQuery As String = " DECLARE " & _
        '                                    " 	l_orig_clm_hdr_id	NUMBER 	:= NULL ; " & _
        '                                    " 	l_frm_type 	VARCHAR2 (10) ;  " & _
        '                                    " 	l_report_name 	VARCHAR2 (60) ; " & _
        '                                    " 	l_edi_clm_hdr_id	NUMBER ; " & _
        '                                " BEGIN " & _
        '                                    " 	/* Check if the Claim EDI Source for the CLM_HDR_ID */ " & _
        '                                    " 	IF clm_pkg.get_clm_edi_source(:P_CLM_HDR_ID) IS NOT NULL THEN " & _
        '                                    " 		l_edi_clm_hdr_id := :P_CLM_HDR_ID ; " & _
        '                                    " 	END IF ; " & _
        '                                    " 	/* Check it is an Adjustment */ " & _
        '                                    " 	SELECT  " & _
        '                                    " 		clm_hdr_id  " & _
        '                                    " 	INTO  " & _
        '                                    " 		l_orig_clm_hdr_id " & _
        '                                    " 	FROM  " & _
        '                                    " 		claim_hdrs  " & _
        '                                    " 	WHERE  " & _
        '                                    " 		orig_clm_hdr_id IS NULL " & _
        '                                    " 	CONNECT BY PRIOR  " & _
        '                                    " 		orig_clm_hdr_id = clm_hdr_id " & _
        '                                    " 	START WITH  " & _
        '                                    " 		clm_hdr_id = :P_CLM_HDR_ID ; " & _
        '                                    " 	IF clm_pkg.get_clm_edi_source(l_orig_clm_hdr_id) IS NOT NULL THEN " & _
        '                                    " 		l_edi_clm_hdr_id := l_orig_clm_hdr_id ; " & _
        '                                    " 	END IF ; " & _
        '                                    "  " & _
        '                                    "  BEGIN " & _
        '                                        " 		SELECT " & _
        '                                        " 			repr_clm_hdr_id " & _
        '                                        " 		INTO " & _
        '                                        " 			l_orig_clm_hdr_id " & _
        '                                        " 		FROM " & _
        '                                        " 			claim_hdrs " & _
        '                                        " 		WHERE " & _
        '                                        " 			clm_hdr_id = :P_CLM_HDR_ID; " & _
        '                                        " 	EXCEPTION " & _
        '                                        " 		WHEN NO_DATA_FOUND THEN " & _
        '                                        " 			l_orig_clm_hdr_id := NULL; " & _
        '                                    " 	END; " & _
        '                                    "  " & _
        '                                    " 	IF l_orig_clm_hdr_id IS NOT NULL THEN " & _
        '                                    " 		IF clm_pkg.get_clm_edi_source(l_orig_clm_hdr_id) IS NOT NULL THEN " & _
        '                                    " 			l_edi_clm_hdr_id := l_orig_clm_hdr_id ; " & _
        '                                    " 		END IF ; " & _
        '                                    " 	END IF ; " & _
        '                                    "  " & _
        '                                    " 	BEGIN " & _
        '                                        " 		:P_FILE_NAME := NULL ; " & _
        '                                        " 		/* Get the Form type code */ " & _
        '                                        " 		 SELECT   " & _
        '                                        " 			frm_typ_code   " & _
        '                                        " 		INTO   " & _
        '                                        " 			l_frm_type   " & _
        '                                        " 		FROM   " & _
        '                                        " 			claim_hdrs ch   " & _
        '                                        " 			, claim_form_types cft   " & _
        '                                        " 		WHERE   " & _
        '                                        " 			ch.clm_hdr_id = l_edi_clm_hdr_id  " & _
        '                                        " 			AND cft.frm_typ_id = ch.frm_typ_id ;   " & _
        '                                        " 		/*-- Determine report name */   " & _
        '                                        " 		IF l_frm_type = 'UB92' THEN   " & _
        '                                        " 			l_report_name := 'edi_ub92_clm.rdf' ;   " & _
        '                                        " 		ELSIF l_frm_type = 'HCFA' THEN   " & _
        '                                        " 			l_report_name := 'edi_hcfa_clm.rdf' ;   " & _
        '                                        " 		ELSIF l_frm_type = 'DENTAL' THEN   " & _
        '                                        " 			l_report_name := 'edi_dent_clm.rdf' ;   " & _
        '                                        " 		END IF ;   " & _
        '                                        " 		/*-- Call report*/   " & _
        '                                        " 		sch_rep_pkg.run_report( " & _
        '                                        " 			l_report_name " & _
        '                                        " 			, 'FILE' " & _
        '                                        " 			, 'PDF' " & _
        '                                        " 			, ecs_pkg.get_blob_dir('FILE')    " & _
        '                                        " 	                             	|| l_edi_clm_hdr_id     " & _
        '                                        " 	                             	|| '.pdf', '+P_CLM_HDR_ID='   " & _
        '                                        " 	                             	|| :P_CLM_HDR_ID " & _
        '                                        " 			) ;   " & _
        '                                        " 		:P_FILE_NAME := l_edi_clm_hdr_id  ;   " & _
        '                                        " 		:P_MESSAGE := 'SUCCESS' ; " & _
        '                                        " 	EXCEPTION " & _
        '                                        " 		WHEN OTHERS THEN " & _
        '                                        " 			:P_MESSAGE := 'Problem in generating report - ' || SQLERRM ; " & _
        '                                    " 	END ; " & _
        '                                " EXCEPTION " & _
        '                                    " 	WHEN OTHERS THEN " & _
        '                                    " 		:P_MESSAGE := 'Problem in getting Claim Source - ' || SQLERRM ; " & _
        '                                " END ; "
        '        Attachcon.Open()
        '        cmd = New OracleCommand(sQuery, Attachcon)
        '        cmd.CommandType = Data.CommandType.Text
        '        cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 50).Value = hfClmHdrId.Value

        '        pMessage = New OracleParameter("P_MESSAGE", OracleType.VarChar, 600)
        '        pMessage.Direction = ParameterDirection.Output
        '        cmd.Parameters.Add(pMessage)

        '        pFileName = New OracleParameter("P_FILE_NAME", OracleType.VarChar, 600)
        '        pFileName.Direction = ParameterDirection.Output
        '        cmd.Parameters.Add(pFileName)
        '        cmd.ExecuteNonQuery()
        '        Attachcon.Close()
        '        cmd.Dispose()

        '        If pMessage.Value.ToString() = "SUCCESS" Then
        '            l_FileName = pFileName.Value.ToString()
        '        Else
        '            RadAjaxManager.GetCurrent(Me.Page).Alert(pMessage.Value.ToString.Replace("""", "'"))
        '        End If

        '    Catch ex As Exception
        '        If ex.Message IsNot Nothing Then
        '            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        '        Else
        '            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
        '        End If
        '    Finally
        '        cmd.Dispose()
        '        Attachcon.Close()
        '    End Try

        If hfFileName.Value <> "" Then
            Dim objwsBackstage As New wsBackStage()
            objwsBackstage.ShowBlobDirFile(hfFileName.Value)
        End If
        'End If
        'Dim ReportName As String = ""
        'Dim ClaimFormType As String = ""
        'Dim EDIClmImage As String = ""
        'Dim EDIAdjImage As String = ""
        'Dim ParameterList As String = "+P_CLM_HDR_ID="
        'Dim EDIADjClmHdrId As String = ""
        'Dim EDIReprocessClmHdrId As String = ""
        'Dim EdiClmQry As String

        'If hfClmHdrId.Value <> "" Then
        '    Try
        '        'Open Database Connecton
        '        Attachcon.Open()
        '        'Call Oracle Store Procedure to retrieve frm_typ_code
        '        Dim RptNameQry As String = "SELECT " & _
        '                                           " cft.frm_typ_code " & _
        '                                   " FROM  " & _
        '                                           " claim_hdrs ch " & _
        '                                           " JOIN claim_form_types cft ON cft.frm_typ_id = ch.frm_typ_id " & _
        '                                   " WHERE " & _
        '                                           " clm_hdr_id =" & hfClmHdrId.Value & ""

        '        cmd = New OracleCommand(RptNameQry, Attachcon)
        '        ClaimFormType = cmd.ExecuteScalar
        '        If ClaimFormType = "UB92" Then
        '            ReportName = "edi_ub92_clm"
        '        ElseIf ClaimFormType = "DENTAL" Then
        '            ReportName = "edi_dental_clm"
        '        ElseIf ClaimFormType = "HCFA" Then
        '            ReportName = "edi_hcfa_clm"
        '        End If


        '        EDIClmImage = GetClaimEDISource(hfClmHdrId.Value)

        '        If EDIClmImage = "" Then
        '            Dim EdiAdjClmQry As String = "SELECT clm_pkg.clm_is_adjustment( " & hfClmHdrId.Value & ") from dual "
        '            cmd = New OracleCommand(EdiAdjClmQry, Attachcon)
        '            EDIAdjImage = cmd.ExecuteScalar

        '            If EDIAdjImage = "TRUE" Then
        '                Dim EdiAdjClmHdrIdQry As String = "SELECT " & _
        '                                                          " clm_hdr_id " & _
        '                                                  " FROM  " & _
        '                                                          " claim_hdrs  " & _
        '                                                " WHERE " & _
        '                                                          " orig_clm_hdr_id IS NULL " & _
        '                                      " CONNECT BY PRIOR  " & _
        '                                                          " orig_clm_hdr_id = clm_hdr_id " & _
        '                                                   "START WITH clm_hdr_id = " & hfClmHdrId.Value
        '                cmd = New OracleCommand(EdiAdjClmHdrIdQry, Attachcon)
        '                EDIADjClmHdrId = cmd.ExecuteScalar
        '                EDIClmImage = GetClaimEDISource(EDIADjClmHdrId)
        '                If EDIClmImage <> "" Then
        '                    Report.RunReport(ReportName, "PDF", ParameterList + EDIADjClmHdrId)
        '                End If
        '            Else
        '                Dim EdiReprocClmHdrIdQry As String = "SELECT " & _
        '                                                         " repr_clm_hdr_id " & _
        '                                                 " FROM  " & _
        '                                                         " claim_hdrs  " & _
        '                                               " WHERE " & _
        '                                                         " clm_hdr_id = " & hfClmHdrId.Value
        '                cmd = New OracleCommand(EdiReprocClmHdrIdQry, Attachcon)
        '                EDIReprocessClmHdrId = cmd.ExecuteScalar
        '                EDIClmImage = GetClaimEDISource(EDIReprocessClmHdrId)
        '                If EDIClmImage <> "" Then
        '                    Report.RunReport(ReportName, "PDF", ParameterList + EDIADjClmHdrId)
        '                End If
        '            End If
        '        Else
        '            Report.RunReport(ReportName, "PDF", ParameterList + hfClmHdrId.Value)
        '        End If

        '    Catch ex As Exception
        '        RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in retreiving EDI Image. Please contact Administrator.")
        '        Attachcon.Close()
        '        cmd.Dispose()
        '    Finally
        '        Attachcon.Close()
        '        cmd.Dispose()
        '    End Try

        'End If
    End Sub

    'Public Function GetClaimEDISource(ByVal ClmHdrId As String) As String
    '    Dim EDIIMageExists As String = ""
    '    Dim EdiClmQry As String
    '    Try
    '        ClmAttachCon.Open()
    '        EdiClmQry = "SELECT clm_pkg.get_clm_edi_source( " & ClmHdrId & ") from dual "
    '        cmd = New OracleCommand(EdiClmQry, Attachcon)
    '        EDIIMageExists = cmd.ExecuteScalar.ToString
    '    Catch ex As Exception
    '        RadAjaxManager.GetCurrent(Me.Page).Alert("Problem in retreiving EDI Image. Please contact Administrator.")
    '    Finally
    '        ClmAttachCon.Close()
    '        cmd.Dispose()

    '    End Try
    '    Return EDIIMageExists
    'End Function

    Protected Sub btnViewAttach_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnViewAttach.Click
        'ViewAttachments(hfViewAttId.Value)
        Report.ShowBlobDirFile(hfViewAttId.Value)
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        rgAttachment.MasterTableView.Columns(0).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachment.MasterTableView.Columns(1).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachment.MasterTableView.Columns(2).CurrentFilterFunction = GridKnownFunction.EqualTo
        rgAttachment.MasterTableView.Columns(4).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachment.MasterTableView.Columns(6).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachment.MasterTableView.Columns(7).CurrentFilterFunction = GridKnownFunction.StartsWith
        rgAttachment.MasterTableView.CurrentPageIndex = 0
        rgAttachment.MasterTableView.PageSize = "10"
        rgAttachment.MasterTableView.FilterExpression = ""
        AttachClearFilter(rgAttachment)

    End Sub

    Protected Sub rgAttachment_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAttachment.PreRender
        If rgAttachment.MasterTableView.Items.Count <> 0 And rgAttachment.MasterTableView.IsItemInserted <> True Then
            If rgAttachment.SelectedIndexes.Count = 0 Then
                rgAttachment.SelectedIndexes.Add(0)
                rgAttachment.MasterTableView.Items(0).Selected = True
            End If
        End If

        If hfShowAttFilter.Value = "YES" Then
            rgAttachment.AllowFilteringByColumn = True
            If rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachFilter"), LinkButton).Visible = False
                TryCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHideFltr"), LinkButton).Visible = True
            End If

        ElseIf hfShowAttFilter.Value = "NOFILTER" Then
            If rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachFilter"), LinkButton).Visible = False
            End If

        Else
            If rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
                TryCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkAttachFilter"), LinkButton).Visible = False
                TryCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkHideFltr"), LinkButton).Visible = False
            End If
            '' rgAttachment.AllowFilteringByColumn = False
        End If

    End Sub

    Protected Sub AttachClearFilter(ByVal filtergrid As RadGrid)
        For Each AttachCol As GridColumn In filtergrid.MasterTableView.Columns
            If TypeOf AttachCol Is GridBoundColumn Then
                Dim AttachClmn As GridBoundColumn = TryCast(AttachCol, GridBoundColumn)
                AttachClmn.AndCurrentFilterValue = String.Empty
            End If
        Next
    End Sub

    Protected Sub lnkAttachFilter_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lnkAttachFilter As LinkButton = TryCast(sender, LinkButton)
        rgAttachment.AllowFilteringByColumn = True
        Dim lnkHideFltr As LinkButton = TryCast(lnkAttachFilter.NamingContainer.FindControl("lnkHideFltr"), LinkButton)
        lnkHideFltr.Visible = True
        hfShowAttFilter.Value = "YES"
        rgAttachment.Rebind()
        rwAttachment.VisibleOnPageLoad = True
    End Sub

    Protected Sub lnkHideFltr_Click(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim lnkHideFltr As LinkButton = TryCast(sender, LinkButton)
        rgAttachment.AllowFilteringByColumn = False
        Dim lnkAttachFilter As LinkButton = TryCast(lnkHideFltr.NamingContainer.FindControl("lnkAttachFilter"), LinkButton)
        lnkAttachFilter.Visible = True
        lnkHideFltr.Visible = False
        hfShowAttFilter.Value = "NO"
        rgAttachment.Rebind()
        rwAttachment.VisibleOnPageLoad = True
    End Sub


End Class
