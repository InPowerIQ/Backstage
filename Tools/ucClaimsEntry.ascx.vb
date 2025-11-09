''====================================================================================
'' Purpose :Entry the new claim and Manipulating the claims.

''   Who                     When                What  
'' ----------             -----------          -------
''  Saravanan Thangaraj   10-Aug-2015          Initial
''
''  Saravanan Thangaraj   10-Aug-2015          Claim Hdr 
''
''  Saravanan Thangaraj   13-Aug-2015          Eligibility Tab
''
''  Anupriya.J            13-Aug-2015          Adjustment Tab 
''
''  Malathy.S             21-Aug-2015          Provider and RMI Tab
''
''  Saravanan Thangaraj   21-Sep-2015          Audit Info Tab
''
''  Vijayalakshmi.R.S     25-Sep-2015          Diagnosis and ClaimLine Tab
''
''  Saravanan Thangaraj   02-May-2016          Trial EOB button click changed anonymous block  into procedure, Process button ajax assigned and Batch edit Delete button problem fixed  
''
''  Saravanan Thangaraj   26-May-2016          In rwClaimPatientSearch(RadWindow) added First name, last Name Filter and changed the query for performance.
''                                             rcbPatientSSN,rcbMember(RadComboBox) changed the query for performance.
''
'' Saravanan Thangaraj    31-May-2016          Changed  function name PartyTextBoxKeyPress into PatientTextBoxKeyPress  for Enter Key Restriction Problem.
''                                             Added Clear button in the Patient Search window.
''
'' Vijayalakshmi.R.S      05-Jul-2016          Removed Delete script in all BatchEditOpend and BatchEditClosed event
''
'' Vijayalakshmi.R.S      13-Jul-2016          ClaimLine gridCreated Adjusted
''
'' Saravanan Thangaraj    13-Jul-2016          Audit Tab-Combobox filter changed
''
'' Malathy                20-Jul-2016         Changed Parameters in claim hdrs save
''
'' Saravanan              27-Jul-2016         Added Address column to show.
''
'' Vijayalakshmi          01-Aug-2016         Process button auto save implemented
''
'' Malathy                17-Aug-2016         Changed status textbox into dropdown and Added show claims button in  audit tab
''
''Vijayalakshmi.R.S       30-Aug-2016         Changed new row added function from blur event to onkeydown both repriced and confinements.
''
''Vijayalakshmi.R.S       08-Sep-2016         Added Radwindow for Benefit Code,inel Code and focusing problem for RadcomboBox
''
''Vijayalakshmi.R.S       14-Sep-2016         Added forecolor for Authorize button and Copy Benefit code and id implemented.
''
''Vijayalakshmi.R.S       16-Sep-2016         Authorize button color changed.
'' 
'' Malathy                22-Sep-2016         Added attention and edit rmi description in RMI
''  
''Vijayalakshmi.R.S       22-Sep-2016         OtherCarrAllAmount alert and focus changes.
''
''Vijayalakshmi.R.S       04-Oct-2016         Bind all Clm Adt Code in Audit tab
''
''Vijayalakshmi.R.S       11-Oct-2016         Replace <em> tag in Adjustment Code.
''
''Vijayalakshmi.R.S       20-Oct-2016         Added filter in Duplicate Claim grid.
''
''Vijayalakshmi.R.S       25-Oct-2016         Removed grid created event in audit tab batcheditClosed event.
''
''Vijayalakshmi.R.S       08-Nov-2016         Use GetServerCurrentDate() getting currentDate instead of new Date()
''
''Vijayalakshmi.R.S       15-Nov-2016         Added virtualscrolling in Provider combobbox.
''
''Vijayalakshmi.R.S       18-Nov-2016         Removed virtualscrolling added ItemRequestTimeout in Provider combobox
''
''Vijayalakshmi.R.S       01-Dec-2016         Added F3 key for copy inel code and restrict copy for TOS,POS while editing the record.
''
''Vijayalakshmi.R.S       01-Dec-2016         Added F3 for TOS field
''
''Vijayalakshmi.R.S       09-Dec-2016         Added loading panel for report Claim Image,View EOB
''
'' Malathy S              16-Dec-2016         Disable the Process button after Clicked
''
''Vijayalakshmi.R.S       19-Dec-2016         Fixed Trial EOB loading panel issue.
''
''Vijayalakshmi.R.S       20-Dec-2016         Original Coverage alert message not showing.
''
''Vijayalakshmi.R.S       23-Dec-2016         u_and_c_overridden_by changes.
''
''Malathy S               23-Dec-2016         Audit Tab - After clicked change button allow user to edit other fields.
'' 
''Malathy S               28-Dec-2016         Channges for Claims Query screen refersh Instead of open a new window
''
''Vijayalakshmi.R.S       02-Jan-2017         Removed ValidateUandCAmount webservice in rntbUandCAmt_OnBlur()
''
''Vijayalakshmi.R.S       04-Jan-2017         Manual Override DTL changes.
''
''Vijayalakshmi.R.S       11-Jan-2017         Remove ExecuteNotes in Process button and ucNotes changed to ucClientNotes.
''
''Vijayalakshmi.R.S       16-Jan-2017         While Saving dental claim line record changed insert and update condition. 
''
''Vijayalakshmi.R.S       19-Jan-2017         Removed MEDICARE and Added MEDICARE_A and MEDICARE_B to the other cvg types in OtherCoverageVisibility()
''
''Vijayalakshmi.R.S       24-Jan-2017         Removed rntbUandCAmt_OnBlur() instead of validation implemented in backst_claim_pkg.mng_claim_details
''
''Vijayalakshmi.R.S       25-Jan-2017         To check condition for default value populated in procedure code.
''
''Vijayalakshmi.R.S       02-Feb-2017         Added EDI Lines button to show revCode and description for UB92,EDI Claims
''
''Vijayalakshmi.R.S       03-Feb-2017         Removed DeleteCommandColumn code in ItemDataBound.
''
''Vijayalakshmi.R.S       13-Feb-2017         Restrict selectedIndexChanged() event for Tooth,Surface combobox while updating benefitcodes.
''
''Vijayalakshmi.R.S       17-Feb-2017         Removed wsClaims.OverrideDupChk() in cbOvrFlag_OnCheckedChanged() instead vof values get from query.
''
''Vijayalakshmi.R.S       20-Feb-2017         Added DRG Code description for UB92 claims
''                                            to restrict sorting after click process button and highlight the record after click DTL button.
''
''Vijayalakshmi.R.S       22-Feb-2017         wsClaims.OtherCoverage() validation changed from rowlevel to process function.
''
''Vijayalakshmi.R.S       23-Feb-2017         Added AuditcheckInsert="" in rgAuditInfoInsert_Click().
''
''Vijayalakshmi.R.S       01-Mar-2017         Added Filter for RMI tab.
''
''Vijayalakshmi.R.S       13-Mar-2017         Changed set_text("") after set_value("") in cbOvrFlag_OnCheckedChanged.
''
''Vijayalakshmi.R.S       16-Mar-2017         Remove leading zeros in Rev Lookup Code and use parameter to call AuditSave() in both send and route button.
''
''Vijayalakshmi.R.S       22-Mar-2017         EDI Lines query changed and grid created adjusted.
''
''Vijayalakshmi.R.S       27-Mar-2017         while click change button in Audit tab to enable edit in ClaimLine tab and 
''                                            requestItems() removed in tooth,surface combobbox.
''
'' Malathy S              28-Mar-2017         Remove the imgdownload button and change the parameters
''
'' Vijayalakshmi,Malathy  31-Mar-2017         Adjustment tab visibility, Total calculation in claimLine
''
'' Malathy, Vijayalakshmi 31-Mar-2017         RMI - Manage_edit event changed from pre-render to itemdatabound, Fixed Claim denied with procedure code. Increased the width of the RMI Det Window
''
'' Vijayalakshmi          05-Apr-2017         To check condition in rgClaimLines_OnRowDeleted() fix Deleting Flex claimLine record.
''
'' Vijayalakshmi          05-Apr-2017         Added F3 option in DOS From and DOS To and 
''                                            After deleting record in Claim line tab space allocated in grid to call gridCreated function in rgClaimLines_OnRowDeleted()
''
'' Vijayalakshmi          10-Apr-2017         Tabbing issue in claim lines,Benefit Code previous line copy changed and Hot key implementation.
''
'' Vijayalakshmi          12-Apr-2017         Hot key implemented for Next tab and previous tab.
''
'' Dhamu                  13-Apr-2017         Added console.log for testing Audit Issue in Chrome
''
'' Dhamu                  27-Apr-2017         Fixed Issue for audit details not saving in Chrome
''
'' Vijayalakshmi          28-Apr-2017         Restrict blank space copied for Benefit code.
''
'' Vijayalakshmi          01-May-2017         Fixed Audit Claim loading panel issue.
''
'' Vijayalakshmi          03-May-2017         Inel dropdown not cleared.
''
'' Vijayalakshmi          23-May-2017         u_and_c_amount value not resetted.
''
'' Malathy                31-Aug-2017         u_and_c_amount Problem fixed.
''
'' M.Ushanandhini         28-Nov-2017         To close the batchedit before clicking Process Button 
''
'' K.Sahimeenal           08-Mar-2018         To show alert message for RadWindow before closing
''
'' K.Sahimeenal           12-Mar-2018         To open the batchedit row(rgClaimLines) and To show alert message for Tab change before saving Provider Tab and Claim Lines Tab
''
'' K.Sahimeenal           13-Mar-2018         Revert the Changes (12-Mar-2018 -To open the batchedit row(rgClaimLines) and To show alert message for Tab change before saving Provider Tab and Claim Lines Tab )
''
'' K.Sahimeenal           13-Mar-2018         To show alert message before saving the Provider tab for all FormTypeCode and Diagnosis Tab
''
'' K.Sahimeenal           19-Mar-2018         Revert the Changes(13-Mar-2018 To show alert message before saving the Provider tab for all FormTypeCode and Diagnosis Tab)
''
'' K.Sahimeenal           19-Mar-2018         To Implement the AutoSave for Provider,Diagnosis,Claim Lines,RMI,AuditInfo Tab for all FormTypeCode
''
'' K.Sahimeenal           27-Mar-2018         To Implement the Autosave for Claim Lines tab while clicking comment button(rbComment)
''
'' K.Sahimeenal           29-Mar-2018         To Implement the AutoSave for rgComment grid after closing the RadWindow(rwComment)
''
'' K.Sahimeenal           03-Apr-2018         To Add rcbEobCode_OnClientKeyPressing for rcbEobCode ComboBox in rgComment grid
''
'' K.Sahimeenal           04-Apr-2018         To restrict the batchedit row(rgClaimLines) open for Audit Status
''
'' Dhamu                    17-Apr-2018          Added Response.Flush() to fix this issue - There was an error opening this document. this file is damaged and could not be repaired
'' 
'' Malathy                05-11-2018          Removed alert message after authorization performed
''
'' Malathy                05-16-2018          Fixed EOB Estimate report download issue and Alert message added in provider tab when other coverage is primary for the patient
''
'' Malathy                05-22-2018          Reverted Other Plan Changes
''
'' Malathy                05-Jun-2018         Commented the alert message before close the claims entry window.
''
'' Malathy                28-Jun-2018         Reverted Autosave functionality
''
'' Malathy                28-Jun-2018         Added Autosave functionality
''
'' Malathy                31-Aug-2018         Added Attachment option
''
'' Malathy,Meenakshi      30-Jul-2018         Added injury column and added injury details, attachment, referral 
''
'' Malathy                15-Oct-2018         Injury Text box clear changed based on formtype
''
'' Dhamu,Malathy          30-Oct-2018         Auto save for Attachment added. Open the next batch edit row when Ovr? column is checked
''
'' Malathy                30-Oct-2018         Validation added for DOS From and DOS To
''
'' Madan S                19-Nov-2018         Added Accumulator image button and its function
''
'' Malathy                20-Nov-2018         Changed client event name for reject OK button
''
'' Malathy                21-Nov-2018         Reverted- Added Accumulator image button and its function
''
'' Malathy                21-Nov-2018         Added Accumulator image button and its function
''
'' Sangeetha              10-Jan-2019         Added new plan type "MEDVIV" and added Student Insurance in Eligibility 
''  
'' Sangeetha              28-Jan-2019         Added condition to check the patient is student. 
''
'' Sangeetha              28-Jan-2019         Added RestrictEnterKey for Eligibility.
''
'' Malathy                29-Jan-2019         Commented Student insurance
''
'' Malathy                31-Jan-2019         Changed student insurance server side user control to client side
''
'' Malathy                05-Feb-2019         Removed Student Insurance User control
''
'' Malathy                06-Feb-2019         Loaded usercontrol only, when student insurance button is clicked
''
'' Kavitha N              07-Feb-2019        Changed Report calling path via New web service
''
'' Malathy                15-Feb-2019        Loaded usercontrol dynamically
''
'' Malathy                18-Feb-2019        Added alert message when changes exists in batchedit. 
''
'' Malathy                19-Feb-2019        Added auto save for notes, accumulator, Rev lookup.
''
'' Malathy                19-Feb-2019        Clear plan dropdown items when batch edit opened in refund. 
''
'' Sangeetha K            22-Jul-2019        Secondary - System Requests(Changes for injury details in Claim Lines).
''
'' K. Jusmitha            11-oct-2019        Reverted the dynamic loading of ucInsuranceInfoClient while clicking Eligibility button.
''
'' Sruthi V               14-Oct-2019        Changed the dynamic loading of ucInsuranceInfoClient in rbEligibility_OnClientClicked() to reduce 
''                                           the loading time of the usercontrol while clicking insurance icon. 
''
'' Dhivyalakshmi S        29-Oct-2019        To fixed the alert issue in OnBlur event for POS, TOS, Proc, Modifier columns.
''
'' Siva Parvathy S        18-Nov-2019        To restrict the closing of Eligibility and Student Insurance RadWindow while clicking View link
''                                           in ID Front and ID Back Column of rgInsurance in ucInsuranceInfoClient page.
''
'' Sangeetha K            20-Nov-2019        Changes for MEDVIV Claim Process, in getDetails function to add new paramter INJ_INC_ID.
''
'' Sahimeenal K           23-Dec-2019         Implemented the MemberId 
''
'' Sahimeenal K           27-Feb-2020         Remove the filter property for rcbPatientSSN
''
'' Mohanapriya            27-Mar-2020         Changed to Char datatype for the output oracle parameter for cloud migration
''
'' Sruthi G               30-Apr-2020         Added Remark Code in regards to cigna claims 
''
'' Sahimeenal K           15-May-2020         To restrict the tab functionality from rcbPatientSSN
''
'' Anusha S               15-May-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(eob_trail)
''
'' Sathish Kumar S,       14-Sep-2020         Added Trdx Report Calling in ViewClaimImage().
'' Sharan M.R
''
'' Anusha S               21-July-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(rmi_letter)
''
'' Kavitha S              10-Oct-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(eob_trial_temp)
''
'' Rekha M                02-Dec-2020         Changed Report calling path via ReportsWS webservice for Rdf-Trdx conversion(eob_estimate)
''
'' Sruthi V               08-Dec-2020         Changed Report calling path via ReportsWS webservice.
''
'' Nivetha P              29-Mar-2022         Added paper clip image and show claims button in claim lines tab.
''
'' Sathesh Kumar K        19-Jun-2023         Added total for the Paid amt column 
'=============================================================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.IO
Imports System.Net
Imports System.Web.Services

