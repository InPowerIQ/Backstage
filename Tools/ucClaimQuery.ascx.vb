'=====================================================================================
'' Purpose : Claim Query
'=====================================================================================
'' Following Parameter value should be assigned in calling programs :
''
''Parameters:
''        hfPatientPtyId        -  To show the claims for the patients      
''        hfPWhere              -  To show the claims query 

'' This user control is being called from the following pages :
''
'' Page Name                        Menu Name              Created By
'' ----------------------------------------------------------------------------------------
'' Enrollment.aspx                      Enrollment              Prasanna, Kavi kumar , Balkis , karthik
''
'' UnpaidClaimsStatusSummary.aspx       Claims                  Ram Sekar
''
'' ClaimsEntry.aspx                     Claims                  Saravanan, Vijayalakshmi, Malathy
''

'' Modification History :
''   Who                    When                    What  
'' ----------              -----------             -------
'' Malathy                  16-Jul-2015             Initial
''
'' Malathy                  11-May-2016          changed dos from column to datetime  column
'' 
'' Malathy                  10-Jun-2016          Changes made on Pwhere for calling this page from unpaid claim status summary page
''
'' Malathy                  05-Jul-2016          Changes Made for ucAccumulator Query
''
'' Malathy                  16-Aug-2016         Muliple filter option added
''
'' Malathy                  17-Aug-2016         Year filter fixed in dos from and dos to column
''
'' Malathy                  26-Aug-2016         Fixed reprocessed claim ref return too many rows problem
''
'' Malathy                  06-Sep-2016         Fixed attachment problem
''
'' Malathy                  12-Sep-2016         Calling from audit screen DOS From Parameter removed. Date formatted for DOS From and DOS To filter
''
'' Vijayalakshmi            09-Dec-2016         Added KeepInScreenBounds="true" in radwindow rwAccumulator.
''
'' M.Ushanandhini           09-Dec-2016         To add Ajax Loading Panel for Report Generation
''
'' Vijayalakshmi            12-Dec-2016         ucAttachment changed to ucClientAttachment.
''
'' Malathy                  26-Dec-2016         Call RefreshGrid function from BackstageMDI
''
'' Malathy                  02-Jan-2017         Fixed creating duplicate Claims Entry window when click edit Button
''
'' Vijayalakshmi            11-Jan-2017         ucNotes changed to ucClientNotes
''
''Vijayalakshmi             14-Feb-2017         Removed hfAttachment in RefreshGrid()
''
'' Malathy S                13-Mar-2017         Changed Grid Created funnction
''
'' Malathy S                28-Mar-2017         Download the claim image while open the claims entry page
''
'' Malathy S                31-Mar-2017         Clear the selected Items before binding the claims query grid. And reset the SameRowSelected variable
''
'' Malathy S                17-Apr-2017         Trim the spaces while filtering
''
'' Malathy                  11-May-2017         Changed Grid Created funnction

