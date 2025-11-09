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
''        hfWfTaskTxnDtlId
''        hfPMRecId                     -  To add and retrieve PM Receipt Attachments
''        hfPMInvRecId                  -  To add and retrieve Invoice Receipt Attachments
''        hfPmARQueueTxnId              -  To add and retrieve AR Attachments
''        hfPmAdsPreAuthQueTxnId        -  To add and retrieve InjuryPreAuth Attachments
''        hfPmAdsPreAuthCallRespId
''        hfShowHierarchy 
''        hfAttWndTitle                 -  To Set Window Title
''        hfPmAdhocInvHdrId             -  To add and retrieve Generate Invoice Attachments
''        hfPmReprRecpId                -  To add and retrieve Repricing Inovice Receipts Attachments
''        hfPmAdhRecId                  -  To add and retrieve Receipt Batches Attachments
''        hfACHAgrID                    -  To add and retrieve ACH Agreements 
'================================================================================================
'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' SetUpPlans.aspx                  SetUpPlans             Dhamu,Balkis,Shahithya  
'' SetupGroups.aspx                 Setup Groups           Anandhi
'' Enroll.aspx                      Enrollment             Kavi,Anandhi,Siddharth
'' Receipts.aspx                    PM/Receipts            VijayaLakshmi
'' OpenUnpostReceipts.aspx          PM/Open Unpost Receipts Balkis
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
''  Anandhi                                     Added Show Filter and Hide Filter functionality and rowselect while clicking View Button
'' , Kavi                                       Added hfPmARQueueTxnId Hidden Field for Adding AR Attachments
''  Anandhi              28-Apr-2016            To fix filter issue and restrict user to close the screen while adding and editing the attachments 
''  Siddharth            16-Jun-2016            Changed the functionality to client side.
''  Siddharth            21-Jun-2016            Restrict the rbAttachSave_OnClientLoad javascript.It's run only in Enrollment.aspx
''  Siddharth            16-Jun-2016            Changed the Edit script
''  Siddharth            01-Jul-2016            Removed the hfShowAccumulator hiddenfield in rwAttachment_OnClientClose event in javascript.
''  Santhi               14-Sep-2016            Added ToolTip for Add Attachment change the condition for showing Group, Plan , Party
''
'' Saravanan             23-Sep-2016            Changed Group validation instead of empty to null in GetAttachSuccess() 
'' Balkis                03-Oct-2016            Added new hidden field hfAttWndTitle - To set window title.
'' Sridevi               03-Nov-2016            Added hfShowAccumulator = 'SHOW_ACCUM'  condition for AR Attachments as in ucAttachment.ascx
'' Vijayalakshmi         12-Dec-2016            Added Loading panel for View Attachment and EDI claim and show EDI button no record in grid
''                                              Added condition while Updating record
'' Malathy               15-Feb-2017            Changed rad window and rad grid columns size and removed frozen column
'' Kavitha               04-Sep-2018            Added hfWfTaskTxnDtlId Hidden Field for Adding Onboarding Attachments
'' Anuranjana            08-Oct-2018            Added hfResponseId Hidden field .
''
'' Rajaganapathy P       18-Feb-2019            Added hfPmAdsPreAuthQueTxnId Hidden Field for Adding InjuryPreAuth Attachments
''
'' Yohapriyadharshni S   20-Jun-2019            Added hfPmAdhocInvHdrId Hidden Field for Adding Attachments
''
''Muralidharan N         12-Jul-2019            Fixed Enter Key Issue in rcbAttType.
''
'' K. Jusmitha           15-Jul-2019            Removed KeyCode 13 in rcbAttType_OnClientKeyPressing.
''
'' K. Jusmitha           16-Jul-2019            Added Keycode 13 in rcbAttType_OnClientKeyPressing.
''
'' S.Sathish Kumar       23-Sep-2019            Added hfPmReprRecpId for repricing invoices.
''
'' Uma Maheswari K       25-Sep-2019            Added hfPmAdhRecId for adhoc invoives.
''
'' Pavithra D            10-Dec-2019            Attachment changes based on latest response type
''
'' S.Sathish Kumar,      14-Sep-2020            Added Trdx Report Calling in GetAttachmentEDIImage().
'' Sharan M.R
''
'' R. Nandini            28-Oct-2022            Added new label Bank, Provider in rwAttachment and hfACHAgrID hiddenfield, made changes in rbAttachSave_Click()
''                                              & AttachDocument() for ACH Agreements. 
''====================================================================================================================================================== 
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Configuration