Partial Class Tools_ucClaimsEntry
    Inherits System.Web.UI.UserControl
    Dim l_ConnStr As New ConnString
    Dim con, conProcess As New OracleConnection
    Dim cmd, cmd1 As New OracleCommand
    Dim drClaimssEntry As OracleDataReader
    Dim UserCanRemoveAdt, OtherCoverageVisiblity As String
    Dim Query As String
    Public errMsg As New OracleParameter
    Public rcbGroup As RadComboBox

    Dim rmikey As String
    Dim report As New wsBackStage
    Dim CheckclaimAdjust As String = ""
    Dim l_wsClaims As New wsClaims
    Dim prv_preloger As String
    Dim globalNoteContext As String = ""
    Dim l_IsEdit As String = ""
    Dim preExID As String
    Dim TelerikReport As New wsBackStage
    Dim manProcOvrID As String = ""
    Dim lblTotAmtCharged As String = "0.00"
    Dim lblTotReprcAmt As String = "0.00"
    Dim lblTotAmtPaid As String = "0.00"

    'Newly Added

    Dim DiagCount As String
    Dim isRefundClm, IsFlex, IsFYI As String
    'Claim Hdrs
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("UserName") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        hfSessionUserName.Value = Session("UserName")
        If (rgClaimDiagnosis.MasterTableView.Items.Count > 0) Then
            DiagCount = rgClaimDiagnosis.MasterTableView.DataKeyValues(rgClaimDiagnosis.MasterTableView.Items.Count - 1)("DX_CODE_SEQUENCE")
        End If

        con.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        conProcess.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))


        rwComments.VisibleOnPageLoad = False


        ''Diagnosis
        sdsClaimDiagnosis.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        'DiagnosisNew
        sdsClaimDiagnosisNew.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsDescription.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsProcedures.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        ''Claim Lines
        sdsClaimLines.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsEOBComments.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsEobCodes.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAccrualLevel.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsProcessPreEx.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        ''ClaimLine-Refund
        sdsClaimLinesRefund.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAccrualLevel.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        'RMI
        sdsRMI.ConnectionString = l_ConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsRMIDet.ConnectionString = l_ConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        ''Adjustment
        sdsAdjustmentCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        'Audit Info
        sdsAuditInfo.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsAuditDetails.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsClmAdtCode.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        sdsOrgUsers.ConnectionString = l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        If Not Page.IsPostBack Then
            GetBlobDirectory()

            If rgComments.MasterTableView.Items.Count > 0 Then
                lblEOB.Visible = True
                rtbEOB.Visible = True
            Else
                lblEOB.Visible = False
                rtbEOB.Visible = False
            End If

            Dim EditValues As String = hfEditValue.Value
            If EditValues <> "" Then
                Dim Edit_Values As String() = EditValues.Split(",")
                Dim count As Integer = Edit_Values.Length
                If count = "6" Then
                    If Edit_Values(0) <> "" Then
                        hfClmHdrId.Value = Edit_Values(0)
                    End If
                    If Edit_Values(1) <> "" Then
                        hfFrmTypCode.Value = Edit_Values(1)
                    End If
                    If Edit_Values(2) <> "" Then
                        hfFrmTypId.Value = Edit_Values(2)
                    End If
                    If Edit_Values(3) <> "" Then
                        hfPrevOrgUserID.Value = Edit_Values(3)
                    End If

                    If Edit_Values(4) <> "" Then
                        hfFormAction.Value = Edit_Values(4)
                    End If
                End If
            End If

            getProviderDet()

            ''Implementation of Color Code Named Routine
            If hfClmHdrId.Value <> "" Then
                AssignClaimRefColorCode()
            End If

            Try

                Query = String.Format(" SELECT " &
                                                " ( " &
                                                "	 SELECT " &
                                                "			COUNT(*) " &
                                                "	 FROM " &
                                                "			dba_role_privs " &
                                                "	 WHERE " &
                                                "			grantee = USER " &
                                                "			AND granted_role IN (       " &
                                                "				'ECS_SUPER_USER',       " &
                                                "				'ECS_CLAIM_ADMIN',      " &
                                                "				'ECS_CLAIM_AUDITOR',    " &
                                                "				'ECS_CLAIM_EXAMINER',   " &
                                                "				'ECS_CLAIM_ADJUSTER',   " &
                                                "				'ECS_CLAIM_SUPERVISOR') " &
                                                "	)	status_assign " &
                                                "	, clm_pkg.get_clm_sta_id ('PAY')		                                            clm_status_pay " &
                                                "	, clm_pkg.get_prelog_sta_id			                                                clm_status_prelog " &
                                                "	, clm_pkg.get_clm_sta_id('ADJUDICATE')			                                    clm_sta_adjudicate " &
                                                "	, clm_pkg.user_can_remove_adt(USER)		                                            user_can_remove_adt " &
                                                "   , ecs_pkg.get_org_usr_id('" & Session("UserName").ToString.ToUpper & "')            orguserid " &
                                                "   , clm_pkg.user_can_adjudicate('" & Session("UserName").ToString.ToUpper & "')       usercanadjudicate" &
                                                "   , clm_pkg.user_is_auditor('" & Session("UserName").ToString.ToUpper & "')           userisauditor" &
                                                "   , adj_clm_pkg.user_can_create_adj('" & Session("UserName").ToString.ToUpper & "')   usercancreateadj" &
                                                "   , acm_pkg.user_can_ovr_process('" & Session("UserName").ToString.ToUpper & "')      userCanProcess " &
                                                "   , clm_pkg.get_dup_ine_id                                                            clmDupIneID" &
                                                "   , clm_pkg.get_dup_ine_code                                                          clmDupIneCode" &
                                                "   , (SELECT ine_comment FROM ineligible_codes WHERE ine_code = '10')                  inelcomment " &
                                                "	, ( " &
                                                "	   	SELECT  " &
                                                "			COUNT(*)    " &
                                                "		FROM " &
                                                "			prelogger_form_types 	pft " &
                                                "			JOIN organization_users ou ON (ou.org_usr_id = pft.org_usr_id) " &
                                                "			JOIN claim_form_types 	cft ON (cft.frm_typ_id = pft.frm_typ_id) " &
                                                "		WHERE " &
                                                "			TRUNC(sysdate) BETWEEN pft.effective_date AND NVL(pft.termination_date, TRUNC(sysdate)) " &
                                                "			AND ou.username = USER " &
                                                "			AND cft.frm_typ_code ='{0}'" &
                                                "	  )	disable_image_button " &
                                                " /* , (SELECT " &
                                                "           DECODE(COUNT(*), 0, 'N', 'Y')  " &
                                                "   FROM  " &
                                                "           claim_hdrs                  ch  " &
                                                "           JOIN party_other_coverages  poc  ON (poc.pty_id = ch.patient_pty_id) " &
                                                "   WHERE          " &
                                                "           ch.clm_hdr_id =  " & IIf(hfClmHdrId.Value = "", "0", hfClmHdrId.Value) &
                                                "           AND (( poc.other_coverage_type ='MEDICARE_A' AND '" & hfFrmTypCode.Value & "' = 'UB92') " &
                                                "                   OR ( poc.other_coverage_type ='MEDICARE_B' AND '" & hfFrmTypCode.Value & "' = 'HCFA')" &
                                                "                   OR (poc.other_coverage_type ='OTHER' AND (SELECT pt.pln_typ_code FROM plan_types pt WHERE pt.pln_typ_id=poc.pln_typ_id)='MEDICAL'))" &
                                                "           AND ch.dos_from BETWEEN poc.effective_date AND NVL(poc.termination_date, SYSDATE)  " &
                                                "           AND ch.dos_to BETWEEN poc.effective_date AND NVL(poc.termination_date, SYSDATE) " &
                                                "           AND poc.primary_flag = 'Y'   " &
                                                "          )   oth_cvg_pri_flag */ " &
                                        " FROM " &
                                        "	    DUAL ", hfFrmTypCode.Value.ToString.ToUpper)
                con.Open()
                cmd = New OracleCommand(Query, con)

                drClaimssEntry = cmd.ExecuteReader
                If drClaimssEntry.HasRows Then
                    drClaimssEntry.Read()
                    hfStatusAssign.Value = drClaimssEntry("status_assign").ToString
                    hfPayStaID.Value = drClaimssEntry("clm_status_pay").ToString
                    hfPreLogStaID.Value = drClaimssEntry("clm_status_prelog").ToString
                    hfAdjudicateStaID.Value = drClaimssEntry("clm_sta_adjudicate").ToString
                    hfadjClmStaID.Value = drClaimssEntry("clm_sta_adjudicate").ToString
                    UserCanRemoveAdt = drClaimssEntry("user_can_remove_adt").ToString
                    OtherCoverageVisiblity = drClaimssEntry("disable_image_button").ToString
                    hfUserAdj.Value = drClaimssEntry("usercanadjudicate").ToString
                    hfUserIsAuditor.Value = drClaimssEntry("userisauditor").ToString
                    hfUserCanCreateAdj.Value = drClaimssEntry("usercancreateadj").ToString
                    hfCurrentOrgUsrId.Value = drClaimssEntry("orguserid").ToString
                    hfUserCanOvrProcess.Value = drClaimssEntry("userCanProcess").ToString
                    hfClmDupIneID.Value = drClaimssEntry("clmDupIneID").ToString
                    hfClmDupIneCode.Value = drClaimssEntry("clmDupIneCode").ToString
                    hfIneComment.Value = drClaimssEntry("inelcomment").ToString()
                    drClaimssEntry.Close()
                End If
                drClaimssEntry.Dispose()

            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                drClaimssEntry.Dispose()
                cmd.Dispose()
                con.Close()
            End Try

            If hfFrmTypCode.Value = "DENTAL" Then
                rcbType.Visible = True
                lblType.Visible = True
                If hfFormAction.Value = "EDIT" Then
                    rcbType.Enabled = False
                End If
            Else
                rcbType.Visible = False
                lblType.Visible = False
            End If

            If hfFrmTypCode.Value = "MEDVIV" Then
                cbOtherAccident.Enabled = False
            End If

            If hfFormAction.Value = "NEW" Then
                If hfFrmTypCode.Value = "REFUND" Then
                    hfClmStaID.Value = hfPayStaID.Value
                    rcbStatus.Text = "PAY"
                    hfOldStatus.Value = "PAY"
                ElseIf hfStatusAssign.Value = "0" Then
                    hfClmStaID.Value = hfPreLogStaID.Value
                    rcbStatus.Text = "PRELOG"
                    hfOldStatus.Value = "PRELOG"
                Else
                    hfClmStaID.Value = hfAdjudicateStaID.Value
                    rcbStatus.Text = "ADJUDICATE"
                    hfOldStatus.Value = "ADJUDICATE"
                End If
                If hfPrevValRecvDate.Value <> "" Then
                    rdpReceivedDate.SelectedDate = hfPrevValRecvDate.Value
                End If

                If hfFrmTypCode.Value = "FLEX" Then
                    rcbflxPayment.SelectedValue = "D"
                    cbflxSignOnFile.Checked = False
                End If

                hfAttId.Value = ""
            End If

            'Manage Audit Removal Button Procedure Implemented Here
            If UserCanRemoveAdt = "TRUE" Then
                rbtnRemove.Visible = True
            Else
                rbtnRemove.Visible = False
            End If

            If OtherCoverageVisiblity = "0" Then
                'Manage Image Buttons procedure Implemented Here
                rbtnImage.Visible = False
                rbtnReject.Visible = False
                rtbImgComment.Visible = False
                lblImgComment.Visible = False
            End If

            'Disable Examiner Functions and Fields Procedure Implemented 
            If hfFrmTypCode.Value = "REFUND" Then
                enforceRefundFieldSecurity()
            Else
                enforceFieldSecurity()
            End If

            ''Provider
            rdpReceivedDate.MaxDate = DateTime.Today
            rdpRepricedDate.MaxDate = DateTime.Today
            rdpRefundRecvdDate.MaxDate = DateTime.Today
            rdpFlxRcvDate.MaxDate = DateTime.Today


            If hfFrmTypCode.Value = "UB92" Then
                rtsForms.FindTabByValue("DiagnosisNew").Visible = True
                ''arrange_ub92_fields
                rgClaimLines.MasterTableView.GetColumn("entered_rev_code").Visible = True
                rgClaimLines.MasterTableView.GetColumn("entered_pos_code").Visible = True
                rgClaimLines.MasterTableView.GetColumn("entered_tos_code").Visible = True
                rgClaimLines.MasterTableView.GetColumn("pos_desc").Visible = True
                rgClaimLines.MasterTableView.GetColumn("tos_desc").Visible = True
                rgClaimLines.MasterTableView.GetColumn("remark_code").Visible = True
                lblRemarkdescCode.Visible = True
                rtbRemarkDescCode.Visible = True
                lblRev.Visible = True
                rtbREV.Visible = True
                lblStatementDate.Visible = True
                rtbStatementDate.Visible = True
                lblDRGCode.Visible = True
                rtbDRgCode.Visible = True
                lblPOS.Visible = True
                rtbPOS.Visible = True
                lblTOS.Visible = True
                rtbTOS.Visible = True
                lblInjury.Visible = True
                rtbInjury.Visible = True
            ElseIf hfFrmTypCode.Value = "FLEX" Then
                rtsForms.FindTabByValue("Adjustment").Visible = False
                '' arrange_dvsf_fields
                rgClaimLines.MasterTableView.GetColumn("entered_prc_code").Visible = False
                rgClaimLines.MasterTableView.GetColumn("units").Visible = False
                rgClaimLines.MasterTableView.GetColumn("repriced_amount").Visible = False
                rgClaimLines.MasterTableView.GetColumn("ACDT_ID").Visible = False
                rgClaimLines.MasterTableView.GetColumn("CONF_ID").Visible = False
                rgClaimLines.MasterTableView.GetColumn("other_carrier_allowed_amount").Visible = False
                rgClaimLines.MasterTableView.GetColumn("other_carrier_paid_amount").Visible = False
                rgClaimLines.MasterTableView.GetColumn("OTHER_CARRIER_INE_ID").Visible = False
                rgClaimLines.MasterTableView.GetColumn("other_carrier_savings_amount").Visible = False
                rgClaimLines.MasterTableView.GetColumn("u_and_c_amount").Visible = False
                rgClaimLines.MasterTableView.GetColumn("repriced_amount").Visible = False
                '' arrange_hcfa_fields
            ElseIf hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "MEDVIV" Then
                rtsForms.FindTabByValue("Diagnosis").Visible = True
                rgClaimLines.MasterTableView.GetColumn("entered_pos_code").Visible = True
                rgClaimLines.MasterTableView.GetColumn("entered_tos_code").Visible = True
                rgClaimLines.MasterTableView.GetColumn("entered_mod_code").Visible = True
                rgClaimLines.MasterTableView.GetColumn("pos_desc").Visible = True
                rgClaimLines.MasterTableView.GetColumn("tos_desc").Visible = True
                rgClaimLines.MasterTableView.GetColumn("mod_desc").Visible = True
                rgClaimLines.MasterTableView.GetColumn("dx_sequence").Visible = True
                rgClaimLines.MasterTableView.GetColumn("remark_code").Visible = True
                lblRemarkdescCode.Visible = True
                rtbRemarkDescCode.Visible = True
                lblPOS.Visible = True
                rtbPOS.Visible = True
                lblTOS.Visible = True
                rtbTOS.Visible = True
                lblMod.Visible = True
                rtbMod.Visible = True
                lblInjury.Visible = True
                rtbInjury.Visible = True
            ElseIf hfFrmTypCode.Value = "REFUND" Then
                rtsForms.FindTabByValue("ClaimsLinesRefund").Visible = True
                rtsForms.FindTabByValue("ClaimsLines").Visible = False
                rtsForms.FindTabByValue("Adjustment").Visible = False
            ElseIf hfFrmTypCode.Value = "DENTAL" Then
                ''arrange_dental_fields
                rgClaimLines.MasterTableView.GetColumn("toh_id").Visible = True
                rgClaimLines.MasterTableView.GetColumn("sur_id").Visible = True
                lblTooth.Visible = True
                rtbTooth.Visible = True
                lblSurface.Visible = True
                rtbSurface.Visible = True
            ElseIf hfFrmTypCode.Value = "HRAPLUS" Then
                lblInjury.Visible = True
                rtbInjury.Visible = True
            End If

            'manage_tab Pending
            If hfFrmTypCode.Value = "FLEX" Then
                trflxBen.Visible = True
                trMiddleSection.Visible = False
                tblPatientInfo.Visible = False
                rbProvNetwork.Visible = False
                trRefund.Visible = False
                lblFacility.Visible = False
                rcbFacility.Visible = False
                rcbProviderName.Width = 615
                rcbBillingAddress.Width = 770
                rcbBenefit.TabIndex = 4
                rcbProvider.TabIndex = 5
                imgProvider.TabIndex = 6
                rcbProviderName.TabIndex = 7
                rcbBillingAddress.TabIndex = 8
                rdpFlxRcvDate.DateInput.TabIndex = 9
                cbflxSignOnFile.TabIndex = 10
                rcbflxPayment.TabIndex = 11
                rtbFlxPatientACC.TabIndex = 12
                rntbflxTotCharge.TabIndex = 13
                rtbFYI.TabIndex = 14
                rdpAgingDate.DateInput.TabIndex = 15
                rcbSourceType.TabIndex = 16
                If imgSave.Visible <> False Then
                    imgSave.TabIndex = 17
                    imgCancel.TabIndex = 18
                End If
            ElseIf hfFrmTypCode.Value = "REFUND" Then
                rcbProviderName.Width = 585
                trflxBen.Visible = False
                trMiddleSection.Visible = False
                tblPatientInfo.Visible = False
                rbProvNetwork.Visible = False
                trFlx.Visible = False
                tr_Flx.Visible = False
                lblFacility.Visible = False
                rcbFacility.Visible = False
                rcbBillingAddress.Width = 740
                rtbFYI.Width = 740
                rcbProvider.TabIndex = 4
                imgProvider.TabIndex = 5
                rcbProviderName.TabIndex = 6
                rcbBillingAddress.TabIndex = 7
                rdpRefundRecvdDate.DateInput.TabIndex = 8
                rntbRefundTotalCharge.TabIndex = 9
                rtbRefClm.TabIndex = 10
                rtbFYI.TabIndex = 11
                rdpAgingDate.DateInput.TabIndex = 12
                rcbSourceType.TabIndex = 13
                If imgSave.Visible <> False Then
                    imgSave.TabIndex = 14
                    imgCancel.TabIndex = 15
                End If
            Else
                trflxBen.Visible = False
                trFlx.Visible = False
                trRefund.Visible = False
                tr_Flx.Visible = False

                rdpReceivedDate.DateInput.TabIndex = 4
                rdpRepricedDate.DateInput.TabIndex = 5
                rcbReprNetwork.TabIndex = 6
                rcbRefPhy.TabIndex = 7
                imgRefPhy.TabIndex = 8
                rcbRefProviderName.TabIndex = 9
                rcbPrecert.TabIndex = 10
                rtbPatientAccNum.TabIndex = 11
                rntbTotCharge.TabIndex = 12
                rntbTotRepriced.TabIndex = 13
                rcbPayment.TabIndex = 14
                rntbAmountPaid.TabIndex = 15
                rcbProvider.TabIndex = 16
                imgProvider.TabIndex = 17
                rcbProviderName.TabIndex = 18
                rcbBillingAddress.TabIndex = 19
                rcbFacility.TabIndex = 20
                rtbFYI.TabIndex = 21
                rdpAgingDate.DateInput.TabIndex = 22
                rcbSourceType.TabIndex = 23
                If imgSave.Visible <> False Then
                    imgSave.TabIndex = 24
                    imgCancel.TabIndex = 25
                End If
            End If
            If hfClmHdrId.Value = "" Then
                imgSave.ToolTip = "Save"
            End If
            PageRestrictions()

            If hfClmHdrId.Value = "" Then
                rdpClaimDate.SelectedDate = DateAndTime.Now.Date
            End If

            rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))

            Session("connectionObject") = con
            Session("connectionObject").Open()
            Session("transObject") = Session("connectionObject").BeginTransaction()
            Session("connectionObjectProcess") = conProcess
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()

        End If

        hfSaveChanges.Value = ""
        hfNewButton.Value = ""

        If rcbPatientSSN.Text <> "" Or rcbInsured.Text <> "" Then
            If hfOtherCoverageVisiblity.Value = "true" Then
                tdOtherCoverage.Attributes.Add("style", "display:inline")
                tdOtherCoveragealternate.Attributes.Add("style", "display:none")
            ElseIf hfOtherCoverageVisiblity.Value = "false" Then
                tdOtherCoverage.Attributes.Add("style", "display:none")
                tdOtherCoveragealternate.Attributes.Add("style", "display:inline")
            End If
        Else
            tdOtherCoverage.Attributes.Add("style", "display:none")
            tdOtherCoveragealternate.Attributes.Add("style", "display:inline")
        End If


        If rbtnReject.Visible = True Then
            rcbGroup = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
            TryCast(ucGroupForGrid.FindControl("hfGrpUniversity"), HiddenField).Value = "N"
            rcbGroup.OnClientSelectedIndexChanged = "rcbGroupSelectedIndexChanged"
            rcbGroup.OnClientDropDownClosed = "rcbGroupOnClientDropDownClosed"
            rcbGroup.TabIndex = "702"
        End If
        rwDTLClaim.VisibleOnPageLoad = False

        rbRMIDetCancel.Attributes.Add("onkeydown", String.Format("javascript: return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))


        If hfLoadUserControl.Value = "STUDENT_INSURANCE" Then
            Dim ucInsuranceInfoClient As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucInsuranceInfoClient.ascx"), Web.UI.UserControl)
            TryCast(ucInsuranceInfoClient.FindControl("hfStudentid"), HiddenField).Value = hfStuId.Value
            If hfGrpId.Value = "" Then
                TryCast(ucInsuranceInfoClient.FindControl("hfSelectedGrpID"), HiddenField).Value = "0"
            Else
                TryCast(ucInsuranceInfoClient.FindControl("hfSelectedGrpID"), HiddenField).Value = hfGrpId.Value
            End If

            TryCast(ucInsuranceInfoClient.FindControl("hfAddInsurance"), HiddenField).Value = "No"
            TryCast(ucInsuranceInfoClient.FindControl("hfFrontFileName"), HiddenField).Value = ""
            TryCast(ucInsuranceInfoClient.FindControl("hfIFrontFileName"), HiddenField).Value = ""
            TryCast(ucInsuranceInfoClient.FindControl("hfBackFileName"), HiddenField).Value = ""
            TryCast(ucInsuranceInfoClient.FindControl("hfIBackFileName"), HiddenField).Value = ""
            TryCast(ucInsuranceInfoClient.FindControl("hfFrontFileBase64"), HiddenField).Value = ""
            TryCast(ucInsuranceInfoClient.FindControl("hfBackFileBase64"), HiddenField).Value = ""
            TryCast(ucInsuranceInfoClient.FindControl("hfStudentInfo"), HiddenField).Value = ""
            TryCast(ucInsuranceInfoClient.FindControl("hfFoundStudentInfo"), HiddenField).Value = ""
            Dim divStudentIns As Control = TryCast(rwStudentInsurance.Controls(0).FindControl("divstudentIns"), Control)
            divStudentIns.Controls.Add(ucInsuranceInfoClient)
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {BindEligibility(); }, 100);", True)
        ElseIf hfLoadUserControl.Value = "NOTES" Then
            Dim ucClientNotes As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucClientNotes.ascx"), Web.UI.UserControl)
            ucClientNotes.ID = "userControlNotes"
            If hfClmHdrId.Value <> "" Then
                TryCast(ucClientNotes.FindControl("hfExecFlag"), HiddenField).Value = "N"
                TryCast(ucClientNotes.FindControl("hfContextId"), HiddenField).Value = "CLM_HDR_ID"
                TryCast(ucClientNotes.FindControl("hfClmHdrID"), HiddenField).Value = hfClmHdrId.Value
                TryCast(ucClientNotes.FindControl("hfPtyID"), HiddenField).Value = hfPatientPtyID.Value
                TryCast(ucClientNotes.FindControl("hfGrpID"), HiddenField).Value = hfGrpId.Value
                TryCast(ucClientNotes.FindControl("hfProviderPtyId"), HiddenField).Value = hfProvPtyId.Value
                divNotes.Controls.Add(ucClientNotes)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Changes have not been saved, therefore not able to call Notes...")
            End If

        ElseIf hfLoadUserControl.Value = "ACCUM_QUERY" Then
            Dim ucAccumulatorQuery As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucAccumulatorQuery.ascx"), Web.UI.UserControl)
            If hfPatientPtyID.Value <> "" Then
                TryCast(ucAccumulatorQuery.FindControl("hfAccumPtyID"), HiddenField).Value = hfPatientPtyID.Value
                TryCast(ucAccumulatorQuery.FindControl("rbFind"), RadButton).Enabled = False
                TryCast(ucAccumulatorQuery.FindControl("rbSearch"), RadButton).Enabled = False
                Dim divAccumQuery As Control = TryCast(rwAccumulator.Controls(0).FindControl("divAccumQuery"), Control)
                divAccumQuery.Controls.Add(ucAccumulatorQuery)
            End If
        ElseIf hfLoadUserControl.Value = "INJURY" Then
            ' hfPatientPtyID,hfEditable Added by Sangeetha K(08-21-2019)
            Dim ucInjuryDetails As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucInjuryDetails.ascx"), Web.UI.UserControl)
            divInjury.Controls.Add(ucInjuryDetails)
            TryCast(ucInjuryDetails.FindControl("hfPatientPtyID"), HiddenField).Value = hfPatientPtyID.Value
            TryCast(ucInjuryDetails.FindControl("hfEditable"), HiddenField).Value = isEditable.Value

            ' BtnInjury Added by Sangeetha K(08-21-2019)
            If hfBtnInjury.Value.Split("|")(0) = "BtnInjury" Then
                ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {InjuryIncident_OnClientClick(); }, 100);", True)
            End If
        ElseIf hfLoadUserControl.Value = "NETWORK" Then
            Dim ucClaimNetwork As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucClaimNetwork.ascx"), Web.UI.UserControl)
            divNetwork.Controls.Add(ucClaimNetwork)
        ElseIf hfLoadUserControl.Value = "OTHER_RMI" Then
            Dim ucClaimOtherRMI As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucClaimOtherRMI.ascx"), Web.UI.UserControl)
            TryCast(ucClaimOtherRMI.FindControl("hfClaimHdrId"), HiddenField).Value = hfClmHdrId.Value
            TryCast(ucClaimOtherRMI.FindControl("hfPatientPtyID"), HiddenField).Value = hfPatientPtyID.Value
            TryCast(ucClaimOtherRMI.FindControl("hfRMIMemberName"), HiddenField).Value = rcbMember.Text
            divOtherRMI.Controls.Add(ucClaimOtherRMI)
        ElseIf hfLoadUserControl.Value = "ADJUST" Then
            Dim ucClaimsAdjustment As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucClaimsAdjustment.ascx"), Web.UI.UserControl)
            divClaimsAdjustment.Controls.Add(ucClaimsAdjustment)
        ElseIf hfLoadUserControl.Value = "EDI_LINES" Then
            Dim ucClaimsEDILines As Web.UI.UserControl = DirectCast(Page.LoadControl("~/Tools/ucClaimsEDILines.ascx"), Web.UI.UserControl)
            divClaimsEDILines.Controls.Add(ucClaimsEDILines)
        End If

        rtbClaimRef.Focus()
    End Sub
    'CLAIM HDRS
    Protected Sub rtsForms_TabClick(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadTabStripEventArgs) Handles rtsForms.TabClick
        If rtsForms.SelectedTab.Value = "Diagnosis" Then
            ''Diagnosis
            If hfClmHdrId.Value <> "" Then
                If hfDiagnosisInitialLoad.Value = "YES" Then
                    rgClaimDiagnosis.DataSourceID = sdsClaimDiagnosis.ID
                    rgClaimDiagnosis.Rebind()
                    hfDiagnosisInitialLoad.Value = "NO"
                End If
            End If

        ElseIf rtsForms.SelectedTab.Value = "DiagnosisNew" Then
            'DiagnosisNew
            If hfClmHdrId.Value <> "" Then
                If hfDiagnosisNewInitialLoad.Value = "YES" Then
                    rgDiagnosis.DataSourceID = sdsClaimDiagnosisNew.ID
                    rgProcedures.DataSourceID = sdsProcedures.ID
                    rgDiagnosis.Rebind()
                    rgProcedures.Rebind()
                    hfDiagnosisNewInitialLoad.Value = "NO"
                End If
            End If
        ElseIf rtsForms.SelectedTab.Value = "ClaimsLines" Then
            ''Claim Lines
            If hfBtnDisply.Value = "Y" Then
                rbAuthorize.Visible = True
                rbUnAuthorize.Visible = True
                rbTrialEOB.Visible = True
                rbComment.Enabled = False
                rbAutoCode.Enabled = False
                rcbAccLevel.Enabled = False
                rbProcess.Enabled = False
            Else
                rbAuthorize.Visible = False
                rbUnAuthorize.Visible = False
                rbTrialEOB.Visible = False
                rbComment.Enabled = True
                rbAutoCode.Enabled = True
                rcbAccLevel.Enabled = True
                rbProcess.Enabled = True
            End If

            ' SearchInjuryImgBtn display changes Added by Sangeetha K(08-21-2019)
            If ((hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "UB92" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "HRAPLUS") And cbOtherAccident.Checked = True) Or hfFrmTypCode.Value = "MEDVIV" Then
                rgClaimLines.MasterTableView.GetColumn("inj_inc_id").Display = True
                rgClaimLines.MasterTableView.GetColumn("SearchInjuryImgBtn").Display = True
            Else
                rgClaimLines.MasterTableView.GetColumn("inj_inc_id").Display = False
                rgClaimLines.MasterTableView.GetColumn("SearchInjuryImgBtn").Display = False

            End If

            ''attachment button disable/enable
            If hfPatientPtyID.Value <> "" Then
                Dim count As String = ""
                Dim attachmentResult As String = l_wsClaims.ManageAttachment(hfPlnPrtID.Value, hfClmHdrId.Value, hfPatientPtyID.Value)
                If (attachmentResult.Split("|")(1) = "SUCCESS") Then
                    count = attachmentResult.Split("|")(0)
                End If
                If imgAttach.Visible = True Then
                    If count = 0 Then
                        imgAttach.Enabled = False
                    Else
                        imgAttach.Enabled = True
                    End If
                End If
                If (hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "UB92" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "HRAPLUS") And cbOtherAccident.Checked = True Then
                    Dim GrpCorporateFlag As String = l_wsClaims.GetSecondaryInsFlag(hfPatientPtyID.Value)
                    If (GrpCorporateFlag.Split("|")(0) = "SUCCESS") Then
                        hfSecInsFlag.Value = GrpCorporateFlag.Split("|")(1)
                    Else
                        RadAjaxManager.GetCurrent(Me.Page).Alert(GrpCorporateFlag.Split("|")(1).Replace("""", "'"))
                    End If
                End If
            End If

            If hfClmHdrId.Value <> "" Then
                If hfClaimsLinesInitialLoad.Value = "YES" Then
                    rgClaimLines.DataSourceID = sdsClaimLines.ID
                    rgProcessPreEx.DataSourceID = sdsProcessPreEx.ID
                    rgClaimLines.Rebind()
                    hfClaimsLinesInitialLoad.Value = "NO"
                End If
            End If
        ElseIf rtsForms.SelectedTab.Value = "ClaimsLinesRefund" Then
            ''ClaimLine-Refund
            If hfClmHdrId.Value <> "" Then
                If hfClaimsLinesRefundInitialLoad.Value = "YES" Then
                    rgClaimLineRefund.DataSourceID = sdsClaimLinesRefund.ID
                    rgClaimLineRefund.Rebind()
                    hfClaimsLinesRefundInitialLoad.Value = "NO"
                End If
            End If
        ElseIf rtsForms.SelectedTab.Value = "Provider" Then
            '' provider
            If rcbPatientSSN.Text = "" Then
                rcbPatientSSN.Focus()
            ElseIf rcbInsured.Text = "" Then
                rcbInsured.Focus()
            Else
                If hfFrmTypCode.Value = "FLEX" Then
                    rcbBenefit.Focus()
                ElseIf hfFrmTypCode.Value = "REFUND" Then
                    rcbProvider.Focus()
                Else
                    rdpReceivedDate.Focus()
                End If
            End If
            If isEditable.Value = "FALSE" Then
                rtbClaimRef.Focus()
            End If

        ElseIf rtsForms.SelectedTab.Value = "AuditInfo" Then
            'Audit Info
            rgAuditInfo.ClientSettings.ClientEvents.OnCommand = "rgAuditInfo_OnCommand"
            rgAuditDetails.ClientSettings.ClientEvents.OnCommand = "rgAuditDetails_OnCommand"
            rgAuditInfo.DataSourceID = sdsAuditInfo.ID
            rgAuditDetails.DataSourceID = sdsAuditDetails.ID
            'Default User procedure Implemented Here
            If hfClmHdrId.Value <> "" Then
                If hfAuditInfoInitialLoad.Value = "YES" Then

                    rgAuditInfo.Rebind()
                    If hfauditHdrEditng.Value = "" Then

                        Try
                            Query = String.Format(" SELECT " &
                                                          "   clm_pkg.get_clm_prv_examiner({0})	  prv_examiner	" &
                                                          "	, clm_pkg.get_clm_prv_preloger({0})   prv_preloger	" &
                                                          "	, clm_pkg.get_clm_audit_type({0})     audit_type	" &
                                                          " , TRIM(TO_CHAR(clm_pkg.get_clm_paid_amt({0}), '999,999,999.99'))   clm_paid_amt" &
                                                  " FROM  " &
                                                          "	DUAL ", hfClmHdrId.Value.ToString)
                            con.Open()
                            cmd = New OracleCommand(Query, con)
                            drClaimssEntry = cmd.ExecuteReader

                            If drClaimssEntry.HasRows Then
                                drClaimssEntry.Read()
                                hfPrvExaminer.Value = drClaimssEntry("prv_examiner").ToString
                                prv_preloger = drClaimssEntry("prv_preloger").ToString
                                hfAuditType.Value = drClaimssEntry("audit_type").ToString
                                hfPaidAmt.Value = drClaimssEntry("clm_paid_amt").ToString
                                drClaimssEntry.Close()
                            End If
                            drClaimssEntry.Dispose()
                        Catch ex As Exception
                            If ex.Message IsNot Nothing Then
                                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                            Else
                                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                            End If
                        Finally
                            drClaimssEntry.Dispose()
                            cmd.Dispose()
                            con.Close()
                        End Try
                    End If
                    Dim prv_preloger_id As String = ""
                    If hfAuditType.Value = "A" Then
                        If hfPrvExaminer.Value <> "" Then
                            Try
                                con.Open()
                                Query = "SELECT ecs_pkg.get_org_usr_id('" & hfPrvExaminer.Value & "')   prv_examiner FROM DUAL"
                                cmd = New OracleCommand(Query, con)
                                rcbOrgUsers.SelectedValue = cmd.ExecuteScalar().ToString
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
                        End If
                    Else
                        If prv_preloger <> "" Then
                            Try
                                con.Open()
                                Query = "SELECT ecs_pkg.get_org_usr_id('" & prv_preloger & "')   prv_preloger_id FROM DUAL"
                                cmd = New OracleCommand(Query, con)
                                prv_preloger_id = cmd.ExecuteScalar().ToString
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
                        End If
                        If prv_preloger_id <> "" Then
                            rcbOrgUsers.SelectedValue = prv_preloger_id
                        End If

                    End If
                    hfAuditInfoInitialLoad.Value = "NO"
                End If
            End If
        ElseIf rtsForms.SelectedTab.Value = "RMI" Then
            'RMI
            rgRMI.ClientSettings.ClientEvents.OnCommand = "rgRMI_OnCommand"
            rgRMI.ClientSettings.ClientEvents.OnGridCreated = "rgRMI_OnGridCreated"
            rgRMI.DataSourceID = sdsRMI.ID
            rgRMIDet.ClientSettings.ClientEvents.OnCommand = "rgRMIDet_OnCommand"
            rgRMIDet.ClientSettings.ClientEvents.OnGridCreated = "rgRMIDet_OnGridCreated"
            rgRMIDet.DataSourceID = sdsRMIDet.ID

            If hfClmHdrId.Value <> "" Then
                If hfRMIInitialLoad.Value = "YES" Then

                    rgRMI.Rebind()
                    If rgRMI.MasterTableView.Items.Count = "0" Then
                        rgRMIDet.Rebind()
                    End If
                    hfRMIInitialLoad.Value = "NO"
                End If
            End If
        ElseIf rtsForms.SelectedTab.Value = "Adjustment" Then
            GetAdjustment()
        End If
        If rtsForms.SelectedTab.Value <> "Provider" Then
            rtbClaimRef.Focus()
        End If
    End Sub

    Private Sub GetBlobDirectory()
        Dim dt As New DataTable
        Try
            con.Open()
            cmd = New OracleCommand("SELECT ecs_pkg.get_blob_dir('PORTAL') BlobPath FROM DUAL", con)

            dt.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
            cmd.ExecuteNonQuery()

            For rowIndex As Integer = 1 To dt.Rows.Count
                If Session("blobDirectory") Is Nothing Then
                    Session("blobDirectory") = dt.Rows(rowIndex - 1)("BlobPath")
                End If
            Next
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            dt.Clear()
            dt.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
    End Sub

    Protected Sub rbtnOK_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnOK.Click
        'Reject Image Procedure Implemented Here
        If hfAttId.Value <> "" Then
            Try
                If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                    Session("connectionObject").Open()
                    Session("transObject") = Session("connectionObject").BeginTransaction()
                End If
                Session("transObject").Commit()
                Session("transObject").Dispose()
                Session("connectionObject").Close()
                con.Open()
                cmd = New OracleCommand("ATT_PKG.REJECT_IMAGE", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_ATT_ID", OracleType.Number).Value = hfAttId.Value

                If rcbGroup.SelectedValue <> "" Then
                    Dim GrpID As Integer = rcbGroup.SelectedValue
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = GrpID
                Else
                    cmd.Parameters.Add("P_GRP_ID", OracleType.Number).Value = DBNull.Value
                End If
                If rcbRejectReason.SelectedValue <> "" Then
                    Dim RejID As Integer = rcbRejectReason.SelectedValue
                    cmd.Parameters.Add("P_ATT_REJ_ID", OracleType.Number).Value = RejID
                Else
                    cmd.Parameters.Add("P_ATT_REJ_ID", OracleType.Number).Value = DBNull.Value
                End If

                cmd.Parameters.Add("P_ATT_COMMENT", OracleType.VarChar).Value = rtbComment.Text
                cmd.ExecuteNonQuery()
                hfAttId.Value = ""
                rtbImgComment.Text = ""
                If hfAttId.Value = "" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("The claim was rejected")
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
        End If
    End Sub

    'Rmi
    Protected Sub rgRMI_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRMI.ItemCommand
        If Not hfSelectedTab.Value = "" Then
            rtsForms.FindTabByValue(hfSelectedTab.Value).Selected = True
            hfSelectedTab.Value = ""
            rmpForms.FindPageViewByID(rtsForms.SelectedTab.PageViewID).Selected = True
            rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                rmikey = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMINo").ToString
            End If
        End If
        If e.CommandName = "RebindGrid" Or e.CommandName = "InitInsert" Or e.CommandName = "Delete" Then
            rmikey = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgRMI.AllowFilteringByColumn = False
            ClearFilterExpression(rgRMI)
            rgRMI.MasterTableView.ClearSelectedItems()
            rgRMIDet.Rebind()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgRMI.ClientSettings.Selecting.AllowRowSelect = False
            rgRMI.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgRMI.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgRMI.ClientSettings.Selecting.AllowRowSelect = True
            rgRMI.ClientSettings.EnablePostBackOnRowClick = True
        End If

        If e.CommandName = "Edit" Then
            hfOthProvAddId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_prov_add_id").ToString()
            hfOthProvPtyId.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("other_prov_pty_id").ToString()
        ElseIf e.CommandName = "InitInsert" Then
            hfOthProvAddId.Value = ""
            hfOthProvPtyId.Value = ""
        End If

        If e.CommandName = "Edit" Then
            l_IsEdit = "Edit"
        End If

        If e.CommandName = "RowClick" Then
            rmikey = ""
            rgRMIDet.Rebind()
        End If

        If e.CommandName = "PerformInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_Recipient_type As String = ""
            Dim l_Rmi_Hdr_Id As String = ""
            Dim l_Examiner_comments As String = ""
            Dim l_Clm_Hdr_Id As String = ""
            Dim l_Other_Prov_Pty_Id As String = ""
            Dim l_Other_Prov_Add_Id As String = ""
            Dim l_mode As String = ""
            Dim l_receiver_org_usr_id As String = ""
            Dim l_status As String = ""
            Dim l_attention As String = ""
            If e.CommandName = "PerformInsert" Then

                l_Recipient_type = TryCast(e.Item.FindControl("rcbRecipient"), RadComboBox).SelectedValue
                l_Rmi_Hdr_Id = ""
                l_Examiner_comments = TryCast(e.Item.FindControl("rtbComments"), RadTextBox).Text
                l_receiver_org_usr_id = ""
                l_Clm_Hdr_Id = hfClmHdrId.Value
                If TryCast(e.Item.FindControl("rcbRMIProvider"), RadComboBox).Text = "" And TryCast(e.Item.FindControl("rcbRMIProviderName"), RadComboBox).Text = "" Then
                    hfOthProvPtyId.Value = ""
                    hfOthProvAddId.Value = ""
                End If
                l_Other_Prov_Pty_Id = hfOthProvPtyId.Value
                l_Other_Prov_Add_Id = hfOthProvAddId.Value
                l_status = TryCast(e.Item.FindControl("rcbRMIStatus"), RadComboBox).SelectedValue
                l_attention = TryCast(e.Item.FindControl("rtbAttention"), RadTextBox).Text
                l_mode = "INSERT"
            End If
            If e.CommandName = "Update" Then
                l_Recipient_type = TryCast(e.Item.FindControl("rcbRecipient"), RadComboBox).SelectedValue
                l_Rmi_Hdr_Id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMINo").ToString()
                l_Examiner_comments = TryCast(e.Item.FindControl("rtbComments"), RadTextBox).Text
                l_receiver_org_usr_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("receiver_org_usr_id").ToString()
                l_Clm_Hdr_Id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_hdr_id").ToString()
                If TryCast(e.Item.FindControl("rcbRMIProvider"), RadComboBox).Text = "" And TryCast(e.Item.FindControl("rcbRMIProviderName"), RadComboBox).Text = "" Then
                    hfOthProvPtyId.Value = ""
                    hfOthProvAddId.Value = ""
                End If
                l_Other_Prov_Pty_Id = hfOthProvPtyId.Value
                l_Other_Prov_Add_Id = hfOthProvAddId.Value
                l_status = TryCast(e.Item.FindControl("rcbRMIStatus"), RadComboBox).SelectedValue
                l_attention = TryCast(e.Item.FindControl("rtbAttention"), RadTextBox).Text
                l_mode = "UPDATE"
            End If
            If e.CommandName = "Delete" Then
                l_Recipient_type = ""
                l_Rmi_Hdr_Id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMINo").ToString()
                l_Examiner_comments = ""
                l_receiver_org_usr_id = ""
                l_Clm_Hdr_Id = ""
                l_Other_Prov_Pty_Id = ""
                l_Other_Prov_Add_Id = ""
                l_status = ""
                l_attention = ""
                l_mode = "DELETE"
            End If
            RMIHdr_Insert_Update_Delete(l_Recipient_type, l_Rmi_Hdr_Id, l_Examiner_comments, l_receiver_org_usr_id, l_Clm_Hdr_Id, l_Other_Prov_Pty_Id, l_Other_Prov_Add_Id, l_status, l_attention, l_mode)
        End If
        'To hide & show Filter
        If e.CommandName = "ShowFilter" Then
            rgRMI.AllowFilteringByColumn = True
            ClearFilterExpression(rgRMI)
            rgRMI.Rebind()
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRMI.AllowFilteringByColumn = False
            rgRMI.Rebind()
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRMI)
        End If
    End Sub

    Protected Sub rgRMI_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRMI.ItemDataBound

        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim cmdItem As GridCommandItem = DirectCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        If l_IsEdit <> "Edit" Then
            ''module level -  manage_edit Producre
            If hfRMIEditng.Value = "disable" Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "RMI"
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
            End If
            '' module component Level - Manage Detail edit event
            If (rcbStatus.Text = "ADJUDICATE" And hfCompleteFlag.Value = "N") Or (rcbStatus.Text = "PAY" Or rcbStatus.Text = "PAID") Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = True
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Visible = True
                lnkAddBtn.Text = "RMI"
                lnkAddBtn.OnClientClick = "return true"
                lnkAddBtn.Style.Add("Cursor", "")
            Else
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkAddBtn.Text = "RMI"
                lnkAddBtn.OnClientClick = "return false"
                lnkAddBtn.Style.Add("Cursor", "default")
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If Not e.Item.IsInEditMode Then
                ''module level -  manage_edit Producre
                If hfRMIEditng.Value = "disable" Then
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
                '' module component Level - Manage Detail edit event
                If DataBinder.Eval(dataItem.DataItem, "status").ToString <> "NEW" And DataBinder.Eval(dataItem.DataItem, "status").ToString <> "HOLD" Then
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                Else
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = True
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = True
                End If
            End If

            'hide edit and delete imagebutton while editing
            If rgRMI.EditIndexes.Count > 0 Or rgRMI.MasterTableView.IsItemInserted Then
                Dim imgEdit As ImageButton = TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton)
                If Not e.Item.IsInEditMode Then
                    imgEdit.Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
                DirectCast(dataItem.FindControl("imgView"), ImageButton).Visible = False
            End If

            '' hide add button and show edited field
            If e.Item.IsInEditMode And e.Item.OwnerTableView.IsItemInserted = False Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.Text = "Edit RMI : " + DataBinder.Eval(e.Item.DataItem, "RMINo").ToString
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            'hide add button after clicking add new button
            If e.Item.OwnerTableView.IsItemInserted Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                Dim lnkinsBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
                lnkinsBtn.OnClientClick = "return false"
                lnkinsBtn.Style.Add("Cursor", "default")
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And rgRMI.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbComments As RadTextBox = TryCast(edititem("comments").FindControl("rtbComments"), RadTextBox)
                hfRecipient.Value = TryCast(edititem("recipient").FindControl("rcbRecipient"), RadComboBox).SelectedItem.Text
                rtbComments.Focus()
                TryCast(edititem.FindControl("PerformInsertButton"), ImageButton).TabIndex = 207
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 208
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgRMI.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbComments As RadTextBox = TryCast(edititem("comments").FindControl("rtbComments"), RadTextBox)
                hfRecipient.Value = TryCast(edititem("recipient").FindControl("rcbRecipient"), RadComboBox).Text
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 207
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 208
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            If e.Item.ItemIndex >= 0 Then
                Dim imgView As ImageButton = TryCast(e.Item.FindControl("imgView"), ImageButton)
                imgView.Attributes.Add("onclick", String.Format("javascript: return imgRMIView_OnClientClick('{0}','{1}');", e.Item.ItemIndex, e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("RMINo").ToString()))
            End If

        End If

    End Sub

    Protected Sub rgRMIDet_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgRMIDet.ItemCommand
        'To hide & show Filter
        If e.CommandName = "ShowFilter" Then
            rgRMIDet.AllowFilteringByColumn = True
            ClearFilterExpression(rgRMIDet)
            rgRMIDet.Rebind()
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "HideFilter"
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf e.CommandName = "RemoveFilter" Then
            rgRMIDet.AllowFilteringByColumn = False
            rgRMIDet.Rebind()
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "ShowFilter"
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
        ElseIf e.CommandName = "ClearFilter" Then
            ClearFilterExpression(rgRMIDet)
        End If

    End Sub

    Protected Sub rgRMIDet_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgRMIDet.ItemDataBound
        Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
        Dim cmdItem As GridCommandItem = DirectCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)

        If l_IsEdit <> "Edit" Then
            ''module level -  manage_edit Producre
            If hfRMIDetailEditng.Value = "disable" Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lblAddRMIDet"), Label).Visible = True
            End If
            '' module component Level - Manage Detail edit event
            If (rcbStatus.Text = "ADJUDICATE" And hfCompleteFlag.Value = "N") Or (rcbStatus.Text = "PAY" Or rcbStatus.Text = "PAID") Then
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = True
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Visible = True
                DirectCast(cmdItem.FindControl("lblAddRMIDet"), Label).Visible = False
            Else
                DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton).Visible = False
                DirectCast(cmdItem.FindControl("lblAddRMIDet"), Label).Visible = True
            End If
        End If

        If TypeOf e.Item Is GridDataItem Then
            If Not e.Item.IsInEditMode Then
                ''module level -  manage_edit Producre
                If hfRMIDetailEditng.Value = "disable" Then
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                End If
                '' module component Level - Manage Detail edit event
                If rgRMI.MasterTableView.Items.Item(rgRMI.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("status").ToString <> "NEW" And rgRMI.MasterTableView.Items.Item(rgRMI.SelectedItems.Item(0).ItemIndex).GetDataKeyValue("status").ToString <> "HOLD" Then
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = False
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = False
                Else
                    TryCast(dataItem("EditCommandColumn").Controls(0), ImageButton).Visible = True
                    TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).Visible = True
                End If
            End If
        End If

    End Sub

    Protected Sub rgRMI_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgRMI.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRMI_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgRMI.ItemInserted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInInsertMode = True
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRMI_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgRMI.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.KeepInEditMode = True
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgRMI_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRMI.PreRender

        If rmikey = "" Then
            If rgRMI.Items.Count > 0 And rgRMI.EditIndexes.Count = 0 And Not rgRMI.MasterTableView.IsItemInserted And rgRMI.SelectedIndexes.Count = 0 Then
                rgRMI.Items(0).Selected = True
                rgRMI.SelectedIndexes.Add(0)
                rgRMI.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgRMI.MasterTableView.FindItemByKeyValue("RMINo", Convert.ToDecimal(rmikey)) IsNot Nothing Then
                rgRMI.MasterTableView.FindItemByKeyValue("RMINo", Convert.ToDecimal(rmikey)).Selected = True
                rgRMI.MasterTableView.FindItemByKeyValue("RMINo", Convert.ToDecimal(rmikey)).FireCommandEvent("RowClick", "")
            End If
        End If

        If rgRMI.EditIndexes.Count = 1 Or rgRMI.MasterTableView.IsItemInserted Then
            rgRMI.ClientSettings.Selecting.AllowRowSelect = False
            rgRMI.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgRMI.AllowFilteringByColumn Then
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRMI.AllowFilteringByColumn Then
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRMI.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If

    End Sub

    Protected Sub rgRMIDet_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgRMIDet.PreRender
        If hfRMIDetRowSelect.Value = "" Then
            If rgRMIDet.MasterTableView.Items.Count > 0 And rgRMIDet.SelectedIndexes.Count = 0 Then
                rgRMIDet.Items(0).Selected = True
                rgRMIDet.SelectedIndexes.Add(0)
            End If
        Else
            If rgRMIDet.MasterTableView.FindItemByKeyValue("rmi_dtl_id", Convert.ToDecimal(hfRMIDetRowSelect.Value)) IsNot Nothing Then
                rgRMIDet.MasterTableView.FindItemByKeyValue("rmi_dtl_id", Convert.ToDecimal(hfRMIDetRowSelect.Value)).Selected = True
                hfRMIDetRowSelect.Value = ""
            ElseIf rgRMIDet.MasterTableView.Items.Count > 0 Then
                rgRMIDet.Items(0).Selected = True
                rgRMIDet.SelectedIndexes.Add(0)
            End If
        End If

        If rgRMIDet.AllowFilteringByColumn Then
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Hide Filter"
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "RemoveFilter"
        ElseIf Not rgRMIDet.AllowFilteringByColumn Then
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).CommandName = "ShowFilter"
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgShowFilter"), LinkButton).Text = "Show Filter"
            TryCast(rgRMIDet.MasterTableView.GetItems(GridItemType.CommandItem)(0).FindControl("lnkImgClearFilter"), LinkButton).Visible = False
        End If
    End Sub

    Protected Sub RMIHdr_Insert_Update_Delete(ByVal Recipient_type As String, ByVal Rmi_Hdr_Id As String, ByVal Examiner_comments As String, ByVal receiver_org_usr_id As String, ByVal Clm_Hdr_Id As String, ByVal Other_Prov_Pty_Id As String, ByVal Other_Prov_Add_Id As String, ByVal l_status As String, ByVal l_attention As String, ByVal mode As String)
        Dim RmiHdrId As New OracleParameter
        Try
            con.Open()
            cmd = New OracleCommand("Backst_claim_pkg.mng_clm_rmi_hdrs", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_RECIPIENT_TYPE", OracleType.VarChar, 20).Value = Recipient_type
            RmiHdrId = New OracleParameter("P_RMI_HDR_ID", OracleType.Char, 40)
            RmiHdrId.Direction = ParameterDirection.InputOutput
            If Rmi_Hdr_Id = "" Then
                RmiHdrId.Value = DBNull.Value
            Else
                RmiHdrId.Value = Rmi_Hdr_Id
            End If
            cmd.Parameters.Add(RmiHdrId)
            cmd.Parameters.Add("P_EXAMINER_COMMENTS", OracleType.VarChar, 255).Value = IIf(Examiner_comments <> "", Examiner_comments, DBNull.Value)
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = l_status
            cmd.Parameters.Add("P_RECEIVER_ORG_USR_ID", OracleType.VarChar, 10).Value = receiver_org_usr_id
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 10).Value = Clm_Hdr_Id
            cmd.Parameters.Add("P_OTHER_PROV_PTY_ID", OracleType.VarChar, 10).Value = IIf(Other_Prov_Pty_Id <> "", Other_Prov_Pty_Id, DBNull.Value)
            cmd.Parameters.Add("P_OTHER_PROV_ADD_ID", OracleType.VarChar, 10).Value = IIf(Other_Prov_Add_Id <> "", Other_Prov_Add_Id, DBNull.Value)
            cmd.Parameters.Add("P_RMI_ATTENTION", OracleType.VarChar, 60).Value = IIf(l_attention <> "", l_attention, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 45).Value = mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            RmiHdrId.Value = RmiHdrId.Value.ToString().Trim()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If mode = "INSERT" Or mode = "UPDATE" Then
                    rmikey = RmiHdrId.Value.ToString
                End If
                ValidateDXandRMI()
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

    Protected Sub btnRMI_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRMI.Click
        Dim FileName As String = hfParam.Value
        hfParam.Value = ""
        TelerikReport.ShowBlobDirFile(FileName)
    End Sub

    Protected Sub imgSave_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)

        Dim mode As String = String.Empty
        If hfClmHdrId.Value = "" Then
            mode = "INSERT"
        Else
            mode = "UPDATE"
        End If
        If rcbRefPhy.Text = "" And rcbRefProviderName.Text = "" Then
            hfRefPtyId.Value = ""
        End If

        If rcbReprNetwork.Text = "" Then
            hfReprNetwork.Value = ""
        End If

        If rcbProvider.Text = "" And rcbProviderName.Text = "" Then
            hfProvPtyId.Value = ""
            hfBillingAddId.Value = ""
            hfFacilityAddId.Value = ""
        End If

        If rcbPrecert.Text = "" Then
            hfPreCertId.Value = ""
        End If

        Dim clmHdrId, ClaimRef As New OracleParameter
        If Session("connectionObject").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                Session("connectionObject").Open()
                Session("transObject") = Session("connectionObject").BeginTransaction()
            End If
            Try
                cmd = New OracleCommand("BACKST_CLAIM_PKG.MNG_CLAIM_HDRS", Session("connectionObject"))
                cmd.Transaction = Session("transObject")
                cmd.CommandType = Data.CommandType.StoredProcedure
                clmHdrId = New OracleParameter("P_CLM_HDR_ID", OracleType.Number, 10)
                clmHdrId.Direction = ParameterDirection.InputOutput

                ClaimRef = New OracleParameter("P_CLAIM_REF", OracleType.Char, 40)
                ClaimRef.Direction = Data.ParameterDirection.InputOutput

                If hfClmHdrId.Value = "" Then
                    clmHdrId.Value = DBNull.Value
                Else
                    clmHdrId.Value = hfClmHdrId.Value
                End If
                cmd.Parameters.Add(clmHdrId)

                If hfClmHdrId.Value = "" Then
                    ClaimRef.Value = DBNull.Value
                Else
                    ClaimRef.Value = rtbClaimRef.Text
                End If
                cmd.Parameters.Add(ClaimRef)

                cmd.Parameters.Add("P_CLAIM_DATE", OracleType.DateTime).Value = Format(rdpClaimDate.SelectedDate, "dd-MMM-yyyy")

                If hfFrmTypCode.Value = "FLEX" Or hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_AUTO_ACCIDENT", OracleType.VarChar, 1).Value = "N"
                Else
                    cmd.Parameters.Add("P_AUTO_ACCIDENT", OracleType.VarChar, 1).Value = IIf(cbAutoAccident.Checked = True, "Y", "N")
                End If

                If hfFrmTypCode.Value = "FLEX" Or hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_EMPLOYMENT_RELATED", OracleType.VarChar, 1).Value = "N"
                Else
                    cmd.Parameters.Add("P_EMPLOYMENT_RELATED", OracleType.VarChar, 1).Value = IIf(cbEmpRelated.Checked = True, "Y", "N")
                End If

                If hfFrmTypCode.Value = "FLEX" Or hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_OTHER_ACCIDENT", OracleType.VarChar, 1).Value = "N"
                Else
                    cmd.Parameters.Add("P_OTHER_ACCIDENT", OracleType.VarChar, 1).Value = IIf(cbOtherAccident.Checked = True, "Y", "N")
                End If

                If hfFrmTypCode.Value = "FLEX" Or hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_ANOTHER_HEALTH_PLAN", OracleType.VarChar, 1).Value = "N"
                Else
                    cmd.Parameters.Add("P_ANOTHER_HEALTH_PLAN", OracleType.VarChar, 1).Value = IIf(cbAnotherPlan.Checked = True, "Y", "N")
                End If

                If hfFrmTypCode.Value = "FLEX" Then
                    cmd.Parameters.Add("P_SIGNATURE_ON_FILE", OracleType.VarChar, 1).Value = IIf(cbflxSignOnFile.Checked = True, "Y", "N")
                ElseIf hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_SIGNATURE_ON_FILE", OracleType.VarChar, 1).Value = "Y"
                Else
                    cmd.Parameters.Add("P_SIGNATURE_ON_FILE", OracleType.VarChar, 1).Value = IIf(cbSignOnFile.Checked = True, "Y", "N")
                End If

                If hfFrmTypCode.Value = "FLEX" Then
                    cmd.Parameters.Add("P_PATIENT_AC_NUM", OracleType.VarChar, 30).Value = IIf(rtbFlxPatientACC.Text = "", DBNull.Value, rtbFlxPatientACC.Text)
                ElseIf hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_PATIENT_AC_NUM", OracleType.VarChar, 30).Value = IIf(rtbRefClm.Text = "", DBNull.Value, rtbRefClm.Text)
                Else
                    cmd.Parameters.Add("P_PATIENT_AC_NUM", OracleType.VarChar, 30).Value = IIf(rtbPatientAccNum.Text = "", DBNull.Value, rtbPatientAccNum.Text)
                End If

                If hfFrmTypCode.Value = "FLEX" Then
                    cmd.Parameters.Add("P_ACCEPT_ASSIGNMENT", OracleType.VarChar, 1).Value = rcbflxPayment.SelectedValue
                Else
                    cmd.Parameters.Add("P_ACCEPT_ASSIGNMENT", OracleType.VarChar, 1).Value = rcbPayment.SelectedValue
                End If

                If hfFrmTypCode.Value = "FLEX" Then
                    cmd.Parameters.Add("P_TOTAL_CHARGE", OracleType.Number, 30).Value = rntbflxTotCharge.Text
                ElseIf hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_TOTAL_CHARGE", OracleType.Number, 30).Value = rntbRefundTotalCharge.Text
                Else
                    cmd.Parameters.Add("P_TOTAL_CHARGE", OracleType.Number, 30).Value = rntbTotCharge.Text
                End If

                cmd.Parameters.Add("P_AMOUNT_PAID", OracleType.Number, 30).Value = IIf(rntbAmountPaid.Text = "", DBNull.Value, rntbAmountPaid.Text)

                If hfFrmTypCode.Value = "FLEX" Then
                    cmd.Parameters.Add("P_RECEIVED_DATE", OracleType.DateTime).Value = Format(rdpFlxRcvDate.SelectedDate, "dd-MMM-yyyy")
                ElseIf hfFrmTypCode.Value = "REFUND" Then
                    cmd.Parameters.Add("P_RECEIVED_DATE", OracleType.DateTime).Value = Format(rdpRefundRecvdDate.SelectedDate, "dd-MMM-yyyy")
                Else
                    cmd.Parameters.Add("P_RECEIVED_DATE", OracleType.DateTime).Value = Format(rdpReceivedDate.SelectedDate, "dd-MMM-yyyy")
                End If

                If Not rdpRepricedDate.SelectedDate Is Nothing Then
                    cmd.Parameters.Add("P_REPRICED_DATE", OracleType.DateTime).Value = Format(rdpRepricedDate.SelectedDate, "dd-MMM-yyyy")
                Else
                    cmd.Parameters.Add("P_REPRICED_DATE", OracleType.DateTime).Value = DBNull.Value
                End If

                If mode = "INSERT" Then
                    cmd.Parameters.Add("P_COMPLETE_FLAG", OracleType.VarChar, 3).Value = "N"
                ElseIf mode = "UPDATE" Then
                    cmd.Parameters.Add("P_COMPLETE_FLAG", OracleType.VarChar, 3).Value = hfCompleteFlag.Value
                End If

                If hfFrmTypCode.Value = "DENTAL" Then
                    cmd.Parameters.Add("P_PROCESS_METHOD", OracleType.VarChar, 1).Value = rcbType.SelectedValue
                Else
                    cmd.Parameters.Add("P_PROCESS_METHOD", OracleType.VarChar, 1).Value = "A"
                End If

                cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number, 10).Value = hfFrmTypId.Value
                cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number, 10).Value = IIf(hfPatientPtyID.Value = "", DBNull.Value, hfPatientPtyID.Value)
                cmd.Parameters.Add("P_INSURED_PTY_ID", OracleType.Number, 10).Value = IIf(hfInsuredPtyID.Value = "", DBNull.Value, hfInsuredPtyID.Value)
                cmd.Parameters.Add("P_PROVIDER_PTY_ID", OracleType.Number, 10).Value = IIf(hfProvPtyId.Value = "", DBNull.Value, hfProvPtyId.Value)

                cmd.Parameters.Add("P_REFERRING_PTY_ID", OracleType.Number, 10).Value = IIf(hfRefPtyId.Value = "", DBNull.Value, hfRefPtyId.Value)

                cmd.Parameters.Add("P_REPRICE_NET_PTY_ID", OracleType.Number, 10).Value = IIf(hfReprNetwork.Value = "", DBNull.Value, hfReprNetwork.Value)
                If hfInsuredAddId.Value = "0" Or hfInsuredAddId.Value = "" Then
                    cmd.Parameters.Add("P_INSURED_ADD_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_INSURED_ADD_ID", OracleType.Number, 10).Value = hfInsuredAddId.Value
                End If
                If hfPatientAddId.Value = "0" Or hfPatientAddId.Value = "" Then
                    cmd.Parameters.Add("P_PATIENT_ADD_ID", OracleType.Number, 10).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_PATIENT_ADD_ID", OracleType.Number, 10).Value = hfPatientAddId.Value
                End If
                cmd.Parameters.Add("P_FACILITY_ADD_ID", OracleType.Number, 10).Value = IIf(hfFacilityAddId.Value = "", DBNull.Value, hfFacilityAddId.Value)
                cmd.Parameters.Add("P_BILLING_ADD_ID", OracleType.Number, 10).Value = IIf(hfBillingAddId.Value = "", DBNull.Value, hfBillingAddId.Value)
                cmd.Parameters.Add("P_CLM_STA_ID", OracleType.Number, 10).Value = hfClmStaID.Value
                cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = hfCurrentOrgUsrId.Value

                cmd.Parameters.Add("P_PRE_CERT_ID", OracleType.Number, 10).Value = IIf(hfPreCertId.Value = "", DBNull.Value, hfPreCertId.Value)

                cmd.Parameters.Add("P_TOTAL_REPRICED", OracleType.Number, 20).Value = IIf(rntbTotRepriced.Text = "", DBNull.Value, rntbTotRepriced.Text)

                cmd.Parameters.Add("P_FLX_BEN_ID", OracleType.Number, 10).Value = IIf(hfFlexBenID.Value = "", DBNull.Value, hfFlexBenID.Value)

                cmd.Parameters.Add("P_FYI_COMMENT", OracleType.VarChar, 80).Value = IIf(rtbFYI.Text = "", DBNull.Value, rtbFYI.Text)

                If Not rdpAgingDate.SelectedDate Is Nothing Then
                    cmd.Parameters.Add("P_OVERRIDE_AGING_DATE", OracleType.DateTime).Value = Format(rdpAgingDate.SelectedDate, "dd-MMM-yyyy")
                Else
                    cmd.Parameters.Add("P_OVERRIDE_AGING_DATE", OracleType.DateTime).Value = DBNull.Value
                End If

                cmd.Parameters.Add("P_ORIGINAL_SOURCE_TYPE", OracleType.VarChar, 10).Value = rcbSourceType.SelectedValue

                If hfAttId.Value <> "" Then
                    cmd.Parameters.Add("P_CLM_ATT_ID", OracleType.Number, 10).Value = hfAttId.Value
                Else
                    cmd.Parameters.Add("P_CLM_ATT_ID", OracleType.Number, 10).Value = DBNull.Value
                End If

                cmd.Parameters.Add("P_EDI_SOURCE", OracleType.VarChar, 20).Value = IIf(rtbEdiSource.Text = "", DBNull.Value, rtbEdiSource.Text)

                If hfClmHdrId.Value = "" Then
                    cmd.Parameters.Add("P_MODE", OracleType.VarChar, 45).Value = "INSERT"
                Else
                    cmd.Parameters.Add("P_MODE", OracleType.VarChar, 45).Value = "UPDATE"
                End If

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(errMsg)
                cmd.ExecuteNonQuery()
                ClaimRef.Value = ClaimRef.Value.ToString().Trim()
                errMsg.Value = errMsg.Value.ToString().Trim()
                If errMsg.Value.ToString = "SUCCESS" Then
                    If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                        Session("connectionObject").Open()
                        Session("transObject") = Session("connectionObject").BeginTransaction()
                    End If
                    Session("transObject").Commit()
                    Session("transObject").Dispose()
                    Session("connectionObject").Close()
                    rtbImgComment.Text = ""
                    hfAttId.Value = ""
                    hfClmHdrId.Value = clmHdrId.Value.ToString
                    rtbClaimRef.Text = ClaimRef.Value.ToString
                    ValidateDXandRMI()
                    rtsForms.FindTabByValue("Diagnosis").Enabled = True
                    rtsForms.FindTabByValue("DiagnosisNew").Enabled = True
                    rtsForms.FindTabByValue("ClaimsLinesRefund").Enabled = True
                    rtsForms.FindTabByValue("ClaimsLines").Enabled = True
                    rtsForms.FindTabByValue("RMI").Enabled = True
                    rtsForms.FindTabByValue("AuditInfo").Enabled = True
                    rtsForms.FindTabByValue("Adjustment").Enabled = True

                    If Not hfSelectedTab.Value = "" Then
                        rtsForms.FindTabByValue(hfSelectedTab.Value).Selected = True
                        hfSelectedTab.Value = ""
                        rmpForms.FindPageViewByID(rtsForms.SelectedTab.PageViewID).Selected = True
                        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
                    End If

                    If hfOldStatus.Value <> rcbStatus.Text Then
                        PageRestrictions()
                    End If

                    If mode = "INSERT" Then
                        If hfFrmTypCode.Value = "FLEX" Then
                            hfPrevValRecvDate.Value = rdpFlxRcvDate.SelectedDate
                        ElseIf hfFrmTypCode.Value = "REFUND" Then
                            hfPrevValRecvDate.Value = rdpRefundRecvdDate.SelectedDate
                        Else
                            hfPrevValRecvDate.Value = rdpReceivedDate.SelectedDate
                        End If
                        If hfFrmTypCode.Value = "DENTAL" Then
                            rcbType.Enabled = False
                        End If

                    End If

                    ''getting provider fields value
                    hfTotRepriced.Value = rntbTotRepriced.Text
                    If Not rdpRepricedDate.SelectedDate Is Nothing Then
                        hfRepricedDate.Value = rdpRepricedDate.SelectedDate
                    Else
                        hfRepricedDate.Value = ""
                    End If

                    hfCbAnotherPlan.Value = cbAnotherPlan.Checked
                    hfCbAutoAccident.Value = cbAutoAccident.Checked
                    hfCbEmpReltd.Value = cbEmpRelated.Checked
                    hfCbOthrAccident.Value = cbOtherAccident.Checked
                    hfcbSigOnFile.Value = cbSignOnFile.Checked
                    hfcbflxSignOnFile.Value = cbflxSignOnFile.Checked
                    If hfFrmTypCode.Value = "REFUND" And isRefundClm = "True" Then
                        rtsForms.Tabs.FindTabByValue("ClaimsLinesRefund").Selected = True
                        rpvClaimsLinesRefund.Selected = True
                        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
                    End If
                    If hfFrmTypCode.Value = "FLEX" And IsFlex = "True" Then
                        rtsForms.Tabs.FindTabByValue("ClaimsLines").Selected = True
                        rpvClaimsLines.Selected = True
                        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
                    End If
                    If ((hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "MEDVIV") And IsFYI = "True") Then
                        rtsForms.Tabs.FindTabByValue("Diagnosis").Selected = True
                        rpvDiagnosis.Selected = True
                        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
                    ElseIf hfFrmTypCode.Value = "UB92" And IsFYI = "True" Then
                        rtsForms.Tabs.FindTabByValue("DiagnosisNew").Selected = True
                        rpvDiagnosisNew.Selected = True
                        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
                    ElseIf hfFrmTypCode.Value = "DENTAL" And IsFYI = "True" Then
                        rtsForms.Tabs.FindTabByValue("ClaimsLines").Selected = True
                        rpvClaimsLines.Selected = True
                        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
                    ElseIf IsFYI = "True" Then
                        rtsForms.Tabs.FindTabByValue("ClaimsLines").Selected = True
                        rpvClaimsLines.Selected = True
                        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
                    End If

                    rtbClaimRef.Focus()
                    rdpReceivedDate.Attributes.Add("OldValue", Format(rdpReceivedDate.SelectedDate, "MM-dd-yyyy"))
                    rdpRepricedDate.Attributes.Add("OldValue", Format(rdpRepricedDate.SelectedDate, "MM-dd-yyyy"))
                    rcbReprNetwork.Attributes.Add("OldValue", rcbReprNetwork.Text)
                    rcbRefPhy.Attributes.Add("OldValue", rcbRefPhy.Text)
                    rcbPrecert.Attributes.Add("OldValue", rcbPrecert.Text)
                    rtbPreCertDesc.Attributes.Add("OldValue", rtbPreCertDesc.Text)
                    rtbPatientAccNum.Attributes.Add("OldValue", rtbPatientAccNum.Text)
                    rntbTotCharge.Attributes.Add("OldValue", rntbTotCharge.Text)
                    rntbTotRepriced.Attributes.Add("OldValue", rntbTotRepriced.Text)
                    rcbPayment.Attributes.Add("OldValue", rcbPayment.SelectedValue)
                    rntbAmountPaid.Attributes.Add("OldValue", rntbAmountPaid.Text)
                    rcbProvider.Attributes.Add("OldValue", rcbProvider.Text)
                    rcbProviderName.Attributes.Add("OldValue", rcbProviderName.Text)
                    rcbBillingAddress.Attributes.Add("OldValue", rcbBillingAddress.Text)
                    rcbFacility.Attributes.Add("OldValue", rcbFacility.Text)
                    rtbFYI.Attributes.Add("OldValue", rtbFYI.Text)
                    rdpAgingDate.Attributes.Add("OldValue", Format(rdpAgingDate.SelectedDate, "MM-dd-yyyy"))
                    rcbSourceType.Attributes.Add("OldValue", rcbSourceType.SelectedValue)

                    rcbBenefit.Attributes.Add("OldValue", rcbBenefit.Text)
                    rdpFlxRcvDate.Attributes.Add("OldValue", Format(rdpFlxRcvDate.SelectedDate, "MM-dd-yyyy"))
                    rcbflxPayment.Attributes.Add("OldValue", rcbflxPayment.SelectedValue)
                    rtbFlxPatientACC.Attributes.Add("OldValue", rtbFlxPatientACC.Text)
                    rntbflxTotCharge.Attributes.Add("OldValue", rntbflxTotCharge.Text)

                    rdpRefundRecvdDate.Attributes.Add("OldValue", Format(rdpRefundRecvdDate.SelectedDate, "MM-dd-yyyy"))
                    rntbRefundTotalCharge.Attributes.Add("OldValue", rntbRefundTotalCharge.Text)
                    rtbRefClm.Attributes.Add("OldValue", rtbRefClm.Text)



                End If

                If errMsg.Value.ToString <> "SUCCESS" Then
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
            End Try

        End If

    End Sub

    Private Sub getProviderDet()
        'Added Process method

        Dim OrigClmHdrId As String = ""
        Dim add_dtl As New DataTable
        If hfClmHdrId.Value <> "" Then
            Try
                Dim query As String = "SELECT " &
                                               " ch.claim_ref " &
                                               " , TO_CHAR(ch.claim_date,'MM-DD-YYYY')                                                      claim_date" &
                                               " , ch.provider_pty_id " &
                                               " , ch.patient_pty_id " &
                                               " , ch.insured_pty_id " &
                                               " , ch.clm_sta_id " &
                                               " , ch.patient_add_id " &
                                               " , ch.facility_add_id " &
                                               " , ch.billing_add_id " &
                                               " , ch.insured_add_id " &
                                               " , clm_pkg.get_address(ch.insured_add_id)                                                    insured_address" &
                                               " , ch.referring_pty_id " &
                                               " , ch.complete_flag " &
                                               " , ch.acc_lvl_id                                                                             accLvlID " &
                                               " , ch.orig_clm_hdr_id " &
                                               " , ch.process_method" &
                                               " , (SELECT ins_p.fid_ssn FROM parties ins_p WHERE ins_p.pty_id = ch.insured_pty_id)          insured_fid_ssn " &
                                               " , (SELECT ins_p.member_id FROM parties ins_p WHERE ins_p.pty_id = ch.insured_pty_id)        insured_member_id " &
                                               " , (SELECT pat_p.fid_ssn FROM parties pat_p WHERE pat_p.pty_id = ch.patient_pty_id)          patient_fid_ssn " &
                                               " , (SELECT pat_p.member_id FROM parties pat_p WHERE pat_p.pty_id = ch.patient_pty_id)        patient_member_id " &
                                               " , (SELECT cs.clm_sta_code FROM claim_status cs WHERE cs.clm_sta_id=ch.clm_sta_id)           Sta_code" &
                                               " , clm_pkg.get_clm_edi_source(ch.clm_hdr_id)                                                 EdiSource " &
                                               " , SUBSTR(clm_pkg.get_pty_info(ch.insured_pty_id), 1, 255)                                   InsName " &
                                               " ,(SELECT " &
                                               "       DECODE(p.birth_date, NULL, NULL, bil_pkg.get_age_pty(p.pty_id, TRUNC(SYSDATE)) || ' Yrs, ' || clm_pkg.get_relation_info(p.pty_id)) " &
                                               "   FROM 		" &
                                               "       parties p 	" &
                                               "   WHERE	" &
                                               "       p.pty_id = ch.patient_pty_id)                                                          PatientAge	" &
                                               " , clm_pkg.get_address(ch.billing_add_id)                                                     Billaddress " &
                                               " , clm_pkg.get_address(ch.facility_add_id)                                                    Facaddress " &
                                               " , SUBSTR(clm_pkg.get_pty_info(ch.patient_pty_id), 1, 255)                                    patientName " &
                                               " , clm_pkg.get_provider_name(ch.referring_pty_id)                                             refName " &
                                               " , clm_pkg.get_provider_name(ch.provider_pty_id)                                              ProvName " &
                                               " , ch.grp_id " &
                                               " , ch.pre_cert_id " &
                                               " , ch.flx_ben_id" &
                                               " , ch.reprice_net_pty_id" &
                                               " , ch.auto_accident " &
                                               " , ch.other_accident " &
                                               " , ch.Employment_related " &
                                               " , ch.another_health_plan " &
                                               " , ch.signature_on_file " &
                                               " , TO_CHAR(ch.received_date,'MM-DD-YYYY')                                                     received_date" &
                                               " , TO_CHAR(ch.repriced_date,'MM-DD-YYYY')                                                     repriced_date" &
                                               " , (select net_p.pty_num from parties net_p where net_p.pty_id=ch.reprice_net_pty_id)         reprNetwork " &
                                               " , (select ref_p.fid_ssn from parties ref_p where ref_p.pty_id=ch.referring_pty_id)           refSSN " &
                                               " , pc.pre_cert_code " &
                                               " , pc.description                                                                             precertDesc" &
                                               " , ch.patient_ac_num " &
                                               " , ch.total_charge " &
                                               " , ch.total_repriced " &
                                               " , ch.accept_assignment " &
                                               " , ch.amount_paid " &
                                               " , (select prov_p.fid_ssn from parties prov_p where prov_p.pty_id=ch.provider_pty_id)         provSSN " &
                                               " , ch.fyi_comment " &
                                               " , fbt.flx_ben_type " &
                                               " , fbt.description                                                                            flxDesc " &
                                               " , TO_CHAR(ch.override_aging_date,'MM-DD-YYYY')                                               override_aging_date" &
                                               " , ch.original_source_type " &
                                               " , (select stu.stu_id from students stu where stu.pty_id = ch.patient_pty_id)                   Stu_id  " &
                                     " FROM " &
                                               " claim_hdrs ch " &
                                               " LEFT JOIN pre_certs pc on (pc.pre_cert_id=ch.pre_cert_id) " &
                                               " LEFT JOIN flex_benefit_types fbt on (fbt.flx_ben_id=ch.flx_ben_id) " &
                                    " WHERE " &
                                              " frm_typ_id = " & hfFrmTypId.Value & " And clm_hdr_id = " & hfClmHdrId.Value
                con.Open()
                cmd = con.CreateCommand
                cmd.CommandText = query
                add_dtl.Rows.Clear()
                add_dtl.Load(cmd.ExecuteReader, Data.LoadOption.OverwriteChanges)
                cmd.ExecuteReader()

                If add_dtl.Rows.Count > 0 Then
                    ''claim_hdr
                    hfCompleteFlag.Value = add_dtl.Rows(0)("complete_flag").ToString
                    hfPatientPtyID.Value = add_dtl.Rows(0)("patient_pty_id").ToString
                    hfInsuredPtyID.Value = add_dtl.Rows(0)("insured_pty_id").ToString
                    hfPatientAddId.Value = add_dtl.Rows(0)("patient_add_id").ToString
                    hfInsuredAddId.Value = add_dtl.Rows(0)("insured_add_id").ToString
                    rtbAddress.Text = add_dtl.Rows(0)("insured_address").ToString
                    hfClmStaID.Value = add_dtl.Rows(0)("clm_sta_id").ToString
                    hfClmAccLvlID.Value = add_dtl.Rows(0)("accLvlID").ToString
                    rcbStatus.Text = add_dtl.Rows(0)("Sta_code").ToString
                    hfOldStatus.Value = add_dtl.Rows(0)("Sta_code").ToString

                    hfStuId.Value = add_dtl.Rows(0)("Stu_id").ToString

                    rtbEdiSource.Text = add_dtl.Rows(0)("EdiSource").ToString
                    rtbClaimRef.Text = add_dtl.Rows(0)("claim_ref").ToString

                    If add_dtl.Rows(0)("process_method").ToString <> "" Then
                        rcbType.SelectedValue = add_dtl.Rows(0)("process_method").ToString
                    End If

                    rtbAge.Text = add_dtl.Rows(0)("PatientAge").ToString
                    rdpClaimDate.SelectedDate = add_dtl.Rows(0)("claim_date").ToString
                    rcbPatientSSN.Text = add_dtl.Rows(0)("patient_fid_ssn").ToString
                    rtbPatientMemberId.Text = add_dtl.Rows(0)("patient_member_id").ToString
                    rcbInsured.Text = add_dtl.Rows(0)("insured_fid_ssn").ToString
                    rtbInsuredMemberId.Text = add_dtl.Rows(0)("insured_member_id").ToString
                    rcbMember.Text = add_dtl.Rows(0)("patientName").ToString
                    rtbInsuredName.Text = add_dtl.Rows(0)("InsName").ToString
                    hfGrpId.Value = add_dtl.Rows(0)("grp_id").ToString

                    '' Added Vijayalakshmi for getting flex id for benefit code combo box
                    hfFlexBenID.Value = add_dtl.Rows(0)("flx_ben_id").ToString

                    ''Provider
                    hfProvPtyId.Value = add_dtl.Rows(0)("provider_pty_id").ToString
                    hfRefPtyId.Value = add_dtl.Rows(0)("referring_pty_id").ToString
                    hfBillingAddId.Value = add_dtl.Rows(0)("billing_add_id").ToString
                    hfFacilityAddId.Value = add_dtl.Rows(0)("facility_add_id").ToString
                    hfPreCertId.Value = add_dtl.Rows(0)("pre_cert_id").ToString
                    If add_dtl.Rows(0)("flx_ben_type").ToString <> "" Then
                        hfFlexBenID.Value = add_dtl.Rows(0)("flx_ben_id").ToString
                        rcbBenefit.Text = add_dtl.Rows(0)("flx_ben_type").ToString
                    End If
                    rcbBenefit.Attributes.Add("OldValue", add_dtl.Rows(0)("flx_ben_type").ToString)
                    rtbBenefitDesc.Text = add_dtl.Rows(0)("flxDesc").ToString
                    If add_dtl.Rows(0)("auto_accident").ToString = "Y" Then
                        cbAutoAccident.Checked = True
                        hfCbAutoAccident.Value = "True"
                    Else
                        cbAutoAccident.Checked = False
                        hfCbAutoAccident.Value = "False"
                    End If

                    If add_dtl.Rows(0)("other_accident").ToString = "Y" Then
                        cbOtherAccident.Checked = True
                        hfCbOthrAccident.Value = "True"
                    Else
                        cbOtherAccident.Checked = False
                        hfCbOthrAccident.Value = "False"
                    End If

                    If add_dtl.Rows(0)("Employment_related").ToString = "Y" Then
                        cbEmpRelated.Checked = True
                        hfCbEmpReltd.Value = "True"
                    Else
                        cbEmpRelated.Checked = False
                        hfCbEmpReltd.Value = "False"
                    End If

                    If add_dtl.Rows(0)("another_health_plan").ToString = "Y" Then
                        cbAnotherPlan.Checked = True
                        hfCbAnotherPlan.Value = "True"
                    Else
                        cbAnotherPlan.Checked = False
                        hfCbAnotherPlan.Value = "False"
                    End If

                    If add_dtl.Rows(0)("signature_on_file").ToString = "Y" Then
                        cbSignOnFile.Checked = True
                        hfcbSigOnFile.Value = "True"
                    Else
                        cbSignOnFile.Checked = False
                        hfcbSigOnFile.Value = "False"
                    End If

                    rdpReceivedDate.SelectedDate = add_dtl.Rows(0)("received_date").ToString
                    rdpReceivedDate.Attributes.Add("OldValue", add_dtl.Rows(0)("received_date").ToString)
                    If add_dtl.Rows(0)("repriced_date").ToString <> "" Then
                        rdpRepricedDate.SelectedDate = add_dtl.Rows(0)("repriced_date").ToString
                        hfRepricedDate.Value = add_dtl.Rows(0)("repriced_date").ToString
                    End If
                    rdpRepricedDate.Attributes.Add("OldValue", add_dtl.Rows(0)("repriced_date").ToString)
                    If add_dtl.Rows(0)("reprNetwork").ToString <> "" Then
                        rcbReprNetwork.Text = add_dtl.Rows(0)("reprNetwork").ToString
                        hfReprNetwork.Value = add_dtl.Rows(0)("reprice_net_pty_id").ToString
                    End If
                    rcbReprNetwork.Attributes.Add("OldValue", add_dtl.Rows(0)("reprNetwork").ToString)
                    rcbRefPhy.Text = add_dtl.Rows(0)("refSSN").ToString
                    rcbRefPhy.Attributes.Add("OldValue", add_dtl.Rows(0)("refSSN").ToString)
                    rcbRefProviderName.Text = add_dtl.Rows(0)("refName").ToString
                    rcbRefProviderName.Attributes.Add("OldValue", add_dtl.Rows(0)("refName").ToString)
                    rcbPrecert.Text = add_dtl.Rows(0)("pre_cert_code").ToString
                    rcbPrecert.Attributes.Add("OldValue", add_dtl.Rows(0)("pre_cert_code").ToString)
                    rtbPreCertDesc.Text = add_dtl.Rows(0)("precertDesc").ToString
                    rtbPreCertDesc.Attributes.Add("OldValue", add_dtl.Rows(0)("precertDesc").ToString)
                    rtbPatientAccNum.Text = add_dtl.Rows(0)("patient_ac_num").ToString
                    rtbPatientAccNum.Attributes.Add("OldValue", add_dtl.Rows(0)("patient_ac_num").ToString)
                    If add_dtl.Rows(0)("total_charge").ToString <> "" Then
                        rntbTotCharge.Text = add_dtl.Rows(0)("total_charge").ToString
                    End If
                    rntbTotCharge.Attributes.Add("OldValue", add_dtl.Rows(0)("total_charge").ToString)
                    If add_dtl.Rows(0)("total_repriced").ToString <> "" Then
                        rntbTotRepriced.Text = add_dtl.Rows(0)("total_repriced").ToString
                        hfTotRepriced.Value = add_dtl.Rows(0)("total_repriced").ToString
                    End If
                    rntbTotRepriced.Attributes.Add("OldValue", add_dtl.Rows(0)("total_repriced").ToString)

                    rcbPayment.SelectedValue = add_dtl.Rows(0)("accept_assignment").ToString
                    rcbPayment.Attributes.Add("OldValue", add_dtl.Rows(0)("accept_assignment").ToString)
                    If add_dtl.Rows(0)("amount_paid").ToString <> "" Then
                        rntbAmountPaid.Text = add_dtl.Rows(0)("amount_paid").ToString
                    End If
                    rntbAmountPaid.Attributes.Add("OldValue", add_dtl.Rows(0)("amount_paid").ToString)

                    rcbProvider.Text = add_dtl.Rows(0)("provSSN").ToString
                    rcbProvider.Attributes.Add("OldValue", add_dtl.Rows(0)("provSSN").ToString)
                    rcbProviderName.Text = add_dtl.Rows(0)("ProvName").ToString
                    rcbProviderName.Attributes.Add("OldValue", add_dtl.Rows(0)("ProvName").ToString)
                    rcbBillingAddress.Text = add_dtl.Rows(0)("Billaddress").ToString
                    rcbBillingAddress.Attributes.Add("OldValue", add_dtl.Rows(0)("Billaddress").ToString)

                    rdpFlxRcvDate.SelectedDate = add_dtl.Rows(0)("received_date").ToString
                    rdpFlxRcvDate.Attributes.Add("OldValue", add_dtl.Rows(0)("received_date").ToString)
                    If add_dtl.Rows(0)("signature_on_file").ToString = "Y" Then
                        cbflxSignOnFile.Checked = True
                        hfcbflxSignOnFile.Value = "True"
                    Else
                        cbflxSignOnFile.Checked = False
                        hfcbflxSignOnFile.Value = "False"
                    End If
                    rcbflxPayment.SelectedValue = add_dtl.Rows(0)("accept_assignment").ToString
                    rcbflxPayment.Attributes.Add("OldValue", add_dtl.Rows(0)("accept_assignment").ToString)
                    rdpRefundRecvdDate.SelectedDate = add_dtl.Rows(0)("received_date").ToString
                    rdpRefundRecvdDate.Attributes.Add("OldValue", add_dtl.Rows(0)("received_date").ToString)
                    If add_dtl.Rows(0)("total_charge").ToString <> "" Then
                        rntbRefundTotalCharge.Text = add_dtl.Rows(0)("total_charge").ToString
                    End If
                    rntbRefundTotalCharge.Attributes.Add("OldValue", add_dtl.Rows(0)("total_charge").ToString)

                    rtbRefClm.Text = add_dtl.Rows(0)("patient_ac_num").ToString
                    rtbRefClm.Attributes.Add("OldValue", add_dtl.Rows(0)("patient_ac_num").ToString)
                    rtbFlxPatientACC.Text = add_dtl.Rows(0)("patient_ac_num").ToString
                    rtbFlxPatientACC.Attributes.Add("OldValue", add_dtl.Rows(0)("patient_ac_num").ToString)

                    If add_dtl.Rows(0)("total_charge").ToString <> "" Then
                        rntbflxTotCharge.Text = add_dtl.Rows(0)("total_charge").ToString
                    End If
                    rntbflxTotCharge.Attributes.Add("OldValue", add_dtl.Rows(0)("total_charge").ToString)

                    rcbFacility.Text = add_dtl.Rows(0)("Facaddress").ToString
                    rcbFacility.Attributes.Add("OldValue", add_dtl.Rows(0)("Facaddress").ToString)
                    rtbFYI.Text = add_dtl.Rows(0)("fyi_comment").ToString
                    rtbFYI.Attributes.Add("OldValue", add_dtl.Rows(0)("fyi_comment").ToString)
                    If add_dtl.Rows(0)("override_aging_date").ToString <> "" Then
                        rdpAgingDate.SelectedDate = add_dtl.Rows(0)("override_aging_date").ToString
                    End If
                    rdpAgingDate.Attributes.Add("OldValue", add_dtl.Rows(0)("override_aging_date").ToString)

                    rcbSourceType.SelectedValue = add_dtl.Rows(0)("original_source_type").ToString
                    rcbSourceType.Attributes.Add("OldValue", add_dtl.Rows(0)("original_source_type").ToString)
                    OrigClmHdrId = add_dtl.Rows(0)("orig_clm_hdr_id").ToString

                End If
                imgSave.ToolTip = "Update"
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                add_dtl.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        ''if warn notes are there to show warnNotes icon,else to show notes icon
        Dim NotesCount As String = TelerikReport.GetExecuteNotesQuery("CLM_HDR_ID", hfGrpId.Value, "", hfPatientPtyID.Value, hfProvPtyId.Value, hfClmHdrId.Value, "", "Y", "").Item(0).ErrMsg
        If NotesCount = "SUCCESS" Then
            imgWarnNotes.Visible = True
            imgNotes.Visible = False
        Else
            imgWarnNotes.Visible = False
            imgNotes.Visible = True
        End If

        '' to show EDI Line button only for UB92 and  EDI Claims 
        If (rtbEdiSource.Text <> "" And hfFrmTypCode.Value = "UB92") Then
            rbEdiLine.Visible = True
            rbEdiLine.Text = "EDI Lines"
        ElseIf hfFrmTypCode.Value = "UB92" Then
            rbEdiLine.Visible = True
            rbEdiLine.Text = "Rev Lookup"
        Else
            rbEdiLine.Visible = False
        End If
    End Sub

    Protected Sub btnRefundPatientAccNo_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRefundPatientAccNo.Click
        isRefundClm = "True"
        imgSave_OnClick(sender, e)
    End Sub

    Protected Sub btnFlexTotalCharge_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnFlexTotalCharge.Click
        IsFlex = "True"
        imgSave_OnClick(sender, e)
    End Sub

    Protected Sub btnFYI_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnFYI.Click
        IsFYI = "True"
        imgSave_OnClick(sender, e)
    End Sub

    Protected Sub rbtnNew_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnNew.Click
        If hfClmHdrId.Value = "" Then
            imgSave_OnClick(sender, e)
        End If

        hfNewButton.Value = "yes"
        If hfClmHdrId.Value <> "" Then
            ClearClaimHdr()

            If rtsForms.SelectedTab.Value = "Adjustment" Then
                rtsForms.Tabs.FindTabByValue("Adjustment").Selected = True
                rpvAdjustment.Selected = True
                rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
            Else
                btnProvider_Click_Click(sender, e)
            End If

            If hfFrmTypCode.Value = "REFUND" Then
                enforceRefundFieldSecurity()
            Else
                enforceFieldSecurity()
            End If
            rcbPatientSSN.Focus()
        Else
            RadAjaxManager.GetCurrent(Me.Page).Alert("Please save the claim")
        End If
    End Sub

    Private Sub ClearClaimHdr()
        hfClmHdrId.Value = ""
        hfFormAction.Value = "NEW"
        hfPrvExaminer.Value = ""
        hfPaidAmt.Value = ""
        hfPatientPtyID.Value = ""
        hfPatientAddId.Value = ""
        hfPreCertId.Value = ""
        hfInsuredAddId.Value = ""
        rtbAddress.Text = ""
        hfInsuredPtyID.Value = ""
        hfRefPtyId.Value = ""
        hfProvPtyId.Value = ""
        hfBillingAddId.Value = ""
        hfFacilityAddId.Value = ""
        rtbClaimRef.Text = "UNSAVED"
        tdOtherCoverage.Attributes.Add("style", "display:none")
        tdOtherCoveragealternate.Attributes.Add("style", "display:inline")
        rcbPatientSSN.Text = ""
        rtbPatientMemberId.Text = ""
        rcbMember.Text = ""
        rtbAge.Text = ""
        rcbInsured.Text = ""
        rtbInsuredMemberId.Text = ""
        rtbInsuredName.Text = ""
        rtbImgComment.Text = ""
        rcbBenefit.Text = ""
        rtbBenefitDesc.Text = ""
        cbAutoAccident.Checked = False
        cbOtherAccident.Checked = False
        cbEmpRelated.Checked = False
        cbAnotherPlan.Checked = False
        cbSignOnFile.Checked = True
        rdpReceivedDate.Clear()
        rdpRepricedDate.Clear()
        rcbReprNetwork.Text = ""
        rcbRefPhy.Text = ""
        rcbRefProviderName.Text = ""
        rcbPrecert.Text = ""
        rtbPreCertDesc.Text = ""
        rtbPatientAccNum.Text = ""
        rntbTotCharge.Value = Nothing
        rntbTotRepriced.Value = Nothing
        rcbPayment.SelectedValue = "A"
        rntbAmountPaid.Value = Nothing
        rcbProvider.Text = ""
        rcbProviderName.Text = ""
        rcbBillingAddress.Text = ""
        rcbFacility.Text = ""
        rdpFlxRcvDate.Clear()
        cbflxSignOnFile.Checked = False
        rcbflxPayment.SelectedValue = "D"
        rdpRefundRecvdDate.Clear()
        rntbRefundTotalCharge.Value = Nothing
        rtbRefClm.Text = ""
        rtbFlxPatientACC.Text = ""
        rntbflxTotCharge.Value = Nothing
        rtbFYI.Text = ""
        rdpAgingDate.Clear()
        rcbSourceType.SelectedValue = "PAPER"
        rcbType.Enabled = True
        hfDiagnosisInitialLoad.Value = "YES"
        hfDiagnosisNewInitialLoad.Value = "YES"
        hfClaimsLinesInitialLoad.Value = "YES"
        hfClaimsLinesRefundInitialLoad.Value = "YES"
        hfRMIInitialLoad.Value = "YES"
        hfAuditInfoInitialLoad.Value = "YES"
        If hfFrmTypCode.Value = "REFUND" Then
            hfClmStaID.Value = hfPayStaID.Value
            rcbStatus.Text = "PAY"
            hfOldStatus.Value = "PAY"
        ElseIf hfStatusAssign.Value = "0" Then
            hfClmStaID.Value = hfPreLogStaID.Value
            rcbStatus.Text = "PRELOG"
            hfOldStatus.Value = "PRELOG"
        Else
            hfClmStaID.Value = hfAdjudicateStaID.Value
            rcbStatus.Text = "ADJUDICATE"
            hfOldStatus.Value = "ADJUDICATE"
        End If
        If hfPrevValRecvDate.Value <> "" Then
            If hfFrmTypCode.Value = "FLEX" Then
                rdpFlxRcvDate.SelectedDate = hfPrevValRecvDate.Value
            ElseIf hfFrmTypCode.Value = "REFUND" Then
                rdpRefundRecvdDate.SelectedDate = hfPrevValRecvDate.Value
            Else
                rdpReceivedDate.SelectedDate = hfPrevValRecvDate.Value
            End If
        End If
        rtbAdjustment.Text = ""
        rtbOriginal.Text = ""
        rtbReversal.Text = ""
        rcbAdjustment.ClearSelection()
        rcbAdjustment.Text = ""
        rcbAdjustment.SelectedValue = ""
        rtbAdjustDesc.Text = ""
        AssignClaimRefColorCode()
        If hfProcessPressed.Value <> "YES" Then
            PageRestrictions()
        Else
            DisableEdit()
        End If
    End Sub

    Protected Sub imgCancel_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgCancel.Click
        If hfClmHdrId.Value <> "" Then
            getProviderDet()
        Else
            ClearClaimHdr()
        End If
    End Sub

    Protected Sub btnProvider_Click_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnProvider_Click.Click
        rtsForms.Tabs.FindTabByValue("Provider").Selected = True
        rpvProvider.Selected = True
        rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
    End Sub

    Private Sub enforceRefundFieldSecurity()
        ''    -- Verify Role Security
        If hfUserAdj.Value = "FALSE" Then
            rbProcess.Visible = False
            ''  -- Detail block fields - disable them
            ''done in client side batch edit opening event
        End If
        ''-- The first status for a claim is PAY
        '' -- The PREV_VALUES block is used for storing this
        hfPrevValClmStaId.Value = hfClmStaID.Value
        hfPrevValClmStaCode.Value = "PAY"
        ''-- Do not show this any way
        rbRefundAuthorize.Visible = False
        rbRefundUnauthorize.Visible = False
    End Sub

    Private Sub enforceFieldSecurity()
        If hfUserAdj.Value = "FALSE" Then
            rbAutoCode.Visible = False
            rbProcess.Visible = False
            lblLevel.Visible = False
            rcbAccLevel.Visible = False
        End If
        ''client side
        rbUnAuthorize.Visible = False
        rbAuthorize.Visible = False
        rbTrialEOB.Visible = False

        If hfUserCanCreateAdj.Value = "FALSE" Then
            rbtnAdjust.Enabled = False
            ImgSaveAdjustment.Visible = False
            ImgCancelAdjustment.Visible = False
            rcbAdjustment.Enabled = False
        End If
        ''-- Process notes context
        ''new button check
        If hfNewButton.Value = "yes" Then
            ''reset claim confirmation context
            hfGlobalNoteClaimConext.Value = globalNoteContext
        End If
    End Sub

    ''------------------------------------------Added  Vijayalakshmi Diagnosis-Begin------------------------------------------------------------------''

    Protected Sub rgClaimDiagnosis_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimDiagnosis.ItemCommand
        If Not hfSelectedTab.Value = "" Then
            rtsForms.FindTabByValue(hfSelectedTab.Value).Selected = True
            hfSelectedTab.Value = ""
            rmpForms.FindPageViewByID(rtsForms.SelectedTab.PageViewID).Selected = True
            rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_icd_type As String = ""
            Dim l_entered_dx_code As String = ""
            Dim l_dx_id As String = ""
            Dim l_dx_typ_id As String = ""
            Dim l_clm_dx_id As String = ""
            Dim l_mode As String = ""
            Dim l_dx_seq As String = ""
            Dim l_clm_hdr_id As String = ""

            If e.CommandName = "InitInsert" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_mode = "INSERT"
                l_icd_type = argument.NewValues("ICD_TYPE").ToString()
                DiagCount = DiagCount + 1
                l_dx_seq = DiagCount
                l_clm_hdr_id = hfClmHdrId.Value
                If argument.NewValues("DESCRIPTION") <> "" Then
                    l_dx_id = argument.NewValues("entered_dx_code").ToString()
                    l_entered_dx_code = argument.NewValues("DX_CODE").ToString()
                Else
                    l_dx_id = ""
                    l_entered_dx_code = argument.NewValues("entered_dx_code").ToString()
                End If
            End If


            If e.CommandName = "Update" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_mode = "UPDATE"
                l_icd_type = argument.NewValues("ICD_TYPE").ToString()
                DiagCount = DiagCount + 1
                l_dx_seq = DiagCount
                l_clm_dx_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_dx_id").ToString
                l_clm_hdr_id = hfClmHdrId.Value
                If argument.NewValues("DESCRIPTION") <> "" Then
                    l_dx_id = argument.NewValues("entered_dx_code").ToString()
                    l_entered_dx_code = argument.NewValues("DX_CODE").ToString()
                Else
                    l_dx_id = ""
                    l_entered_dx_code = argument.NewValues("entered_dx_code").ToString()
                End If
            End If

            If e.CommandName = "Delete" Then
                l_mode = "Delete"
                l_clm_dx_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_dx_id").ToString
                l_icd_type = ""
                l_dx_id = ""
                l_entered_dx_code = ""
                l_dx_typ_id = ""
                l_clm_hdr_id = hfClmHdrId.Value
                l_dx_seq = ""
            End If

            Insert_Update_Delete(l_dx_id, l_dx_typ_id, l_clm_dx_id, l_icd_type, l_clm_hdr_id, l_entered_dx_code, l_dx_seq)
        End If
    End Sub

    Protected Sub Insert_Update_Delete(ByVal dxID As String, ByVal dxTypID As String, ByVal clmDxID As String, ByVal icdType As String, ByVal clmHdrID As String, ByVal code As String, ByVal dxSeq As String)
        Dim clm_dignosis_xml As String = String.Empty
        clm_dignosis_xml = "<CLM_DETAILS>"
        clm_dignosis_xml = clm_dignosis_xml + "<CLM_DX_ID>" + clmDxID + "</CLM_DX_ID>"
        clm_dignosis_xml = clm_dignosis_xml + "<ENT_DX_CODE>" + code + "</ENT_DX_CODE>"
        clm_dignosis_xml = clm_dignosis_xml + "<DX_SEQ>" + dxSeq + "</DX_SEQ>"
        clm_dignosis_xml = clm_dignosis_xml + "<DX_ID>" + dxID + "</DX_ID>"
        clm_dignosis_xml = clm_dignosis_xml + "<ICD_TYPE>" + icdType + "</ICD_TYPE>"
        clm_dignosis_xml = clm_dignosis_xml + "<DX_TYP_ID>" + dxTypID + "</DX_TYP_ID>"
        clm_dignosis_xml = clm_dignosis_xml + "</CLM_DETAILS>"
        Try
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_clm_diag_details", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_DX_CODE_XML", OracleType.Clob).Value = clm_dignosis_xml
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = clmHdrID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                ValidateDXandRMI()
                If hfAutoSaveFunction.Value = "ACCUM_QUERY" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {AccumulatorClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                ElseIf hfAutoSaveFunction.Value = "NOTES" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {NotesClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                ElseIf hfAutoSaveFunction.Value = "EDI_LINES" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {EDILineClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                End If
            Else
                If errMsg.Value = "DUP_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Row exists already with same Code,Clm Hdr Id")
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
                End If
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

    Protected Sub rgClaimDiagnosis_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimDiagnosis.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Code - {0}?');", TryCast(dataItem.FindControl("lbldxcode"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgDiagnosis_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDiagnosis.ItemCommand
        If Not hfSelectedTab.Value = "" Then
            rtsForms.FindTabByValue(hfSelectedTab.Value).Selected = True
            hfSelectedTab.Value = ""
            rmpForms.FindPageViewByID(rtsForms.SelectedTab.PageViewID).Selected = True
            rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_icd_type As String = ""
            Dim l_entered_dx_code As String = ""
            Dim l_dx_id As String = ""
            Dim l_dx_typ_id As String = ""
            Dim l_clm_dx_id As String = ""
            Dim l_clm_hdr_id As String = ""
            Dim l_dx_seq As String = ""


            If e.CommandName = "Update" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_icd_type = argument.NewValues("ICD_TYPE").ToString()
                l_clm_dx_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_dx_id").ToString
                l_clm_hdr_id = hfClmHdrId.Value
                l_dx_typ_id = argument.NewValues("DX_TYP_ID").ToString()
                l_dx_seq = ""
                If argument.NewValues("dxdescrption") <> "" Then
                    l_dx_id = argument.NewValues("ENTERED_DX_CODE").ToString()
                    l_entered_dx_code = argument.NewValues("DX_CODE").ToString()
                Else
                    l_dx_id = ""
                    l_entered_dx_code = argument.NewValues("ENTERED_DX_CODE").ToString()
                End If
            End If
            Insert_Update_Delete(l_dx_id, l_dx_typ_id, l_clm_dx_id, l_icd_type, l_clm_hdr_id, l_entered_dx_code, l_dx_seq)
        End If
    End Sub

    Protected Sub rgDiagnosis_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgDiagnosis.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgDiagnosis_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDiagnosis.ItemUpdated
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

    Protected Sub rgDiagnosis_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDiagnosis.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If hfClaimDiagnosisEdit.Value = "disable" Then
                BindViewPage(rgDiagnosis, "Diagnosis Codes", "Batch")
            End If
        End If

    End Sub

    Protected Sub rgClaimDiagnosis_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClaimDiagnosis.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClaimDiagnosis_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClaimDiagnosis.ItemInserted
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

    Protected Sub rgClaimDiagnosis_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClaimDiagnosis.ItemUpdated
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


    Protected Sub rgClaimDiagnosis_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClaimDiagnosis.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If hfClaimDiagnosisEdit.Value = "disable" Then
                BindViewPage(rgClaimDiagnosis, "Diagnosis Codes", "Batch")
            End If
        End If
    End Sub

    Protected Sub rgProcedures_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProcedures.ItemCommand
        If Not hfSelectedTab.Value = "" Then
            rtsForms.FindTabByValue(hfSelectedTab.Value).Selected = True
            hfSelectedTab.Value = ""
            rmpForms.FindPageViewByID(rtsForms.SelectedTab.PageViewID).Selected = True
            rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_clm_prc_id As String = ""
            Dim l_ent_prc_code As String = ""
            Dim l_prc_date As String = ""
            Dim l_prc_id As String = ""
            Dim l_clm_hdr_id As String = ""
            If e.CommandName = "InitInsert" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_ent_prc_code = argument.NewValues("ENTERED_PRC_CODE").ToString()
                l_prc_date = Format(argument.NewValues("PRC_DATE"), "dd-MMM-yyyy").ToString()
                l_clm_hdr_id = hfClmHdrId.Value
                If argument.NewValues("DESCRIPTION") <> "" Then
                    l_prc_id = argument.NewValues("PRC_ID").ToString()
                Else
                    l_prc_id = ""
                End If
            End If

            If e.CommandName = "Update" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_clm_prc_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_prc_id").ToString
                l_ent_prc_code = argument.NewValues("ENTERED_PRC_CODE").ToString()
                l_prc_date = Format(argument.NewValues("PRC_DATE"), "dd-MMM-yyyy")
                l_clm_hdr_id = hfClmHdrId.Value
                If argument.NewValues("DESCRIPTION") <> "" Then
                    l_prc_id = argument.NewValues("PRC_ID").ToString()
                Else
                    l_prc_id = ""
                End If
            End If

            If e.CommandName = "Delete" Then
                l_clm_prc_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_prc_id").ToString
                l_ent_prc_code = ""
                l_prc_date = ""
                l_prc_id = ""
                l_clm_hdr_id = hfClmHdrId.Value
            End If
            Insert_Update_Delete_Procedure(l_clm_prc_id, l_ent_prc_code, l_prc_date, l_prc_id, l_clm_hdr_id)
        End If
    End Sub

    Protected Sub Insert_Update_Delete_Procedure(ByVal clmPrcID As String, ByVal entPrcCode As String, ByVal prcDate As String, ByVal prcID As String, ByVal clmHdrID As String)
        Dim clm_procedure_xml As String = String.Empty
        clm_procedure_xml = "<CLM_PROCEDURES>"
        clm_procedure_xml = clm_procedure_xml + "<CLM_PRC_ID>" + clmPrcID + "</CLM_PRC_ID>"
        clm_procedure_xml = clm_procedure_xml + "<ENT_PRC_CODE>" + entPrcCode + "</ENT_PRC_CODE>"
        clm_procedure_xml = clm_procedure_xml + "<PRC_DATE>" + prcDate + "</PRC_DATE>"
        clm_procedure_xml = clm_procedure_xml + "<PRC_ID>" + prcID + "</PRC_ID>"
        clm_procedure_xml = clm_procedure_xml + "</CLM_PROCEDURES>"

        Try
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_clm_proc", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_PRC_CODE_XML", OracleType.Clob).Value = clm_procedure_xml
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = clmHdrID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                ValidateDXandRMI()
            End If
            If errMsg.Value <> "SUCCESS" Then
                If errMsg.Value = "DUP_EXISTS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert("Row exists already with same Code,Clm Hdr Id")
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString)
                End If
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

    Protected Sub rgProcedures_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProcedures.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Code - {0}?');", TryCast(dataItem.FindControl("lblProccode"), Label).Text)
            End If
        End If
    End Sub

    ''--------------------------------------------------------------Added Vijayalakshmi-Diagnosis End here---------------------------------------------''

    ''-------------------------------------------------------------Added Vijayalakshmi-Claim lines Begin---------------------------------------------------''

    Protected Sub rgClaimLines_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimLines.ItemCommand

        If e.CommandName = "Sort" Or e.CommandName = "RebindGrid" Then
            ''If process button pressed after refresh a grid to show current transaction records
            If hfProcessPressed.Value = "YES" Then
                BindClaimLine()
            Else
                rgClaimLines.DataSourceID = sdsClaimLines.ID
                rgClaimLines.Rebind()
            End If
        End If

        If e.CommandName = "RowClick" Then
            If hfProcessPressed.Value <> "YES" Then
                Dim ClmDetId As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString
                GetRecords(ClmDetId)
            End If

            If Not hfSelectedTab.Value = "" Then
                rtsForms.FindTabByValue(hfSelectedTab.Value).Selected = True
                hfSelectedTab.Value = ""
                rmpForms.FindPageViewByID(rtsForms.SelectedTab.PageViewID).Selected = True
                rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
            End If

            Dim dosFrom As DateTime = Format(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("dos_from"), "MM-dd-yyyy")
            Dim dosTO As DateTime = Format(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("dos_to"), "MM-dd-yyyy")
            Dim injIncId As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("inj_inc_id").ToString
            Dim result As String = l_wsClaims.GetDetails(dosFrom, dosTO, hfClmHdrId.Value, hfFrmTypCode.Value, hfPatientPtyID.Value, hfInsuredPtyID.Value, injIncId)
            If result.Split("|")(2) = "SUCCESS" Then

                rtbGrp.Text = result.Split("|")(0)
                rtbTreaty.Text = result.Split("|")(1)
            End If
        End If


        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_clm_det_id As String = ""
            Dim l_dos_from As String = ""
            Dim l_dos_to As String = ""
            Dim l_ent_pos_code As String = ""
            Dim l_ent_tos_code As String = ""
            Dim l_ent_prc_code As String = ""
            Dim l_ent_mod_code As String = ""
            Dim l_ent_rev_code As String = ""
            Dim l_entered_toh_code As String = ""
            Dim l_entered_sur_code As String = ""
            Dim l_toh_id As String = ""
            Dim l_sur_id As String = ""
            Dim l_pln_clm_info_id As String = ""
            Dim l_amt_charged As String = ""
            Dim l_units As String = ""
            Dim l_repriced_amt As String = ""
            Dim l_acdt_id As String = ""
            Dim l_ine_id As String = ""
            Dim l_conf_id As String = ""
            Dim l_inj_inc_id As String = ""
            Dim l_manual_ine_id As String = ""
            Dim l_Othr_car_ine_id As String = ""
            Dim l_ben_id As String = ""
            Dim l_dup_flag As String = ""
            Dim l_othr_car_all_amt As String = ""
            Dim l_othr_car_paid_amt As String = ""
            Dim l_u_and_c_amt As String = ""
            Dim l_manual_ine_amt As String = ""
            Dim l_clm_hdr_id As String = ""
            Dim l_mode As String = ""
            Dim l_dx_field As String = ""
            Dim l_pln_prt_id As String = ""
            Dim l_dup_override_by As String = ""
            Dim l_dup_override_date As String = ""
            Dim l_u_and_c_overridden_by As String = ""
            Dim l_remarks_code As String = ""

            If e.CommandName = "InitInsert" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                Dim newvalues As Hashtable = argument.NewValues
                newvalues("dup_override_flag") = IIf(newvalues("dup_override_flag") = "true", "Y", "N")
                l_mode = "INSERT"
                If hfFrmTypCode.Value = "UB92" Then
                    l_clm_det_id = ""
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = argument.NewValues("entered_pos_code").ToString()
                    l_ent_tos_code = argument.NewValues("entered_tos_code").ToString()
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_ent_rev_code = argument.NewValues("entered_rev_code").ToString()
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    l_inj_inc_id = argument.NewValues("inj_inc_id").ToString()
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_u_and_c_amt = DBNull.Value.ToString
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = argument.NewValues("remark_code").ToString()

                ElseIf hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "MEDVIV" Then
                    l_clm_det_id = ""
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = argument.NewValues("entered_pos_code").ToString()
                    l_ent_tos_code = argument.NewValues("entered_tos_code").ToString()
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = argument.NewValues("entered_mod_code").ToString()
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    l_inj_inc_id = argument.NewValues("inj_inc_id").ToString()
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_u_and_c_amt = DBNull.Value.ToString
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = argument.NewValues("dx_sequence").ToString()
                    l_remarks_code = argument.NewValues("remark_code").ToString()

                ElseIf hfFrmTypCode.Value = "DRUG" Or hfFrmTypCode.Value = "HRAPLUS" Or hfFrmTypCode.Value = "STD" Or hfFrmTypCode.Value = "FEE" Or hfFrmTypCode.Value = "VISION" Then
                    l_clm_det_id = ""
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    If hfFrmTypCode.Value = "HRAPLUS" Then
                        l_inj_inc_id = argument.NewValues("inj_inc_id").ToString()
                    End If
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_u_and_c_amt = DBNull.Value.ToString
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "FLEX" Then
                    l_clm_det_id = ""
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = ""
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = "1.00"
                    l_repriced_amt = "0.00"
                    l_acdt_id = ""
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = ""
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = ""
                    l_othr_car_paid_amt = ""
                    l_u_and_c_amt = ""
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = ""
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "DENTAL" Then
                    l_clm_det_id = ""
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""


                    If argument.NewValues("toh_id").ToString() <> "Select" Then
                        If argument.NewValues("tooth_id").ToString() <> "" And argument.NewValues("toh_code").ToString() <> "" Then
                            l_entered_toh_code = argument.NewValues("entered_toh_code").ToString()
                            l_toh_id = argument.NewValues("tooth_id").ToString()
                        Else
                            l_toh_id = ""
                            l_entered_toh_code = argument.NewValues("toh_id").ToString()
                        End If
                    Else
                        l_toh_id = ""
                        l_entered_toh_code = ""
                    End If

                    If argument.NewValues("sur_id").ToString() <> "Select" Then
                        '' If user selected from the list
                        If argument.NewValues("surface_id").ToString() <> "" And argument.NewValues("sur_code").ToString() <> "" Then
                            l_entered_sur_code = argument.NewValues("entered_sur_code").ToString()
                            l_sur_id = argument.NewValues("surface_id").ToString()
                            '' If types something not in the list
                        Else
                            l_sur_id = ""
                            l_entered_sur_code = argument.NewValues("sur_id").ToString()
                        End If
                    Else
                        l_sur_id = ""
                        l_entered_sur_code = ""
                    End If

                    l_pln_clm_info_id = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_u_and_c_amt = DBNull.Value.ToString
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""
                End If
            End If
            If e.CommandName = "Update" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                Dim newvalues As Hashtable = argument.NewValues
                newvalues("dup_override_flag") = IIf(newvalues("dup_override_flag") = "true", "Y", "N")
                l_clm_det_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString
                l_mode = "UPDATE"
                If hfFrmTypCode.Value = "UB92" Then
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = argument.NewValues("entered_pos_code").ToString()
                    l_ent_tos_code = argument.NewValues("entered_tos_code").ToString()
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = ""
                    l_ent_rev_code = argument.NewValues("entered_rev_code").ToString()
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    l_inj_inc_id = argument.NewValues("inj_inc_id").ToString()
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_u_and_c_amt = argument.NewValues("u_and_c_amount").ToString()
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = argument.NewValues("remark_code").ToString()

                ElseIf hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "MEDVIV" Then
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = argument.NewValues("entered_pos_code").ToString()
                    l_ent_tos_code = argument.NewValues("entered_tos_code").ToString()
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = argument.NewValues("entered_mod_code").ToString()
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    l_inj_inc_id = argument.NewValues("inj_inc_id").ToString()
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_u_and_c_amt = argument.NewValues("u_and_c_amount").ToString()
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = argument.NewValues("dx_sequence").ToString()
                    l_remarks_code = argument.NewValues("remark_code").ToString()

                ElseIf hfFrmTypCode.Value = "DRUG" Or hfFrmTypCode.Value = "HRAPLUS" Or hfFrmTypCode.Value = "STD" Or hfFrmTypCode.Value = "FEE" Or hfFrmTypCode.Value = "VISION" Then
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    If hfFrmTypCode.Value = "HRAPLUS" Then
                        l_inj_inc_id = argument.NewValues("inj_inc_id").ToString()
                    End If
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_u_and_c_amt = argument.NewValues("u_and_c_amount").ToString()
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "FLEX" Then
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = ""
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = "1.00"
                    l_repriced_amt = "0.00"
                    l_acdt_id = ""
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_conf_id = ""
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_Othr_car_ine_id = ""
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_othr_car_all_amt = ""
                    l_othr_car_paid_amt = ""
                    l_u_and_c_amt = ""
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_u_and_c_overridden_by = ""
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "DENTAL" Then
                    l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                    l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = argument.NewValues("entered_prc_code").ToString()
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_remarks_code = ""

                    If argument.NewValues("toh_id").ToString() <> "Select" Then
                        If argument.NewValues("tooth_id").ToString() <> "" And argument.NewValues("toh_code").ToString() <> "" Then
                            l_entered_toh_code = argument.NewValues("entered_toh_code").ToString()
                            l_toh_id = argument.NewValues("tooth_id").ToString()
                        Else
                            l_toh_id = ""
                            l_entered_toh_code = argument.NewValues("toh_id").ToString()
                        End If
                    Else
                        l_toh_id = ""
                        l_entered_toh_code = ""
                    End If

                    If argument.NewValues("sur_id").ToString() <> "Select" Then
                        '' If user selected from the list
                        If argument.NewValues("surface_id").ToString() <> "" And argument.NewValues("sur_code").ToString() <> "" Then
                            l_entered_sur_code = argument.NewValues("entered_sur_code").ToString()
                            l_sur_id = argument.NewValues("surface_id").ToString()
                            '' If types something not in the list
                        Else
                            l_sur_id = ""
                            l_entered_sur_code = argument.NewValues("sur_id").ToString()
                        End If
                    Else
                        l_sur_id = ""
                        l_entered_sur_code = ""
                    End If

                    l_pln_clm_info_id = ""
                    l_amt_charged = argument.NewValues("amount_charged").ToString()
                    l_units = argument.NewValues("units").ToString()
                    l_repriced_amt = argument.NewValues("repriced_amount").ToString()
                    l_acdt_id = argument.NewValues("ACDT_ID").ToString()
                    l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                    l_ben_id = argument.NewValues("BEN_ID").ToString()
                    l_ine_id = argument.NewValues("INE_ID").ToString()
                    l_dup_flag = argument.NewValues("dup_override_flag").ToString()
                    l_dup_override_by = argument.NewValues("dup_override_by").ToString()
                    If argument.NewValues("dup_override_date").ToString() = "" Then
                        l_dup_override_date = argument.NewValues("dup_override_date").ToString()
                    Else
                        l_dup_override_date = Format(argument.NewValues("dup_override_date"), "dd-MMM-yyyy").ToString()
                    End If
                    l_u_and_c_amt = argument.NewValues("u_and_c_amount").ToString()
                    l_u_and_c_overridden_by = argument.NewValues("u_and_c_overridden_by").ToString()
                    l_manual_ine_amt = argument.NewValues("manual_inel_amount").ToString()
                    l_conf_id = argument.NewValues("CONF_ID").ToString()
                    l_manual_ine_id = argument.NewValues("MANUAL_INE_ID").ToString()
                    l_othr_car_all_amt = argument.NewValues("other_carrier_allowed_amount").ToString()
                    l_othr_car_paid_amt = argument.NewValues("other_carrier_paid_amount").ToString()
                    l_Othr_car_ine_id = argument.NewValues("OTHER_CARRIER_INE_ID").ToString()
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                End If
            End If

            If e.CommandName = "Delete" Then
                l_clm_det_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString
                l_mode = "DELETE"
                If hfFrmTypCode.Value = "UB92" Then
                    l_dos_from = ""
                    l_dos_to = ""
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = ""
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = ""
                    l_units = ""
                    l_repriced_amt = ""
                    l_acdt_id = ""
                    l_pln_prt_id = ""
                    l_ine_id = ""
                    l_conf_id = ""
                    l_manual_ine_id = ""
                    l_Othr_car_ine_id = ""
                    l_ben_id = ""
                    l_dup_flag = ""
                    l_dup_override_by = ""
                    l_dup_override_date = ""
                    l_othr_car_all_amt = ""
                    l_othr_car_paid_amt = ""
                    l_u_and_c_amt = ""
                    l_manual_ine_amt = ""
                    l_u_and_c_overridden_by = ""
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "MEDVIV" Then
                    l_dos_from = ""
                    l_dos_to = ""
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = ""
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = ""
                    l_units = ""
                    l_repriced_amt = ""
                    l_acdt_id = ""
                    l_pln_prt_id = ""
                    l_ine_id = ""
                    l_conf_id = ""
                    l_manual_ine_id = ""
                    l_Othr_car_ine_id = ""
                    l_ben_id = ""
                    l_dup_flag = ""
                    l_dup_override_by = ""
                    l_dup_override_date = ""
                    l_othr_car_all_amt = ""
                    l_othr_car_paid_amt = ""
                    l_u_and_c_amt = ""
                    l_manual_ine_amt = ""
                    l_u_and_c_overridden_by = ""
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "DRUG" Or hfFrmTypCode.Value = "HRAPLUS" Or hfFrmTypCode.Value = "STD" Or hfFrmTypCode.Value = "FEE" Or hfFrmTypCode.Value = "VISION" Then
                    l_dos_from = ""
                    l_dos_to = ""
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = ""
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = ""
                    l_units = ""
                    l_repriced_amt = ""
                    l_acdt_id = ""
                    l_pln_prt_id = ""
                    l_ine_id = ""
                    l_conf_id = ""
                    If hfFrmTypCode.Value = "HRAPLUS" Then
                        l_inj_inc_id = ""
                    End If
                    l_manual_ine_id = ""
                    l_Othr_car_ine_id = ""
                    l_ben_id = ""
                    l_dup_flag = ""
                    l_dup_override_by = ""
                    l_dup_override_date = ""
                    l_othr_car_all_amt = ""
                    l_othr_car_paid_amt = ""
                    l_u_and_c_amt = ""
                    l_manual_ine_amt = ""
                    l_u_and_c_overridden_by = ""
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "FLEX" Then
                    l_dos_from = ""
                    l_dos_to = ""
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = ""
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = ""
                    l_units = ""
                    l_repriced_amt = ""
                    l_acdt_id = ""
                    l_pln_prt_id = ""
                    l_ine_id = ""
                    l_conf_id = ""
                    l_manual_ine_id = ""
                    l_Othr_car_ine_id = ""
                    l_ben_id = ""
                    l_dup_flag = ""
                    l_dup_override_by = ""
                    l_dup_override_date = ""
                    l_othr_car_all_amt = ""
                    l_othr_car_paid_amt = ""
                    l_u_and_c_amt = ""
                    l_manual_ine_amt = ""
                    l_u_and_c_overridden_by = ""
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""

                ElseIf hfFrmTypCode.Value = "DENTAL" Then
                    l_dos_from = ""
                    l_dos_to = ""
                    l_ent_pos_code = ""
                    l_ent_tos_code = ""
                    l_ent_prc_code = ""
                    l_ent_mod_code = ""
                    l_ent_rev_code = ""
                    l_toh_id = ""
                    l_sur_id = ""
                    l_pln_clm_info_id = ""
                    l_entered_toh_code = ""
                    l_entered_sur_code = ""
                    l_amt_charged = ""
                    l_units = ""
                    l_repriced_amt = ""
                    l_acdt_id = ""
                    l_pln_prt_id = ""
                    l_ben_id = ""
                    l_ine_id = ""
                    l_dup_flag = ""
                    l_dup_override_by = ""
                    l_dup_override_date = ""
                    l_u_and_c_amt = ""
                    l_u_and_c_overridden_by = ""
                    l_manual_ine_amt = ""
                    l_manual_ine_id = ""
                    l_conf_id = ""
                    l_othr_car_all_amt = ""
                    l_othr_car_paid_amt = ""
                    l_Othr_car_ine_id = ""
                    l_clm_hdr_id = hfClmHdrId.Value
                    l_dx_field = ""
                    l_remarks_code = ""
                End If
            End If
            Insert_Update_Delete_ClaimLines(l_clm_det_id, l_mode, l_dup_override_by, l_dup_override_date, l_u_and_c_overridden_by, l_pln_prt_id, l_dx_field, l_dos_from, l_dos_to, l_ent_pos_code, l_ent_tos_code, l_ent_prc_code, l_ent_mod_code, l_ent_rev_code, l_toh_id, l_sur_id, l_pln_clm_info_id, l_entered_toh_code, l_entered_sur_code, l_amt_charged, l_units, l_repriced_amt, l_acdt_id, l_ine_id, l_conf_id, l_inj_inc_id, l_manual_ine_id, l_Othr_car_ine_id, l_ben_id, l_dup_flag, l_othr_car_all_amt, l_othr_car_paid_amt, l_u_and_c_amt, l_manual_ine_amt, l_clm_hdr_id, l_remarks_code)
        End If
    End Sub

    Protected Sub Insert_Update_Delete_ClaimLines(ByVal clmDetID As String, ByVal mode As String, ByVal dupOverrideBy As String, ByVal dupOverrideDate As String, ByVal uandcOverrideBy As String, ByVal plnPrtId As String, ByRef dxField As String, ByVal DosFrom As String, ByVal DosTo As String, ByVal EneteredPOS As String, ByVal enteredTOS As String, ByVal enteredProcCode As String, ByVal enteredMOD As String, ByVal enteredREV As String, ByVal tohID As String, ByVal surID As String, ByVal PlnClmInfoID As String, ByVal enteredTohCode As String, ByVal enteredSurCode As String, ByVal AmtCharged As String, ByVal Units As String, ByVal RepricedAmt As String, ByVal AcdtID As String, ByVal ineID As String, ByVal ConfID As String, ByVal InjIncID As String, ByVal ManualIneID As String, ByVal OthrCarIneID As String, ByVal BenID As String, ByVal DupFlag As String, ByVal OthrCallAmt As String, ByVal OthrPaidAmt As String, ByVal UandCAmt As String, ByVal ManualIneAmt As String, ByVal ClmHdrID As String, ByVal RemarkCode As String)
        Dim plnType As String = ""
        If hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "UB92" Or hfFrmTypCode.Value = "SUPER" Or hfFrmTypCode.Value = "MEDVIV" Then
            plnType = "MEDICAL"
        Else
            plnType = hfFrmTypCode.Value
        End If

        Dim plnPrtIDResult As String = l_wsClaims.GetPlnPrtID(hfPatientPtyID.Value, hfInsuredPtyID.Value, plnType, DosFrom, DosTo, InjIncID, hfClmHdrId.Value)
        Dim PlanParticipantID As String = plnPrtIDResult.Split("|")(0)
        hfPlnPrtID.Value = plnPrtIDResult.Split("|")(0)

        Dim clm_lines_xml As String = String.Empty
        clm_lines_xml = "<CLM_LINES>"
        clm_lines_xml = clm_lines_xml + "<CLM_LINE>"
        clm_lines_xml = clm_lines_xml + "<CLM_DET_ID>" + clmDetID + "</CLM_DET_ID>"
        clm_lines_xml = clm_lines_xml + "<DOS_FROM>" + DosFrom + "</DOS_FROM>"
        clm_lines_xml = clm_lines_xml + "<DOS_TO>" + DosTo + "</DOS_TO>"
        clm_lines_xml = clm_lines_xml + "<ENT_POS_CODE>" + EneteredPOS.ToUpper + "</ENT_POS_CODE>"
        clm_lines_xml = clm_lines_xml + "<ENT_TOS_CODE>" + enteredTOS.ToUpper + "</ENT_TOS_CODE>"
        clm_lines_xml = clm_lines_xml + "<ENT_PRC_CODE>" + enteredProcCode.ToUpper + "</ENT_PRC_CODE>"
        clm_lines_xml = clm_lines_xml + "<ENT_MOD_CODE>" + enteredMOD.ToUpper + "</ENT_MOD_CODE>"
        clm_lines_xml = clm_lines_xml + "<ENT_REV_CODE>" + enteredREV.ToUpper + "</ENT_REV_CODE>"
        clm_lines_xml = clm_lines_xml + "<ENT_TOH_CODE>" + enteredTohCode.ToUpper + "</ENT_TOH_CODE>"
        clm_lines_xml = clm_lines_xml + "<ENT_SUR_CODE>" + enteredSurCode.ToUpper + "</ENT_SUR_CODE>"
        clm_lines_xml = clm_lines_xml + "<DX_FIELD>" + dxField + "</DX_FIELD>"
        clm_lines_xml = clm_lines_xml + "<AMOUNT_CHARGED>" + AmtCharged + "</AMOUNT_CHARGED>"
        clm_lines_xml = clm_lines_xml + "<UNITS>" + Units + "</UNITS>"
        clm_lines_xml = clm_lines_xml + "<REPRICED_AMOUNT>" + RepricedAmt + "</REPRICED_AMOUNT>"
        clm_lines_xml = clm_lines_xml + "<ACDT_ID>" + AcdtID + "</ACDT_ID>"
        clm_lines_xml = clm_lines_xml + "<PLN_PRT_ID>" + PlanParticipantID + "</PLN_PRT_ID>"
        clm_lines_xml = clm_lines_xml + "<INE_ID>" + ineID + "</INE_ID>"
        clm_lines_xml = clm_lines_xml + "<CONF_ID>" + ConfID + "</CONF_ID>"
        clm_lines_xml = clm_lines_xml + "<INJ_INC_ID>" + InjIncID + "</INJ_INC_ID>"
        clm_lines_xml = clm_lines_xml + "<MANUAL_INE_ID>" + ManualIneID + "</MANUAL_INE_ID>"
        clm_lines_xml = clm_lines_xml + "<OTH_CAR_INE_ID>" + OthrCarIneID + "</OTH_CAR_INE_ID>"
        clm_lines_xml = clm_lines_xml + "<BEN_ID>" + BenID + "</BEN_ID>"
        clm_lines_xml = clm_lines_xml + "<TOH_ID>" + tohID + "</TOH_ID>"
        clm_lines_xml = clm_lines_xml + "<SUR_ID>" + surID + "</SUR_ID>"
        clm_lines_xml = clm_lines_xml + "<PLN_CLM_INFO_ID>" + PlnClmInfoID + "</PLN_CLM_INFO_ID>"
        clm_lines_xml = clm_lines_xml + "<DUP_OVERRIDE_FLAG>" + DupFlag + "</DUP_OVERRIDE_FLAG>"
        clm_lines_xml = clm_lines_xml + "<DUP_OVERRIDE_BY>" + dupOverrideBy + "</DUP_OVERRIDE_BY>"
        clm_lines_xml = clm_lines_xml + "<DUP_OVERRIDE_DATE>" + dupOverrideDate + "</DUP_OVERRIDE_DATE>"
        clm_lines_xml = clm_lines_xml + "<OTH_CAR_ALLOW_AMT>" + OthrCallAmt + "</OTH_CAR_ALLOW_AMT>"
        clm_lines_xml = clm_lines_xml + "<OTH_CAR_PAID_AMT>" + OthrPaidAmt + "</OTH_CAR_PAID_AMT>"
        clm_lines_xml = clm_lines_xml + "<U_AND_C_AMOUNT>" + UandCAmt + "</U_AND_C_AMOUNT>"
        clm_lines_xml = clm_lines_xml + "<MAN_INEL_AMOUNT>" + ManualIneAmt + "</MAN_INEL_AMOUNT>"
        clm_lines_xml = clm_lines_xml + "<U_AND_C_OVERRIDDEN_BY>" + uandcOverrideBy + "</U_AND_C_OVERRIDDEN_BY>"
        clm_lines_xml = clm_lines_xml + "<REMARK_CODE>" + RemarkCode.ToUpper + "</REMARK_CODE>"
        clm_lines_xml = clm_lines_xml + "</CLM_LINE>"
        clm_lines_xml = clm_lines_xml + "</CLM_LINES>"

        Try
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_claim_details", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_LINES_XML", OracleType.Clob).Value = clm_lines_xml
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = ClmHdrID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                ValidateDXandRMI()
                If mode <> "DELETE" And hfProcessAutoSave.Value = "Y" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {rbProcess_OnClientClicked(); }, 100);", True)
                End If

                rgClaimLines.DataSourceID = sdsClaimLines.ID
                If hfbtnComment.Value = "saveClaimLines" Then
                    btnComments_Click(btnComments, EventArgs.Empty)
                Else
                    hfbtnComment.Value = ""
                End If
                If hfAttachmentClick.Value = "Y" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {imgbtnAttach_OnClientClick(); }, 100);", True)
                    hfAttachmentClick.Value = "N"
                End If

                If hfAutoSaveFunction.Value = "ACCUM_QUERY" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {AccumulatorClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                ElseIf hfAutoSaveFunction.Value = "NOTES" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {NotesClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                ElseIf hfAutoSaveFunction.Value = "EDI_LINES" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {EDILineClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                End If

                ' BtnInjury Added by Sangeetha K(08-21-2019)
                If hfBtnInjury.Value.Split("|")(0) = "BtnInjury" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {InjuryIncident_OnClientClick(); }, 100);", True)
                End If

            Else

                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
                rbProcess.Enabled = True
                rgClaimLines.DataSourceID = sdsClaimLines.ID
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
        If mode = "INSERT" Then
            ManageClmDxUsage(clmDetID, dxField)
        ElseIf mode = "UPDATE" Then
            ManageDxUsage(clmDetID, dxField)
        End If
    End Sub

    ''While selecting row datas populate to claimLine form
    Public Sub GetRecords(ByVal claimDetID As String)
        Dim drRecords As OracleDataReader

        Try
            Dim query As String = String.Format("SELECT " &
                                                          "  ( SELECT description from place_of_services WHERE pos_id = clm_det.pos_id  )                   pos " &
                                                          ", (SELECT description FROM type_of_services WHERE tos_id = clm_det.tos_id)                       tos " &
                                                          ", (SELECT description FROM procedure_codes WHERE prc_id = clm_det.prc_id)                        procedure  " &
                                                          ", (SELECT description FROM modifiers WHERE mod_id = clm_det.mod_id )                             mod" &
                                                          ", (SELECT ine_comment FROM ineligible_codes WHERE ine_id = clm_det.ine_id)                       inel " &
                                                          ", (SELECT ine_comment FROM ineligible_codes WHERE ine_id = clm_det.manual_ine_id)                manual_inel " &
                                                          ", (SELECT ine_comment FROM ineligible_codes WHERE ine_id = clm_det.other_carrier_ine_id)         oth_car_inel" &
                                                          ", (SELECT payer_eob_message FROM cigna_remark_codes WHERE remark_code = clm_det.remark_code)    remark_code" &
                                                          ", (SELECT to_char(to_date(substr(statement_dt, 1, 8), 'YYYYMMDD'), 'MM-DD-RRRR') || ' - ' " &
                                                                "  ||  to_char(to_date(substr(statement_dt, 10, 8), 'YYYYMMDD'), 'MM-DD-RRRR') " &
                                                            " FROM  " &
                                                                    " edi_histories eh " &
                                                                    " JOIN edi_wrapper ew   ON ( ew.edi_id = eh.edi_id ) " &
                                                                    " JOIN ub92_edi_inbound mei ON (mei.edi_id = ew.edi_id ) " &
                                                            " WHERE (eh.clm_hdr_id = clm_det.clm_hdr_id)" &
                                                                 " AND 'UB92' = :P_FRM_TYP_CODE)			                                                Statement_date " &
                                                         ", (SELECT description FROM revenue_codes WHERE rev_cod_id = clm_det.rev_cod_id)                   rev " &
                                                         ", (SELECT description FROM tooth_codes WHERE toh_id = clm_det.toh_id)                             tooth " &
                                                         ", (SELECT description FROM surface_codes WHERE sur_id = clm_det.sur_id)                           surface " &
                                                        ", (SELECT  LISTAGG(ec.eob_code || ' - ' || SUBSTR(ec.eob_comment, 1, 60), ', ') " &
                                                                    " WITHIN GROUP (ORDER BY clm_eob_id)" &
                                                          " FROM " &
                                                                    " claim_eob_comments  cec " &
                                                                    " JOIN eob_comments   ec ON (ec.eob_id = cec.eob_id) " &
                                                          " WHERE " &
                                                                     " cec.clm_hdr_id = clm_det.clm_hdr_id)                                                 eob_desc " &
                                                        " , ( SELECT " &
                                                                            " uei.drg_code " &
                                                            " FROM  " &
                                                                            " edi_histories                      eh  " &
                                                                            " JOIN ub92_edi_inbound              uei ON ( eh.edi_id = uei.edi_id )  " &
                                                            " WHERE  " &
                                                                            " eh.clm_hdr_id = clm_det.clm_hdr_id " &
                                                                            " AND uei.svc_line = '1' )                                                      drg_code" &
                                                        " , (SELECT 'ACCIDENT DATE: ' || TO_CHAR(acdt_date, 'MM-DD-YYYY') || ' ACCIDENT DESC: ' || TRIM(description) FROM accidents WHERE acdt_id = clm_det.acdt_id) accident_info " &
                                                        " , (SELECT 'INJURY DATE: ' || TO_CHAR(ii.injury_date, 'MM-DD-YYYY') || ' INJURIES: ' || ads_pkg.get_ads_injuries(ii.inj_inc_id) FROM injury_incidents ii WHERE ii.inj_inc_id = clm_det.inj_inc_id) Inuty_det " &
                                             " FROM " &
                                                        " claim_details clm_det " &
                                             " WHERE " &
                                                        " clm_det_id = {0} ", claimDetID)

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_FRM_TYP_CODE", OracleType.VarChar, 30).Value = hfFrmTypCode.Value.ToString
            drRecords = cmd.ExecuteReader()
            If drRecords.HasRows Then
                drRecords.Read()
                If hfFrmTypCode.Value = "REFUND" Then
                    rtbRefundInel.Text = drRecords("inel").ToString
                Else
                    rtbStatementDate.Text = drRecords("Statement_date").ToString
                    rtbDRgCode.Text = drRecords("drg_code").ToString
                    rtbREV.Text = drRecords("rev").ToString
                    rtbPOS.Text = drRecords("pos").ToString
                    rtbTOS.Text = drRecords("tos").ToString
                    rtbProc.Text = drRecords("procedure").ToString
                    rtbMod.Text = drRecords("mod").ToString
                    rtbInel.Text = drRecords("inel").ToString
                    rtbManualInel.Text = drRecords("manual_inel").ToString
                    rtbOtherInel.Text = drRecords("oth_car_inel").ToString
                    rtbTooth.Text = drRecords("tooth").ToString
                    rtbSurface.Text = drRecords("surface").ToString
                    rtbRemarkDescCode.Text = drRecords("remark_code").ToString.ToUpper()
                    If drRecords("eob_desc").ToString <> "" Then
                        lblEOB.Visible = True
                        rtbEOB.Visible = True
                        rtbEOB.Text = drRecords("eob_desc").ToString
                    Else
                        lblEOB.Visible = False
                        rtbEOB.Visible = False
                    End If
                    rtbAccident.Text = drRecords("accident_info").ToString
                    rtbInjury.Text = drRecords("Inuty_det").ToString

                End If
            End If
            drRecords.Close()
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

    Protected Sub rgClaimLines_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimLines.ItemDataBound
        Dim count As String = ""
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
            ''pre-insert getting clm_line_order
            Dim lblClmLineOrder As Label = TryCast(e.Item.FindControl("lblClmLineOrder"), Label)
            lblClmLineOrder.Text = e.Item.ItemIndex + 1
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            Dim rbDUP As RadButton = TryCast(e.Item.FindControl("rbDUP"), RadButton)
            rbDUP.Attributes.Add("Rowindex", e.Item.ItemIndex)
            Dim rbDTL As RadButton = TryCast(e.Item.FindControl("rbDTL"), RadButton)
            rbDTL.Attributes.Add("RowIndex", e.Item.ItemIndex)
            '' For Search injury button Index,IndexLnk  Added by Sangeetha K (08-21-2019)
            Dim Img As ImageButton = TryCast(e.Item.FindControl("imgbtnInjury"), ImageButton)
            Img.Attributes.Add("ClmDetID", e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString())
            Dim Lnk As LinkButton = TryCast(e.Item.FindControl("lbInjIncident"), LinkButton)
            Lnk.Attributes.Add("IndexLnk", e.Item.ItemIndex)
            ''Suggested benefit code-apply_suggested_button 
            If DataBinder.Eval(item.DataItem, "Suggcount") > 0 Then
                TryCast(item("suggBenCode"), GridTableCell).BackColor = Drawing.Color.Yellow
            End If
            lblTotAmtCharged = String.Format("{0:n2}", DataBinder.Eval(item.DataItem, "TotalAmt"))
            lblTotReprcAmt = String.Format("{0:n2}", DataBinder.Eval(item.DataItem, "RepricedTotAmt"))
            lblTotAmtPaid = String.Format("{0:n2}", DataBinder.Eval(item.DataItem, "TotalAmtPaid"))
        End If

        If TypeOf e.Item Is GridFooterItem Then
            DirectCast(e.Item.FindControl("lblTotAmtCharged"), Label).Text = lblTotAmtCharged
            DirectCast(e.Item.FindControl("lblTotReprcAmt"), Label).Text = lblTotReprcAmt
            DirectCast(e.Item.FindControl("lblTotAmtPaid"), Label).Text = lblTotAmtPaid
        End If
    End Sub

    Protected Sub rgDupClaim_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDupClaim.PreRender
        If rgDupClaim.MasterTableView.Items.Count <> 0 And rgDupClaim.SelectedIndexes.Count = 0 And rgDupClaim.EditIndexes.Count = 0 Then
            rgDupClaim.SelectedIndexes.Add(0)
            rgDupClaim.MasterTableView.Items(0).Selected = True
            rgDupClaim.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub rgComments_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgComments.ItemCommand

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_eob_id As String = ""
            Dim l_clm_eob_id As String = ""
            Dim l_clm_hdr_id As String = hfClmHdrId.Value

            If e.CommandName = "InitInsert" Then
                Dim argumnet As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_eob_id = argumnet.NewValues("eob_id").ToString
            End If

            If e.CommandName = "Update" Then
                Dim argumnet As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_clm_eob_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_eob_id").ToString
                l_eob_id = argumnet.NewValues("eob_id").ToString
            End If

            If e.CommandName = "Delete" Then
                l_clm_eob_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_eob_id").ToString
                l_eob_id = ""
            End If

            eobComments_insert_update_delete(l_clm_eob_id, l_eob_id, l_clm_hdr_id)
        End If
        If e.CommandName = "RebindGrid" Then
            rwComments.Visible = True
            rwComments.VisibleOnPageLoad = True
            rgComments.Rebind()
        End If
    End Sub

    Protected Sub eobComments_insert_update_delete(ByVal clmEobID As String, ByVal eobID As String, ByVal clmHdrId As String)
        Dim clm_eob_comments_xml As String = String.Empty
        clm_eob_comments_xml = "<EOB_CMTS>"
        clm_eob_comments_xml = clm_eob_comments_xml + "<EOB_ID>" + eobID + "</EOB_ID>"
        clm_eob_comments_xml = clm_eob_comments_xml + "<CLM_EOB_ID>" + clmEobID + "</CLM_EOB_ID>"
        clm_eob_comments_xml = clm_eob_comments_xml + "</EOB_CMTS>"
        Try
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_clm_eob_cmts", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_EOB_CMT_XML", OracleType.Clob).Value = clm_eob_comments_xml
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = clmHdrId
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                btnCommnentRebind_Click(btnCommnentRebind, EventArgs.Empty)
                ValidateDXandRMI()
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Message.Replace("""", "'"))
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
        If hfrgComment.Value = "saveComment" Then
            rwComments.Visible = False
            hfrgComment.Value = ""
        Else
            rwComments.VisibleOnPageLoad = True
        End If

    End Sub

    Public Sub ManageDxUsage(ByVal clmDetID As String, ByVal dxField As String)
        Try
            Dim query As String = " BEGIN " &
                                       "   /*  Evaluate changes */ " &
                                        "  IF NVL(clm_pkg.get_dx_usg_str(:P_CLM_DET_ID ), '~')  " &
                                                   "   <> NVL( :P_DX_FIELD , '~') THEN    " &
                                              " /* Manage Claim Detail DX Usage */" &
                                             "  clm_pkg.manage_clm_dx_usg(:P_CLM_DET_ID, :P_DX_FIELD) ; " &
                                        "  END IF ; " &
                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                  " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := SQLERRM ; " &
                                 " END ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If dxField = "" Then
                cmd.Parameters.Add("P_DX_FIELD", OracleType.VarChar).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_DX_FIELD", OracleType.VarChar).Value = dxField
            End If
            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.Number).Value = clmDetID

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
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

    Public Sub ManageClmDxUsage(ByVal clmDetID As String, ByVal dxField As String)
        Try
            Dim query As String = " BEGIN " &
                                          "  IF  :P_DX_FIELD IS NOT NULL THEN " &
                                                "  clm_pkg.manage_clm_dx_usg(:P_CLM_DET_ID, :P_DX_FIELD ) ;   " &
                                        "   END IF ; " &
                                                " :P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := SQLERRM ; " &
                                  " END ; "

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If dxField = "" Then
                cmd.Parameters.Add("P_DX_FIELD", OracleType.VarChar, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_DX_FIELD", OracleType.VarChar, 10).Value = dxField
            End If
            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.VarChar, 10).Value = clmDetID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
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

    Protected Sub rgClaimLines_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClaimLines.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClaimLines_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClaimLines.ItemInserted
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

    Protected Sub rgClaimLines_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClaimLines.ItemUpdated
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

    Protected Sub rgClaimLines_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClaimLines.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If hfClaimLineEdit.Value = "disable" Then
                BindViewPage(rgClaimLines, "Claim Lines", "Batch")
            End If
        End If

        If hfClaimLinePrevRow.Value = "" Then
            If rgClaimLines.MasterTableView.Items.Count > 0 And rgClaimLines.SelectedIndexes.Count = 0 Then
                rgClaimLines.Items(0).Selected = True
                rgClaimLines.SelectedIndexes.Add(0)
                rgClaimLines.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
            End If
        Else
            If rgClaimLines.MasterTableView.FindItemByKeyValue("clm_det_id", Convert.ToDecimal(hfClaimLinePrevRow.Value)) IsNot Nothing Then
                rgClaimLines.MasterTableView.FindItemByKeyValue("clm_det_id", Convert.ToDecimal(hfClaimLinePrevRow.Value)).Selected = True
                hfClaimLinePrevRow.Value = ""
            ElseIf rgClaimLines.MasterTableView.Items.Count > 0 Then
                rgClaimLines.Items(0).Selected = True
                rgClaimLines.SelectedIndexes.Add(0)
            End If
            rgClaimLines.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgClaimLines.MasterTableView.Items.Count = 0 Then
            rtbEOB.Text = ""
            rtbTooth.Text = ""
            rtbSurface.Text = ""
            rtbStatementDate.Text = ""
            rtbDRgCode.Text = ""
            rtbREV.Text = ""
            rtbPOS.Text = ""
            rtbTOS.Text = ""
            rtbProc.Text = ""
            rtbMod.Text = ""
            rtbInel.Text = ""
            rtbManualInel.Text = ""
            rtbOtherInel.Text = ""
            rtbAccident.Text = ""
            rtbInjury.Text = ""
            rtbGrp.Text = ""
            rtbTreaty.Text = ""

        End If

    End Sub

    Protected Sub btnFinalProcess_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnFinalProcess.Click


        ''assigning where clause to claimhdrs and rebind the grid
        getProviderDet()
        ''-- Refresh Claim Details
        Dim clmdetailID As String = rgClaimLines.MasterTableView.GetSelectedItems(0).GetDataKeyValue("clm_det_id").ToString()
        BindClaimLine()
        BindClaimDetails(clmdetailID)
        ''-- Now the users should not be able to press F10 Cpoy disable commit key
        ''Reset the buttons-Do not allow updates in Claims 
        ''rbAttachments.Visible = False
        imgAttach.Enabled = False
        Dim cmdItem As GridCommandItem = DirectCast(rgClaimLines.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
        DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
        rbComment.Enabled = False
        rbAutoCode.Enabled = False
        rbProcess.Enabled = False
        rbAuthorize.Visible = True
        rbTrialEOB.Visible = True
        rbAuthorize.Enabled = True
        rbAuthorize.ForeColor = Drawing.Color.Green
        rbAuthorize.Font.Bold = True
        rbUnAuthorize.Visible = True
        rbTrialEOB.Enabled = True
        rbUnAuthorize.Enabled = True
        rcbAccLevel.Enabled = False
        rgClaimLines.AllowSorting = False
        rgClaimLines.Rebind()
        '' for show the button
        hfBtnDisply.Value = "Y"
        ''clm_pkg_pll.disable_edit-saravanan
        hfProcessPressed.Value = "YES"
        hfDTLProcessed.Value = "Y"
        DisableEdit()

        rbComment.Visible = True
        rbComment.Enabled = False
    End Sub

    Public Sub BindClaimLine()
        Dim cmd As New OracleCommand
        Dim daClaimLine As New OracleDataAdapter
        Dim dsClaimLine As New System.Data.DataSet

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If

        Try
            Dim query As String = " SELECT " &
                                                "    cd.clm_det_id " &
                                                "  , SUM(cd.amount_charged) OVER()                                                       TotalAmt" &
                                                "  , SUM(cd.repriced_amount) OVER()                                                      RepricedTotAmt " &
                                                "  , SUM(cd.amount_paid) OVER()                                                          TotalAmtPaid " &
                                                "  , cd.dos_from " &
                                                "  , cd.dos_to " &
                                                "  , cd.pln_prt_id " &
                                                "  , cd.patient_pty_id " &
                                                "  , bc.ben_code   " &
                                                "  , bc.description " &
                                                "  , ic.ine_code                                                                            inelCode " &
                                                "  , tc.toh_code " &
                                                "  , tc.toh_id                                                                                 tooth_id" &
                                                "  , sc.sur_id                                                                                  surface_id" &
                                                "  , acc.acdt_code                                                                              acdt_code " &
                                                "  , sc.sur_code " &
                                                "  , ic.ine_comment " &
                                                "  , c.conf_code " &
                                                "  , c.admission_date " &
                                                "  , c.discharge_date " &
                                                "  , cd.entered_pos_code " &
                                                "  , cd.entered_tos_code " &
                                                "  , cd.entered_prc_code " &
                                                "  , cd.entered_mod_code " &
                                                "  , cd.entered_rev_code " &
                                                "  , cd.entered_toh_code " &
                                                "  , cd.entered_sur_code " &
                                                "  , cd.amount_charged " &
                                                "  , cd.units " &
                                                "  , cd.repriced_amount " &
                                                "  , cd.amount_paid " &
                                                "  , cd.dup_override_flag " &
                                                "  , cd.u_and_c_amount " &
                                                "  , cd.manual_inel_amount " &
                                                "  , cd.other_carrier_allowed_amount " &
                                                "  , cd.other_carrier_paid_amount " &
                                                "  , cd.other_carrier_savings_amount " &
                                                "  , cd.deductible_amount " &
                                                "  , cd.co_insurance_amount " &
                                                "  , cd.copay_amount " &
                                                "  , cd.ineligible_amount " &
                                                "  , cd.provider_discount_amount " &
                                                "  , cd.clm_hdr_id " &
                                                "  , clm_pkg.get_dx_usg_str(clm_det_id)                                                         dx_sequence " &
                                                "  , cd.dup_override_by " &
                                                "  , cd.dup_override_date " &
                                                "  , cd.u_and_c_overridden_by " &
                                                "  , cd.clm_line_order " &
                                                "  , cd.pos_id " &
                                                "  , cd.ben_id  " &
                                                "  , cd.ine_id " &
                                                "  , cd.toh_id     " &
                                                "  , cd.sur_id" &
                                                "  , cd.manual_ine_id " &
                                                "  , cd.other_carrier_ine_id " &
                                                "  , cd.acdt_id " &
                                                "  , cd.conf_id  " &
                                                "  , cd.inj_inc_id " &
                                                "  , cd.remark_code" &
                                                "  , (SELECT count(*) FROM suggested_benefit_codes sbc WHERE sbc.clm_det_id=cd.clm_det_id)      Suggcount " &
                                                "  , mic.ine_code                                                                               manualInelCode " &
                                                "  , ocic.ine_code                                                                              OthrInelCode " &
                                                "  , (SELECT description FROM place_of_services pos WHERE pos.pos_id=cd.pos_id)                 pos_desc " &
                                                "  , (SELECT description FROM type_of_services tos WHERE tos.tos_id=cd.tos_id)                  tos_desc " &
                                                "  , (SELECT description FROM modifiers mod WHERE mod.mod_id=cd.mod_id)                         mod_desc " &
                                                "  ,  ii.injury_date  injuryDate " &
                                                "  ,  ii.closed_injury_date  closedinjuryDate " &
                                  " FROM " &
                                                " claim_details cd " &
                                                " LEFT JOIN benefit_codes bc  ON (bc.ben_id = cd.ben_id) " &
                                                " LEFT JOIN ineligible_codes ic ON (ic.ine_id = cd.ine_id) " &
                                                " LEFT JOIN ineligible_codes mic ON (mic.ine_id = cd.manual_ine_id) " &
                                                " LEFT JOIN ineligible_codes ocic ON (ocic.ine_id = cd.other_carrier_ine_id) " &
                                                " LEFT JOIN confinements c ON (c.conf_id= cd.conf_id) " &
                                                " LEFT JOIN accidents acc ON (acc.acdt_id= cd.acdt_id) " &
                                                " LEFT JOIN surface_codes sc ON (sc.sur_id= cd.sur_id) " &
                                                " LEFT JOIN tooth_codes tc ON (tc.toh_id= cd.toh_id) " &
                                                " LEFT JOIN injury_incidents ii ON (ii.inj_inc_id=cd.inj_inc_id  ) " &
                                  " WHERE " &
                                                " cd.clm_hdr_id=:P_CLM_HDR_ID " &
                                  " ORDER BY " &
                                                " cd.clm_line_order "

            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 10).Value = hfClmHdrId.Value
            daClaimLine.SelectCommand = cmd
            daClaimLine.Fill(dsClaimLine)
            rgClaimLines.DataSource = dsClaimLine
            rgClaimLines.DataSourceID = String.Empty
            rgClaimLines.DataBind()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            dsClaimLine.Dispose()
            daClaimLine.Dispose()
            cmd.Dispose()
        End Try
    End Sub

    Public Sub BindClaimDetails(ByVal claimDetID As String)
        Dim drDetails As OracleDataReader

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If

        Try
            Dim query As String = String.Format("SELECT " &
                                                   " (SELECT ine_comment FROM ineligible_codes WHERE ine_id = clm_det.ine_id)                       inel " &
                                                " FROM " &
                                                       " claim_details clm_det " &
                                            " WHERE " &
                                                       " clm_det_id = {0} ", claimDetID)

            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            drDetails = cmd.ExecuteReader()
            If drDetails.HasRows Then
                drDetails.Read()
                rtbInel.Text = drDetails("inel").ToString
            End If
            drDetails.Close()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rbAuthorize_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbAuthorize.Click
        Dim noteSeg As String = String.Empty
        hfAccLvlID.Value = rcbAccLevel.SelectedValue
        Dim drRecords As OracleDataReader
        Dim claimEstimate As String = ""
        ''check if form has changd-Not implemented
        '' for commit the form
        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If

        Try
            Dim query As String = " DECLARE " &
                                              " l_form_type varchar2(10) ; " &
                                              " l_frm_typ_id number ; " &
                                              " l_received_date DATE ; " &
                                              " l_claim_ref varchar2(20) ;" &
                                    " BEGIN " &
                                              " l_frm_typ_id := :P_FRM_TYP_ID ; " &
                                              " SELECT claim_ref INTO l_claim_ref FROM claim_hdrs WHERE clm_hdr_id = :P_CLM_HDR_ID ;" &
                                              " /*  Get the current form type */ " &
                                                          " SELECT frm_typ_code INTO l_form_type " &
                                                          " FROM claim_form_types  " &
                                                          " WHERE frm_typ_id = l_frm_typ_id ; " &
                                                          " /* Commit the claim  */ " &
                                            " BEGIN " &
                                                           " exm_pkg.authorize_claim(:P_CLM_HDR_ID, :P_ACC_LVL_ID) ; " &
                                                           " /* Success Message */ " &
                                                           " :P_MESSAGE := 'Claim# ' || l_claim_ref || ' has been sucessfully authorized' ; " &
                                                              " /* Ensure that the commit was successful */ " &
                                                              " EXCEPTION " &
                                                                     " WHEN OTHERS THEN " &
                                                                     " :P_MESSAGE := 'Can not Authorize this claim.  Please contact Admin' ; " &
                                                                     " RETURN ; " &
                                            " END ; " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Can not Authorize this claim.  Please contact Admin' ; " &
                                  " END ; "
            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = hfClmHdrId.Value
            cmd.Parameters.Add("P_FRM_TYP_ID", OracleType.Number).Value = hfFrmTypId.Value
            cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.VarChar).Value = hfAccLvlID.Value

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()

            Try
                Dim queNotes As String = String.Format(" SELECT " &
                                                                 " (SELECT not_pkg.get_note_context_seq FROM  dual)     noteContext " &
                                                                " ,( SELECT clm_pkg.is_claim_estimate({0}) FROM dual)   clmEstimate " &
                                                        " FROM " &
                                                                " dual ", hfClmHdrId.Value)

                con.Open()
                cmd = New OracleCommand(queNotes, con)
                drRecords = cmd.ExecuteReader()
                If drRecords.HasRows Then
                    drRecords.Read()
                    globalNoteContext = drRecords("noteContext")
                    claimEstimate = drRecords("clmEstimate")
                End If
                drRecords.Close()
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

            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value <> "Can not Authorize this claim.  Please contact Admin" Then
                ''-- Success Message
                ''close form
                If claimEstimate <> "TRUE" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "close", "CloseWindow();", True)
                End If
            End If

            ''get rid of records
            hfRecvDate.Value = hfPrevValRecvDate.Value
            ''clear form
            ''allow_edit
            '' enforce field security
            enforceFieldSecurity()
            ''reset claim confirmation context
            hfGlobalNoteClaimConext.Value = globalNoteContext
            ''position cursor to claim Hdrs
            ''rebind the grid
            ''Reset the buttons
            imgAttach.Enabled = True
            Dim cmdItem As GridCommandItem = DirectCast(rgClaimLines.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = True
            DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = True
            rbComment.Enabled = True
            rbComment.Visible = True
            rbAutoCode.Enabled = True
            rbProcess.Enabled = True
            rbUnAuthorize.Visible = False
            rbAuthorize.Visible = False
            rbTrialEOB.Visible = False
            rcbAccLevel.Visible = True
            rcbAccLevel.Enabled = True
            If hfProcessPressed.Value <> "YES" Then
                PageRestrictions()
            Else
                DisableEdit()
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
        End Try
        If errMsg.Value <> "Can not Authorize this claim.  Please contact Admin" Then
            Session("transObjectProcess").Commit()
            Session("connectionObjectProcess").Close()
        Else
            Session("transObjectProcess").Rollback()
            Session("connectionObjectProcess").Close()
        End If
        hfProcessPressed.Value = "NO"
        ''-- In case of pre-treatment claim, show the EOB
        If claimEstimate = "TRUE" Then
            ScriptManager.RegisterClientScriptBlock(Me.Page, [GetType](), "alertScript", "claimEstimate();", True)
        End If
    End Sub

    Protected Sub rbUnAuthorize_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbUnAuthorize.Click
        Dim l_clm_hdr_id As String = ""
        '' -- The rollback clears the form.  so remember the claim id
        l_clm_hdr_id = hfClmHdrId.Value

        ''Rollback
        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If
        Session("transObjectProcess").Rollback()
        Session("connectionObjectProcess").Close()
        hfProcessPressed.Value = "NO"

        If hfProcessPressed.Value <> "YES" Then
            PageRestrictions()
        Else
            DisableEdit()
        End If
        If hfFrmTypCode.Value <> "REFUND" Then
            BindClaimLine()
        End If

        ''where query
        ''assigning where clause to claimhdrs and rebind the grid
        getProviderDet()
        ''specific form types
        If hfFrmTypCode.Value = "UB92" Then
            rgDiagnosis.Rebind()
        End If
        rbComment.Visible = True
        rbAutoCode.Visible = True
        Dim cmdItem As GridCommandItem = DirectCast(rgClaimLines.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = True
        DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = True
        rgClaimLines.MasterTableView.GetColumn("DeleteCommandColumn").Display = True
        rgClaimLines.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.Click
        imgAttach.Enabled = True
        rbProcess.Visible = True
        rbComment.Enabled = True
        rbProcess.Enabled = True
        rbAutoCode.Enabled = True
        rcbAccLevel.Enabled = True
        rbUnAuthorize.Visible = False
        rbAuthorize.Visible = False
        rbTrialEOB.Visible = False
        rgClaimLines.AllowSorting = True
        rgClaimLines.Rebind()
        rcbAccLevel.Visible = True
        rcbAccLevel.Text = String.Empty
        rcbAccLevel.ClearSelection()
        hfBtnDisply.Value = "N"
    End Sub

    Protected Sub btnProcessTrialEOB_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnProcessTrialEOB.Click

        Try

            If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
                Session("connectionObjectProcess").Open()
                Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
            End If

            cmd = New OracleCommand("backst_claim_pkg.create_trial_eob_xml", Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = hfClmHdrId.Value

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value = "SUCCESS" Then
                ValidateDXandRMI()
                Dim reportName As String = "eob_trial_temp"
                Dim paramList As String = "+P_CLM_HDR_ID=" & hfClmHdrId.Value & "+PARAMFORM=NO"
                report.RunReport(reportName, "PDF", paramList)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            If errMsg.Value <> "SUCCESS" Then
                Session("transObjectProcess").Rollback()
                Session("connectionObjectProcess").Close()
            End If
        End Try
    End Sub

    Protected Sub btnProcessTrialEOBTrdx_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnProcessTrialEOBTrdx.Click

        Try

            If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
                Session("connectionObjectProcess").Open()
                Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
            End If

            cmd = New OracleCommand("backst_claim_pkg.create_trial_eob_xml", Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = hfClmHdrId.Value

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value = "SUCCESS" Then
                ValidateDXandRMI()
                Dim reportName As String = "EobTrialTemp"
                Dim paramList As String = "+P_CLM_HDR_ID=" & hfClmHdrId.Value
                Dim OutFileName As String = ""
                OutFileName = l_wsClaims.RunClaimsEntryReport(paramList, reportName)
                If OutFileName.Split("|")(0) = "ERROR" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(OutFileName.Split("|")(1).ToString)
                Else
                    report.ShowBlobDirFile(OutFileName.Split("|")(1).ToString)
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            If errMsg.Value <> "SUCCESS" Then
                Session("transObjectProcess").Rollback()
                Session("connectionObjectProcess").Close()
            End If
        End Try
    End Sub

    Protected Sub rbTrialEOB_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbTrialEOB.Click

    End Sub

    Protected Sub rgClaimLineRefund_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgClaimLineRefund.ItemCommand
        If e.CommandName = "RebindGrid" Then
            rgClaimLineRefund.DataSourceID = sdsClaimLinesRefund.ID
            rgClaimLineRefund.Rebind()
        End If

        If e.CommandName = "RowClick" Then
            Dim ClmDetId As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString
            GetRecords(ClmDetId)
            Dim ClmRefundDosFrom As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DOS_FROM").ToString
            Dim ClmRefundDosTo As String = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DOS_TO").ToString
            Dim clmRefundPlnTypCode As String = TryCast(e.Item.FindControl("lblITPlanTypeCode"), Label).Text
            Dim result As String = l_wsClaims.GetDetails(ClmRefundDosFrom, ClmRefundDosTo, hfClmHdrId.Value, clmRefundPlnTypCode, hfPatientPtyID.Value, hfInsuredPtyID.Value, "")
            If result.Split("|")(2) = "SUCCESS" Then
                rtbRefundGrp.Text = result.Split("|")(0)
            End If
        End If

        If Not hfSelectedTab.Value = "" Then
            rtsForms.FindTabByValue(hfSelectedTab.Value).Selected = True
            hfSelectedTab.Value = ""
            rmpForms.FindPageViewByID(rtsForms.SelectedTab.PageViewID).Selected = True
            rtsForms_TabClick(rtsForms, New Telerik.Web.UI.RadTabStripEventArgs(rtsForms.SelectedTab))
        End If

        If e.CommandName = "InitInsert" Or e.CommandName = "Update" Or e.CommandName = "Delete" Then
            Dim l_clm_det_id As String = ""
            Dim l_dos_from As String = ""
            Dim l_dos_to As String = ""
            Dim l_amt_charged As String = ""
            Dim l_ine_id As String = ""
            Dim l_clm_hdr_id As String = ""
            Dim l_ben_id As String = ""
            Dim l_pln_prt_id As String = ""
            Dim l_mode As String = ""
            If e.CommandName = "InitInsert" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_clm_det_id = ""
                l_mode = "INSERT"
                l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                l_amt_charged = argument.NewValues("amount_charged").ToString()
                If argument.NewValues("INE_CODE").ToString() = "Select" Then
                    l_ine_id = ""
                Else
                    l_ine_id = argument.NewValues("INE_CODE").ToString()
                End If
                If argument.NewValues("BEN_CODE").ToString() = "Select" Then
                    l_ben_id = ""
                Else
                    l_ben_id = argument.NewValues("BEN_CODE").ToString()
                End If
                l_pln_prt_id = argument.NewValues("pln_prt_id").ToString()
                l_clm_hdr_id = hfClmHdrId.Value
            End If
            If e.CommandName = "Update" Then
                Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
                l_mode = "UPDATE"
                l_clm_det_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString
                l_dos_from = Format(argument.NewValues("DOS_FROM"), "dd-MMM-yyyy").ToString()
                l_dos_to = Format(argument.NewValues("DOS_TO"), "dd-MMM-yyyy").ToString()
                l_amt_charged = argument.NewValues("amount_charged").ToString()
                If argument.NewValues("INE_CODE").ToString() = "Select" Then
                    l_ine_id = ""
                Else
                    l_ine_id = argument.NewValues("INE_CODE").ToString()
                End If
                If argument.NewValues("BEN_CODE").ToString() = "Select" Then
                    l_ben_id = ""
                Else
                    l_ben_id = argument.NewValues("BEN_CODE").ToString()
                End If
                l_pln_prt_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pln_prt_id").ToString
                l_clm_hdr_id = hfClmHdrId.Value
            End If
            If e.CommandName = "Delete" Then
                l_clm_det_id = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_det_id").ToString
                l_mode = "DELETE"
                l_dos_from = ""
                l_dos_to = ""
                l_amt_charged = ""
                l_ben_id = ""
                l_ine_id = ""
                l_pln_prt_id = ""
                l_clm_hdr_id = hfClmHdrId.Value
            End If
            Insert_Update_DeleteClaimLineRefund(l_clm_det_id, l_mode, l_dos_from, l_dos_to, l_amt_charged, l_ben_id, l_ine_id, l_pln_prt_id, l_clm_hdr_id)
        End If
    End Sub

    Protected Sub Insert_Update_DeleteClaimLineRefund(ByVal clmDetID As String, ByVal mode As String, ByVal DosFrom As String, ByVal DosTo As String, ByVal AmtCharged As String, ByVal BenID As String, ByVal ineID As String, ByVal plnPrtID As String, ByVal ClmHdrID As String)
        Dim result As String = "SUCCESS"
        Dim ClaimLine_xml As String = String.Empty
        ClaimLine_xml = "<CLM_LINES>"
        ClaimLine_xml = ClaimLine_xml + " <CLM_LINE>"
        ClaimLine_xml = ClaimLine_xml + " <CLM_DET_ID>" + clmDetID + "</CLM_DET_ID>"
        ClaimLine_xml = ClaimLine_xml + "<DOS_FROM>" + DosFrom + "</DOS_FROM>"
        ClaimLine_xml = ClaimLine_xml + "<DOS_TO>" + DosTo + "</DOS_TO>"
        ClaimLine_xml = ClaimLine_xml + "<PLN_PRT_ID>" + plnPrtID + "</PLN_PRT_ID>"
        ClaimLine_xml = ClaimLine_xml + "<AMT_CHARGED>" + AmtCharged + "</AMT_CHARGED>"
        ClaimLine_xml = ClaimLine_xml + "<BEN_ID>" + BenID + "</BEN_ID>"
        ClaimLine_xml = ClaimLine_xml + "<INE_ID>" + ineID + "</INE_ID>"
        ClaimLine_xml = ClaimLine_xml + "</CLM_LINE>"
        ClaimLine_xml = ClaimLine_xml + "</CLM_LINES>"
        Try
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_claim_det_refund", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_LINES_XML", OracleType.Clob).Value = ClaimLine_xml
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = ClmHdrID
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                If mode <> "DELETE" And hfProcessAutoSave.Value = "Y" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {rbrefundProcess_OnClientClicked(); }, 100);", True)
                End If
                ValidateDXandRMI()
                If hfAutoSaveFunction.Value = "ACCUM_QUERY" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {AccumulatorClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                ElseIf hfAutoSaveFunction.Value = "NOTES" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {NotesClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                ElseIf hfAutoSaveFunction.Value = "EDI_LINES" Then
                    ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {EDILineClick(); }, 100);", True)
                    hfAutoSaveFunction.Value = ""
                End If
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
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

    Protected Sub rgClaimLineRefund_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgClaimLineRefund.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Charge Amt - {0}?');", TryCast(dataItem.FindControl("lblAmtCharged"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgClaimLineRefund_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgClaimLineRefund.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgClaimLineRefund_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgClaimLineRefund.ItemInserted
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

    Protected Sub rgClaimLineRefund_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgClaimLineRefund.ItemUpdated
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

    Protected Sub rgClaimLineRefund_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgClaimLineRefund.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If hfClaimLineEdit.Value = "disable" Then
                BindViewPage(rgClaimLineRefund, "Claim Lines", "Batch")
            End If
        End If
        If rgClaimLineRefund.MasterTableView.Items.Count <> 0 And rgClaimLineRefund.SelectedIndexes.Count = 0 And rgClaimLineRefund.EditIndexes.Count = 0 Then
            rgClaimLineRefund.SelectedIndexes.Add(0)
            rgClaimLineRefund.MasterTableView.Items(0).Selected = True
            rgClaimLineRefund.MasterTableView.Items(0).FireCommandEvent("RowClick", "")
        End If
    End Sub

    Protected Sub rgProcedures_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgProcedures.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProcedures_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgProcedures.ItemInserted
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

    Protected Sub rgProcedures_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProcedures.ItemUpdated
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

    Protected Sub rgProcedures_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProcedures.PreRender
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If hfClaimDiagnosisEdit.Value = "disable" Then
                BindViewPage(rgProcedures, "Procedures", "Batch")
            End If
        End If
    End Sub

    Protected Sub btnAutoCode_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAutoCode.Click
        Dim result As String = String.Empty
        ''save txns not implemented -Dhamu

        con = New OracleConnection(l_ConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Try

            Dim query As String = "  BEGIN " &
                                            " If :P_CLM_STA_ID = clm_pkg.get_clm_sta_id('ADJUDICATE') AND :P_COMPLETE_FLAG = 'N' THEN " &
                                                " ben_rul_pkg.determine_benefits(:P_CLM_HDR_ID) ; " &
                                                " COMMIT; " &
                                            " ELSE " &
                                                " :P_MESSAGE := 'The status should be ADJUDICATE'; " &
                                                " RETURN ;" &
                                            "  END IF; " &
                                                " :P_MESSAGE := 'SUCCESS' ;" &
                                    " END ;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = hfClmHdrId.Value
            cmd.Parameters.Add("P_CLM_STA_ID", OracleType.VarChar, 30).Value = hfClmStaID.Value
            cmd.Parameters.Add("P_COMPLETE_FLAG", OracleType.VarChar, 2).Value = hfCompleteFlag.Value

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value = "SUCCESS" Then
                ValidateDXandRMI()
                ''--Refresh Claim Details
                rgClaimLines.DataSourceID = sdsClaimLines.ID
                rgClaimLines.Rebind()
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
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

    Protected Sub rgProcessPreEx_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgProcessPreEx.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then  ' While add and cancel datakeyvalue not find. To avoid it.
                preExID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pre_ex_id").ToString
            End If
            rgProcessPreEx.ClientSettings.Selecting.AllowRowSelect = False
        Else
            rgProcessPreEx.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "RowClick" Then
            preExID = ""
        End If

        If e.CommandName = "Update" Then
            Dim preExID As Integer = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("pre_ex_id")
            Dim preExFlag As String = TryCast(e.Item.FindControl("rcbEPreExistFlag"), RadComboBox).SelectedValue
            Dim l_msg As OracleParameter
            Try
                Dim query As String = " BEGIN " &
                                          " /* Store the change as pragma commit */ " &
                                           " clm_pkg.manage_pre_ex_pty_dx( " & preExID & ", '" & preExFlag & "') ;  " &
                                            " :P_MESSAGE := 'SUCCESS'; " &
                                                " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'PROBLEM IN UPDATING RECORD - ' || SQLERRM ; " &
                                      " END;"
                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
                l_msg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(l_msg)
                cmd.ExecuteNonQuery()
                l_msg.Value = l_msg.Value.ToString().Trim()
                If l_msg.Value.ToString <> "SUCCESS" Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(l_msg.Value.ToString)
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
            rgProcessPreEx.Rebind()
        End If
    End Sub

    Protected Sub rgComments_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgComments.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("CommentsDelCmdClmn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this EOB - {0}?');", TryCast(dataItem.FindControl("lblEobCode"), Label).Text)
            End If
        End If
    End Sub

    Protected Sub rgProcessPreEx_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgProcessPreEx.PreRender
        If preExID = "" Then
            If rgProcessPreEx.Items.Count > 0 And rgProcessPreEx.EditIndexes.Count = 0 And Not rgProcessPreEx.MasterTableView.IsItemInserted And rgProcessPreEx.SelectedIndexes.Count = 0 Then
                rgProcessPreEx.Items(0).Selected = True
                rgProcessPreEx.SelectedIndexes.Add(0)
            End If
        Else
            If rgProcessPreEx.MasterTableView.FindItemByKeyValue("pre_ex_id", Convert.ToDecimal(preExID)) IsNot Nothing Then
                rgProcessPreEx.MasterTableView.FindItemByKeyValue("pre_ex_id", Convert.ToDecimal(preExID)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgProcessPreEx_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgProcessPreEx.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
            If DataBinder.Eval(item.DataItem, "pre_exist_cond_flag").ToString <> "P" Then
                TryCast(item("pre_exist_cond_flag"), TableCell).Enabled = False
            Else
                If DataBinder.Eval(item.DataItem, "preExCount").ToString = 0 Then
                    TryCast(item("pre_exist_cond_flag"), TableCell).Enabled = False
                End If
            End If
        End If
    End Sub

    Protected Sub rbRefundAuthorize_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRefundAuthorize.Click
        ''-- Change the Status of claim
        rcbStatus.Enabled = True
        ''-- Save level
        hfRefundAccLvlID.Value = rcbRefundAccural.SelectedValue
        hfClmAccLvlID.Value = hfRefundAccLvlID.Value

        If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
            Session("connectionObject").Open()
            Session("transObject") = Session("connectionObject").BeginTransaction()
        End If

        Try
            Dim query As String = " BEGIN " &
                                        " UPDATE claim_hdrs " &
                                         " SET " &
                                                "   complete_flag = 'Y'  " &
                                                " , acc_lvl_id = :P_ACC_LVL_ID " &
                                                " , clm_sta_id = clm_pkg.get_clm_sta_id('PAID')  " &
                                         " WHERE " &
                                                " clm_hdr_id=:P_CLM_HDR_ID ; " &
                                          " :P_MESSAGE := 'SUCCESS'; " &
                                        " EXCEPTION " &
                                            "   WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'PROBLEM IN UPDATING RECORD - ' || SQLERRM ; " &
                                   " END ; "

            cmd = New OracleCommand(query, Session("connectionObject"))
            cmd.Transaction = Session("transObject")
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number, 10).Value = hfClmAccLvlID.Value
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = hfClmHdrId.Value
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value = "SUCCESS" Then
                Session("transObject").Commit()
                Session("connectionObject").Close()
                ValidateDXandRMI()
                hfProcessPressed.Value = "NO"
                ''-- Success Message
                ''close form
                ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "close", "CloseWindow();", True)
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert("Can not Authorize this claim.  Please contact Admin")
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        End Try

        ''Rebind the ClaimHdrs
        getProviderDet()
        enforceRefundFieldSecurity()
        ''Reset buttons
        Dim cmdItem As GridCommandItem = DirectCast(rgClaimLineRefund.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = True
        DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = True
        rbrefundProcess.Visible = True
        rbrefundProcess.Enabled = True
        rbRefundAuthorize.Visible = False
        rbRefundUnauthorize.Visible = False
    End Sub

    Protected Sub rbRefundUnauthorize_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRefundUnauthorize.Click
        '' -- The rollback clears the form.  so remember the claim id
        ''Rollback
        If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
            Session("connectionObject").Open()
            Session("transObject") = Session("connectionObject").BeginTransaction()
        End If
        Session("transObject").Rollback()
        Session("connectionObject").Close()
        hfProcessPressed.Value = "NO"
        '' allow edit--saravanan did in pageload
        ''where query
        rgClaimLineRefund.Rebind()
        ''assign where condition and rebind claimhdrs grid
        getProviderDet()

        Dim cmdItem As GridCommandItem = DirectCast(rgClaimLineRefund.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = True
        DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = True
        rgClaimLineRefund.MasterTableView.GetColumn("DeleteCommandColumn").Display = True
        rgClaimLineRefund.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.Click
        rbrefundProcess.Enabled = True
        rbrefundProcess.Visible = True
        rbRefundUnauthorize.Visible = False
        rbRefundAuthorize.Visible = False
        If hfProcessPressed.Value <> "YES" Then
            PageRestrictions()
        Else
            DisableEdit()
        End If
    End Sub

    Protected Sub btnRefundProcess_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRefundProcess.Click
        Dim refundAccLvlID As OracleParameter
        '' for rollback and commit -Begin transaction
        If Session("connectionObject").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                Session("connectionObject").Open()
                Session("transObject") = Session("connectionObject").BeginTransaction()
            End If
        End If
        Try

            Dim query As String = " DECLARE " &
                                              " l_total		NUMBER ; " &
                                              " u_and_c_amt  	NUMBER ; " &
                                              " l_percentile 	NUMBER ; " &
                                              " l_zip_code   	varchar2(10) ; " &
                                              " l_clm_hdr_id 	NUMBER ; " &
                                              " l_ine_id     	NUMBER ; " &
                                              " l_amt  		number ; " &
                                              " l_where     	varchar2(1024) ; " &
                                     " BEGIN " &
                                             " /* Only if the status in PAY and COMPLETE = 'N' */ " &
                                             " IF :P_CLM_STA_ID = clm_pkg.get_clm_sta_id('PAY') AND :P_COMPLETE_FLAG = 'N' THEN   " &
                                                 " /* Check if the level was chosen */ " &
                                                     " IF :P_ACC_LVL_ID IS NULL THEN " &
                                                         "  /* Try to assign a level */  " &
                                                         " /* Logic written in clm_pkg_pll.assign_refund_acc_level */ " &
                                      " BEGIN " &
                                            "  /* Check if the network selections of this claim repricing, provider and the patient match. */  " &
                                            " IF exm_pkg.get_accr_lvl_id(:P_CLM_HDR_ID) = clm_pkg.get_acc_lvl_id('NET') THEN " &
                                             " :P_ACC_LVL_ID := clm_pkg.get_acc_lvl_id('NET') ; " &
                                            " ELSE " &
                                             " :P_ACC_LVL_ID := clm_pkg.get_acc_lvl_id('STAND') ; " &
                                            " END IF ; " &
                                           " END ; " &
                                                         " /*  Still could not find */ " &
                                                         " IF :P_ACC_LVL_ID IS NULL THEN " &
                                                               " :P_MESSAGE := 'Please Select Level' ; " &
                                                               " RETURN ; " &
                                                          " END IF ; " &
                                                     " END IF ; " &
                                                   " /* Process refund claim */ " &
                                                   "  exm_pkg.process_refund_claim(:P_CLM_HDR_ID) ; " &
                                              " ELSE " &
                                                    " :P_MESSAGE := 'The status should be PAY' ; " &
                                                   "  RETURN ; " &
                                               "  END IF ; " &
                                               " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                                " WHEN OTHERS THEN" &
                                                    " :P_MESSAGE := 'Error: ' || SQLERRM ; " &
                                " END ; "

            cmd = New OracleCommand(query, Session("connectionObject"))
            cmd.Transaction = Session("transObject")
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_STA_ID", OracleType.Number, 10).Value = hfClmStaID.Value
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = hfClmHdrId.Value
            cmd.Parameters.Add("P_COMPLETE_FLAG", OracleType.VarChar, 1).Value = hfCompleteFlag.Value

            refundAccLvlID = New OracleParameter("P_ACC_LVL_ID", OracleType.Number, 10)
            refundAccLvlID.Direction = Data.ParameterDirection.InputOutput
            refundAccLvlID.Value = IIf(hfRefundAccLvlID.Value = "", DBNull.Value, hfRefundAccLvlID.Value)
            cmd.Parameters.Add(refundAccLvlID)


            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value = "SUCCESS" Then
                rcbRefundAccural.SelectedValue = refundAccLvlID.Value.ToString
                ''show_notes
                ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "displayalertmessage", "showRefundNotes();", True)
                ''assigning where clause to claimhdrs and rebind the grid
                getProviderDet()
                ''-- Refresh Claim Details
                rgClaimLineRefund.Rebind()
                ''-- Now the users should not be able to press F10 Cpoy disable commit key
                ''    -- Do not allow updates in Claims 
                Dim cmdItem As GridCommandItem = DirectCast(rgClaimLineRefund.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                rbrefundProcess.Enabled = False
                rbRefundAuthorize.Visible = True
                rbRefundUnauthorize.Visible = True
                rbRefundAuthorize.Enabled = True
                rbRefundUnauthorize.Enabled = True
                '' disble_edit
                hfProcessPressed.Value = "YES"
                DisableEdit()
            Else
                rbrefundProcess.Enabled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
            End If

        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
        End Try

    End Sub

    Protected Sub btnClaimLineRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnClaimLineRebind.Click
        hfProcessPressed.Value = "YES"
        Dim clmdetailID As String = rgClaimLines.MasterTableView.GetSelectedItems(0).GetDataKeyValue("clm_det_id").ToString()
        BindClaimLine()
        BindClaimDetails(clmdetailID)
        rbProcess.Enabled = True
        Session("transObjectProcess").Rollback()
        Session("connectionObjectProcess").Close()
    End Sub

    Protected Sub btnCommnentRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnCommnentRebind.Click
        rgClaimLines.DataSourceID = sdsClaimLines.ID
        rgClaimLines.Rebind()
    End Sub

    Protected Sub btnRebindUandC_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnRebindUandC.Click
        BindClaimLine()
        Session("transObjectProcess").Rollback()
        Session("connectionObjectProcess").Close()
    End Sub

    Protected Sub btnPreExRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnPreExRebind.Click
        rgProcessPreEx.Rebind()
        Session("transObjectProcess").Rollback()
        Session("connectionObjectProcess").Close()
    End Sub

    Protected Sub rgComments_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgComments.ItemDeleted
        If e.Exception IsNot Nothing Then
            If e.Exception.InnerException IsNot Nothing Then
                e.ExceptionHandled = True
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgComments_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgComments.ItemInserted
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

    Protected Sub rgComments_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgComments.ItemUpdated
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgProcessPreEx_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgProcessPreEx.ItemUpdated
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

    Protected Sub btnComments_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnComments.Click
        rwComments.Visible = True
        If hfClmHdrId.Value <> "" Then
            rgComments.ClientSettings.ClientEvents.OnCommand = "rgComments_OnCommand"
            rgComments.DataSourceID = sdsEOBComments.ID
            rgComments.Rebind()
            rwComments.VisibleOnPageLoad = True
        Else
            rgComments.DataSourceID = sdsEOBComments.ID
            rgComments.Rebind()
            rwComments.VisibleOnPageLoad = True
        End If
        hfbtnComment.Value = ""
    End Sub

    ''-------------------------------------------------------------Added Vijayalakshmi-Claim lines End---------------------------------------------------''

    Protected Sub rgAuditInfo_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAuditInfo.ItemCommand
        If e.CommandName = "InitInsert" Then
            hfClmAdtHdrID.Value = ""
            Dim paidamount As String = ""
            Dim DenyFlag As String = ""
            Dim ExaminerComment As String = ""
            Dim examinedate As String = ""
            Dim RemovedBy As String = ""
            Dim removeddate As String = ""
            Dim AuditType As String = ""
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            DenyFlag = argument.NewValues("examiner_deny_flag").ToString()
            If DenyFlag = "true" Then
                DenyFlag = "Y"
            Else
                DenyFlag = "N"
            End If
            SaveAuditInfo("INSERT", hfPaidAmt.Value, argument.NewValues("adt_hdr_comment").ToString(), DenyFlag, ExaminerComment, examinedate, RemovedBy, removeddate, hfAuditType.Value, hfClmAdtHdrID.Value)

        ElseIf e.CommandName = "RowClick" Then
            hfClmAdtHdrID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_adt_hdr_id").ToString
            hfRemovedBy.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("removed_by").ToString
            hfExamineDate.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("examine_date").ToString

            rgAuditDetails.Rebind()
        ElseIf e.CommandName = "Update" Then
            hfClmAdtHdrID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_adt_hdr_id").ToString
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            SaveAuditInfo("UPDATE", "", argument.NewValues("adt_hdr_comment").ToString(), "", "", "", "", "", "", hfClmAdtHdrID.Value)
        End If

        If e.CommandName = "Delete" Then
            hfClmAdtHdrID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_adt_hdr_id").ToString
            SaveAuditInfo("DELETE", "", "", "", "", "", "", "", "", hfClmAdtHdrID.Value)
            hfClmAdtHdrID.Value = ""
        End If

        If e.CommandName = "InitInsert" Then
            rgAuditInfo.MasterTableView.ClearSelectedItems()
            rgAuditDetails.Rebind()
        End If


        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            rgAuditInfo.ClientSettings.Selecting.AllowRowSelect = False
            rgAuditInfo.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAuditInfo.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgAuditInfo.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "RebindGrid" Then
            rgAuditInfo.Rebind()
        End If

    End Sub

    Protected Sub rgAuditInfo_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAuditInfo.ItemDataBound

        'New
        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Audit Comment  - {0}?');", TryCast(dataItem.FindControl("lblAuditorComment"), Label).Text)
            End If

        End If
    End Sub


    Protected Sub rgAuditInfo_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAuditInfo.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAuditInfo_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAuditInfo.ItemInserted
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

    Protected Sub rgAuditInfo_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAuditInfo.ItemUpdated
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

    Protected Sub rgAuditInfo_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAuditInfo.PreRender

        If rgAuditInfo.Items.Count > 0 And rgAuditInfo.SelectedIndexes.Count = 0 And hfInsertMode.Value = "" Then
            rgAuditInfo.Items(0).Selected = True
            rgAuditInfo.SelectedIndexes.Add(0)
            rgAuditInfo.Items(0).FireCommandEvent("RowClick", "")
        End If

        If rgAuditInfo.EditIndexes.Count = 1 Or rgAuditInfo.MasterTableView.IsItemInserted Then
            rgAuditInfo.ClientSettings.Selecting.AllowRowSelect = False
            rgAuditInfo.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAuditInfo.ClientSettings.Selecting.AllowRowSelect = True
            rgAuditInfo.ClientSettings.EnablePostBackOnRowClick = True

        End If

        If rgAuditInfo.MasterTableView.Items.Count = 0 Then
            rgAuditDetails.Rebind()
        End If
        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If hfauditHdrEditng.Value = "disable" Then
                BindViewPage(rgAuditInfo, "Audit Info", "Batch")
            End If
        End If

    End Sub

    Protected Sub rbtnRemove_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnRemove.Click
        If hfClmAdtHdrID.Value <> Nothing Then
            SaveAuditInfo("REMOVE", "", "", "", "", "", Session("UserName"), "", "", hfClmAdtHdrID.Value)
        End If
    End Sub

    Protected Sub rgAuditDetails_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgAuditDetails.ItemCommand
        If e.CommandName = "InitInsert" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim ClmAdtCodeID As String = argument.NewValues("clm_adt_code").ToString()
            Dim AdtDetailComment As String = argument.NewValues("adt_dtl_comment").ToString()
            SaveAuditDetails("INSERT", ClmAdtCodeID, AdtDetailComment, hfClmAdtHdrID.Value)
        ElseIf e.CommandName = "Update" Then
            Dim argument As GridBatchEditingEventArgument = TryCast(e.CommandArgument, GridBatchEditingEventArgument)
            Dim ClmAdtCodeID As String = argument.NewValues("clm_adt_code").ToString()
            Dim AdtDetailComment As String = argument.NewValues("adt_dtl_comment").ToString()
            hfClmAdtDetID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_adt_det_id").ToString
            SaveAuditDetails("UPDATE", ClmAdtCodeID, AdtDetailComment, hfClmAdtHdrID.Value)
        ElseIf e.CommandName = "RowClick" Then
            hfClmAdtDetID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_adt_det_id").ToString
        End If
        If e.CommandName = "InitInsert" Then
            rgAuditDetails.MasterTableView.ClearSelectedItems()
        End If

        If e.CommandName = "Cancel" Or e.CommandName = "PerformInsert" Or e.CommandName = "Update" Then
            rgAuditDetails.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Edit" Or e.CommandName = "InitInsert" Then
            hfSaveChanges.Value = "yes"
            rgAuditDetails.ClientSettings.Selecting.AllowRowSelect = False
            rgAuditDetails.ClientSettings.EnablePostBackOnRowClick = False
        Else
            rgAuditDetails.ClientSettings.Selecting.AllowRowSelect = True
        End If

        If e.CommandName = "Delete" Then
            hfClmAdtDetID.Value = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("clm_adt_det_id").ToString
            SaveAuditDetails("DELETE", "", "", "")
        End If
    End Sub

    Protected Sub rgAuditDetails_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgAuditDetails.ItemDataBound

        If TypeOf e.Item Is GridDataItem Then
            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)
            If e.Item.OwnerTableView.IsItemInserted = False Then
                TryCast(dataItem("DeleteCommandColumn").Controls(0), ImageButton).OnClientClick = String.Format("return confirm('Are you sure you want to delete this Adt Code  - {0}?');", TryCast(dataItem.FindControl("lblAdtCode"), Label).Text)
            End If

        End If
    End Sub

    Protected Sub rgAuditDetails_ItemDeleted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridDeletedEventArgs) Handles rgAuditDetails.ItemDeleted
        If e.Exception IsNot Nothing Then
            e.ExceptionHandled = True
            If e.Exception.InnerException IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.InnerException.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(e.Exception.Message.Replace("""", "'"))
            End If
        End If
    End Sub

    Protected Sub rgAuditDetails_ItemInserted(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridInsertedEventArgs) Handles rgAuditDetails.ItemInserted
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

    Protected Sub rgAuditDetails_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgAuditDetails.ItemUpdated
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

    Protected Sub rgAuditDetails_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgAuditDetails.PreRender

        If rgAuditDetails.MasterTableView.Items.Count <> 0 And rgAuditDetails.MasterTableView.IsItemInserted <> True Then
            If rgAuditDetails.SelectedIndexes.Count = 0 Then
                rgAuditDetails.SelectedIndexes.Add(0)
                rgAuditDetails.MasterTableView.Items(0).Selected = True
            End If
        End If
        If rgAuditDetails.EditIndexes.Count = 1 Or rgAuditDetails.MasterTableView.IsItemInserted Then
            rgAuditDetails.ClientSettings.Selecting.AllowRowSelect = False
            rgAuditDetails.ClientSettings.EnablePostBackOnRowClick = False
        End If

        If rgAuditDetails.Items.Count > 0 And rgAuditDetails.EditIndexes.Count = 0 And Not rgAuditDetails.MasterTableView.IsItemInserted And rgAuditDetails.SelectedIndexes.Count = 0 Then
            rgAuditDetails.Items(0).Selected = True
            rgAuditDetails.SelectedIndexes.Add(0)
        End If

        If sender.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0 Then
            If hfauditDetailsEditng.Value = "disable" Then
                BindViewPage(rgAuditDetails, "Details", "Batch")
            End If
        End If
    End Sub

    Protected Sub rbtnDeny_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnDeny.Click
        'Examiner Denial Procedure Impelemented Here
        Try
            con.Open()
            cmd = New OracleCommand("clm_pkg.deny_audit", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(hfClmHdrId.Value = "", DBNull.Value, hfClmHdrId.Value)
            cmd.Parameters.Add("P_EXAMINER_COMMENT", OracleType.VarChar).Value = IIf(rtbAdjudicateCmt.Text.ToUpper = "", DBNull.Value, rtbAdjudicateCmt.Text.ToUpper)
            cmd.ExecuteNonQuery()
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "close", "CloseWindow();", True)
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

    Protected Sub rbtnChange_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnChange.Click
        'Examiner accepts changes Procedure Implemented Here
        Try
            con.Open()
            cmd = New OracleCommand("clm_pkg.accept_audit_changes", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(hfClmHdrId.Value = "", DBNull.Value, hfClmHdrId.Value)
            cmd.Parameters.Add("P_EXAMINER_COMMENT", OracleType.VarChar).Value = IIf(rtbAdjudicateCmt.Text = "", DBNull.Value, rtbAdjudicateCmt.Text)
            cmd.ExecuteNonQuery()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
            '' Added by Malathy on 12-23-2016 - Stop the remaining code execution
            Exit Sub
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If hfAuditType.Value = "A" Then
            '  -- Claim Came from AUDIT Status into ADJUDICATE
            hfDiagnosisInitialLoad.Value = "YES"
            hfDiagnosisNewInitialLoad.Value = "YES"
            hfClaimsLinesInitialLoad.Value = "YES"
            hfClaimsLinesRefundInitialLoad.Value = "YES"
            hfRMIInitialLoad.Value = "YES"
            hfAuditInfoInitialLoad.Value = "YES"

            getProviderDet()
            PageRestrictions()
            rbComment.Visible = True
            rbAutoCode.Visible = True
            rbProcess.Visible = True
            rcbAccLevel.Visible = True
            imgAttach.Enabled = True
            imgAttach.Visible = True
            rbComment.Enabled = True
            rbAutoCode.Enabled = True
            rbProcess.Enabled = True
            rcbAccLevel.Enabled = True
            rbUnAuthorize.Visible = False
            rbAuthorize.Visible = False
            rbTrialEOB.Visible = False
            Dim SentBackAlert As String = "Please make the changes and Process the claim"
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "AlertScript", "alert(' " & SentBackAlert & "');", True)
        Else
            '-- Claim Came from AUDIT Status into PRELOG
            hfDiagnosisInitialLoad.Value = "YES"
            hfDiagnosisNewInitialLoad.Value = "YES"
            hfClaimsLinesInitialLoad.Value = "YES"
            hfClaimsLinesRefundInitialLoad.Value = "YES"
            hfRMIInitialLoad.Value = "YES"
            hfAuditInfoInitialLoad.Value = "YES"
            imgAttach.Enabled = True
            imgAttach.Visible = True
            rbComment.Visible = True
            rbComment.Enabled = True
            PageRestrictions()
            Dim SentBackAlert As String = "Please make the changes to the Claim"
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "AlertScript", "alert(' " & SentBackAlert & "');", True)
        End If

    End Sub

    Protected Sub color_code_claim_ref(ByVal p_clm_hdr_id As String, ByRef backColor As System.Drawing.Color, ByRef foreColor As System.Drawing.Color)
        Dim clm_color As String = ""
        Dim p_clm_color As OracleParameter

        Try
            con.Open()
            Dim clm_color_query As String = " BEGIN " &
                                                      "	IF :P_CLM_HDR_ID IS NOT NULL THEN " &
                                                      "       /* Adjusted Claim (Alpha)*/ " &
                                                      "  IF clm_pkg.clm_is_adjusted ( :P_CLM_HDR_ID ) = ecs_pkg.const_true THEN " &
                                                      "	 		:P_CLM_COLOR := 'BLACK_ON_LIGHTMAGENTA' ; " &
                                                      "		/*  Adjustment Claim (Beta)*/ " &
                                                      "   ELSIF clm_pkg.clm_is_adjustment ( :P_CLM_HDR_ID ) = ecs_pkg.const_true THEN " &
                                                      "	 	    :P_CLM_COLOR := 'BLACK_ON_LIGHTYELLOW' ; " &
                                                      "		/* Reversal Claim (Alpha Prime)*/ " &
                                                      "	 ELSIF clm_pkg.clm_is_reversal ( :P_CLM_HDR_ID ) = ecs_pkg.const_true THEN " &
                                                      "	 	    :P_CLM_COLOR := 'WHITE_ON_BLACK'; " &
                                                      "	  END IF; " &
                                                      "  END IF; " &
                                              " END ; "
            cmd = New OracleCommand(clm_color_query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 20).Value = p_clm_hdr_id
            p_clm_color = New OracleParameter("P_CLM_COLOR", OracleType.Char, 100)
            p_clm_color.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(p_clm_color)
            cmd.ExecuteNonQuery()
            p_clm_color.Value = p_clm_color.Value.ToString().Trim()
            clm_color = p_clm_color.Value.ToString


            If clm_color = "BLACK_ON_LIGHTMAGENTA" Then
                backColor = System.Drawing.ColorTranslator.FromHtml("#FFBBFF")
                foreColor = Drawing.Color.Black
            ElseIf clm_color = "BLACK_ON_LIGHTYELLOW" Then
                backColor = System.Drawing.ColorTranslator.FromHtml("#FFFFAD")
                foreColor = Drawing.Color.Black
            ElseIf clm_color = "WHITE_ON_BLACK" Then
                backColor = Drawing.Color.Black
                foreColor = Drawing.Color.White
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

    Protected Sub AssignClaimRefColorCode()

        If hfClmHdrId.Value <> "" Then
            color_code_claim_ref(hfClmHdrId.Value, rtbClaimRef.BackColor, rtbClaimRef.ForeColor)
        Else
            rtbClaimRef.Style.Add("background-color", "#ffffff")
            rtbClaimRef.ForeColor = Drawing.Color.Black
        End If

    End Sub
    ''Adjustment Tab
    Protected Sub ButtonAdjustClaim_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles ButtonAdjustClaim.Click
        Dim OriginalRef As String = rtbOriginal.Text
        Dim OriginalId As String = ""
        Try
            con.Open()
            Dim ClaimQuery As String = " SELECT clm_hdr_id FROM claim_hdrs WHERE claim_ref = '" & OriginalRef & "'"
            cmd = New OracleCommand(ClaimQuery, con)
            OriginalId = cmd.ExecuteScalar()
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
        AdjustmentTab(OriginalId)
    End Sub

    Protected Sub AdjustmentTab(ByVal Originalid As String)
        Dim ADJ_ID As New OracleParameter
        Try

            Dim adjustquery As String = " DECLARE " &
                                                   " l_reversal_clm_hdr_id  NUMBER ; " &
                                                   " l_orig_clm_hdr_id      NUMBER ; " &
                                                   " l_adj_clm_hdr_id       NUMBER ; " &
                                         " BEGIN " &
                                                    " l_orig_clm_hdr_id := :P_ORIG_CLM_HDR_ID ; " &
                                                    " IF clm_pkg.clm_is_adjustable(l_orig_clm_hdr_id) = ecs_pkg.const_false THEN" &
                                                            " :P_MESSAGE := 'Claim can not be Adjusted for one of the following reasons:'  " &
                                                                          " || chr(10)  " &
                                                                          " || '1.This claim has already been Adjusted.' " &
                                                                          " || chr(10) " &
                                                                          " || '2.This claim has already been Reversed.' " &
                                                                          " ||  chr(10) " &
                                                                          " || '3.This is a Reversal claim for a previously Adjusted Claim.' " &
                                                                          " || chr(10) " &
                                                                          " || '4.The Status is not PAY or PAID.' ; " &
                                                              " RETURN ; " &
                                                     " END IF ; " &
                                                     " /* Re-Assingn the Claim Line Order for the Original Claims  */ " &
                                                     " clm_pkg.clm_line_order(l_orig_clm_hdr_id) ; " &
                                                     " COMMIT ; " &
                                                     " /* Create adjustment claim  */ " &
                                                     " /* 2003_09_18  Create the Alpha Prime claim and then the Beta Claim */" &
                                                     " /* adj_clm_pkg.create_adj_claim(NAME_IN('claim_hdrs.l_orig_clm_hdr_id'), l_adj_clm_hdr_id) ; */" &
                                                     " l_reversal_clm_hdr_id := clm_pkg.clm_copy(l_orig_clm_hdr_id,'REVERSE') ; " &
                                                     " IF l_reversal_clm_hdr_id IS NULL THEN" &
                                                            " :P_MESSAGE := 'Unable to create a Reversal Claim.  Contact the Help Desk.' ; " &
                                                              " ROLLBACK ; " &
                                                              " RETURN ; " &
                                                    " END IF ; " &
                                                    " l_adj_clm_hdr_id  := clm_pkg.clm_copy(l_orig_clm_hdr_id,'ADJUST') ; " &
                                                     " IF l_adj_clm_hdr_id IS NULL THEN" &
                                                            " :P_MESSAGE := 'Unable to create an Adjustment Claim.  Contact the Help Desk.' ; " &
                                                              " ROLLBACK ; " &
                                                              " RETURN ; " &
                                                    " END IF ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                                    " :P_ADJ_CLM_HDR_ID := l_adj_clm_hdr_id ; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE :='Contact Administrator : ' || SQLERRM ; " &
                                            " ROLLBACK ; " &
                                    " END; "

            con.Open()
            cmd = New OracleCommand(adjustquery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ORIG_CLM_HDR_ID", OracleType.VarChar, 20).Value = Originalid
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            ADJ_ID = New OracleParameter("P_ADJ_CLM_HDR_ID", OracleType.Char, 40)
            ADJ_ID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ADJ_ID)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            ADJ_ID.Value = ADJ_ID.Value.ToString().Trim()

            If errMsg.Value <> "SUCCESS" Then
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
        If errMsg.Value = "SUCCESS" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert("The Adjustment Claim has been created with Adjudicate Status. You may Edit and Process claim")
            hfClmHdrId.Value = ADJ_ID.Value.ToString
            getProviderDet()
            AssignClaimRefColorCode()
            OtherCoverageVisibility()
            GetAdjustment()
            color_code_claim_ref(Originalid, rtbOriginal.BackColor, rtbOriginal.ForeColor)
            hfDiagnosisInitialLoad.Value = "YES"
            hfDiagnosisNewInitialLoad.Value = "YES"
            hfClaimsLinesInitialLoad.Value = "YES"
            hfClaimsLinesRefundInitialLoad.Value = "YES"
            hfRMIInitialLoad.Value = "YES"
            hfAuditInfoInitialLoad.Value = "YES"
            PageRestrictions()
            ValidateDXandRMI()
        End If
    End Sub

    Protected Sub ImgSaveAdjustment_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles ImgSaveAdjustment.Click
        If rcbAdjustment.SelectedValue <> "" Then
            CheckAdjustmentComment(hfClmHdrId.Value)
            If CheckclaimAdjust = "FALSE" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert("You can enter comment only for an adjustment claim")
            Else
                Try
                    con.Open()
                    cmd = New OracleCommand("UPDATE claim_hdrs SET adj_com_id = " & rcbAdjustment.SelectedValue & " WHERE clm_hdr_id = " & hfClmHdrId.Value, con)
                    cmd.ExecuteNonQuery()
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
            End If
        End If
    End Sub

    Protected Function CheckAdjustmentComment(ByVal adjclmhdrid As Integer) As String
        Try
            Dim claimisadjustablequery As String = " SELECT " &
                                                       "  clm_pkg.clm_is_adjustment(" & adjclmhdrid & ")  " &
                                                    " FROM " &
                                                           "dual "

            con.Open()
            cmd = New OracleCommand(claimisadjustablequery, con)
            CheckclaimAdjust = cmd.ExecuteScalar().ToString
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
        Return CheckclaimAdjust
    End Function

    Public Sub BindViewPage(ByVal GridName As RadGrid, ByVal heading As String, ByVal GridType As String)
        Dim cmdItem As GridCommandItem = DirectCast(GridName.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        If GridType = "Batch" Then
            If GridName.ID <> "rgDiagnosis" Then
                DirectCast(cmdItem.FindControl("ibAddNewRecord"), ImageButton).Visible = False
                Dim lbAddNewRecord As LinkButton = DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton)
                lbAddNewRecord.Text = heading
                lbAddNewRecord.OnClientClick = "return false"
                lbAddNewRecord.Style.Add("Cursor", "default")
            Else
                Dim lbAddNewRecord As LinkButton = DirectCast(cmdItem.FindControl("lbAddNewRecord"), LinkButton)
                lbAddNewRecord.Width = 70
                lbAddNewRecord.Text = heading
            End If

            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
            Dim lbSaveChanges As LinkButton = DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton)
            lbSaveChanges.Text = ""
            lbSaveChanges.OnClientClick = "return false"
            lbSaveChanges.Style.Add("Cursor", "default")

            DirectCast(cmdItem.FindControl("ibCancelChanges"), ImageButton).Visible = False
            Dim lbCancelChanges As LinkButton = DirectCast(cmdItem.FindControl("lbCancelChanges"), LinkButton)
            lbCancelChanges.Text = ""
            lbCancelChanges.OnClientClick = "return false"
            lbCancelChanges.Style.Add("Cursor", "default")
            If GridName.ID <> "rgDiagnosis" Then
                GridName.MasterTableView.GetColumn("DeleteCommandColumn").Display = False
            End If
            GridName.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.None
        ElseIf GridType = "Normal" Then
            DirectCast(cmdItem.FindControl("AddNewRecordButton"), ImageButton).Visible = False
            Dim lnkAddBtn As LinkButton = DirectCast(cmdItem.FindControl("lnkAddBtn"), LinkButton)
            lnkAddBtn.Text = heading
            lnkAddBtn.OnClientClick = "return false"
            lnkAddBtn.Style.Add("Cursor", "default")
            GridName.MasterTableView.GetColumn("EditCommandColumn").Display = False
            GridName.MasterTableView.GetColumn("DeleteCommandColumn").Display = False
        End If

    End Sub

    Protected Sub btnDTL_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnDTL.Click
        BindDTLRecords()
    End Sub

    Protected Sub btnAttID_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttID.Click
        Dim File_name As New OracleParameter
        Dim fileName As String
        If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
            Session("connectionObject").Open()
            Session("transObject") = Session("connectionObject").BeginTransaction()
        End If
        If hfAttId.Value <> "" Then
            Try

                cmd1 = New OracleCommand("att_pkg.export_attachment", Session("connectionObject"))
                cmd1.CommandType = Data.CommandType.StoredProcedure
                cmd1.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = hfAttId.Value
                File_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
                File_name.Direction = Data.ParameterDirection.Output
                cmd1.Parameters.Add(File_name)
                cmd1.Transaction = Session("transObject")
                cmd1.ExecuteNonQuery()
                File_name.Value = File_name.Value.ToString().Trim()
                If File.Exists(Session("blob_dir") & File_name.Value) Then
                    fileName = File_name.Value
                Else
                    fileName = Server.MapPath("EmptyFile.txt")
                End If
                Response.Clear()
                Response.AddHeader("Content-disposition", "attachment; filename=" & fileName)
                If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(fileName, 4)) = ".PDF" Then
                    Response.ContentType = "application/pdf"
                Else
                    Dim aClie As New WebClient
                    Dim buffer As Byte()
                    buffer = aClie.DownloadData(Session("blob_dir") & File_name.Value)
                    Response.ContentType = "application/pdf"
                    Response.AddHeader("content-length", buffer.Length.ToString)
                    Response.BinaryWrite(buffer)
                    '' Dhamu Added to fix follwing issue - There was an error opening this document. this file is damaged and could not be repaired
                    Response.Flush()
                End If
            Catch ex As Exception
                If ex.Message IsNot Nothing Then
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
                Else
                    RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
                End If
            Finally
                cmd1.Dispose()
            End Try
        End If
    End Sub

    Private Sub OtherCoverageVisibility()
        If hfPatientPtyID.Value <> "" Then
            Try
                ''Added MEDICARE_A,MEDICARE_B and date condition to the other cvg types
                con.Open()
                Dim Query As String = " SELECT " &
                                                    " COUNT(*) count" &
                                      " FROM " &
                                                    " party_other_coverages" &
                                      " WHERE " &
                                                    " pty_id =" & hfPatientPtyID.Value &
                                                    " AND " &
                                                    " other_coverage_type " &
                                                    " IN ('MEDICARE_A', 'MEDICARE_B' ,'STUDENT'," &
                                                    " 'DISABILITY', 'LATE_ENTRY'," &
                                                    " 'OTHER')" &
                                   " AND effective_date <= NVL(termination_date, effective_date) "
                cmd = New OracleCommand(Query, con)
                cmd.ExecuteNonQuery()
                OtherCoverageVisiblity = cmd.ExecuteScalar().ToString
                If OtherCoverageVisiblity <> "0" Then
                    tdOtherCoverage.Attributes.Add("style", "display:inline")
                    tdOtherCoveragealternate.Attributes.Add("style", "display:none")
                Else
                    tdOtherCoverage.Attributes.Add("style", "display:none")
                    tdOtherCoveragealternate.Attributes.Add("style", "display:inline")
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
        Else
            tdOtherCoverage.Attributes.Add("style", "display:none")
            tdOtherCoveragealternate.Attributes.Add("style", "display:inline")
        End If

    End Sub


    Private Sub PageRestrictions()

        If hfProcessPressed.Value <> "YES" Then
            'manage_edit Procedure Started Here
            If hfClmHdrId.Value <> "" Then

                Try
                    Query = String.Format(" SELECT " &
                                                " clm_pkg.clm_is_editable(" & hfClmHdrId.Value & ")        iseditable" &
                                          " FROM " &
                                                " dual ")
                    con.Open()
                    cmd = New OracleCommand(Query, con)
                    isEditable.Value = cmd.ExecuteScalar().ToString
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

                ''Disable Edit
                If isEditable.Value = "FALSE" Then
                    DisableEdit()

                    'manage_edit pll

                    '-- Buttons:  Do not Show them
                    If hfFrmTypCode.Value = "REFUND" Then
                        If (rgClaimLineRefund.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0) Then
                            Dim cmdItem As GridCommandItem = DirectCast(rgClaimLineRefund.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                            DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                        End If
                        rbrefundProcess.Visible = False
                    Else
                        If (rgClaimLines.MasterTableView.GetItems(GridItemType.CommandItem).Length > 0) Then
                            Dim cmdItem As GridCommandItem = DirectCast(rgClaimLines.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
                            DirectCast(cmdItem.FindControl("ibSaveChanges"), ImageButton).Visible = False
                            DirectCast(cmdItem.FindControl("lbSaveChanges"), LinkButton).Visible = False
                        End If
                        rbAutoCode.Visible = False
                        rbProcess.Visible = False
                        'manage_edit pll
                        rbTrialEOB.Visible = False
                        imgAttach.Visible = False
                        lblLevel.Visible = False
                        rcbAccLevel.Visible = False
                        'manage_edit Closed Here
                        rtbClaimRef.Focus()
                    End If

                    ''Allow Edit
                ElseIf isEditable.Value = "TRUE" Then

                    'For Provider
                    '-- Claim Headers
                    '-- Allow updates in Claims Headers
                    imgSave.Visible = True
                    imgCancel.Visible = True
                    'For Adjustment
                    ImgSaveAdjustment.Visible = True
                    ImgCancelAdjustment.Visible = True
                    rcbAdjustment.Enabled = True
                    rdpClaimDate.Enabled = True
                    rcbPatientSSN.Enabled = True
                    ibPartysearch.Enabled = True
                    rcbMember.Enabled = True
                    rcbInsured.Enabled = True
                    'Provider Tab
                    rcbBenefit.Enabled = True
                    rtbBenefitDesc.Enabled = True
                    cbAutoAccident.Enabled = True
                    If hfFrmTypCode.Value = "MEDVIV" Then
                        cbOtherAccident.Enabled = False
                    Else
                        cbOtherAccident.Enabled = True
                    End If
                    cbEmpRelated.Enabled = True
                    cbAnotherPlan.Enabled = True
                    cbSignOnFile.Enabled = True
                    rdpReceivedDate.Enabled = True
                    rdpRepricedDate.Enabled = True
                    rcbReprNetwork.Enabled = True
                    rcbRefPhy.Enabled = True
                    imgRefPhy.Enabled = True
                    rcbRefProviderName.Enabled = True
                    rcbPrecert.Enabled = True
                    rtbPreCertDesc.Enabled = True
                    rtbPatientAccNum.Enabled = True
                    rntbTotCharge.Enabled = True
                    rntbTotRepriced.Enabled = True
                    rcbPayment.Enabled = True
                    rntbAmountPaid.Enabled = True
                    rcbProvider.Enabled = True
                    rcbProviderName.Enabled = True
                    rcbBillingAddress.Enabled = True
                    rcbFacility.Enabled = True
                    rdpFlxRcvDate.Enabled = True
                    cbflxSignOnFile.Enabled = True
                    rcbflxPayment.Enabled = True
                    rdpRefundRecvdDate.Enabled = True
                    rntbRefundTotalCharge.Enabled = True
                    rtbFlxPatientACC.Enabled = True
                    rntbflxTotCharge.Enabled = True
                    rtbFYI.Enabled = True
                    rdpAgingDate.Enabled = True
                    rcbSourceType.Enabled = True
                    If hfFrmTypCode.Value = "REFUND" Then
                        '-- Claim Details
                        hfClaimLineEdit.Value = ""
                    Else
                        hfClaimLineEdit.Value = ""
                    End If

                    ' -- EOB Comments
                    hfEOBEdit.Value = ""
                    rbComment.Visible = True

                    '-- Special Blocks for specific form types
                    If hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "MEDVIV" Then
                        hfClaimDiagnosisEdit.Value = ""
                    ElseIf hfFrmTypCode.Value = "UB92" Then
                        hfClaimDiagnosisEdit.Value = ""
                    End If

                    ' -- Audit Headers
                    hfauditHdrEditng.Value = "disable"
                    '-- Audit details
                    hfauditDetailsEditng.Value = "disable"

                    '-- RMI Headers
                    hfRMIEditng.Value = ""
                    ' -- RMI details
                    hfRMIDetailEditng.Value = ""

                    '-- Hide Examiner Buttons
                    rbtnDeny.Visible = False
                    rbtnChange.Visible = False
                    rtbAdjudicateCmt.Visible = False
                    lblAdjudicateCmt.Visible = False

                    '-- Hide Auditor buttons
                    lblBackTo.Visible = False
                    rcbOrgUsers.Visible = False
                    rbtnSend.Visible = False
                    rbtnRoute.Visible = False
                    rgClaimLines.MasterTableView.BatchEditingSettings.OpenEditingEvent = GridBatchEditingEventType.Click
                    rgClaimLines.MasterTableView.GetColumn("DeleteCommandColumn").Display = True
                End If

                rtsForms.FindTabByValue("Diagnosis").Enabled = True
                rtsForms.FindTabByValue("DiagnosisNew").Enabled = True
                rtsForms.FindTabByValue("ClaimsLinesRefund").Enabled = True
                rtsForms.FindTabByValue("ClaimsLines").Enabled = True
                rtsForms.FindTabByValue("RMI").Enabled = True
                rtsForms.FindTabByValue("Adjustment").Enabled = True
                rtsForms.FindTabByValue("AuditInfo").Enabled = True

            Else

                rtsForms.FindTabByValue("Diagnosis").Enabled = False
                rtsForms.FindTabByValue("DiagnosisNew").Enabled = False
                rtsForms.FindTabByValue("ClaimsLinesRefund").Enabled = False
                rtsForms.FindTabByValue("ClaimsLines").Enabled = False
                rtsForms.FindTabByValue("RMI").Enabled = False
                rtsForms.FindTabByValue("Adjustment").Enabled = True
                rtsForms.FindTabByValue("AuditInfo").Enabled = False
            End If

            If hfFrmTypCode.Value = "REFUND" Then
                enforceRefundFieldSecurity()
            Else
                enforceFieldSecurity()
            End If
        Else
            DisableEdit()
        End If

    End Sub

    Private Sub DisableEdit()
        ''Not allow Insert/Update/Delete for Claim Hdr

        'For Provider
        '-- Claim Headers

        imgSave.Visible = False
        imgCancel.Visible = False
        'For Adjustment
        rcbAdjustment.Enabled = False
        ImgSaveAdjustment.Visible = False
        ImgCancelAdjustment.Visible = False

        rdpClaimDate.Enabled = False
        rcbStatus.Enabled = False
        rcbPatientSSN.Enabled = False

        ibPartysearch.Enabled = False
        rcbMember.Enabled = False
        rcbInsured.Enabled = False

        'Provider Tab
        rcbBenefit.Enabled = False
        rtbBenefitDesc.Enabled = False
        cbAutoAccident.Enabled = False
        cbOtherAccident.Enabled = False
        cbEmpRelated.Enabled = False
        cbAnotherPlan.Enabled = False
        cbSignOnFile.Enabled = False
        rdpReceivedDate.Enabled = False
        rdpRepricedDate.Enabled = False
        rcbReprNetwork.Enabled = False
        rcbRefPhy.Enabled = False
        imgRefPhy.Enabled = False
        rcbRefProviderName.Enabled = False
        rcbPrecert.Enabled = False
        rtbPreCertDesc.Enabled = False
        rtbPatientAccNum.Enabled = False
        rntbTotCharge.Enabled = False
        rntbTotRepriced.Enabled = False
        rcbPayment.Enabled = False
        rntbAmountPaid.Enabled = False
        rcbProvider.Enabled = False
        rcbProviderName.Enabled = False
        rcbBillingAddress.Enabled = False
        rcbFacility.Enabled = False
        rdpFlxRcvDate.Enabled = False
        cbflxSignOnFile.Enabled = False
        rcbflxPayment.Enabled = False
        rdpRefundRecvdDate.Enabled = False
        rntbRefundTotalCharge.Enabled = False
        rtbFlxPatientACC.Enabled = False
        rntbflxTotCharge.Enabled = False
        rtbFYI.Enabled = False
        rdpAgingDate.Enabled = False
        rcbSourceType.Enabled = False
        rtbRefClm.Enabled = False


        If hfFrmTypCode.Value = "REFUND" Then
            rbTrialEOB.Visible = False
            imgAttach.Enabled = False
            rcbAccLevel.Visible = False
            lblLevel.Visible = False
            ''Not allow the Insert/Update/Delete for Claim Line
            '-- Claim Details
            hfClaimLineEdit.Value = "disable"

        Else
            '-- Claim Details
            hfClaimLineEdit.Value = "disable"

        End If

        ''EOB INSERT/UPDATE/DELETE DISABLE PENDING
        hfEOBEdit.Value = "disable"
        rbComment.Visible = False

        '-- Special Blocks for specific form types
        If hfFrmTypCode.Value = "HCFA" Or hfFrmTypCode.Value = "MEDVIV" Then
            hfClaimDiagnosisEdit.Value = "disable"

        ElseIf hfFrmTypCode.Value = "UB92" Then
            hfClaimDiagnosisEdit.Value = "disable"
        End If

        '-- RMIs can be created by examiners even when the claim is in PAID status
        ''Not allow the Insert/Update/Delete for RMI

        If rcbStatus.Text <> "PAID" Or hfUserAdj.Value = "FALSE" Then
            hfRMIEditng.Value = "disable"
            hfRMIDetailEditng.Value = "disable"
        End If

        '-- If the claim status is AUDIT then allow editing of Audit Blocks
        '-- Only Auditor can edit records
        If rcbStatus.Text = "AUDIT" And hfPrevOrgUserID.Value = hfCurrentOrgUsrId.Value And hfUserIsAuditor.Value = "TRUE" Then
            '-- Allow Editing

            ' -- Audit Headers
            hfauditHdrEditng.Value = ""
            '-- Audit details
            hfauditDetailsEditng.Value = ""

            ''allow the Insert/Update/Delete for Audit Info,Audit Details 
            '-- Show Auditor buttons
            lblBackTo.Visible = True
            rcbOrgUsers.Visible = True
            rbtnSend.Visible = True
            rbtnRoute.Visible = True
            '-- Hide Examiner Buttons
            rbtnDeny.Visible = False
            rbtnChange.Visible = False
            lblAdjudicateCmt.Visible = False
            rtbAdjudicateCmt.Visible = False

        Else
            ''Not allow the Insert/Update/Delete for Audit Info,Audit Details 
            '-- Disallow Editing
            ' -- Audit Headers
            hfauditHdrEditng.Value = "disable"
            ' -- Audit details
            hfauditDetailsEditng.Value = "disable"

            If rcbStatus.Text = "AUDIT" And hfPrevOrgUserID.Value = hfCurrentOrgUsrId.Value Then
                '-- Show Examiner Buttons
                rbtnDeny.Visible = True
                rbtnChange.Visible = True
                rtbAdjudicateCmt.Visible = True
                lblAdjudicateCmt.Visible = True
            Else
                '-- Hide Examiner Buttons
                rbtnDeny.Visible = False
                rbtnChange.Visible = False
                rtbAdjudicateCmt.Visible = False
                lblAdjudicateCmt.Visible = False
            End If

            '-- Hide Auditor buttons
            rbtnSend.Visible = False
            lblBackTo.Visible = False
            rbtnRoute.Visible = False
            rcbOrgUsers.Visible = False
            'disable_edit  Closed Here



        End If
    End Sub

    Private Sub ValidateDXandRMI()
        Dim result As String = l_wsClaims.PostDatabaseCommit(hfFrmTypCode.Value, hfClmHdrId.Value)
        If result.Split("|")(0) <> "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(result.Split("|")(0))
        End If
        If result.Split("|")(1) <> "" Then
            RadAjaxManager.GetCurrent(Me.Page).Alert(result.Split("|")(1))
        End If
    End Sub
    'DTL
    Protected Sub setFields(ByVal field As TableCell, ByVal action As String)
        If action = True Then
            field.Enabled = True
            field.BackColor = Drawing.Color.Yellow
        Else
            field.Enabled = False
        End If
    End Sub

    Protected Sub rgDTLClaim_ItemCommand(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridCommandEventArgs) Handles rgDTLClaim.ItemCommand

        If e.CommandName = "Edit" Or e.CommandName = "Cancel" Then
            BindDTLRecords()
        ElseIf e.CommandName = "Update" Then
            Dim overrideReason As String = TryCast(e.Item.FindControl("rtbOverrideReason"), RadTextBox).Text
            Dim ovrConsAmt As String = TryCast(e.Item.FindControl("rntbOvrConsAmt"), RadNumericTextBox).Text
            Dim ovrAccumValue As String = TryCast(e.Item.FindControl("rtbOverrideAccumValue"), RadTextBox).Text
            Dim ovrConsPercent As String = TryCast(e.Item.FindControl("rtbOverConsPercent"), RadTextBox).Text
            Dim ovrInelAmt As String = TryCast(e.Item.FindControl("rntbOverInelAmt"), RadNumericTextBox).Text
            Dim manProcOvrId As String = TryCast(e.Item.FindControl("lblmanProcOvrID"), Label).Text
            ''Rebind Manual Process overrides
            BindClaimDetailsMirror()
            BindDTLRecords()
        End If

        If e.CommandName = "Edit" Or e.CommandName = "RowClick" Or e.CommandName = "Cancel" Then
            If e.Item.ItemIndex <> -1 Then
                manProcOvrID = e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("manProcOvrID").ToString
            End If
        End If

    End Sub

    Protected Sub rgDTLClaim_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgDTLClaim.PreRender
        If manProcOvrID = "" Then
            If rgDTLClaim.MasterTableView.Items.Count <> 0 And rgDTLClaim.SelectedIndexes.Count = 0 And rgDTLClaim.EditIndexes.Count = 0 And Not rgDTLClaim.MasterTableView.IsItemInserted Then
                rgDTLClaim.SelectedIndexes.Add(0)
                rgDTLClaim.MasterTableView.Items(0).Selected = True
            End If
        Else
            If rgDTLClaim.MasterTableView.FindItemByKeyValue("manProcOvrID", Convert.ToDecimal(manProcOvrID)) IsNot Nothing Then
                rgDTLClaim.MasterTableView.FindItemByKeyValue("manProcOvrID", Convert.ToDecimal(manProcOvrID)).Selected = True
            End If
        End If
    End Sub

    Protected Sub rgDTLClaim_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgDTLClaim.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)
            Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
            If hfUserCanOvrProcess.Value = "TRUE" And hfDTLProcessPressed.Value = "Y" Then
                If DataBinder.Eval(item.DataItem, "consOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_CONSIDERED_AMT"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_CONSIDERED_AMT"), TableCell), False)
                End If

                If DataBinder.Eval(item.DataItem, "coinsPerOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_CONIS_PERCENTAGE"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_CONIS_PERCENTAGE"), TableCell), False)
                End If

                If DataBinder.Eval(item.DataItem, "accumOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_ACCUM_VALUE"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_ACCUM_VALUE"), TableCell), False)
                End If

                If DataBinder.Eval(item.DataItem, "inelOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_INEL_AMT"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_INEL_AMT"), TableCell), False)
                End If
                '' -- If any one of the override was set to Y then enable reason
                If DataBinder.Eval(item.DataItem, "consOverrideFlag").ToString = "Y" Or DataBinder.Eval(item.DataItem, "coinsPerOverrideFlag").ToString = "Y" Or DataBinder.Eval(item.DataItem, "accumOverrideFlag").ToString = "Y" Or DataBinder.Eval(item.DataItem, "inelOverrideFlag").ToString = "Y" Then
                    setFields(TryCast(item("OVERRIDE_REASON"), TableCell), True)
                Else
                    setFields(TryCast(item("OVERRIDE_REASON"), TableCell), False)
                End If
                '' -- The user does not have access
            Else
                setFields(TryCast(item("OVERRIDE_CONSIDERED_AMT"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_CONIS_PERCENTAGE"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_ACCUM_VALUE"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_INEL_AMT"), TableCell), False)
                setFields(TryCast(item("OVERRIDE_REASON"), TableCell), False)
            End If
            '' -- Always set the accum type disabled
            TryCast(item("ProcType"), TableCell).Enabled = False
        End If
        If e.Item.IsInEditMode Then
            If TypeOf e.Item Is GridEditableItem Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                Dim rtbOverrideReason As RadTextBox = TryCast(edititem.FindControl("rtbOverrideReason"), RadTextBox)
                Dim rntbOvrConsAmt As RadNumericTextBox = TryCast(edititem.FindControl("rntbOvrConsAmt"), RadNumericTextBox)
                Dim rtbOverrdeAccumValue As RadTextBox = TryCast(edititem.FindControl("rtbOverrideAccumValue"), RadTextBox)
                Dim rtbOverConsPercent As RadTextBox = TryCast(edititem.FindControl("rtbOverConsPercent"), RadTextBox)
                Dim rntbOverInelAmt As RadNumericTextBox = TryCast(edititem.FindControl("rntbOverInelAmt"), RadNumericTextBox)
                rtbOverrideReason.Attributes.Add("onchange", String.Format("javascript:return rtbOverrideReason_onchange(this, event, {0});", e.Item.ItemIndex))
                rntbOvrConsAmt.Attributes.Add("onchange", String.Format("javascript:return rntbOvrConsAmt_onchange(this, event, {0});", e.Item.ItemIndex))
                rtbOverrdeAccumValue.Attributes.Add("onchange", String.Format("javascript:return rtbOverrdeAccumValue_onchange(this, event, {0});", e.Item.ItemIndex))
                rtbOverConsPercent.Attributes.Add("onchange", String.Format("javascript:return rtbOverConsPercent_onchange(this, event, {0});", e.Item.ItemIndex))
                rntbOverInelAmt.Attributes.Add("onchange", String.Format("javascript:return rntbOverInelAmt_onchange(this, event, {0});", e.Item.ItemIndex))
            End If
        End If
        If TypeOf e.Item Is GridDataItem Then
            Dim dataitem As GridDataItem = TryCast(e.Item, GridDataItem)
            If TypeOf e.Item Is GridEditableItem AndAlso e.Item.IsInEditMode And Not rgDTLClaim.MasterTableView.IsItemInserted Then
                Dim edititem As GridEditableItem = DirectCast(e.Item, GridEditableItem)
                TryCast(edititem.FindControl("UpdateButton"), ImageButton).TabIndex = 6
                TryCast(edititem.FindControl("CancelButton"), ImageButton).TabIndex = 7
                TryCast(edititem.FindControl("CancelButton"), ImageButton).Attributes.Add("onkeydown", String.Format("javascript:return !(((event.keyCode == 9) || (event.keyCode == 38)) && (!event.shiftKey))"))
            End If

            'Hide edit and delete button while insert/edit
            If rgDTLClaim.EditIndexes.Count > 0 Or rgDTLClaim.MasterTableView.IsItemInserted Then
                If Not e.Item.IsInEditMode Then
                    TryCast(dataitem("EditCmdClmn").Controls(0), ImageButton).Visible = False
                End If

            End If

        End If
    End Sub

    Public Sub BindDTLRecords()
        Dim daDTL As New OracleDataAdapter
        Dim dsDTL As New System.Data.DataSet

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If

        Try
            Dim query As String = " SELECT " &
                                                " DECODE ((mpr. manual_process_accum_type),'U_AND_C' ,'U & C','OTHER','OTHER INS' ,'MANUAL','MAN INEL','CO_PAY','CO-PAY','DED','DEDUCTIBLE','CO_INS','CO-INS','CO_INS_AMT','CO-INS-AMT',mpr. manual_process_accum_type)  ProcType" &
                                                " , mpr.override_reason		                OVERRIDE_REASON  " &
                                                " , mpr.considered_amt   		            ConsAmt " &
                                                " , mpr.override_considered_amt	            OVERRIDE_CONSIDERED_AMT " &
                                                " , mpr.accum_value  		                Accum " &
                                                " , mpr.Override_accum_value	            OVERRIDE_ACCUM_VALUE " &
                                                " , mpr.coins_percentage		            Coins " &
                                                " , mpr.override_coins_percentage           OVERRIDE_CONIS_PERCENTAGE " &
                                                " , mpr.inel_amt			                InelAmt " &
                                                " , mpr.override_inel_amt		            OVERRIDE_INEL_AMT " &
                                                " , ic.ine_code			                    Code " &
                                                " , mpr.acc_code			                Accumulator " &
                                                " , mpr.accum_cap			                AccumCap " &
                                                " , mpr.value_type			                Value " &
                                                " , mpr.manual_override_flag                manOverrideFlag " &
                                                " , mpr.inel_override_flag                  inelOverrideFlag " &
                                                " , mpr.cons_override_flag                  consOverrideFlag " &
                                                " , mpr.coins_per_override_flag             coinsPerOverrideFlag " &
                                                " , mpr.accum_override_flag                 accumOverrideFlag " &
                                                " , mpr.int_process_id                      intProcessID " &
                                                " , mpr.man_proc_ovr_id                     manProcOvrID " &
                                                " ,mpr.processing_order                     procOrder" &
                                     " FROM " &
                                                " manual_process_overrides mpr " &
                                                " LEFT JOIN ineligible_codes   ic ON ( ic.ine_id = mpr.ine_id ) " &
                                    "  WHERE " &
                                                "  clm_det_id =:P_CLM_DET_ID " &
                                    "  ORDER BY " &
                                                " mpr.processing_order "

            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.VarChar, 10).Value = hfClaimDetID.Value
            daDTL.SelectCommand = cmd
            daDTL.Fill(dsDTL)
            rgDTLClaim.DataSource = dsDTL
            rgDTLClaim.Rebind()

        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            dsDTL.Dispose()
            daDTL.Dispose()
        End Try

        rwDTLClaim.VisibleOnPageLoad = True
        rgDTLClaim.MasterTableView.ClearEditItems()
    End Sub

    Public Sub BindClaimDetailsMirror()
        Dim drDTLRecords As OracleDataReader

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If

        Try
            Dim query As String = " SELECT  " &
                                                 "   amount_charged                     amtCharged" &
                                                 " , copay_amount                       copayAmt" &
                                                 " , deductible_amount                  dedAmt" &
                                                 " , co_insurance_amount                coInsAmt" &
                                                 " , ineligible_amount                  inelAmt" &
                                                 " , amount_paid                        amtPaid" &
                                     " FROM " &
                                                " claim_details " &
                                    "  WHERE " &
                                                "  clm_det_id =:P_CLM_DET_ID "


            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.VarChar, 10).Value = hfClaimDetID.Value
            drDTLRecords = cmd.ExecuteReader()
            If drDTLRecords.HasRows Then
                drDTLRecords.Read()
                rntbChargeAmt.Text = drDTLRecords("amtCharged").ToString
                rntbCopayAmt.Text = drDTLRecords("copayAmt").ToString
                rntbDedAmt.Text = drDTLRecords("dedAmt").ToString
                rntbCoInsAmt.Text = drDTLRecords("coInsAmt").ToString
                rntbInelAmt.Text = drDTLRecords("inelAmt").ToString
                rntbPaidAmt.Text = drDTLRecords("amtPaid").ToString
            End If
            drDTLRecords.Close()
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message.Replace("""", "'"))
            Else
                RadAjaxManager.GetCurrent(Me.Page).Alert(ex.InnerException.Message.Replace("""", "'"))
            End If
        Finally
            cmd.Dispose()
        End Try
    End Sub

    Protected Sub rgDTLClaim_ItemUpdated(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridUpdatedEventArgs) Handles rgDTLClaim.ItemUpdated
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

    Protected Sub ImgCancelAdjustment_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles ImgCancelAdjustment.Click
        GetAdjustment()
    End Sub

    Private Sub GetAdjustment()
        ''Adjustment
        Dim dradjustwhere As OracleDataReader
        Dim originalcolorid As String = ""
        Dim adjustedcolorid As String = ""
        Dim reversalcolorid As String = ""
        If hfClmHdrId.Value <> "" Then
            rcbAdjustment.ClearSelection()
            Try
                con.Open()
                Dim adjustwherequery As String = " SELECT " &
                                                        "  ch.orig_clm_hdr_id " &
                                                        " ,ch.adj_clm_hdr_id " &
                                                        " ,ch.reversal_clm_hdr_id " &
                                                        " ,(SELECT  claim_ref  FROM claim_hdrs WHERE clm_hdr_id = ch.adj_clm_hdr_id)	AdjustmentClaim " &
                                                        " ,(SELECT  claim_ref  FROM claim_hdrs WHERE clm_hdr_id = ch.orig_clm_hdr_id)	OriginalClaim " &
                                                        " ,(SELECT  claim_ref  FROM claim_hdrs WHERE clm_hdr_id = ch.reversal_clm_hdr_id)	ReversalClaim" &
                                                        " , ac.adj_com_cd								AdjustCode " &
                                                        " , ac.description								AdjustDesc " &
                                                 " FROM " &
                                                       " claim_hdrs  ch" &
                                                       " LEFT JOIN adjustment_comments ac ON (ac.adj_com_id=ch.adj_com_id) " &
                                                 " WHERE " &
                                                      " ch.clm_hdr_id = " & hfClmHdrId.Value
                cmd = New OracleCommand(adjustwherequery, con)
                dradjustwhere = cmd.ExecuteReader()

                If dradjustwhere.HasRows Then
                    dradjustwhere.Read()
                    rtbOriginal.Text = dradjustwhere("OriginalClaim").ToString
                    originalcolorid = dradjustwhere("orig_clm_hdr_id").ToString
                    rtbAdjustment.Text = dradjustwhere("AdjustmentClaim").ToString
                    adjustedcolorid = dradjustwhere("adj_clm_hdr_id").ToString
                    rtbReversal.Text = dradjustwhere("ReversalClaim").ToString
                    reversalcolorid = dradjustwhere("reversal_clm_hdr_id").ToString
                    rcbAdjustment.Text = dradjustwhere("AdjustCode").ToString
                    rtbAdjustDesc.Text = dradjustwhere("AdjustDesc").ToString
                    dradjustwhere.Close()
                End If
                dradjustwhere.Dispose()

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
        End If
        color_code_claim_ref(originalcolorid, rtbOriginal.BackColor, rtbOriginal.ForeColor)
        color_code_claim_ref(adjustedcolorid, rtbAdjustment.BackColor, rtbAdjustment.ForeColor)
        color_code_claim_ref(reversalcolorid, rtbReversal.BackColor, rtbReversal.ForeColor)

    End Sub

    Protected Sub sdsAuditInfo_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceStatusEventArgs) Handles sdsAuditInfo.Inserted
        If e.Exception Is Nothing Then
            ValidateDXandRMI()
        End If

    End Sub

    Protected Sub sdsAuditDetails_Inserted(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceStatusEventArgs) Handles sdsAuditDetails.Inserted
        If e.Exception Is Nothing Then
            ValidateDXandRMI()
        End If
    End Sub

    Protected Sub sdsAuditInfo_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceStatusEventArgs) Handles sdsAuditInfo.Updated
        If e.Exception Is Nothing Then
            ValidateDXandRMI()
        End If
    End Sub

    Protected Sub sdsAuditDetails_Updated(ByVal sender As Object, ByVal e As System.Web.UI.WebControls.SqlDataSourceStatusEventArgs) Handles sdsAuditDetails.Updated
        If e.Exception Is Nothing Then
            ValidateDXandRMI()
        End If
    End Sub

    Private Sub SaveAuditInfo(ByVal Commandname As String, ByVal PaidAmount As String, ByVal AuditorComment As String, ByVal DenyFlag As String, ByVal ExaminerComment As String, ByVal examinedate As String, ByVal RemovedBy As String, ByVal removeddate As String, ByVal AuditType As String, ByVal ClmAdtHdrID As String)
        Dim clmAdtHdrIdOP As New OracleParameter

        Try
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_clm_aud_hdrs", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(hfClmHdrId.Value = "", DBNull.Value, hfClmHdrId.Value)
            clmAdtHdrIdOP = New OracleParameter("P_CLM_ADT_HDR_ID", OracleType.Char, 90)
            clmAdtHdrIdOP.Direction = Data.ParameterDirection.InputOutput
            If hfClmAdtHdrID.Value = "" Then
                clmAdtHdrIdOP.Value = DBNull.Value
            Else
                clmAdtHdrIdOP.Value = hfClmAdtHdrID.Value
            End If
            cmd.Parameters.Add(clmAdtHdrIdOP)
            cmd.Parameters.Add("P_PAID_AMOUNT", OracleType.Number).Value = IIf(PaidAmount = "", DBNull.Value, PaidAmount)
            cmd.Parameters.Add("P_ADT_HDR_COMMENT", OracleType.VarChar).Value = IIf(AuditorComment = "", DBNull.Value, AuditorComment)
            cmd.Parameters.Add("P_EXAMINER_DENY_FLAG", OracleType.VarChar).Value = IIf(DenyFlag = "", DBNull.Value, DenyFlag)
            cmd.Parameters.Add("P_EXAMINE_DATE", OracleType.DateTime).Value = IIf(examinedate = "", DBNull.Value, examinedate)
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number).Value = IIf(hfPrevOrgUserID.Value = "", DBNull.Value, hfPrevOrgUserID.Value)
            cmd.Parameters.Add("P_EXAMINER_COMMENT", OracleType.VarChar).Value = IIf(ExaminerComment = "", DBNull.Value, ExaminerComment)
            cmd.Parameters.Add("P_EXM_ORG_USR_ID", OracleType.Number).Value = DBNull.Value
            cmd.Parameters.Add("P_REMOVED_BY", OracleType.VarChar).Value = IIf(RemovedBy = "", DBNull.Value, RemovedBy)
            cmd.Parameters.Add("P_REMOVED_DATE", OracleType.DateTime).Value = IIf(removeddate = "", DBNull.Value, removeddate)
            cmd.Parameters.Add("P_AUDIT_TYPE", OracleType.VarChar).Value = IIf(AuditType = "", DBNull.Value, AuditType)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = Commandname
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            clmAdtHdrIdOP.Value = clmAdtHdrIdOP.Value.ToString().Trim()
            hfClmAdtHdrID.Value = clmAdtHdrIdOP.Value.ToString
            cmd.Dispose()
            con.Close()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.Replace("""", "'"))
            Else
                ValidateDXandRMI()
                If hfAuditDetailsRec.Value = "Y" Then
                    If hfRouteClicked.Value = "Y" Then
                        hfRouteClicked.Value = "N"
                        ScriptManager.RegisterStartupScript(Page, Me.GetType, "close", "CloseWindow();", True)
                    End If
                    hfAuditDetailsRec.Value = "N"
                End If
                If Commandname = "REMOVE" Then
                    rgAuditInfo.Rebind()
                End If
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

    Private Sub SaveAuditDetails(ByVal Commandname As String, ByVal ClmAdtCodeID As String, ByVal AdtDetailComment As String, ByVal ClmAdtHdrID As String)

        Dim p_audit_dtl_xml As String = String.Empty
        p_audit_dtl_xml = "<AuditDtl>"
        p_audit_dtl_xml = p_audit_dtl_xml + "<ClmAdtDetID>" + hfClmAdtDetID.Value + "</ClmAdtDetID>"
        p_audit_dtl_xml = p_audit_dtl_xml + "<ClmAdtCodID>" + ClmAdtCodeID + "</ClmAdtCodID>"
        p_audit_dtl_xml = p_audit_dtl_xml + "<AdtDtlCmt>" + AdtDetailComment + "</AdtDtlCmt>"
        p_audit_dtl_xml = p_audit_dtl_xml + "<Mode>" + Commandname + "</Mode>"
        p_audit_dtl_xml = p_audit_dtl_xml + "</AuditDtl>"
        p_audit_dtl_xml = "<AuditDetails>" + p_audit_dtl_xml + "</AuditDetails>"
        Try
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_clm_aud_details", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_AUDIT_DTL_XML", OracleType.VarChar).Value = p_audit_dtl_xml
            cmd.Parameters.Add("P_CLM_ADT_HDR_ID", OracleType.Number, 10).Value = IIf(ClmAdtHdrID = "", DBNull.Value, ClmAdtHdrID)
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)
            cmd.ExecuteNonQuery()
            errMsg.Value = errMsg.Value.ToString().Trim()
            If errMsg.Value.ToString = "SUCCESS" Then
                ValidateDXandRMI()
                If hfRouteClicked.Value = "Y" Then
                    hfRouteClicked.Value = "N"
                    ScriptManager.RegisterStartupScript(Page, Me.GetType, "close", "CloseWindow();", True)
                End If
            End If
            If errMsg.Value.ToString <> "SUCCESS" Then
                RadAjaxManager.GetCurrent(Me.Page).Alert(errMsg.Value.ToString)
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

    Protected Sub btnDTLClaimRebind_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnDTLClaimRebind.Click
        BindClaimLine()
    End Sub

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        Dim reportName As String = hfReportName.Value
        hfReportName.Value = ""
        TelerikReport.ShowBlobDirFile(reportName)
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

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender

        If rgRMI.MasterTableView.GetColumn("comments").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("comments").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("RMINo").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("RMINo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("recipient").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("recipient").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("status").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("status").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("rmi_attention").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("rmi_attention").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("ssn").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("ssn").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("PtyName").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("PtyName").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("Address").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("Address").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("rmiDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("rmiDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("requester").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("requester").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("PrintedDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("PrintedDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("RecComments").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("RecComments").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("ReceivedDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("ReceivedDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("receiver").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("receiver").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If
        If rgRMI.MasterTableView.GetColumn("RouteDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("RouteDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("RoutedDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("RoutedDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("VoidDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("VoidDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("DenialDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("DenialDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
        If rgRMI.MasterTableView.GetColumn("DeniedDate").CurrentFilterValue = "" Then
            rgRMI.MasterTableView.GetColumn("DeniedDate").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If
    End Sub


    Protected Sub imgNotes_OnClick(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs)
        If hfClmHdrId.Value <> "" Then
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {Notes_OnClientClick(); }, 100);", True)
        End If
    End Sub

    Protected Sub rdfUpdatePayer_ItemCreated(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadDataFormItemEventArgs)
        If TypeOf e.Item Is RadDataFormEditableItem Then
            Dim edititem As RadDataFormEditableItem = DirectCast(e.Item, RadDataFormEditableItem)
            TryCast(edititem.FindControl("rtbUpdate"), ImageButton).Visible = False
            TryCast(edititem.FindControl("rtbDelete"), ImageButton).Visible = False
        End If
    End Sub

    Protected Sub imgAccumulator_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgAccumulator.Click
        If hfPatientPtyID.Value <> "" Then
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {Accumulator_OnClientClick(); }, 100);", True)
        End If
    End Sub

    Protected Sub lbInjIncident_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {InjIncident_OnClientClick(); }, 100);", True)
    End Sub
    '' For Search injury button btnInjIncident_OnClick  Added by Sangeetha K (08-21-2019)
    Protected Sub btnInjIncident_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {InjuryIncident_OnClientClick(); }, 100);", True)
    End Sub


    Protected Sub rbRefNetwork_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbRefNetwork.Click
        If hfRefPtyId.Value <> "" Then
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {RefNetwork_OnClientClick(); }, 100);", True)
        End If
    End Sub

    Protected Sub rbProvNetwork_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbProvNetwork.Click
        If hfProvPtyId.Value <> "" Then
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {ProvNetwork_OnClientClick(); }, 100);", True)
        End If
    End Sub

    Protected Sub rbtnOthRMI_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbtnOthRMI.Click
        ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {OthRMI_OnClientClick(); }, 100);", True)
    End Sub

    Private Sub rbtnAdjust_Click(ByVal sender As Object, ByVal e As EventArgs) Handles rbtnAdjust.Click
        If hfProvPtyId.Value <> "" Then
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {Adjust_OnClientClick(); }, 100);", True)
        End If
    End Sub

    Private Sub rbEdiLine_Click(ByVal sender As Object, ByVal e As EventArgs) Handles rbEdiLine.Click
        If hfProvPtyId.Value <> "" Then
            ScriptManager.RegisterStartupScript(Me.Page, [GetType](), "alertScript", "setTimeout(function () {EdiLine_OnClientClick(); }, 100);", True)
        End If
    End Sub
    '' For Search injury button btnInjury_Click  Added by Sangeetha K (08-21-2019)
    Private Sub btnInjury_Click(sender As Object, e As EventArgs) Handles btnInjury.Click
        rgClaimLines.Rebind()
    End Sub
End Class