'' Vikehthasri N.R          25-Jul-2017         Spelling mistake (Reconcilation changed as Reconciliation)
''
'' Poorna K                 23-Mar-2018         Fixed the issue on tab event in filter for frozen grid(rgClaimHdrs).
''
'' Malathy                  23-Aug-2018         Show attachment for all users. Allow users to modify attachment who has 'ECS_ATTACH_MANAGEMENT_CLAIM' role.
''
'' Malathy                  06-Jun-2019         Added new colour for MEDVIV plan 
''
'' Nandhini A               01-Jul-2019         Added new column Payment BatchId in rgCheckDetails
''
'' Nandhini A               03-Sep-2019         Added new column Payment BatchId in rgRefundReq
''
'' Kavitha N                09-Sep-2019         Added new column Injury Id in rgClaimDetails.
'' 
'' Divya S.R                20-Sep-2019         To add export button in rgClaimHdrs
''
'' Divya S.R                04-Oct-2019         To add amount_paid column in Export To Excel Option (rbHiddenExportExcel_Click) and
'', Keerthana D                                 To fix Filter issue for DOS column
''
'' Sahimeenal K             09-Dec-2019         Implemented the MemberId in  rgClaimHdrs grid
''
'' ArunPrasad               05-Mar-2020         Added Dx Codes tab in Claims Query screen.
''
'' ArunPrasad               13-Mar-2020         Added description for HCFA, SUPER, MEDVIV forms in Dx Codes tab.
''
'' ArunPrasad               16-Mar-2020         Added DX Description for UB92 form in Dx Codes tab.
''
'' Sahimeenal K             17-Mar-2020         To fix the loading panel issue for History icon.
''
'' Sahimeenal K             01-May-2020         To add the Remark Code Column in rgClaimDetails
''
'' Sahimeenal K             06-May-2020         Made the alignment changes for total,charge and payment in Claim Details tab.
''
'' Anusha S                 06-May-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(eob_trial)
''
'' Naveen kumar S           22-Jun-2020         Added a new function RunReportsSuccess() and RunReportsfailure() to hide the Ajax loading panel while print rmiLetter and check reports
''
'' Sathish Kumar S          14-Sep-2020         Added Trdx Report Calling in GetClaimImage().
''
'' Anusha S                 23-Jul-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(rmi_letter)
''
''Karthick R M              01-Dec-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(rpt_ref_req_new)
''
''Sruthi V                  09-Nov-2020           Changed Report calling path via ReportsWS webservice.
''
'' Rekha M                   20-Nov-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(eob_estimate)
'' , Karthick R M                                Removed trdxparamlist variable and added Param variable for trdx report calling in CallReport function.
''
''Sathish kumar S R         07-dec-2020          Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(check Report).  
''
'' Padmanaban R             20-Dec-2022          Changed Check Details to Payment Details and Column name in rgCheckDetails for ACH. 
'' Pavithra K
''
'' Padmanaban R             12-Jul-2023          Added ERA Clearance Date column in rgCheckDetails for ACH.
''
'' Padmanaban R             26-Jul-2023          Changed ERA Clearance Date column position in rgCheckDetails for ACH.
''====================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Net
Imports System.Web.Services
Imports wsBackStage