Partial Class Tools_ucClientAttachments
    Inherits System.Web.UI.UserControl
    Dim Attachcon As New OracleConnection
    Dim ClmAttachCon As New OracleConnection
    Dim cmd As New OracleCommand
    Dim strFilePath As String
    Dim l_ConnStr As New ConnString
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        lblErrMsg.Text = ""
        Attachcon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        ClmAttachCon.ConnectionString = l_ConnStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        strFilePath = Session("blob_dir")
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
    End Sub

    Private Sub AttachDocument(ByVal p_file_name As String, ByVal p_desc As String, ByVal p_att_typ_id As String, ByVal GrpId As String, ByVal PlnId As String, ByVal PtyId As String, ByVal OutCorId As String, ByVal LetId As String, ByVal ClmHdrId As String, ByVal RepLocId As String, ByVal TryId As String, ByVal GrpASOTxnId As String, ByVal ComRecHdrId As String, ByVal RefRecId As String, ByVal PortOthrLnkId As String, ByVal EmpPayInfoId As String, ByVal ClntPayInfoId As String, ByVal CommgrpId As String, ByVal GrpComDocId As String, ByVal ReleaseNotId As String, ByVal PmRecId As String, ByVal PmInvRecId As String, ByVal bac_men_id As String, ByVal pm_ar_queue_txn_id As String, ByVal WfTaskTxnDtlId As String, ByVal wf_resp_id As String, ByVal AdsPreAuthCallRespId As String, ByVal PmAdhocInvHdrId As String, ByVal PmReprRecpId As String, ByVal PmAdhRecId As String, ByVal achAgrID As String)
        Dim ReturnAttach As String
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
            cmd.Parameters.Add("P_WF_TASK_TXN_DTL_ID", OracleType.Number, 10).Value = IIf(WfTaskTxnDtlId = "", DBNull.Value, WfTaskTxnDtlId)
            cmd.Parameters.Add("P_WF_RESP_ID", OracleType.Number, 10).Value = IIf(wf_resp_id = "", DBNull.Value, wf_resp_id)
            cmd.Parameters.Add("P_ADS_PRE_AUTH_CALL_RESP_ID", OracleType.Number, 10).Value = IIf(AdsPreAuthCallRespId = "", DBNull.Value, AdsPreAuthCallRespId)
            cmd.Parameters.Add("P_ADH_INV_HDR_ID", OracleType.Number, 10).Value = IIf(PmAdhocInvHdrId = "", DBNull.Value, PmAdhocInvHdrId)
            cmd.Parameters.Add("P_REPR_RECP_ID", OracleType.Number, 10).Value = IIf(PmReprRecpId = "", DBNull.Value, PmReprRecpId)
            cmd.Parameters.Add("P_ADH_REC_ID", OracleType.Number, 10).Value = IIf(PmAdhRecId = "", DBNull.Value, PmAdhRecId)
            cmd.Parameters.Add("P_ACH_AGR_ID", OracleType.Number, 10).Value = IIf(achAgrID = "", DBNull.Value, achAgrID)


            cmd.ExecuteNonQuery()
            ReturnAttach = "SUCCESS"

            If ReturnAttach = "SUCCESS" Then
                tblAttachmtDetails.Style.Add("Visibility", "none")
                tblAttachmtDtl.Style.Add("Visibility", "")
                hfBind.Value = "YES"

            End If
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString.Replace("""", "'"))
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
    '    Dim Report_file_name As New OracleParameter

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
        '' ViewAttachments(hfViewAttId.Value)
        Report.ShowBlobDirFile(hfViewAttId.Value)
    End Sub

    Protected Sub btnEDI_Click(sender As Object, e As System.EventArgs) Handles btnEDI.Click

        If hfFileName.Value <> "" Then
            Dim objwsBackstage As New wsBackStage()
            objwsBackstage.ShowBlobDirFile(hfFileName.Value)
        End If

        'Dim ReportName As String = ""
        'Dim ClaimFormType As String = ""
        'Dim EDIClmImage As String = ""
        'Dim EDIAdjImage As String = ""
        'Dim ParameterList As String = "+P_CLM_HDR_ID="
        'Dim EDIADjClmHdrId As String = ""
        'Dim EDIReprocessClmHdrId As String = ""

        'If hfClmHdrId.Value <> "" Then
        '    Try
        '        'Open Database Connecton
        '        Attachcon.Open()
        '        'Call Oracle Store Procedure to retrieve frm_typ_code
        '        Dim RptNameQry As String = "SELECT " & _
        '                                           " cft.frm_typ_code " & _
        '                                   " FROM  " & _
        '                                           " claim_hdrs ch " & _
        '                                           " JOIN claim_form_types cft ON (cft.frm_typ_id = ch.frm_typ_id) " & _
        '                                   " WHERE " & _
        '                                           " clm_hdr_id =" & hfClmHdrId.Value & ""

        '        cmd = New OracleCommand(RptNameQry, Attachcon)
        '        ClaimFormType = cmd.ExecuteScalar
        '        If ClaimFormType = "UB92" Then
        '            ReportName = "edi_ub92_clm"
        '        ElseIf ClaimFormType = "DENTAL" Then
        '            ReportName = "edi_dent_clm"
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
        '        RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
        '        Attachcon.Close()
        '        cmd.Dispose()
        '    Finally
        '        Attachcon.Close()
        '        cmd.Dispose()
        '    End Try

        'End If
        'Response.End()
    End Sub

    Protected Sub rbAttachSave_Click(sender As Object, e As System.EventArgs) Handles rbAttachSave.Click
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
        Dim l_wf_task_txn_dtl_id As String = ""
        Dim l_wf_resp_id As String = ""
        Dim l_ads_pre_auth_call_resp_id As String = ""
        Dim l_adh_inv_hdr_id As String = ""
        Dim l_repr_recp_id As String = ""
        Dim l_adh_rec_id As String = ""
        Dim l_ach_agr_id As String = ""
        Try
            Dim nRandom As Random = New Random(DateTime.Now.Millisecond)
            If ruAttachment.UploadedFiles.Count > 0 Then
                Dim fName As String = ruAttachment.UploadedFiles.Item(0).FileName
                Dim SplChr() As String = {"%", "^", "&", "*", "(", ")", "!", "~", "`", "/", ",", ":", "-", "+", " ", ";", "?", "[", "]", "|", ">", "<", "#"}
                For splchrindex = 0 To SplChr.Length - 1
                    fName = fName.Replace(SplChr(splchrindex), "_")
                Next

                Dim uploadAttachFile As UploadedFile = ruAttachment.UploadedFiles.Item(0)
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
                ElseIf hfCurrentContextAttchmtId.Value = "WF_TASK_TXN_DTL_ID" Then
                    l_wf_task_txn_dtl_id = hfWfTaskTxnDtlId.Value
                ElseIf hfCurrentContextAttchmtId.Value = "WF_RESP_ID" Then
                    l_wf_resp_id = hfWfRespId.Value
                ElseIf hfCurrentContextAttchmtId.Value = "ADS_PRE_AUTH_CALL_RESP_ID" Then
                    l_ads_pre_auth_call_resp_id = hfPmAdsPreAuthCallRespId.Value
                ElseIf hfCurrentContextAttchmtId.Value = "ADH_INV_HDR_ID" Then
                    l_adh_inv_hdr_id = hfPmAdhocInvHdrId.Value
                ElseIf hfCurrentContextAttchmtId.Value = "REPR_RECP_ID" Then
                    l_repr_recp_id = hfPmReprRecpId.Value
                ElseIf hfCurrentContextAttchmtId.Value = "ADH_REC_ID" Then
                    l_adh_rec_id = hfPmAdhRecId.Value
                ElseIf hfCurrentContextAttchmtId.Value = "BNK_ACC_ID" Then
                    l_ach_agr_id = hfACHAgrID.Value
                ElseIf hfCurrentContextAttchmtId.Value = "IRS_PAYEE_ID" Then
                    l_ach_agr_id = hfACHAgrID.Value
                End If
                AttachDocument(fName, rtbAttDesc.Text.ToUpper, rcbAttType.SelectedValue, GrpId, l_pln_id, l_pty_id, l_out_cor_id, l_let_id, l_clm_hdr_id, l_rep_loc_id, l_try_id, l_grp_aso_txn_id, l_comm_rec_hdr_id, l_ref_rec_id, l_port_other_link_id, l_emp_pay_info_id, l_client_pay_info_id, l_comm_grp_id, l_grp_comp_doc_id, l_release_note_id, l_pm_rec_id, l_pm_inv_rec_id, l_bac_men_id, l_Pm_AR_queue_txn_id, l_wf_task_txn_dtl_id, l_wf_resp_id, l_ads_pre_auth_call_resp_id, l_adh_inv_hdr_id, l_repr_recp_id, l_adh_rec_id, l_ach_agr_id)
            End If
        Catch fntfx As FileNotFoundException
            RadAjaxManager.GetCurrent(Me.Page).Alert("File has not attached")
        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.ToString)
        End Try
    End Sub
End Class