Partial Class Tools_ucClaimQuery
    Inherits System.Web.UI.UserControl
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim drClaimQuery As OracleDataReader
    Dim l_connstr As New ConnString
    Dim count As String = String.Empty
    Dim Report As New wsBackStage

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsClaims.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        hfDefaultToTrdx.Value = Request("DefaultToTrdx")
        If Page.IsPostBack = False Then

            TryCast(ucAccumulatorQuery.FindControl("rbFind"), RadButton).Enabled = False
            TryCast(ucAccumulatorQuery.FindControl("rbSearch"), RadButton).Enabled = False

            Try
                con.Open()
                Dim sQuery As String
                sQuery = " SELECT " &
                                " clm_pkg.get_frm_typ_id('REFUND') refundFrmTypId " &
                                " , clm_pkg.get_clm_sta_id('CANCEL') cancelClmStaId " &
                                " , clm_pkg.get_frm_typ_id('FLEX')	  flexFrmTypId " &
                                 " , (SELECT cft.frm_typ_id FROM claim_form_types cft WHERE cft.frm_typ_code='MEDVIV' )  MedvivFrmTypId" &
                                " , (SELECT count(*) FROM user_role_privs WHERE username ='" & Session("UserName") & "'AND granted_role in ( 'ECS_ATTACH_MANAGEMENT_CLAIM') ) attachCount " &
                         " FROM " &
                                 " dual "

                cmd = con.CreateCommand
                cmd.CommandText = sQuery
                drClaimQuery = cmd.ExecuteReader
                If drClaimQuery.HasRows Then
                    drClaimQuery.Read()
                    hfRefundFrmTypId.Value = drClaimQuery("refundFrmTypId").ToString
                    hfCancelClmStaId.Value = drClaimQuery("cancelClmStaId").ToString
                    hfFlexFrmTypId.Value = drClaimQuery("flexFrmTypId").ToString
                    hfMedvivfrmTypId.Value = drClaimQuery("MedvivFrmTypId").ToString
                    count = drClaimQuery("attachCount").ToString
                    drClaimQuery.Close()
                End If
                drClaimQuery.Dispose()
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

            ''If (count = "0") Then
            ''rgClaimHdrs.MasterTableView.GetColumn("ClmHdrsAttachment").Visible = False
            ''End If
        End If
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim fileName = hfParam.Value
        hfParam.Value = ""
        Report.ShowBlobDirFile(fileName)
    End Sub

    '' show edi image while clik edit claim and view cliam
    Protected Sub btnform_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnform.Click
        Dim fileName = hfParam.Value
        hfParam.Value = ""
        Report.ShowBlobDirFile(fileName)
    End Sub

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If (count = "0") Then
            Dim rwAttachment As RadWindow = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow)
            Dim rgAttachment As RadGrid = TryCast(rwAttachment.Controls(0).FindControl("rgAttachment"), RadGrid)
            rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").HeaderStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").HeaderStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("AttachmtDeleteColumn").ItemStyle.Width = 0
            rgAttachment.MasterTableView.GetColumn("EditAttachCommandColumn").ItemStyle.Width = 0
            Dim cmdItem As GridCommandItem = DirectCast(rgAttachment.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            TryCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            TryCast(cmdItem.FindControl("InitInsertButton"), LinkButton).Visible = False
        End If
    End Sub

    '' Added by Divya S.R on 20-Sep-2019 for adding export button in rgClaimHdrs
    Protected Sub rbHiddenExportExcel_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbHiddenExportExcel.Click
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_OracleConnStr As New ConnString
        Dim dtExcel As New Data.DataTable
        Dim tw As New System.IO.StringWriter()
        Dim hw As New System.Web.UI.HtmlTextWriter(tw)
        Dim where As String = ""
        Dim style As String = "<style>.text {mso-number-format:\@; } </style>"

        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If hfPWhere.Value = "" And hfPatientPtyId.Value = "" Then
        Else
            If hfPWhere.Value <> "" Then
                where = hfPWhere.Value
            End If
            If hfPatientPtyId.Value <> "" Then
                where = " ch.patient_pty_id = " + hfPatientPtyId.Value
            End If
        End If

        If hfPWhere.Value = "" Then
            If where = "" Then
                where = "1 = 1 "
            End If

            If hfDosFrom.Value.IndexOf("%") < 0 And hfDosFrom.Value.IndexOf("-") < 0 Then
                If hfDosFrom.Value.Length >= 6 Then
                    hfDosFrom.Value = hfDosFrom.Value.Substring(0, 2) + "-" + hfDosFrom.Value.Substring(2, 4) + "-" + hfDosFrom.Value.Substring(4)
                End If
            End If

            If hfDosTo.Value.IndexOf("%") < 0 And hfDosTo.Value.IndexOf("-") < 0 Then
                If hfDosTo.Value.Length >= 6 Then
                    hfDosTo.Value = hfDosTo.Value.Substring(0, 2) + "-" + hfDosTo.Value.Substring(2, 4) + "-" + hfDosTo.Value.Substring(4)
                End If
            End If

            where = where + " AND NOT EXISTS (SELECT 1 FROM claim_hdrs ch_rev WHERE ch_rev.reversal_clm_hdr_id = ch.clm_hdr_id) "

            If Not cbShowCancel.Checked Then
                where = where + " AND ch.clm_sta_id <> " + hfCancelClmStaId.Value
            End If

            If Not cbShowFlex.Checked Then
                where = where + " AND ch.frm_typ_id <> " + hfFlexFrmTypId.Value
            End If

            where = where + " AND insured_pty_id IN (SELECT pty_id FROM parties pty WHERE pty.pty_id = ch.insured_pty_id) "

        End If

        Try
            con.Open()
            Dim Query As String = " SELECT " &
                                        " q.* " &
                                " FROM " &
                                        " ( " &
                                            " SELECT " &
                                                        " pp.fid_ssn                PatientSSN " &
                                                        " , pp.member_id              PatientMemberId" &
                                                        " , pp.first_name               PatientFirstName " &
                                                        " , pp.name                     PatientLastName " &
                                                        " , ppr.name                             ProviderLastName " &
                                                        " , ch.dos_from              dos_from" &
                                                        " , ch.dos_to             dos_to" &
                                                        " , TO_CHAR(ch.dos_from, 'MM-dd-yyyy')              ""dos_from_char"" " &
                                                        " , TO_CHAR(ch.dos_to, 'MM-dd-yyyy')            ""dos_to_char"" " &
                                                        " , ch.total_charge                      TotalCharge " &
                                                        " , ch.claim_ref                         ClaimRef " &
                                                        " , ppr.first_name                       ProviderFirstName " &
                                                        " , cs.clm_sta_code                         StatusCode " &
                                                        " , ch.complete_flag                     ComFlag " &
                                                        " , (Select pt.pln_typ_code from plan_types pt where pt.pln_typ_id=ch.pln_typ_id) PlnTypCode " &
                                                        " , ppr.fid_ssn                         ProviderSSN " &
                                                        " , ch.received_date                    ReceivedDate " &
                                                        " , ch.repriced_date                     RepricedDate " &
                                                        " , TO_CHAR(ch.received_date, 'MM-dd-yyyy')                    ""ReceivedDate_char"" " &
                                                        " , TO_CHAR(ch.repriced_date, 'MM-dd-yyyy')                    ""RepricedDate_char"" " &
                                                        " , (select g.grp_num from groups g where g.grp_id=ch.grp_id ) GrpNum " &
                                                        " , (select al.acc_lvl_code from accrual_levels al where al.acc_lvl_id= ch.acc_lvl_id)                       AccLvl" &
                                                        " , (SELECT orig_ch.claim_ref FROM claim_hdrs orig_ch WHERE orig_ch.clm_hdr_id=ch.orig_clm_hdr_id)          orig_claim_ref " &
                                                        " , (SELECT adj_ch.claim_ref FROM claim_hdrs adj_ch WHERE adj_ch.clm_hdr_id=ch.adj_clm_hdr_id)               adj_claim_ref " &
                                                        " , DECODE( " &
                                                        "       (SELECT COUNT(*) FROM claim_hdrs WHERE repr_clm_hdr_id = ch.clm_hdr_id) " &
                                                        "       , 1 " &
                                                        "           , CHK_PKG.GET_REPR_CLAIM_REF(ch.clm_hdr_id) " &
                                                        "       , NULL )    reprClmRef " &
                                                        " , (SELECT repr_ch.claim_ref FROM claim_hdrs repr_ch WHERE repr_ch.clm_hdr_id=ch.repr_clm_hdr_id)          repr_claim_ref " &
                                                        " , (SELECT flex_ch.claim_ref FROM claim_hdrs flex_ch WHERE flex_ch.clm_hdr_id=ch.flex_source_clm_hdr_id)   flex_claim_ref " &
                                                        " , pi.fid_ssn    InsuredSSN " &
                                                        " , pi.member_id  InsuredMemberId " &
                                                        " , pi.name       InsuredLastName " &
                                                        " , pi.first_name InsuredFirstName " &
                                                        " , (select cft.frm_typ_code from claim_form_types cft where cft.frm_typ_id=ch.frm_typ_id ) FrmTypCode " &
                                                        " , DECODE (ch.frm_typ_id " &
                                                                        " , " & hfRefundFrmTypId.Value &
                                                                                        " ,'' " &
                                                                        " , DECODE((SELECT count(*) FROM claim_hdrs WHERE frm_typ_id = " & hfRefundFrmTypId.Value & " and patient_ac_num = ch.claim_ref) " &
                                                                                        " , 1 " &
                                                                        " , (SELECT claim_ref FROM claim_hdrs WHERE frm_typ_id = " & hfRefundFrmTypId.Value & " AND patient_ac_num = ch.claim_ref) " &
                                                                                        " , '' " &
                                                                " ) " &
                                                        " ) RefundClm" &
                                                        " , DECODE(ch.frm_typ_id," & hfRefundFrmTypId.Value & ",ch.patient_ac_num,'')                       refundFor " &
                                                        " , DECODE(cobra_pkg.is_clm_suspended(ch.clm_hdr_id)  " &
                                                        "       , ecs_pkg.const_true     " &
                                                        "           , 'SUSPENDED' " &
                                                        "       , NULL)                        SuspendClaim           " &
                                                        " , ch.edi_claim_ref                   ediRef " &
                                                        " , ch.edi_source                      EdiSource " &
                                                        " , ch.edi_network_claim_flag          EdiNwFlag                " &
                                                        " , ( SELECT pnum.pty_num FROM edi_trading_partners etp JOIN parties pnum on (pnum.pty_id=etp.pty_id) WHERE etp.edi_trd_part_id=ch.edi_trd_part_id )    PtyNum" &
                                                        " , ( SELECT SUM(amount_paid) FROM claim_details cd WHERE cd.clm_hdr_id = ch.clm_hdr_id ) paid_amount " &
                                                    " FROM " &
                                                                " claim_hdrs ch " &
                                                                " JOIN parties pp ON(pp.pty_id=ch.patient_pty_id) " &
                                                                " JOIN parties pi ON(pi.pty_id=ch.insured_pty_id) " &
                                                                " JOIN parties ppr ON(ppr.pty_id=ch.provider_pty_id) " &
                                                                " JOIN CLAIM_STATUS cs ON(cs.clm_sta_id=ch.clm_sta_id) " &
                                        " WHERE " &
                                                                    where &
                                        " ORDER BY " &
                                                     " pty_pkg.get_pty_name(ch.patient_pty_id), ch.patient_pty_id, dos_from DESC, dos_to DESC " &
                                ") q  WHERE  1 = 1 " & hfWherecond.Value.ToUpper

            cmd = New OracleCommand(Query, con)
            dtExcel.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()
            dtExcel.Columns.Remove("dos_from")
            dtExcel.Columns.Remove("dos_to")
            dtExcel.Columns.Remove("ReceivedDate")
            dtExcel.Columns.Remove("RepricedDate")

            Dim dgExcelGrid As New DataGrid()
            dgExcelGrid.DataSource = dtExcel
            dtExcel.Columns("PatientSSN").ColumnName = "Patient SSN"
            dtExcel.Columns("PatientMemberId").ColumnName = "Patient Member ID"
            dtExcel.Columns("PatientFirstName").ColumnName = "Patient F Name"
            dtExcel.Columns("PatientLastName").ColumnName = "Patient L Name"
            dtExcel.Columns("ProviderLastName").ColumnName = "Provider L Name"
            dtExcel.Columns("dos_from_char").ColumnName = "DOS From"
            dtExcel.Columns("dos_to_char").ColumnName = "DOS To"
            dtExcel.Columns("TotalCharge").ColumnName = "Charge"
            dtExcel.Columns("ClaimRef").ColumnName = "Claim Num"
            dtExcel.Columns("ProviderFirstName").ColumnName = "Provider F Name"
            dtExcel.Columns("StatusCode").ColumnName = "Status"
            dtExcel.Columns("ComFlag").ColumnName = "Comp?"
            dtExcel.Columns("PlnTypCode").ColumnName = "Plan Type"
            dtExcel.Columns("ProviderSSN").ColumnName = "TIN/SSN"
            dtExcel.Columns("ReceivedDate_char").ColumnName = "Received Date"
            dtExcel.Columns("RepricedDate_char").ColumnName = "Repriced Date"
            dtExcel.Columns("GrpNum").ColumnName = "Group"
            dtExcel.Columns("AccLvl").ColumnName = "Level"
            dtExcel.Columns("orig_claim_ref").ColumnName = "Adjustment For"
            dtExcel.Columns("adj_claim_ref").ColumnName = "Adjustment"
            dtExcel.Columns("reprClmRef").ColumnName = "Reprocessed Claim"
            dtExcel.Columns("repr_claim_ref").ColumnName = "Reprocessed For"
            dtExcel.Columns("flex_claim_ref").ColumnName = "Flex Source"
            dtExcel.Columns("InsuredSSN").ColumnName = "Insured SSN"
            dtExcel.Columns("InsuredMemberId").ColumnName = "Insured Member ID"
            dtExcel.Columns("InsuredLastName").ColumnName = "Insured L Name"
            dtExcel.Columns("InsuredFirstName").ColumnName = "Insured F Name"
            dtExcel.Columns("FrmTypCode").ColumnName = "Type"
            dtExcel.Columns("RefundClm").ColumnName = "Refund Claim"
            dtExcel.Columns("refundFor").ColumnName = "Refund For"
            dtExcel.Columns("SuspendClaim").ColumnName = "Route Status"
            dtExcel.Columns("ediRef").ColumnName = "EDI Claim Ref"
            dtExcel.Columns("EdiSource").ColumnName = "EDI Source"
            dtExcel.Columns("EdiNwFlag").ColumnName = "Net?"
            dtExcel.Columns("PtyNum").ColumnName = "Trading Partner"
            dtExcel.Columns("paid_amount").ColumnName = "Total Claim Payment"
            dgExcelGrid.HeaderStyle.Font.Bold = True
            dgExcelGrid.BackColor = Drawing.Color.White
            dgExcelGrid.Font.Size = 10
            dgExcelGrid.HeaderStyle.HorizontalAlign = HorizontalAlign.Center
            dgExcelGrid.DataBind()

            dgExcelGrid.RenderControl(hw)
            Response.AddHeader("content-disposition", "attachment; filename= Claims_Query.xls")
            Response.ContentType = "application/excel"
            Me.EnableViewState = False
            Response.Write(style.ToString())
            Response.Write(tw.ToString())
            Response.End()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            If CBool(con.State) Then
                dtExcel.Clear()
                cmd.Dispose()
                con.Close()
            End If
        End Try
    End Sub
End Class
