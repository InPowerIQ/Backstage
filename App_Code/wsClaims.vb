'===============================================================================
' Purpose : 
'    Who           When              Purpose
''--------       --------           ------------
''Anupriya        11-MAR-2015        Initial (To call webservice method of Claim pages)
''
''Saravanan         18-Aug-2015      To Get Reject Image in the Claims Entry Page
''
''Malathy           28-Apr-2015      To Get Precert List in Confinemnets
''
''Vijayalakshmi     08-Dec-2015      Added GetDUPClaims() for show duplicate claims Radwindow
''
''Vijayalakshmi     08-Dec-2015      Added GetDetails() for show group and treaty record after selection of date 
''
''Saravanan         06-May-2016      Showing Claim Inbox and  Outbox count by using IOClaimCount
''
''Saranya. A        10-May-2016      Added CopyGetPlan() to find the group and plan in copy plan abstract
''
'' Malathy          11-May-2016      In GetEOBReportDet changed query into named routine
''
'' Saravanan        26-May-2016      In GetClaimPatientList, GetrcbClaimPatient, GetrcbClaimPatientName changed query for performance
''
'' Saravanan        2-Jun-2016       In GetPartyList Added pty_info column for Inbound RMI page
''
''Vijayalakshmi     08-Jun-2016      Added GetReasonCode(),GetAdmissionTypes(),GetContactTypes(),GetAcuteCodes()
''
'' Saravanan        10-Jun-2016      Added GetrcbPSLAndLifeMax(), GetrcbDedAndOoP() for HDHP Accumulators page
''
'' Malathy          28-Jun-2016     Changes made for Filter Expression
''
'' Saravanan        06-Jul-2016     Changed IOClaimCount() filter option.
''
'' Saravanan        14-Jul-2016     Added GetClmAdtCode()
''
'' Malathy          16-Aug-2016     Mulitple filter option changes in GetClaimHdrs()
''
'' Saravanan        18-Aug-2016     Added ConnectionKiller()
''
'' Ramsekar.K       24-Aug-2016     Implement session close event for PAYROLL LOAD INTERFACE page in ConnectionKiller().
''
'' Malathy          26-Aug-2016     Fixed reprocessed claim ref return too many rows problem in GetClaimHdrs()
''
'' Malathy          14-Sep-2016     Added GetAttachmentImage, GetAttachmentEDIImage for download image from attachment
''
'' Malathy          22-Sep-2016     Added Additional restriction in GetRMICode() for getting rmi code
''
'' Malathy          27-Sep-2016     Fixed EDI Image Downloading problem for Reprocessed claim in GetAttachmentEDIImage()
''
''Vijayalakshmi     04-Oct-2016     Changed condition in GetClmAdtCode()
''
''Vijayalakshmi     24-Oct-2016     Added FilterExp in GetDupClaim() and removed matchStr in GetrcbAccumulators()
''
''Vijayalakshmi     15-Nov-2016     Added virtualization for GetrcbPhyAndProv()
''
''Vijayalakshmi     18-Nov-2016     Removed virtualization in GetrcbPhyAndProv()
''
''Vijayalakshmi     21-Nov-2016     Added GetRejectionCodes() for ManageImages
''
''Vijayalakshmi     30-Nov-2016     Added Rollback() and con.close() in process claim methods
''
''Anandhi           11-Nov-2016     Implement session close event for CreditMemo Page for Post Option in ConnectionKiller().
''
''Vijayalakshmi     09-Dec-2016     Added ViewEOB and ClaimImage function for duplicate claim report.
''
''Santhi            15-Dec-2016     In GetrcbHospitialSSN Remove the Join Parties Condition from the Query.
''
''Vijayalakshmi     20-Dec-2016     P_CLM_HDR_ID parameter space removed in ViewClaimImage()
''
''M.Ushanandhini    21-Dec-2016     Added GetprtbatID() for ClaimsQuery
''
''Vijayalakshmi     28-Dec-2016     Added birth_date and gender in GetrcbPatientSSNForAccident()
''
''Vijayalakshmi     04-Jan-2017     Added UpdateManualOverride(),BindDTLOverride(),BindClaimDetailsMirror() for DTL Changes.
''
''Vijayalakshmi     06-Jan-2017     Implement session close event for ClaimsEntry Page while closing the window
''
''Vijayalakshmi     19-Jan-2017     Removed MEDICARE and added  MEDICARE_A and MEDICARE_B to the other cvg types in GetOtherCoverage(),GetInsuredPersonForClaims()
''                                  Replaced cob_pkg.pty_has_cob to cob_pkg.clm_has_cob in Othercoverage()
''
''Vijayalakshmi     01-Feb-2017     Added GetEDILines(),GetRevCodeGrid() for UB92,EDI claims
''
''Vijayalakshmi     03-Feb-2017     Convert dos column from string to date in GetEDILines().
''
''Vijayalakshmi     07-Feb-2017     To get revenue code description in GetEDILines() added backst_claim_pkg.get_rev_desc_for_cod function 
''
''Vijayalakshmi     15-Feb-2017     Added DRG Code subquery in GetDetailDesc() for UB92 Claims.
''
''Vijayalakshmi     22-Feb-2017     pln_prt_id get directly from OtherCoverage().
''
''Vijayalakshmi     23-Feb-2017     dupLinesValue=true commented in AftNotesProcess() for Origninal coverage alert not showing.
''
''Vijayalakshmi     01-Mar-2017     Added Filter for RMI tab.
''
''Balkis            08-Mar-2017     Modify ConnectionKiller function for create payment batch and create check batch.
''
'' Malathy          13-Mar-2017     Changed Page size in GetClaimHdrs()
''
''Vijayalakshmi     22-Mar-2017     GetEDILines() query changed.
''
'' Malathy          29-Mar-2017     return the success message in GetClaimImage
'' 
'' Malathy          07-Apr-2017     Remove the alert message in PostDatabaseCommit - if the RMI detail is not created for RMI header record
''
'' Vijayalakshmi    28-Apr-2017     Changed query in GetInelCode().

'' M.Ushanandhini   03-May-2017     Added Pre_cert_id in Sort Order in GetPrecertList function.
''
'' Freeda.S.N       12-May-2017     Added DataText and Datavalue field in GetGroups,GetrcbProviderParty,GetrcbInsuredPersonssn
''
'' Malathy          31-Aug-2017     Changed ProcessClaim - Fixed could not find U&C amount problem. 
''
'' M.Ushanandhini   09-Nov-2017     Changed the FIRST_NAME Column for null value condition in GetAssignedProviderList and Changed the Payee_tin type 
'' 
''Mohanapriya       13-Nov-17       Added sortExpression in GetAccidentList()
''
'' Sahimeenal K     11-Apr-18       To change the OrderBy for GetClaimDetails
''
'' Nishanthi D      11-Apr-18       To change the OrderBy for GetClaimDetails
''
'' Malathy,Meenakshi30-Jul-2018     Added WebMethods for secondary insurance
''
'' Madan S          19-Nov-2018     Added WebMethod for clicking the Accumulator image button 
''
''Sangeetha       28-Jan-2019     Added a condition in GetClaimPatientList, GetrcbClaimPatient, GetrcbClaimPatientName to check the patient is student. 
''
'' Kavitha N       07-Feb-2019      Added WebMethod (RunClaimsEntryReport) for Report Calling  from ucClaimsEntry (imgRefView_OnClientClick())
''
'' Kavitha N       26-Apr-2019     Added secondary_insurance_flag in GetPlan() for differentiating secondary insurance plan from primary insurance plan
''
'' Malathy         06-Jun-2019      Added new colour for MEDVIV plan in getclaimhdrs function
'' 
'' Nandhini A      01-Jul-2019      Added new column Payment BatchId in GetChkDetails function
''
'' Nandhini A      05-Jul-2019      Changed the select query for Payment BatchId in GetChkDetails function
''
'' Malathy         05-Jul-2019      Changed the select query for Payment BatchId in GetChkDetails function
''
'' Malathy         11-Jul-2019      Optimized the query in GetClaimsAdjustment function
''
'' Malathy         02-Aug-2019      Removed match string option in GetPartPlanType
''
'' Nandhini A      21-Aug-2019      Changed the select query for Payment BatchId in GetChkDetails function
''
'' Suganya R       26-Aug-2019      Optimized the query in GetClaimsAdjustment function
'' 
'' Nandhini A      03-Sep-2019      Added new column Payment BatchId in GetRefundReq function
''
'' Sangeetha K     22-Jul-2019      Secondary - System Requests(Changes for injury details in Claim Lines).
'' 
'' Kavitha N       09-Sep-2019      Added new column 'InjIncId' in GetClaimDetails().
''
'' Sangeetha K     20-Nov-2109      Changes for MEDVIV in that getDetails function to add new paramter INJ_INC_ID.
''
'' Naveen Kumar S  31-Jan-2020     Added a new column high risk flag in GetIncidentInfo()
''
'' Sahimeenal K    09-Dec-2019      Implemented the MemberId in GetClaimHdrs(),GetrcbClaimPatient(),GetClaimPatientList(),GetrcbClaimPatientName(),GercbInsured(),GetInsuredPersonForClaims(),GetAccidentCode(),GetClaimsAdjustment(),GetAccumInfo(),GetAccumSearch(),GetAccumSearch(),GetPrecertList()
''
''  Gowtham RK      31-Dec-2019      Made changes for Member ID in GetRMIParty, GetParties, GetPartiesName, GetPartyList, GetConfinementsList, GetrcbPatientSSN
'' , Divyaeswari R
'' , Keerthana A
''
'' Sangeetha M     02-Jan-2020      Implemented MemberId in GetSSN(), GetrcbInsuredPersonssn(), GetAccPartyList() 
''
'' Renuka B        08-Jan-2020      Implemented MemberId in GetAccidentList(),GetPartyList(),GetrcbPatientSSn()
''
'' Madhumitha M    09-Jan-2020      Implemented MemberId in GetrcbSSN(), GetClaimsPartySearch().
''
'' ArunPrasad      05-Mar-2020      Added GetDiagnosis() (Added Dx Codes tab in Claims Query screen).
''
'' ArunPrasad      13-Mar-2020      Added description in GetDiagnosis() for HCFA, SUPER, MEDVIV forms.
''
'' Sahimeenal K    27-Mar-2020      Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size – Oracle Migration
''
'' Sahimeenal K    29-Apr-2020      To made the V$instance Changes in RunReport()
''
'' Sruthi G        30-Apr-2020       Added Remark Code in regards to cigna claims
''
'' Sahimeenal K    01-May-2020      To add the remark_code column in GetClaimDetails()
''
'' Anusha S        04-May-2020      Added Report Calling from ucClaimsEntry,ucClaimQuery for Rdf-Trdx conversion(eob_trial) 
''
'' Yohapriya S,     05-Aug-2020      Added Trdx Report Calling in GetClaimImage(),GetAttachmentEDIImage(),ViewClaimImage().
'' Sathish Kumar
''
'' Sathish Kumar    07-Oct-2020      Added Trdx Report Calling in GetClaimImage(),GetAttachmentEDIImage(),ViewClaimImage() for EdiUb92Clm report.
''
'' Nandini R        20-Dec-2022      Added GetACHAgreements() and InsertUpdDelACHAgreement() for EFT.
'' Padmanaban R                      Added Instrument_type column in GetChkDetails() And GetEOBReportDet() For ACH.
'' Pavithra K
''
''Padmanaban R      13-Jul-2023      Added ERA Clearance Date column in GetChkDetails().
''
''Prema Latha S     29-Dec-2023      Added RunInjuryReferralReport() for injury referral report download.

''====================================================================================================================================
Imports Microsoft.VisualBasic
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Collections.Generic
Imports System.Linq
Imports System.Web.Services
Imports System.IO
Imports System.Web
Imports System.Web.Services.Protocols

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsClaims
    Inherits System.Web.Services.WebService
    Dim l_sqlConnStr As New ConnString


    'Added by Saravanan Thangaraj for Session Killing
    <WebMethod(EnableSession:=True)>
    Public Function ConnectionKiller(ByVal pageName As String) As String
        Dim returnvalue As String
        If pageName = "MAILROOM/REFUNDRECEIPTS.ASPX" Then
            If Session("ConnRefundReceipt").state = System.Data.ConnectionState.Open Then
                HttpContext.Current.Session("TransRefundReceipt").RollBack()
                HttpContext.Current.Session("ConnRefundReceipt").Close()
                returnvalue = "SUCCESS"
            End If
        ElseIf pageName = "PAYROLL/PAYROLLLOADINTERFACE.ASPX" Then
            If Session("connectionObject").state = System.Data.ConnectionState.Open Then
                HttpContext.Current.Session("PayLoadtransObject").RollBack()
                HttpContext.Current.Session("connectionObject").Close()
                returnvalue = "SUCCESS"
            End If
            '' Added by Anandhi on 11-Nov-2016 
        ElseIf pageName = "BILL/CREDITMEMO.ASPX" Then
            If Session("ConnCreditMemo").state = System.Data.ConnectionState.Open Then
                Session("TransCreditMemo").RollBack()
                Session("ConnCreditMemo").Close()
                returnvalue = "SUCCESS"
            End If
            '' Added Vijayalakshmi on 06-Jan-2017
        ElseIf pageName = "Claims/ClaimsEntry.aspx" Then
            If Session("connectionObjectProcess").state = System.Data.ConnectionState.Open Then
                Session("transObjectProcess").Rollback()
                Session("connectionObjectProcess").Close()
                returnvalue = "SUCCESS"
            End If
        ElseIf pageName = "MAILROOM/CREATEPAYMENTBATCH.ASPX" Or pageName = "MAILROOM/CREATECHECKBATCH.ASPX" Then
            If Session("ConnCreatePaymentBatch").state = System.Data.ConnectionState.Open Then
                If Not HttpContext.Current.Session("TransCreatePaymentBatch").Connection Is Nothing Then
                    HttpContext.Current.Session("TransCreatePaymentBatch").RollBack()
                End If
                HttpContext.Current.Session("ConnCreatePaymentBatch").Close()
                returnvalue = "SUCCESS"
            End If
        End If
        Return returnvalue
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetClmAdtCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = "%" & context("matchStr").ToString.ToUpper & "%"
            EnterKeyCond = String.Format(" WHERE cac.clm_adt_code like '{0}'", matchStr)
        End If

        query = " SELECT " &
                         " cac.clm_adt_cod_id " &
                         " , cac.clm_adt_code " &
                         " , cac.description " &
                  " FROM " &
                         " claim_audit_codes cac " &
                    EnterKeyCond &
                " ORDER BY " &
                         " cac.clm_adt_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daStud.Fill(dtStud)
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("clm_adt_code").ToString()
                itemData.Value = dtRow("clm_adt_cod_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
            cmd.Dispose()
        End Try

        Return comboData
    End Function

    'Added Saravanan Thangaraj on 12-05-2016- to Get RMI Party Info for Inbound RMI Page 
    <WebMethod(EnableSession:=True)>
    Public Function GetRMIParty(ByVal RMIHdrID As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim cmd As New OracleCommand
        Dim ErrMsg As String = ""
        Dim returnvalue As String = ""
        Dim Query As String
        Dim pty_info As String = ""
        Dim fid_ssn As String = ""
        Dim member_id As String = ""
        Dim patient_pty_id As String = ""
        Dim drInboundRMI As OracleDataReader



        Query = String.Format("SELECT  " &
                                        " rmih.patient_pty_id " &
                                        " , pnv.fid_ssn " &
                                        " , pnv.pty_info " &
                                        " , pnv.member_id " &
                                " FROM " &
                                        " request_more_info_hdrs  rmih " &
                                         " , party_names_view      pnv " &
                                " WHERE " &
                                        " rmih.rmi_hdr_id = " & RMIHdrID &
                                        " AND rmih.patient_pty_id = pnv.pty_id ")
        Try
            con.Open()
            cmd = New OracleCommand(Query, con)
            drInboundRMI = cmd.ExecuteReader
            If drInboundRMI.HasRows Then
                drInboundRMI.Read()
                fid_ssn = drInboundRMI("fid_ssn").ToString
                pty_info = drInboundRMI("pty_info").ToString
                member_id = drInboundRMI("member_id").ToString
                patient_pty_id = drInboundRMI("patient_pty_id").ToString
                drInboundRMI.Close()

            End If
            drInboundRMI.Dispose()
            ErrMsg = "SUCCESS"
        Catch ex As Exception
            returnvalue = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        returnvalue = ErrMsg & "|" & patient_pty_id & "|" & fid_ssn & "|" & pty_info & "|" & member_id
        Return returnvalue

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetRemarkCodes(ByVal remarkDescription As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drRemarkCode As OracleDataReader
        Dim remarkDesc As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim query As String = String.Format(" SELECT  " &
                           " crc.cig_rem_cod_id      " &
                           " ,crc.remark_code          " &
                           " ,crc.payer_eob_message  " &
                 " FROM  " &
                           " cigna_remark_codes crc   " &
                           " WHERE " &
                           " crc.remark_code = '{0}'", remarkDescription.ToUpper)
            con.Open()
            cmd = New OracleCommand(query, con)
            drRemarkCode = cmd.ExecuteReader()
            If drRemarkCode.HasRows Then
                drRemarkCode.Read()
                remarkDesc = String.Format("{0}|{1}", drRemarkCode("remark_code"), drRemarkCode("payer_eob_message"))
            End If
            drRemarkCode.Close()
        Catch ex As Exception
            remarkDesc = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return remarkDesc
    End Function


    'Added Saravanan Thangaraj on 12-05-2016- to Get Clm_is_adjustable  for Inbound RMI Page 
    <WebMethod(EnableSession:=True)>
    Public Function ClmReprocess(ByVal ClmHdrID As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim returnvalue As String = ""
        Dim Query As String
        Dim ReprClmHdrID As New OracleParameter
        Dim ErrMsg As New OracleParameter
        Query = String.Format(" BEGIN " &
                                        " :P_REPR_CLM_HDR_ID := clm_pkg.clm_copy(:P_CLM_HDR_ID,'REPROCESS'); " &
                                        " :P_MESSAGE := 'SUCCESS'; " &
                             " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                        " :P_REPR_CLM_HDR_ID := NULL ; " &
                                        " ROLLBACK ;" &
                                " END; ")
        Try
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = ClmHdrID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            ReprClmHdrID = New OracleParameter("P_REPR_CLM_HDR_ID", OracleType.Number, 10)
            ReprClmHdrID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ReprClmHdrID)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            returnvalue = ErrMsg.Value.Replace("""", "'")
        Catch ex As Exception
            returnvalue = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If returnvalue = "SUCCESS" Then
            Query = String.Format(" BEGIN " &
                                        " clm_rou_pkg.route_claim(:P_REPR_CLM_HDR_ID) ;" &
                                        " :P_MESSAGE := 'SUCCESS'; " &
                             " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                        " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ; " &
                                        " ROLLBACK ;" &
                                " END; ")
            Try
                con.Open()
                cmd = New OracleCommand(Query, con)
                cmd.CommandType = CommandType.Text
                cmd.Parameters.Add("P_REPR_CLM_HDR_ID", OracleType.Number).Value = ReprClmHdrID.Value.ToString
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()
                returnvalue = ErrMsg.Value.Replace("""", "'")
            Catch ex As Exception
                returnvalue = ex.Message.Replace("""", "'")
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        End If

        Return returnvalue

    End Function


    'Added Saravanan Thangaraj on 12-05-2016- to Get Reprocess  for Inbound RMI Page 
    <WebMethod(EnableSession:=True)>
    Public Function ClmIsAdjustableNew(ByVal ClmHdrID As String, ByVal CancelStaID As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim cmd As New OracleCommand
        Dim ErrMsg As String = ""
        Dim returnvalue As String = ""
        Dim Query As String
        Dim l_count As String = ""
        Dim l_reversal_clm_hdr_id As String = ""
        Dim l_adj_clm_hdr_id As String = ""
        Dim l_org_usr_id As String = ""

        Query = String.Format("SELECT clm_pkg.clm_is_adjustable(" & ClmHdrID & ") clm_is_adjustable  FROM DUAL ")

        Try
            ErrMsg = "ERROR"
            con.Open()
            cmd = New OracleCommand(Query, con)
            returnvalue = cmd.ExecuteScalar().ToString()
            ErrMsg = "SUCCESS"
        Catch ex As Exception
            returnvalue = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If ErrMsg = "SUCCESS" Then
            If returnvalue = "TRUE" Then
                Query = String.Format("SELECT " &
                                                " count(*) l_count " &
                                      " FROM" &
                                                " claim_hdrs" &
                                      " WHERE " &
                                                " repr_clm_hdr_id =  " & ClmHdrID &
                                                " AND clm_sta_id <> " & CancelStaID & "")
                Try
                    con.Open()
                    cmd = New OracleCommand(Query, con)
                    l_count = cmd.ExecuteScalar().ToString()

                Catch ex As Exception
                    returnvalue = ex.Message.ToString
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            End If
            returnvalue = ErrMsg & "|" & returnvalue & "|" & l_count
        Else
            returnvalue = ErrMsg & "|" & returnvalue & "|" & l_count
        End If

        Return returnvalue

    End Function

    'Added Saravanan Thangaraj on 12-05-2016- to Get Clm_is_adjustable  for Inbound RMI Page 
    <WebMethod(EnableSession:=True)>
    Public Function ClmIsAdjustable(ByVal ClmHdrID As String, ByVal CancelStaID As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        Dim cmd As New OracleCommand
        Dim ErrMsg As String = ""
        Dim returnvalue As String = ""
        Dim Query As String
        Dim l_count As String = ""
        Dim l_reversal_clm_hdr_id As String = ""
        Dim l_adj_clm_hdr_id As String = ""
        Dim l_org_usr_id As String = ""

        Query = String.Format("SELECT clm_pkg.clm_is_adjustable(" & ClmHdrID & ") clm_is_adjustable  FROM DUAL ")

        Try
            ErrMsg = "ERROR"
            con.Open()
            cmd = New OracleCommand(Query, con)
            returnvalue = cmd.ExecuteScalar().ToString()
            ErrMsg = "SUCCESS"
        Catch ex As Exception
            returnvalue = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If ErrMsg = "SUCCESS" Then

            If returnvalue = "TRUE" Then
                Query = String.Format("SELECT " &
                                                " count(*) l_count " &
                                      " FROM" &
                                                " claim_hdrs" &
                                      " WHERE " &
                                                " repr_clm_hdr_id =  " & ClmHdrID &
                                                " AND clm_sta_id <> " & CancelStaID & "")
                Try
                    con.Open()
                    cmd = New OracleCommand(Query, con)
                    l_count = cmd.ExecuteScalar().ToString()

                Catch ex As Exception
                    returnvalue = ex.Message.Replace("""", "'")
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try

                returnvalue = ErrMsg & "|" & returnvalue & "|" & l_count
            Else
                returnvalue = ErrMsg & "|" & returnvalue & "|" & l_count
            End If
        End If

        Return returnvalue

    End Function




    'Added by Saravanan Thangaraj for Network Payment Report
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbFundingType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""


        query = String.Format("SELECT " &
                                                    " pft.pln_fnd_id  " &
                                                    ",pft.pln_fnd_typ_code   " &
                                                   " ,pft.description" &
                                            " FROM " &
                                                    "plan_funding_types pft" &
                                           " ORDER BY pft.pln_fnd_typ_code")
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pln_fnd_typ_code").ToString()
                itemData.Value = dtRow("pln_fnd_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
        End Try

        Return comboData

    End Function

    'Added by Saravanan Thangaraj for Network Payment Report
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbNetwork(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""


        query = String.Format("SELECT " &
                                                    " nv.pty_id  " &
                                                    ",nv.pty_num  " &
                                                    ",nv.name " &
                                             "FROM " &
                                              "      network_view nv " &
                                            "ORDER BY nv.name")
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pty_num").ToString()
                itemData.Value = dtRow("pty_id").ToString()
                itemData.Attributes("name") = dtRow("name").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
        End Try

        Return comboData

    End Function



    'Added by Saravanan Thangaraj on 06-May-2016 - To Get Inbox and OutBox Count for Claims Main Page
    <WebMethod(EnableSession:=True)>
    Public Function IOClaimCount(ByVal hfPayClmStaId As String, ByVal hfPaidClmStaId As String, ByVal hfCancelClmStaId As String, ByVal hfEstClmStaId As String, ByVal rcbUser As String, ByVal rcbStatus As String, ByVal rtbClaimRef As String, ByVal cbPay As String, ByVal cbCancel As String, ByVal hfGroupId As String) As String

        Dim returnvalue As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drClaimsMain As OracleDataReader

        'Inbox
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim whereQuery As String = ""

            If rcbUser <> "All" Then
                If rcbUser <> "" Then
                    whereQuery = whereQuery + "ch.org_usr_id =" & rcbUser & " AND "
                    rcbStatus = "All"
                Else
                    whereQuery = whereQuery + " ch.org_usr_id =" & Session("org_usr_id") & " AND "
                End If
            End If
            If rcbStatus <> "All" And rcbStatus <> "" Then
                whereQuery = whereQuery + "ch.clm_sta_id = '" & rcbStatus & "' AND "
            End If

            If cbPay = "False" Then
                whereQuery = whereQuery + " ch.clm_sta_id NOT IN (" & hfPayClmStaId & "," & hfPaidClmStaId & ")  AND "
            End If

            If cbCancel = "False" Then
                whereQuery = whereQuery + " Ch.clm_sta_id <> " & hfCancelClmStaId & "  AND "
            End If

            If cbPay = "True" Or cbCancel = "True" Then
                If rtbClaimRef <> "" Then
                    whereQuery = whereQuery + "ch.claim_ref='" & rtbClaimRef & "' AND "
                End If
            End If

            If cbPay = "True" Then
                If hfGroupId <> "" Then
                    whereQuery = whereQuery + "ch.grp_id=" & hfGroupId & " AND "
                End If
            End If

            con.Open()
            Dim query As String = " SELECT  " &
                                                 "   SUM(DECODE(ch.complete_flag, 'N', 1, 0))      inbox_count " &
                                   " FROM   " &
                                                " claim_hdrs ch  " &
                                               " WHERE   " &
                                                  whereQuery &
                                                " NOT EXISTS (    " &
                                                                " SELECT    " &
                                                                                 " 1    " &
                                                                " FROM    " &
                                                                                 " claim_hdrs   orig_clm_hdr    " &
                                                                " WHERE    " &
                                                                                 "  orig_clm_hdr.reversal_clm_hdr_id = ch.clm_hdr_id    " &
                                                 " )   "



            cmd = New OracleCommand(query, con)
            drClaimsMain = cmd.ExecuteReader
            If drClaimsMain.HasRows Then
                drClaimsMain.Read()
                returnvalue = drClaimsMain("inbox_count").ToString
                If (drClaimsMain("inbox_count").ToString = "") Then
                    returnvalue = "0"
                End If
                drClaimsMain.Close()

            End If
            drClaimsMain.Dispose()
        Catch ex As Exception
            returnvalue = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try



        'Outbox
        Try
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim whereQuery As String = ""


            If rcbUser <> "All" Then
                If rcbUser <> "" Then
                    whereQuery = whereQuery + "ch.org_usr_id =" & rcbUser & " AND "
                    rcbStatus = "All"
                Else
                    whereQuery = whereQuery + " ch.org_usr_id =" & Session("org_usr_id") & " AND "
                End If
            End If
            If rcbStatus <> "All" And rcbStatus <> "" Then
                whereQuery = whereQuery + "ch.clm_sta_id = '" & rcbStatus & "' AND "
            End If


            If cbPay = "False" Then
                whereQuery = whereQuery + " ch.clm_sta_id NOT IN (" & hfPayClmStaId & "," & hfPaidClmStaId & "," & hfEstClmStaId & ")  AND "
            End If

            If cbCancel = "False" Then
                whereQuery = whereQuery + " Ch.clm_sta_id <> " & hfCancelClmStaId & "  AND "
            End If

            If cbPay = "True" Or cbCancel = "True" Then
                If rtbClaimRef <> "" Then
                    whereQuery = whereQuery + "ch.claim_ref='" & rtbClaimRef & "' AND "
                End If
            End If

            If cbPay = "True" Then
                If hfGroupId <> "" Then
                    whereQuery = whereQuery + "ch.grp_id=" & hfGroupId & " AND "
                End If
            End If

            con.Open()
            Dim query As String = " SELECT  " &
                                                "   SUM(DECODE(ch.complete_flag, 'Y', 1, 0))      outbox_count " &
                                  " FROM   " &
                                               " claim_hdrs ch  " &
                                              " WHERE   " &
                                                 whereQuery &
                                               " NOT EXISTS (    " &
                                                               " SELECT    " &
                                                                                " 1    " &
                                                               " FROM    " &
                                                                                " claim_hdrs   orig_clm_hdr    " &
                                                               " WHERE    " &
                                                                                "  orig_clm_hdr.reversal_clm_hdr_id = ch.clm_hdr_id    " &
                                                " )   "

            cmd = New OracleCommand(query, con)
            drClaimsMain = cmd.ExecuteReader
            If drClaimsMain.HasRows Then
                drClaimsMain.Read()

                If (drClaimsMain("outbox_count").ToString = "") Then
                    returnvalue = returnvalue & "|" & "0"
                Else
                    returnvalue = returnvalue & "|" & drClaimsMain("outbox_count").ToString
                End If
                drClaimsMain.Close()
            End If
            drClaimsMain.Dispose()
        Catch ex As Exception
            returnvalue = ex.Message
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return returnvalue

    End Function


    'Added Saravanan Thangaraj for Accidents Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbPatientSSNForAccident(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim fromRecNo, toRecNo As Integer
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format("  pty.fid_ssn like '{0}'", matchStr)
        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                            " * " &
                    " FROM " &
                            " (SELECT " &
                                    "    pty.fid_ssn	                                    SSN " &
                                    " ,  pty.pty_id	                                        PtyID " &
                                    " ,  SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	PtyName" &
                                    " , TO_CHAR( pty.birth_date,'DD-MON-RR')              birth_date" &
                                    " , pty.gender                                          gender" &
                              " FROM " &
                                    " party_usages pu" &
                                    " join parties pty ON (pu.pty_id = pty.pty_id) " &
                                    " join party_types pt ON (pu.pty_typ_id = pt.pty_typ_id)" &
                              " WHERE " &
                                            " " & EnterKeyCond & " AND pt.pty_typ_code =  '" & context("PtyType") & "' " &
                                        " ORDER BY " &
                                                    "SSN,PtyName" &
                            ") " &
                  " WHERE " &
                         " rownum <= 50"
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)

                con.Open()
                daStud.Fill(dtStud)


                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("SSN").ToString()
                    itemData.Value = dtRow("PtyID").ToString()
                    itemData.Attributes("SSN") = dtRow("SSN").ToString()
                    itemData.Attributes("PtyName") = dtRow("PtyName").ToString()
                    itemData.Attributes("pty_id") = dtRow("PtyID").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function


    'changes in header and item template 09-May-2016
    'Added DataText and DataValue Field by Freeda.S.N on 12-May-2017
    <WebMethod(EnableSession:=True)>
    Public Function GetGroups(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                            "   g.grp_num || ' (' || g.name || ') '         grpName " &
                            " , g.grp_id " &
                            " , g.grp_num " &
                            " , g.name " &
                            " , pt.pln_typ_code	                            pln_typ_code" &
                            " , pft.pln_fnd_typ_code	                    Plan_find_type_code" &
                            " , pft.pln_fnd_id	                            pln_fnd_id" &
                            " , TO_CHAR(p.effective_date, 'MM-DD-RRRR')	    Effective_date" &
                            " , TO_CHAR(p.termination_date, 'MM-DD-RRRR')	Termination_date" &
                            " , pty.pty_num		                            Network   " &
                            " , pty.name		                            NetworkName" &
                            " , pty.pty_id		                            pty_id" &
                    " FROM  " &
                            " plan_provider_networks 	ppn" &
                            " JOIN plans 		        p	        ON (p.pln_id = ppn.pln_id )" &
                            " JOIN plan_types 		    pt	        ON (pt.pln_typ_id = p.pln_typ_id)" &
                            " JOIN groups 		        g 	        ON (g.grp_id = p.grp_id)" &
                            " JOIN plan_funding_types 	pft 	    ON (pft.pln_fnd_id = p.pln_fnd_id ) " &
                            " JOIN parties 	 	        pty 	    ON (pty.pty_id =ppn.pty_id)  " &
                    " WHERE " &
                            "  g.grp_num LIKE '" & matchStr & "'" &
                            " OR g.name LIKE '" & matchStr & "'" &
                    " ORDER BY " &
                            " g.grp_num,pt.pln_typ_code,p.effective_date desc,p.termination_date desc"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    itemData.Attributes("pln_fnd_id") = dtRow("pln_fnd_id").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("pln_typ_code") = dtRow("pln_typ_code").ToString()
                    itemData.Attributes("effective_date") = dtRow("Effective_date")
                    itemData.Attributes("termination_date") = dtRow("Termination_date")
                    itemData.Attributes("pln_fnd_typ_code") = dtRow("Plan_find_type_code").ToString()
                    itemData.Attributes("Network") = dtRow("Network").ToString()
                    itemData.Attributes("NetworkName") = dtRow("NetworkName").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function


    'ClaimsEntry
    '===========
    <WebMethod(EnableSession:=True)>
    Public Function GetParties(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""
        Dim ssnWhereCond As String = ""

        '" OR pnv.pty_info like '{1}' " & _

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper
            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                ssnWhereCond = " pnv.fid_ssn LIKE '{1}' OR pnv.member_id LIKE '{1}' "
            Else
                ssnWhereCond = " pnv.fid_ssn LIKE '%{1}%' OR pnv.member_id LIKE '%{1}%' "
            End If

            whereCond = String.Format(" EXISTS ( " &
                                            " SELECT " &
                                                " 1 " &
                                            " FROM " &
                                                " party_usages              pu " &
                                                " JOIN party_types          pt            ON         ( pt.pty_typ_id = pu.pty_typ_id ) " &
                                            " WHERE " &
                                                " pu.pty_id = pnv.pty_id " &
                                                " AND pt.pty_typ_code = ({0}) " &
                                        " ) " &
                                        " AND ( " &
                                            ssnWhereCond &
                                        " ) ", context("partyTypes"), matchStr)
        End If

        If whereCond <> "" Then
            query = " SELECT " &
                            " * " &
                    " FROM " &
                " (SELECT " &
                                        "  pnv.fid_ssn " &
                                        " , pnv.pty_info  " &
                                        " , pnv.pty_id   " &
                                        " , pnv.member_id " &
                                " FROM  " &
                                        " party_names_view                  pnv  " &
                                " WHERE " &
                                        whereCond &
                                        " ORDER BY pnv.pty_info ASC) WHERE " &
                         " rownum <= 50"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtParty.Rows(DataItem)("fid_ssn").ToString()
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtParty.Rows(DataItem)("fid_ssn").ToString())
                    itemData.Attributes.Add("pty_info", dtParty.Rows(DataItem)("pty_info").ToString())
                    itemData.Attributes.Add("member_id", dtParty.Rows(DataItem)("member_id").ToString())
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
                dtParty.Dispose()
                daParty.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetPartiesName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim matchStr As String = ""
        Dim whereCond As String = ""


        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"

            whereCond = String.Format(" EXISTS ( " &
                                            " SELECT " &
                                                " 1 " &
                                            " FROM " &
                                                " party_usages              pu " &
                                                " JOIN party_types          pt            ON         ( pt.pty_typ_id = pu.pty_typ_id ) " &
                                            " WHERE " &
                                                " pu.pty_id = pnv.pty_id " &
                                                " AND pt.pty_typ_code = ({0}) " &
                                        " ) " &
                                        " AND ( " &
                                            " pnv.pty_info like '{1}' " &
                                        " ) ", context("partyTypes"), matchStr)
        End If

        If whereCond <> "" Then
            query = " SELECT " &
                            " * " &
                    " FROM " &
                " (SELECT " &
                                        "  pnv.fid_ssn " &
                                        " , pnv.pty_info  " &
                                        " , pnv.pty_id   " &
                                        " , pnv.member_id " &
                                " FROM  " &
                                        " party_names_view                  pnv  " &
                                " WHERE " &
                                        whereCond &
                                        " ORDER BY pnv.pty_info ASC) WHERE " &
                         " rownum <= 50"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daParty As New OracleDataAdapter(cmd)
            Dim dtParty As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daParty.Fill(dtParty)

                If endOffset > dtParty.Rows.Count Then
                    endOffset = dtParty.Rows.Count
                End If

                If endOffset = dtParty.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtParty.Rows(DataItem)("pty_info").ToString()
                    itemData.Value = dtParty.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes.Add("fid_ssn", dtParty.Rows(DataItem)("fid_ssn").ToString())
                    itemData.Attributes.Add("pty_info", dtParty.Rows(DataItem)("pty_info").ToString())
                    itemData.Attributes.Add("member_id", dtParty.Rows(DataItem)("member_id").ToString())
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
                dtParty.Dispose()
                daParty.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetClaimHdrDetails(ByVal Clm_Hdr_ID As Int32) As System.Collections.Generic.IList(Of ClaimHdrsDetails)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of ClaimHdrsDetails)
        Dim l_ClaimHdrDetails As New ClaimHdrsDetails
        Try
            Dim sQuery As String = "SELECT " &
                                            "   ch.frm_typ_id" &
                                            " , ch.org_usr_id" &
                                            " , cft.frm_typ_code" &
                                            " , cft.description      frmDesc" &
                                  " FROM " &
                                            " CLAIM_HDRS ch" &
                                            " JOIN claim_form_types cft on (cft.frm_typ_id = ch.frm_typ_id)   " &
                                  " WHERE " &
                                            " ch.clm_hdr_id=" & Clm_Hdr_ID

            cmd = New OracleCommand(sQuery, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each drParty As DataRow In ds.Tables(0).Rows
                l_ClaimHdrDetails = New ClaimHdrsDetails
                l_ClaimHdrDetails.frm_typ_id = drParty("frm_typ_id")
                l_ClaimHdrDetails.org_usr_id = drParty("org_usr_id")
                l_ClaimHdrDetails.frm_typ_code = drParty("frm_typ_code").ToString
                l_ClaimHdrDetails.frmDesc = drParty("frmDesc").ToString
                l_ClaimHdrDetails.ErrMsg = "SUCCESS"
                partyList.Add(l_ClaimHdrDetails)
            Next
        Catch ex As Exception
            l_ClaimHdrDetails = New ClaimHdrsDetails
            l_ClaimHdrDetails.ErrMsg = ex.Message.ToString
            partyList.Add(l_ClaimHdrDetails)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return partyList

    End Function

    ''Getting Claim Image for paper claim and EDI
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimImage(ByVal claimhdrID As String, ByVal OrigClmHdrID As String, ByVal report_type As String) As String

        Dim conClmHdr As New OracleConnection
        conClmHdr.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdClmHdr As New OracleCommand
        Dim fileName As String
        Dim pMessage, pFileName, pAttId As New OracleParameter
        Try
            Dim sQuery As String = " DECLARE " &
                                               " l_att_id NUMBER ; " &
                                               " l_file_name VARCHAR(100) ; " &
                                               " l_frm_type varchar2(10) ; " &
                                               " l_report_name varchar2(60) ; " &
                                               " l_msg varchar2(4000) ; " &
                                  " BEGIN " &
                                          " :P_FILE_NAME := NULL ; " &
                                          " if :P_CLM_HDR_ID is not null then " &
                                                      " IF clm_pkg.get_clm_edi_source(:P_CLM_HDR_ID) IS NOT NULL THEN " &
                                                              " BEGIN " &
                                                                      " SELECT " &
                                                                                  " frm_typ_code " &
                                                                       " INTO " &
                                                                                  " l_frm_type " &
                                                                      " FROM " &
                                                                                  " claim_hdrs ch " &
                                                                                  " , claim_form_types cft " &
                                                                      " WHERE " &
                                                                                  " ch.clm_hdr_id = :P_CLM_HDR_ID " &
                                                                                  " AND cft.frm_typ_id = ch.frm_typ_id ; " &
                                                                                  " /*-- Determine report name */ " &
                                                                      " IF l_frm_type = 'UB92' THEN " &
                                                                        " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                            " l_report_name := 'edi_ub92_clm.rdf' ; " &
                                                                        " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                            " l_report_name := 'EdiUb92Clm' ;" &
                                                                        " END IF ; " &
                                                                      " ELSIF l_frm_type = 'HCFA' THEN " &
                                                                        " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                            " l_report_name := 'edi_hcfa_clm.rdf' ; " &
                                                                        " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                            " l_report_name := 'EdiHcfaClm' ;" &
                                                                        " END IF ; " &
                                                                      " ELSIF l_frm_type = 'DENTAL' THEN " &
                                                                           " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_dent_clm.rdf' ; " &
                                                                           " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiDentClm' ;" &
                                                                        " END IF ; " &
                                                                      " END IF ; " &
                                                                      " /*-- Call report*/ " &
                                                                      " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                        " sch_rep_pkg.run_report(l_report_name,  " &
                                                                            " 	'FILE',  " &
                                                                            " 	'PDF',  " &
                                                                            " 	ecs_pkg.get_blob_dir('FILE')  " &
                                                                            " 		|| :P_CLM_HDR_ID  " &
                                                                            " 		|| '.pdf', '+P_CLM_HDR_ID=' " &
                                                                            " 		|| :P_CLM_HDR_ID) ; " &
                                                                            " :P_FILE_NAME := :P_CLM_HDR_ID || '.pdf'; " &
                                                                      " ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                                           " telerik_rep_pkg.run_trdx_report('ECS' " &
                                                                           " , ecs_pkg.get_database_name " &
                                                                           " , NULL " &
                                                                           " , l_report_name " &
                                                                           " , '+P_CLM_HDR_ID=' " &
                                                                           " || :P_CLM_HDR_ID " &
                                                                           " , 'BS' " &
                                                                           " , 'PDF' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , '' " &
                                                                           " , l_msg " &
                                                                           " , l_file_name ) ;" &
                                                                           " :P_FILE_NAME := l_file_name ; " &
                                                                      " END IF ; " &
                                                              " END ; " &
                                                          " ELSE " &
                                                                  " begin " &
                                                                          " select a.att_id " &
                                                                          " into l_att_id " &
                                                                          " from  attachments a " &
                                                                                   " , attachment_types t " &
                                                                          " where a.clm_hdr_id =  :P_CLM_HDR_ID " &
                                                                                  " and a.att_typ_id = t.att_typ_id " &
                                                                                  " and t.att_typ_code ='CLAIM' " &
                                                                                  " and rownum < 2 ;    " &
                                                                  " exception " &
                                                                              " when no_data_found then " &
                                                                                          " IF :P_ORIG_CLM_HDR_ID IS NOT NULL THEN " &
                                                                                                  " BEGIN " &
                                                                                                          " select a.att_id " &
                                                                                                          " into l_att_id " &
                                                                                                          " from  attachments a " &
                                                                                                                  " , attachment_types t " &
                                                                                                          " where a.clm_hdr_id =  :P_ORIG_CLM_HDR_ID " &
                                                                                                                  " and a.att_typ_id = t.att_typ_id " &
                                                                                                                  " and t.att_typ_code ='CLAIM' " &
                                                                                                                  " and rownum < 2 ; " &
                                                                                                  " EXCEPTION " &
                                                                                                          " WHEN NO_DATA_FOUND THEN " &
                                                                                                                          " l_att_id := NULL ; " &
                                                                                                  " END ; " &
                                                                                          " END IF ; " &
                                                                                  " when others then " &
                                                                                          " null; " &
                                                                                  " end ; " &
                                                                  " END IF ; " &
                                                      " end if ; " &
                                                                          " :P_MESSAGE := 'SUCCESS' ; " &
                                                                          " :P_ATT_ID:=l_att_id; " &
                                                                          " EXCEPTION  " &
                                                                                   " WHEN OTHERS THEN " &
                                                                                  " :P_MESSAGE := 'Error: ' || SQLERRM  ;  " &
                                           " END; "
            conClmHdr.Open()
            cmdClmHdr = New OracleCommand(sQuery, conClmHdr)
            cmdClmHdr.CommandType = Data.CommandType.Text
            cmdClmHdr.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 50).Value = claimhdrID
            cmdClmHdr.Parameters.Add("P_ORIG_CLM_HDR_ID", OracleType.VarChar, 50).Value = OrigClmHdrID
            cmdClmHdr.Parameters.Add("P_REPORT_TYPE", OracleType.VarChar, 50).Value = report_type

            pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
            pMessage.Direction = ParameterDirection.Output
            cmdClmHdr.Parameters.Add(pMessage)
            pFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 1200)
            pFileName.Direction = ParameterDirection.Output
            cmdClmHdr.Parameters.Add(pFileName)
            pAttId = New OracleParameter("P_ATT_ID", OracleType.Char, 1200)
            pAttId.Direction = ParameterDirection.Output
            cmdClmHdr.Parameters.Add(pAttId)

            cmdClmHdr.ExecuteNonQuery()

            pMessage.Value = pMessage.Value.ToString().Trim()
            pFileName.Value = pFileName.Value.ToString().Trim()
            pAttId.Value = pAttId.Value.ToString().Trim()

            If pMessage.Value.ToString = "SUCCESS" Then
                fileName = pMessage.Value.ToString + "|" + pFileName.Value.ToString & "|" & pAttId.Value.ToString
            Else
                fileName = pMessage.Value.ToString
            End If

        Catch ex As Exception
            fileName = ex.Message.ToString
        Finally
            cmdClmHdr.Dispose()
            conClmHdr.Close()
        End Try
        Return fileName

    End Function

    'Added by Saravanan Thangaraj on 18-Aug-2015 - To Get Attachment in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimAttachments(ByVal FrmTypCode As String) As String
        Dim cmd As New OracleCommand
        Dim ErrMsg, attachID, attComment As New OracleParameter
        Dim drElap As OracleDataReader
        Dim returnvalue As String = ""

        If Session("connectionObject").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("connectionObject").state = System.Data.ConnectionState.Closed Then
                Session("connectionObject").Open()
                Session("transObject") = Session("connectionObject").BeginTransaction()

            End If
            Try

                cmd = New OracleCommand("BACKSTAGE_PKG.GET_CLAIM_ATT", Session("connectionObject"))
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_STAGE_TYPE", OracleType.VarChar).Value = "CLAIM"
                cmd.Parameters.Add("P_DOC_TYPE", OracleType.VarChar).Value = FrmTypCode
                attachID = New OracleParameter("P_ATT_ID", OracleType.Number)
                attachID.Direction = ParameterDirection.Output
                cmd.Parameters.Add(attachID)
                attComment = New OracleParameter("P_ATT_COMMENT", OracleType.Char, 200)
                attComment.Direction = ParameterDirection.Output
                cmd.Parameters.Add(attComment)
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                ErrMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.Transaction = Session("transObject")

                cmd.ExecuteNonQuery()

                attComment.Value = attComment.Value.ToString().Trim()
                ErrMsg.Value = ErrMsg.Value.ToString().Trim()

                If ErrMsg.Value <> "SUCCESS" Then
                    returnvalue = ErrMsg.Value
                Else
                    returnvalue = ErrMsg.Value & "|" & attachID.Value.ToString & "|" & attComment.Value.ToString
                End If
            Catch ex As Exception
                returnvalue = ex.Message
            Finally
                cmd.Dispose()
            End Try
        End If

        Return returnvalue

    End Function



    'Added by Saravanan Thangaraj on 22-Mar-2016 - To Route Claim in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function RouteClaim(ByVal hfClmHdrId As Integer) As String
        Dim cmd As New OracleCommand
        Dim ErrMsg, attachID, attComment As New OracleParameter
        Dim drElap As OracleDataReader
        Dim returnvalue As String = ""
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Try
            Dim sQuery As String = " " &
                                     " BEGIN " &
                                             " clm_pkg.route_audit_claim(:P_CLM_HDR_ID) ;" &
                                             " :P_MESSAGE := 'SUCCESS' ;" &
                                     " EXCEPTION" &
                                        " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'CONTACT ADMINISTRATOR - ' || SQLERRM; " &
                                     " END; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            Dim Clm_Hdr_ID As Integer = hfClmHdrId

            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = Clm_Hdr_ID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                returnvalue = ErrMsg.Value.ToString
            Else
                returnvalue = ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                returnvalue = ex.Message.Replace("""", "'")
            Else
                returnvalue = ex.InnerException.Message.Replace("""", "'")
            End If
        Finally
            cmd.Dispose()
            con.Close()
        End Try


        Return returnvalue

    End Function

    'Added by Saravanan Thangaraj on 22-Mar-2016 - To Send Claim in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function SendClaim(ByVal hfClmHdrId As Integer, ByVal rcbOrgUsers As String) As String
        Dim cmd As New OracleCommand
        Dim returnvalue As String = ""
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

        'Send To Examiner Procedure Implemented Here
        Try
            con.Open()
            cmd = New OracleCommand("clm_pkg.send_clm_back", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_USERNAME", OracleType.VarChar).Value = IIf(rcbOrgUsers = "", DBNull.Value, rcbOrgUsers)
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = IIf(hfClmHdrId = Nothing, DBNull.Value, hfClmHdrId)
            cmd.ExecuteNonQuery()
            returnvalue = "SUCCESS"
        Catch ex As Exception
            If ex.Message IsNot Nothing Then
                returnvalue = ex.Message.Replace("""", "'")
            Else
                returnvalue = ex.InnerException.Message.Replace("""", "'")
            End If
        Finally
            cmd.Dispose()
            con.Close()

        End Try

        Return returnvalue

    End Function
    'Added by Saravanan Thangaraj on 18-Aug-2015 - To Get Reject Image in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbRejectReason(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""


        query = String.Format(" SELECT " &
                                                      "   arc.att_rej_id " &
                                                      " , arc.att_rej_code" &
                                                      " , arc.description" &
                                               " FROM " &
                                                      " attachment_rejection_codes  arc" &
                                                                                        "")
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("att_rej_code").ToString()
                itemData.Value = dtRow("att_rej_id").ToString()
                itemData.Attributes("att_rej_code") = dtRow("att_rej_code").ToString()
                itemData.Attributes("att_rej_id") = dtRow("att_rej_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
        End Try

        Return comboData

    End Function

    'Added by Saravanan Thangaraj on 18-Aug-2015 - To Get Claim Patient List in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimPatientList(ByVal pageIndex As String, ByVal sortExpression As String, ByVal filterExpression As String, ByVal FrmTypCode As String) As System.Collections.Generic.IList(Of Patient)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of Patient)
        Dim l_party As New Patient
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer


        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9



        'New
        If sortExpression <> "" Then
            sortExpression = " ORDER BY " & sortExpression & ""
        Else
            sortExpression = " ORDER BY SSN, birth_date DESC "
        End If
        If filterExpression <> "" Then
            Try
                conParty.Open()
                'query = " SELECT " & _
                '                " * " & _
                '        " FROM (" & _
                '                " SELECT " & _
                '                " q.* " & _
                '                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " & _
                '                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                '                " FROM ( " & _
                '                        " SELECT " & _
                '                                 "   pnv.pty_id                             PtyID	 " & _
                '                                 " , pnv.fid_ssn	                        SSN" & _
                '                                 " , pnv.pty_info	                        PtyName	 " & _
                '                                 " , pnv.birth_date                         birth_date" & _
                '                        " FROM " & _
                '                                 " party_names_view pnv" & _
                '                        " WHERE " & _
                '                                 "1 = 1 " & filterExpression.ToUpper & _
                '                                 "   AND EXISTS(" & _
                '                                                " SELECT 1 FROM" & _
                '                                                        "   party_usages pu" & _
                '                                                        " , party_types pt " & _
                '                                                " WHERE" & _
                '                                                        " pu.pty_id = pnv.pty_id" & _
                '                                                        " AND " & _
                '                                                        " pt.pty_typ_id=pu.pty_typ_id" & _
                '                                                        " AND" & _
                '                                                        " pt.pty_typ_code='INS')" & _
                '                                                        " AND (('" & FrmTypCode & _
                '                                                        "'  = 'FLEX'" & _
                '                                                        " AND " & _
                '                                                        " pty_pkg.pty_is_employee(pty_id) = 'TRUE')" & _
                '                                                        " OR " & _
                '                                                        " ('" & FrmTypCode & _
                '                                                        "'<> 'FLEX'))" & _
                '                                            " ) q  " & _
                '                        " )" & _
                '        " WHERE " & _
                '                " rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                'Added by Saravanan Thangaraj on 26-May-2016 - To Get  Claim Patient List in the Claims Entry Page(Query tuned by Remalin)
                query = "SELECT	" &
                                    " * " &
                        " FROM " &
                            " ( " &
                                " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER (  " & sortExpression & "  ) rnum " &
                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM " &
                                        " ( " &
                                            " SELECT " &
                                                    " pnv.pty_id          PtyID " &
                                                    " , pnv.fid_ssn       SSN " &
                                                    " , pnv.member_id     member_id" &
                                                    " , pnv.pty_info      PtyName " &
                                                    " , pnv.birth_date    birth_date " &
                                                    " , pnv.name          name " &
                                                    " , pnv.first_name    first_name " &
                                                    " , (select stu.stu_id from students stu where stu.pty_id = pnv.pty_id)                   stu_id  " &
                                            " FROM " &
                                                    " party_names_view    pnv " &
                                                    " JOIN party_usages   pu ON (pu.pty_id = pnv.pty_id) " &
                                                    " JOIN party_types    pt ON (pt.pty_typ_id = pu.pty_typ_id) " &
                                            " WHERE " &
                                                    " 1 = 1 " & filterExpression.ToUpper &
                                                    " AND pt.pty_typ_code = 'INS' " &
                                                    " AND " &
                                                        " ( " &
                                                            " ( " &
                                                                    " '" & FrmTypCode & "' = 'FLEX' " &
                                                                    " AND " &
                                                                    " pty_pkg.pty_is_employee(pnv.pty_id) = 'TRUE' " &
                                                            " ) " &
                                                    " OR " &
                                                            " '" & FrmTypCode & "' <> 'FLEX' " &
                                                        " ) " &
                                            " GROUP BY " &
                                                        "   pnv.pty_id " &
                                                        " , pnv.fid_ssn " &
                                                        " , pnv.member_id " &
                                                        " , pnv.pty_info " &
                                                        " , pnv.birth_date " &
                                                        " , pnv.name " &
                                                        " , pnv.first_name " &
                                        " ) q " &
                                ") " &
                    "WHERE " &
                            " rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)

                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_party = New Patient
                    l_party.PtyName = drParty("PtyName").ToString
                    l_party.SSN = drParty("SSN").ToString
                    l_party.member_id = drParty("member_id").ToString
                    l_party.name = drParty("name").ToString
                    l_party.firstname = drParty("first_name").ToString
                    l_party.RowCount = drParty("rows_count").ToString
                    If drParty("birth_date").ToString <> "" Then
                        l_party.birth_date = Format(drParty("birth_date"), "MM-dd-yyyy").ToString
                    End If
                    l_party.PtyID = drParty("PtyID").ToString
                    l_party.stu_id = drParty("stu_id").ToString
                    l_party.ErrMsg = "SUCCESS"

                    partyList.Add(l_party)
                Next
            Catch ex As Exception
                l_party = New Patient
                l_party.ErrMsg = ex.Message.ToString
                partyList.Add(l_party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return partyList
    End Function

    'Added by Saravanan Thangaraj on 18-Aug-2015 - To Get rcb Claim Patient Name in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbClaimPatientName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND  pnv.pty_info like '{0}'", matchStr)
        If context("matchStr").ToString <> "" Then

            'Old Code
            'query = String.Format("SELECT " & _
            '                            " * " & _
            '                      " FROM " & _
            '                            " ( " & _
            '                               " SELECT " & _
            '                                        "  pnv.pty_id " & _
            '                                        " , pnv.fid_ssn	    ssn " & _
            '                                        " , pnv.pty_info    PtyName	 " & _
            '                                        " , TO_CHAR( pnv.birth_date,'MM-dd-yyyy') birth_date" & _
            '                               " FROM " & _
            '                                        " party_names_view pnv" & _
            '                               " WHERE  " & _
            '                                        " EXISTS" & _
            '                                                " (" & _
            '                                                    " SELECT " & _
            '                                                             " 1 " & _
            '                                                    " FROM" & _
            '                                                            " party_usages pu" & _
            '                                                            " JOIN party_types pt ON (pt.pty_typ_id=pu.pty_typ_id )" & _
            '                                                    " WHERE" & _
            '                                                            " pu.pty_id = pnv.pty_id " & _
            '                                                            " AND " & _
            '                                                             " pt.pty_typ_code='INS' " & _
            '                                                 " ) " & _
            '                                        " AND " & _
            '                                                " ( " & _
            '                                                        "('{1}'  = 'FLEX' AND pty_pkg.pty_is_employee(pty_id) = 'TRUE')" & _
            '                                        " OR " & _
            '                                                        " ('{1}' <> 'FLEX')" & _
            '                                                " )" & _
            '                                        " {0} " & _
            '                      " ORDER BY " & _
            '                                 " pnv.pty_info, pnv.fid_ssn" & _
            '                                 " ) " & _
            '                      " WHERE " & _
            '                              " rownum<=50", EnterKeyCond, context("FrmTypCode"))


            'Added by Saravanan Thangaraj on 26-May-2016 - To Get  Claim Patient Name in the Claims Entry Page(Query tuned by Remalin)
            query = "SELECT " &
                                       " * " &
                                 " FROM " &
                                       " ( " &
                                          " SELECT " &
                                                   "   pnv.pty_id " &
                                                   " , pnv.fid_ssn	    ssn " &
                                                   " , pnv.member_id   member_id" &
                                                   " , pnv.pty_info     PtyName	 " &
                                                   " , TO_CHAR( pnv.birth_date,'MM-dd-yyyy') birth_date" &
                                                   " , (select stu.stu_id from students stu where stu.pty_id = pnv.pty_id)                   stu_id  " &
                                          " FROM " &
                                                   " party_names_view pnv" &
                                                   " JOIN party_usages   pu ON (pu.pty_id = pnv.pty_id) " &
                                                   " JOIN party_types    pt ON (pt.pty_typ_id = pu.pty_typ_id) " &
                                          " WHERE 1=1 " &
                                            EnterKeyCond &
                                            " AND pt.pty_typ_code = 'INS' " &
                                                  " AND " &
                                                      " ( " &
                                                          " ( " &
                                                                  " '" & context("FrmTypCode") & "' = 'FLEX' " &
                                                                  " AND " &
                                                                  " pty_pkg.pty_is_employee(pnv.pty_id) = 'TRUE' " &
                                                          " ) " &
                                                  " OR " &
                                                          " '" & context("FrmTypCode") & "' <> 'FLEX' " &
                                                      " ) " &
                                          " GROUP BY " &
                                                      "   pnv.pty_id " &
                                                      " , pnv.fid_ssn " &
                                                      " , pnv.member_id " &
                                                      " , pnv.pty_info " &
                                                      " , pnv.birth_date " &
                                                      " , pnv.name " &
                                                      " , pnv.first_name " &
                                 " ORDER BY " &
                                            " pnv.pty_info, pnv.fid_ssn" &
                                            " ) " &
                                 " WHERE " &
                                         " rownum<=50"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)

                con.Open()

                daStud.Fill(dtStud)


                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("PtyName").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("ssn") = dtRow("ssn").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
                    itemData.Attributes("PtyName") = dtRow("PtyName").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("stu_id") = dtRow("stu_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 18-Aug-2015 - To Get rcbStatus For Claim in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbStatusForClaims(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        If context("FrmTypCode").ToString <> "" Then


            query = String.Format(" SELECT " &
                                            "  cs.clm_sta_id " &
                                            " ,cs.clm_sta_code " &
                                    " FROM " &
                                            " claim_status cs" &
                                    " WHERE " &
                                            " (cs.clm_sta_code NOT IN ('PAY','PAID','ESTIMATE') " &
                                            "  AND '" & context("FrmTypCode") & "' NOT IN ('REFUND')) " &
                                            " OR  (cs.clm_sta_code IN ('PAY','PAID') AND '" & context("FrmTypCode") & "'= 'REFUND')" &
                                    "  ORDER BY " &
                                            "cs.clm_sta_code ")
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("clm_sta_code").ToString()
                    itemData.Value = dtRow("clm_sta_id").ToString()
                    itemData.Attributes("clm_sta_id") = dtRow("clm_sta_id").ToString()
                    itemData.Attributes("clm_sta_code") = dtRow("clm_sta_code").ToString()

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
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If

        Return comboData

    End Function

    'Added by Saravanan Thangaraj on 18-Aug-2015 - To Get Insured Person SSN/TIN in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GercbInsured(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""
        If context("PatientPtyID").ToString <> "" Then


            query = String.Format(" SELECT " &
                                            "   pty.pty_id " &
                                            " , pty.fid_ssn" &
                                            " , pty.member_id" &
                                            " , TO_CHAR( pty.birth_date,'MM-dd-yyyy')             birth_date" &
                                            " , SUBSTR(clm_pkg.get_pty_info(pty.pty_id), 1, 255)  PtyInfo " &
                                            " , DECODE( pty.gender  ,'M', 'MALE','F','FEMALE')    gender" &
                                            " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	  PtyName	 " &
                                            " , clm_pkg.get_street_add_id(pty.pty_id)             insured_add_id " &
                                    " FROM  " &
                                            " parties pty " &
                                    " WHERE " &
                                            "  pty_id in " &
                                                         " ( " &
                                                                " SELECT " &
                                                                         " principal_pty_id " &
                                                                " FROM " &
                                                                         " party_relationships " &
                                                                " WHERE " &
                                                                        " related_pty_id = " & context("PatientPtyID") &
                                                                "  UNION " &
                                                                        " SELECT " &
                                                                                 " pty_id " &
                                                                        " FROM " &
                                                                               " parties " &
                                                                        " WHERE " &
                                                                                " pty_id = " & context("PatientPtyID") &
                                                                                " AND  " &
                                                                                " pty_pkg.pty_is_employee(pty_id) = 'TRUE'" &
                                                         " ) " &
                                    " ORDER BY " &
                                               " pty.fid_ssn,pty.birth_date ")
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
                    itemData.Attributes("PtyName") = dtRow("PtyName").ToString()
                    itemData.Attributes("PtyInfo") = dtRow("PtyInfo").ToString()
                    itemData.Attributes("insured_add_id") = dtRow("insured_add_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If

        Return comboData

    End Function

    'Added by Saravanan Thangaraj on 18-Aug-2015 - To Get Insured Person For Claims in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetInsuredPersonForClaims(ByVal PatientPtyID As Int32) As String
        Dim l_InsuredPerson As String = ""
        Dim con As New OracleConnection
        Dim pinsuredptyid, pinsuredfidssn, ppatientaddid, pinsuredaddid, pinsuredmemberid, ErrMsg, message, p_insured_fid_ssn, p_insured_address, p_patient_address, p_insured_info, p_patient_age, p_patient_fid_ssn, p_insured_member_id, p_patient_member_id As New OracleParameter
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim insuredPtyID As String = ""
        Dim InsuredSSN As String = ""
        Dim PatientAddID As String = ""
        Dim InsuredAddID As String = ""
        Dim OtherCoverageVisiblity As String = ""
        Dim InsuredMemId As String = ""
        Try
            Dim sQuery As String = " DECLARE " &
                                        " l_principal_pty_id  parties.pty_id%type ; " &
                                        " l_insured_cnt       NUMBER ; " &
                                        " l_patient_pty_id    NUMBER ; " &
                                        " l_insured_add_id    NUMBER ; " &
                                        " l_insured_fid_ssn   VARCHAR2(12) ; " &
                                        " l_insured_member_id VARCHAR2(12);" &
                                    " BEGIN " &
                                        " :P_INSURED_FID_SSN := NULL ; " &
                                        " :P_INSURED_ADDRESS := NULL ; " &
                                        " :P_PATIENT_ADDRESS := NULL ; " &
                                        " :P_INSURED_INFO := NULL ; " &
                                        " :P_PATIENT_AGE := NULL ; " &
                                        " :P_PATIENT_FID_SSN := NULL ; " &
                                        " :P_INSURED_MEMBER_ID :=NULL ;" &
                                        " :P_PATIENT_MEMBER_ID :=NULL ;" &
                                        " IF :P_PATIENT_PTY_ID IS NOT NULL THEN " &
                                            " /* Evaluate if there are more than 1 responsible party */ " &
                                            " l_patient_pty_id := :P_PATIENT_PTY_ID ; " &
                                            " SELECT  " &
                                                "COUNT(*) " &
                                            " INTO " &
                                                " l_insured_cnt " &
                                            " FROM " &
                                                " (SELECT principal_pty_id " &
                                                "  FROM party_relationships " &
                                                "  WHERE related_pty_id = l_patient_pty_id " &
                                            " UNION " &
                                            " SELECT " &
                                                " pty_id " &
                                            " FROM " &
                                                " parties " &
                                            " WHERE " &
                                                " pty_id = l_patient_pty_id " &
                                                " AND pty_pkg.pty_is_employee(pty_id) = 'TRUE') ; " &
                                                " /*------------------*/ " &
                                                " IF l_insured_cnt = 1 THEN " &
                                                    " /* Populate the insured info */ " &
                                                    " /* Get address of the insured */ " &
                                                    " IF NVL(clm_pkg.get_street_add_id(l_patient_pty_id), 0) <> NVL(:P_PATIENT_ADD_ID, 0) THEN " &
                                                        " :P_PATIENT_ADD_ID := clm_pkg.get_street_add_id(:P_PATIENT_PTY_ID) ; " &
                                                    " END IF ;" &
                                                    " /* Get the Insured ID */ " &
                                                    " l_principal_pty_id := pty_pkg.get_principal_pty_id(:P_PATIENT_PTY_ID) ; " &
                                                    " /* If the returned valus is 0 then the patient is employee */ " &
                                                    " IF NVL(l_principal_pty_id, 0) = 0 THEN " &
                                                        " l_principal_pty_id := :P_PATIENT_PTY_ID ; " &
                                                    "  END IF ; " &
                                                    " IF NVL(l_principal_pty_id, 0) <> NVL(:P_INSURED_PTY_ID, 0) THEN " &
                                                        "  :P_INSURED_PTY_ID := l_principal_pty_id ; " &
                                                    " END IF ; " &
                                                    " l_insured_add_id := clm_pkg.get_street_add_id(:P_INSURED_PTY_ID) ;  " &
                                                    " /* Get address of the insured */ " &
                                                    " IF NVL(l_insured_add_id, 0) <> NVL(:P_INSURED_ADD_ID, 0) THEN " &
                                                        " :P_INSURED_ADD_ID := l_insured_add_id ; " &
                                                    "END IF ; " &
                                                    " l_insured_fid_ssn := clm_pkg.get_pty_fid_ssn(:P_INSURED_PTY_ID) ; " &
                                                    " IF NVL(l_insured_fid_ssn, '~~') <> NVL(:P_INSURED_FID_SSN, '~~') THEN " &
                                                    " /* Update Insured SSN */ " &
                                                        "  :P_INSURED_FID_SSN := l_insured_fid_ssn ; " &
                                                    " END IF ; " &
                                                    " /* SET_ITEM_PROPERTY('claim_hdrs.l_insured_pty_fid_ssn', ITEM_IS_VALID, PROPERTY_TRUE) ; */ " &
                                                    " /* SET_ITEM_PROPERTY('claim_hdrs.l_patient_info', ITEM_IS_VALID, PROPERTY_TRUE) ;  */       " &
                                                    " /* SET_ITEM_PROPERTY('claim_hdrs.l_patient_pty_fid_ssn', ITEM_IS_VALID, PROPERTY_TRUE)  */  " &
                                                    " l_insured_member_id := clm_pkg.get_pty_mem_id(:P_INSURED_PTY_ID) ; " &
                                                    " IF NVL(l_insured_member_id, '~~') <> NVL(:P_INSURED_MEMBER_ID, '~~') THEN " &
                                                    " /* Update Insured Member Id */ " &
                                                        "  :P_INSURED_MEMBER_ID := l_insured_member_id ; " &
                                                    " END IF ; " &
                                                " ELSE " &
                                                    " /* Ask the user to select the insured party */ " &
                                                    " :P_MESSAGE := 'Please select responsible insured person' ; " &
                                                    " :P_PATIENT_ADD_ID := clm_pkg.get_street_add_id(:P_PATIENT_PTY_ID) ; " &
                                                    " RETURN ; " &
                                                " END IF ; " &
                                            " /* Do this any way */ " &
                                            " /* SET_ITEM_PROPERTY('claim_hdrs.l_patient_info', ITEM_IS_VALID, PROPERTY_TRUE) ; */ " &
                                            " /* SET_ITEM_PROPERTY('claim_hdrs.l_patient_pty_fid_ssn', ITEM_IS_VALID, PROPERTY_TRUE) */ " &
                                        "  END IF ; " &
                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                        " :P_INSURED_FID_SSN := clm_pkg.get_pty_fid_ssn(:P_INSURED_PTY_ID) ; " &
                                        " :P_INSURED_ADDRESS := clm_pkg.get_address(:P_INSURED_ADD_ID) ; " &
                                        " :P_PATIENT_ADDRESS := clm_pkg.get_address(:P_PATIENT_ADD_ID) ; " &
                                        " :P_INSURED_INFO := SUBSTR(clm_pkg.get_pty_info(:P_INSURED_PTY_ID), 1, 255) ; " &
                                        " :P_PATIENT_AGE := bil_pkg.get_age_pty(:P_PATIENT_PTY_ID, TRUNC(sysdate)) || ' Yrs, ' || clm_pkg.get_relation_info(:P_PATIENT_PTY_ID) ; " &
                                        " :P_PATIENT_FID_SSN := clm_pkg.get_pty_fid_ssn(:P_PATIENT_PTY_ID) ; " &
                                        " :P_INSURED_MEMBER_ID := clm_pkg.get_pty_mem_id(:P_INSURED_PTY_ID) ; " &
                                        " :P_PATIENT_MEMBER_ID := clm_pkg.get_pty_mem_id(:P_PATIENT_PTY_ID) ; " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := SQLERRM ; " &
                                            " ROLLBACK ;      " &
                                            " RETURN ;        " &
                                    " END ; "


            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Int32).Value = PatientPtyID

            cmd.Parameters.Add("P_INSURED_PTY_ID", OracleType.Int32).Value = IIf(insuredPtyID = "", DBNull.Value, insuredPtyID)
            cmd.Parameters.Add("P_INSURED_FID_SSN", OracleType.VarChar).Value = IIf(InsuredSSN = "", DBNull.Value, InsuredSSN)
            cmd.Parameters.Add("P_PATIENT_ADD_ID", OracleType.Int32).Value = IIf(PatientAddID = "", DBNull.Value, PatientAddID)
            cmd.Parameters.Add("P_INSURED_ADD_ID", OracleType.Int32).Value = IIf(InsuredAddID = "", DBNull.Value, InsuredAddID)
            cmd.Parameters.Add("P_INSURED_MEMBER_ID", OracleType.VarChar).Value = IIf(InsuredMemId = "", DBNull.Value, InsuredMemId)

            pinsuredptyid = New OracleParameter("P_INSURED_PTY_ID", OracleType.Int32, 10)
            pinsuredptyid.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pinsuredptyid)

            pinsuredfidssn = New OracleParameter("P_INSURED_FID_SSN", OracleType.Char, 120)
            pinsuredfidssn.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pinsuredfidssn)


            ppatientaddid = New OracleParameter("P_PATIENT_ADD_ID", OracleType.Int32, 10)
            ppatientaddid.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ppatientaddid)


            pinsuredaddid = New OracleParameter("P_INSURED_ADD_ID", OracleType.Int32, 60)
            pinsuredaddid.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pinsuredaddid)

            pinsuredmemberid = New OracleParameter("P_INSURED_MEMBER_ID", OracleType.Char, 120)
            pinsuredmemberid.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pinsuredmemberid)

            message = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
            message.Direction = ParameterDirection.Output
            cmd.Parameters.Add(message)


            p_insured_fid_ssn = New OracleParameter("P_INSURED_FID_SSN", OracleType.Char, 1200)
            p_insured_fid_ssn.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_insured_fid_ssn)

            p_insured_address = New OracleParameter("P_INSURED_ADDRESS", OracleType.Char, 1200)
            p_insured_address.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_insured_address)


            p_patient_address = New OracleParameter("P_PATIENT_ADDRESS", OracleType.Char, 1200)
            p_patient_address.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_patient_address)

            p_insured_info = New OracleParameter("P_INSURED_INFO", OracleType.Char, 1200)
            p_insured_info.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_insured_info)

            p_patient_age = New OracleParameter("P_PATIENT_AGE", OracleType.Char, 1200)
            p_patient_age.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_patient_age)

            p_patient_fid_ssn = New OracleParameter("P_PATIENT_FID_SSN", OracleType.Char, 1200)
            p_patient_fid_ssn.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_patient_fid_ssn)

            p_insured_member_id = New OracleParameter("P_INSURED_MEMBER_ID", OracleType.Char, 1200)
            p_insured_member_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_insured_member_id)

            p_patient_member_id = New OracleParameter("P_PATIENT_MEMBER_ID", OracleType.Char, 1200)
            p_patient_member_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_patient_member_id)

            cmd.ExecuteNonQuery()

            pinsuredfidssn.Value = pinsuredfidssn.Value.ToString().Trim()
            pinsuredmemberid.Value = pinsuredmemberid.Value.ToString().Trim()
            message.Value = message.Value.ToString().Trim()
            p_insured_fid_ssn.Value = p_insured_fid_ssn.Value.ToString().Trim()
            p_insured_address.Value = p_insured_address.Value.ToString().Trim()
            p_patient_address.Value = p_patient_address.Value.ToString().Trim()
            p_insured_info.Value = p_insured_info.Value.ToString().Trim()
            p_patient_age.Value = p_patient_age.Value.ToString().Trim()
            p_patient_fid_ssn.Value = p_patient_fid_ssn.Value.ToString().Trim()
            p_insured_member_id.Value = p_insured_member_id.Value.ToString().Trim()
            p_patient_member_id.Value = p_patient_member_id.Value.ToString().Trim()


            l_InsuredPerson = String.Format("{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}|{9}|{10}", pinsuredptyid.Value, pinsuredaddid.Value, p_insured_fid_ssn.Value, ppatientaddid.Value, p_insured_address.Value, p_patient_address.Value, p_insured_info.Value, p_patient_age.Value, p_patient_fid_ssn.Value, p_insured_member_id.Value, p_patient_member_id.Value).ToString
            If message.Value.ToString = "SUCCESS" Then
                l_InsuredPerson = "SUCCESS" & "|" & l_InsuredPerson
            Else
                l_InsuredPerson = message.Value.ToString & "|" & ppatientaddid.Value
            End If
        Catch ex As Exception
            l_InsuredPerson = "Error"
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If PatientPtyID.ToString <> "" And message.Value.ToString = "SUCCESS" Then
            Try
                ''Added MEDICARE_A,MEDICARE_B and date condition to the other cvg types
                con.Open()
                Dim Query As String = " SELECT " &
                                               "  COUNT(*) count" &
                                        " FROM" &
                                               "  party_other_coverages" &
                                        " WHERE " &
                                                " pty_id =" & PatientPtyID &
                                                " AND " &
                                                " other_coverage_type " &
                                                " IN ('MEDICARE_A', 'MEDICARE_B', 'STUDENT','DISABILITY', 'LATE_ENTRY','OTHER')" &
                                                " AND effective_date <= NVL(termination_date, effective_date) "
                cmd = New OracleCommand(Query, con)
                cmd.ExecuteNonQuery()
                OtherCoverageVisiblity = cmd.ExecuteScalar().ToString
                If OtherCoverageVisiblity <> "0" Then
                    OtherCoverageVisiblity = "true"
                Else
                    OtherCoverageVisiblity = "false"
                End If
            Catch ex As Exception
                l_InsuredPerson = "Error"
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        Else
            OtherCoverageVisiblity = "false"
        End If

        Return l_InsuredPerson & "|" & OtherCoverageVisiblity
    End Function

    'Added by Saravanan Thangaraj on 18-Aug-2015 Get Other Coverage for claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetOtherCoverage(ByVal PatientPtyID As Int32) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand

        Dim OtherCoverageVisiblity As String = ""

        If PatientPtyID.ToString <> "" Then
            Try
                ''Added MEDICARE_A,MEDICARE_B and date condition to the other cvg types
                con.Open()
                Dim Query As String = " SELECT " &
                                                " COUNT(*) count" &
                                      " FROM" &
                                                " party_other_coverages" &
                                      " WHERE " &
                                                " pty_id =" & PatientPtyID &
                                                " AND " &
                                                " other_coverage_type " &
                                                " IN ('MEDICARE_A', 'MEDICARE_B', 'STUDENT','DISABILITY', 'LATE_ENTRY','OTHER')" &
                                                " AND effective_date <= NVL(termination_date, effective_date) "
                cmd = New OracleCommand(Query, con)
                cmd.ExecuteNonQuery()
                OtherCoverageVisiblity = cmd.ExecuteScalar().ToString
                If OtherCoverageVisiblity <> "0" Then
                    OtherCoverageVisiblity = "true"
                Else
                    OtherCoverageVisiblity = "false"
                End If
            Catch ex As Exception
                OtherCoverageVisiblity = "Error"
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        Else
            OtherCoverageVisiblity = "false"
        End If

        Return OtherCoverageVisiblity
    End Function
    'Added by Saravanan Thangaraj on 14-Aug-2015 - To Get Patient SSN/TIN in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbForms(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""



        query = "SELECT" &
                         "   cpt.frm_typ_id " &
                         " , cpt.frm_typ_code " &
                         " , cpt.description " &
                " FROM " &
                         " CLAIM_FORM_TYPES cpt" &
                " ORDER BY " &
                        " cpt.frm_typ_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daStud As New OracleDataAdapter(cmd)
        Dim dtStud As New DataTable()

        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daStud.Fill(dtStud)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtStud.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("frm_typ_code").ToString()
                itemData.Value = dtRow("frm_typ_id").ToString()
                itemData.Attributes("frm_typ_code") = dtRow("frm_typ_code").ToString()
                itemData.Attributes("frm_typ_id") = dtRow("frm_typ_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtStud.Dispose()
            daStud.Dispose()
            con.Close()
        End Try

        Return comboData

    End Function

    'Added by Saravanan Thangaraj on 14-Aug-2015 - To Get Patient SSN/TIN in the Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbClaimPatient(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim fromRecNo, toRecNo As Integer
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper

        If context("matchStr").ToString <> "" Then
            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" (pnv.fid_ssn like '{0}' OR pnv.member_id like '{0}')", matchStr)
            Else
                EnterKeyCond = String.Format(" (pnv.fid_ssn like '%{0}%' OR pnv.member_id like '%{0}%')", matchStr)
            End If

            'Old Code 
            'query = " SELECT " & _
            '                     " *" & _
            '            " FROM " & _
            '                    " ( " & _
            '                        " SELECT " & _
            '                                 "  pnv.pty_id	 " & _
            '                                 " , pnv.fid_ssn	                       ssn" & _
            '                                 " , PTY_INFO	                           PtyName	 " & _
            '                                 " , TO_CHAR( pnv.birth_date,'MM-dd-yyyy') birth_date" & _
            '                        " FROM " & _
            '                                 " party_names_view pnv " & _
            '                        " WHERE " & _
            '                            EnterKeyCond & _
            '                                    " AND " & _
            '                                        " EXISTS " & _
            '                                                " (" & _
            '                                                   "SELECT " & _
            '                                                           " 1 " & _
            '                                                   " FROM  " & _
            '                                                           " party_usages pu" & _
            '                                                           " , party_types pt " & _
            '                                                   " WHERE" & _
            '                                                           " pu.pty_id = pnv.pty_id " & _
            '                                                           " AND " & _
            '                                                           " pt.pty_typ_id=pu.pty_typ_id " & _
            '                                                           " AND" & _
            '                                                           " pt.pty_typ_code='INS'" & _
            '                                                " )" & _
            '                                  " AND (('" & context("FrmTypCode") & _
            '                                        "'  = 'FLEX'" & _
            '                                  " AND " & _
            '                                        " pty_pkg.pty_is_employee(pty_id) = 'TRUE')" & _
            '                                  " OR " & _
            '                                        " ('" & context("FrmTypCode") & _
            '                                        "'<> 'FLEX'))" & _
            '                                        "" & _
            '            " ORDER BY " & _
            '                        " pnv.fid_ssn,pnv.birth_date DESC) " & _
            '            " WHERE " & _
            '                        " rownum <= 50"

            'Added by Saravanan Thangaraj on 26-May-2016 - To Get  Patient SSN in the Claims Entry Page(Query tuned by Remalin)
            query = " SELECT " &
                             " *" &
                    " FROM " &
                            " ( " &
                                " SELECT " &
                                         "  pnv.pty_id	 " &
                                         " , pnv.fid_ssn	                       ssn" &
                                         " , pnv.member_id                         member_id" &
                                         " , PTY_INFO	                           PtyName	 " &
                                         " , TO_CHAR( pnv.birth_date,'MM-dd-yyyy') birth_date" &
                                         " , (select stu.stu_id from students stu where stu.pty_id = pnv.pty_id)                   stu_id  " &
                                " FROM " &
                                          " party_names_view    pnv " &
                                                  " JOIN party_usages   pu ON (pu.pty_id = pnv.pty_id) " &
                                                  " JOIN party_types    pt ON (pt.pty_typ_id = pu.pty_typ_id) " &
                                          " WHERE " &
                                            EnterKeyCond &
                                            " AND pt.pty_typ_code = 'INS' " &
                                                  " AND " &
                                                      " ( " &
                                                          " ( " &
                                                                  " '" & context("FrmTypCode") & "' = 'FLEX' " &
                                                                  " AND " &
                                                                  " pty_pkg.pty_is_employee(pnv.pty_id) = 'TRUE' " &
                                                          " ) " &
                                                  " OR " &
                                                          " '" & context("FrmTypCode") & "'  <> 'FLEX' " &
                                                      " ) " &
                                          " GROUP BY " &
                                                      " pnv.pty_id " &
                                                      " , pnv.fid_ssn " &
                                                      " , pnv.member_id" &
                                                      " , pnv.pty_info " &
                                                      " , pnv.birth_date " &
                                                      " , pnv.name " &
                                                      " , pnv.first_name " &
                                                "" &
                    " ORDER BY " &
                                " pnv.fid_ssn,pnv.birth_date DESC) " &
                    " WHERE " &
                                " rownum <= 50"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)

                con.Open()
                daStud.Fill(dtStud)


                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtRow("ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("ssn") = dtRow("ssn").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
                    itemData.Attributes("PtyName") = dtRow("PtyName").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("stu_id") = dtRow("stu_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 27-Mar-2015 - To Get Diagnosis code  in the Precerts page
    <WebMethod(EnableSession:=True)>
    Public Function GetDiagnosisForPrecerts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            query = "SELECT " &
                            "   dx_id " &
                            " , dx_code " &
                            " , description " &
                    " FROM " &
                            " diagnosis_codes " &
                    " WHERE " &
                            " dx_code  LIKE '" & match & "' " &
                            " AND " &
                            " icd_type='" & context("IcdType") &
                            "'"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()
            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("dx_code").ToString()
                    itemData.Value = dtRow("dx_id").ToString()
                    itemData.Attributes("dx_code") = dtRow("dx_code").ToString()
                    itemData.Attributes("dx_id") = dtRow("dx_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 27-Mar-2015 - To Get Procedure code  in the Precerts page
    <WebMethod(EnableSession:=True)>
    Public Function GetProccodesForPrecerts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If



        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            query = "SELECT " &
                            "   pc.prc_id" &
                            " , pc.prc_code " &
                            " , pc.description " &
                    " FROM " &
                              " procedure_codes pc " &
                    " WHERE " &
                              " pc.prc_code  LIKE '" & match & "'" &
                              " OR pc.description LIKE '" & match & "'" &
                    " ORDER BY " &
                              "pc.prc_code "


            Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))

            Dim cmd As New OracleCommand(query, con)
            Dim daImmu As New OracleDataAdapter(cmd)
            Dim dtImmu As New DataTable()

            Try
                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest
                daImmu.Fill(dtImmu)

                If endOffset > dtImmu.Rows.Count Then
                    endOffset = dtImmu.Rows.Count
                End If

                If endOffset = dtImmu.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If
                For DataItem As Integer = itemOffset To endOffset - 1

                    Dim rcbItemData As New RadComboBoxItemData()


                    rcbItemData.Text = dtImmu.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Value = dtImmu.Rows(DataItem)("prc_code").ToString()
                    rcbItemData.Attributes.Add("prc_id", dtImmu.Rows(DataItem)("prc_id").ToString())
                    rcbItemData.Attributes.Add("prc_code", dtImmu.Rows(DataItem)("prc_code").ToString())
                    rcbItemData.Attributes.Add("description", dtImmu.Rows(DataItem)("description").ToString())
                    result.Add(rcbItemData)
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
                dtImmu.Dispose()
                daImmu.Dispose()
                con.Close()
            End Try
        End If
        Return comboData

    End Function

    'Added by Saravanan Thangaraj on 17-Jul-2015 - To Get Patient SSN/TIN in the Pre-Certs Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbPatientSSNForPrecerts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" ( pty.fid_ssn like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                                    "  pty.pty_id	 " &
                                    " , pty.fid_ssn	                                        ssn" &
                                    " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	    PtyName	 " &
                                    " , TO_CHAR( pty.birth_date,'MM-DD-RRRR')               Birth_date" &
                                    ", pty.gender " &
                    " FROM " &
                                        " parties pty" &
                    " WHERE " &
                                         EnterKeyCond &
                                        " ORDER BY " &
                                        "pty.fid_ssn, pty.birth_date "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtRow As New DataTable()

            Try


                con.Open()
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest

                daStud.Fill(dtRow)

                If endOffset > dtRow.Rows.Count Then
                    endOffset = dtRow.Rows.Count
                End If

                If endOffset = dtRow.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If


                For DataItem As Integer = itemOffset To endOffset - 1
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow.Rows(DataItem)("ssn").ToString()
                    itemData.Value = dtRow.Rows(DataItem)("pty_id").ToString()
                    itemData.Attributes("ssn") = dtRow.Rows(DataItem)("ssn").ToString()
                    itemData.Attributes("PtyName") = dtRow.Rows(DataItem)("PtyName").ToString()
                    itemData.Attributes("birth_date") = dtRow.Rows(DataItem)("Birth_date").ToString()
                    itemData.Attributes("gender") = dtRow.Rows(DataItem)("gender").ToString()
                    itemData.Attributes("pty_id") = dtRow.Rows(DataItem)("pty_id").ToString()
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
                dtRow.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 07-Jul-2015 - To Get Hospital SSN/TIN in the Pre-Certs Page
    'Changed by Santhi on 15-Dec-2016 - Remove the Join Parties Condition from the Query.
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbHospitialSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = " SELECT " &
                                "   pav.pty_id " &
                                " , pav.pty_name " &
                                " , pav.fid_ssn " &
                                " , pav.address " &
                                " , pav.effective_date " &
                                " , pav.termination_date " &
                                " , pav.address_type " &
                                " , SUBSTR(pty_pkg.get_pty_name(pav.pty_id), 1, 30)	ptyName " &
                    " FROM  " &
                                " party_address_view    pav " &
                                " JOIN party_usages     pu ON (pav.pty_id = pu.pty_id ) " &
                                " JOIN party_types      pt ON (pu.pty_typ_id = pt.pty_typ_id )" &
                    " WHERE " &
                                " pt.pty_typ_code = 'PRO' " &
                                " AND pav.fid_ssn LIKE  '" & matchStr &
                    "' ORDER BY " &
                                " pav.name, pav.first_name "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                    itemData.Attributes("ptyName") = dtRow("ptyName").ToString()
                    itemData.Attributes("address") = dtRow("address").ToString()
                    If dtRow("effective_date").ToString <> "" Then
                        itemData.Attributes("effective_date") = Format(dtRow("effective_date"), "MM-dd-yyyy")
                    Else
                        itemData.Attributes("effective_date") = ""
                    End If
                    If dtRow("termination_date").ToString <> "" Then
                        itemData.Attributes("termination_date") = Format(dtRow("termination_date"), "MM-dd-yyyy")
                    Else
                        itemData.Attributes("termination_date") = ""
                    End If
                    itemData.Attributes("address_type") = dtRow("address_type").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 26-Jun-2015 - To Get Accumulator in the HDHP Accumulators Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbPSLAndLifeMax(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String


        If context("GrpID") <> "" Then


            query = " SELECT " &
                                "   acc.acc_id " &
                                " , acc.acc_code " &
                                " , acc.description " &
                    " FROM  " &
                              " accumulators acc " &
                    " WHERE " &
                              " EXISTS " &
                                       " (" &
                                            " SELECT " &
                                                    " 1 " &
                                            " FROM  " &
                                                "   accumulators            ac" &
                                                " , accumulator_types       att" &
                                                " , plan_accumulators       pa" &
                                                " , accum_accrual_types     aat" &
                                                " , plan_claim_info         pci" &
                                                " , plans                   p" &
                                                " , plan_types              pt" &
                                        "   WHERE  " &
                                                 " ac.acc_id = acc.acc_id " &
                                                 " AND ac.acc_typ_id = att.acc_typ_id " &
                                                 " AND att.acc_typ_code = " & context("AccTypCode") &
                                                 " AND pa.acc_id = ac.acc_id " &
                                                 " AND aat.accr_typ_id = pa.accr_typ_id " &
                                                 " AND aat.accr_typ_code  " & context("AccrTypCode") &
                                                 " AND pci.pln_clm_info_id = pa.pln_clm_info_id " &
                                                 " AND p.pln_id = pci.pln_id " &
                                                 " AND p.grp_id =  " & context("GrpID") &
                                                 " AND pt.pln_typ_id = p.pln_typ_id " &
                                                 " AND pt.pln_typ_code = 'MEDICAL' " &
                                        ") ORDER BY acc.acc_code ASC"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("acc_code").ToString()
                    itemData.Value = dtRow("acc_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("acc_code") = dtRow("acc_code").ToString()
                    itemData.Attributes("acc_id") = dtRow("acc_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 29-Jun-2015 - To Get Accumulator in the HDHP Accumulators Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbDedAndOoP(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If context("GrpID") <> "" Then



            query = " SELECT " &
                                "   acc.acc_id" &
                                " , acc.acc_code" &
                                " , acc.description" &
                    " FROM  " &
                                " accumulators  acc " &
                     "WHERE " &
                                " EXISTS (" &
                                            " SELECT " &
                                                     " 1 " &
                                            " FROM  " &
                                                     "   accumulators        ac " &
                                                     " , accumulator_types   att " &
                                                     " , plan_accumulators   pa " &
                                                     " , plan_claim_info     pci " &
                                                     " , plans               p " &
                                                     " , plan_types          pt " &
                                        "   WHERE  " &
                                                     " ac.acc_id = acc.acc_id " &
                                                     " AND ac.acc_typ_id = att.acc_typ_id " &
                                                     " AND att.acc_typ_code = " & context("AccTypCode") &
                                                     " AND pa.acc_id = ac.acc_id " &
                                                     " AND pci.pln_clm_info_id = pa.pln_clm_info_id " &
                                                     " AND p.pln_id = pci.pln_id " &
                                                     " AND p.grp_id =  " & context("GrpID") &
                                                     " AND pt.pln_typ_id = p.pln_typ_id " &
                                                     " AND pt.pln_typ_code = 'MEDICAL' " &
                                        ") ORDER BY acc.acc_code ASC"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("acc_code").ToString()
                    itemData.Value = dtRow("acc_id").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("acc_code") = dtRow("acc_code").ToString()
                    itemData.Attributes("acc_id") = dtRow("acc_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetPartyList(ByVal pageIndex As String, ByVal hfPartyType As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Party)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim PartyList As New System.Collections.Generic.List(Of Party)
        Dim l_Party As New Party
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        If HttpContext.Current.Session("username") Is Nothing Then
            l_Party = New Party
            l_Party.ErrMsg = "Session Expired"
            PartyList.Add(l_Party)
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " SSN, DOB", sortExpression)
        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49
        If filterExpression <> "" Then
            Try
                query = " SELECT " &
                                 " * " &
                        " FROM " &
                                " ( " &
                                    " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                            " SELECT " &
                                                        "   pty.name	                                        LastName " &
                                                        " , pty.first_name	                                    FirstName	 " &
                                                        " , pty.middle_initial	                                middle_initial " &
                                                        " , pty.fid_ssn	                                        SSN " &
                                                        " , pty.member_id	                                    Member_Id" &
                                                        " , pty.npi                                             NPI " &
                                                        " , pty.pty_id	                                        PtyID " &
                                                        " , pty.birth_date                                      DOB " &
                                                        " , pty.gender                                          gender " &
                                                        " , pty.marital_status                                  marital_status " &
                                                        " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30) 	pty_name " &
                                                        " , SUBSTR(pty.name || ', ' || pty.first_name || ': ' ||  " &
                                                        "   DECODE(pty.birth_date, NULL, '', TO_CHAR(pty.birth_date, 'MM-DD-RRRR') || ', ') ||  " &
                                                        "   DECODE(pty.gender, 'M', 'MALE', DECODE(pty.gender, 'F', 'FEMALE', 'UNKNOWN')) " &
                                                        "   , 1, 128)	pty_info " &
                                            " FROM " &
                                                        " party_usages pu" &
                                                        " JOIN parties     pty  ON (pu.pty_id = pty.pty_id ) " &
                                                        " JOIN party_types  pt   ON (pu.pty_typ_id = pt.pty_typ_id )" &
                                            " WHERE " &
                                                    " pt.pty_typ_code =  '" & hfPartyType & "'    " &
                                            " ORDER BY " &
                                                        "pty.fid_ssn,  pty.birth_date " &
                                            " ) q " &
                                    " WHERE " &
                                            " 1 = 1 " & filterExpression.ToUpper &
                                 " ) " &
                         " WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)
                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_Party = New Party
                    l_Party.LastName = drParty("LastName").ToString
                    l_Party.FirstName = drParty("FirstName").ToString
                    l_Party.pty_name = drParty("pty_name").ToString
                    l_Party.middle_initial = drParty("middle_initial").ToString
                    l_Party.SSN = drParty("SSN").ToString
                    l_Party.Member_Id = drParty("Member_Id").ToString
                    l_Party.NPI = drParty("NPI").ToString
                    l_Party.PtyID = drParty("PtyID").ToString
                    l_Party.gender = drParty("gender").ToString
                    l_Party.marital_status = drParty("marital_status").ToString
                    l_Party.pty_info = drParty("pty_info").ToString
                    If drParty("DOB").ToString <> "" Then
                        l_Party.DOB = Format(drParty("DOB"), "MM-dd-yyyy")
                    End If
                    l_Party.RowCount = drParty("rows_count")
                    l_Party.ErrMsg = "SUCCESS"
                    PartyList.Add(l_Party)
                Next
            Catch ex As Exception
                l_Party = New Party
                l_Party.ErrMsg = ex.Message.ToString
                PartyList.Add(l_Party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return PartyList
    End Function

    ''Ádded by Anupriya for viewing Provider journal
    <WebMethod(EnableSession:=True)>
    Public Function GetProviderJournal(ByVal ptyid As Integer) As Generic.List(Of ProviderJournal)

        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New Data.DataSet()
        Dim Providerlist As New Generic.List(Of ProviderJournal)()
        Dim projournal As New ProviderJournal

        Try
            Dim query As String = String.Format(" SELECT " &
                                                         "   DECODE(pjv.jn_operation ,'INS','ADD','UPD','MOD') JN_OPERATION" &
                                                         " , pjv.pty_id                      PTY_ID" &
                                                         " , pjv.fid_ssn                     FID_SSN " &
                                                         " , pjv.name                        NAME" &
                                                         " , pjv.middle_initial              MIDDLE_INITIAL" &
                                                         " , pjv.first_name                  FIRST_NAME" &
                                                         " , TO_CHAR(pjv.jn_datetime,'MM-DD-YYYY HH24:MI:SS AM')    JN_DATETIME " &
                                                         " , pjv.jn_oracle_user               JN_ORACLE_USER " &
                                            " FROM " &
                                                     "  parties_journal_view pjv " &
                                            " WHERE " &
                                                     " pjv.pty_id = {0} ", ptyid)

            cmdParty = New OracleCommand(query, conParty)
            conParty.Open()
            daParty = New OracleDataAdapter(cmdParty)
            daParty.Fill(dsParty)

            For Each dr As DataRow In dsParty.Tables(0).Rows
                projournal = New ProviderJournal
                projournal.JN_OPERATION = dr.Item("JN_OPERATION").ToString
                projournal.PTY_ID = dr.Item("PTY_ID").ToString
                projournal.FID_SSN = dr.Item("FID_SSN").ToString
                projournal.NAME = dr.Item("NAME").ToString
                projournal.MIDDLE_INITIAL = dr.Item("MIDDLE_INITIAL").ToString
                projournal.FIRST_NAME = dr.Item("FIRST_NAME").ToString
                projournal.JN_DATETIME = dr.Item("JN_DATETIME").ToString
                projournal.JN_ORACLE_USER = dr.Item("JN_ORACLE_USER").ToString
                projournal.ErrMsg = "SUCCESS"
                Providerlist.Add(projournal)
            Next

        Catch ex As Exception
            projournal = New ProviderJournal
            projournal.ErrMsg = ex.Message.ToString
            Providerlist.Add(projournal)
        Finally
            cmdParty.Dispose()
            conParty.Close()
        End Try

        Return Providerlist

    End Function

    ''Added by Anupriya for viewing Address Journal
    <WebMethod(EnableSession:=True)>
    Public Function GetAddressJournal(ByVal ptyid As Integer) As Generic.List(Of AddressJournal)

        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New Data.DataSet()
        Dim Addresslist As New Generic.List(Of AddressJournal)()
        Dim addjournal As New AddressJournal

        Try
            Dim query As String = String.Format(" SELECT " &
                                                       " DECODE(ajv.jn_operation ,'INS','ADD','UPD','MOD') JN_OPERATION " &
                                                       " ,ajv.pty_id   PTY_ID" &
                                                       " ,at.add_type_code  ADD_TYPE_CODE" &
                                                       " ,ajv.address_1   ADDRESS_1" &
                                                       " ,ajv.address_2   ADDRESS_2" &
                                                       " ,ajv.city         CITY " &
                                                       " ,ajv.state        STATE" &
                                                       " ,ajv.active_flag  active_flag" &
                                                       " ,TO_CHAR(ajv.effective_date,'MM-DD-YYYY')   EFFECTIVE_DATE" &
                                                       " ,TO_CHAR(ajv.termination_date,'MM-DD-YYYY') TERMINATION_DATE" &
                                                       " ,TO_CHAR(ajv.jn_datetime,'MM-DD-YYYY HH24:MI:SS AM') JN_DATETIME" &
                                                      "  ,ajv.jn_oracle_user   JN_ORACLE_USER" &
                                                " FROM " &
                                                        " address_journal_view ajv" &
                                                        " JOIN address_types  at ON (at.add_type_id=ajv.add_type_id)" &
                                                " WHERE " &
                                                     " ajv.pty_id = {0} ", ptyid)

            cmdParty = New OracleCommand(query, conParty)
            conParty.Open()
            daParty = New OracleDataAdapter(cmdParty)
            daParty.Fill(dsParty)

            For Each dr As DataRow In dsParty.Tables(0).Rows
                addjournal = New AddressJournal
                addjournal.JN_OPERATION = dr.Item("JN_OPERATION").ToString
                addjournal.PTY_ID = dr.Item("PTY_ID").ToString
                addjournal.ADD_TYPE_CODE = dr.Item("ADD_TYPE_CODE").ToString
                addjournal.ADDRESS_1 = dr.Item("ADDRESS_1").ToString
                addjournal.ADDRESS_2 = dr.Item("ADDRESS_2").ToString
                addjournal.CITY = dr.Item("CITY").ToString
                addjournal.STATE = dr.Item("STATE").ToString
                addjournal.ACTIVE_FLAG = dr.Item("ACTIVE_FLAG").ToString
                addjournal.EFFECTIVE_DATE = dr.Item("EFFECTIVE_DATE").ToString
                addjournal.TERMINATION_DATE = dr.Item("TERMINATION_DATE").ToString
                addjournal.JN_DATETIME = dr.Item("JN_DATETIME").ToString
                addjournal.JN_ORACLE_USER = dr.Item("JN_ORACLE_USER").ToString
                addjournal.ErrMsg = "SUCCESS"
                Addresslist.Add(addjournal)
            Next

        Catch ex As Exception
            addjournal = New AddressJournal
            addjournal.ErrMsg = ex.Message.ToString
            Addresslist.Add(addjournal)
        Finally
            cmdParty.Dispose()
            conParty.Close()
        End Try

        Return Addresslist

    End Function

    ''Added by Anupriya for viewing Network Journal
    <WebMethod(EnableSession:=True)>
    Public Function GetNetworkJournal(ByVal ptyid As Integer) As Generic.List(Of NetworkJournal)

        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New Data.DataSet()
        Dim Networklist As New Generic.List(Of NetworkJournal)()
        Dim netjournal As New NetworkJournal

        Try
            Dim query As String = String.Format(" SELECT " &
                                                       "   DECODE(pnjv.jn_operation ,'INS','ADD','UPD','MOD') JN_OPERATION " &
                                                       " , p.pty_id   PTY_ID" &
                                                       " , p.pty_num     PTY_ID_NETWORK" &
                                                       " , TO_CHAR(pnjv.effective_date,'MM-DD-YYYY')   EFFECTIVE_DATE" &
                                                       " , TO_CHAR(pnjv.termination_date,'MM-DD-YYYY') TERMINATION_DATE" &
                                                       " , TO_CHAR(pnjv.jn_datetime,'MM-DD-YYYY HH24:MI:SS AM') JN_DATETIME" &
                                                      "  , pnjv.jn_oracle_user   JN_ORACLE_USER" &
                                                " FROM " &
                                                        " provider_networks_journal_view pnjv" &
                                                        " JOIN parties p ON (p.pty_id=pnjv.pty_id_network)" &
                                                " WHERE " &
                                                        "pnjv. pty_id_provider = {0} ", ptyid)

            cmdParty = New OracleCommand(query, conParty)
            conParty.Open()
            daParty = New OracleDataAdapter(cmdParty)
            daParty.Fill(dsParty)

            For Each dr As DataRow In dsParty.Tables(0).Rows
                netjournal = New NetworkJournal
                netjournal.JN_OPERATION = dr.Item("JN_OPERATION").ToString
                netjournal.PTY_ID = dr.Item("PTY_ID").ToString
                netjournal.PTY_ID_NETWORK = dr.Item("PTY_ID_NETWORK").ToString
                netjournal.EFFECTIVE_DATE = dr.Item("EFFECTIVE_DATE").ToString
                netjournal.TERMINATION_DATE = dr.Item("TERMINATION_DATE").ToString
                netjournal.JN_DATETIME = dr.Item("JN_DATETIME").ToString
                netjournal.JN_ORACLE_USER = dr.Item("JN_ORACLE_USER").ToString
                netjournal.ErrMsg = "SUCCESS"
                Networklist.Add(netjournal)
            Next


        Catch ex As Exception
            netjournal = New NetworkJournal
            netjournal.ErrMsg = ex.Message.ToString
            Networklist.Add(netjournal)
        Finally
            cmdParty.Dispose()
            conParty.Close()
        End Try

        Return Networklist

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetIRSList(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of IRSPayee)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daIRSPayee As New OracleDataAdapter
        Dim dsIRSPayee As New DataSet()
        Dim IRSList As New System.Collections.Generic.List(Of IRSPayee)
        Dim l_IRSPayee As New IRSPayee
        Dim query As String = String.Empty


        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "PAYEE_TIN", sortExpression)


        If filterExpression <> "" Then


            Try

                query = " SELECT * FROM ( " &
                                              " SELECT " &
                                                      " q.* " &
                                                      " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                      " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                              " FROM " &
                                                   " ( " &
                                                         " SELECT " &
                                                                 " irs.IRS_PAYEE_ID         IRS_PAYEE_ID " &
                                                                 " ,irs.payee_tin           payee_tin " &
                                                                 " ,irs.first_payee_name    first_payee_name" &
                                                                 " ,irs.second_payee_name   second_payee_name " &
                                                                 " ,irs.irs_year            irs_year" &
                                                         " FROM " &
                                                                 " irs_payees irs" &
                                                         " WHERE " &
                                                                  " irs.irs_year = 0 " &
                                                          " ORDER BY " &
                                                                   " payee_tin " &
                                                    " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                          " ) "


                cmdParty = New OracleCommand(query, conParty)
                daIRSPayee.SelectCommand = cmdParty
                daIRSPayee.Fill(dsIRSPayee)
                For Each drParty As DataRow In dsIRSPayee.Tables(0).Rows
                    l_IRSPayee = New IRSPayee
                    l_IRSPayee.payee_tin = drParty("payee_tin").ToString
                    l_IRSPayee.first_payee_name = drParty("first_payee_name").ToString
                    l_IRSPayee.second_payee_name = drParty("second_payee_name").ToString
                    l_IRSPayee.irs_year = drParty("irs_year").ToString
                    l_IRSPayee.IRS_PAYEE_ID = drParty("IRS_PAYEE_ID").ToString
                    l_IRSPayee.RowCount = drParty("rows_count")
                    l_IRSPayee.ErrMsg = "SUCCESS"
                    IRSList.Add(l_IRSPayee)
                Next
            Catch ex As Exception
                l_IRSPayee = New IRSPayee
                l_IRSPayee.ErrMsg = ex.Message.ToString
                IRSList.Add(l_IRSPayee)
            Finally
                dsIRSPayee.Clear()
                dsIRSPayee.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return IRSList
    End Function

    'Changed the FIRST_NAME Column for null value condition by M.Ushanandhini on 09-Nov-2017
    <WebMethod(EnableSession:=True)>
    Public Function GetAssignedProviderList(ByVal hfpayeessn As String) As Generic.List(Of AssignedProvider)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daPayee As New OracleDataAdapter
        Dim dsPayee As New DataSet()
        Dim PayeeList As New System.Collections.Generic.List(Of AssignedProvider)
        Dim l_Payee As New AssignedProvider
        Dim query As String = String.Empty

        Try

            query = " SELECT " &
                                    " p.name          NAME " &
                                    " ,p.fid_ssn      FID_SSN " &
                                    " ,p.first_name   FIRST_NAME " &
                                    " ,p.pty_id       PTY_ID " &
                     " FROM " &
                                   " parties p" &
                     " WHERE " &
                                   " p.fid_ssn = '" & hfpayeessn & "' " &
                                   " and NOT EXISTS " &
                                   " ( " &
                                             " SELECT " &
                                                    " 1 " &
                                             " FROM  " &
                                                    " irs_payee_providers ipp " &
                                             " WHERE " &
                                                    " ipp.pty_id = p.pty_id " &
                                      " ) " &
                    " ORDER BY " &
                                    " p.name,p.first_name"

            cmdParty = New OracleCommand(query, conParty)
            daPayee.SelectCommand = cmdParty
            daPayee.Fill(dsPayee)
            For Each drParty As DataRow In dsPayee.Tables(0).Rows
                l_Payee = New AssignedProvider
                l_Payee.FID_SSN = drParty("FID_SSN").ToString
                l_Payee.NAME = drParty("NAME").ToString
                l_Payee.FIRST_NAME = IIf(drParty("FIRST_NAME").ToString <> "", drParty("FIRST_NAME").ToString, " ")
                l_Payee.PTY_ID = drParty("PTY_ID").ToString
                l_Payee.ErrMsg = "SUCCESS"
                PayeeList.Add(l_Payee)
            Next

            'If PayeeList.Count = 0 Then
            '    l_Payee = New AssignedProvider()
            '    l_Payee.ErrMsg = "NO RECORD"
            '    PayeeList.Add(l_Payee)
            'End If
        Catch ex As Exception
            l_Payee = New AssignedProvider
            l_Payee.ErrMsg = ex.Message.ToString
            PayeeList.Add(l_Payee)
        Finally
            dsPayee.Clear()
            daPayee.Dispose()
            cmdParty.Dispose()
            conParty.Close()
        End Try

        Return PayeeList
    End Function

    ''UnAdjustedClaims 
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimsAdjustment(ByVal hfformtypid As String, ByVal claim_ref As String) As System.Collections.Generic.IList(Of UnAdjustedClaims)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim ClaimsAdjustList As New System.Collections.Generic.List(Of UnAdjustedClaims)
        Dim ClmHdr As New UnAdjustedClaims
        Dim query As String = String.Empty


        If claim_ref <> "" Then

            Try

                query = " SELECT " &
                                                                                        " ch.clm_hdr_id           ClmHdrId " &
                                                                                        " ,ch.frm_typ_id          FrmTypId" &
                                                                                        " ,ch.claim_ref           ClaimRef " &
                                                                                        " ,substr ( pat_pty.fid_ssn, 1, 12 )        PatientSSN " &
                                                                                        " ,substr ( pat_pty.member_id, 1, 12 )        PatientMemberId " &
                                                                                        " ,ch.patient_pty_id      PatientPtyId " &
                                                                                        " ,ch.received_date       ReceivedDate " &
                                                                                        " ,substr ( pro_pty.fid_ssn, 1, 12 )         ProviderSSN " &
                                                                                        " ,pty_pkg.get_pty_name(ch.patient_pty_id)   PatientLastName " &
                                                                                        " ,pty_pkg.get_pty_name(ch.provider_pty_id)   ProviderLastName " &
                                                                           " FROM " &
                                                                                         " claim_hdrs  ch " &
                                                                                         " JOIN parties pat_pty  ON (pat_pty.pty_id = ch.patient_pty_id) " &
                                                                                         " JOIN parties pro_pty  ON (pro_pty.pty_id = ch.provider_pty_id) " &
                                                                           " WHERE " &
                                                                                          " ch.frm_typ_id = " & hfformtypid & " AND ch.claim_ref = " & claim_ref &
                                                                                          " AND reversal_clm_hdr_id IS NULL" &
                                                                                          " AND adj_clm_hdr_id IS NULL" &
                                                                                          " AND clm_sta_id in (SELECT clm_sta_id FROM claim_status WHERE clm_sta_code IN ('PAY', 'PAID'))" &
                                                                                          " AND NOT EXISTS ( " &
                                                                                          " SELECT NULL FROM claim_hdrs ch_rev WHERE ch_rev.reversal_clm_hdr_id = ch.clm_hdr_id  " &
                                                                                          " ) " &
                                                                                          " AND reject_status_change_flag = 'N' " &
                                                                                          " AND complete_flag='Y'" &
                                                                                          " AND process_method='A'" &
                                                                                          " AND NOT EXISTS " &
                                                                                          " ( " &
                                                                                          " SELECT 1 " &
                                                                                          " FROM cc_claim_payments " &
                                                                                          " WHERE clm_hdr_id=ch.clm_hdr_id " &
                                                                                          " AND status IN('NEW','PAID')" &
                                                                                          " ) " &
                                                                          " ORDER BY " &
                                                                                            " ClaimRef "





                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)
                For Each drClmHdr As DataRow In dsParty.Tables(0).Rows
                    ClmHdr = New UnAdjustedClaims
                    ClmHdr.ClmHdrId = drClmHdr("ClmHdrId").ToString
                    ClmHdr.FrmTypId = drClmHdr("FrmTypId").ToString
                    ClmHdr.PatientLastName = drClmHdr("PatientLastName").ToString
                    ClmHdr.ProviderLastName = drClmHdr("ProviderLastName").ToString
                    ClmHdr.ProviderSSN = drClmHdr("ProviderSSN").ToString
                    ClmHdr.PatientSSN = drClmHdr("PatientSSN").ToString
                    ClmHdr.PatientMemberId = drClmHdr("PatientMemberId").ToString
                    If drClmHdr("ReceivedDate").ToString <> "" Then
                        ClmHdr.ReceivedDate = Format(drClmHdr("ReceivedDate"), "MM-dd-yyyy")
                    End If
                    ClmHdr.ClaimRef = drClmHdr("ClaimRef").ToString
                    ClmHdr.ErrMsg = "SUCCESS"
                    ClaimsAdjustList.Add(ClmHdr)
                Next
            Catch ex As Exception
                ClmHdr = New UnAdjustedClaims
                ClmHdr.ErrMsg = ex.Message.ToString
                ClaimsAdjustList.Add(ClmHdr)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return ClaimsAdjustList
    End Function

    'Added by Saravanan Thangaraj on 19-Jun-2015 - To Get SSN in the Post term Claims Page
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim GrpCondition As String
        Dim EnterKeyCond As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("GrpID") <> "" Then
            GrpCondition = "AND gi.grp_id = " & context("GrpID") & " AND pty_pkg.pty_is_employee (gi.pty_id) = 'TRUE' "
        Else
            GrpCondition = " AND pty_pkg.pty_is_employee (gi.pty_id) = 'TRUE' "
        End If

        matchStr = context("matchStr").ToString.ToUpper

        If context("matchStr").ToString <> "" Then

            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" (  p.fid_ssn LIKE '{0}' OR p.member_id LIKE '{0}')", matchStr)
            Else
                EnterKeyCond = String.Format(" (  p.fid_ssn LIKE '%{0}%' OR p.member_id LIKE '%{0}%')", matchStr)
            End If

            query = " SELECT " &
                                                "  p.pty_num " &
                                                " , p.fid_ssn " &
                                                " , p.first_name " &
                                                " , p.name	  " &
                                                " , p.pty_id  " &
                                                " , p.name || decode(p.first_name,null, '  ', ',  ') || p.first_name    FullName" &
                                                " , p.member_id " &
                                    " FROM " &
                                                " parties  p " &
                                    " WHERE " &
                                                " EXISTS ( " &
                                                            " SELECT " &
                                                                    " 1 " &
                                                             " FROM " &
                                                                    " group_insured gi " &
                                                             " WHERE " &
                                                                    " gi.pty_id = p.pty_id " &
                                                                    " " & GrpCondition & " " &
                                                       " ) " &
                                                       " AND " &
                                                           EnterKeyCond &
                                    " ORDER BY " &
                                                " pty_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("pty_num") = dtRow("pty_num").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("FullName") = dtRow("FullName").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 22-Jun-2015 - To Get party List in the Post term Claims Page
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimsPartySearch(ByVal sortExpression As String, ByVal filterExpression As String, ByVal grp_id As String) As System.Collections.Generic.IList(Of PartySearch)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of PartySearch)
        Dim l_party As New PartySearch
        Dim query As String = String.Empty
        Dim GrpCondition As String
        If grp_id <> "" Then
            GrpCondition = "AND gi.grp_id = " & grp_id & " AND pty_pkg.pty_is_employee (gi.pty_id) = 'TRUE' "
        Else
            GrpCondition = " AND pty_pkg.pty_is_employee (gi.pty_id) = 'TRUE' "
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "pty_num", sortExpression)
        If (filterExpression <> "" Or GrpCondition <> "") Then
            Try
                query = " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                                    "  p.pty_num " &
                                                    " , p.fid_ssn " &
                                                    " , p.first_name " &
                                                    " , p.name	  " &
                                                    " , p.pty_id  " &
                                                    " , p.name || decode(p.first_name,null, '  ', ',  ') || p.first_name    FullName" &
                                                    " , p.member_id " &
                                        " FROM " &
                                                    " parties  p " &
                                        " WHERE " &
                                                    " EXISTS ( " &
                                                                " SELECT " &
                                                                        " 1 " &
                                                                 " FROM " &
                                                                        " group_insured gi " &
                                                                 " WHERE " &
                                                                        " gi.pty_id = p.pty_id " &
                                                                        " " & GrpCondition & " " &
                                                           " ) " &
                                        " ORDER BY " &
                                                    " pty_num " &
                                    " )  q WHERE  1 = 1 " & filterExpression.ToUpper

                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)

                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_party = New PartySearch
                    l_party.pty_num = drParty("pty_num").ToString
                    l_party.fid_ssn = drParty("fid_ssn").ToString
                    l_party.first_name = drParty("first_name").ToString
                    l_party.name = drParty("name").ToString
                    l_party.pty_id = drParty("pty_id").ToString
                    l_party.FullName = drParty("FullName").ToString
                    l_party.member_id = drParty("member_id").ToString
                    l_party.ErrMsg = "SUCCESS"
                    partyList.Add(l_party)
                Next
            Catch ex As Exception
                l_party = New PartySearch
                l_party.ErrMsg = ex.Message.ToString
                partyList.Add(l_party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return partyList
    End Function

    '' Added by malathy- 23-May-2016 or Accumulator bucket 
    <WebMethod(EnableSession:=True)>
    Public Function GetSSN(ByVal sortExpression As String, ByVal filterExpression As String, ByVal grp_id As String) As System.Collections.Generic.IList(Of PartySearch)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of PartySearch)
        Dim l_party As New PartySearch
        Dim query As String = String.Empty
        If grp_id = "" Then
            grp_id = "null"
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " name, first_name ", sortExpression)
        If (filterExpression <> "" Or grp_id <> "") Then
            Try
                query = " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                                " p.fid_ssn " &
                                                " , p.member_id " &
                                                " , p.first_name " &
                                                " , p.name	  " &
                                                " , p.pty_id  " &
                                                " , SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 128)    FullName" &
                                    " FROM " &
                                                " parties  p " &
                                    " WHERE " &
                                                " pty_pkg.pty_is_employee(pty_id)='TRUE' " &
                                                " AND p.pty_id IN" &
                                                                    "( " &
                                                                        " SELECT " &
                                                                            " distinct pty_id " &
                                                                        " FROM " &
                                                                            " group_insured where grp_id = nvl(" & grp_id & ", grp_id ) " &
                                                                    " ) " &
                                    " ORDER BY " &
                                                " p.name, p.first_name " &
                                    " )  q WHERE  1 = 1 " & filterExpression.ToUpper

                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)

                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_party = New PartySearch
                    l_party.fid_ssn = drParty("fid_ssn").ToString
                    l_party.member_id = drParty("member_id").ToString
                    l_party.first_name = drParty("first_name").ToString
                    l_party.name = drParty("name").ToString
                    l_party.pty_id = drParty("pty_id").ToString
                    l_party.FullName = drParty("FullName").ToString
                    l_party.ErrMsg = "SUCCESS"
                    partyList.Add(l_party)
                Next
            Catch ex As Exception
                l_party = New PartySearch
                l_party.ErrMsg = ex.Message.ToString
                partyList.Add(l_party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return partyList
    End Function



    'Added by Saravanan Thangaraj on 14-May-2015 - To Get Reporting Location ID in the Group ACA Info
    <WebMethod(EnableSession:=True)>
    Public Function GetRepLoc(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"



        EnterKeyCond = String.Format(" ( g.grp_num like '{0}' OR g.name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                            "   rl.rep_loc_id " &
                            " , rl.rep_loc_code " &
                            " , g.grp_num " &
                            " , g.grp_id " &
                            " , g.name " &
                    " FROM " &
                            " reporting_locations rl " &
                            " JOIN groups         g     ON (g.grp_id = rl.grp_id)" &
                    " WHERE " &
                            " rl.grp_id =" & context("GrpID") &
                    " ORDER BY " &
                            " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("rep_loc_code").ToString()

                    itemData.Value = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("rep_loc_id") = dtRow("rep_loc_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("rep_loc_code") = dtRow("rep_loc_code").ToString()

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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 16-Apr-2015 - To Get Insured Person in the Network Fee Setup page
    'Added DataText and DataValue Field by Freeda.S.N on 12-May-2017
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbInsuredPersonssn(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim EnterKeyCond As String = ""
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then

            matchStr = context("matchStr").ToString.ToUpper

            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" ( pty.fid_ssn LIKE '{0}' OR pty.member_id LIKE '{0}')", matchStr)
            Else
                EnterKeyCond = String.Format(" ( pty.fid_ssn LIKE '%{0}%' OR pty.member_id LIKE '%{0}%')", matchStr)
            End If

            query = " SELECT " &
                            "   pty.pty_id" &
                            " , pty.fid_ssn" &
                            " , pty.member_id " &
                            " , TO_CHAR( pty.birth_date,'MM-DD-RRRR')                           birth_date" &
                            " , pty.gender" &
                            " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	                pty_name" &
                   " FROM " &
                            " parties	pty" &
                   " WHERE " &
                            " EXISTS (  " &
                                        " SELECT" &
                                                " 1 " &
                                        " FROM " &
                                                " plan_participants	pp" &
                                                " JOIN plans 		pl	on ( pp.pln_id = pl.pln_id )  " &
                                        " WHERE " &
                                                " pp.pty_id = pty.pty_id AND pl.grp_id = " & context("GrpID") &
                                    " ) " &
                             " AND " &
                                EnterKeyCond &
                  " ORDER BY " &
                             " pty.fid_ssn,pty.birth_date"


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 22-Mar-2015 - To Get Accident Person  in the Accidents page
    ' Added by Mohanapriya on 13-Nov-2017 - To add sortExpression in the Accidents Page
    <WebMethod(EnableSession:=True)>
    Public Function GetAccidentList(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Accidents)
        Dim conAccidents As New OracleConnection
        conAccidents.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdAccidents As New OracleCommand
        Dim daAccidents As New OracleDataAdapter
        Dim dsAccidents As New DataSet()
        Dim FindList As New System.Collections.Generic.List(Of Accidents)
        Dim l_Accidents As New Accidents
        Dim query As String = String.Empty
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " fid_ssn, acdt_date", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT " &
                                 " * " &
                        " FROM " &
                                " (" &
                                    " SELECT " &
                                             " q.* " &
                                             " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                    " FROM " &
                                        " ( " &
                                            " SELECT " &
                                                     " p.fid_ssn " &
                                                     " , p.member_id                                     member_id    " &
                                                     " , p.first_name                                   First_Name  " &
                                                     " , p.name " &
                                                     " , ac.acdt_date " &
                                                     " , ac.acdt_code " &
                                                     " , ac.description " &
                                                     " , p.pty_id " &
                                                     " , substr(pty_pkg.get_pty_name(p.pty_id), 1, 80)  PtyName " &
                                            " FROM " &
                                                     " parties p " &
                                                     " JOIN accidents ac ON (p.pty_id = ac.pty_id)  " &
                                            " ORDER BY " &
                                                     " p.fid_ssn, ac.acdt_date DESC" &
                                        " ) q " &
                        " WHERE " &
                                " 1 = 1  " & filterExpression.ToUpper &
                                " AND " &
                                " rownum <= 50)"



                cmdAccidents = New OracleCommand(query, conAccidents)
                daAccidents.SelectCommand = cmdAccidents
                daAccidents.Fill(dsAccidents)

                For Each drAccidents As DataRow In dsAccidents.Tables(0).Rows
                    l_Accidents = New Accidents
                    l_Accidents.name = drAccidents("name").ToString
                    l_Accidents.First_Name = drAccidents("First_Name").ToString
                    l_Accidents.PtyName = drAccidents("PtyName").ToString
                    l_Accidents.fid_ssn = drAccidents("fid_ssn").ToString
                    l_Accidents.member_id = drAccidents("member_id").ToString
                    l_Accidents.acdt_code = drAccidents("acdt_code").ToString
                    l_Accidents.acdt_date = Format(drAccidents("acdt_date"), "MM-dd-yyyy").ToString
                    l_Accidents.description = drAccidents("description").ToString

                    l_Accidents.Pty_ID = drAccidents("Pty_ID").ToString
                    l_Accidents.ErrMsg = "SUCCESS"
                    FindList.Add(l_Accidents)
                Next
            Catch ex As Exception
                l_Accidents = New Accidents
                l_Accidents.ErrMsg = ex.Message.ToString
                FindList.Add(l_Accidents)
            Finally
                dsAccidents.Clear()
                daAccidents.Dispose()
                cmdAccidents.Dispose()
                conAccidents.Close()
            End Try
        End If
        Return FindList
    End Function

    'Added by Saravanan Thangaraj on 02-Apr-2015 - To Get Party Search in the Accidents page
    <WebMethod(EnableSession:=True)>
    Public Function GetAccPartyList(ByVal hfselgrpnum As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of AccParty)
        Dim conAccParty As New OracleConnection
        conAccParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdAccParty As New OracleCommand
        Dim daAccParty As New OracleDataAdapter
        Dim dsAccParty As New DataSet()
        Dim FindAccParty As New System.Collections.Generic.List(Of AccParty)
        Dim l_AccParty As New AccParty
        Dim query As String = String.Empty



        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " fid_ssn, birth_date, gender,pty_name", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT " &
                                 " * " &
                        " FROM ( " &
                                " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                                " pty.pty_id" &
                                                " , pty.fid_ssn" &
                                                " , pty.member_id" &
                                                " , pty.birth_date " &
                                                " , pty.gender" &
                                                " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	pty_name" &
                                        " FROM " &
                                                " parties	pty" &
                                        " WHERE " &
                                                        " EXISTS " &
                                                                " (  " &
                                                                    " SELECT" &
                                                                            " 1 " &
                                                                    " FROM " &
                                                                             " plan_participants	pp " &
                                                                             " JOIN plans 		    pl	on ( pp.pln_id = pl.pln_id ) " &
                                                                    " WHERE  " &
                                                                             "  pp.pty_id = pty.pty_id" &
                                                                             "  AND  pl.grp_id = '" & hfselgrpnum & "' " &
                                                                 " ) " &
                                        ") " &
                                                                        " q" &
                                " )  WHERE  1 = 1 " & filterExpression.ToUpper

                cmdAccParty = New OracleCommand(query, conAccParty)
                daAccParty.SelectCommand = cmdAccParty
                daAccParty.Fill(dsAccParty)

                For Each drAccParty As DataRow In dsAccParty.Tables(0).Rows
                    l_AccParty = New AccParty
                    l_AccParty.name = drAccParty("pty_name").ToString
                    l_AccParty.fid_ssn = drAccParty("fid_ssn").ToString
                    l_AccParty.member_id = drAccParty("member_id").ToString
                    l_AccParty.gender = drAccParty("gender").ToString
                    l_AccParty.birth_date = Format(drAccParty("birth_date"), "MM-dd-yyyy").ToString
                    l_AccParty.pty_id = drAccParty("pty_id").ToString
                    l_AccParty.RowCount = drAccParty("rows_count")
                    l_AccParty.ErrMsg = "SUCCESS"
                    FindAccParty.Add(l_AccParty)
                Next
            Catch ex As Exception
                l_AccParty = New AccParty
                l_AccParty.ErrMsg = ex.Message.ToString
                FindAccParty.Add(l_AccParty)
            Finally
                daAccParty.Dispose()
                cmdAccParty.Dispose()
                conAccParty.Close()
            End Try
        End If
        Return FindAccParty
    End Function

    'Added by Saravanan Thangaraj on 27-Mar-2015 - To Get Party In for ucpartyTypeSearch in the Accidents page and provider
    <WebMethod(EnableSession:=True)>
    Public Function GetProviderList(ByVal hfpro As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Provider)
        Dim conProvider As New OracleConnection
        conProvider.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdProvider As New OracleCommand
        Dim daProvider As New OracleDataAdapter
        Dim dsProvider As New DataSet()
        Dim providerList As New System.Collections.Generic.List(Of Provider)
        Dim l_provider As New Provider
        Dim query As String = String.Empty
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " LastName, FirstName", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT " &
                                 " * " &
                        " FROM ( " &
                                    " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                    " FROM ( " &
                                            " SELECT " &
                                                        "   pty.name	    LastName " &
                                                        " , pty.first_name	FirstName	 " &
                                                        " , pty.fid_ssn	    SSN " &
                                                        " , pty.npi        NPI " &
                                                        " , pty.pty_id	    PtyID " &
                                            " FROM " &
                                                        " party_usages      pu " &
                                                        " JOIN parties      pty ON (pu.pty_id = pty.pty_id) " &
                                                        " JOIN party_types  pt  ON (pu.pty_typ_id = pt.pty_typ_id) " &
                                            " WHERE " &
                                                        " pt.pty_typ_code =  '" & hfpro & "'    " &
                                            " ORDER BY " &
                                                        " SSN, LastName, FirstName " &
                                        " ) " &
                                " q  WHERE  1 = 1 " & filterExpression.ToUpper &
                            " ) "



                cmdProvider = New OracleCommand(query, conProvider)
                daProvider.SelectCommand = cmdProvider
                daProvider.Fill(dsProvider)

                For Each drProvider As DataRow In dsProvider.Tables(0).Rows
                    l_provider = New Provider
                    l_provider.LastName = drProvider("LastName").ToString
                    l_provider.FirstName = drProvider("FirstName").ToString
                    l_provider.SSN = drProvider("SSN").ToString
                    l_provider.NPI = drProvider("NPI").ToString
                    l_provider.PtyID = drProvider("PtyID").ToString
                    l_provider.RowCount = drProvider("rows_count")
                    l_provider.ErrMsg = "SUCCESS"
                    providerList.Add(l_provider)
                Next
            Catch ex As Exception
                l_provider = New Provider
                l_provider.ErrMsg = ex.Message.ToString
                providerList.Add(l_provider)
            Finally
                dsProvider.Clear()
                daProvider.Dispose()
                cmdProvider.Dispose()
                conProvider.Close()
            End Try
        End If
        Return providerList
    End Function

    'Added by Saravanan Thangaraj on 13-Apr-2015 - To Get Provider list in the Network Fee Setup page
    <WebMethod(EnableSession:=True)>
    Public Function GetPlanProviderNetwork(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of PlanProviderNetwork)
        Dim conPlanProviderNetwork As New OracleConnection
        conPlanProviderNetwork.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPlanProviderNetwork As New OracleCommand
        Dim daPlanProviderNetwork As New OracleDataAdapter
        Dim dsPlanProviderNetwork As New DataSet()
        Dim PlanProviderNetworkFindList As New System.Collections.Generic.List(Of PlanProviderNetwork)
        Dim l_PlanProviderNetwork As New PlanProviderNetwork
        Dim query As String = String.Empty



        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "q.grp_num,q.effective_date,q.termination_date,q.pln_typ_code", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT " &
                                    " * " &
                        " FROM " &
                                    " ( " &
                                        " SELECT " &
                                                " q.* " &
                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM " &
                                                " ( " &
                                                    " SELECT " &
                                                                "   g.grp_id                    grp_id" &
                                                                " , g.name			            Name" &
                                                                " , g.grp_num		            Grp_num" &
                                                                " , pt.pln_typ_code             pln_typ_code" &
                                                                " , pft.pln_fnd_typ_code        Plan_find_type_code" &
                                                                " , pft.pln_fnd_id	            pln_fnd_id" &
                                                                " , p.effective_date	        Effective_date" &
                                                                " , p.termination_date	        Termination_date" &
                                                                " , pty.pty_num		            Network   " &
                                                                " , pty.name		            NetworkName" &
                                                                " , pty.pty_id		            pty_id" &
                                                    " FROM " &
                                                                    " plan_provider_networks 	ppn " &
                                                                    " JOIN plans 		        p	 ON (p.pln_id = ppn.pln_id )" &
                                                                    " JOIN plan_types 		    pt	 ON (pt.pln_typ_id = p.pln_typ_id)" &
                                                                    " JOIN groups 		        g 	 ON (g.grp_id = p.grp_id)" &
                                                                    " JOIN plan_funding_types 	pft  ON (pft.pln_fnd_id = p.pln_fnd_id ) " &
                                                                    " JOIN parties 	 	        pty  ON (pty.pty_id =ppn.pty_id)  " &
                                                    " ORDER BY " &
                                                                " Grp_num,Effective_date,Termination_date,pln_typ_code" &
                                                " )" &
                                                "  q " &
                                        " WHERE " &
                                                " 1 = 1 " & filterExpression.ToUpper &
                                    " ) "



                cmdPlanProviderNetwork = New OracleCommand(query, conPlanProviderNetwork)
                daPlanProviderNetwork.SelectCommand = cmdPlanProviderNetwork
                daPlanProviderNetwork.Fill(dsPlanProviderNetwork)

                For Each drPlanProviderNetwork As DataRow In dsPlanProviderNetwork.Tables(0).Rows
                    l_PlanProviderNetwork = New PlanProviderNetwork
                    l_PlanProviderNetwork.grp_id = drPlanProviderNetwork("grp_id").ToString
                    l_PlanProviderNetwork.pty_id = drPlanProviderNetwork("pty_id").ToString
                    l_PlanProviderNetwork.grp_num = drPlanProviderNetwork("Grp_num").ToString
                    l_PlanProviderNetwork.pln_typ_code = drPlanProviderNetwork("pln_typ_code").ToString
                    l_PlanProviderNetwork.pln_fnd_id = drPlanProviderNetwork("pln_fnd_id").ToString
                    l_PlanProviderNetwork.effective_date = drPlanProviderNetwork("Effective_date").ToString
                    l_PlanProviderNetwork.effective_date = Format(drPlanProviderNetwork("Effective_date"), "MM-dd-yyyy").ToString
                    l_PlanProviderNetwork.termination_date = drPlanProviderNetwork("Termination_date").ToString
                    l_PlanProviderNetwork.termination_date = Format(drPlanProviderNetwork("Termination_date"), "MM-dd-yyyy").ToString
                    l_PlanProviderNetwork.pln_fnd_typ_code = drPlanProviderNetwork("Plan_find_type_code").ToString
                    l_PlanProviderNetwork.pty_num = drPlanProviderNetwork("Network").ToString
                    l_PlanProviderNetwork.grpname = drPlanProviderNetwork("Name").ToString
                    l_PlanProviderNetwork.ptyname = drPlanProviderNetwork("Networkname").ToString
                    l_PlanProviderNetwork.RowCount = drPlanProviderNetwork("rows_count")
                    l_PlanProviderNetwork.ErrMsg = "SUCCESS"
                    PlanProviderNetworkFindList.Add(l_PlanProviderNetwork)
                Next
            Catch ex As Exception
                l_PlanProviderNetwork = New PlanProviderNetwork
                l_PlanProviderNetwork.ErrMsg = ex.Message.ToString
                PlanProviderNetworkFindList.Add(l_PlanProviderNetwork)
            Finally
                dsPlanProviderNetwork.Clear()
                daPlanProviderNetwork.Dispose()
                cmdPlanProviderNetwork.Dispose()
                conPlanProviderNetwork.Close()
            End Try
        End If
        Return PlanProviderNetworkFindList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetProviderPartyList(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of ProviderPartyList)
        Dim conProviderParty As New OracleConnection
        conProviderParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdProviderParty As New OracleCommand
        Dim daProviderParty As New OracleDataAdapter
        Dim dsProviderParty As New DataSet()
        Dim ProviderPartyFindList As New System.Collections.Generic.List(Of ProviderPartyList)
        Dim l_ProviderParty As New ProviderPartyList
        Dim query As String = String.Empty



        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " fid_ssn, pty_id, pty_name, address, effective_date, termination_date, address_type", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                                " SELECT " &
                                                                         "  pav.fid_ssn" &
                                                                         " , pav.pty_id " &
                                                                         " , pav.pty_name " &
                                                                         "  , pav.address " &
                                                                         " , pav.effective_date " &
                                                                         "  , pav.termination_date " &
                                                                         "  , pav.address_type" &
                                                                " FROM " &
                                                                       " party_usages pu" &
                                                                         " join party_address_view pav ON (pu.pty_id = pav.pty_id ) " &
                                                                        " join party_types pt ON (pu.pty_typ_id = pt.pty_typ_id )" &
                                                                          " WHERE " &
                                                                        " pt.pty_typ_code =  'PRO'    " &
                                                                        "ORDER BY " &
                                                                         "  fid_ssn ASC,pty_id, pty_name, address, effective_date, termination_date, address_type" &
                                                            " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                  " ) "



                cmdProviderParty = New OracleCommand(query, conProviderParty)
                daProviderParty.SelectCommand = cmdProviderParty
                daProviderParty.Fill(dsProviderParty)

                For Each drProviderParty As DataRow In dsProviderParty.Tables(0).Rows
                    l_ProviderParty = New ProviderPartyList
                    l_ProviderParty.pty_name = drProviderParty("pty_name").ToString
                    l_ProviderParty.address = drProviderParty("address").ToString
                    l_ProviderParty.address_type = drProviderParty("address_type").ToString
                    l_ProviderParty.fid_ssn = drProviderParty("fid_ssn").ToString
                    l_ProviderParty.effective_date = drProviderParty("effective_date").ToString
                    l_ProviderParty.effective_date = Format(drProviderParty("effective_date"), "MM-dd-yyyy").ToString
                    l_ProviderParty.termination_date = drProviderParty("termination_date").ToString
                    If drProviderParty("termination_date").ToString <> "" Then
                        l_ProviderParty.termination_date = Format(drProviderParty("termination_date"), "MM-dd-yyyy")
                    End If

                    l_ProviderParty.pty_id = drProviderParty("pty_id").ToString
                    l_ProviderParty.RowCount = drProviderParty("rows_count")
                    l_ProviderParty.ErrMsg = "SUCCESS"
                    ProviderPartyFindList.Add(l_ProviderParty)
                Next
            Catch ex As Exception
                l_ProviderParty = New ProviderPartyList
                l_ProviderParty.ErrMsg = ex.Message.ToString
                ProviderPartyFindList.Add(l_ProviderParty)
            Finally
                dsProviderParty.Clear()
                daProviderParty.Dispose()
                cmdProviderParty.Dispose()
                conProviderParty.Close()
            End Try
        End If
        Return ProviderPartyFindList
    End Function

    'Added by Saravanan Thangaraj on 08-Apr-2015 - To Get Groups in the Network Fee Setup page
    <WebMethod(EnableSession:=True)>
    Public Function GetGroupsNetworkFeeSetup(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)



        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"
            query = " SELECT " &
                                "   g.grp_num || ' (' || g.name || ') '         grpName " &
                                " , g.grp_id " &
                                " , g.grp_num " &
                                " , g.name " &
                                " , pt.pln_typ_code	                            pln_typ_code " &
                                " , pft.pln_fnd_typ_code	                    Plan_find_type_code " &
                                " , pft.pln_fnd_id	pln_fnd_id" &
                                " , TO_CHAR(p.effective_date, 'MM-dd-yyyy')	    Effective_date " &
                                " , TO_CHAR(p.termination_date, 'MM-dd-yyyy')	Termination_date " &
                                " , pty.pty_num		                            Network " &
                                " , pty.name		                            NetworkName " &
                                " , pty.pty_id		                            pty_id " &
                  " FROM " &
                                " plan_provider_networks 	ppn" &
                                " JOIN plans 		        p	    ON (p.pln_id = ppn.pln_id )" &
                                " JOIN plan_types 		    pt	    ON (pt.pln_typ_id = p.pln_typ_id)" &
                                " JOIN groups 		        g 	    ON (g.grp_id = p.grp_id)" &
                                " JOIN plan_funding_types 	pft     ON (pft.pln_fnd_id = p.pln_fnd_id ) " &
                                " JOIN parties 	 	        pty     ON (pty.pty_id =ppn.pty_id)  " &
                " WHERE " &
                                "  g.grp_num LIKE '" & matchStr & "'" &
                                " OR g.name LIKE '" & matchStr & "'" &
                " ORDER BY " &
                                " g.grp_num "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()

                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()

                    itemData.Attributes("grp_id") = dtRow("grp_id").ToString()
                    itemData.Attributes("pln_fnd_id") = dtRow("pln_fnd_id").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("grpnum") = dtRow("grp_num").ToString()
                    itemData.Attributes("pln_typ_code") = dtRow("pln_typ_code").ToString()
                    itemData.Attributes("effective_date") = Format(dtRow("Effective_date"), "MM-dd-yyyy")
                    itemData.Attributes("termination_date") = Format(dtRow("Termination_date"), "MM-dd-yyyy")

                    itemData.Attributes("pln_fnd_typ_code") = dtRow("Plan_find_type_code").ToString()
                    itemData.Attributes("Network") = dtRow("Network").ToString()
                    itemData.Attributes("NetworkName") = dtRow("NetworkName").ToString()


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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Saravanan Thangaraj on 08-Apr-2015 - To Get Groups in the Network Fee Setup page
    'Added DataText and DataValue Field by Freeda.S.N on 12-May-2017
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbProviderParty(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""

        If context("matchStr").ToString <> "" Then
            matchStr = context("matchStr").ToString.ToUpper & "%"

            query = " SELECT " &
                                "   pav.fid_ssn" &
                                " , pav.pty_id " &
                                " , pav.pty_name " &
                                " , pav.address " &
                                " , TO_CHAR(pav.effective_date ,'MM-DD-RRRR')	Effective_date " &
                                " , TO_CHAR(pav.termination_date,'MM-DD-RRRR')	Termination_date " &
                                " , pav.address_type" &
                     " FROM " &
                                " party_address_view    pav " &
                     " WHERE " &
                                " EXISTS (SELECT 1 FROM party_types pt, party_usages pu " &
                                " WHERE pu.pty_id = pav.pty_id " &
                                " AND pt.pty_typ_id =  pu.pty_typ_id  " &
                                " AND pt.pty_typ_code ='PRO') " &
                                " AND " &
                                " pav.fid_ssn LIKE '" & matchStr & "'" &
                     " ORDER BY " &
                                " pav.fid_ssn ASC"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("pty_id") = dtRow("pty_id").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                    itemData.Attributes("effective_date") = dtRow("Effective_date").ToString()
                    itemData.Attributes("termination_date") = dtRow("Termination_date").ToString()
                    itemData.Attributes("address_type") = dtRow("address_type").ToString()
                    itemData.Attributes("address") = dtRow("address").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function RunReport(ByVal filename As String, ByVal destformat As String, ByVal paramlist As String) As String

        Server.ScriptTimeout = 3600
        ' Connection Open string
        Dim constr As New OracleConnection
        constr.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdquery As New OracleCommand
        Dim dr As OracleDataReader
        Dim query As String = String.Empty

        ' Local Variables for forming the URL
        Dim rptservername As String
        Dim rptserverip As String
        Dim rptlocalservername As String = ""
        Dim rptconnstring As String = ""
        Dim rptdestformat As String = ""
        Dim rptfileextension As String = ""
        Dim l_att_dir As String = ""
        Dim path As String
        Dim retmsg As String = "Success"
        Dim desname As String
        Dim fs As FileStream

        ' Get the Connection String
        If Session("UserName") Is Nothing And Session("blob_dir") Is Nothing Then
            Server.Transfer("~/WelcomeScreen.aspx")
        Else
            rptconnstring = Session("UserName") + "/" + Session("login_pwd") + "@" + Session("login_db")
        End If

        ' Get the Local Host Name
        Try
            constr.Open()
            query = "SELECT lower(sys_context('userenv','server_host'))                host_name" &
                            ", cla_port_rep_seq.nextval     random_num" &
                            ", ecs_pkg.get_blob_dir('FILE') att_dir" &
                    " FROM Dual"
            cmdquery = New OracleCommand(query, constr)
            dr = cmdquery.ExecuteReader
            If dr.HasRows Then
                dr.Read()
                rptlocalservername = dr("host_name").ToString
                desname = filename + dr("random_num").ToString
                l_att_dir = dr("att_dir").ToString
            End If

        Catch ex As Exception
            retmsg = "Problem in loading"
        Finally
            dr.Close()
            cmdquery.Dispose()
            constr.Close()
        End Try

        ' Get the Report Server Name
        If Session("login_db").ToString.ToUpper = "ECSDEV" Then
            rptservername = "reports.inpower.com"
            rptserverip = "10.0.13.4"
        ElseIf Session("login_db").ToString.ToUpper = "ECSP" And rptlocalservername = "reports.inpoweriq.com" Then
            rptservername = "reports.inpoweriq.com"
            rptserverip = "10.0.13.4"
        ElseIf Session("login_db").ToString.ToUpper = "ECSDEMO" Or Session("login_db").ToString.ToUpper = "ECSP" Then
            rptservername = "reports.inpoweriq.com"
            rptserverip = "80"
        End If


        ' Check the delimited format
        If destformat = "DELIMITEDDATA" Then
            rptdestformat = "DELIMITED+DELIMETED_HDR=YES"
            rptfileextension = ".xls"
        ElseIf destformat = "EXCEL" Then
            rptdestformat = "delimiteddata+mimetype=application/vnd.ms-excel"
            rptfileextension = ".xls"
        Else
            rptdestformat = destformat
            rptfileextension = ".pdf"
        End If

        'Forming the URL
        path = "http://" + rptserverip + "/reports/rwservlet?report=" + filename + ".rdf+server=" + rptservername + "+userid=" + rptconnstring + "+destype=FILE" + "+desformat=" + rptdestformat + "+desname=" + l_att_dir + desname + rptfileextension + paramlist
        ' Run the Job
        Try
            constr.Open()
            query = "SELECT " &
                        "utl_http.request('" & path & "') path" &
                    " FROM DUAL "
            cmdquery = New OracleCommand(query, constr)
            cmdquery.ExecuteScalar()
        Catch ex As Exception
            retmsg = "Problem in Server Request"
        Finally
            cmdquery.Dispose()
            constr.Close()
        End Try
        ' Read from blob directory
        Dim filepath As String = Session("blob_dir") + desname + rptfileextension
        If File.Exists(filepath) Then
            HttpContext.Current.Response.Clear()
            HttpContext.Current.Response.AddHeader("Content-disposition", "attachment; filename=" & desname & rptfileextension)
            If UCase(HttpContext.Current.Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(desname, 4) = ".PDF") Then
                HttpContext.Current.Response.ContentType = "application/pdf"
            Else
                HttpContext.Current.Response.ContentType = "application/octet-stream"
            End If
            HttpContext.Current.Response.TransmitFile(filepath)
        End If
        HttpContext.Current.Response.End()

        Return retmsg
    End Function

    'Added by Malathy on 28-Apr-2015 - To Get Confinement List in Confinemnets
    <WebMethod(EnableSession:=True)>
    Public Function GetConfinementsList(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Confinements)
        Dim conConfinements As New OracleConnection
        conConfinements.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdConfinements As New OracleCommand
        Dim daConfinements As New OracleDataAdapter
        Dim dsConfinements As New DataSet()
        Dim ConfinementsList As New System.Collections.Generic.List(Of Confinements)
        Dim l_Confinements As New Confinements
        Dim query As String = String.Empty
        If HttpContext.Current.Session("username") Is Nothing Then
            l_Confinements = New Confinements
            l_Confinements.ErrMsg = "Session Expired"
            ConfinementsList.Add(l_Confinements)
        End If
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "admission_date", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT " &
                                    " q.* " &
                                     " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                     " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM " &
                                " ( " &
                                    " SELECT " &
                                                "   c.conf_id " &
                                                " , c.conf_code " &
                                                " , c.admission_date " &
                                                " , c.discharge_date " &
                                                " , c.patient_pty_id " &
                                                " , SUBSTR(clm_pkg.get_pty_fid_ssn(c.patient_pty_id), 1, 12)	fid_ssn " &
                                                " , SUBSTR(pty_pkg.get_pty_name(c.patient_pty_id), 1, 80)		pty_name " &
                                                " , pty_pkg.get_pty_name(c.patient_pty_id)  FullName " &
                                                " , clm_pkg.get_pty_mem_id(c.patient_pty_id) member_id " &
                                    " FROM " &
                                                " confinements c " &
                                    " ORDER BY " &
                                                " admission_date " &
                                " ) " &
                         " q " &
                         " WHERE  1 = 1 " &
                                filterExpression

                cmdConfinements = New OracleCommand(query, conConfinements)
                daConfinements.SelectCommand = cmdConfinements
                daConfinements.Fill(dsConfinements)

                For Each drConfinements As DataRow In dsConfinements.Tables(0).Rows
                    l_Confinements = New Confinements
                    l_Confinements.conf_id = drConfinements("conf_id").ToString
                    l_Confinements.fid_ssn = drConfinements("fid_ssn").ToString
                    l_Confinements.pty_name = drConfinements("pty_name").ToString
                    l_Confinements.conf_code = drConfinements("conf_code").ToString
                    l_Confinements.patient_pty_id = drConfinements("patient_pty_id").ToString

                    If drConfinements("admission_date").ToString <> "" Then
                        l_Confinements.admission_date = Format(drConfinements("admission_date"), "MM-dd-yyyy")
                    End If

                    If drConfinements("discharge_date").ToString <> "" Then
                        l_Confinements.discharge_date = Format(drConfinements("discharge_date"), "MM-dd-yyyy")
                    End If
                    l_Confinements.FullName = drConfinements("FullName").ToString
                    l_Confinements.member_id = drConfinements("member_id").ToString
                    l_Confinements.ErrMsg = "SUCCESS"
                    ConfinementsList.Add(l_Confinements)
                Next
            Catch ex As Exception
                l_Confinements = New Confinements
                l_Confinements.ErrMsg = ex.Message.ToString
                ConfinementsList.Add(l_Confinements)
            Finally
                dsConfinements.Clear()
                daConfinements.Dispose()
                cmdConfinements.Dispose()
                conConfinements.Close()
            End Try
        End If
        Return ConfinementsList
    End Function

    'Added by Malathy on 28-Apr-2015 - To Get Precert List in Confinemnets
    'Added by M.Ushanandhini on 03-May-2017 - Added Pre_cert_id in Sort Order
    <WebMethod(EnableSession:=True)>
    Public Function GetPrecertList(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of Precert)
        Dim conPrecert As New OracleConnection
        conPrecert.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPrecert As New OracleCommand
        Dim daPrecert As New OracleDataAdapter
        Dim dsPrecert As New DataSet()
        Dim PrecertList As New System.Collections.Generic.List(Of Precert)
        Dim l_Precert As New Precert
        Dim query As String = String.Empty
        Dim Condition As String

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " fid_ssn, pre_cert_id", sortExpression)

        If filterExpression <> "" Then
            Try
                query = " SELECT " &
                                          " q.* " &
                                          " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                          " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                        " FROM " &
                                " ( " &
                                    " SELECT " &
                                                "   pc.pre_cert_id " &
                                                " , pc.pre_cert_code " &
                                                " , pc.sch_auth_date " &
                                                " , pc.sch_surgery_date " &
                                                " , pc.description " &
                                                " , p.fid_ssn " &
                                                " , p.member_id" &
                                                " , SUBSTR(pty_pkg.get_pty_name(p.pty_id), 1, 80)	ptyName" &
                                                " , pc.patient_pty_id " &
                                                " , pc.facility_pty_id " &
                                                " , pc.ref_provider_pty_id " &
                                                " , pc.sso_provider_pty_id " &
                                                " , pc.provider_pty_id " &
                                                " , pc.pre_rea_id " &
                                                " , pc.pre_con_typ_id " &
                                                " , pc.ine_id " &
                                                " , pc.rev_cod_id " &
                                                " , pc.ben_id " &
                                                " , pc.pre_acu_id " &
                                                " , pc.pre_adm_id " &
                                    " FROM " &
                                                 " pre_certs       pc " &
                                                 " JOIN parties    p    ON (p.pty_id = pc.patient_pty_id) " &
                                " ) q " &
                          " WHERE " &
                                filterExpression.ToUpper()

                cmdPrecert = New OracleCommand(query, conPrecert)
                daPrecert.SelectCommand = cmdPrecert
                daPrecert.Fill(dsPrecert)

                For Each drConfinements As DataRow In dsPrecert.Tables(0).Rows
                    l_Precert = New Precert
                    l_Precert.pre_cert_id = drConfinements("pre_cert_id").ToString
                    l_Precert.pre_cert_code = drConfinements("pre_cert_code").ToString
                    l_Precert.description = drConfinements("description").ToString
                    l_Precert.fid_ssn = drConfinements("fid_ssn").ToString
                    l_Precert.member_id = drConfinements("member_id").ToString
                    l_Precert.ptyName = drConfinements("ptyName").ToString
                    l_Precert.patient_pty_id = drConfinements("patient_pty_id").ToString
                    l_Precert.facility_pty_id = drConfinements("facility_pty_id").ToString
                    l_Precert.ref_provider_pty_id = drConfinements("ref_provider_pty_id").ToString
                    l_Precert.sso_provider_pty_id = drConfinements("sso_provider_pty_id").ToString
                    l_Precert.provider_pty_id = drConfinements("provider_pty_id").ToString
                    l_Precert.pre_rea_id = drConfinements("pre_rea_id").ToString
                    l_Precert.pre_con_typ_id = drConfinements("pre_con_typ_id").ToString
                    l_Precert.ine_id = drConfinements("ine_id").ToString
                    l_Precert.rev_cod_id = drConfinements("rev_cod_id").ToString
                    l_Precert.ben_id = drConfinements("ben_id").ToString
                    l_Precert.pre_acu_id = drConfinements("pre_acu_id").ToString
                    l_Precert.pre_adm_id = drConfinements("pre_adm_id").ToString
                    If drConfinements("sch_auth_date").ToString <> "" Then
                        l_Precert.sch_auth_date = Format(drConfinements("sch_auth_date"), "MM-dd-yyyy")
                    End If

                    If drConfinements("sch_surgery_date").ToString <> "" Then
                        l_Precert.sch_surgery_date = Format(drConfinements("sch_surgery_date"), "MM-dd-yyyy")
                    End If

                    l_Precert.ErrMsg = "SUCCESS"
                    PrecertList.Add(l_Precert)
                Next
            Catch ex As Exception
                l_Precert = New Precert
                l_Precert.ErrMsg = ex.Message.ToString
                PrecertList.Add(l_Precert)
            Finally
                dsPrecert.Clear()
                daPrecert.Dispose()
                cmdPrecert.Dispose()
                conPrecert.Close()

            End Try
        End If
        Return PrecertList
    End Function

    'Added by Malathy on 28-Apr-2015 - To Get Patient SSN in Confinemnets
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbPatientSSN(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper
        whereCond = "AND  pt.pty_typ_code =  'INS' "
        If context("matchStr").ToString <> "" Then
            If context("matchStr").ToString.StartsWith("%") Or context("matchStr").ToString.EndsWith("%") Then
                EnterKeyCond = String.Format(" ( pty.fid_ssn LIKE '{0}' OR pty.member_id LIKE '{0}')", matchStr)
            Else
                EnterKeyCond = String.Format(" ( pty.fid_ssn LIKE '%{0}%' OR pty.member_id LIKE '%{0}%')", matchStr)
            End If
        End If
        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                                    "   pty.pty_id " &
                                    " , pty.fid_ssn	                                    ssn" &
                                    " , pty.member_id	                                member_id" &
                                    " , SUBSTR(pty_pkg.get_pty_name(pty.pty_id), 1, 30)	PtyName	 " &
                                    " , TO_CHAR( pty.birth_date,'MM-dd-yyyy')           birth_date" &
                                    " , pty.gender " &
                    " FROM " &
                                    " party_usages pu" &
                                    " join parties pty ON (pu.pty_id = pty.pty_id ) " &
                                    " join party_types pt ON (pu.pty_typ_id = pt.pty_typ_id )" &
                    " WHERE " &
                                    EnterKeyCond &
                                    whereCond &
                    " ORDER BY " &
                                   " pty.fid_ssn, pty.birth_date "


            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daStud As New OracleDataAdapter(cmd)
            Dim dtStud As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daStud.Fill(dtStud)

                For Each dtRow As DataRow In dtStud.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("ssn") = dtRow("ssn").ToString()
                    itemData.Attributes("member_id") = dtRow("member_id").ToString()
                    itemData.Attributes("PtyName") = dtRow("PtyName").ToString()
                    itemData.Attributes("birth_date") = dtRow("birth_date").ToString()
                    itemData.Attributes("gender") = dtRow("gender").ToString()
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
                dtStud.Dispose()
                daStud.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 02-Jul-2015 - To Get Claim Hdrs Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimHdrs(ByVal pageIndex As Int32, ByVal pageSize As String, ByVal refundFrmTypId As String, ByVal whereCond As String, ByVal medvivfrmTypId As String, ByVal sortExpressions As String, ByVal filterExpressionsAsSQL As String) As System.Collections.Generic.IList(Of ClaimHdrs)
        Dim conClmHdr As New OracleConnection
        conClmHdr.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdClmHdr As New OracleCommand
        Dim daClmHdr As New OracleDataAdapter
        Dim dsClmHdr As New DataSet()
        Dim ClmHdr As New ClaimHdrs
        Dim fromRecNo, toRecNo As Integer
        Dim query As String = String.Empty
        Dim l_sortExpressions, filterExpressionVal As String
        'Dim l_filterExpression As String = ""
        Dim claimHdrsList As New System.Collections.Generic.List(Of ClaimHdrs)

        'For Each expression As GridFilterExpression In filterExpressionlist
        '    If expression.FieldName = "ReceivedDate" Or expression.FieldName = "RepricedDate" Then
        '        If expression.FieldValue <> "" Then
        '            expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
        '        End If
        '    End If

        '    filterExpressionVal = GetFilterExpression(expression)
        '    If filterExpressionVal <> "" Then
        '        l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
        '    End If
        'Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY pty_pkg.get_pty_name(q.PatientPtyId), q.PatientPtyId, q.dos_from DESC, q.dos_to DESC "
        End If
        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        Try
            conClmHdr.Open()

            query = "SELECT " &
                             " * " &
                    " FROM " &
                            " ( " &
                                "SELECT " &
                                        " q.* " &
                                        " , Count(*) OVER() ClaimHdrCnt" &
                                        " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                        " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM " &
                                        " ( " &
                                            " SELECT " &
                                                        "   ch.clm_hdr_id               ClmHdrId " &
                                                        " , ch.orig_clm_hdr_id " &
                                                        " , ch.insured_pty_id            InsPtyId " &
                                                        " , ch.frm_typ_id               FrmTypId " &
                                                        " , ch.patient_pty_id           PatientPtyId " &
                                                        " , ch.grp_id                   GrpId " &
                                                        " , ch.provider_pty_id " &
                                                        " , pp.fid_ssn                  PatientSSN " &
                                                        " , pp.member_id                PatientMemberId " &
                                                        " , pp.first_name               PatientFirstName   " &
                                                        " , pp.name                     PatientLastName " &
                                                        " , pp.gender " &
                                                        " , pp.marital_status " &
                                                        " , pp.birth_date  birth_date" &
                                                        " , ppr.name                             ProviderLastName " &
                                                        " , ch.dos_from " &
                                                        " , ch.dos_to " &
                                                        " ,ch.dos_from     DosFrom " &
                                                        " , ch.dos_to     DosTo " &
                                                        " , ch.total_charge                      TotalCharge " &
                                                        " , ch.claim_ref                         ClaimRef " &
                                                        " , ppr.first_name                       ProviderFirstName " &
                                                        " , cs.clm_sta_code                         StatusCode " &
                                                        " , ch.complete_flag                     ComFlag " &
                                                        " , (Select pt.pln_typ_code from plan_types pt where pt.pln_typ_id=ch.pln_typ_id) PlnTypCode " &
                                                        " , ppr.fid_ssn                         ProviderSSN " &
                                                        " , ch.received_date                    ReceivedDate " &
                                                        " , ch.repriced_date                     RepricedDate " &
                                                        " , (select g.grp_num from groups g where g.grp_id=ch.grp_id ) GrpNum " &
                                                        " ,(select al.acc_lvl_code from accrual_levels al where al.acc_lvl_id= ch.acc_lvl_id)                       AccLvl" &
                                                        " , (SELECT orig_ch.claim_ref FROM claim_hdrs orig_ch WHERE orig_ch.clm_hdr_id=ch.orig_clm_hdr_id)          orig_claim_ref " &
                                                        " ,(SELECT adj_ch.claim_ref FROM claim_hdrs adj_ch WHERE adj_ch.clm_hdr_id=ch.adj_clm_hdr_id)               adj_claim_ref " &
                                                        " , (SELECT COUNT(*) FROM claim_hdrs WHERE repr_clm_hdr_id = ch.clm_hdr_id)                                 reprClmCount " &
                                                        " , DECODE( " &
                                                        "       (SELECT COUNT(*) FROM claim_hdrs WHERE repr_clm_hdr_id = ch.clm_hdr_id) " &
                                                        "       , 1 " &
                                                        "           , CHK_PKG.GET_REPR_CLAIM_REF(ch.clm_hdr_id) " &
                                                        "       , NULL )    reprClmRef " &
                                                        " , (SELECT repr_ch.claim_ref FROM claim_hdrs repr_ch WHERE repr_ch.clm_hdr_id=ch.repr_clm_hdr_id)          repr_claim_ref " &
                                                        " , (SELECT flex_ch.claim_ref FROM claim_hdrs flex_ch WHERE flex_ch.clm_hdr_id=ch.flex_source_clm_hdr_id)   flex_claim_ref " &
                                                        " , pi.fid_ssn    InsuredSSN " &
                                                        " , pi.member_id  InsuredMemberId" &
                                                        " , pi.name       InsuredLastName " &
                                                        " , pi.first_name InsuredFirstName " &
                                                        " , (select cft.frm_typ_code from claim_form_types cft where cft.frm_typ_id=ch.frm_typ_id ) FrmTypCode " &
                                                        " , DECODE(ch.frm_typ_id," & refundFrmTypId & ",ch.patient_ac_num,'')                       refundFor " &
                                                        " , DECODE (ch.frm_typ_id " &
                                                                        " , " & refundFrmTypId &
                                                                                        " ,'' " &
                                                                        " , DECODE((SELECT count(*) FROM claim_hdrs WHERE frm_typ_id = " & refundFrmTypId & " and patient_ac_num = ch.claim_ref) " &
                                                                                        " , 1 " &
                                                                        " , (SELECT claim_ref FROM claim_hdrs WHERE frm_typ_id = " & refundFrmTypId & " AND patient_ac_num = ch.claim_ref) " &
                                                                                        " , '' " &
                                                                " ) " &
                                                        " ) RefundClm" &
                                                        " , DECODE(cobra_pkg.is_clm_suspended(ch.clm_hdr_id)  " &
                                                        "       , ecs_pkg.const_true     " &
                                                        "           , 'SUSPENDED' " &
                                                        "       , NULL)                        SuspendClaim           " &
                                                        " , ch.edi_claim_ref                   ediRef " &
                                                        " , ch.edi_source                      EdiSource " &
                                                        " , ch.edi_network_claim_flag          EdiNwFlag                " &
                                                        " , ( SELECT pnum.pty_num FROM edi_trading_partners etp JOIN parties pnum on (pnum.pty_id=etp.pty_id) WHERE etp.edi_trd_part_id=ch.edi_trd_part_id )    PtyNum" &
                                                        " ,CASE " &
                                                                " WHEN ch.repr_clm_hdr_id IS NOT NULL THEN " &
                                                                        " 'BLACK_ON_LIGHTGREEN' " &
                                                                " WHEN ch.adj_clm_hdr_id IS NOT NULL OR ch.reversal_clm_hdr_id IS NOT NULL THEN " &
                                                                        " 'BLACK_ON_LIGHTMAGENTA' " &
                                                                " WHEN ch.orig_clm_hdr_id IS NOT NULL THEN " &
                                                                    " CASE " &
                                                                        " WHEN clm_pkg.clm_is_adjustment(ch.clm_hdr_id) = ecs_pkg.const_true THEN " &
                                                                                " 'BLACK_ON_LIGHTYELLOW' " &
                                                                        " WHEN clm_pkg.clm_is_reversal(ch.clm_hdr_id ) = ecs_pkg.const_true THEN " &
                                                                                " 'WHITE_ON_BLACK_Rev' " &
                                                                        " ELSE " &
                                                                                " 'UNKNOWN' " &
                                                                    " END " &
                                                            " WHEN rmi_pkg.clm_has_any_rmi(ch.clm_hdr_id) = ecs_pkg.const_true THEN " &
                                                                    " 'WHITE_ON_BLACK' " &
                                                            " WHEN ch.frm_typ_id = clm_pkg.get_frm_typ_id('HRAPLUS') THEN " &
                                                                    " 'WHITE_ON_DARKRED' " &
                                                            " WHEN ch.frm_typ_id = clm_pkg.get_frm_typ_id('FLEX') THEN " &
                                                                    " 'BLACK_ON_GRAY' " &
                                                            " WHEN ch.frm_typ_id = " & medvivfrmTypId & " THEN " &
                                                                    " 'WHITE_ON_BLUE' " &
                                                        " END	color " &
                                                                ", DECODE(ch.clm_sta_id, clm_pkg.get_clm_sta_id('AUDIT'), (SELECT COUNT(*) FROM claim_audit_hdrs where clm_hdr_id=ch.clm_hdr_id AND audit_type = clm_pkg.get_clm_audit_type ( ch.clm_hdr_id )),0) Count" &
                                                                ", ch.process_method ProMethod" &
                                                                " , (SELECT count(*) FROM claim_eob_comments WHERE clm_hdr_id = ch.clm_hdr_id) EOBRecCount " &
                                                                " , (SELECT count(*) FROM vw_flex_manual_claims WHERE clm_hdr_id = ch.clm_hdr_id) FlexRecCount " &
                                                    " FROM " &
                                                                " claim_hdrs ch " &
                                                                " JOIN parties pp ON(pp.pty_id=ch.patient_pty_id) " &
                                                                " JOIN parties pi ON(pi.pty_id=ch.insured_pty_id) " &
                                                                " JOIN parties ppr ON(ppr.pty_id=ch.provider_pty_id) " &
                                                                " JOIN CLAIM_STATUS cs ON(cs.clm_sta_id=ch.clm_sta_id) " &
                                        " WHERE " &
                                                                    whereCond &
                                        " ORDER BY " &
                                                     " pty_pkg.get_pty_name(PatientPtyId), PatientPtyId, ch.dos_from DESC, ch.dos_to DESC" &
                                " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmdClmHdr = New OracleCommand(query, conClmHdr)
            daClmHdr.SelectCommand = cmdClmHdr
            daClmHdr.Fill(dsClmHdr)

            For Each drClmHdr As DataRow In dsClmHdr.Tables(0).Rows
                ClmHdr = New ClaimHdrs
                ClmHdr.ClmHdrId = drClmHdr("ClmHdrId").ToString
                ClmHdr.orig_clm_hdr_id = drClmHdr("orig_clm_hdr_id").ToString
                ClmHdr.InsPtyId = drClmHdr("InsPtyId").ToString
                ClmHdr.FrmTypId = drClmHdr("FrmTypId").ToString
                ClmHdr.PatientPtyId = drClmHdr("PatientPtyId").ToString
                ClmHdr.GrpId = drClmHdr("GrpId").ToString
                ClmHdr.provider_pty_id = drClmHdr("provider_pty_id").ToString
                ClmHdr.PatientSSN = drClmHdr("PatientSSN").ToString
                ClmHdr.PatientMemberId = drClmHdr("PatientMemberId").ToString
                ClmHdr.PatientFirstName = drClmHdr("PatientFirstName").ToString
                ClmHdr.PatientLastName = drClmHdr("PatientLastName").ToString
                ClmHdr.gender = drClmHdr("gender").ToString
                ClmHdr.marital_status = drClmHdr("marital_status").ToString

                If drClmHdr("birth_date").ToString <> "" Then
                    ClmHdr.birth_date = Format(drClmHdr("birth_date"), "MM-dd-yyyy")
                End If

                ClmHdr.ProviderLastName = drClmHdr("ProviderLastName").ToString

                If drClmHdr("DosFrom").ToString <> "" Then
                    ClmHdr.DosFrom = Format(drClmHdr("DosFrom"), "MM-dd-yyyy")
                End If

                If drClmHdr("DosTo").ToString <> "" Then
                    ClmHdr.DosTo = Format(drClmHdr("DosTo"), "MM-dd-yyyy")
                End If

                ClmHdr.TotalCharge = String.Format("{0:n}", drClmHdr("TotalCharge"))
                ClmHdr.ClaimRef = drClmHdr("ClaimRef").ToString
                ClmHdr.ProviderFirstName = drClmHdr("ProviderFirstName").ToString
                ClmHdr.StatusCode = drClmHdr("StatusCode").ToString
                ClmHdr.ComFlag = drClmHdr("ComFlag").ToString
                ClmHdr.PlnTypCode = drClmHdr("PlnTypCode").ToString
                ClmHdr.ProviderSSN = drClmHdr("ProviderSSN").ToString

                If drClmHdr("ReceivedDate").ToString <> "" Then
                    ClmHdr.ReceivedDate = Format(drClmHdr("ReceivedDate"), "MM-dd-yyyy")
                End If

                If drClmHdr("RepricedDate").ToString <> "" Then
                    ClmHdr.RepricedDate = Format(drClmHdr("RepricedDate"), "MM-dd-yyyy")
                End If

                ClmHdr.GrpNum = drClmHdr("GrpNum").ToString
                ClmHdr.AccLvl = drClmHdr("AccLvl").ToString
                ClmHdr.orig_claim_ref = drClmHdr("orig_claim_ref").ToString
                ClmHdr.adj_claim_ref = drClmHdr("adj_claim_ref").ToString
                ClmHdr.reprClmRef = drClmHdr("reprClmRef").ToString
                ClmHdr.reprClmCount = drClmHdr("reprClmCount").ToString
                ClmHdr.repr_claim_ref = drClmHdr("repr_claim_ref").ToString
                ClmHdr.flex_claim_ref = drClmHdr("flex_claim_ref").ToString
                ClmHdr.InsuredSSN = drClmHdr("InsuredSSN").ToString
                ClmHdr.InsuredMemberId = drClmHdr("InsuredMemberId").ToString
                ClmHdr.InsuredLastName = drClmHdr("InsuredLastName").ToString
                ClmHdr.InsuredFirstName = drClmHdr("InsuredFirstName").ToString
                ClmHdr.FrmTypCode = drClmHdr("FrmTypCode").ToString
                ClmHdr.refundFor = drClmHdr("refundFor").ToString
                ClmHdr.RefundClm = drClmHdr("RefundClm").ToString
                ClmHdr.SuspendClaim = drClmHdr("SuspendClaim").ToString
                ClmHdr.ediRef = drClmHdr("ediRef").ToString
                ClmHdr.EdiSource = drClmHdr("EdiSource").ToString
                ClmHdr.EdiNwFlag = drClmHdr("EdiNwFlag").ToString
                ClmHdr.PtyNum = drClmHdr("PtyNum").ToString
                ClmHdr.color = drClmHdr("color").ToString
                ClmHdr.Count = drClmHdr("Count").ToString
                ClmHdr.ProMethod = drClmHdr("ProMethod").ToString
                ClmHdr.EOBRecCount = drClmHdr("EOBRecCount").ToString
                ClmHdr.FlexRecCount = drClmHdr("FlexRecCount").ToString
                ClmHdr.RowCount = drClmHdr("ClaimHdrCnt").ToString
                ClmHdr.ErrMsg = "SUCCESS"
                claimHdrsList.Add(ClmHdr)
            Next

        Catch ex As Exception
            ClmHdr = New ClaimHdrs
            ClmHdr.ErrMsg = ex.Message.ToString
            claimHdrsList.Add(ClmHdr)
        Finally
            dsClmHdr.Clear()
            daClmHdr.Dispose()
            cmdClmHdr.Dispose()
            conClmHdr.Close()
        End Try
        Return claimHdrsList
    End Function

    'Added by Malathy on 07-Jul-2015 - To Get Claim Hdr Details in claim Query
    '<WebMethod(EnableSession:=True)> _
    'Public Function GetRefundClaimRef(ByVal l_refundFrmTypId As String, ByVal claimNum As String) As String
    '    Dim conClmRef As New OracleConnection
    '    conClmRef.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
    '    Dim cmdClmRef As New OracleCommand
    '    Dim query As String = String.Empty
    '    Dim RefundclaimNum As String = String.Empty
    '    Dim result = "SUCCESS"
    '    Try
    '        conClmRef.Open()
    '        query = " SELECT  " & _
    '                        " claim_ref " & _
    '                " FROM " & _
    '                        "claim_hdrs " & _
    '                " WHERE" & _
    '                        " frm_typ_id = " & l_refundFrmTypId & _
    '                        " AND patient_ac_num = '" & claimNum & "' "


    '        cmdClmRef = conClmRef.CreateCommand
    '        cmdClmRef.CommandText = query
    '        RefundclaimNum = cmdClmRef.ExecuteScalar.ToString()
    '    Catch ex As Exception
    '        result = "ERROR|" + ex.Message.ToString
    '    Finally
    '        cmdClmRef.Dispose()
    '        conClmRef.Close()
    '    End Try
    '    Return RefundclaimNum
    'End Function

    <WebMethod()>
    Private Shared Function GetFilterExpression(ByVal expression As GridFilterExpression) As String
        Dim fieldName As String = expression.FieldName.Trim().Split(" "c)(0)
        Dim filterFunction As GridKnownFunction = DirectCast([Enum].Parse(GetType(GridKnownFunction), expression.FilterFunction), GridKnownFunction)
        Dim DateVal As String = ""
        Dim strExpression() As String
        Dim filterExpressionVal As String = String.Empty
        Select Case filterFunction
            Case GridKnownFunction.NoFilter
                filterExpressionVal = "1 = 1"
                Exit Select
            Case GridKnownFunction.Contains
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.DoesNotContain
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} NOT LIKE '%{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.StartsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '{1}%' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EndsWith
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} LIKE '%{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.EqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} > '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThan
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} < '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.GreaterThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} >= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.LessThanOrEqualTo
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <= '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.Between
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} >= '{1}') AND ({0} <= '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.NotBetween
                If expression.FieldValue <> "" Then
                    strExpression = expression.FieldValue.Split(" ")
                    filterExpressionVal = String.Format(" ({0} < '{1}') OR ({0} > '{2}') ", fieldName, strExpression(0), strExpression(1))
                    Exit Select
                End If
            Case GridKnownFunction.IsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} = '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsEmpty
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} <> '{1}' ", fieldName, expression.FieldValue)
                    Exit Select
                End If
            Case GridKnownFunction.IsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" {0} IS NULL ", fieldName)
                    Exit Select
                End If
            Case GridKnownFunction.NotIsNull
                If expression.FieldValue <> "" Then
                    filterExpressionVal = String.Format(" NOT {0} IS NULL ", fieldName)
                    Exit Select
                End If
        End Select
        Return New String(filterExpressionVal)
    End Function

    'Added by Malathy on 07-Jul-2015 - To Get Claim Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimDetails(ByVal ClmHdrId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of claimDetails)
        Dim conClmDetail As New OracleConnection
        conClmDetail.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdClmDetail As New OracleCommand
        Dim daClmDetail As New OracleDataAdapter
        Dim dsClmDetail As New DataSet()
        Dim clmDetail As New claimDetails
        Dim l_sortExpressions As String
        Dim query As String = String.Empty
        Dim where As String = String.Empty
        Dim ClmDetailList As New System.Collections.Generic.List(Of claimDetails)
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY dosfrom desc, dosto desc, clm_line_order  "
        End If
        If ClmHdrId <> "" Then
            where = "clm_hdr_id=" & ClmHdrId
        Else
            where = "clm_hdr_id=0"
        End If
        Try
            conClmDetail.Open()
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                    " SELECT " &
                                                                                "  cd.inj_inc_id                             InjIncId  " &
                                                                                " , cd.clm_det_id                            ClmDetid " &
                                                                                " , cd.pln_clm_info_id                      PlnClmInfoId" &
                                                                                " , cd.grp_id                               grpId " &
                                                                                " , cd.dos_from                             dosfrom " &
                                                                                " , cd.dos_to                               dosto " &
                                                                                " , cd.entered_prc_code                     proccode " &
                                                                                " , cd.remark_code                           remark_code" &
                                                                                " , cd.clm_line_order                       clm_line_order " &
                                                                                " , cd.amount_charged                       amtCharged " &
                                                                                " , SUM(cd.amount_charged) OVER ()          totalAmtCharged  " &
                                                                                " , cd.amount_paid                          Payment " &
                                                                                " , SUM(cd.amount_paid) OVER ()             totalPayment " &
                                                                                " , (SELECT bc.ben_code FROM benefit_codes bc WHERE bc.ben_id=cd.ben_id)     bencode " &
                                                                                " , (SELECT ic.ine_code FROM ineligible_codes ic WHERE ic.ine_id=cd.ine_id)  inecode " &
                                                                                " , cd.repriced_amount                      RepricedAmt " &
                                                                                " , cd.contract_discount                    contractDiscount " &
                                                                                " , cd.ineligible_amount                    ineligibleAmount " &
                                                                                " , cd.deductible_amount                    deductibleAmount " &
                                                                                " , cd.copay_amount                         copayAmount " &
                                                                                " , cd.co_insurance_amount                  coInsuranceAmount " &
                                                                                " , cd.u_and_c_amount                       uAndcAmount " &
                                                                                " , cd.u_and_c_overridden_by                uAndcOverriddenBy " &
                                                                                " , cd.other_carrier_paid_amount            OtherCarrierPaidAmount " &
                                                                                " , cd.network_hold_amount                  networkHoldAmount " &
                                                                                " , att_pkg.get_clm_det_pln_id(cd.clm_det_id) plnId" &
                                                                  " FROM " &
                                                                                " claim_details cd " &
                                                                  " WHERE " &
                                                                                   where &
                                                                 " ORDER BY " &
                                                                                " cd.dos_from desc, cd.dos_to desc, cd.clm_line_order  " &
                                                            " ) q  WHERE  1 = 1 " &
                                                    " ) "


            cmdClmDetail = New OracleCommand(query, conClmDetail)
            daClmDetail.SelectCommand = cmdClmDetail
            daClmDetail.Fill(dsClmDetail)
            For Each drClmDet As DataRow In dsClmDetail.Tables(0).Rows
                clmDetail = New claimDetails
                clmDetail.ClmDetid = drClmDet("ClmDetid").ToString
                clmDetail.PlnClmInfoId = drClmDet("PlnClmInfoId").ToString
                clmDetail.grpId = drClmDet("grpId").ToString
                If drClmDet("dosfrom").ToString <> "" Then
                    clmDetail.dosfrom = Format(drClmDet("dosfrom"), "MM-dd-yyyy")
                End If
                If drClmDet("dosto").ToString <> "" Then
                    clmDetail.dosto = Format(drClmDet("dosto"), "MM-dd-yyyy")
                End If

                clmDetail.proccode = drClmDet("proccode").ToString
                clmDetail.remark_code = drClmDet("remark_code").ToString
                clmDetail.amtCharged = String.Format("{0:n}", drClmDet("amtCharged"))
                clmDetail.totalAmtCharged = String.Format("{0:n}", drClmDet("totalAmtCharged"))
                clmDetail.Payment = String.Format("{0:n}", drClmDet("Payment"))
                clmDetail.totalPayment = String.Format("{0:n}", drClmDet("totalPayment"))
                clmDetail.bencode = drClmDet("bencode").ToString
                clmDetail.inecode = drClmDet("inecode").ToString
                clmDetail.RepricedAmt = String.Format("{0:n}", drClmDet("RepricedAmt"))
                clmDetail.contractDiscount = String.Format("{0:n}", drClmDet("contractDiscount"))
                clmDetail.ineligibleAmount = String.Format("{0:n}", drClmDet("ineligibleAmount"))
                clmDetail.deductibleAmount = String.Format("{0:n}", drClmDet("deductibleAmount"))
                clmDetail.copayAmount = String.Format("{0:n}", drClmDet("copayAmount"))
                clmDetail.coInsuranceAmount = String.Format("{0:n}", drClmDet("coInsuranceAmount"))
                clmDetail.uAndcAmount = String.Format("{0:n}", drClmDet("uAndcAmount"))
                clmDetail.uAndcOverriddenBy = drClmDet("uAndcOverriddenBy").ToString
                clmDetail.OtherCarrierPaidAmount = String.Format("{0:n}", drClmDet("OtherCarrierPaidAmount"))
                clmDetail.networkHoldAmount = String.Format("{0:n}", drClmDet("networkHoldAmount"))
                clmDetail.plnId = drClmDet("plnId").ToString
                clmDetail.InjIncId = drClmDet("InjIncId").ToString
                clmDetail.ErrMsg = "SUCCESS"
                ClmDetailList.Add(clmDetail)
            Next
        Catch ex As Exception
            clmDetail = New claimDetails
            clmDetail.ErrMsg = ex.Message.ToString
            ClmDetailList.Add(clmDetail)
        Finally
            dsClmDetail.Clear()
            daClmDetail.Dispose()
            cmdClmDetail.Dispose()
            conClmDetail.Close()
        End Try
        Return ClmDetailList
    End Function

    'Added by Malathy on 09-Jul-2015 - To Get Check Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetChkDetails(ByVal ClmHdrId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of CheckDetails)
        Dim conChkDetail As New OracleConnection
        conChkDetail.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdChkDetail As New OracleCommand
        Dim daChkDetail As New OracleDataAdapter
        Dim dsChkDetail As New DataSet()
        Dim ChkDetail As New CheckDetails
        Dim query As String = String.Empty
        Dim l_sortExpressions As String

        Dim ChkDetailList As New System.Collections.Generic.List(Of CheckDetails)
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY ChkRegId DESC "
        End If
        Try
            conChkDetail.Open()

            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    "   cr.chk_reg_id                           ChkRegId " &
                                                                                    " , cr.bnk_acc_id                           BnkAccId " &
                                                                                    " , cr.chk_number                           ChkNum" &
                                                                                    " , cr.chk_date   						    ChkDate " &
                                                                                    " , cr.amount_chk                           ChkAmt" &
                                                                                    " , cr.amount_dep                           DepAmt" &
                                                                                    " , (SELECT cs.chk_status FROM check_status cs WHERE cs.chk_status_id=cr. chk_status_id) status " &
                                                                                    " , cr.chk_void_date                        VoidDate" &
                                                                                    " , cr.amount_void                          VoidAmt" &
                                                                                    " , chk_pkg.get_chk_recon_status(chk_reg_id) reconStatus " &
                                                                                    " , ba.bnk_acc_code                         AccCode " &
                                                                                    " , ba.bnk_acc_desc                         AccDesc " &
                                                                                    " , cr.chk_reg_type                         ChkRegType" &
                                                                                    " , cr.chk_bat_id                           BatchId" &
                                                                                    " , cr.memo                                 Memo" &
                                                                                    " , ( SELECT cbt.chk_bat_typ_code FROM check_batches cb JOIN check_batch_types cbt on (cbt.chk_bat_typ_id= cb.chk_bat_typ_id) WHERE cb.chk_bat_id=cr.chk_bat_id)    BatchType " &
                                                                                    " , (SELECT Count(memo) FROM cc_claim_payments WHERE clm_hdr_id =" & ClmHdrId & ")      MemoCnt" &
                                                                                    " , ( SELECT DISTINCT p.pay_bat_id FROM check_reg_payment_details crpd JOIN claim_detail_payments cdp ON ( crpd.cdp_id = cdp.cdp_id ) JOIN payments p ON ( cdp.pym_id = p.pym_id ) WHERE crpd.chk_reg_id = cr.chk_reg_id)  PaymntBatchId " &
                                                                                    " , cr.instrument_type  PaymtType" &
                                                                                    " , DECODE(cr.instrument_type, 'EFT', cr.era_txn_id ,cr.chk_number )   PaymtNum " &
                                                                                    " , cr.era_txn_id                EraTxnId " &
                                                                                    " , et.era_bat_id                EraBatId " &
                                                                                    " , et.era_date					 EraClrDate" &
                                                                                " FROM  " &
                                                                                    " check_register cr " &
                                                                                    " LEFT JOIN bank_accounts ba ON(ba.bnk_acc_id=cr.bnk_acc_id) " &
                                                                                    " LEFT JOIN era_transactions    et ON(et.era_txn_id = cr.era_txn_id) " &
                                                                    " WHERE " &
                                                                                    " cr.chk_reg_id in (select crpd.chk_reg_id from check_reg_payment_details crpd, claim_details cd, claim_hdrs ch " &
                                                                                    " where crpd.clm_det_id = cd.clm_det_id " &
                                                                                    " and     cd.clm_hdr_id = ch.clm_hdr_id " &
                                                                                    " and    ch.clm_hdr_id =" & ClmHdrId & ") " &
                                                                    " ORDER BY cr.chk_reg_id desc " &
                                                                                    " ) q  WHERE  1 = 1 " &
                                            " ) "


            cmdChkDetail = New OracleCommand(query, conChkDetail)
            daChkDetail.SelectCommand = cmdChkDetail
            daChkDetail.Fill(dsChkDetail)
            For Each drChkDetail As DataRow In dsChkDetail.Tables(0).Rows
                ChkDetail = New CheckDetails
                ChkDetail.ChkRegId = drChkDetail("ChkRegId").ToString
                ChkDetail.BnkAccId = drChkDetail("BnkAccId").ToString
                ChkDetail.ChkNum = drChkDetail("ChkNum").ToString
                If drChkDetail("ChkDate").ToString <> "" Then
                    ChkDetail.ChkDate = Format(drChkDetail("ChkDate"), "MM-dd-yyyy")
                End If

                ChkDetail.ChkAmt = String.Format("{0:n}", drChkDetail("ChkAmt"))
                ChkDetail.DepAmt = String.Format("{0:n}", drChkDetail("DepAmt"))
                ChkDetail.status = drChkDetail("status").ToString
                If drChkDetail("VoidDate").ToString <> "" Then
                    ChkDetail.VoidDate = Format(drChkDetail("VoidDate"), "MM-dd-yyyy")
                End If
                If drChkDetail("EraClrDate").ToString <> "" Then
                    ChkDetail.EraClrDate = Format(drChkDetail("EraClrDate"), "MM-dd-yyyy")
                End If

                ChkDetail.VoidAmt = String.Format("{0:n}", drChkDetail("VoidAmt"))
                ChkDetail.reconStatus = drChkDetail("reconStatus").ToString
                ChkDetail.AccCode = drChkDetail("AccCode").ToString
                ChkDetail.AccDesc = drChkDetail("AccDesc").ToString
                ChkDetail.ChkRegType = drChkDetail("ChkRegType").ToString
                ChkDetail.BatchId = drChkDetail("BatchId").ToString
                ChkDetail.Memo = drChkDetail("Memo").ToString
                ChkDetail.BatchType = drChkDetail("BatchType").ToString
                ChkDetail.MemoCnt = drChkDetail("MemoCnt").ToString
                ChkDetail.PaymntBatchId = drChkDetail("PaymntBatchId").ToString
                ChkDetail.PaymtType = drChkDetail("PaymtType").ToString
                ChkDetail.PaymtNum = drChkDetail("PaymtNum").ToString
                ChkDetail.EraTxnId = drChkDetail("EraTxnId").ToString
                ChkDetail.EraBatId = drChkDetail("EraBatId").ToString
                ChkDetail.ErrMsg = "SUCCESS"
                ChkDetailList.Add(ChkDetail)
            Next
        Catch ex As Exception
            ChkDetail = New CheckDetails
            ChkDetail.ErrMsg = ex.Message.ToString
            ChkDetailList.Add(ChkDetail)
        Finally
            dsChkDetail.Clear()
            daChkDetail.Dispose()
            cmdChkDetail.Dispose()
            conChkDetail.Close()
        End Try
        Return ChkDetailList
    End Function

    'Added by Malathy on 02-Feb-2016 - To Get CCMemo Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetCCMemo(ByVal ClmHdrId As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim CCMemo As String = String.Empty
        Dim result = "SUCCESS"
        Try
            con.Open()
            query = " SELECT memo FROM cc_claim_payments WHERE clm_hdr_id =" & ClmHdrId

            cmd = con.CreateCommand
            cmd.CommandText = query
            CCMemo = cmd.ExecuteScalar.ToString()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return CCMemo
    End Function

    'Added by Malathy on 15-Jul-2015 - To Get Refund Request Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetRefundReq(ByVal ClmHdrId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of RefundReq)
        Dim conRefundReq As New OracleConnection
        conRefundReq.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdRefundReq As New OracleCommand
        Dim daRefundReq As New OracleDataAdapter
        Dim dsRefundReq As New DataSet()
        Dim refundReq As New RefundReq
        Dim query As String = String.Empty
        Dim l_sortExpressions As String
        Dim RefundReqList As New System.Collections.Generic.List(Of RefundReq)
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY PayEveHistId DESC "
        End If
        Try
            conRefundReq.Open()

            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    " peh.pay_eve_hist_id                         PayEveHistId" &
                                                                                    " ,(SELECT pet.event_type FROM payment_event_types pet WHERE pet.pay_eve_typ_id=peh.pay_eve_typ_id) EventType" &
                                                                                    " ,rrb.batch_date                               BatchDate" &
                                                                                    " ,rrb.batch_status                           BatchStatus" &
                                                                                    " ,peh.ref_bat_id                             RefBatId" &
                                                                                    " ,pmt.pay_bat_id 		                      PaymntBatchId" &
                                                                        " FROM " &
                                                                                    " payment_event_history peh " &
                                                                                    " LEFT JOIN refund_request_batches rrb ON(rrb.ref_bat_id=peh.ref_bat_id) " &
                                                                                    " JOIN payments pmt  ON (pmt.pym_id = peh.pym_id) " &
                                                                        " WHERE " &
                                                                                    " peh.pym_id IN ( " &
                                                                                     " SELECT " &
                                                                                            " peh.pym_id " &
                                                                                     " FROM " &
                                                                                            " claim_details 		cd " &
                                                                                            " JOIN claim_detail_payments 	cdp	ON	( cd.clm_det_id = cdp.clm_det_id ) " &
                                                                                            " JOIN payment_event_history 	peh 	ON	( cdp.pym_id = peh.pym_id ) " &
                                                                                     " WHERE " &
                                                                                             " cd.clm_hdr_id IN (" & ClmHdrId & ", clm_pkg.clm_get_sibling_id(" & ClmHdrId & ") ) " &
                                                                                     " ) " &
                                                                        " ORDER BY  " &
                                                                                      " peh.pay_eve_hist_id DESC " &
                                                            " ) q  WHERE  1 = 1 " &
                                                    " ) "

            cmdRefundReq = New OracleCommand(query, conRefundReq)
            daRefundReq.SelectCommand = cmdRefundReq
            daRefundReq.Fill(dsRefundReq)
            For Each drRefundReq As DataRow In dsRefundReq.Tables(0).Rows
                refundReq = New RefundReq
                refundReq.PayEveHistId = drRefundReq("PayEveHistId").ToString
                refundReq.EventType = drRefundReq("EventType").ToString

                If drRefundReq("BatchDate").ToString <> "" Then
                    refundReq.BatchDate = Format(drRefundReq("BatchDate"), "MM-dd-yyyy")
                End If

                refundReq.BatchStatus = drRefundReq("BatchStatus").ToString
                refundReq.RefBatId = drRefundReq("RefBatId").ToString
                refundReq.PaymntBatchId = drRefundReq("PaymntBatchId").ToString
                refundReq.ErrMsg = "SUCCESS"
                RefundReqList.Add(refundReq)
            Next
        Catch ex As Exception
            refundReq = New RefundReq
            refundReq.ErrMsg = ex.Message.ToString
            RefundReqList.Add(refundReq)
        Finally
            dsRefundReq.Clear()
            daRefundReq.Dispose()
            cmdRefundReq.Dispose()
            conRefundReq.Close()
        End Try
        Return RefundReqList
    End Function

    'Added by Malathy on 21-Jul-2015 - To Get RMI Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetRMI(ByVal ClmHdrId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of RMI)
        Dim conRMI As New OracleConnection
        conRMI.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdRMI As New OracleCommand
        Dim daRMI As New OracleDataAdapter
        Dim dsRMI As New DataSet()
        Dim rmi As New RMI
        Dim query As String = String.Empty
        Dim where As String = String.Empty
        Dim l_sortExpressions As String
        Dim RMIList As New System.Collections.Generic.List(Of RMI)
        If ClmHdrId <> "" Then

            where = "rmih.clm_hdr_id=" & ClmHdrId
        Else
            where = "rmih.clm_hdr_id=0"
        End If

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY creation_date DESC"
        End If
        Try
            conRMI.Open()
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    " rmih.examiner_comments           comments" &
                                                                                    " ,rmih.rmi_hdr_id                  RMINo" &
                                                                                    " ,rmih.recipient_type              recipient" &
                                                                                    " ,rmih.status                      status" &
                                                                                    " ,(SELECT p.fid_ssn FROM parties p WHERE p.pty_id=rmih.other_prov_pty_id)  ssn " &
                                                                                    " ,rmih.creation_date               rmiDate" &
                                                                                    " ,(SELECT ou.username FROM organization_users ou WHERE ou.org_usr_id=rmih.requester_org_usr_id)   requester " &
                                                                                    " ,rmih.rmi_printed_date            PrintedDate" &
                                                                                    " ,rmih.receiver_comments           RecComments" &
                                                                                    " ,rmih.rmi_received_date           ReceivedDate" &
                                                                                    " ,(SELECT ou.username FROM organization_users ou WHERE ou.org_usr_id=rmih.receiver_org_usr_id)    receiver " &
                                                                                    " , rmih.creation_date " &
                                                                                    " ,rmih.rmi_auto_route_date         RouteDate" &
                                                                                    " ,rmih.rmi_auto_routed_date        RoutedDate" &
                                                                                    " ,rmih.rmi_auto_denial_date        DenielDate" &
                                                                                    " ,rmih.rmi_auto_denied_date        DeniedDate" &
                                                                                    " ,rmih.rmi_void_date               VoidDate" &
                                                                        " FROM " &
                                                                                    " request_more_info_hdrs rmih " &
                                                                        " WHERE " &
                                                                                      where &
                                                                        " ORDER BY " &
                                                                                    " rmih.creation_date DESC " &
                                                            " ) q  WHERE  1 = 1 " &
                                                    " ) "
            cmdRMI = New OracleCommand(query, conRMI)
            daRMI.SelectCommand = cmdRMI
            daRMI.Fill(dsRMI)
            For Each drRMI As DataRow In dsRMI.Tables(0).Rows
                rmi = New RMI
                rmi.comments = drRMI("comments").ToString
                rmi.RMINo = drRMI("RMINo").ToString
                rmi.recipient = drRMI("recipient").ToString
                rmi.status = drRMI("status").ToString
                rmi.ssn = drRMI("ssn").ToString
                If drRMI("rmiDate").ToString <> "" Then
                    rmi.rmiDate = Format(drRMI("rmiDate"), "MM-dd-yyyy")
                End If

                rmi.requester = drRMI("requester").ToString
                If drRMI("PrintedDate").ToString <> "" Then
                    rmi.PrintedDate = Format(drRMI("PrintedDate"), "MM-dd-yyyy")
                End If

                rmi.RecComments = drRMI("RecComments").ToString
                If drRMI("ReceivedDate").ToString <> "" Then
                    rmi.ReceivedDate = Format(drRMI("ReceivedDate"), "MM-dd-yyyy")
                End If

                rmi.receiver = drRMI("receiver").ToString
                If drRMI("RouteDate").ToString <> "" Then
                    rmi.RouteDate = Format(drRMI("RouteDate"), "MM-dd-yyyy")
                End If

                If drRMI("RoutedDate").ToString <> "" Then
                    rmi.RoutedDate = Format(drRMI("RoutedDate"), "MM-dd-yyyy")
                End If
                If drRMI("DenielDate").ToString <> "" Then
                    rmi.DenielDate = Format(drRMI("DenielDate"), "MM-dd-yyyy")
                End If
                If drRMI("DeniedDate").ToString <> "" Then
                    rmi.DeniedDate = Format(drRMI("DeniedDate"), "MM-dd-yyyy")
                End If
                If drRMI("VoidDate").ToString <> "" Then
                    rmi.VoidDate = Format(drRMI("VoidDate"), "MM-dd-yyyy")
                End If

                rmi.ErrMsg = "SUCCESS"
                RMIList.Add(rmi)
            Next
        Catch ex As Exception
            rmi = New RMI
            rmi.ErrMsg = ex.Message.ToString
            RMIList.Add(rmi)
        Finally
            dsRMI.Clear()
            daRMI.Dispose()
            cmdRMI.Dispose()
            conRMI.Close()
        End Try
        Return RMIList
    End Function

    'Added by Malathy on 23-Jul-2015 - To Get EOB Comments Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetEOBComment(ByVal ClmHdrId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of EOBComment)
        Dim conEOB As New OracleConnection
        conEOB.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdEOB As New OracleCommand
        Dim daEOB As New OracleDataAdapter
        Dim dsEOB As New DataSet()
        Dim EOBComment As New EOBComment
        Dim query As String = String.Empty
        Dim where As String = String.Empty
        Dim l_sortExpressions As String
        Dim EOBCommentList As New System.Collections.Generic.List(Of EOBComment)
        If ClmHdrId <> "" Then

            where = "cec.clm_hdr_id=" & ClmHdrId
        Else
            where = "cec.clm_hdr_id=0"
        End If
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY Code "
        End If
        Try
            conEOB.Open()
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    " cec.clm_eob_id        ClmEobId" &
                                                                                    " ,ec.eob_code          Code" &
                                                                                    " ,ec.eob_comment       Comments" &
                                                                        " FROM  " &
                                                                                    " claim_eob_comments cec " &
                                                                                    " JOIN eob_comments ec ON(ec.eob_id=cec.eob_id) " &
                                                                        " WHERE " &
                                                                                    where &
                                                                        " ORDER BY " &
                                                                                    " Code " &
                                                                        " ) q  WHERE  1 = 1 " &
                                                    " ) "
            cmdEOB = New OracleCommand(query, conEOB)
            daEOB.SelectCommand = cmdEOB
            daEOB.Fill(dsEOB)
            For Each drEOB As DataRow In dsEOB.Tables(0).Rows
                EOBComment = New EOBComment
                EOBComment.ClmEobId = drEOB("ClmEobId").ToString
                EOBComment.Code = drEOB("Code").ToString
                EOBComment.Comments = drEOB("Comments").ToString
                EOBComment.ErrMsg = "SUCCESS"
                EOBCommentList.Add(EOBComment)
            Next
        Catch ex As Exception
            EOBComment = New EOBComment
            EOBComment.ErrMsg = ex.Message.ToString
            EOBCommentList.Add(EOBComment)
        Finally
            dsEOB.Clear()
            daEOB.Dispose()
            cmdEOB.Dispose()
            conEOB.Close()
        End Try
        Return EOBCommentList
    End Function

    'Added by Malathy on 27-Jul-2015 - To Get Flex Manual Claim Details in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetMBI(ByVal ClmHdrId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of MBI)
        Dim conMBI As New OracleConnection
        conMBI.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdMBI As New OracleCommand
        Dim daMBI As New OracleDataAdapter
        Dim dsMBI As New DataSet()
        Dim MBI As New MBI
        Dim query As String = String.Empty
        Dim where As String = String.Empty
        Dim l_sortExpressions As String
        Dim MBIList As New System.Collections.Generic.List(Of MBI)
        If ClmHdrId <> "" Then

            where = "vfmc.clm_hdr_id=" & ClmHdrId
        Else
            where = "vfmc.clm_hdr_id=0"
        End If
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY batch_date DESC, clm_det_id"
        End If
        Try
            conMBI.Open()
            query = "SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                                                        " SELECT " &
                                                                                    "  vfmc.batch_date  batch_date " &
                                                                                    " , vfmc.clm_det_id " &
                                                                                    " , vfmc.requested_claim_amount " &
                                                                                    " , vfmc.approved_claim_amount " &
                                                                                    " , vfmc.denied_claim_amount " &
                                                                                    " , vfmc.status " &
                                                                                    " , vfmc.mbi_resp_code " &
                                                                                    " , vfmc.resp_description " &
                                                                        " FROM  " &
                                                                                    " vw_flex_manual_claims vfmc " &
                                                                        " WHERE " &
                                                                                    where &
                                                                        " ORDER BY " &
                                                                                    " vfmc.batch_date DESC, vfmc.clm_det_id " &
                                                                        " ) q  WHERE  1 = 1 " &
                                                    " ) "
            cmdMBI = New OracleCommand(query, conMBI)
            daMBI.SelectCommand = cmdMBI
            daMBI.Fill(dsMBI)
            For Each drMBI As DataRow In dsMBI.Tables(0).Rows
                MBI = New MBI
                If drMBI("batch_date").ToString <> "" Then
                    MBI.batch_date = Format(drMBI("batch_date"), "MM-dd-yyyy")
                End If

                MBI.requested_claim_amount = String.Format("{0:n}", drMBI("requested_claim_amount"))
                MBI.approved_claim_amount = String.Format("{0:n}", drMBI("approved_claim_amount"))
                MBI.denied_claim_amount = String.Format("{0:n}", drMBI("denied_claim_amount"))
                MBI.status = drMBI("status").ToString
                MBI.mbi_resp_code = drMBI("mbi_resp_code").ToString
                MBI.resp_description = drMBI("resp_description").ToString
                MBI.ErrMsg = "SUCCESS"
                MBIList.Add(MBI)
            Next
        Catch ex As Exception
            MBI = New MBI
            MBI.ErrMsg = ex.Message.ToString
            MBIList.Add(MBI)
        Finally
            dsMBI.Clear()
            daMBI.Dispose()
            cmdMBI.Dispose()
            conMBI.Close()
        End Try
        Return MBIList
    End Function

    '' Malathy changed query into named routine 
    <WebMethod(EnableSession:=True)>
    Public Function GetEOBReportDet(ByVal ClmHdrId As String, ByVal NeedBatID As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim ClaimProcessed As String = String.Empty
        Dim result = String.Empty

        If NeedBatID = "NO" Then
            Try
                con.Open()
                query = " SELECT clm_rou_pkg.claim_is_processed(" & ClmHdrId & ") FROM dual "
                cmd = con.CreateCommand
                cmd.CommandText = query
                ClaimProcessed = cmd.ExecuteScalar.ToString()
                result = "SUCCESS|" + ClaimProcessed
            Catch ex As Exception
                result = "ERROR|" + ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try

        ElseIf NeedBatID = "YES" Then
            Dim errMsg, ClmProcessed, ChkBatId, EraBatId As OracleParameter
            Try
                query = " BEGIN " &
                                                   " :P_CLAIM_PROCESSED := clm_rou_pkg.claim_is_processed(:P_CLM_HDR_ID) ; " &
                                                   " BEGIN " &
                                                        " SELECT *  INTO  " &
                                                                        " :P_CHK_BAT_ID  " &
                                                                        " , :P_ERA_BAT_ID  " &
                                                        " FROM ( " &
                                                                "SELECT  " &
                                                                        " cr.chk_bat_id   " &
                                                                        " , et.era_bat_id   " &
                                                                " FROM    " &
                                                                        " check_register cr    " &
                                                                        " LEFT JOIN era_transactions et ON ( cr.era_txn_id = et.era_txn_id )     " &
                                                                " WHERE   " &
                                                                        " cr.chk_reg_id in   " &
                                                                                        " ( SELECT    " &
                                                                                                                        " crpd.chk_reg_id    " &
                                                                                                        " FROM    " &
                                                                                                                        " check_reg_payment_details crpd  " &
                                                                                                                        " , claim_details cd  " &
                                                                                                                        " , claim_hdrs ch    " &
                                                                                                       "  WHERE    " &
                                                                                                                        " crpd.clm_det_id = cd.clm_det_id    " &
                                                                                                                        " AND   cd.clm_hdr_id = ch.clm_hdr_id    " &
                                                                                                                        " AND   ch.clm_hdr_id = :P_CLM_HDR_ID   " &
                                                                                        " )   " &
                                                                                        " AND DECODE(cr.instrument_type, 'EFT', NVL(cr.era_txn_id, 0), 1) <> 0   " &
                                                        " ORDER BY cr.chk_reg_id desc " &
                                                        " ) WHERE rownum = 1 ; " &
                                                    " EXCEPTION " &
                                                            " WHEN NO_DATA_FOUND THEN " &
                                                                " :P_CHK_BAT_ID := '' ; " &
                                                            " WHEN OTHERS THEN " &
                                                                " :P_MESSAGE := SQLERRM ; " &
                                                                " :P_CHK_BAT_ID := '' ;" &
                                                                " return ; " &
                                                    " END ; " &
                                                    " :P_MESSAGE := 'SUCCESS';  " &
                                    " EXCEPTION  " &
                                                    " WHEN OTHERS THEN  " &
                                                    " :P_MESSAGE := SQLERRM ;  " &
                                    " END ;       "

                con.Open()
                cmd = New OracleCommand(query, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = ClmHdrId

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = ParameterDirection.Output
                cmd.Parameters.Add(errMsg)

                ClmProcessed = New OracleParameter("P_CLAIM_PROCESSED", OracleType.Char, 2000)
                ClmProcessed.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ClmProcessed)

                ChkBatId = New OracleParameter("P_CHK_BAT_ID", OracleType.Char, 2000)
                ChkBatId.Direction = ParameterDirection.Output
                cmd.Parameters.Add(ChkBatId)

                EraBatId = New OracleParameter("P_ERA_BAT_ID", OracleType.Char, 2000)
                EraBatId.Direction = ParameterDirection.Output
                cmd.Parameters.Add(EraBatId)

                cmd.ExecuteNonQuery()

                errMsg.Value = errMsg.Value.ToString().Trim()
                ClmProcessed.Value = ClmProcessed.Value.ToString().Trim()
                ChkBatId.Value = ChkBatId.Value.ToString().Trim()
                EraBatId.Value = EraBatId.Value.ToString().Trim()

                If errMsg.Value = "SUCCESS" Then
                    result = String.Format("{0}|{1}|{2}|{3}", errMsg.Value, ClmProcessed.Value, ChkBatId.Value.ToString, EraBatId.Value.ToString)
                End If
            Catch ex As Exception
                result = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return result

        'Dim con As OracleConnection
        'Dim cmd As OracleCommand
        'Dim l_ConnStr As New ConnString
        'Dim Result As String
        'Dim errMsg, ClmProcessed, ChkBatId As OracleParameter
        'con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        'Try
        '    Dim query As String = " BEGIN " & _
        '                                       " :P_CLAIM_PROCESSED := clm_rou_pkg.claim_is_processed(:P_CLM_HDR_ID) ; " & _
        '                                       " BEGIN " & _
        '                                            " SELECT  " & _
        '                                                            " cr.chk_bat_id   " & _
        '                                            " INTO  " & _
        '                                                            " :P_CHK_BAT_ID  " & _
        '                                            " FROM    " & _
        '                                                            " check_register cr    " & _
        '                                            " WHERE   " & _
        '                                                            " cr.chk_reg_id in   " & _
        '                                                                            " ( SELECT    " & _
        '                                                                                                            " crpd.chk_reg_id    " & _
        '                                                                                            " FROM    " & _
        '                                                                                                            " check_reg_payment_details crpd  " & _
        '                                                                                                            " , claim_details cd  " & _
        '                                                                                                            " , claim_hdrs ch    " & _
        '                                                                                           "  WHERE    " & _
        '                                                                                                            " crpd.clm_det_id = cd.clm_det_id    " & _
        '                                                                                                            " AND   cd.clm_hdr_id = ch.clm_hdr_id    " & _
        '                                                                                                            " AND   ch.clm_hdr_id = :P_CLM_HDR_ID   " & _
        '                                                                            " ) ;  " & _
        '                                        " EXCEPTION " & _
        '                                                " WHEN NO_DATA_FOUND THEN " & _
        '                                                    " :P_CHK_BAT_ID := '' ; " & _
        '                                                " WHEN OTHERS THEN " & _
        '                                                    " :P_MESSAGE := SQLERRM ; " & _
        '                                                    " :P_CHK_BAT_ID := '' ;" & _
        '                                                    " return ; " & _
        '                                        " END ; " & _
        '                                        " :P_MESSAGE := 'SUCCESS';  " & _
        '                        " EXCEPTION  " & _
        '                                        " WHEN OTHERS THEN  " & _
        '                                        " :p_MESSAGE := SQLERRM ;  " & _
        '                        " END ;       "

        '    con.Open()
        '    cmd = New OracleCommand(query, con)
        '    cmd.CommandType = Data.CommandType.Text
        '    cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = ClmHdrId

        '    errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
        '    errMsg.Direction = ParameterDirection.Output
        '    cmd.Parameters.Add(errMsg)

        '    ClmProcessed = New OracleParameter("P_CLAIM_PROCESSED", OracleType.Char, 2000)
        '    ClmProcessed.Direction = ParameterDirection.Output
        '    cmd.Parameters.Add(ClmProcessed)

        '    ChkBatId = New OracleParameter("P_CHK_BAT_ID", OracleType.Char, 2000)
        '    ChkBatId.Direction = ParameterDirection.Output
        '    cmd.Parameters.Add(ChkBatId)
        '    cmd.ExecuteNonQuery()
        '    errMsg.Value = errMsg.Value.ToString().Trim()
        '    ClmProcessed.Value = ClmProcessed.Value.ToString().Trim()
        '    ChkBatId.Value = ChkBatId.Value.ToString().Trim()
        '    If errMsg.Value = "SUCCESS" Then
        '        Result = String.Format("{0}|{1}|{2}", errMsg.Value, ClmProcessed.Value, ChkBatId.Value.ToString)
        '    End If
        'Catch ex As Exception
        '    Result = ex.Message.ToString
        'Finally
        '    cmd.Dispose()
        '    con.Close()
        'End Try
        'Return Result

        'Dim con As New OracleConnection
        'con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        'Dim cmd As New OracleCommand
        'Dim da As New OracleDataAdapter
        'Dim ds As New DataSet()
        'Dim EOBRep As New EOBRep
        'Dim query As String = String.Empty
        'Dim EOBList As New System.Collections.Generic.List(Of EOBRep)

        'Try
        '    con.Open()
        '    query = " SELECT " & _
        '                        "  clm_rou_pkg.claim_is_processed(" & ClmHdrId & ") clmProcessed" & _
        '                        ", ecs_pkg.const_true constTrue" & _
        '                        " , (" & _
        '                                " SELECT " & _
        '                                        " cr.chk_bat_id " & _
        '                                " FROM " & _
        '                                        " check_register cr " & _
        '                                " WHERE" & _
        '                                        " cr.chk_reg_id in (" & _
        '                                                                " SELECT " & _
        '                                                                            " crpd.chk_reg_id " & _
        '                                                                " FROM " & _
        '                                                                            " check_reg_payment_details crpd," & _
        '                                                                            " claim_details cd, claim_hdrs ch " & _
        '                                                                " WHERE " & _
        '                                                                            " crpd.clm_det_id = cd.clm_det_id " & _
        '                                                                            " AND   cd.clm_hdr_id = ch.clm_hdr_id " & _
        '                                                                            " AND   ch.clm_hdr_id =" & ClmHdrId & _
        '                                                            ")" & _
        '                            ")      BatchId" & _
        '                " FROM " & _
        '                           " DUAL "

        '    cmd = New OracleCommand(query, con)
        '    da.SelectCommand = cmd
        '    da.Fill(ds)
        '    For Each drEOB As DataRow In ds.Tables(0).Rows
        '        EOBRep = New EOBRep
        '        EOBRep.clmProcessed = drEOB("clmProcessed").ToString
        '        EOBRep.constTrue = drEOB("constTrue").ToString
        '        EOBRep.BatchId = drEOB("BatchId").ToString
        '        EOBRep.ErrMsg = "SUCCESS"
        '        EOBList.Add(EOBRep)
        '    Next
        'Catch ex As Exception
        '    EOBRep = New EOBRep
        '    EOBRep.ErrMsg = ex.Message.ToString
        '    EOBList.Add(EOBRep)
        'Finally
        '    ds.Clear()
        '    da.Dispose()
        '    cmd.Dispose()
        '    con.Close()
        'End Try
        'Return EOBList
    End Function

    'Added by Malathy on 03-Aug-2015 - To Get Claim History in claim Query
    <WebMethod(EnableSession:=True)>
    Public Function GetClmHistory(ByVal ClmHdrId As String) As System.Collections.Generic.IList(Of ClmHistory)
        Dim conHist As New OracleConnection
        conHist.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdHist As New OracleCommand
        Dim daHist As New OracleDataAdapter
        Dim dsHist As New DataSet()
        Dim ClaimHistory As New ClmHistory
        Dim query As String = String.Empty
        Dim HistoryList As New System.Collections.Generic.List(Of ClmHistory)

        Try
            conHist.Open()
            query = " SELECT " &
                             " clm_pkg.get_clm_age(" & ClmHdrId & ") ClmAge" &
                             " , display_action_date " &
                             " , action " &
                             " , in_out_box " &
                             " , username " &
                             " , comments " &
                    " FROM " &
                            " claim_history_view " &
                    " WHERE " &
                            " clm_hdr_id= " & ClmHdrId &
                    " ORDER BY " &
                            " action_date, sta_his_id "

            cmdHist = New OracleCommand(query, conHist)
            daHist.SelectCommand = cmdHist
            daHist.Fill(dsHist)
            For Each drHist As DataRow In dsHist.Tables(0).Rows
                ClaimHistory = New ClmHistory
                ClaimHistory.display_action_date = drHist("display_action_date").ToString
                ClaimHistory.action = drHist("action").ToString
                ClaimHistory.in_out_box = drHist("in_out_box").ToString
                ClaimHistory.username = drHist("username").ToString
                ClaimHistory.comments = drHist("comments").ToString
                ClaimHistory.ClmAge = drHist("ClmAge").ToString
                ClaimHistory.ErrMsg = "SUCCESS"
                HistoryList.Add(ClaimHistory)
            Next
        Catch ex As Exception
            ClaimHistory = New ClmHistory
            ClaimHistory.ErrMsg = ex.Message.ToString
            HistoryList.Add(ClaimHistory)
        Finally
            dsHist.Clear()
            daHist.Dispose()
            cmdHist.Dispose()
            conHist.Close()
        End Try
        Return HistoryList
    End Function

    'Added by Malathy on 18-Aug-2015 - To Get Referring physician detail in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbPhyAndProv(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""

        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        whereCond = "AND exists(select 1 from party_usages pu, party_types pt " &
                    " where pu.pty_id = pav.pty_id and pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code='PRO')  " &
                    " AND address_type = 'BILLTO' " &
                    " AND exists(SELECT 1 FROM parties WHERE pty_id = pav.pty_id AND provider_category IS NULL) "

        EnterKeyCond = String.Format(" ( pav.fid_ssn like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT *" &
                            "FROM  (" &
                                        " SELECT " &
                                                        " pav.pty_id " &
                                                        " , pav.add_id " &
                                                        " , pav.fid_ssn " &
                                                        " , pav.pty_name " &
                                                        " , pav.address " &
                                                        " , TO_CHAR(pav.effective_date,'MM-DD-YYYY')    effective_date " &
                                                        " , TO_CHAR(pav.termination_date,'MM-DD-YYYY')  termination_date " &
                                            " FROM " &
                                                        " party_address_view pav" &
                                            " WHERE " &
                                                        EnterKeyCond &
                                                        whereCond &
                                            " ORDER BY " &
                                                        " pav.fid_ssn, pav.pty_name) "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daProv As New OracleDataAdapter(cmd)
            Dim dtProv As New DataTable()

            Try
                con.Open()
                daProv.Fill(dtProv)

                For Each dtRow As DataRow In dtProv.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("add_id") = dtRow("add_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                    itemData.Attributes("address") = dtRow("address").ToString()
                    itemData.Attributes("effective_date") = dtRow("effective_date").ToString()
                    itemData.Attributes("termination_date") = dtRow("termination_date").ToString()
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
                dtProv.Dispose()
                daProv.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 19-Aug-2015 - To Get Provider Name detail in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbPhyAndProvName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        whereCond = "AND exists(select 1 from party_usages pu, party_types pt " &
                    " where pu.pty_id = pav.pty_id and pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code='PRO')  " &
                    " AND address_type = 'BILLTO' " &
                    " AND exists(SELECT 1 FROM parties WHERE pty_id = pav.pty_id AND provider_category IS NULL) "

        EnterKeyCond = String.Format(" ( pav.pty_name like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT *" &
                            "FROM  (" &
                                    " SELECT " &
                                                    " pav.pty_id " &
                                                     " , pav.add_id " &
                                                    " , pav.fid_ssn " &
                                                    " , pav.pty_name " &
                                                    " , pav.address " &
                                                    " , TO_CHAR(pav.effective_date,'MM-DD-YYYY')    effective_date " &
                                                    " , TO_CHAR(pav.termination_date,'MM-DD-YYYY')  termination_date " &
                                        " FROM " &
                                                    " party_address_view pav" &
                                        " WHERE " &
                                                    EnterKeyCond &
                                                    whereCond &
                                        " ORDER BY " &
                                                    " pav.pty_name, pav.fid_ssn) WHERE rownum <= 50"
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daProv As New OracleDataAdapter(cmd)
            Dim dtProv As New DataTable()

            Try
                con.Open()
                daProv.Fill(dtProv)

                For Each dtRow As DataRow In dtProv.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_name").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("add_id") = dtRow("add_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                    itemData.Attributes("address") = dtRow("address").ToString()
                    itemData.Attributes("effective_date") = dtRow("effective_date").ToString()
                    itemData.Attributes("termination_date") = dtRow("termination_date").ToString()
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
                dtProv.Dispose()
                daProv.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 25-Aug-2015 - To Get Provider Name detail in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbBillAndFacAddress(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""

        Dim query As String
        Dim matchStr As String = ""

        If context("pty_id").ToString <> "" And context("add_type_code").ToString <> "" Then


            query = " SELECT " &
                                 " adr.add_id " &
                                 " ,SUBSTR(pty_pkg.get_pty_name(adr.pty_id), 1, 30) name " &
                                 " ,SUBSTR(clm_pkg.get_address(adr.add_id), 1, 255) address " &
                                 " , TO_CHAR(adr.effective_date,'MM-DD-YYYY') effective_date " &
                                 " ,TO_CHAR(adr.termination_date,'MM-DD-YYYY') termination_date" &
                                 " ,pty.fid_ssn " &
                                 " ,at.add_type_code " &
                    " FROM " &
                                 " parties 			    pty " &
                                 " JOIN addresses		adr ON (adr.pty_id = pty.pty_id) " &
                                 " JOIN address_types	at  ON (at.add_type_id = adr.add_type_id) " &
                    " WHERE " &
                                 " pty.pty_id =" & context("pty_id").ToString &
                                 " AND pty.provider_category IS NULL " &
                                 " AND EXISTS " &
                                          " ( " &
                                                   " SELECT " &
                                                                " 1 " &
                                                   " FROM " &
                                                                " party_usages	 pu " &
                                                                " JOIN party_types pt ON (pt.pty_typ_id = pu.pty_typ_id) " &
                                                   " WHERE " &
                                                                " pu.pty_id = pty.pty_id " &
                                                                " AND pt.pty_typ_code = 'PRO' " &
                                          " ) " &
                                         " AND at.add_type_code ='" & context("add_type_code").ToString & "'" &
                    " ORDER BY " &
                                        "pty.name, pty.first_name"

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daProv As New OracleDataAdapter(cmd)
            Dim dtProv As New DataTable()

            Try

                con.Open()
                daProv.Fill(dtProv)

                For Each dtRow As DataRow In dtProv.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("address").ToString()
                    itemData.Value = dtRow("add_id").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
                    itemData.Attributes("address") = dtRow("address").ToString()
                    itemData.Attributes("effective_date") = dtRow("effective_date").ToString()
                    itemData.Attributes("termination_date") = dtRow("termination_date").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("add_type_code") = dtRow("add_type_code").ToString()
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
                dtProv.Dispose()
                daProv.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 25-Aug-2015 - To Get Provider Name detail in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbPrecert(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""

        Dim query As String
        Dim matchStr As String = ""


        query = " SELECT " &
                        " pre_cert_id " &
                        " , pre_cert_code " &
                        " , TO_CHAR(sch_auth_date,'MM-DD-YYYY')  sch_auth_date" &
                        " , TO_CHAR(sch_surgery_date,'MM-DD-YYYY') sch_surgery_date" &
                        " , description " &
                " FROM " &
                        " pre_certs " &
                " WHERE " &
                         " patient_pty_id=" & context("patient_pty_id").ToString &
                " ORDER BY " &
                        " pre_cert_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daProv As New OracleDataAdapter(cmd)
        Dim dtProv As New DataTable()

        Try

            con.Open()
            daProv.Fill(dtProv)

            For Each dtRow As DataRow In dtProv.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pre_cert_code").ToString()
                itemData.Value = dtRow("pre_cert_id").ToString()
                itemData.Attributes("pre_cert_code") = dtRow("pre_cert_code").ToString()
                itemData.Attributes("sch_auth_date") = dtRow("sch_auth_date").ToString()
                itemData.Attributes("sch_surgery_date") = dtRow("sch_surgery_date").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtProv.Dispose()
            daProv.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    'Added by Malathy on 28-Aug-2015 - To Get Network detail in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetClmNetwork(ByVal pty_id As String) As System.Collections.Generic.IList(Of Network)
        Dim conNetwork As New OracleConnection
        conNetwork.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdNetwork As New OracleCommand
        Dim daNetwork As New OracleDataAdapter
        Dim dsNetwork As New DataSet()
        Dim ClaimNetwork As New Network
        Dim query As String = String.Empty
        Dim NetworkList As New System.Collections.Generic.List(Of Network)

        Try
            conNetwork.Open()
            query = " SELECT " &
                                " pty_id_provider " &
                                " ,(select p.pty_num from parties p where p.pty_id=pn.pty_id_network) netwrk " &
                                " , TO_CHAR(effective_date,'MM-DD-YYYY') effective_date" &
                                " ,TO_CHAR(termination_date,'MM-DD-YYYY') termination_date" &
                    " FROM " &
                                " provider_networks pn " &
                    " WHERE " &
                                "pty_id_provider=" & pty_id &
                    " ORDER BY " &
                                " effective_date DESC "

            cmdNetwork = New OracleCommand(query, conNetwork)
            daNetwork.SelectCommand = cmdNetwork
            daNetwork.Fill(dsNetwork)
            For Each drNetwork As DataRow In dsNetwork.Tables(0).Rows
                ClaimNetwork = New Network
                ClaimNetwork.netwrk = drNetwork("netwrk").ToString
                ClaimNetwork.effective_date = drNetwork("effective_date").ToString
                ClaimNetwork.termination_date = drNetwork("termination_date").ToString
                ClaimNetwork.ErrMsg = "SUCCESS"
                NetworkList.Add(ClaimNetwork)
            Next
        Catch ex As Exception
            ClaimNetwork = New Network
            ClaimNetwork.ErrMsg = ex.Message.ToString
            NetworkList.Add(ClaimNetwork)
        Finally
            dsNetwork.Clear()
            daNetwork.Dispose()
            cmdNetwork.Dispose()
            conNetwork.Close()
        End Try
        Return NetworkList
    End Function

    'Added by Malathy on 28-Aug-2015 - To Get RMI Other Provider detail in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbRMIOthProv(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        whereCond = " AND exists(select 1 from party_usages pu, party_types pt " &
                    " WHERE pu.pty_id = pty_add.pty_id AND pt.pty_typ_id=pu.pty_typ_id AND pt.pty_typ_code='PRO')  " &
                    " and'" & context("recipient_type").ToString & "'= 'OTHER_PROVIDER' " &
                    " AND address_type = 'BILLTO' " &
                    " AND exists(SELECT 1 FROM parties WHERE pty_id = pty_add.pty_id AND provider_category IS NULL) "

        EnterKeyCond = String.Format(" (  pty_add.fid_ssn like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT *" &
                            "FROM  (" &
                                        " SELECT " &
                                                        " pty_add.pty_id " &
                                                        " , pty_add.add_id " &
                                                        " , pty_add.fid_ssn " &
                                                        " , pty_add.pty_name " &
                                                        " , pty_add.address " &
                                                        " , TO_CHAR(pty_add.effective_date,'MM-DD-YYYY')    effective_date " &
                                                        " , TO_CHAR(pty_add.termination_date,'MM-DD-YYYY')  termination_date " &
                                            " FROM " &
                                                        " party_address_view pty_add" &
                                            " WHERE " &
                                                        EnterKeyCond &
                                                        whereCond &
                                            " ORDER BY " &
                                                        " pty_add.fid_ssn, pty_add.pty_name" &
                                    " ) " &
                          " WHERE " &
                                    " rownum <= 50"
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daProv As New OracleDataAdapter(cmd)
            Dim dtProv As New DataTable()

            Try

                con.Open()
                daProv.Fill(dtProv)

                For Each dtRow As DataRow In dtProv.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("fid_ssn").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("add_id") = dtRow("add_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                    itemData.Attributes("address") = dtRow("address").ToString()
                    itemData.Attributes("effective_date") = dtRow("effective_date").ToString()
                    itemData.Attributes("termination_date") = dtRow("termination_date").ToString()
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
                dtProv.Dispose()
                daProv.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 28-Aug-2015 - To Get Provider Name detail in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbRMIProviderName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        whereCond = " AND exists(select 1 from party_usages pu, party_types pt " &
                    " where pu.pty_id = pav.pty_id and pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code='PRO')  " &
                    " and'" & context("recipient_type").ToString & "'= 'OTHER_PROVIDER' " &
                    " AND address_type = 'BILLTO' " &
                    " AND exists(SELECT 1 FROM parties WHERE pty_id = pav.pty_id AND provider_category IS NULL) "

        EnterKeyCond = String.Format(" ( pav.pty_name like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT *" &
                            "FROM  (" &
                                    " SELECT " &
                                                    " pav.pty_id " &
                                                    " , pav.add_id " &
                                                    " , pav.fid_ssn " &
                                                    " , pav.pty_name " &
                                                    " , pav.address " &
                                                    " , TO_CHAR(pav.effective_date,'MM-DD-YYYY')    effective_date " &
                                                    " , TO_CHAR(pav.termination_date,'MM-DD-YYYY')  termination_date " &
                                        " FROM " &
                                                    " party_address_view pav" &
                                        " WHERE " &
                                                    EnterKeyCond &
                                                    whereCond &
                                        " ORDER BY " &
                                                    " pav.pty_name, pav.fid_ssn) WHERE rownum <= 50"
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daProv As New OracleDataAdapter(cmd)
            Dim dtProv As New DataTable()

            Try

                con.Open()
                daProv.Fill(dtProv)

                For Each dtRow As DataRow In dtProv.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_name").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("add_id") = dtRow("add_id").ToString()
                    itemData.Attributes("fid_ssn") = dtRow("fid_ssn").ToString()
                    itemData.Attributes("pty_name") = dtRow("pty_name").ToString()
                    itemData.Attributes("address") = dtRow("address").ToString()
                    itemData.Attributes("effective_date") = dtRow("effective_date").ToString()
                    itemData.Attributes("termination_date") = dtRow("termination_date").ToString()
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
                dtProv.Dispose()
                daProv.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 25-Sep-2015 - To Get Other RMI for the patient in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetOtherRMIHdrs(ByVal filterExpressionsAsSQL As String, ByVal sortExpressions As String, ByVal ClmHdrId As String, ByVal PatientPtyId As String) As System.Collections.Generic.IList(Of RMIHdrs)
        Dim conRMIHdrs As New OracleConnection
        conRMIHdrs.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdRMIHdrs As New OracleCommand
        Dim daRMIHdrs As New OracleDataAdapter
        Dim dsRMIHdrs As New DataSet()
        Dim RMIHdrs As New RMIHdrs
        Dim query As String = String.Empty
        Dim RMIHdrsList As New System.Collections.Generic.List(Of RMIHdrs)
        Dim l_sortExpressions As String

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY creation_date DESC "
        End If

        Try
            conRMIHdrs.Open()

            query = "SELECT * FROM ( " &
                                     "SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                           " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                      " FROM ( " &
                " SELECT   " &
                            "   rmih.examiner_comments           comments " &
                            " , rmih.rmi_hdr_id                  RMINo " &
                            " , (select claim_ref from claim_hdrs ch where ch.clm_hdr_id=rmih.clm_hdr_id) claimRef " &
                            " , rmih.recipient_type              recipient " &
                            " , rmih.status                      status " &
                            " , (SELECT p.fid_ssn FROM parties p WHERE p.pty_id=rmih.other_prov_pty_id)  ssn " &
                            " , pav.pty_name PtyName " &
                            " , pav.address   Address " &
                            " , rmih.creation_date      creation_date" &
                            " , TRUNC(rmih.creation_date)             rmiDate " &
                            " , (SELECT username FROM organization_users ou WHERE ou.org_usr_id=rmih.requester_org_usr_id)   requester " &
                            " ,  TRUNC(rmih.rmi_printed_date)        PrintedDate " &
                            " , rmih.receiver_comments                                 RecComments " &
                            " ,  TRUNC(rmih.rmi_received_date)         ReceivedDate " &
                            " , (SELECT username FROM organization_users ou WHERE ou.org_usr_id=rmih.receiver_org_usr_id)    receiver " &
                            " ,  TRUNC(rmih.rmi_auto_route_date)       RouteDate " &
                            " ,  TRUNC(rmih.rmi_auto_routed_date)      RoutedDate " &
                            " ,  TRUNC(rmih.rmi_void_date)              VoidDate " &
                            " ,  TRUNC(rmih.rmi_auto_denial_date)      DenialDate " &
                            " ,  TRUNC(rmih.rmi_auto_denied_date)       DeniedDate  " &
                       " FROM " &
                            " request_more_info_hdrs rmih " &
                            " LEFT JOIN party_address_view pav ON(pav.add_id=rmih.other_prov_add_id) " &
                      " WHERE " &
                            " rmih.rmi_hdr_id IN (SELECT rmi_hdr_id FROM request_more_info_hdrs " &
                            " WHERE patient_pty_id = " & PatientPtyId &
                            " MINUS " &
                            " SELECT rmi_hdr_id FROM request_more_info_hdrs where clm_hdr_id = " & ClmHdrId & ") " &
                     " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper &
                                " ) "


            cmdRMIHdrs = New OracleCommand(query, conRMIHdrs)
            daRMIHdrs.SelectCommand = cmdRMIHdrs
            daRMIHdrs.Fill(dsRMIHdrs)

            For Each drRMIHdrs As DataRow In dsRMIHdrs.Tables(0).Rows
                RMIHdrs = New RMIHdrs
                RMIHdrs.comments = drRMIHdrs("comments").ToString
                RMIHdrs.RMINo = drRMIHdrs("RMINo").ToString
                RMIHdrs.claimRef = drRMIHdrs("claimRef").ToString
                RMIHdrs.recipient = drRMIHdrs("recipient").ToString
                RMIHdrs.status = drRMIHdrs("status").ToString
                RMIHdrs.ssn = drRMIHdrs("ssn").ToString
                RMIHdrs.PtyName = drRMIHdrs("PtyName").ToString
                RMIHdrs.Address = drRMIHdrs("Address").ToString
                If drRMIHdrs("rmiDate").ToString <> "" Then
                    RMIHdrs.rmiDate = Format(drRMIHdrs("rmiDate"), "MM-dd-yyyy")
                End If
                RMIHdrs.requester = drRMIHdrs("requester").ToString
                If drRMIHdrs("PrintedDate").ToString <> "" Then
                    RMIHdrs.PrintedDate = Format(drRMIHdrs("PrintedDate"), "MM-dd-yyyy")
                End If
                RMIHdrs.RecComments = drRMIHdrs("RecComments").ToString
                If drRMIHdrs("ReceivedDate").ToString <> "" Then
                    RMIHdrs.ReceivedDate = Format(drRMIHdrs("ReceivedDate"), "MM-dd-yyyy")
                End If
                RMIHdrs.receiver = drRMIHdrs("receiver").ToString
                If drRMIHdrs("RouteDate").ToString <> "" Then
                    RMIHdrs.RouteDate = Format(drRMIHdrs("RouteDate"), "MM-dd-yyyy")
                End If
                If drRMIHdrs("RoutedDate").ToString <> "" Then
                    RMIHdrs.RoutedDate = Format(drRMIHdrs("RoutedDate"), "MM-dd-yyyy")
                End If
                If drRMIHdrs("VoidDate").ToString <> "" Then
                    RMIHdrs.VoidDate = Format(drRMIHdrs("VoidDate"), "MM-dd-yyyy")
                End If
                If drRMIHdrs("DenialDate").ToString <> "" Then
                    RMIHdrs.DenialDate = Format(drRMIHdrs("DenialDate"), "MM-dd-yyyy")
                End If
                If drRMIHdrs("DeniedDate").ToString <> "" Then
                    RMIHdrs.DeniedDate = Format(drRMIHdrs("DeniedDate"), "MM-dd-yyyy")
                End If
                RMIHdrs.ErrMsg = "SUCCESS"
                RMIHdrsList.Add(RMIHdrs)
            Next
        Catch ex As Exception
            RMIHdrs = New RMIHdrs
            RMIHdrs.ErrMsg = ex.Message.ToString
            RMIHdrsList.Add(RMIHdrs)
        Finally
            dsRMIHdrs.Clear()
            daRMIHdrs.Dispose()
            cmdRMIHdrs.Dispose()
            conRMIHdrs.Close()
        End Try
        Return RMIHdrsList
    End Function

    'Added by Malathy on 25-Sep-2015 - To Get Other RMI details for the patient in Claim Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetOtherRMIDetails(ByVal filterExpressionsAsSQL As String, ByVal RMIHdrId As String) As System.Collections.Generic.IList(Of RMIDetails)
        Dim conRMIDetail As New OracleConnection
        conRMIDetail.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdRMIDetail As New OracleCommand
        Dim daRMIDetail As New OracleDataAdapter
        Dim dsRMIDetail As New DataSet()
        Dim query As String = String.Empty
        Dim RMIDetails As New RMIDetails
        Dim RMIDetailList As New System.Collections.Generic.List(Of RMIDetails)

        Try
            conRMIDetail.Open()

            query = "SELECT" &
                                   " rmid.rmi_sequence " &
                                   " ,rmic.rmi_code  " &
                                   " ,rmid.examiner_comment " &
                           " FROM  " &
                                   " request_more_info_details rmid " &
                                   " JOIN request_more_info_codes rmic ON ( rmic.rmi_id=rmid.rmi_id ) " &
                           " WHERE" &
                                   " rmi_hdr_id=" & RMIHdrId & " " &
                                   filterExpressionsAsSQL.ToUpper &
                           " ORDER BY rmi_code DESC "

            cmdRMIDetail = New OracleCommand(query, conRMIDetail)
            daRMIDetail.SelectCommand = cmdRMIDetail
            daRMIDetail.Fill(dsRMIDetail)
            For Each drRMIDetail As DataRow In dsRMIDetail.Tables(0).Rows
                RMIDetails = New RMIDetails
                RMIDetails.rmi_sequence = drRMIDetail("rmi_sequence").ToString
                RMIDetails.rmi_code = drRMIDetail("rmi_code").ToString
                RMIDetails.examiner_comment = drRMIDetail("examiner_comment").ToString
                RMIDetails.ErrMsg = "SUCCESS"
                RMIDetailList.Add(RMIDetails)
            Next
        Catch ex As Exception
            RMIDetails = New RMIDetails
            RMIDetails.ErrMsg = ex.Message.ToString
            RMIDetailList.Add(RMIDetails)
        Finally
            dsRMIDetail.Clear()
            daRMIDetail.Dispose()
            cmdRMIDetail.Dispose()
            conRMIDetail.Close()
        End Try
        Return RMIDetailList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function getUCVersion(ByVal ucs_id As String, ByVal moduleVal As String) As String
        Dim conVersion As New OracleConnection
        conVersion.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdVersion As New OracleCommand
        Dim query As String = String.Empty
        Dim Version As String = String.Empty
        Try
            conVersion.Open()
            query = " SELECT  " &
                                " current_version  " &
                    " FROM   " &
                                " u_c_modules  " &
                    " WHERE   " &
                                " ucs_id = " & ucs_id &
                                " AND u_c_module = '" & moduleVal & "'"

            cmdVersion = conVersion.CreateCommand
            cmdVersion.CommandText = query
            Version = cmdVersion.ExecuteScalar.ToString()
        Catch ex As Exception

        Finally
            cmdVersion.Dispose()
            conVersion.Close()
        End Try
        Return Version
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function ValidateZipCode(ByVal ModuleVal As String, ByVal ZipCode As String, ByVal ucs_id As String) As System.Collections.Generic.IList(Of ValidateZip)
        Dim conValidateZip As New OracleConnection
        conValidateZip.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdValidateZip As New OracleCommand
        Dim daValidateZip As New OracleDataAdapter
        Dim dsValidateZip As New DataSet()
        Dim ValidateZip As New ValidateZip
        Dim query As String = String.Empty
        Dim ValidateZipList As New System.Collections.Generic.List(Of ValidateZip)
        Try
            conValidateZip.Open()

            query = " SELECT " &
                            "   zip_start  " &
                            " , zip_end  " &
                            " , geo_zip_code   " &
                            " , description     " &
                            " , rvs_id " &
                    " FROM   " &
                            " u_c_zip_codes " &
                    " WHERE  " &
                            " u_c_module = '" & ModuleVal & "'" &
                            " AND " & ZipCode & " BETWEEN zip_start and zip_end " &
                            " AND ucs_id =" & ucs_id


            cmdValidateZip = New OracleCommand(query, conValidateZip)
            daValidateZip.SelectCommand = cmdValidateZip
            daValidateZip.Fill(dsValidateZip)

            For Each drRMIHdrs As DataRow In dsValidateZip.Tables(0).Rows
                ValidateZip = New ValidateZip
                ValidateZip.zip_start = drRMIHdrs("zip_start").ToString
                ValidateZip.zip_end = drRMIHdrs("zip_end").ToString
                ValidateZip.geo_zip_code = drRMIHdrs("geo_zip_code").ToString
                ValidateZip.description = drRMIHdrs("description").ToString
                ValidateZip.rvs_id = drRMIHdrs("rvs_id").ToString
                ValidateZip.ErrMsg = "SUCCESS"
                ValidateZipList.Add(ValidateZip)
            Next
        Catch ex As Exception
            ValidateZip = New ValidateZip
            ValidateZip.ErrMsg = ex.Message.ToString
            ValidateZipList.Add(ValidateZip)
        Finally
            dsValidateZip.Clear()
            daValidateZip.Dispose()
            cmdValidateZip.Dispose()
            conValidateZip.Close()
        End Try
        Return ValidateZipList
    End Function

    'Added by Malathy on 02-Nov-2015  - To find the group and plan in setup plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function GetPlan(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CopyPlan)
        Dim conCpyPlan As New OracleConnection
        conCpyPlan.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdCpyPlan As New OracleCommand
        Dim daCpyPlan As New OracleDataAdapter
        Dim dsCpyPlan As New DataSet()
        Dim CopyPlan As New System.Collections.Generic.List(Of CopyPlan)
        Dim l_CpyPlan As New CopyPlan
        Dim query As String = String.Empty
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " GroupNum, effective_date desc, termination_date desc,PlanNum", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                                     " SELECT " &
                                                                "  TO_CHAR(p.effective_date,'MM-DD-YYYY') effdate" &
                                                                " , TO_CHAR(p.termination_date,'MM-DD-YYYY') termdate" &
                                                                " , p.effective_date " &
                                                                " , p.termination_date " &
                                                                " ,p.pln_num        PlanNum" &
                                                                " ,p.description " &
                                                                " ,p.status " &
                                                                " ,p.pln_id " &
                                                                " ,p.grp_id " &
                                                                " ,g.grp_num        GroupNum" &
                                                                " ,g.name " &
                                                                " ,pt.pln_typ_code " &
                                                                " ,pft.pln_fnd_typ_code " &
                                                                " , (SELECT pci.pln_clm_info_id FROM plan_claim_info pci WHERE pci.pln_id = p.pln_id)    PlnClmInfoId" &
                                                                " , secondary_insurance_flag SecInsFlag " &
                                                    " FROM " &
                                                                " plans p " &
                                                                " JOIN groups g	ON (g.grp_id = p.grp_id) " &
                                                                " JOIN plan_types pt ON (pt.pln_typ_id = p.pln_typ_id) " &
                                                                " JOIN plan_funding_types pft ON (pft.pln_fnd_id = p.pln_fnd_id) " &
                                                   " ORDER BY GroupNum, effective_date desc, termination_date desc,PlanNum" &
                                               " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                        " ) "

                cmdCpyPlan = New OracleCommand(query, conCpyPlan)
                daCpyPlan.SelectCommand = cmdCpyPlan
                daCpyPlan.Fill(dsCpyPlan)

                For Each drCopyPlan As DataRow In dsCpyPlan.Tables(0).Rows
                    l_CpyPlan = New CopyPlan
                    l_CpyPlan.PlnID = drCopyPlan("pln_id").ToString
                    l_CpyPlan.GrpID = drCopyPlan("grp_id").ToString
                    l_CpyPlan.GroupNum = drCopyPlan("GroupNum").ToString
                    l_CpyPlan.Name = drCopyPlan("name").ToString
                    l_CpyPlan.PlanNum = drCopyPlan("PlanNum").ToString
                    l_CpyPlan.Description = drCopyPlan("description").ToString
                    If drCopyPlan("effdate").ToString <> "" Then
                        l_CpyPlan.EffDate = drCopyPlan("effdate").ToString
                    End If
                    If drCopyPlan("termdate").ToString <> "" Then
                        l_CpyPlan.TermDate = drCopyPlan("termdate").ToString
                    End If
                    l_CpyPlan.Status = drCopyPlan("status").ToString
                    l_CpyPlan.Code = drCopyPlan("pln_typ_code").ToString

                    l_CpyPlan.RowCount = drCopyPlan("rows_count")
                    l_CpyPlan.pln_fnd_typ_code = drCopyPlan("pln_fnd_typ_code").ToString
                    l_CpyPlan.PlnClmInfoId = drCopyPlan("PlnClmInfoId").ToString
                    l_CpyPlan.SecInsFlag = drCopyPlan("SecInsFlag").ToString
                    l_CpyPlan.ErrMsg = "SUCCESS"
                    CopyPlan.Add(l_CpyPlan)
                Next

            Catch ex As Exception
                l_CpyPlan = New CopyPlan
                l_CpyPlan.ErrMsg = ex.Message.ToString
                CopyPlan.Add(l_CpyPlan)
            Finally
                dsCpyPlan.Clear()
                daCpyPlan.Dispose()
                cmdCpyPlan.Dispose()
                conCpyPlan.Close()
            End Try
        End If
        Return CopyPlan
    End Function

    'Added by Malathy on 05-Nov-2015  - To get bank accounts in setup plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbBankAccounts(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( bnk_acc_code like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                                "   bnk_acc_id " &
                                " , bnk_acc_code " &
                                " , bnk_acc_num " &
                                " , description " &
                        " FROM " &
                                " bank_accounts " &
                        " WHERE " &
                                 EnterKeyCond &
                        " ORDER BY bnk_acc_code "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daBnkAcc As New OracleDataAdapter(cmd)
            Dim dtBnkAcc As New DataTable()

            Try

                con.Open()
                daBnkAcc.Fill(dtBnkAcc)

                For Each dtRow As DataRow In dtBnkAcc.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("bnk_acc_code").ToString()
                    itemData.Value = dtRow("bnk_acc_id").ToString()
                    itemData.Attributes("bnk_acc_code") = dtRow("bnk_acc_code").ToString()
                    itemData.Attributes("bnk_acc_num") = dtRow("bnk_acc_num").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtBnkAcc.Dispose()
                daBnkAcc.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 12-Nov-2015  - To get Inel codes in setup plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbInelCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( ine_code like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                            "   ine_id " &
                            " , ine_code " &
                            " , ine_comment " &
                    " FROM  " &
                            " ineligible_codes " &
                    " WHERE " &
                                 EnterKeyCond &
                    " ORDER BY " &
                            " ine_code "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daInelCode As New OracleDataAdapter(cmd)
            Dim dtInelCode As New DataTable()

            Try

                con.Open()
                daInelCode.Fill(dtInelCode)

                For Each dtRow As DataRow In dtInelCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ine_code").ToString()
                    itemData.Value = dtRow("ine_id").ToString()
                    itemData.Attributes("ine_code") = dtRow("ine_code").ToString()
                    itemData.Attributes("ine_comment") = dtRow("ine_comment").ToString()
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
                dtInelCode.Dispose()
                daInelCode.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 17-Nov-2015  - To get modifiers in setup plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function GetModifier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( mod_code like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                            "   mod_id " &
                            " , mod_code " &
                            " , description " &
                    " FROM " &
                            " modifiers " &
                    " WHERE " &
                                 EnterKeyCond
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daMod As New OracleDataAdapter(cmd)
            Dim dtMod As New DataTable()

            Try

                con.Open()
                daMod.Fill(dtMod)

                For Each dtRow As DataRow In dtMod.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("mod_code").ToString()
                    itemData.Value = dtRow("mod_id").ToString()
                    itemData.Attributes("mod_code") = dtRow("mod_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtMod.Dispose()
                daMod.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 17-Nov-2015  - To get Benefit codes in setup plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbBenefitCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( ben_code like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                            "   ben_id " &
                            " , ben_code " &
                            " , description " &
                    " FROM " &
                            " benefit_codes " &
                    " WHERE " &
                                 EnterKeyCond &
                    " ORDER BY " &
                            " ben_code"
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCode As New OracleDataAdapter(cmd)
            Dim dtBenCode As New DataTable()

            Try

                con.Open()
                daBenCode.Fill(dtBenCode)

                For Each dtRow As DataRow In dtBenCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ben_code").ToString()
                    itemData.Value = dtRow("ben_id").ToString()
                    itemData.Attributes("ben_code") = dtRow("ben_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtBenCode.Dispose()
                daBenCode.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 19-Nov-2015  - To get schedule codes in setup plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbScheduleCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( sch_code like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then
            query = " SELECT " &
                            " sch_id " &
                            " ,sch_code " &
                            " ,description " &
                            " ,percentile " &
                    " FROM " &
                            "schedules " &
                    " WHERE " &
                                 EnterKeyCond &
                    " ORDER BY " &
                                "sch_code "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daSchCode As New OracleDataAdapter(cmd)
            Dim dtSchCode As New DataTable()

            Try

                con.Open()
                daSchCode.Fill(dtSchCode)

                For Each dtRow As DataRow In dtSchCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("sch_code").ToString()
                    itemData.Value = dtRow("sch_id").ToString()
                    itemData.Attributes("sch_code") = dtRow("sch_code").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
                    itemData.Attributes("percentile") = dtRow("percentile").ToString()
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
                dtSchCode.Dispose()
                daSchCode.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added by Malathy on 23-Nov-2015  - To get accumulator details in setup plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbAccumulators(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim whereCond As String = ""
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        'matchStr = context("matchStr").ToString.ToUpper & "%"

        'EnterKeyCond = String.Format(" ( ac.acc_code like '{0}')", matchStr)

        ''If context("matchStr").ToString <> "" Then

        query = " SELECT " &
                            " pa.pln_acc_id " &
                            " ,pa.period " &
                            " ,pa.individual_amt " &
                            " ,pa.family_amt " &
                            " ,pa.percent " &
                            " ,(SELECT aat.accr_typ_code FROM accum_accrual_types aat WHERE aat.accr_typ_id=pa.accr_typ_id)	AccrTypCode " &
                            " ,ac.acc_code  AccCode " &
                            " ,at.acc_typ_code  Accumtyp" &
                    " FROM " &
                            " plan_accumulators	pa " &
                            " JOIN accumulators ac ON(ac.acc_id=pa.acc_id) " &
                            " JOIN accumulator_types at ON(at.acc_typ_id=ac.acc_typ_id) " &
                    " WHERE " &
                            " pa.pln_clm_info_id=" & context("PlanClaimInfoId").ToString &
                            " AND " &
                                    "NOT EXISTS" &
                                                "(" &
                                                        " SELECT" &
                                                                " 1 " &
                                                        " FROM " &
                                                                "accumulators acc" &
                                                                " JOIN accumulator_types att ON(att.acc_typ_id=acc.acc_typ_id) " &
                                                        " WHERE " &
                                                                "acc.acc_id=pa.acc_id AND att.acc_typ_code='OOP'" &
                                                ") " &
                    " ORDER BY " &
                            " at.acc_typ_code, ac.acc_code"
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAccumCode As New OracleDataAdapter(cmd)
        Dim dtAccumCode As New DataTable()

        Try

            con.Open()
            daAccumCode.Fill(dtAccumCode)

            For Each dtRow As DataRow In dtAccumCode.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("AccCode").ToString()
                itemData.Value = dtRow("pln_acc_id").ToString()
                itemData.Attributes("AccCode") = dtRow("AccCode").ToString()
                itemData.Attributes("Accumtyp") = dtRow("Accumtyp").ToString()
                itemData.Attributes("AccrTypCode") = dtRow("AccrTypCode").ToString()
                itemData.Attributes("period") = dtRow("period").ToString()
                itemData.Attributes("individual_amt") = dtRow("individual_amt").ToString()
                itemData.Attributes("family_amt") = dtRow("family_amt").ToString()
                itemData.Attributes("percent") = dtRow("percent").ToString()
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
            dtAccumCode.Dispose()
            daAccumCode.Dispose()
            con.Close()
        End Try
        ''  End If
        Return comboData
    End Function

    'Added by Malathy on 18-Mar-2016  Ref PhySearch for Claims Entry Page
    <WebMethod(EnableSession:=True)>
    Public Function GetProvRefPhySearch(ByVal pageIndex As Int16, ByVal ProvRefSearch As String, ByVal RecipientType As String, ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of ProvRefPhy)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim ProvRefPhyList As New System.Collections.Generic.List(Of ProvRefPhy)
        Dim l_Party As New ProvRefPhy
        Dim query As String = String.Empty
        Dim whereCond As String = ""
        Dim fromRecNo, toRecNo As Integer

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " fid_ssn, pty_name", sortExpression)
        If ProvRefSearch = "RMI" Then
            whereCond = "  exists(select 1 from party_usages pu, party_types pt " &
                   " WHERE pu.pty_id = pav.pty_id AND pt.pty_typ_id=pu.pty_typ_id AND pt.pty_typ_code='PRO')  " &
                   " and '" & RecipientType & "'= 'OTHER_PROVIDER' " &
                   " AND address_type = 'BILLTO' " &
                   " AND exists(SELECT 1 FROM parties WHERE pty_id = pav.pty_id AND provider_category IS NULL) "
        Else
            whereCond = "exists(select 1 from party_usages pu, party_types pt " &
                              " where pu.pty_id = pav.pty_id and pt.pty_typ_id=pu.pty_typ_id and pt.pty_typ_code='PRO')  " &
                              " AND address_type = 'BILLTO' " &
                              " AND exists(SELECT 1 FROM parties WHERE pty_id = pav.pty_id AND provider_category IS NULL) "
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9
        If filterExpression <> "" Then

            Try
                query = " SELECT * FROM ( " &
                                                        " SELECT " &
                                                                " q.* " &
                                                                " , Count(*) OVER() PartyCnt" &
                                                                " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                                                " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                                        " FROM ( " &
                                                               " SELECT " &
                                                                        " pav.pty_id " &
                                                                        " , pav.add_id " &
                                                                        " , pav.fid_ssn " &
                                                                        " , pav.pty_name " &
                                                                        " , pav.address " &
                                                                        " , pav.effective_date    effective_date " &
                                                                        " , pav.termination_date  termination_date " &
                                                                " FROM " &
                                                                            " party_address_view pav" &
                                                                " WHERE " &
                                                                          whereCond &
                                                                " ORDER BY " &
                                                                            " pav.fid_ssn, pav.pty_name " &
                                                             " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo



                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)
                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_Party = New ProvRefPhy
                    l_Party.pty_id = drParty("pty_id").ToString
                    l_Party.add_id = drParty("add_id").ToString
                    l_Party.fid_ssn = drParty("fid_ssn").ToString
                    l_Party.pty_name = drParty("pty_name").ToString
                    l_Party.address = drParty("address").ToString
                    If drParty("effective_date").ToString <> "" Then
                        l_Party.effective_date = Format(drParty("effective_date"), "MM-dd-yyyy")
                    End If
                    If drParty("termination_date").ToString <> "" Then
                        l_Party.termination_date = Format(drParty("termination_date"), "MM-dd-yyyy")
                    End If
                    l_Party.RowCount = drParty("PartyCnt").ToString
                    l_Party.ErrMsg = "SUCCESS"
                    ProvRefPhyList.Add(l_Party)
                Next
            Catch ex As Exception
                l_Party = New ProvRefPhy
                l_Party.ErrMsg = ex.Message.ToString
                ProvRefPhyList.Add(l_Party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return ProvRefPhyList
    End Function

    'Added By Malathy for claim Entry page(Provider)
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbReprNetwork(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( nv.pty_num like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then

            query = " SELECT  " &
                           " nv.pty_id  " &
                           " , nv.pty_num  " &
                           " , nv.name  " &
                    " FROM  " &
                             " network_view nv  " &
                    " WHERE " &
                            EnterKeyCond &
                    " ORDER BY nv.pty_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daNetwork As New OracleDataAdapter(cmd)
            Dim dtNetwork As New DataTable()

            Try
                con.Open()
                daNetwork.Fill(dtNetwork)

                For Each dtRow As DataRow In dtNetwork.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("pty_num").ToString()
                    itemData.Value = dtRow("pty_id").ToString()
                    itemData.Attributes("pty_num") = dtRow("pty_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                dtNetwork.Dispose()
                daNetwork.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added By Malathy for claim Entry page(Provider)
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbFlexBen(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( flx_ben_type like '{0}')", matchStr)
        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                            " flx_ben_id " &
                            " ,flx_ben_type " &
                            " ,description " &
                    " FROM  " &
                           " flex_benefit_types " &
                     " WHERE " &
                            EnterKeyCond &
                    " ORDER BY flx_ben_type "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daFlx As New OracleDataAdapter(cmd)
            Dim dtFlx As New DataTable()

            Try
                con.Open()
                daFlx.Fill(dtFlx)

                For Each dtRow As DataRow In dtFlx.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("flx_ben_type").ToString()
                    itemData.Value = dtRow("flx_ben_id").ToString()
                    itemData.Attributes("flx_ben_type") = dtRow("flx_ben_type").ToString()
                    itemData.Attributes("description") = dtRow("description").ToString()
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
                dtFlx.Dispose()
                daFlx.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    'Added By Malathy for claim Entry page(Eligibility)-28-Mar-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetGrpInsured(ByVal InsPtyID As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of GrpInsured)
        Dim conGrpInsured As New OracleConnection
        conGrpInsured.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdGrpInsured As New OracleCommand
        Dim daGrpInsured As New OracleDataAdapter
        Dim dsGrpInsured As New DataSet()
        Dim GrpInsured As New GrpInsured
        Dim l_sortExpressions As String
        Dim query As String = String.Empty
        Dim GrpInsuredList As New System.Collections.Generic.List(Of GrpInsured)
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY hire_date DESC "
        End If
        Try
            conGrpInsured.Open()

            query = " SELECT  " &
                                " g.grp_num " &
                                " , g.name  " &
                                " , gi.hire_date  hr_date " &
                                " , gi.termination_date  termination_date " &
                                " , gi.cobra_flag " &
                                " , ete.event_code " &
                                " , ete.description " &
                                " , gi.grp_ins_id " &
                    " FROM " &
                            " group_insured gi " &
                            " LEFT JOIN enroll_term_events  ete ON (ete.enr_trm_evt_id=gi.enr_trm_evt_id)  " &
                            " JOIN  groups g ON (g.grp_id=gi.grp_id) " &
                    " WHERE  gi.pty_id =" & InsPtyID &
                    l_sortExpressions

            cmdGrpInsured = New OracleCommand(query, conGrpInsured)
            daGrpInsured.SelectCommand = cmdGrpInsured
            daGrpInsured.Fill(dsGrpInsured)
            For Each drGrpInsured As DataRow In dsGrpInsured.Tables(0).Rows
                GrpInsured = New GrpInsured
                GrpInsured.grp_num = drGrpInsured("grp_num").ToString
                GrpInsured.name = drGrpInsured("name").ToString
                If drGrpInsured("hr_date").ToString <> "" Then
                    GrpInsured.hire_date = Format(drGrpInsured("hr_date"), "MM-dd-yyyy")
                End If
                If drGrpInsured("termination_date").ToString <> "" Then
                    GrpInsured.termination_date = Format(drGrpInsured("termination_date"), "MM-dd-yyyy")
                End If
                GrpInsured.cobra_flag = drGrpInsured("cobra_flag").ToString
                GrpInsured.event_code = drGrpInsured("event_code").ToString
                GrpInsured.description = drGrpInsured("description").ToString
                GrpInsured.grp_ins_id = drGrpInsured("grp_ins_id").ToString
                GrpInsured.ErrMsg = "SUCCESS"
                GrpInsuredList.Add(GrpInsured)
            Next
        Catch ex As Exception
            GrpInsured = New GrpInsured
            GrpInsured.ErrMsg = ex.Message.ToString
            GrpInsuredList.Add(GrpInsured)
        Finally
            dsGrpInsured.Clear()
            daGrpInsured.Dispose()
            cmdGrpInsured.Dispose()
            conGrpInsured.Close()
        End Try
        Return GrpInsuredList
    End Function

    'Added By Malathy for claim Entry page(Eligibility)-28-Mar-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetPartipatingPlan(ByVal PatientPtyID As String, ByVal grp_ins_id As String, ByVal FrmTypCode As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of PartipatingPlan)
        Dim conPartipatingPlan As New OracleConnection
        conPartipatingPlan.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdPartipatingPlan As New OracleCommand
        Dim daPartipatingPlan As New OracleDataAdapter
        Dim dsPartipatingPlan As New DataSet()
        Dim PartipatingPlan As New PartipatingPlan
        Dim l_sortExpressions As String
        Dim query As String = String.Empty
        Dim PartipatingPlanList As New System.Collections.Generic.List(Of PartipatingPlan)
        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY clm_pkg.get_pln_sort_order(pln_id, '" & FrmTypCode & "') , planparteffdate DESC, planparttrmdate DESC "
        End If

        Try
            conPartipatingPlan.Open()
            query = "SELECT * FROM ( " &
                            "SELECT " &
                                        " q.* " &
                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            " FROM ( " &
                                        " SELECT " &
                                                " pp.effective_date    planparteffdate " &
                                                " , pp.termination_date  planparttrmdate " &
                                                " , pp.billable_flag " &
                                                " , pp.pty_id " &
                                                " , pp.pln_prt_id " &
                                                " , pp.pln_id " &
                                                " , pp.grp_ins_id  " &
                                                " , pt.pln_typ_code " &
                                                " , p.pln_num " &
                                                " , p.grand_fathered_plan_flag " &
                                                " , p.effective_date   effective_date " &
                                                " , p.termination_date termination_date " &
                                                " , p.description " &
                                                " , p.secondary_insurance_flag " &
                                                " , pft.pln_fnd_typ_code" &
                                                " ,(SELECT " &
                                                    "  CASE " &
                                                        " WHEN CLM_INE_RUL.INEL_PERIOD = 'D' THEN " &
                                                            "  p.termination_date + CLM_INE_RUL.INEL_VALUE " &
                                                        " WHEN CLM_INE_RUL.INEL_PERIOD = 'W' THEN " &
                                                            "  p.termination_date + (CLM_INE_RUL.INEL_VALUE * 7) " &
                                                        " WHEN CLM_INE_RUL.INEL_PERIOD = 'M' THEN " &
                                                            "  ADD_MONTHS(p.termination_date, CLM_INE_RUL.INEL_VALUE) " &
                                                        " WHEN CLM_INE_RUL.INEL_PERIOD = 'Y' THEN " &
                                                            "  ADD_MONTHS(p.termination_date, (CLM_INE_RUL.INEL_VALUE * 12)) " &
                                                        " ELSE " &
                                                            "  NULL  " &
                                                    " END   " &
                                                " FROM    " &
                                                    " PLAN_CLAIM_INFO                        PLN_CLM_INF " &
                                                    " JOIN CLAIM_INELIGIBILITY_RULES         CLM_INE_RUL   ON (CLM_INE_RUL.PLN_CLM_INFO_ID = PLN_CLM_INF.PLN_CLM_INFO_ID) " &
                                                    " JOIN INELIGIBLE_RULES                  INE                         ON (INE.INE_RUL_ID = CLM_INE_RUL.INE_RUL_ID) " &
                                                " WHERE  " &
                                                    "  PLN_CLM_INF.PLN_ID = pp.pln_id " &
                                                    " AND INE.INE_RUL_CODE = 'RUNOUT')                run_out_date " &
                                                " FROM " &
                                                    "  plan_participants           pp " &
                                                    " JOIN  plans                 p   ON (pp.pln_id=p.pln_id) " &
                                                    " JOIN  plan_types            pt  ON (pt.pln_typ_id=p.pln_typ_id)  " &
                                                    " JOIN  plan_funding_types    pft ON (pft.pln_fnd_id=p.pln_fnd_id) " &
                                                " WHERE  " &
                                                    " pp.grp_ins_id =" & grp_ins_id &
                                                    " AND pp.pty_id = " & PatientPtyID &
                                " ) q  WHERE  1 = 1 " &
                                                    " ) "

            cmdPartipatingPlan = New OracleCommand(query, conPartipatingPlan)
            daPartipatingPlan.SelectCommand = cmdPartipatingPlan
            daPartipatingPlan.Fill(dsPartipatingPlan)
            For Each drPartipatingPlan As DataRow In dsPartipatingPlan.Tables(0).Rows
                PartipatingPlan = New PartipatingPlan
                If drPartipatingPlan("planparteffdate").ToString <> "" Then
                    PartipatingPlan.planparteffdate = Format(drPartipatingPlan("planparteffdate"), "MM-dd-yyyy")
                End If
                If drPartipatingPlan("planparttrmdate").ToString <> "" Then
                    PartipatingPlan.planparttrmdate = Format(drPartipatingPlan("planparttrmdate"), "MM-dd-yyyy")
                End If
                PartipatingPlan.billable_flag = drPartipatingPlan("billable_flag").ToString
                PartipatingPlan.pty_id = drPartipatingPlan("pty_id").ToString
                PartipatingPlan.pln_prt_id = drPartipatingPlan("pln_prt_id").ToString
                PartipatingPlan.pln_id = drPartipatingPlan("pln_id").ToString
                PartipatingPlan.grp_ins_id = drPartipatingPlan("grp_ins_id").ToString
                PartipatingPlan.pln_typ_code = drPartipatingPlan("pln_typ_code").ToString
                PartipatingPlan.pln_num = drPartipatingPlan("pln_num").ToString
                PartipatingPlan.grand_fathered_plan_flag = drPartipatingPlan("grand_fathered_plan_flag").ToString
                If drPartipatingPlan("effective_date").ToString <> "" Then
                    PartipatingPlan.effective_date = Format(drPartipatingPlan("effective_date"), "MM-dd-yyyy")
                End If
                If drPartipatingPlan("termination_date").ToString <> "" Then
                    PartipatingPlan.termination_date = Format(drPartipatingPlan("termination_date"), "MM-dd-yyyy")
                End If
                PartipatingPlan.description = drPartipatingPlan("description").ToString
                PartipatingPlan.secondary_insurance_flag = drPartipatingPlan("secondary_insurance_flag").ToString
                PartipatingPlan.pln_fnd_typ_code = drPartipatingPlan("pln_fnd_typ_code").ToString
                If drPartipatingPlan("run_out_date").ToString <> "" Then
                    PartipatingPlan.run_out_date = Format(drPartipatingPlan("run_out_date"), "MM-dd-yyyy")
                End If
                PartipatingPlan.ErrMsg = "SUCCESS"
                PartipatingPlanList.Add(PartipatingPlan)
            Next
        Catch ex As Exception
            PartipatingPlan = New PartipatingPlan
            PartipatingPlan.ErrMsg = ex.Message.ToString
            PartipatingPlanList.Add(PartipatingPlan)
        Finally
            dsPartipatingPlan.Clear()
            daPartipatingPlan.Dispose()
            cmdPartipatingPlan.Dispose()
            conPartipatingPlan.Close()
        End Try
        Return PartipatingPlanList
    End Function

    'Added By Malathy for claim Entry page(Eligibility)-28-Mar-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetOhtCvgGrid(ByVal PatientPtyId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of OhtCvg)
        Dim conOhtCvg As New OracleConnection
        conOhtCvg.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdOhtCvg As New OracleCommand
        Dim daOhtCvg As New OracleDataAdapter
        Dim dsOhtCvg As New DataSet()
        Dim OhtCvg As New OhtCvg
        Dim query As String = String.Empty
        Dim l_sortExpressions As String
        Dim OhtCvgList As New System.Collections.Generic.List(Of OhtCvg)

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY effective_date DESC, termination_date DESC"
        End If
        Try
            conOhtCvg.Open()
            query = "SELECT " &
                            "  poc.effective_date       eff_date " &
                            " ,poc.termination_date     term_date  " &
                            " , poc.other_coverage_type " &
                            " , poc.pty_id " &
                            " , poc.primary_flag " &
                            " , poc.comments " &
                            " , poc.poc_id " &
                            " , pt.pln_typ_code " &
                    " FROM " &
                        " party_other_coverages poc " &
                        " LEFT JOIN  plan_types pt          ON (poc.pln_typ_id =pt.pln_typ_id)  " &
                        " WHERE  poc.pty_id =" & PatientPtyId &
                        l_sortExpressions


            cmdOhtCvg = New OracleCommand(query, conOhtCvg)
            daOhtCvg.SelectCommand = cmdOhtCvg
            daOhtCvg.Fill(dsOhtCvg)
            For Each drOhtCvg As DataRow In dsOhtCvg.Tables(0).Rows
                OhtCvg = New OhtCvg
                If drOhtCvg("eff_date").ToString <> "" Then
                    OhtCvg.effective_date = Format(drOhtCvg("eff_date"), "MM-dd-yyyy")
                End If
                If drOhtCvg("term_date").ToString <> "" Then
                    OhtCvg.termination_date = Format(drOhtCvg("term_date"), "MM-dd-yyyy")
                End If
                OhtCvg.other_coverage_type = drOhtCvg("other_coverage_type").ToString
                OhtCvg.pty_id = drOhtCvg("pty_id").ToString
                OhtCvg.primary_flag = drOhtCvg("primary_flag").ToString
                OhtCvg.comments = drOhtCvg("comments").ToString
                OhtCvg.poc_id = drOhtCvg("poc_id").ToString
                OhtCvg.pln_typ_code = drOhtCvg("pln_typ_code").ToString
                OhtCvg.ErrMsg = "SUCCESS"
                OhtCvgList.Add(OhtCvg)
            Next
        Catch ex As Exception
            OhtCvg = New OhtCvg
            OhtCvg.ErrMsg = ex.Message.ToString
            OhtCvgList.Add(OhtCvg)
        Finally
            dsOhtCvg.Clear()
            daOhtCvg.Dispose()
            cmdOhtCvg.Dispose()
            conOhtCvg.Close()
        End Try
        Return OhtCvgList
    End Function

    'Added By Malathy for claim Entry page(Eligibility)-28-Mar-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetParticipatingNetworks(ByVal PlnPrtId As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of ParticipatingNetworks)
        Dim conParticipatingNetworks As New OracleConnection
        conParticipatingNetworks.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParticipatingNetworks As New OracleCommand
        Dim daParticipatingNetworks As New OracleDataAdapter
        Dim dsParticipatingNetworks As New DataSet()
        Dim ParticipatingNetworks As New ParticipatingNetworks
        Dim query As String = String.Empty
        Dim where As String = String.Empty
        Dim l_sortExpressions As String
        Dim ParticipatingNetworksList As New System.Collections.Generic.List(Of ParticipatingNetworks)

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY  ppn.effective_date DESC, ppn.termination_date NULLS FIRST"
        End If
        Try
            conParticipatingNetworks.Open()
            query = " SELECT " &
                            "  ppn.effective_date   eff_date " &
                            " , ppn.termination_date term_date " &
                            " , pty.pty_num " &
                    " FROM " &
                        " part_provider_networks      ppn " &
                        " JOIN plan_provider_networks plnpn   ON (ppn.pln_net_id=plnpn.pln_net_id) " &
                        " JOIN parties                pty     ON (plnpn.pty_id=pty.pty_id)  " &
                    " WHERE   " &
                        " ppn.pln_prt_id =" & PlnPrtId &
                            l_sortExpressions

            cmdParticipatingNetworks = New OracleCommand(query, conParticipatingNetworks)
            daParticipatingNetworks.SelectCommand = cmdParticipatingNetworks
            daParticipatingNetworks.Fill(dsParticipatingNetworks)
            For Each drParticipatingNetworks As DataRow In dsParticipatingNetworks.Tables(0).Rows
                ParticipatingNetworks = New ParticipatingNetworks
                If drParticipatingNetworks("eff_date").ToString <> "" Then
                    ParticipatingNetworks.effective_date = Format(drParticipatingNetworks("eff_date"), "MM-dd-yyyy")
                End If
                If drParticipatingNetworks("term_date").ToString <> "" Then
                    ParticipatingNetworks.termination_date = Format(drParticipatingNetworks("term_date"), "MM-dd-yyyy")
                End If
                ParticipatingNetworks.pty_num = drParticipatingNetworks("pty_num").ToString
                ParticipatingNetworks.ErrMsg = "SUCCESS"
                ParticipatingNetworksList.Add(ParticipatingNetworks)
            Next
        Catch ex As Exception
            ParticipatingNetworks = New ParticipatingNetworks
            ParticipatingNetworks.ErrMsg = ex.Message.ToString
            ParticipatingNetworksList.Add(ParticipatingNetworks)
        Finally
            dsParticipatingNetworks.Clear()
            daParticipatingNetworks.Dispose()
            cmdParticipatingNetworks.Dispose()
            conParticipatingNetworks.Close()
        End Try
        Return ParticipatingNetworksList
    End Function

    '' Added malathy for manage images page - 04-12-2016 
    <WebMethod(EnableSession:=True)>
    Public Function GetrcbGetGrp(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" ( gn.grp_num like '{0}' OR gn.name LIKE '{0}') ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT  " &
                            " gn.grp_id " &
                                " , gn.grp_num " &
                                ", gn.name " &
                        " FROM " &
                                " groups gn " &
                        "WHERE" &
                                EnterKeyCond &
                        " ORDER BY  " &
                                " gn.grp_num "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daGrp As New OracleDataAdapter(cmd)
            Dim dtGrp As New DataTable()

            Try
                con.Open()
                daGrp.Fill(dtGrp)

                For Each dtRow As DataRow In dtGrp.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("grp_num").ToString()
                    itemData.Value = dtRow("grp_id").ToString()
                    itemData.Attributes("grp_num") = dtRow("grp_num").ToString()
                    itemData.Attributes("name") = dtRow("name").ToString()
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
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Added by malathy for Accumulators adjustment - 24-may-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetAccumSearch(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of PartySearch)
        Dim conParty As New OracleConnection
        conParty.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdParty As New OracleCommand
        Dim daParty As New OracleDataAdapter
        Dim dsParty As New DataSet()
        Dim partyList As New System.Collections.Generic.List(Of PartySearch)
        Dim l_party As New PartySearch
        Dim query As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " name, fid_ssn, birth_date, first_name ", sortExpression)
        If (filterExpression <> "") Then
            Try
                query = " SELECT " &
                                        " q.* " &
                                        " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                        " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                                 " p.fid_ssn " &
                                                 " , p.member_id" &
                                                 " , p.name " &
                                                 " , p.first_name " &
                                                 " , p.birth_date " &
                                                 " , p.pty_id " &
                                                 " , p.gender " &
                                                 " , p.marital_status " &
                                        " FROM " &
                                                 " parties p " &
                                        " WHERE " &
                                                 " pty_pkg.pty_is_insured(p.pty_id) = ecs_pkg.const_true " &
                                        " ORDER BY " &
                                                 " p.name, p.fid_ssn, p.first_name, p.birth_date " &
                                    " )  q WHERE  1 = 1 " & filterExpression.ToUpper

                cmdParty = New OracleCommand(query, conParty)
                daParty.SelectCommand = cmdParty
                daParty.Fill(dsParty)

                For Each drParty As DataRow In dsParty.Tables(0).Rows
                    l_party = New PartySearch
                    l_party.fid_ssn = drParty("fid_ssn").ToString
                    l_party.member_id = drParty("member_id").ToString
                    l_party.name = drParty("name").ToString
                    l_party.first_name = drParty("first_name").ToString
                    If drParty("birth_date").ToString <> "" Then
                        l_party.birth_date = Format(drParty("birth_date"), "MM-dd-yyyy")
                    End If
                    l_party.pty_id = drParty("pty_id").ToString
                    l_party.gender = drParty("gender").ToString
                    l_party.marital_status = drParty("marital_status").ToString
                    l_party.ErrMsg = "SUCCESS"
                    partyList.Add(l_party)
                Next
            Catch ex As Exception
                l_party = New PartySearch
                l_party.ErrMsg = ex.Message.ToString
                partyList.Add(l_party)
            Finally
                dsParty.Clear()
                daParty.Dispose()
                cmdParty.Dispose()
                conParty.Close()
            End Try
        End If
        Return partyList
    End Function

    '' Malathy Added for Getting EDI Image From Attachment - 09-14-2016 
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachmentEDIImage(ByVal clmHdrID As String, ByVal report_type As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim pMessage, pFileName As New OracleParameter
        Dim l_Result As String = ""
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Result = "Session Expired"
            Return l_Result
        End If

        If clmHdrID <> "" Then
            Try
                Dim sQuery As String = " DECLARE " &
                                              " 	l_orig_clm_hdr_id	NUMBER 	:= NULL ; " &
                                              "     l_file_name         VARCHAR(100) ; " &
                                              " 	l_frm_type 	        VARCHAR2 (10) ;  " &
                                              " 	l_report_name 	    VARCHAR2 (60) ; " &
                                              "     l_msg 	            VARCHAR2 (4000) ; " &
                                              " 	l_edi_clm_hdr_id	NUMBER ; " &
                                              " BEGIN " &
                                              " 	/* Check if the Claim EDI Source for the CLM_HDR_ID */ " &
                                              " 	IF clm_pkg.get_clm_edi_source(:P_CLM_HDR_ID) IS NOT NULL THEN " &
                                              " 		l_edi_clm_hdr_id := :P_CLM_HDR_ID ; " &
                                              " 	END IF ; " &
                                              " 	/* Check it is an Adjustment */ " &
                                              " 	SELECT  " &
                                              " 		clm_hdr_id  " &
                                              " 	INTO  " &
                                              " 		l_orig_clm_hdr_id " &
                                              " 	FROM  " &
                                              " 		claim_hdrs  " &
                                              " 	WHERE  " &
                                              " 		orig_clm_hdr_id IS NULL " &
                                              " 	CONNECT BY PRIOR  " &
                                              " 		orig_clm_hdr_id = clm_hdr_id " &
                                              " 	START WITH  " &
                                              " 		clm_hdr_id = :P_CLM_HDR_ID ; " &
                                              " 	IF clm_pkg.get_clm_edi_source(l_orig_clm_hdr_id) IS NOT NULL THEN " &
                                              " 		l_edi_clm_hdr_id := l_orig_clm_hdr_id ; " &
                                              " 	END IF ; " &
                                              "  " &
                                              "  BEGIN " &
                                                  " 		SELECT " &
                                                  " 			repr_clm_hdr_id " &
                                                  " 		INTO " &
                                                  " 			l_orig_clm_hdr_id " &
                                                  " 		FROM " &
                                                  " 			claim_hdrs " &
                                                  " 		WHERE " &
                                                  " 			clm_hdr_id = :P_CLM_HDR_ID; " &
                                                  " 	EXCEPTION " &
                                                  " 		WHEN NO_DATA_FOUND THEN " &
                                                  " 			l_orig_clm_hdr_id := NULL; " &
                                              " 	END; " &
                                              "  " &
                                              " 	IF l_orig_clm_hdr_id IS NOT NULL THEN " &
                                              " 		IF clm_pkg.get_clm_edi_source(l_orig_clm_hdr_id) IS NOT NULL THEN " &
                                              " 			l_edi_clm_hdr_id := l_orig_clm_hdr_id ; " &
                                              " 		END IF ; " &
                                              " 	END IF ; " &
                                              "  " &
                                              " 	BEGIN " &
                                                  " 		:P_FILE_NAME := NULL ; " &
                                                  " 		/* Get the Form type code */ " &
                                                  " 		 SELECT   " &
                                                  " 			frm_typ_code   " &
                                                  " 		INTO   " &
                                                  " 			l_frm_type   " &
                                                  " 		FROM   " &
                                                  " 			claim_hdrs ch   " &
                                                  " 			, claim_form_types cft   " &
                                                  " 		WHERE   " &
                                                  " 			ch.clm_hdr_id = l_edi_clm_hdr_id  " &
                                                  " 			AND cft.frm_typ_id = ch.frm_typ_id ;   " &
                                                  "         /*-- Determine report name */ " &
                                                  " 		IF l_frm_type = 'UB92' THEN   " &
                                                  "             IF :P_REPORT_TYPE = 'rdf' THEN  " &
                                                  "                 l_report_name := 'edi_ub92_clm.rdf' ; " &
                                                  "             ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                  "                 l_report_name := 'EdiUb92Clm' ; " &
                                                  "             END IF ; " &
                                                  " 		ELSIF l_frm_type = 'HCFA' THEN   " &
                                                  "             IF :P_REPORT_TYPE = 'rdf' " &
                                                  "               l_report_name := 'edi_hcfa_clm.rdf' " &
                                                  " 			ELSIF :P_REPORT_TYPE = 'trdx' THEN   " &
                                                  "               l_report_name := 'EdiHcfaClm' ; " &
                                                  "             END IF ; " &
                                                  " 		ELSIF l_frm_type = 'DENTAL' THEN   " &
                                                  "             IF :P_REPORT_TYPE = 'rdf' " &
                                                  "               l_report_name := 'edi_dent_clm.rdf' " &
                                                  " 			ELSIF :P_REPORT_TYPE = 'trdx' THEN   " &
                                                  "               l_report_name := 'EdiDentClm' ; " &
                                                  "             END IF ; " &
                                                  " 		END IF ;   " &
                                                  " 		/*-- Call report*/   " &
                                                  "         IF :P_REPORT_TYPE = 'rdf' " &
                                                  " 		    sch_rep_pkg.run_report( " &
                                                  " 			    l_report_name " &
                                                  " 			    , 'FILE' " &
                                                  " 			    , 'PDF' " &
                                                  " 			    , ecs_pkg.get_blob_dir('FILE')    " &
                                                  " 	                             	|| l_edi_clm_hdr_id     " &
                                                  " 	                             	|| '.pdf', '+P_CLM_HDR_ID='   " &
                                                  " 	                             	|| l_edi_clm_hdr_id " &
                                                  " 			    ) ;   " &
                                                  " 		    :P_FILE_NAME := l_edi_clm_hdr_id || '.pdf' ;   " &
                                                  "         ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                  "         telerik_rep_pkg.run_trdx_report('ECS' " &
                                                  "             , ecs_pkg.get_database_name " &
                                                  "             , NULL " &
                                                  "             , l_report_name " &
                                                  "             , '+P_CLM_HDR_ID=' " &
                                                  "                 || :P_CLM_HDR_ID " &
                                                  "             , 'BS' " &
                                                  "             , 'PDF' " &
                                                  "             , '' " &
                                                  "             , '' " &
                                                  "             , '' " &
                                                  "             , '' " &
                                                  "             , '' " &
                                                  "             , '' " &
                                                  "             , '' " &
                                                  "             , l_msg " &
                                                  "             , l_file_name ) ;" &
                                                  "             :P_FILE_NAME := l_file_name ; " &
                                                  "         END IF ; " &
                                                  " 		    :P_MESSAGE := 'SUCCESS' ; " &
                                                  " 	EXCEPTION " &
                                                  " 		WHEN OTHERS THEN " &
                                                  " 			:P_MESSAGE := 'Problem in generating report - ' || SQLERRM ; " &
                                              " 	END ; " &
                                          " EXCEPTION " &
                                              " 	WHEN OTHERS THEN " &
                                              " 		:P_MESSAGE := 'Problem in getting Claim Source - ' || SQLERRM ; " &
                                          " END ; "
                con.Open()
                cmd = New OracleCommand(sQuery, con)
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 50).Value = clmHdrID
                cmd.Parameters.Add("P_REPORT_TYPE", OracleType.VarChar, 50).Value = report_type

                pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 1200)
                pMessage.Direction = ParameterDirection.Output
                cmd.Parameters.Add(pMessage)

                pFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 1200)
                pFileName.Direction = ParameterDirection.Output
                cmd.Parameters.Add(pFileName)

                cmd.ExecuteNonQuery()

                pMessage.Value = pMessage.Value.ToString().Trim()
                pFileName.Value = pFileName.Value.ToString().Trim()

                If pMessage.Value.ToString() = "SUCCESS" Then
                    l_Result = String.Format("{0}|{1}", pMessage.Value.ToString(), pFileName.Value.ToString())
                End If

            Catch ex As Exception
                l_Result = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return l_Result

    End Function

    '' Malathy Added for Getting Attachment Image From Attachment - 09-14-2016 
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachmentImage(ByVal att_id As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim pMessage, Report_file_name As New OracleParameter
        Dim l_Result As String = ""
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Result = "Session Expired"
            Return l_Result
        End If

        If att_id <> "" Then
            Try
                con.Open()
                'Call Oracle Store Procedure to retrieve attachments
                cmd = New OracleCommand("att_pkg.export_attachment", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                'Set the INPUT and OUTPUT Parameters
                cmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 45).Value = att_id
                Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
                Report_file_name.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(Report_file_name)

                cmd.ExecuteNonQuery()

                Report_file_name.Value = Report_file_name.Value.ToString().Trim()

                If Report_file_name.Value.ToString() <> "" Then
                    l_Result = String.Format("{0}|{1}", "SUCCESS", Report_file_name.Value.ToString())
                End If

            Catch ex As Exception
                l_Result = ex.Message.ToString
            Finally
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return l_Result

    End Function

    ''Added Vijayalakshmi-for ajax loading panel in Duplicate claim image
    <WebMethod(EnableSession:=True)>
    Public Function ViewClaimImage(ByVal DupclmHdrID As String, ByVal report_type As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim pMessage, pFileName, pAttId As New OracleParameter
        Dim l_Result As String = ""
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Result = "Session Expired"
            Return l_Result
        End If

        Try
            Dim sQuery As String = " DECLARE " &
                                                " l_att_id NUMBER ; " &
                                                " l_file_name VARCHAR(100) ; " &
                                                " l_msg 	VARCHAR2 (4000) ; " &
                                                " l_frm_type varchar2(10) ; " &
                                                " l_report_name varchar2(60) ; " &
                                   " BEGIN " &
                                           " :P_FILE_NAME := NULL ; " &
                                           " if :P_CLM_HDR_ID is not null then " &
                                                       " IF clm_pkg.get_clm_edi_source(:P_CLM_HDR_ID) IS NOT NULL THEN " &
                                                               " BEGIN " &
                                                                       " SELECT " &
                                                                                   " frm_typ_code " &
                                                                        " INTO " &
                                                                                   " l_frm_type " &
                                                                       " FROM " &
                                                                                   " claim_hdrs ch " &
                                                                                   " , claim_form_types cft " &
                                                                       " WHERE " &
                                                                                   " ch.clm_hdr_id = :P_CLM_HDR_ID " &
                                                                                   " AND cft.frm_typ_id = ch.frm_typ_id ; " &
                                                                                   " /*-- Determine report name */ " &
                                                                       " IF l_frm_type = 'UB92' THEN " &
                                                                            " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_ub92_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiUb92Clm' ;" &
                                                                            " END IF ; " &
                                                                       " ELSIF l_frm_type = 'HCFA' THEN " &
                                                                            " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                " l_report_name := 'edi_hcfa_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                " l_report_name := 'EdiHcfaClm' ;" &
                                                                            " END IF ; " &
                                                                       " ELSIF l_frm_type = 'DENTAL' THEN " &
                                                                           " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                                 " l_report_name := 'edi_dent_clm.rdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN" &
                                                                                 " l_report_name := 'EdiDentClm' ;" &
                                                                            " END IF ; " &
                                                                       " END IF ; " &
                                                                       " /*-- Call report*/ " &
                                                                       " IF :P_REPORT_TYPE = 'rdf' THEN" &
                                                                          " sch_rep_pkg.run_report(l_report_name,  " &
                                                                            " 	'FILE',  " &
                                                                            " 	'PDF',  " &
                                                                            " 	ecs_pkg.get_blob_dir('FILE')  " &
                                                                            " 		|| :P_CLM_HDR_ID  " &
                                                                            " 		|| '.pdf', '+P_CLM_HDR_ID=' " &
                                                                            " 		|| :P_CLM_HDR_ID) ; " &
                                                                            " :P_FILE_NAME := :P_CLM_HDR_ID || '.pdf' ; " &
                                                                            " ELSIF :P_REPORT_TYPE = 'trdx' THEN " &
                                                                               " telerik_rep_pkg.run_trdx_report('ECS' " &
                                                                                   " , ecs_pkg.get_database_name " &
                                                                                   " , NULL " &
                                                                                   " , l_report_name " &
                                                                                   " , '+P_CLM_HDR_ID=' " &
                                                                                   " || :P_CLM_HDR_ID " &
                                                                                   " , 'BS' " &
                                                                                   " , 'PDF' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , '' " &
                                                                                   " , l_msg " &
                                                                                   " , l_file_name ) ;" &
                                                                               " :P_FILE_NAME := l_file_name ; " &
                                                                      " END IF ; " &
                                                               " END ; " &
                                                           " ELSE " &
                                                                   " BEGIN " &
                                                                           " SELECT a.att_id " &
                                                                           " INTO l_att_id " &
                                                                           " FROM  attachments a " &
                                                                                    " , attachment_types t " &
                                                                           " WHERE a.clm_hdr_id =  :P_CLM_HDR_ID " &
                                                                                   " and a.att_typ_id = t.att_typ_id " &
                                                                                   " and t.att_typ_code ='CLAIM' " &
                                                                                   " and rownum < 2 ;    " &
                                                                   " EXCEPTION " &
                                                                               " WHEN OTHERS THEN " &
                                                                                        " :P_ATT_ID := NULL ; " &
                                                                                        " :P_MESSAGE := 'No claim image attached' ; " &
                                                                                        " RETURN ; " &
                                                                            " END ; " &
                                                                   " END IF ; " &
                                                       " END IF ; " &
                                                                           " :P_MESSAGE := 'SUCCESS' ; " &
                                                                           " :P_ATT_ID:=l_att_id; " &
                                    " EXCEPTION  " &
                                             " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'Error: ' || SQLERRM  ;  " &
                                   " END; "

            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 10).Value = DupclmHdrID
            cmd.Parameters.Add("P_REPORT_TYPE", OracleType.VarChar, 50).Value = report_type

            pMessage = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            pMessage.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pMessage)
            pFileName = New OracleParameter("P_FILE_NAME", OracleType.Char, 2000)
            pFileName.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pFileName)
            pAttId = New OracleParameter("P_ATT_ID", OracleType.Char, 2000)
            pAttId.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pAttId)

            cmd.ExecuteNonQuery()

            pMessage.Value = pMessage.Value.ToString().Trim()
            pFileName.Value = pFileName.Value.ToString().Trim()
            pAttId.Value = pAttId.Value.ToString().Trim()

            If pMessage.Value.ToString = "SUCCESS" Then
                l_Result = String.Format("{0}|{1}|{2}", pMessage.Value.ToString(), pFileName.Value.ToString(), pAttId.Value.ToString())
            Else
                l_Result = pMessage.Value.ToString
            End If

        Catch ex As Exception
            l_Result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_Result

    End Function

    ''Added Vijayalakshmi-for ajax loading panel in Duplicate claim View EOB
    <WebMethod(EnableSession:=True)>
    Public Function DupViewEOB(ByVal DupclmHdrID As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim drRecords As OracleDataReader
        Dim l_ConnStr As New ConnString
        Dim l_Result As String = ""
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Result = "Session Expired"
            Return l_Result
        End If

        Try
            Dim query As String = " SELECT " &
                                            "   ( SELECT clm_rou_pkg.claim_is_processed( " & DupclmHdrID & " )   FROM dual )  l_processReport " &
                                            ",  ( SELECT clm_pkg.clm_is_paid(" & DupclmHdrID & ") FROM dual )  l_clmReport " &
                                     " FROM " &
                                               " dual "

            con.Open()
            cmd = New OracleCommand(query, con)
            drRecords = cmd.ExecuteReader()

            If drRecords.HasRows Then
                drRecords.Read()
                l_Result = String.Format("{0}|{1}", drRecords("l_processReport"), drRecords("l_clmReport"))
            End If
            drRecords.Close()
        Catch ex As Exception
            l_Result = ex.Message.ToString
        Finally
            drRecords.Close()
            cmd.Dispose()
            con.Close()
        End Try
        Return l_Result
    End Function

    ''Added Vijayalakshmi -Begin-on 08-12-2015- Radwindow for duplicate claims
    <WebMethod(EnableSession:=True)>
    Public Function GetDupClaim(ByVal clmDetID As String, ByVal filterExpressionsAsSQL As String) As Generic.IList(Of ClaimDUP)
        Dim l_ConnStr As New ConnString
        Dim conClaimDUP As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim daClaimDUP As New OracleDataAdapter
        Dim cmdClaimDUP As New OracleCommand
        Dim dsClaimDUP As New Data.DataSet
        Dim DUPList As New Generic.List(Of ClaimDUP)()
        Dim l_claimDUP As ClaimDUP
        Dim l_filterExpression As String = ""
        Dim l_sortExpressions, filterExpressionVal As String

        'For Each expression As GridFilterExpression In filterExpressionlist
        '    filterExpressionVal = GetFilterExpression(expression)
        '    If filterExpressionVal <> "" Then
        '        l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
        '    End If
        'Next

        'If sortExpressions <> "" Then
        '    l_sortExpressions = " ORDER BY " & sortExpressions & ""
        'Else
        l_sortExpressions = " ORDER BY DosFrom  desc , DosTo desc "
        'End If

        Try

            Dim query As String = "SELECT * FROM ( " &
                                     "SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                           " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                      " FROM ( " &
                                            " SELECT  " &
                                                       "  cd.dos_from                                                                               DosFrom  " &
                                                        " , cd.dos_to                                                                               DosTo  " &
                                                        " , cd.amount_charged                                                                       AmtCharged  " &
                                                        " , cd.amount_paid                                                                          AmtPaid  " &
                                                        " , cd.repriced_amount                                                                      RepricedAmt  " &
                                                        " , cd.entered_pos_code                                                                     EnteredPosCode  " &
                                                        " , cd.entered_tos_code                                                                     EnteredTosCode  " &
                                                        " , cd.copay_amount                                                                         Copay  " &
                                                        " , cd.deductible_amount                                                                    Deductable  " &
                                                        " , cd.co_insurance_amount                                                                  CoInsAmt  " &
                                                        " , cd.entered_prc_code                                                                     EnteredPrcCode  " &
                                                        " , cd.entered_rev_code                                                                     EnteredRevCode  " &
                                                        " , cd.entered_mod_code                                                                     EnteredModCode  " &
                                                        " , cd.entered_toh_code                                                                     EnteredTohCode " &
                                                        " , cd.entered_sur_code                                                                     EnteredSurCode " &
                                                        " , cd.units                                                                                Units " &
                                                        " , ch.claim_ref                                                                            ClaimNum  " &
                                                        " , cd.clm_hdr_id                                                                           ClmHdrID " &
                                                        " , cd.insured_pty_id                                                                       InsuredPtyID " &
                                                        " , ch.complete_flag                                                                        CompleteFlag  " &
                                                        " , ch.received_date                                                                        ReceivedDate " &
                                                        " , SUBSTR(pty_pkg.get_pty_name(ch.provider_pty_id), 1, 60)                                 ProvName" &
                                                        " , ch.provider_pty_id                                                                      ProviderPtyId " &
                                                        " , (SELECT clm_sta_code FROM claim_status cs WHERE cs.clm_sta_id=ch.clm_sta_id )           Status  " &
                                                        " , (SELECT ben_code FROM benefit_codes bc WHERE bc.ben_id=cd.ben_id )                      BenefitCode  " &
                                                        " , (SELECT ine_code FROM ineligible_codes ic WHERE ic.ine_id=cd.ine_id )                   InelCode  " &
                                                        " , p.pty_id                                                                                PtyID  " &
                                                        " , substr ( clm_pkg.get_pty_fid_ssn (ch.provider_pty_id ), 1, 12 )                         FidSSN  " &
                                                        " , (SELECT  acc_lvl_code FROM accrual_levels al WHERE al.acc_lvl_id = ch.acc_lvl_id )      AccLevelCode  " &
                                    "  FROM  " &
                                                       "  claim_details cd  " &
                                                        " JOIN claim_hdrs ch ON (cd.clm_hdr_id=ch.clm_hdr_id)  " &
                                                        " JOIN parties p  ON (p.pty_id=ch.provider_pty_id) " &
                                     " WHERE " &
                                                        " clm_det_id in " &
                                                         " ( SELECT  dup_clm_det_id  FROM  claim_details_dup_view   WHERE  clm_det_id= " & clmDetID & " ) " &
                                   " ) q  WHERE  1 = 1 " & filterExpressionsAsSQL.ToUpper &
                                " ) "

            conClaimDUP.Open()
            cmdClaimDUP = New OracleCommand(query, conClaimDUP)
            daClaimDUP.SelectCommand = cmdClaimDUP
            daClaimDUP.Fill(dsClaimDUP)

            For Each row As DataRow In dsClaimDUP.Tables(0).Rows
                l_claimDUP = New ClaimDUP
                l_claimDUP.ClmHdrID = row("ClmHdrID").ToString
                l_claimDUP.InsuredPtyID = row("InsuredPtyID").ToString
                If row("DosFrom").ToString <> "" Then
                    l_claimDUP.DosFrom = Format(row("DosFrom"), "MM-dd-yyyy")
                End If
                If row("DosTo").ToString <> "" Then
                    l_claimDUP.DosTo = Format(row("DosTo"), "MM-dd-yyyy")
                End If
                l_claimDUP.AmtCharged = String.Format("{0:n}", row("AmtCharged"))
                l_claimDUP.AmtPaid = String.Format("{0:n}", row("AmtPaid"))
                l_claimDUP.RepricedAmt = String.Format("{0:n}", row("RepricedAmt"))
                l_claimDUP.Copay = String.Format("{0:n}", row("Copay"))
                l_claimDUP.Deductable = String.Format("{0:n}", row("Deductable"))
                l_claimDUP.CoInsAmt = String.Format("{0:n}", row("CoInsAmt"))
                l_claimDUP.EnteredPrcCode = row("EnteredPrcCode").ToString
                l_claimDUP.EnteredRevCode = row("EnteredRevCode").ToString
                l_claimDUP.EnteredModCode = row("EnteredModCode").ToString
                l_claimDUP.EnteredTohCode = row("EnteredTohCode").ToString
                l_claimDUP.EnteredSurCode = row("EnteredSurCode").ToString
                l_claimDUP.EnteredPosCode = row("EnteredPosCode").ToString
                l_claimDUP.EnteredTosCode = row("EnteredTosCode").ToString
                l_claimDUP.ProvName = row("ProvName").ToString
                l_claimDUP.ClaimNum = row("ClaimNum").ToString
                l_claimDUP.Units = row("Units").ToString
                l_claimDUP.CompleteFlag = row("CompleteFlag").ToString
                If row("ReceivedDate").ToString <> "" Then
                    l_claimDUP.ReceivedDate = Format(row("ReceivedDate"), "MM-dd-yyyy")
                End If
                l_claimDUP.Status = row("Status").ToString
                l_claimDUP.BenefitCode = row("BenefitCode").ToString
                l_claimDUP.InelCode = row("InelCode").ToString
                l_claimDUP.PtyID = row("PtyID").ToString
                l_claimDUP.ProviderPtyId = row("ProviderPtyId").ToString
                l_claimDUP.FidSSN = row("FidSSN").ToString
                l_claimDUP.AccLevelCode = row("AccLevelCode").ToString
                l_claimDUP.ErrorMsg = "SUCCESS"
                DUPList.Add(l_claimDUP)
            Next

        Catch ex As Exception
            l_claimDUP = New ClaimDUP
            l_claimDUP.ErrorMsg = "ERROR"
            DUPList.Add(l_claimDUP)
        Finally
            dsClaimDUP.Dispose()
            daClaimDUP.Dispose()
            cmdClaimDUP.Dispose()
            conClaimDUP.Close()
        End Try

        Return DUPList
    End Function

    '' Getting Grp and Treaties record after clicking date field
    <WebMethod(EnableSession:=True)>
    Public Function GetDetails(ByVal claimDosFrom As Date, ByVal claimDosTo As Date, ByVal ClmHdrID As Int32, ByVal FormType As String, ByVal patientPtyID As Int32, ByVal InsuredPtyId As Int32, ByVal injIncId As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ClaimLineValue As String = ""
        Dim errMsg, grp_info, try_info As OracleParameter
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try

            Dim Query As String = " DECLARE " &
                                         " l_pln_typ_code VARCHAR2(100) ; " &
                                         " l_pln_prt_id   NUMBER ; " &
                                         " l_pln_id       NUMBER ; " &
                                         " l_dos_from     DATE ; " &
                                         " l_try_id       NUMBER ; " &
                                         " l_sec_ins_claim_flag 	VARCHAR2(1) := 'N'; " &
                                 " BEGIN " &
                                                 " IF :P_DOS_FROM IS NOT NULL AND " &
                                                                    "  :P_DOS_TO IS NOT NULL THEN   " &
                                                      " BEGIN " &
                                                            " SELECT " &
                                                                " DECODE(COUNT(*), 0, 'N', 'Y') " &
                                                            " INTO " &
                                                                " l_sec_ins_claim_flag " &
                                                            " FROM " &
                                                                " claim_hdrs ch " &
                                                            " WHERE " &
                                                                " ch.clm_hdr_id = :P_CLM_HDR_ID " &
                                                                " AND (SELECT COUNT(*) FROM students stu WHERE stu.pty_id = ch.patient_pty_id) > 0 " &
                                                                " AND ch.other_accident = 'Y' ; " &
                                                                        " IF :P_FRM_TYP_CODE IN ('HCFA', 'UB92', 'SUPER') THEN " &
                                                                                        " l_pln_typ_code := 'MEDICAL'; " &
                                                                            " ELSE " &
                                                                                        " l_pln_typ_code := :P_FRM_TYP_CODE ; " &
                                                                        " END IF; " &
                                                                                        " l_pln_prt_id := clm_pkg.get_clm_pln_prt_id( " &
                                                                                                            "   :P_PATIENT_PTY_ID " &
                                                                                                            " , :P_INSURED_PTY_ID " &
                                                                                                            " , :P_DOS_FROM " &
                                                                                                            " , :P_DOS_TO " &
                                                                                                            " , l_pln_typ_code " &
                                                                                                            " , :P_INJ_INC_ID " &
                                                                                                            " , l_sec_ins_claim_flag) ; " &
                                                                    " EXCEPTION " &
                                                                            " WHEN OTHERS THEN " &
                                                                                        " l_pln_prt_id := NULL ; " &
                                                        " END ; " &
                                                                     " :p_grp_info := clm_pkg.get_clm_grp_info(l_pln_prt_id) ; " &
                                                     " ELSE " &
                                                                    "  :p_grp_info := NULL ; " &
                                                 " END IF ; " &
                                                 " /* Get Treaty Info */ " &
                                       " IF l_pln_prt_id IS NOT NULL THEN " &
                                                     " SELECT pln_id INTO l_pln_id FROM plan_participants WHERE pln_prt_id = l_pln_prt_id ; " &
                                                     " SELECT MIN(dos_from) INTO l_dos_from FROM claim_details WHERE clm_hdr_id = :P_CLM_HDR_ID ; " &
                                                " IF l_dos_from IS NOT NULL THEN " &
                                                            "  l_try_id := clm_lag_pkg.get_pln_try_id (l_pln_id, l_dos_from, :P_INJ_INC_ID ) ; " &
                                                " END IF ; " &
                                                " IF l_try_id IS NOT NULL THEN " &
                                                            "  SELECT description INTO :p_try_info FROM treaties WHERE try_id = l_try_id ; " &
                                                " END IF ; " &
                                       " END IF ; " &
                                              " :P_MESSAGE := 'SUCCESS' ; " &
                                      " EXCEPTION " &
                                                " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Contact Administrator -' || SQLERRM ; " &
                                 " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DOS_FROM", OracleType.DateTime, 10).Value = claimDosFrom
            cmd.Parameters.Add("P_DOS_TO", OracleType.DateTime, 10).Value = claimDosTo
            cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Int32, 10).Value = patientPtyID
            cmd.Parameters.Add("P_INSURED_PTY_ID", OracleType.Int32, 10).Value = InsuredPtyId
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Int32, 10).Value = ClmHdrID
            cmd.Parameters.Add("P_FRM_TYP_CODE", OracleType.VarChar, 10).Value = FormType
            If injIncId <> "" Then
                cmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = injIncId
            Else
                cmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            try_info = New OracleParameter("p_try_info", OracleType.Char, 2000)
            try_info.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(try_info)

            grp_info = New OracleParameter("p_grp_info", OracleType.Char, 2000)
            grp_info.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(grp_info)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()
            try_info.Value = try_info.Value.ToString().Trim()
            grp_info.Value = grp_info.Value.ToString().Trim()

            l_ClaimLineValue = String.Format("{0}|{1}|{2}", grp_info.Value, try_info.Value, errMsg.Value)
        Catch ex As Exception
            l_ClaimLineValue = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_ClaimLineValue
    End Function

    '' Getting POS Description
    <WebMethod(EnableSession:=True)>
    Public Function GetPosDesc(ByVal posDescription As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drPos As OracleDataReader
        Dim posDesc As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        Try
            Dim query As String = String.Format("SELECT " &
                                                        "   pos_id             pos_id " &
                                                        " , description        description " &
                                                " FROM " &
                                                            " place_of_services " &
                                                " WHERE pos_code = '{0}' ", posDescription.ToUpper)

            con.Open()
            cmd = New OracleCommand(query, con)
            drPos = cmd.ExecuteReader()
            If drPos.HasRows Then
                drPos.Read()
                posDesc = String.Format("{0}|{1}", drPos("pos_id"), drPos("description"))
            End If
            drPos.Close()
        Catch ex As Exception
            posDesc = ex.Message.ToString
        Finally
            drPos.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return posDesc
    End Function

    '' Getting TOS Description
    <WebMethod(EnableSession:=True)>
    Public Function GetTosDesc(ByVal tosDescription As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drTos As OracleDataReader
        Dim tosDesc As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        Try
            Dim query As String = String.Format("SELECT " &
                                                        "   tos_id        tos_id " &
                                                        " , description   description " &
                                                " FROM " &
                                                            " type_of_services " &
                                                " WHERE tos_code = '{0}' ", tosDescription.ToUpper)

            con.Open()
            cmd = New OracleCommand(query, con)
            drTos = cmd.ExecuteReader()
            If drTos.HasRows Then
                drTos.Read()
                tosDesc = String.Format("{0}|{1}", drTos("tos_id"), drTos("description"))
            End If
            drTos.Close()

        Catch ex As Exception
            tosDesc = ex.Message.ToString
        Finally
            drTos.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return tosDesc
    End Function

    '' Getting Procedure Code Description
    <WebMethod(EnableSession:=True)>
    Public Function GetProcDesc(ByVal procDescription As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drProc As OracleDataReader
        Dim procDesc As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = String.Format("SELECT " &
                                                        "  prc_id            prc_id " &
                                                        " ,description       description" &
                                                " FROM " &
                                                            " procedure_codes " &
                                                " WHERE prc_code = '{0}' ", procDescription.ToUpper)

            con.Open()
            cmd = New OracleCommand(query, con)
            drProc = cmd.ExecuteReader()
            If drProc.HasRows Then
                drProc.Read()
                procDesc = String.Format("{0}|{1}", drProc("prc_id"), drProc("description"))
            End If
            drProc.Close()
        Catch ex As Exception
            procDesc = ex.Message.ToString
        Finally
            drProc.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return procDesc
    End Function

    '' Getting Modifiers Code
    <WebMethod(EnableSession:=True)>
    Public Function GetModDesc(ByVal modDescription As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drMod As OracleDataReader
        Dim modDesc As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        Try
            Dim query As String = String.Format("SELECT " &
                                                          "  mod_id             mod_id " &
                                                          " ,description        description" &
                                                " FROM " &
                                                            "modifiers " &
                                                " WHERE mod_code = '{0}' ", modDescription.ToUpper)

            con.Open()
            cmd = New OracleCommand(query, con)
            drMod = cmd.ExecuteReader()
            If drMod.HasRows Then
                drMod.Read()
                modDesc = String.Format("{0}|{1}", drMod("mod_id"), drMod("description"))
            End If
            drMod.Close()
        Catch ex As Exception
            modDesc = ex.Message.ToString
        Finally
            drMod.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return modDesc
    End Function

    '' Getting Revenue description
    <WebMethod(EnableSession:=True)>
    Public Function GetRevDesc(ByVal revDescription As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim drRev As OracleDataReader
        Dim revDesc As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = String.Format("SELECT " &
                                                        "  rev_cod_id         rev_id " &
                                                        " ,description   description" &
                                                " FROM " &
                                                            "revenue_codes " &
                                                " WHERE rev_code = '{0}' ", revDescription)

            con.Open()
            cmd = New OracleCommand(query, con)
            drRev = cmd.ExecuteReader()
            If drRev.HasRows Then
                drRev.Read()
                revDesc = String.Format("{0}|{1}", drRev("rev_id"), drRev("description"))
            End If
            drRev.Close()
        Catch ex As Exception
            revDesc = ex.Message.ToString
        Finally
            drRev.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return revDesc
    End Function

    ''Getting dx_id from diagnosis_codes
    <WebMethod(EnableSession:=True)>
    Public Function GetDxID(ByVal enteredDXCode As String, ByVal IcdType As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim dxID As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        Try
            Dim query As String = String.Format("SELECT " &
                                                       "  clm_pkg.get_dx_id('" & enteredDXCode & "','" & IcdType & "')     dx_id " &
                                                " FROM " &
                                                       " dual ")

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            dxID = cmd.ExecuteScalar().ToString()
        Catch ex As Exception
            dxID = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return dxID
    End Function

    ''Getting prc_id from procedure_codes
    <WebMethod(EnableSession:=True)>
    Public Function GetProcID(ByVal procCode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim procID As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        Try
            Dim query As String = String.Format("SELECT " &
                                                       " clm_pkg.get_prc_id('" & procCode & "')     proc_id " &
                                                " FROM " &
                                                       " dual ")

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            procID = cmd.ExecuteScalar().ToString()
        Catch ex As Exception
            procID = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return procID
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetInelCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("match").ToString <> "" Then
            match = " AND ine_code LIKE '" & context("match").ToString.ToUpper & "%'"
        End If

        query = " SELECT " &
                            "   ine_id " &
                            " , ine_code " &
                            " , ine_comment " &
                " FROM " &
                            " ineligible_codes " &
                " WHERE " &
                             " 1=1 " & match &
                "  ORDER BY " &
                            " ine_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daInel As New OracleDataAdapter(cmd)
        Dim dtInel As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daInel.Fill(dtInel)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtInel.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("ine_code").ToString()
                itemData.Value = dtRow("ine_id").ToString()
                itemData.Attributes("ine_code") = dtRow("ine_code").ToString()
                itemData.Attributes("ine_comment") = dtRow("ine_comment").ToString()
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
            dtInel.Dispose()
            daInel.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Added Vijayalakshmi-06-03-2016-Reason Code
    <WebMethod(EnableSession:=True)>
    Public Function GetReasonCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " &
                       "    prc.pre_rea_id " &
                       "  , prc.pre_rea_code " &
                       "  , prc.description" &
                 " FROM  " &
                       "  pre_reason_codes prc  " &
                  " ORDER BY " &
                        " prc.pre_rea_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daReasonCode As New OracleDataAdapter(cmd)
        Dim dtReasonCode As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daReasonCode.Fill(dtReasonCode)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtReasonCode.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pre_rea_code").ToString()
                itemData.Value = dtRow("pre_rea_id").ToString()
                itemData.Attributes("pre_rea_code") = dtRow("pre_rea_code").ToString()
                itemData.Attributes("pre_rea_id") = dtRow("pre_rea_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtReasonCode.Dispose()
            daReasonCode.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Added Contact Code-06-03-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetContactTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " &
                           "    pcct.pre_con_typ_id " &
                           " ,  pcct.pre_con_typ_code   " &
                           " ,  pcct.description  " &
                 " FROM  " &
                           "   pre_cert_contact_types pcct  " &
                 " ORDER BY " &
                           " pcct.pre_con_typ_code "


        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daContact As New OracleDataAdapter(cmd)
        Dim dtContact As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daContact.Fill(dtContact)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtContact.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pre_con_typ_code").ToString()
                itemData.Value = dtRow("pre_con_typ_id").ToString()
                itemData.Attributes("pre_con_typ_code") = dtRow("pre_con_typ_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtContact.Dispose()
            daContact.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Added AdmissionTypes-06-03-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetAdmissionTypes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " &
                           "    pat.pre_adm_id " &
                           "  , pat.pre_adm_code   " &
                           "  , pat.description  " &
                 " FROM  " &
                           "   pre_admission_types pat  " &
                 " ORDER BY " &
                            " pat.pre_adm_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAdmission As New OracleDataAdapter(cmd)
        Dim dtAdmission As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daAdmission.Fill(dtAdmission)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtAdmission.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pre_adm_code").ToString()
                itemData.Value = dtRow("pre_adm_id").ToString()
                itemData.Attributes("pre_adm_id") = dtRow("pre_adm_id").ToString()
                itemData.Attributes("pre_adm_code") = dtRow("pre_adm_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtAdmission.Dispose()
            daAdmission.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Added PrecertBenefitCode-06-06-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetPrecertBenefitCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " &
                           "     bc.ben_id " &
                           "  ,  bc.ben_code   " &
                           "  ,  bc.description  " &
                 " FROM  " &
                           "    benefit_codes bc  " &
                 " ORDER BY " &
                            " bc.ben_code"

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daBenefit As New OracleDataAdapter(cmd)
        Dim dtBenefit As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daBenefit.Fill(dtBenefit)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtBenefit.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("ben_code").ToString()
                itemData.Value = dtRow("ben_id").ToString()
                itemData.Attributes("ben_code") = dtRow("ben_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtBenefit.Dispose()
            daBenefit.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Added RevenueCodes-06-06-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetRevenueCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " &
                           "     rc.rev_cod_id " &
                           "  ,  rc.rev_code   " &
                           "  ,  rc.description  " &
                 " FROM  " &
                           "    revenue_codes rc  " &
                 " ORDER BY " &
                          "    rc.rev_code  "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daRevenue As New OracleDataAdapter(cmd)
        Dim dtRevenue As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daRevenue.Fill(dtRevenue)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtRevenue.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("rev_code").ToString()
                itemData.Value = dtRow("rev_cod_id").ToString()
                itemData.Attributes("rev_code") = dtRow("rev_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtRevenue.Dispose()
            daRevenue.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Added AcuteFor-06-03-2016
    <WebMethod(EnableSession:=True)>
    Public Function GetAcuteCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " &
                           "   pac.pre_acu_id " &
                           " , pac.pre_acu_code   " &
                           " , pac.description  " &
                 " FROM  " &
                           "  pre_acute_codes pac  " &
                 " ORDER BY " &
                            " pac.pre_acu_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAcuteCode As New OracleDataAdapter(cmd)
        Dim dtAcuteCode As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daAcuteCode.Fill(dtAcuteCode)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtAcuteCode.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("pre_acu_code").ToString()
                itemData.Value = dtRow("pre_acu_id").ToString()
                itemData.Attributes("pre_acu_code") = dtRow("pre_acu_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtAcuteCode.Dispose()
            daAcuteCode.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Getting Acciednts Code
    <WebMethod(EnableSession:=True)>
    Public Function GetAccidentCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("PatientPtyID") <> "" Then
            query = " SELECT " &
                                " a.acdt_id                                 acdt_id   " &
                                " , a.acdt_code                             acdt_code " &
                                " ,  TO_CHAR( a.acdt_date,'MM-DD-YYYY')     acdt_date " &
                                " , a.description                           description" &
                                " , p.fid_ssn                               fid_ssn" &
                                " , p.member_id                             member_id" &
                                " , p.name                                  name" &
                                " , p.first_name                            first_name" &
                    " FROM " &
                                 " accidents a " &
                                 " JOIN parties p ON (a.pty_id=p.pty_id) " &
                   " WHERE " &
                                " a.pty_id = " & context("PatientPtyID") &
                    " ORDER BY " &
                                "  a.acdt_code "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daAccdt As New OracleDataAdapter(cmd)
            Dim dtaccdt As New DataTable()
            Try
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daAccdt.Fill(dtaccdt)
                For Each dtaccdtRow As DataRow In dtaccdt.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Text = dtaccdtRow("acdt_code").ToString()
                    itemData.Value = dtaccdtRow("acdt_id").ToString()
                    itemData.Attributes("acdt_code") = dtaccdtRow("acdt_code").ToString()
                    itemData.Attributes("acdt_date") = dtaccdtRow("acdt_date").ToString()
                    itemData.Attributes("description") = dtaccdtRow("description").ToString()
                    itemData.Attributes("fid_ssn") = dtaccdtRow("fid_ssn").ToString()
                    itemData.Attributes("member_id") = dtaccdtRow("member_id").ToString()
                    itemData.Attributes("name") = dtaccdtRow("name").ToString()
                    itemData.Attributes("first_name") = dtaccdtRow("first_name").ToString()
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
                dtaccdt.Dispose()
                daAccdt.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''Getting confinements Code
    <WebMethod(EnableSession:=True)>
    Public Function GetConfinementsCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("PatientPtyID") <> "" Then
            query = " SELECT " &
                              "   conf_id 				                    conf_id" &
                              " , conf_code 				                conf_code " &
                              " , TO_CHAR(admission_date,'MM-DD-YYYY')      admission_date" &
                              " , TO_CHAR(discharge_date,'MM-DD-YYYY')      discharge_date" &
                     " FROM " &
                                " confinements " &
                     " WHERE  " &
                                " patient_pty_id= " & context("PatientPtyID") & " " &
                     " ORDER BY " &
                                " conf_code "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daConf As New OracleDataAdapter(cmd)
            Dim dtConf As New DataTable()
            Try
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daConf.Fill(dtConf)
                For Each dtaccdtRow As DataRow In dtConf.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Text = dtaccdtRow("conf_code").ToString()
                    itemData.Value = dtaccdtRow("conf_id").ToString()
                    itemData.Attributes("conf_code") = dtaccdtRow("conf_code").ToString()
                    itemData.Attributes("admission_date") = dtaccdtRow("admission_date").ToString()
                    itemData.Attributes("discharge_date") = dtaccdtRow("discharge_date").ToString()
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
                dtConf.Dispose()
                daConf.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''Getting Refund Benefit Code
    <WebMethod(EnableSession:=True)>
    Public Function GetRefundBenCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"

            query = " SELECT " &
                                "    ben_id " &
                                " ,  ben_code " &
                                " ,  description " &
                    " FROM " &
                                " benefit_codes " &
                    " WHERE " &
                                " ben_code   LIKE '" & match & "' " &
                    " ORDER BY  " &
                                 " ben_code     "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daRefundBen As New OracleDataAdapter(cmd)
            Dim dtRefundBen As New DataTable()
            Try
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daRefundBen.Fill(dtRefundBen)
                For Each dtaccdtRow As DataRow In dtRefundBen.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Text = dtaccdtRow("ben_code").ToString()
                    itemData.Value = dtaccdtRow("ben_id").ToString()
                    itemData.Attributes("ben_code") = dtaccdtRow("ben_code").ToString()
                    itemData.Attributes("description") = dtaccdtRow("description").ToString()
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
                dtRefundBen.Dispose()
                daRefundBen.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''Getting tooth_id from tooth_codes
    <WebMethod(EnableSession:=True)>
    Public Function GetToothID(ByVal toothCode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim tohID As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        Try
            Dim query As String = String.Format("SELECT " &
                                                       " clm_pkg.get_toh_id('" & toothCode & "')     toh_id " &
                                                " FROM " &
                                                       " dual ")

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            tohID = cmd.ExecuteScalar().ToString()
        Catch ex As Exception
            tohID = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return tohID
    End Function

    '' Getting tooth code for dental claims
    <WebMethod(EnableSession:=True)>
    Public Function GetToothCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT  " &
                        "   toh_id " &
                        " , toh_code " &
                        " , description " &
                " FROM " &
                        " tooth_codes " &
                " ORDER BY " &
                            " toh_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daTooth As New OracleDataAdapter(cmd)
        Dim dtTooth As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daTooth.Fill(dtTooth)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtTooth.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("toh_code").ToString()
                itemData.Value = dtRow("toh_id").ToString()
                itemData.Attributes("toh_code") = dtRow("toh_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtTooth.Dispose()
            daTooth.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Getting sur_id from surface_codes
    <WebMethod(EnableSession:=True)>
    Public Function GetSurID(ByVal surCode As String) As String

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim surID As String = ""
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        Try
            Dim query As String = String.Format("SELECT " &
                                                       " clm_pkg.get_sur_id('" & surCode & "')     sur_id " &
                                                " FROM " &
                                                       " dual ")

            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = CommandType.Text
            surID = cmd.ExecuteScalar().ToString()
        Catch ex As Exception
            surID = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return surID
    End Function

    '' Getting surface code for dental claims
    <WebMethod(EnableSession:=True)>
    Public Function GetSurfaceCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String


        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                            " sur_id " &
                             " , sur_code " &
                            " , description " &
                " FROM " &
                            "  surface_codes " &
                " ORDER BY  " &
                            " sur_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daSurface As New OracleDataAdapter(cmd)
        Dim dtSurface As New DataTable()
        Try
            Dim lt As New Generic.List(Of RadComboBoxItem)
            Dim items As New Generic.List(Of ComboBoxItem)
            con.Open()
            daSurface.Fill(dtSurface)
            Dim i As Integer = 0
            For Each dtRow As DataRow In dtSurface.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("sur_code").ToString()
                itemData.Value = dtRow("sur_id").ToString()
                itemData.Attributes("sur_code") = dtRow("sur_code").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtSurface.Dispose()
            daSurface.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Getting pln_prt_id
    <WebMethod(EnableSession:=True)>
    Public Function GetPlnPrtID(ByVal patientPtyID As String, ByVal insuredPtyId As String, ByVal plnType As String, ByVal DOSFrom As String, ByVal DOSTo As String, ByVal InjIncID As String, ByVal clmHdrId As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim l_value As String
        Dim errMsg, plnPrtID As OracleParameter
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim query As String = " DECLARE " &
                                                " NOT_COVERED 		    NUMBER := -20001 ; " &
                                                " DOS_FROM_NOT_COVERED 	NUMBER := -20002 ; " &
                                                " DOS_TO_NOT_COVERED 	NUMBER := -20003 ; " &
                                                " MORE_THAN_ONE_PLAN 	NUMBER := -20004 ; " &
                                                " l_pln_prt_id 		    NUMBER ; " &
                                                " l_sec_ins_claim_flag 	VARCHAR2(1) := 'N'; " &
                                    " BEGIN " &
                                        " SELECT " &
                                            " DECODE(COUNT(*), 0, 'N', 'Y') " &
                                        " INTO " &
                                            " l_sec_ins_claim_flag " &
                                        " FROM " &
                                            " claim_hdrs ch " &
                                        " WHERE " &
                                            " ch.clm_hdr_id = :P_CLM_HDR_ID " &
                                            " AND (SELECT COUNT(*) FROM students stu WHERE stu.pty_id = ch.patient_pty_id) > 0 " &
                                            " AND ch.other_accident = 'Y' ; " &
                                        " BEGIN " &
                                              " l_pln_prt_id := clm_pkg.get_clm_pln_prt_id ( :P_PATIENT_PTY_ID, :P_INSURED_PTY_ID, :P_DOS_FROM, :P_DOS_TO, :P_PLN_TYPE, :P_INJ_INC_ID, l_sec_ins_claim_flag) ; " &
                                              " :P_PLN_PRT_ID := l_pln_prt_id ; " &
                                        " EXCEPTION " &
                                             " WHEN OTHERS THEN " &
                                               " IF SQLCODE = NOT_COVERED THEN " &
                                                    " :P_PLN_PRT_ID := NULL ; " &
                                                    " :P_MESSAGE := 'Warning! The patient is not covered by any plan' ; " &
                                                    " RETURN ; " &
                                               " ELSIF SQLCODE =  DOS_FROM_NOT_COVERED THEN " &
                                                    " :P_PLN_PRT_ID := NULL ; " &
                                                    " :P_MESSAGE := 'The patient is not covered for FROM Date of service.  Please enter covered date' ; " &
                                                    " RETURN ; " &
                                               " ELSIF SQLCODE =  DOS_TO_NOT_COVERED THEN " &
                                                    " :P_PLN_PRT_ID := NULL ; " &
                                                    " :P_MESSAGE := 'The patient is not covered for TO Date of service.  Please enter covered date' ; " &
                                                    " RETURN ; " &
                                               " ELSIF SQLCODE =  MORE_THAN_ONE_PLAN THEN " &
                                                    " :P_PLN_PRT_ID := NULL ; " &
                                                    " :P_MESSAGE := 'The patient is covered more than one plan.  Contact System Admin' ; " &
                                                    " RETURN ; " &
                                               " ELSE " &
                                                    " :P_PLN_PRT_ID := NULL ; " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                                    " RETURN ; " &
                                               " END IF ; " &
                                        " END ; " &
                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION " &
                                             " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := SQLERRM ; " &
                                " END ;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number, 10).Value = patientPtyID
            cmd.Parameters.Add("P_INSURED_PTY_ID", OracleType.Number, 10).Value = insuredPtyId
            If DOSFrom = "" Then
                cmd.Parameters.Add("P_DOS_FROM", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_DOS_FROM", OracleType.DateTime).Value = DOSFrom
            End If

            If DOSTo = "" Then
                cmd.Parameters.Add("P_DOS_TO", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_DOS_TO", OracleType.DateTime).Value = DOSTo
            End If


            If InjIncID = "" Then
                cmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = InjIncID
            End If

            cmd.Parameters.Add("P_PLN_TYPE", OracleType.VarChar, 20).Value = plnType
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrId
            plnPrtID = New OracleParameter("P_PLN_PRT_ID", OracleType.Number, 20)
            plnPrtID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(plnPrtID)

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()

            l_value = String.Format("{0}|{1}", plnPrtID.Value, errMsg.Value)

        Catch ex As Exception
            l_value = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_value
    End Function

    '' Added by Meenakshi on 24-Oct-2017 - To get injury dropdown in claims Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetInjuryIncident(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim l_OracleConnstr As New ConnString
        Dim ComboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            ComboData.Items = result.ToArray()
            Return ComboData
        End If
        If (context("DOSFrom") <> "" And context("pty_id") <> "") Then

            query = " SELECT " &
                                " ii.inj_inc_id                               inj_id" &
                                " , TO_CHAR(ii.injury_date, 'MM-DD-YYYY')     injury_date " &
                                " , ba.description                            body_area " &
                                " , bp.description                            body_part " &
                                " , ii.injury_side                            side" &
                                " , ads_pkg.get_ads_injuries(ii.inj_inc_id)   injuries " &
                                " , ii.athletic_related_inj_flag " &
                                " , ii.status " &
                                " , NVL(TO_CHAR(ii.closed_injury_date, 'MM-DD-YYYY' ),'') closed_date " &
                    " FROM " &
                                " students                stu " &
                                " JOIN injury_incidents   ii  ON (ii.stu_id = stu.stu_id) " &
                                " JOIN body_areas         ba  ON (ba.body_area_id = ii.body_area_id) " &
                                " JOIN body_parts         bp  ON (bp.body_part_id = ii.body_part_id) " &
                   " WHERE " &
                                " stu.pty_id =" & context("pty_id") &
                                " AND incident_type = 'INJURY' " &
                                " AND TRUNC(ii.injury_date) <= '" & context("DOSFrom") & "'" &
                    " ORDER BY " &
                                " ii.injury_date desc, ii.inj_inc_id desc "


            Dim con As New OracleConnection
            con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daInjIncCom As New OracleDataAdapter(cmd)
            Dim dtInjIncCom As New DataTable()

            Try
                con.Open()
                daInjIncCom.Fill(dtInjIncCom)

                For Each dtRow As DataRow In dtInjIncCom.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("inj_id").ToString()
                    itemData.Value = dtRow("inj_id").ToString()
                    itemData.Attributes("injury_date") = dtRow("injury_date").ToString()
                    itemData.Attributes("body_area") = dtRow("body_area").ToString()
                    itemData.Attributes("body_part") = dtRow("body_part").ToString()
                    itemData.Attributes("side") = dtRow("side").ToString()
                    itemData.Attributes("injuries") = dtRow("injuries").ToString()
                    itemData.Attributes("athletic_related_inj_flag") = dtRow("athletic_related_inj_flag").ToString()
                    itemData.Attributes("status") = dtRow("status").ToString()
                    itemData.Attributes("closed_date") = dtRow("closed_date").ToString()
                    result.Add(itemData)
                Next
                ComboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                ComboData.Items = result.ToArray()
            Finally
                dtInjIncCom.Dispose()
                daInjIncCom.Dispose()
                cmd.Dispose()
            End Try
        End If
        Return ComboData
    End Function

    '' Added by Meenakshi on 24-Oct-2017 - For getting corporate flag
    <WebMethod(EnableSession:=True)>
    Public Function GetSecondaryInsFlag(ByVal PtyID As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result = String.Empty
        Try
            con.Open()
            Dim query As String = " SELECT " &
                                                    " DECODE(COUNT(*), 0, 'N', 'Y' ) sec_ins_grp_flag " &
                                    " FROM  " &
                                                    " plan_participants             pp  " &
                                                    " JOIN plans                           pl            ON ( pp.pln_id = pl.pln_id )  " &
                                                    " JOIN students                    s              ON ( s.pty_id = pp.pty_id ) " &
                                                    " JOIN groups                        g              ON ( g.grp_id = s.grp_id ) " &
                                    " WHERE   " &
                                                    " pp.pty_id =  " & PtyID &
                                                    " AND pl.secondary_insurance_flag = 'Y' " &
                                                    " AND g.school_flag = 'Y' "

            cmd = con.CreateCommand
            cmd.CommandText = query
            result = "SUCCESS|" + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Added by Malathy on 25-Jul-2018 - For getting Injury count in Claim details
    <WebMethod(EnableSession:=True)>
    Public Function GetInjuryCount(ByVal ClmHdrId As String) As String
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result = String.Empty
        Try
            con.Open()
            Dim query As String = " SELECT " &
                                        " COUNT(*) " &
                                    " FROM " &
                                        " claim_details	cd " &
                                    " WHERE " &
                                        " cd.clm_hdr_id =" & ClmHdrId &
                                        " AND cd.inj_inc_id IS NOT NULL "

            cmd = con.CreateCommand
            cmd.CommandText = query
            result = "SUCCESS|" + cmd.ExecuteScalar.ToString
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Added by Malathy on 25-Jul-2018 - For updating Injury incident ID in Claim details
    <WebMethod(EnableSession:=True)>
    Public Function UpdateInjInc(ByVal clm_hdr_id As String) As String
        Dim con As OracleConnection
        Dim cmd As New OracleCommand
        Dim l_Connstr As New ConnString
        con = New OracleConnection(l_Connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim result = "SUCCESS"
        Dim ErrMsg As OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()

            Dim Query As String = " BEGIN " &
                                        " UPDATE " &
                                                " claim_details " &
                                        " SET " &
                                                " inj_inc_id = NULL " &
                                        " WHERE " &
                                                " clm_hdr_id= :P_CLM_HDR_ID ; " &
                                        " :P_MESSAGE :='SUCCESS'; " &
                                " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'ERROR IN UPDATING CLAIM DETAILS - '|| SQLERRM ; " &
                                    " ROLLBACK; " &
                                " END; "

            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = clm_hdr_id
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Added by Meenakshi on 24-Oct-2017 - To get injury incident in claims Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetIncidentInfo(ByVal inj_inc_id As String)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()

            Dim query As String = " SELECT " &
                                                  "  TO_CHAR(ii.injury_date, 'MM-DD-YYYY')     injury_date " &
                                                  " , ss.description  sport " &
                                                  " , atr.last_name || ', ' || atr.first_name   Athletic_Trainer " &
                                                  " , (  " &
                                                                " SELECT " &
                                                                                 " pr.first_name " &
                                                                                 " || NVL2(pr.middle_initial, ' ' " &
                                                                                 " || pr.middle_initial, pr.middle_initial)  || ' ' " &
                                                                                 " || pr.name || ' ' " &
                                                                                 " || pr.title " &
                                                                " FROM " &
                                                                                " pm_resources pr " &
                                                                " WHERE pr.pm_res_id = ii.billing_pm_res_id " &
                                                                " ) Supervising_Provider " &
                                                 " , ba.description body_area " &
                                                 " , bp.description body_part " &
                                                 " , ii.injury_side " &
                                                 " , ii.status " &
                                                 " , ps.description play_status " &
                                                 " , NVL(TO_CHAR(ii.closed_injury_date, 'MM-DD-YYYY' ),'') closed_date " &
                                                 " , ii.maintenance_flag " &
                                                 " , ( SELECT username FROM portal_users pu WHERE pu.port_user_id = ii.entered_port_user_id  ) username " &
                                                 " , ii.athletic_related_inj_flag " &
                                                 " , ( SELECT aec.init_eval_code FROM ath_trainer_init_eval_codes aec       WHERE aec.ath_train_init_eval_id = ii.ath_train_init_eval_id ) init_eval_code " &
                                                 " , ii.athletic_trainer_notes " &
                                                 ", ii.high_risk_flag" &
                                " FROM " &
                                                 " injury_incidents ii " &
                                                 " JOIN student_sports       ss            ON         ( ss.sport_id = ii.sport_id ) " &
                                                 " JOIN athletic_trainers    atr          ON         ( atr.ath_trainer_id = ii.ath_trainer_id ) " &
                                                 " JOIN body_areas                              ba           ON         ( ba.body_area_id = ii.body_area_id ) " &
                                                 " JOIN body_parts                              bp           ON         ( bp.body_part_id = ii.body_part_id ) " &
                                                 " JOIN play_status              ps           ON         ( ps.play_stat_id = ii.play_stat_id ) " &
                               " WHERE " &
                                                " ii.inj_inc_id = " & inj_inc_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("injury_date").ToString + "|" + dr("sport").ToString + "|" + dr("Athletic_Trainer").ToString + "|" + dr("Supervising_Provider").ToString +
                  "|" + dr("body_area").ToString + "|" + dr("body_part").ToString + "|" + dr("injury_side").ToString + "|" + dr("status").ToString + "|" + dr("play_status").ToString + "|" + dr("closed_date").ToString +
                  "|" + dr("username").ToString + "|" + dr("maintenance_flag").ToString + "|" + dr("init_eval_code").ToString + "|" + dr("athletic_related_inj_flag").ToString + "|" + dr("athletic_trainer_notes").ToString + "|" + dr("high_risk_flag").ToString
                dr.Close()
            Else
                result = "ERROR|NO_RECORD"
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    '' Added by Meenakshi on 24-Oct-2017 - To get injury incident details in claims Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetInjDet(ByVal inj_inc_id As String) As System.Collections.Generic.IList(Of InjDet)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim InjDet As New InjDet
        Dim query As String = String.Empty
        Dim InjDetList As New System.Collections.Generic.List(Of InjDet)

        If HttpContext.Current.Session("username") Is Nothing Then
            InjDet = New InjDet
            InjDet.ErrMsg = "Session Expired"
            InjDetList.Add(InjDet)
            Return InjDetList
        End If

        Try
            con.Open()
            query = " SELECT " &
                        "  vaid.severity " &
                        " , vaid.dx_code " &
                        " , vaid.injury " &
                        " ,vaid.site " &
                        " , vaid.enc_initial_def " &
                        " , vaid.enc_subsequent_def " &
                        " , vaid.sev_long_desc " &
                    " FROM  " &
                        " vw_athletic_injury_details vaid " &
                    " WHERE " &
                        " vaid.inj_inc_id= " & inj_inc_id &
                    " ORDER BY  " &
                        " vaid.inj_dtl_id DESC"

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each drInjDet As DataRow In ds.Tables(0).Rows
                InjDet = New InjDet
                InjDet.severity = drInjDet("severity").ToString
                InjDet.dx_code = drInjDet("dx_code").ToString
                InjDet.injury = drInjDet("injury").ToString
                InjDet.site = drInjDet("site").ToString
                InjDet.enc_initial_def = drInjDet("enc_initial_def").ToString
                InjDet.enc_subsequent_def = drInjDet("enc_subsequent_def").ToString
                InjDet.sev_long_desc = drInjDet("sev_long_desc").ToString
                InjDet.ErrMsg = "SUCCESS"
                InjDetList.Add(InjDet)
            Next
        Catch ex As Exception
            InjDet = New InjDet
            InjDet.ErrMsg = ex.Message.ToString
            InjDetList.Add(InjDet)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InjDetList
    End Function

    Public Class InjDet
        Private _severity As String
        Private _dx_code As String
        Private _injury As String
        Private _site As String
        Private _enc_initial_def As String
        Private _enc_subsequent_def As String
        Private _sev_long_desc As String
        Private _errMsg As String
        Public Property severity() As String
            Get
                Return Me._severity
            End Get
            Set(ByVal value As String)
                If Me._severity <> value Then
                    Me._severity = value
                End If
            End Set
        End Property

        Public Property dx_code() As String
            Get
                Return Me._dx_code
            End Get
            Set(ByVal value As String)
                If Me._dx_code <> value Then
                    Me._dx_code = value
                End If
            End Set
        End Property

        Public Property injury() As String
            Get
                Return Me._injury
            End Get
            Set(ByVal value As String)
                If Me._injury <> value Then
                    Me._injury = value
                End If
            End Set
        End Property

        Public Property site() As String
            Get
                Return Me._site
            End Get
            Set(ByVal value As String)
                If Me._site <> value Then
                    Me._site = value
                End If
            End Set
        End Property

        Public Property enc_initial_def() As String
            Get
                Return Me._enc_initial_def
            End Get
            Set(ByVal value As String)
                If Me._enc_initial_def <> value Then
                    Me._enc_initial_def = value
                End If
            End Set
        End Property

        Public Property enc_subsequent_def() As String
            Get
                Return Me._enc_subsequent_def
            End Get
            Set(ByVal value As String)
                If Me._enc_subsequent_def <> value Then
                    Me._enc_subsequent_def = value
                End If
            End Set
        End Property

        Public Property sev_long_desc() As String
            Get
                Return Me._sev_long_desc
            End Get
            Set(ByVal value As String)
                If Me._sev_long_desc <> value Then
                    Me._sev_long_desc = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    '' Added by Meenakshi on 24-Oct-2017 - To get injury Referral in claims Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetReferral(ByVal inj_inc_id As String) As System.Collections.Generic.IList(Of Referral)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Referral As New Referral
        Dim query As String = ""
        Dim ReferralList As New System.Collections.Generic.List(Of Referral)

        If HttpContext.Current.Session("username") Is Nothing Then
            Referral = New Referral
            Referral.ErrMsg = "Session Expired"
            ReferralList.Add(Referral)
            Return ReferralList
        End If

        Try
            con.Open()
            query = " SELECT " &
                                     " iri.iri_id " &
                                     " , iri.ref_date " &
                                     " , iri.ref_time " &
                                     " , iri.ref_reason " &
                                     " , adr.last_name || ', ' || adr.first_name ReferredTo " &
                                     " , TO_CHAR(TO_DATE(ref_time,'HH:MI AM'),'HH24:MI') ref_time_24h " &
                    " FROM " &
                                     " injury_referral_info iri " &
                                     " JOIN athletic_trainers at on (at.ath_trainer_id=iri.ath_trainer_id) " &
                                     " JOIN athletic_doctors  adr ON  ( adr.ath_doctor_id = iri.ath_doctor_id  ) " &
                    "  WHERE " &
                                    " inj_inc_id= " & inj_inc_id &
                    " ORDER BY " &
                                    " iri.ref_date DESC, ref_time_24h DESC "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each drRef As DataRow In ds.Tables(0).Rows
                Referral = New Referral
                Referral.iri_id = drRef("iri_id").ToString
                Referral.ref_date = Format(drRef("ref_date"), "MM-dd-yyyy").ToString
                Referral.ref_time = drRef("ref_time").ToString
                Referral.ref_reason = drRef("ref_reason").ToString
                Referral.ReferredTo = drRef("ReferredTo").ToString
                Referral.ErrMsg = "SUCCESS"
                ReferralList.Add(Referral)
            Next
        Catch ex As Exception
            Referral = New Referral
            Referral.ErrMsg = ex.Message.ToString
            ReferralList.Add(Referral)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return ReferralList
    End Function

    Public Class Referral
        Private _iri_id As String
        Private _ref_date As String
        Private _ref_time As String
        Private _ref_reason As String
        Private _ReferredTo As String
        Private _errMsg As String
        Public Property iri_id() As String
            Get
                Return Me._iri_id
            End Get
            Set(ByVal value As String)
                If Me._iri_id <> value Then
                    Me._iri_id = value
                End If
            End Set
        End Property

        Public Property ref_date() As String
            Get
                Return Me._ref_date
            End Get
            Set(ByVal value As String)
                If Me._ref_date <> value Then
                    Me._ref_date = value
                End If
            End Set
        End Property

        Public Property ref_time() As String
            Get
                Return Me._ref_time
            End Get
            Set(ByVal value As String)
                If Me._ref_time <> value Then
                    Me._ref_time = value
                End If
            End Set
        End Property

        Public Property ref_reason() As String
            Get
                Return Me._ref_reason
            End Get
            Set(ByVal value As String)
                If Me._ref_reason <> value Then
                    Me._ref_reason = value
                End If
            End Set
        End Property

        Public Property ReferredTo() As String
            Get
                Return Me._ReferredTo
            End Get
            Set(ByVal value As String)
                If Me._ReferredTo <> value Then
                    Me._ReferredTo = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetInjuryNote(ByVal inj_inc_id As String) As System.Collections.Generic.IList(Of InjuryNote)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim InjuryNote As New InjuryNote
        Dim query As String = ""
        Dim InjuryNoteList As New System.Collections.Generic.List(Of InjuryNote)

        If HttpContext.Current.Session("username") Is Nothing Then
            InjuryNote = New InjuryNote
            InjuryNote.ErrMsg = "Session Expired"
            InjuryNoteList.Add(InjuryNote)
            Return InjuryNoteList
        End If

        Try
            con.Open()
            query = " SELECT " &
                             " inj.inj_not_id " &
                             " , inj.notes_date  MedNotesDate " &
                             " , inj.notes	MedNotes " &
                             " , injnotetyp.description       description       " &
                             " , at.last_name || ', ' || at.first_name    TrainerName " &
                    "  FROM   " &
                             " injury_notes inj " &
                             " JOIN athletic_trainers    at    ON (at.ath_trainer_id=inj.ath_trainer_id) " &
                             " JOIN injury_note_types    injnotetyp  ON (injnotetyp.inj_not_typ_id=inj.inj_not_typ_id) " &
                    "  WHERE " &
                             " inj.inj_inc_id= " & inj_inc_id &
                    "  ORDER BY  " &
                             " inj.notes_date DESC, inj.inj_not_id DESC "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each drInjNote As DataRow In ds.Tables(0).Rows
                InjuryNote = New InjuryNote
                InjuryNote.MedNotesDate = Format(drInjNote("MedNotesDate"), "MM-dd-yyyy").ToString
                InjuryNote.MedNotes = drInjNote("MedNotes").ToString
                InjuryNote.description = drInjNote("description").ToString
                InjuryNote.TrainerName = drInjNote("TrainerName").ToString
                InjuryNote.ErrMsg = "SUCCESS"
                InjuryNoteList.Add(InjuryNote)
            Next
        Catch ex As Exception
            InjuryNote = New InjuryNote
            InjuryNote.ErrMsg = ex.Message.ToString
            InjuryNoteList.Add(InjuryNote)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InjuryNoteList
    End Function

    Public Class InjuryNote
        Private _MedNotesDate As String
        Private _MedNotes As String
        Private _description As String
        Private _TrainerName As String
        Private _errMsg As String

        Public Property MedNotesDate() As String
            Get
                Return Me._MedNotesDate
            End Get
            Set(ByVal value As String)
                If Me._MedNotesDate <> value Then
                    Me._MedNotesDate = value
                End If
            End Set
        End Property

        Public Property MedNotes() As String
            Get
                Return Me._MedNotes
            End Get
            Set(ByVal value As String)
                If Me._MedNotes <> value Then
                    Me._MedNotes = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property TrainerName() As String
            Get
                Return Me._TrainerName
            End Get
            Set(ByVal value As String)
                If Me._TrainerName <> value Then
                    Me._TrainerName = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    '' Added by Meenakshi on 24-Oct-2017 - To get injury Attachments in claims Entry
    <WebMethod(EnableSession:=True)>
    Public Function GetAttachments(ByVal inj_inc_id As String) As System.Collections.Generic.IList(Of Attachments)
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim Attachments As New Attachments
        Dim query As String = ""
        Dim AttachmentsList As New System.Collections.Generic.List(Of Attachments)

        If HttpContext.Current.Session("username") Is Nothing Then
            Attachments = New Attachments
            Attachments.ErrMsg = "Session Expired"
            AttachmentsList.Add(Attachments)
            Return AttachmentsList
        End If

        Try
            con.Open()
            query = " SELECT " &
                                    " a.att_id " &
                                    " , a.description " &
                                    " , a.creation_date " &
                                    " , gat.att_typ_code  type_code " &
                    " FROM " &
                                    " attachments     a " &
                                    " LEFT JOIN group_attachment_types  gat on (gat.grp_att_typ_id=a.grp_att_typ_id) " &
                    " WHERE " &
                                    " a.inj_inc_id= " & inj_inc_id &
                    " ORDER BY " &
                                    " a.att_id Desc "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each drAttach As DataRow In ds.Tables(0).Rows
                Attachments = New Attachments
                Attachments.att_id = drAttach("att_id").ToString
                Attachments.description = drAttach("description").ToString
                If drAttach("creation_date").ToString <> "" Then
                    Attachments.creation_date = Format(drAttach("creation_date"), "MM-dd-yyyy").ToString
                End If
                Attachments.type_code = drAttach("type_code").ToString
                Attachments.ErrMsg = "SUCCESS"
                AttachmentsList.Add(Attachments)
            Next
        Catch ex As Exception
            Attachments = New Attachments
            Attachments.ErrMsg = ex.Message.ToString
            AttachmentsList.Add(Attachments)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return AttachmentsList
    End Function

    Public Class Attachments
        Private _att_id As String
        Private _description As String
        Private _creation_date As String
        Private _type_code As String
        Private _errMsg As String
        Public Property att_id() As String
            Get
                Return Me._att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property creation_date() As String
            Get
                Return Me._creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property type_code() As String
            Get
                Return Me._type_code
            End Get
            Set(ByVal value As String)
                If Me._type_code <> value Then
                    Me._type_code = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    ''Getting recordCount for attachment
    <WebMethod(EnableSession:=True)>
    Public Function ManageAttachment(ByVal plnPrtID As String, ByVal clmHdrID As String, ByVal PatientPtyID As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim l_value As String
        Dim errMsg, l_att_count As OracleParameter
        Dim l_attCountValue As String
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim query As String = " DECLARE  " &
                                            " l_grp_id    NUMBER  :=  att_pkg.get_prt_grp_id(:P_PLN_PRT_ID); " &
                                           "  l_pln_id    NUMBER  :=  att_pkg.get_prt_pln_id(:P_PLN_PRT_ID); " &
                                            " l_record_count  NUMBER ; " &
                                    " BEGIN " &
                                            " IF l_grp_id IS NOT NULL OR l_pln_id IS NOT NULL OR :P_PATIENT_PTY_ID IS NOT NULL THEN " &
                                               "  /*  Attachments */ " &
                                         " l_record_count := att_pkg.get_attachment_count(p_grp_id => l_grp_id  " &
                                                                                             " , p_pln_id => l_pln_id " &
                                                                                             " , p_pty_id => :P_PATIENT_PTY_ID " &
                                                                                            "  , p_include_pty_family_flag =>'Y' " &
                                                                                            "  , p_out_cor_id => NULL " &
                                                                                            "  , p_let_id  => NULL " &
                                                                                            "  , p_rep_loc_id => NULL " &
                                                                                             " , p_clm_hdr_id => :P_CLM_HDR_ID " &
                                                                                            "  , p_try_id => NULL ) ; " &
                                                " :P_COUNT := l_record_count ;" &
                                          " END IF ; " &
                                          " :P_MESSAGE := 'SUCCESS' ; " &
                                        " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := SQLERRM ; " &
                                    " END  ; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            If plnPrtID = "" Then
                cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, 20).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, 20).Value = plnPrtID
            End If
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 20).Value = clmHdrID

            cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number, 20).Value = PatientPtyID

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            l_att_count = New OracleParameter("P_COUNT", OracleType.Char, 2000)
            l_att_count.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_att_count)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()
            l_att_count.Value = l_att_count.Value.ToString().Trim()

            l_attCountValue = String.Format("{0}|{1}", l_att_count.Value, errMsg.Value)
        Catch ex As Exception
            l_attCountValue = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_attCountValue
    End Function

    ''Getting Validate Dx for UB92 and RMI
    <WebMethod(EnableSession:=True)>
    Public Function PostDatabaseCommit(ByVal formType As String, ByVal clmHdrID As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim PostDBCommit As String
        Dim errMsg, DXCode, RMICode As OracleParameter
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim query As String = " DECLARE " &
                                        " l_dx_count NUMBER ; " &
                                        " l_eligible_line_count NUMBER ; " &
                                        " l_count NUMBER ;" &
                                    " BEGIN " &
                                        " :P_DX_UB92_MESSAGE := NULL ; " &
                                        "  /* -- :P_RMI_MESSAGE := NULL ; */ " &
                                        " IF :P_FRM_TYPE_CODE = 'UB92' AND :P_CLM_HDR_ID IS NOT NULL THEN " &
                                           " /* See the entered Dx */ " &
                                           "  SELECT COUNT(*) " &
                                             "  INTO l_dx_count " &
                                              " FROM claim_diagnosis_details " &
                                       " WHERE clm_hdr_id = :P_CLM_HDR_ID; " &
                                        " IF l_dx_count = 0 THEN " &
                                              "  /* See if all the lines are ineligible  */ " &
                                                " SELECT COUNT(*) " &
                                                 "  INTO l_eligible_line_count " &
                                                  " FROM claim_details " &
                                                 " WHERE clm_hdr_id = :P_CLM_HDR_ID " &
                                                   " AND ine_id IS NULL ; " &
                                                " /* If no DX codes, then all lines must be ineligible */ " &
                                                " IF l_dx_count = 0 AND l_eligible_line_count > 0 THEN " &
                                                    " /* Warn; no dx entered */  " &
                                                    " :P_DX_UB92_MESSAGE := 'Warning! No Diagnosis code was entered.' ; " &
                                                " END IF ;	 " &
                                            " END IF ; " &
                                        " END IF ;    " &
                                                " /* -- Determine if there are any RMIs created  " &
                                                " SELECT COUNT(*) INTO l_count " &
                                                 " FROM request_more_info_hdrs rmih " &
                                                 " WHERE clm_hdr_id = :P_CLM_HDR_ID " &
                                                  " AND NOT EXISTS( " &
                                                        " SELECT 1  " &
                                                        " FROM request_more_info_details " &
                                                        " WHERE rmi_hdr_id = rmih.rmi_hdr_id) ; " &
                                                "  -- If there are any RMIs with out details, error  " &
                                                " IF l_count > 0 THEN " &
                                                    " :P_RMI_MESSAGE := 'Warning! There are RMIs created with out any detail.  Please create atleast one detail record' ; " &
                                                " END IF ; */ " &
                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                     " EXCEPTION " &
                                             " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := SQLERRM ; " &
                                    " END;"
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_FRM_TYPE_CODE", OracleType.VarChar, 20).Value = formType
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrID

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            DXCode = New OracleParameter("P_DX_UB92_MESSAGE", OracleType.Char, 2000)
            DXCode.Direction = ParameterDirection.Output
            cmd.Parameters.Add(DXCode)

            'RMICode = New OracleParameter("P_RMI_MESSAGE", OracleType.Char, 2000)
            'RMICode.Direction = ParameterDirection.Output
            'cmd.Parameters.Add(RMICode)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()
            DXCode.Value = DXCode.Value.ToString().Trim()
            'RMICode.Value = RMICode.Value.ToString().Trim()

            If errMsg.Value = "SUCCESS" Then
                PostDBCommit = String.Format("{0}|{1}", DXCode.Value, "")
            End If
        Catch ex As Exception
            PostDBCommit = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return PostDBCommit

    End Function

    ''check claims coverages
    ''pln_prt_id removed get directlty from named routine
    <WebMethod(EnableSession:=True)>
    Public Function Othercoverage(ByVal clmHdrId As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim l_msg As String
        Dim errMsg As OracleParameter
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            '' Added Vijayalakshmi-Replaced cob_pkg.pty_has_cob to cob_pkg.clm_has_cob in Othercoverage()
            Dim Query As String = " DECLARE " &
                                     " l_pln_typ_id	NUMBER ;" &
                                    " BEGIN " &
                                     " /* Get the Plan Participant ID from Claim Hdrs */ " &
                                             " FOR rec IN  " &
                                             " ( " &
                                              " SELECT " &
                                                   " ch.another_health_plan " &
                                                   " , cd.pln_prt_id " &
                                              " FROM " &
                                                   " claim_hdrs	ch " &
                                                   " JOIN claim_details	cd	ON (cd.clm_hdr_id = ch.clm_hdr_id) " &
                                              " WHERE " &
                                                   " ch.clm_hdr_id = :P_CLM_HDR_ID " &
                                             " ) " &
                                             " LOOP " &
                                                  " /* Check if this record has a pln_prt_id */   " &
                                                  " /* another_health_plan should have been unchecked */ " &
                                                  " IF rec.pln_prt_id IS NOT NULL AND rec.another_health_plan <> 'Y' THEN " &
                                                   " /*  get plan type */    " &
                                                       " SELECT  " &
                                                            " pln_typ.pln_typ_id  " &
                                                       " INTO  " &
                                                            " l_pln_typ_id  " &
                                                       " FROM    " &
                                                            " plan_participants pp,  " &
                                                            " plans pln,  " &
                                                            " plan_types pln_typ   " &
                                                       " WHERE " &
                                                            " pp.pln_prt_id = rec.pln_prt_id " &
                                                            " AND pln.pln_id = pp.pln_id  " &
                                                            " AND pln_typ.pln_typ_id = pln.pln_typ_id ;   " &
                                                  " /* Find if this patient has other coverages */  " &
                                                   " IF cob_pkg.clm_has_cob(:P_CLM_HDR_ID) = ecs_pkg.const_true THEN  " &
                                                        " :P_MESSAGE := 'This patient has other coverage.  Please Check ''''Other Plan?'''' option in the first screen' ; " &
                                                        " RETURN ;   " &
                                                    " END IF ; " &
                                                 " END IF ; " &
                                         " END LOOP ; " &
                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                    " EXCEPTION " &
                                             " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := SQLERRM ; " &
                                    " END ; "
            con.Open()
            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            ''cmd.Parameters.Add("P_ANOTHER_HEALTH_PLAN", OracleType.VarChar, "10").Value = anotherPlan
            'If ClmPlnPrtId = "" Then
            '    cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, "30").Value = DBNull.Value
            'Else
            '    cmd.Parameters.Add("P_PLN_PRT_ID", OracleType.Number, "30").Value = ClmPlnPrtId
            'End If
            ''  cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number, "20").Value = patientPtyID
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, "20").Value = clmHdrId
            ''cmd.Parameters.Add("P_DOS_FROM", OracleType.DateTime, "10").Value = DOSFrom

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, "2000")
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()

            l_msg = String.Format("{0}", errMsg.Value)
        Catch ex As Exception
            l_msg = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_msg
    End Function

    ''validate_repriced_amount
    <WebMethod(EnableSession:=True)>
    Public Function RepricedAmount(ByVal repricedNetPtyID As String, ByVal providerPtyID As String, ByVal dosFromDate As String, ByVal clmHdrID As String) As String

        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim errMsg, providerInNetwork As OracleParameter
        Dim l_value As String
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try


            Dim query As String = " BEGIN " &
                                            " :P_VALUE:= clm_pkg.provider_in_network( " & providerPtyID & "," & repricedNetPtyID & " ," & clmHdrID & ", '" & dosFromDate & "' ) ; " &
                                                 " :P_MESSAGE := 'SUCCESS' ;" &
                                         " EXCEPTION" &
                                            " WHEN OTHERS THEN " &
                                                    " :P_MESSAGE := 'CONTACT ADMINISTRATOR - ' || SQLERRM; " &
                                  " END; "
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            providerInNetwork = New OracleParameter("P_VALUE", OracleType.Char, 2000)
            providerInNetwork.Direction = ParameterDirection.Output
            cmd.Parameters.Add(providerInNetwork)

            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()

            providerInNetwork.Value = providerInNetwork.Value.ToString().Trim()
            errMsg.Value = errMsg.Value.ToString().Trim()

            l_value = String.Format("{0}|{1}", providerInNetwork.Value, errMsg.Value)
        Catch ex As Exception
            l_value = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_value
    End Function

    ''dup_overide flag condition
    <WebMethod(EnableSession:=True)>
    Public Function OverrideDupChk(ByVal dupFlag As String) As String

        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_OverrideDupChk As String
        Dim drDupCheck As OracleDataReader
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = String.Format(" SELECT " &
                                                 "  (SELECT clm_pkg.user_can_adjudicate(USER) FROM dual)                                            usercanadj  " &
                                                 " ,(SELECT clm_pkg.get_dup_ine_id  FROM dual)                                                      dupIneId " &
                                                 " ,(SELECT clm_pkg.get_dup_ine_code FROM dual )                                                    dupIneCode " &
                                                " , (SELECT ine_comment FROM ineligible_codes WHERE ine_id = 11)                                    inelcomment " &
                                             " FROM " &
                                                 " dual ")
            con.Open()
            cmd = New OracleCommand(query, con)
            drDupCheck = cmd.ExecuteReader()
            If drDupCheck.HasRows Then
                drDupCheck.Read()
                l_OverrideDupChk = String.Format("{0}|{1}|{2}|{3}|{4}", drDupCheck("usercanadj"), drDupCheck("dupIneId"), drDupCheck("dupIneCode"), drDupCheck("inelcomment"), Session("UserName"))
            End If
        Catch ex As Exception
            l_OverrideDupChk = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_OverrideDupChk
    End Function

    ''validation for u and c
    <WebMethod(EnableSession:=True)>
    Public Function ValidateUandCAmount(ByVal clmDetID As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_UandCAmount As String
        Dim drUandCAmt As OracleDataReader
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        Try
            Dim query As String = String.Format(" SELECT " &
                                                 "  (SELECT clm_pkg.user_can_adjudicate(USER) FROM dual)                               usercanadj  " &
                                                 " ,(SELECT u_and_c_amount FROM claim_details WHERE clm_det_id= " & clmDetID & " )      UandCAmt" &
                                                " FROM " &
                                                     " dual")

            con.Open()
            cmd = New OracleCommand(query, con)
            drUandCAmt = cmd.ExecuteReader()
            If drUandCAmt.HasRows Then
                drUandCAmt.Read()
                l_UandCAmount = String.Format("{0}|{1}|{2}", drUandCAmt("usercanadj"), drUandCAmt("UandCAmt"), Session("UserName"))
            End If
        Catch ex As Exception
            l_UandCAmount = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return l_UandCAmount
    End Function

    ''GetDetailsDesc-Block
    <WebMethod(EnableSession:=True)>
    Public Function GetDetailDesc(ByVal clmDetID As String, ByVal formTypeCode As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim drDetailDesc As OracleDataReader
        Dim l_ConnStr As New ConnString
        Dim l_detailValues As String
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Try
            Dim query As String = String.Format("SELECT " &
                                                          "  ( SELECT description from place_of_services WHERE pos_id = clm_det.pos_id  )                   pos " &
                                                          ", (SELECT description FROM type_of_services WHERE tos_id = clm_det.tos_id)                       tos " &
                                                          ", (SELECT description FROM procedure_codes WHERE prc_id = clm_det.prc_id)                        procedure  " &
                                                          ", (SELECT description FROM modifiers WHERE mod_id = clm_det.mod_id )                             mod" &
                                                          ", (SELECT ine_comment FROM ineligible_codes WHERE ine_id = clm_det.ine_id)                       inel " &
                                                          ", (SELECT ine_comment FROM ineligible_codes WHERE ine_id = clm_det.manual_ine_id)                manual_inel " &
                                                          ", (SELECT ine_comment FROM ineligible_codes WHERE ine_id = clm_det.other_carrier_ine_id)         oth_car_inel" &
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
                                                        ", (SELECT  PAYER_EOB_MESSAGE FROM cigna_remark_codes WHERE remark_code = clm_det.remark_code)    remark_code" &
                                             " FROM " &
                                                        " claim_details clm_det " &
                                             " WHERE " &
                                                        " clm_det_id = {0} ", clmDetID)
            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.Parameters.Add("P_FRM_TYP_CODE", OracleType.VarChar, 30).Value = formTypeCode
            drDetailDesc = cmd.ExecuteReader()
            If drDetailDesc.HasRows Then
                drDetailDesc.Read()
                l_detailValues = String.Format("{0}|{1}|{2}|{3}|{4}|{5}|{6}|{7}|{8}|{9}|{10}|{11}|{12}|{13}|{14}|{15}", drDetailDesc("pos"), drDetailDesc("tos"), drDetailDesc("procedure"), drDetailDesc("mod"), drDetailDesc("inel"), drDetailDesc("manual_inel"), drDetailDesc("oth_car_inel"), drDetailDesc("Statement_date"), drDetailDesc("rev"), drDetailDesc("tooth"), drDetailDesc("surface"), drDetailDesc("eob_desc"), drDetailDesc("drg_code"), drDetailDesc("accident_info"), drDetailDesc("Inuty_det"), drDetailDesc("remark_code"))
            End If
        Catch ex As Exception
            l_detailValues = ex.Message.ToString
        Finally
            drDetailDesc.Close()
            cmd.Dispose()
            con.Close()
        End Try
        Return l_detailValues
    End Function

    ' ManualOverider Update
    <WebMethod(EnableSession:=True)>
    Public Function ManualOverride(ByVal clmHdrID As String, ByVal intProcessID As String, ByVal accLvlID As String, ByVal clmDetID As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_UandCAmount As String
        Dim result = "SUCCESS"
        Dim drUandCAmt As OracleDataReader
        Dim l_ConnStr As New ConnString
        Dim errMsg As OracleParameter
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))


        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If


        Try
            Dim query As String = " BEGIN " &
                                               " acm_pkg.save_man_ovr_tab(:P_CLM_HDR_ID, :P_INT_PROCESS_ID) ; " &
                                               " ROLLBACK; " &
                                                "  acm_pkg.get_man_ovr_tab(:P_CLM_HDR_ID) ; " &
                                                "  exm_pkg.validate_claim(:P_CLM_HDR_ID, :P_ACC_LVL_ID) ; " &
                                                "  exm_pkg.process_claim(:P_CLM_HDR_ID, :P_ACC_LVL_ID) ; " &
                                            " :P_MESSAGE := 'SUCCESS' ; " &
                                       " EXCEPTION " &
                                            " WHEN OTHERS THEN " &
                                             " :P_MESSAGE := SQLERRM ; " &
                                       " END ;"

            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 20).Value = clmHdrID
            cmd.Parameters.Add("P_INT_PROCESS_ID", OracleType.Number, 20).Value = intProcessID
            If accLvlID = "" Then
                cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number, 20).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number, 20).Value = accLvlID
            End If
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()

            result = errMsg.Value.ToString
            BindClaimDetailsMirror(clmDetID)
            BindDTLOverride(clmDetID)
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function UpdateManualOverride(ByVal overrideReason As String, ByVal ovrConsAmt As String, ByVal ovrAccumValue As String, ByVal ovrConsPercent As String, ByVal ovrInelAmt As String, ByVal manProcOvrId As String, ByVal inelOvrFlag As String, ByVal consOvrFlag As String, ByVal coinsOvrFlag As String, ByVal accumOvrFlag As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim result = "SUCCESS"
        Dim l_ConnStr As New ConnString
        Dim errMsg As OracleParameter
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If
        Try
            Dim updateQuery As String = " BEGIN " &
                                                    " UPDATE " &
                                                          "   manual_process_overrides " &
                                                     " SET " &
                                                          "   override_reason = :P_OVR_REASON " &
                                                          " , override_considered_amt = :P_OVR_CONS_AMT " &
                                                          " , override_coins_percentage = :P_OVR_COINS_PERCENT " &
                                                          " , override_accum_value = :P_OVR_ACCUM_VALUE " &
                                                          " , override_inel_amt = :P_OVR_INEL_AMT " &
                                                          " , inel_override_flag = :P_INEL_OVERRIDE_FLAG " &
                                                          " , cons_override_flag = :P_CONS_OVERRIDE_FLAG " &
                                                          " , coins_per_override_flag = :P_COINS_OVERRIDE_FLAG " &
                                                          " , accum_override_flag = :P_ACCUM_OVERRIDE_FLAG " &
                                                          ", manual_override_flag = 'Y' " &
                                                    " WHERE " &
                                                         "   man_proc_ovr_id = :P_MAN_PROC_OVR_ID ;" &
                                                         "   :P_MESSAGE := 'SUCCESS'; " &
                                                " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                    "  :P_MESSAGE := 'PROBLEM IN UPDATING DTL RECORD - ' || SQLERRM ; " &
                                        " END; "
            cmd = New OracleCommand(updateQuery, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_OVR_REASON", OracleType.VarChar, 200).Value = overrideReason
            If ovrConsAmt = "" Then
                cmd.Parameters.Add("P_OVR_CONS_AMT", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_CONS_AMT", OracleType.Number, 10).Value = ovrConsAmt
            End If
            If ovrConsPercent = "" Then
                cmd.Parameters.Add("P_OVR_COINS_PERCENT", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_COINS_PERCENT", OracleType.Number, 10).Value = ovrConsPercent
            End If
            If ovrAccumValue = "" Then
                cmd.Parameters.Add("P_OVR_ACCUM_VALUE", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_ACCUM_VALUE", OracleType.Number, 10).Value = ovrAccumValue
            End If
            If ovrInelAmt = "" Then
                cmd.Parameters.Add("P_OVR_INEL_AMT", OracleType.Number, 10).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_OVR_INEL_AMT", OracleType.Number, 10).Value = ovrInelAmt
            End If

            cmd.Parameters.Add("P_INEL_OVERRIDE_FLAG", OracleType.VarChar, 1).Value = inelOvrFlag
            cmd.Parameters.Add("P_CONS_OVERRIDE_FLAG", OracleType.VarChar, 1).Value = consOvrFlag
            cmd.Parameters.Add("P_COINS_OVERRIDE_FLAG", OracleType.VarChar, 1).Value = coinsOvrFlag
            cmd.Parameters.Add("P_ACCUM_OVERRIDE_FLAG", OracleType.VarChar, 1).Value = accumOvrFlag
            cmd.Parameters.Add("P_MAN_PROC_OVR_ID", OracleType.Number, 10).Value = manProcOvrId
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
            errMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()

            result = String.Format(errMsg.Value)
        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
        End Try
        Return result
    End Function

    Public Sub BindClaimDetailsMirror(ByVal clmDetID As String)
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        Dim l_dtlRecords As String
        Dim drDTLRecords As OracleDataReader

        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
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
            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.VarChar, 10).Value = clmDetID
            drDTLRecords = cmd.ExecuteReader()
            If drDTLRecords.HasRows Then
                drDTLRecords.Read()
                l_dtlRecords = String.Format("{0}|{1}|{2}|{3}|{4}|{5}", drDTLRecords("amtCharged"), drDTLRecords("copayAmt"), drDTLRecords("dedAmt"), drDTLRecords("coInsAmt"), drDTLRecords("inelAmt"), drDTLRecords("amtPaid"))
            End If
            drDTLRecords.Close()
        Catch ex As Exception

        Finally
            cmd.Dispose()
        End Try
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Function BindDTLOverride(ByVal clmDetID As String) As System.Collections.Generic.IList(Of DTLOverride)
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim ErrMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim daBenCode As New OracleDataAdapter
        Dim dtBenCode As New DataTable()
        Dim DTLOverrideList As New System.Collections.Generic.List(Of DTLOverride)
        Dim DTLOverride As New DTLOverride
        Dim query As String = ""
        Dim table As String = String.Empty

        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
            Session("connectionObjectProcess").Open()
            Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
        End If

        Try

            query = " SELECT " &
                                               "   mpr. manual_process_accum_type	        ProcType  " &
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
                                    " FROM " &
                                               " manual_process_overrides mpr " &
                                               " LEFT JOIN ineligible_codes   ic ON ( ic.ine_id = mpr.ine_id ) " &
                                   "  WHERE " &
                                               "  clm_det_id =" & clmDetID & "" &
                                   "  ORDER BY " &
                                               " mpr.processing_order "

            cmd = New OracleCommand(query, Session("connectionObjectProcess"))
            cmd.Transaction = Session("transObjectProcess")
            daBenCode.SelectCommand = cmd
            daBenCode.Fill(dtBenCode)

            For Each drSugg As DataRow In dtBenCode.Rows
                DTLOverride = New DTLOverride
                DTLOverride.ProcType = drSugg("ProcType").ToString
                DTLOverride.OVERRIDE_REASON = drSugg("OVERRIDE_REASON").ToString
                DTLOverride.ConsAmt = drSugg("ConsAmt").ToString
                DTLOverride.OVERRIDE_CONSIDERED_AMT = drSugg("OVERRIDE_CONSIDERED_AMT").ToString
                DTLOverride.Accum = drSugg("Accum").ToString
                DTLOverride.OVERRIDE_ACCUM_VALUE = drSugg("OVERRIDE_ACCUM_VALUE").ToString
                DTLOverride.Coins = drSugg("Coins").ToString
                DTLOverride.OVERRIDE_CONIS_PERCENTAGE = drSugg("OVERRIDE_CONIS_PERCENTAGE").ToString
                DTLOverride.InelAmt = drSugg("InelAmt").ToString
                DTLOverride.OVERRIDE_INEL_AMT = drSugg("OVERRIDE_INEL_AMT").ToString
                DTLOverride.Code = drSugg("Code").ToString
                DTLOverride.Accumulator = drSugg("Accumulator").ToString
                DTLOverride.AccumCap = drSugg("AccumCap").ToString
                DTLOverride.Value = drSugg("Value").ToString
                DTLOverride.manOverrideFlag = drSugg("manOverrideFlag").ToString
                DTLOverride.inelOverrideFlag = drSugg("inelOverrideFlag").ToString
                DTLOverride.consOverrideFlag = drSugg("consOverrideFlag").ToString
                DTLOverride.coinsPerOverrideFlag = drSugg("coinsPerOverrideFlag").ToString
                DTLOverride.accumOverrideFlag = drSugg("accumOverrideFlag").ToString
                DTLOverride.intProcessID = drSugg("intProcessID").ToString
                DTLOverride.manProcOvrID = drSugg("manProcOvrID").ToString
                DTLOverride.ErrMsg = "SUCCESS"
                DTLOverrideList.Add(DTLOverride)
            Next
        Catch ex As Exception
            DTLOverride = New DTLOverride
            DTLOverride.ErrMsg = ex.Message.Replace("""", "'")
            DTLOverrideList.Add(DTLOverride)
        Finally
            cmd.Dispose()
        End Try
        Return DTLOverrideList
    End Function

    Public Class DTLOverride
        Private _ProcType, _OVERRIDE_REASON, _ConsAmt, _OVERRIDE_CONSIDERED_AMT, _Accum, _OVERRIDE_ACCUM_VALUE, _Coins, _OVERRIDE_CONIS_PERCENTAGE, _InelAmt, _OVERRIDE_INEL_AMT, _Code, _Accumulator, _AccumCap, _Value, _manOverrideFlag, _inelOverrideFlag, _consOverrideFlag, _coinsPerOverrideFlag, _accumOverrideFlag, _intProcessID, _manProcOvrID, _ErrMsg As String

        Public Property ProcType() As String
            Get
                Return Me._ProcType
            End Get
            Set(ByVal value As String)
                If (Me._ProcType <> value) Then
                    Me._ProcType = value
                End If
            End Set
        End Property

        Public Property OVERRIDE_REASON() As String
            Get
                Return Me._OVERRIDE_REASON
            End Get
            Set(ByVal value As String)
                If (Me._OVERRIDE_REASON <> value) Then
                    Me._OVERRIDE_REASON = value
                End If
            End Set
        End Property

        Public Property ConsAmt() As Integer
            Get
                Return Me._ConsAmt
            End Get
            Set(ByVal value As Integer)
                If (Me._ConsAmt <> value) Then
                    Me._ConsAmt = value
                End If
            End Set
        End Property

        Public Property OVERRIDE_CONSIDERED_AMT() As Integer
            Get
                Return Me._OVERRIDE_CONSIDERED_AMT
            End Get
            Set(ByVal value As Integer)
                If (Me._OVERRIDE_CONSIDERED_AMT <> value) Then
                    Me._OVERRIDE_CONSIDERED_AMT = value
                End If
            End Set
        End Property

        Public Property Accum() As Integer
            Get
                Return Me._Accum
            End Get
            Set(ByVal value As Integer)
                If (Me._Accum <> value) Then
                    Me._Accum = value
                End If
            End Set
        End Property

        Public Property OVERRIDE_ACCUM_VALUE() As Integer
            Get
                Return Me._OVERRIDE_ACCUM_VALUE
            End Get
            Set(ByVal value As Integer)
                If (Me._OVERRIDE_ACCUM_VALUE <> value) Then
                    Me._OVERRIDE_ACCUM_VALUE = value
                End If
            End Set
        End Property

        Public Property Coins() As Integer
            Get
                Return Me._Coins
            End Get
            Set(ByVal value As Integer)
                If (Me._Coins <> value) Then
                    Me._Coins = value
                End If
            End Set
        End Property

        Public Property OVERRIDE_CONIS_PERCENTAGE() As Integer
            Get
                Return Me._OVERRIDE_CONIS_PERCENTAGE
            End Get
            Set(ByVal value As Integer)
                If (Me._OVERRIDE_CONIS_PERCENTAGE <> value) Then
                    Me._OVERRIDE_CONIS_PERCENTAGE = value
                End If
            End Set
        End Property

        Public Property InelAmt() As Integer
            Get
                Return Me._InelAmt
            End Get
            Set(ByVal value As Integer)
                If (Me._InelAmt <> value) Then
                    Me._InelAmt = value
                End If
            End Set
        End Property

        Public Property OVERRIDE_INEL_AMT() As Integer
            Get
                Return Me._OVERRIDE_INEL_AMT
            End Get
            Set(ByVal value As Integer)
                If (Me._OVERRIDE_INEL_AMT <> value) Then
                    Me._OVERRIDE_INEL_AMT = value
                End If
            End Set
        End Property

        Public Property Code() As String
            Get
                Return Me._Code
            End Get
            Set(ByVal value As String)
                If (Me._Code <> value) Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property Accumulator() As String
            Get
                Return Me._Accumulator
            End Get
            Set(ByVal value As String)
                If (Me._Accumulator <> value) Then
                    Me._Accumulator = value
                End If
            End Set
        End Property

        Public Property AccumCap() As Integer
            Get
                Return Me._AccumCap
            End Get
            Set(ByVal value As Integer)
                If (Me._AccumCap <> value) Then
                    Me._AccumCap = value
                End If
            End Set
        End Property

        Public Property Value() As String
            Get
                Return Me._Value
            End Get
            Set(ByVal value As String)
                If (Me._Value <> value) Then
                    Me._Value = value
                End If
            End Set
        End Property

        Public Property manOverrideFlag() As String
            Get
                Return Me._manOverrideFlag
            End Get
            Set(ByVal value As String)
                If (Me._manOverrideFlag <> value) Then
                    Me._manOverrideFlag = value
                End If
            End Set
        End Property

        Public Property inelOverrideFlag() As String
            Get
                Return Me._inelOverrideFlag
            End Get
            Set(ByVal value As String)
                If (Me._inelOverrideFlag <> value) Then
                    Me._inelOverrideFlag = value
                End If
            End Set
        End Property

        Public Property consOverrideFlag() As String
            Get
                Return Me._consOverrideFlag
            End Get
            Set(ByVal value As String)
                If (Me._consOverrideFlag <> value) Then
                    Me._consOverrideFlag = value
                End If
            End Set
        End Property

        Public Property coinsPerOverrideFlag() As String
            Get
                Return Me._coinsPerOverrideFlag
            End Get
            Set(ByVal value As String)
                If (Me._coinsPerOverrideFlag <> value) Then
                    Me._coinsPerOverrideFlag = value
                End If
            End Set
        End Property

        Public Property accumOverrideFlag() As String
            Get
                Return Me._accumOverrideFlag
            End Get
            Set(ByVal value As String)
                If (Me._accumOverrideFlag <> value) Then
                    Me._accumOverrideFlag = value
                End If
            End Set
        End Property

        Public Property intProcessID() As String
            Get
                Return Me._intProcessID
            End Get
            Set(ByVal value As String)
                If (Me._intProcessID <> value) Then
                    Me._intProcessID = value
                End If
            End Set
        End Property

        Public Property manProcOvrID() As String
            Get
                Return Me._manProcOvrID
            End Get
            Set(ByVal value As String)
                If (Me._manProcOvrID <> value) Then
                    Me._manProcOvrID = value
                End If
            End Set
        End Property


        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    ''Process block for backst_claim_pkg.process_claim_hdrs
    <WebMethod(EnableSession:=True)>
    Public Function ProcessClaim(ByVal clmHdrId As Integer, ByVal FormTypeCode As String, ByVal accLevelID As String) As String
        Dim errMsg, dupLinesPresent, accLvlID, rebindclaimDetails, rebindClmPartyDX, rebindClmHdrs, continueProcess As OracleParameter
        Dim cmd As New OracleCommand
        Dim l_Processvalue As String
        Dim adjClmStaID As String
        Dim l_ConnStr As New ConnString
        '' for rollback and commit -Begin transaction
        Dim con As OracleConnection
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        If Session("connectionObjectProcess").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
                Session("connectionObjectProcess").Open()
                Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
            End If

            Try
                cmd = New OracleCommand("backst_claim_pkg.process_claim_hdrs", Session("connectionObjectProcess"))
                cmd.CommandType = CommandType.StoredProcedure
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 10).Value = clmHdrId
                cmd.Parameters.Add("P_FRM_TYP_CODE", OracleType.VarChar, 40).Value = FormTypeCode

                rebindClmPartyDX = New OracleParameter("P_REBIND_PRE_EXIST_PTY_DX", OracleType.Char, 2000)
                rebindClmPartyDX.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(rebindClmPartyDX)

                rebindclaimDetails = New OracleParameter("P_REBIND_CLAIM_DETAILS", OracleType.Char, 2000)
                rebindclaimDetails.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(rebindclaimDetails)

                rebindClmHdrs = New OracleParameter("P_REBIND_CLAIM_HDRS", OracleType.Char, 2000)
                rebindClmHdrs.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(rebindClmHdrs)

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(errMsg)

                continueProcess = New OracleParameter("P_CONTINUE_PROCESS", OracleType.Char, 2000)
                continueProcess.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(continueProcess)

                dupLinesPresent = New OracleParameter("P_DUP_LINES_PRESENT", OracleType.Char, 2000)
                dupLinesPresent.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(dupLinesPresent)

                accLvlID = New OracleParameter("P_ACC_LVL_ID", OracleType.Number, 20)
                accLvlID.Direction = Data.ParameterDirection.InputOutput
                accLvlID.Value = IIf(accLevelID = "", DBNull.Value, accLevelID)
                cmd.Parameters.Add(accLvlID)
                cmd.Transaction = Session("transObjectProcess")

                cmd.ExecuteNonQuery()

                rebindClmPartyDX.Value = rebindClmPartyDX.Value.ToString().Trim()
                rebindclaimDetails.Value = rebindclaimDetails.Value.ToString().Trim()
                rebindClmHdrs.Value = rebindClmHdrs.Value.ToString().Trim()
                errMsg.Value = errMsg.Value.ToString().Trim()
                continueProcess.Value = continueProcess.Value.ToString().Trim()
                dupLinesPresent.Value = dupLinesPresent.Value.ToString().Trim()

                l_Processvalue = String.Format("{0}|{1}|{2}|{3}", dupLinesPresent.Value, accLvlID.Value, errMsg.Value, continueProcess.Value)

                If errMsg.Value <> "SUCCESS" Then
                    If errMsg.Value <> "Could not find U&C amount for some lines.  Please enter an amount.  Zero allowed" Then
                        Session("transObjectProcess").Rollback()
                        Session("connectionObjectProcess").Close()
                    End If
                End If

            Catch ex As Exception
                errMsg.Value = ex.Message.ToString
                Session("transObjectProcess").Rollback()
                Session("connectionObjectProcess").Close()

            Finally
                If errMsg.Value <> "SUCCESS" Then
                    If errMsg.Value <> "Could not find U&C amount for some lines.  Please enter an amount.  Zero allowed" Then
                        If Session("connectionObjectProcess").state = System.Data.ConnectionState.Open Then
                            Session("transObjectProcess").Rollback()
                            Session("connectionObjectProcess").Close()
                        End If
                    End If
                End If
            End Try
        End If
        Return l_Processvalue
    End Function

    ''After Calling Notes to get PreExCount block
    <WebMethod(EnableSession:=True)>
    Public Function AftNotesProcess(ByVal clmHdrId As Integer, ByVal FormTypeCode As String, ByVal dupLinesValue As String) As String
        Dim errMsg, preExCount As OracleParameter
        Dim cmd As New OracleCommand
        Dim l_PreExProcessvalue As String
        '' for rollback and commit -Begin transaction
        If Session("connectionObjectProcess").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
                Session("connectionObjectProcess").Open()
                Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
            End If
            ''Commented By Vijayalakshmi.R.S on 02-23-2017 -Original coverage alert not showing
            '' If dupLinesValue = "TRUE" Then
            Try
                Dim query As String = " BEGIN " &
                                        " :P_PRE_EX_COUNT := 0 ;" &
                                        "  IF :P_FRM_TYP_CODE IN ( 'HCFA', 'SUPER', 'UB92') THEN " &
                                                "    /*  process_pre_exist_dx */ " &
                                                    "    /*  Pre-process pre-ex conditions */ " &
                                                    "    ine_chk_pkg.pre_ex_preprocess(:P_CLM_HDR_ID); " &
                                                    "    /*  Determine if there are any possible pre-ex */ " &
                                                    "    SELECT COUNT(*) " &
                                                    "    INTO :P_PRE_EX_COUNT " &
                                                    "    FROM pre_exist_party_dx pepd " &
                                                                "  JOIN possible_pre_ex_dx_hdrs pped  ON (pped.pre_ex_id = pepd.pre_ex_id ) " &
                                                    "    WHERE pped.clm_hdr_id = :P_CLM_HDR_ID " &
                                                            "    AND pepd.pre_exist_cond_flag = 'P' ; " &
                                        "  END IF ; " &
                                        "  :P_MESSAGE := 'SUCCESS' ; " &
                                    "   EXCEPTION " &
                                        "   WHEN OTHERS THEN " &
                                            "   :P_MESSAGE := 'Problem in processing pre exits dx - ' || SQLERRM ; " &
                                    "   END ; "

                cmd = New OracleCommand(query, Session("connectionObjectProcess"))
                cmd.Transaction = Session("transObjectProcess")
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number).Value = clmHdrId
                cmd.Parameters.Add("P_FRM_TYP_CODE", OracleType.VarChar).Value = FormTypeCode

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(errMsg)

                preExCount = New OracleParameter("P_PRE_EX_COUNT", OracleType.Number, 4)
                preExCount.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(preExCount)

                cmd.ExecuteNonQuery()

                errMsg.Value = errMsg.Value.ToString().Trim()

                l_PreExProcessvalue = String.Format("{0}|{1}", errMsg.Value, preExCount.Value)

                If errMsg.Value <> "SUCCESS" Then
                    Session("transObjectProcess").Rollback()
                    Session("connectionObjectProcess").Close()
                End If

            Catch ex As Exception
                errMsg.Value = ex.Message.ToString
                Session("transObjectProcess").Rollback()
                Session("connectionObjectProcess").Close()
            Finally
                If errMsg.Value <> "SUCCESS" Then
                    If Session("connectionObjectProcess").state = System.Data.ConnectionState.Open Then
                        Session("transObjectProcess").Rollback()
                        Session("connectionObjectProcess").Close()
                    End If
                End If
            End Try
        End If
        ''End If
        Return l_PreExProcessvalue
    End Function

    ''Process Final block
    <WebMethod(EnableSession:=True)>
    Public Function processFinal(ByVal clmHdrId As Integer, ByVal FormTypeCode As String, ByVal accLevelID As String) As String
        Dim errMsg, preExCount, warnMsgBlock As OracleParameter
        Dim cmd As New OracleCommand
        Dim l_processFinalValue As String
        '' for rollback and commit -Begin transaction
        If Session("connectionObjectProcess").ToString = "System.Data.OracleClient.OracleConnection" Then
            If Session("connectionObjectProcess").state = System.Data.ConnectionState.Closed Then
                Session("connectionObjectProcess").Open()
                Session("transObjectProcess") = Session("connectionObjectProcess").BeginTransaction()
            End If
            Try

                Dim preprocessQuery As String = " DECLARE " &
                                                    " l_message      VARCHAR2(4000) ; " &
                                                " BEGIN " &
                                                    "  /* For flex claims, preprocess them for extension */ " &
                                                    " IF :P_FRM_TYP_CODE = 'FLEX' THEN " &
                                                        " exm_pkg.process_flex_ext(:P_CLM_HDR_ID, l_message) ; " &
                                                        " IF l_message IS NOT NULL THEN " &
                                                            " :P_WARN_MESSAGE := l_message ; " &
                                                        " END IF ; " &
                                                    " END IF ; " &
                                                    " /* Process Accumulators and show for authorization */ " &
                                                    " exm_pkg.process_claim(:P_CLM_HDR_ID, :P_ACC_LVL_ID ) ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                                " EXCEPTION " &
                                                    " WHEN OTHERS THEN " &
                                                        " :P_MESSAGE := 'Problem in Preprocessing and Processing Accumulators ' || SQLERRM ; " &
                                                " END;"

                cmd = New OracleCommand(preprocessQuery, Session("connectionObjectProcess"))
                cmd.Transaction = Session("transObjectProcess")
                cmd.CommandType = Data.CommandType.Text
                cmd.Parameters.Add("P_FRM_TYP_CODE", OracleType.VarChar, 20).Value = FormTypeCode
                cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.Number, 20).Value = clmHdrId
                '' check acc id
                If accLevelID = "" Then
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number, 20).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_ACC_LVL_ID", OracleType.Number, 20).Value = accLevelID
                End If

                warnMsgBlock = New OracleParameter("P_WARN_MESSAGE", OracleType.Char, 2000)
                warnMsgBlock.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(warnMsgBlock)

                errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                errMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(errMsg)

                cmd.ExecuteNonQuery()

                warnMsgBlock.Value = warnMsgBlock.Value.ToString().Trim()
                errMsg.Value = errMsg.Value.ToString().Trim()

                l_processFinalValue = String.Format("{0}|{1}", errMsg.Value, warnMsgBlock.Value)

                If errMsg.Value <> "SUCCESS" Then
                    Session("transObjectProcess").Rollback()
                    Session("connectionObjectProcess").Close()
                End If
            Catch ex As Exception
                errMsg.Value = ex.Message.ToString
                Session("transObjectProcess").Rollback()
                Session("connectionObjectProcess").Close()
            Finally
                If errMsg.Value <> "SUCCESS" Then
                    If Session("connectionObjectProcess").state = System.Data.ConnectionState.Open Then
                        Session("transObjectProcess").Rollback()
                        Session("connectionObjectProcess").Close()
                    End If
                End If
            End Try

        End If
        Return l_processFinalValue
    End Function

    'Refund Plan type combobox
    <WebMethod(EnableSession:=True)>
    Public Function GetPartPlanType(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim rcbItemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim query As String
        Dim match As String = ""
        Dim wherecond As String = ""



        wherecond = "ppv.patient_pty_id=" & context("PatientPtyID") & " AND  ppv.insured_pty_id= " & context("InsuredPtyID") &
                        " AND NOT ( " &
                        " '" & context("RefundDosFrom") & "' NOT BETWEEN ppv.effective_date AND ppv.termination_date " &
                        " AND " &
                        " '" & context("RefundDosTo") & "' NOT BETWEEN ppv.effective_date AND ppv.termination_date " &
                        " ) "

        If wherecond <> "" Then
            query = " SELECT " &
                                    "   pln_prt_id                                  pln_prt_id" &
                                    " , pln_typ_code                                pln_typ_code " &
                                    " , TO_CHAR(effective_date,'MM-DD-YYYY')        effective_date " &
                                    " , TO_CHAR(termination_date,'MM-DD-YYYY')      termination_date " &
                     " FROM " &
                                    "  part_plan_view  ppv" &
                      " WHERE " &
                                      wherecond

            Dim cmd As New OracleCommand(query, con)
            Dim daPartPlan As New OracleDataAdapter(cmd)
            Dim dtPartPlan As New DataTable()
            Try
                con.Open()
                daPartPlan.Fill(dtPartPlan)
                For Each dtRows As DataRow In dtPartPlan.Rows
                    rcbItemData = New RadComboBoxItemData()
                    rcbItemData.Text = dtRows("pln_typ_code").ToString()
                    rcbItemData.Value = dtRows("pln_prt_id").ToString()
                    rcbItemData.Attributes("effective_date") = dtRows("effective_date").ToString()
                    rcbItemData.Attributes("termination_date") = dtRows("termination_date").ToString()
                    rcbItemData.Attributes("pln_typ_code") = dtRows("pln_typ_code").ToString()
                    result.Add(rcbItemData)
                Next
                comboData.Items = result.ToArray()


            Catch ex As Exception
                rcbItemData = New RadComboBoxItemData()
                rcbItemData.Text = "Error"
                rcbItemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                rcbItemData.Value = "0"
                result.Add(rcbItemData)
                comboData.Items = result.ToArray()

            Finally
                dtPartPlan.Dispose()
                dtPartPlan.Dispose()
                con.Close()
            End Try
        End If

        Return comboData
    End Function

    ''Bind Benefit Code
    <WebMethod(EnableSession:=True)>
    Public Function GetBenefitCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("flexBenID") = "" Then
            context("flexBenID") = 0
        End If

        If context("match").ToString <> "" Then
            match = context("match").ToString.ToUpper & "%"
            query = " SELECT " &
                           "  bc.ben_id   BenID " &
                           " , bc.ben_code  BenCode " &
                           " , bc.description  BenDescription" &
                   " FROM " &
                           " benefit_codes bc " &
                    " WHERE " &
                       " (" &
                           " EXISTS " &
                                "  ( " &
                                       " SELECT  " &
                                               "  1  " &
                                       "  FROM " &
                                               "  flex_type_ben_codes  ftbc " &
                                       " WHERE " &
                                               "  ftbc.ben_id=bc.ben_id  " &
                                           " AND " &
                                                " ftbc.flx_ben_id= " & context("flexBenID") & " " &
                                           " AND  " &
                                                " '" & context("formTypeCode") & "'  ='FLEX') " &
                                           " OR " &
                                               " '" & context("formTypeCode") & "'  <> 'FLEX' " &
                       " ) " &
                                        "  AND bc.ben_code   LIKE '" & match & "' " &
                   " ORDER BY " &
                               "  bc.ben_code "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daBenCode As New OracleDataAdapter(cmd)
            Dim dtBenCode As New DataTable()
            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daBenCode.Fill(dtBenCode)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtBenCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("BenCode").ToString()
                    itemData.Value = dtRow("BenID").ToString()
                    itemData.Attributes("BenCode") = dtRow("BenCode").ToString()
                    itemData.Attributes("BenID") = dtRow("BenID").ToString()
                    itemData.Attributes("BenDescription") = dtRow("BenDescription").ToString()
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
                dtBenCode.Dispose()
                daBenCode.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''Bind Suggested Benefit Code
    <WebMethod(EnableSession:=True)>
    Public Function GetSuggestedBenCode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If
        If context("SuggCount") > 0 Then
            query = " SELECT  " &
                                      "  bc.ben_code     ben_code " &
                                      " , sbc.ben_id	    ben_id " &
                          " FROM  " &
                                      "  suggested_benefit_codes sbc  " &
                                      "  join benefit_codes bc on(sbc.ben_id=bc.ben_id)  " &
                          " WHERE  " &
                                      " sbc.clm_det_id= " & context("clmDetID") & " " &
                          " ORDER BY  " &
                                      "  bc.ben_code "
            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daSugBenCode As New OracleDataAdapter(cmd)
            Dim dtSugBenCode As New DataTable()
            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                Dim items As New Generic.List(Of ComboBoxItem)
                con.Open()
                daSugBenCode.Fill(dtSugBenCode)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dtSugBenCode.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("ben_code").ToString()
                    itemData.Value = dtRow("ben_id").ToString()
                    itemData.Attributes("ben_code") = dtRow("ben_code").ToString()
                    itemData.Attributes("ben_id") = dtRow("ben_id").ToString()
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
                dtSugBenCode.Dispose()
                daSugBenCode.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    ''Bind Rejection Codes
    <WebMethod(EnableSession:=True)>
    Public Function GetRejectionCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim match As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " &
                      "   rc.att_rej_id " &
                      " , rc.att_rej_code " &
                     "  , rc.description " &
                " FROM  " &
                     "  attachment_rejection_codes rc " &
                " ORDER BY " &
                         " rc.att_rej_code"

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daBenCode As New OracleDataAdapter(cmd)
        Dim dtBenCode As New DataTable()
        Try
            con.Open()
            daBenCode.Fill(dtBenCode)
            For Each dtRow As DataRow In dtBenCode.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("att_rej_code").ToString()
                itemData.Value = dtRow("att_rej_id").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtBenCode.Dispose()
            daBenCode.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function


    ''Added Vijayalakshmi-29-Aug-2016 for BenefitCode Radwindow
    <WebMethod(EnableSession:=True)>
    Public Function GetBenefitCodesGrid(ByVal filterExp As String, ByVal formTypeCode As String, ByVal flexBenID As String) As System.Collections.Generic.IList(Of BenefitCodes)
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim ErrMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim daBenCode As New OracleDataAdapter
        Dim dtBenCode As New DataTable()
        Dim BenList As New System.Collections.Generic.List(Of BenefitCodes)
        Dim Ben As New BenefitCodes
        Dim query As String = String.Empty
        Dim table As String = String.Empty
        Try
            If flexBenID = "" Then
                flexBenID = 0
            End If
            filterExp = "" & filterExp

            query = " SELECT " &
                            "  bc.ben_id   BenID " &
                            " , bc.ben_code  BENCODE " &
                            " , bc.description  BenDescription" &
                    " FROM " &
                            " benefit_codes bc " &
                     " WHERE " &
                        " (" &
                            " EXISTS " &
                                 "  ( " &
                                        " SELECT  " &
                                                "  1  " &
                                        "  FROM " &
                                                "  flex_type_ben_codes  ftbc " &
                                        " WHERE " &
                                                "  ftbc.ben_id=bc.ben_id  " &
                                            " AND " &
                                                 " ftbc.flx_ben_id= " & flexBenID & " " &
                                            " AND  " &
                                                 " '" & formTypeCode & "'  ='FLEX') " &
                                            " OR " &
                                                " '" & formTypeCode & "'  <> 'FLEX' " &
                        " ) " &
                                                filterExp.ToUpper() &
                    " ORDER BY " &
                                "  bc.ben_code "
            cmd = New OracleCommand(query, con)
            daBenCode.SelectCommand = cmd
            con.Open()
            daBenCode.Fill(dtBenCode)

            For Each drSugg As DataRow In dtBenCode.Rows
                Ben = New BenefitCodes
                Ben.BENCODE = drSugg("BENCODE").ToString
                Ben.BenDescription = drSugg("BenDescription").ToString
                Ben.BenID = drSugg("BenID").ToString
                Ben.ErrMsg = "SUCCESS"
                BenList.Add(Ben)
            Next
        Catch ex As Exception
            Ben = New BenefitCodes
            Ben.ErrMsg = ex.Message.Replace("""", "'")
            BenList.Add(Ben)
        Finally
            dtBenCode.Clear()
            daBenCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return BenList
    End Function

    Public Class BenefitCodes
        Private l_ben_code, l_ben_id, l_ben_description, l_errMsg As String

        Public Property BENCODE() As String
            Get
                Return Me.l_ben_code
            End Get
            Set(ByVal value As String)
                If (Me.l_ben_code <> value) Then
                    Me.l_ben_code = value
                End If
            End Set
        End Property
        Public Property BenDescription() As String
            Get
                Return Me.l_ben_description
            End Get
            Set(ByVal value As String)
                If (Me.l_ben_description <> value) Then
                    Me.l_ben_description = value
                End If
            End Set
        End Property
        Public Property BenID() As String
            Get
                Return Me.l_ben_id
            End Get
            Set(ByVal value As String)
                If (Me.l_ben_id <> value) Then
                    Me.l_ben_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return l_errMsg
            End Get
            Set(ByVal value As String)
                If Me.l_errMsg <> value Then
                    Me.l_errMsg = value
                End If
            End Set
        End Property
    End Class

    ''Added Vijayalakshmi-29-Aug-2016 for InelCode Radwindow
    <WebMethod(EnableSession:=True)>
    Public Function GetInelCodeGrid(ByVal filterExp As String) As System.Collections.Generic.IList(Of InelCodes)
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim ErrMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim daInelCode As New OracleDataAdapter
        Dim dtInelCode As New DataTable()
        Dim InelList As New System.Collections.Generic.List(Of InelCodes)
        Dim Inel As New InelCodes
        Dim query As String = String.Empty
        Dim table As String = String.Empty
        Try
            If filterExp <> "" Then
                filterExp = " AND " & filterExp
            End If

            query = " SELECT " &
                              "   ine_id            InelID" &
                              " , ine_code          InelCode" &
                              " , ine_comment       IneComment" &
                  " FROM " &
                              " ineligible_codes " &
                  " WHERE " &
                       " 1=1 " & filterExp.ToUpper() &
                  "  ORDER BY " &
                              " ine_code "
            cmd = New OracleCommand(query, con)
            daInelCode.SelectCommand = cmd
            con.Open()
            daInelCode.Fill(dtInelCode)

            For Each drSugg As DataRow In dtInelCode.Rows
                Inel = New InelCodes
                Inel.InelCode = drSugg("InelCode").ToString
                Inel.IneComment = drSugg("IneComment").ToString
                Inel.InelID = drSugg("InelID").ToString
                Inel.ErrMsg = "SUCCESS"
                InelList.Add(Inel)
            Next
        Catch ex As Exception
            Inel = New InelCodes
            Inel.ErrMsg = ex.Message.Replace("""", "'")
            InelList.Add(Inel)
        Finally
            dtInelCode.Clear()
            daInelCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return InelList
    End Function

    Public Class InelCodes
        Private l_inelCode, l_inel_id, l_ine_comment, l_errMsg As String

        Public Property InelCode() As String
            Get
                Return Me.l_inelCode
            End Get
            Set(ByVal value As String)
                If (Me.l_inelCode <> value) Then
                    Me.l_inelCode = value
                End If
            End Set
        End Property
        Public Property IneComment() As String
            Get
                Return Me.l_ine_comment
            End Get
            Set(ByVal value As String)
                If (Me.l_ine_comment <> value) Then
                    Me.l_ine_comment = value
                End If
            End Set
        End Property
        Public Property InelID() As String
            Get
                Return Me.l_inel_id
            End Get
            Set(ByVal value As String)
                If (Me.l_inel_id <> value) Then
                    Me.l_inel_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return l_errMsg
            End Get
            Set(ByVal value As String)
                If Me.l_errMsg <> value Then
                    Me.l_errMsg = value
                End If
            End Set
        End Property
    End Class

    'Added by Saranya. A on 10-Apr-2016  - To find the group and plan in copy plan abstract
    <WebMethod(EnableSession:=True)>
    Public Function CopyGetPlan(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of CopyPlan)
        Dim conCpyPlan As New OracleConnection
        conCpyPlan.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdCpyPlan As New OracleCommand
        Dim daCpyPlan As New OracleDataAdapter
        Dim dsCpyPlan As New DataSet()
        Dim CopyPlan As New System.Collections.Generic.List(Of CopyPlan)
        Dim l_CpyPlan As New CopyPlan
        Dim query As String = String.Empty
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "effective_date desc, termination_date desc,PlanNum", sortExpression)
        If filterExpression <> "" Then
            Try
                query = " SELECT * FROM ( " &
                                        " SELECT " &
                                            " q.* " &
                                            " , ROW_NUMBER() OVER (  " & sortExpression & " ) rnum " &
                                            " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " &
                                        " FROM ( " &
                                                     " SELECT " &
                                                                "  TO_CHAR(p.effective_date,'MM-DD-RRRR')    EffDate" &
                                                                " , TO_CHAR(p.termination_date,'MM-DD-RRRR') TermDate" &
                                                                " , p.effective_date " &
                                                                " , p.termination_date " &
                                                                " ,p.pln_num                                 PlanNum" &
                                                                " ,g.grp_num                                 GroupNum" &
                                                                " ,g.name                                    Name" &
                                                                " ,pt.pln_typ_code                           Code" &
                                                                " ,pci.pln_id " &
                                                                " ,p.grp_id " &
                                                                ", pci.pln_clm_info_id " &
                                                    " FROM " &
                                                                " plan_claim_info   pci " &
                                                                " JOIN plans p ON(p.pln_id= pci.pln_id) " &
                                                                " JOIN groups g	ON (g.grp_id = p.grp_id) " &
                                                                " JOIN plan_types pt ON (pt.pln_typ_id = p.pln_typ_id) " &
                                                   " ORDER BY Name,PlanNum, effective_date desc, termination_date desc " &
                                               " ) q  WHERE  1 = 1 " & filterExpression.ToUpper &
                                        " ) "

                cmdCpyPlan = New OracleCommand(query, conCpyPlan)
                daCpyPlan.SelectCommand = cmdCpyPlan
                daCpyPlan.Fill(dsCpyPlan)

                For Each drCopyPlan As DataRow In dsCpyPlan.Tables(0).Rows
                    l_CpyPlan = New CopyPlan
                    l_CpyPlan.PlnID = drCopyPlan("pln_id").ToString
                    l_CpyPlan.GrpID = drCopyPlan("grp_id").ToString
                    l_CpyPlan.PlnClmInfoId = drCopyPlan("pln_clm_info_id").ToString
                    l_CpyPlan.GroupNum = drCopyPlan("GroupNum").ToString
                    l_CpyPlan.Name = drCopyPlan("name").ToString
                    l_CpyPlan.PlanNum = drCopyPlan("PlanNum").ToString
                    If drCopyPlan("effdate").ToString <> "" Then
                        l_CpyPlan.EffDate = drCopyPlan("effdate").ToString
                    End If
                    If drCopyPlan("termdate").ToString <> "" Then
                        l_CpyPlan.TermDate = drCopyPlan("termdate").ToString
                    End If
                    l_CpyPlan.Code = drCopyPlan("Code").ToString
                    l_CpyPlan.RowCount = drCopyPlan("rows_count")
                    l_CpyPlan.ErrMsg = "SUCCESS"
                    CopyPlan.Add(l_CpyPlan)
                Next

            Catch ex As Exception
                l_CpyPlan = New CopyPlan
                l_CpyPlan.ErrMsg = ex.Message.ToString
                CopyPlan.Add(l_CpyPlan)
            Finally
                dsCpyPlan.Clear()
                daCpyPlan.Dispose()
                cmdCpyPlan.Dispose()
                conCpyPlan.Close()
            End Try
        End If
        Return CopyPlan
    End Function


    ''Added By K.Ramsekar 06-01-2016 - Bind Claim Headers (Claim Ref) in CIGNA EDI Claims NPF page.
    <WebMethod(EnableSession:=True)>
    Public Function GetClaimRef(ByVal pageIndex As String, ByVal sortExpressions As String, ByVal filterExpressions As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ClaimRef)
        Dim claimCon As New OracleConnection
        claimCon.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim claimCmd As New OracleCommand
        Dim daClaim As New OracleDataAdapter
        Dim dsClaim As New DataSet()
        Dim ClaimRefList As New System.Collections.Generic.List(Of ClaimRef)
        Dim l_claimRef As New ClaimRef
        Dim claimRefQuery As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim whereCondition As String = ""
        Dim l_sortExpressions, filterExpressionVal As String
        Dim fromRecNo, toRecNo As Integer

        For Each expression As GridFilterExpression In filterExpressionlist
            filterExpressionVal = GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next

        If sortExpressions <> "" Then
            l_sortExpressions = " ORDER BY " & sortExpressions & ""
        Else
            l_sortExpressions = " ORDER BY clm_hdr_id "
        End If

        fromRecNo = (pageIndex * 50) + 1
        toRecNo = fromRecNo + 49

        Try
            claimCon.Open()
            claimRefQuery = " SELECT * FROM " &
                                            " 	( " &
                                            " 	SELECT " &
                                            "		q.claim_ref " &
                                            "		, q.clm_hdr_id " &
                                            "		, q.patientName " &
                                            "       , q.frm_typ_code " &
                                            "		, ROW_NUMBER() OVER( " & l_sortExpressions & " ) rnum " &
                                            "		, MAX(ROWNUM) OVER (PARTITION BY 1) row_count " &
                                            "	FROM " &
                                            "		(  " &
                                            "		SELECT " &
                                            "			ch.clm_hdr_id	clm_hdr_id " &
                                            "			, ch.claim_ref	claim_ref " &
                                            "			, pty_pkg.get_pty_name(ch.patient_pty_id)  patientName " &
                                            "           , cft.frm_typ_code frm_typ_code " &
                                            "		FROM " &
                                            "			claim_hdrs 		ch " &
                                            "			JOIN claim_form_types	cft ON ( cft.frm_typ_id = ch.frm_typ_id )  " &
                                                        l_sortExpressions &
                                            "		) q " &
                                            "	WHERE " &
                                            "		 1 = 1  " &
                                                     l_filterExpression &
                                            " 	) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo


            claimCmd = New OracleCommand(claimRefQuery, claimCon)
            daClaim.SelectCommand = claimCmd
            daClaim.Fill(dsClaim)

            claimRefQuery = " SELECT COUNT(*) FROM " &
                                                   " 	( " &
                                                   " 	SELECT " &
                                                   "		q.claim_ref " &
                                                   "		, q.clm_hdr_id " &
                                                   "		, q.patientName " &
                                                   "        , q.frm_typ_code " &
                                                   "	FROM " &
                                                   "		(  " &
                                                   "		SELECT " &
                                                   "			ch.clm_hdr_id	clm_hdr_id " &
                                                   "			, ch.claim_ref	claim_ref " &
                                                   "			, pty_pkg.get_pty_name(ch.patient_pty_id)  patientName " &
                                                   "            , cft.frm_typ_code frm_typ_code " &
                                                   "		FROM " &
                                                   "			claim_hdrs 		ch " &
                                                   "			JOIN claim_form_types	cft ON ( cft.frm_typ_id = ch.frm_typ_id )  " &
                                                               l_sortExpressions &
                                                   "		) q " &
                                                   "	WHERE " &
                                                   "		 1 = 1  " &
                                                            l_filterExpression &
                                                   "   ) "

            claimCmd = New OracleCommand(claimRefQuery, claimCon)
            Dim claimCount As Integer = claimCmd.ExecuteScalar

            For Each drClaimRef As DataRow In dsClaim.Tables(0).Rows
                l_claimRef = New ClaimRef
                l_claimRef.clm_hdr_id = drClaimRef("clm_hdr_id").ToString
                l_claimRef.claim_ref = drClaimRef("claim_ref").ToString
                l_claimRef.patientName = drClaimRef("patientName").ToString
                l_claimRef.frm_typ_code = drClaimRef("frm_typ_code").ToString
                l_claimRef.RowCount = claimCount
                l_claimRef.ErrMsg = "SUCCESS"
                ClaimRefList.Add(l_claimRef)
            Next
        Catch ex As Exception
            l_claimRef = New ClaimRef
            l_claimRef.ErrMsg = "Problem in getting Claim Ref List.Please contact Administrator"
            ClaimRefList.Add(l_claimRef)
        Finally
            dsClaim.Clear()
            daClaim.Dispose()
            claimCmd.Dispose()
            claimCon.Close()
        End Try
        Return ClaimRefList
    End Function

    '' Added By K.Ramsekar 06-01-2016 - To get Organization User in Unpaid Claim Status Summary page
    <WebMethod(EnableSession:=True)>
    Public Function GetOrganizationUser(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim query As String
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim matchStr As String = ""
        Dim EnterKeyCond As String = ""

        matchStr = context("matchStr").ToString.ToUpper & "%"
        EnterKeyCond = String.Format(" AND ( username LIKE '{0}' OR first_name LIKE '{0}' OR last_name LIKE '{0}' )", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " org_usr_id " &
                             " , username " &
                             " , first_name " &
                             " , last_name " &
                    " FROM " &
                             " organization_users " &
                    " WHERE " &
                             " 1 = 1 " &
                             EnterKeyCond &
                    " ORDER BY " &
                             " username "

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))

            Dim cmd As New OracleCommand(query, con)
            Dim da As New OracleDataAdapter(cmd)
            Dim dt As New DataTable()

            Try
                Dim lt As New Generic.List(Of RadComboBoxItem)
                con.Open()
                da.Fill(dt)
                Dim i As Integer = 0
                For Each dtRow As DataRow In dt.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("username").ToString()
                    itemData.Value = dtRow("org_usr_id").ToString()
                    itemData.Attributes("org_usr_id") = dtRow("org_usr_id").ToString()
                    itemData.Attributes("first_name") = dtRow("first_name").ToString()
                    itemData.Attributes("last_name") = dtRow("last_name").ToString()
                    result.Add(itemData)
                Next
                comboData.Items = result.ToArray()
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Value = "0"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                result.Add(itemData)
                comboData.Items = result.ToArray()
            Finally
                dt.Dispose()
                da.Dispose()
                con.Close()
            End Try
        End If
        Return comboData
    End Function

    '' Added by vijayalakshmi 08-19-2016- To get RMI code in RMI details
    <WebMethod(EnableSession:=True)>
    Public Function GetRMICode(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                        "   rmic.rmi_id " &
                        " , rmic.rmi_code  " &
                        " , rmic.editable_flag " &
                        " , rmic.description " &
                " FROM  " &
                        " request_more_info_codes rmic " &
                " WHERE " &
                        " rmic.active_flag = 'Y' " &
                " ORDER BY  " &
                        " rmi_code "

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daRMICode As New OracleDataAdapter(cmd)
        Dim dtRMICode As New DataTable()
        Try
            con.Open()
            daRMICode.Fill(dtRMICode)

            For Each dtRow As DataRow In dtRMICode.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("rmi_code").ToString()
                itemData.Value = dtRow("rmi_id").ToString()
                itemData.Attributes("editable_flag") = dtRow("editable_flag").ToString()
                itemData.Attributes("description") = dtRow("description").ToString()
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
            dtRMICode.Dispose()
            daRMICode.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    ''Added by Malathy 08-22-2016 - To Perform Insert, Update, Delete Operation
    <WebMethod(EnableSession:=True)>
    Public Function ManageRMIDet(ByVal Rmi_Dtl_id As String, ByVal Rmi_seq As String, ByVal Examiner_comments As String, ByVal Rmi_Id As String, ByVal Rmi_hdr_id As String, ByVal rmi_desc As String, ByVal mode As String) As String
        Dim con As OracleConnection
        Dim cmd As OracleCommand
        Dim l_ConnStr As New ConnString
        con = New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim RmiDtlID, errMsg As New OracleParameter
        Dim result = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            cmd = New OracleCommand("Backst_claim_pkg.mng_clm_rmi_details", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            RmiDtlID = New OracleParameter("P_RMI_DTL_ID", OracleType.Number, 10)
            RmiDtlID.Direction = ParameterDirection.InputOutput
            If Rmi_Dtl_id = "" Then
                RmiDtlID.Value = DBNull.Value
            Else
                RmiDtlID.Value = Rmi_Dtl_id
            End If
            cmd.Parameters.Add(RmiDtlID)
            cmd.Parameters.Add("P_RMI_SEQUENCE", OracleType.VarChar, 3).Value = IIf(Rmi_seq <> "", Rmi_seq, DBNull.Value)
            cmd.Parameters.Add("P_EXAMINER_COMMENT", OracleType.VarChar, 4000).Value = IIf(Examiner_comments <> "", Examiner_comments, DBNull.Value)
            cmd.Parameters.Add("P_RMI_ID", OracleType.VarChar, 10).Value = Rmi_Id
            cmd.Parameters.Add("P_RMI_HDR_ID", OracleType.VarChar, 10).Value = Rmi_hdr_id
            cmd.Parameters.Add("P_RMI_DESCRIPTION", OracleType.VarChar, 4000).Value = IIf(rmi_desc <> "", rmi_desc, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 45).Value = mode
            errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errMsg)

            cmd.ExecuteNonQuery()

            errMsg.Value = errMsg.Value.ToString().Trim()

            If errMsg.Value.ToString <> "SUCCESS" Then
                result = errMsg.Value.ToString
            Else
                result = result + "|" + RmiDtlID.Value.ToString
            End If
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    ' Added by M.Ushanandhini on (12-09-2016) for ClaimsQuery to generate the report
    <WebMethod(EnableSession:=True)>
    Public Function GetprtbatID(ByVal chkRegId As String) As String
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retmsg As String
        Dim pErrMsg, p_prt_bat_id As New OracleParameter
        Try
            Dim sQuery As String = " BEGIN " &
                                        " SELECT cla_prt_bat_seq.nextval INTO :P_PRT_BAT_ID FROM dual ; " &
                                        "  INSERT INTO check_batch_print(prt_bat_id, chk_reg_id) VALUES(:P_PRT_BAT_ID, :P_CHK_REG_ID);  " &
                                        "  :P_MESSAGE := 'SUCCESS' ;  " &
                                    " EXCEPTION " &
                                        " WHEN OTHERS THEN " &
                                            " :P_MESSAGE := 'Contact Administrator : ' || SQLERRM ;" &
                                             " ROLLBACK ; " &
                                    " END ; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CHK_REG_ID", OracleType.VarChar, 20).Value = chkRegId

            pErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            pErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(pErrMsg)

            p_prt_bat_id = New OracleParameter("P_PRT_BAT_ID", OracleType.Char, 1200)
            p_prt_bat_id.Direction = ParameterDirection.Output
            cmd.Parameters.Add(p_prt_bat_id)

            cmd.ExecuteNonQuery()
            con.Close()

            pErrMsg.Value = pErrMsg.Value.ToString().Trim()
            p_prt_bat_id.Value = p_prt_bat_id.Value.ToString().Trim()

            If pErrMsg.Value.ToString <> "SUCCESS" Then
                retmsg = "ERROR|" + pErrMsg.Value.ToString.Replace("""", "'")
            Else
                retmsg = "SUCCESS|" + p_prt_bat_id.Value
            End If

        Catch ex As Exception
            retmsg = "ERROR|" + ex.Message.Replace("""", "'")

        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return retmsg
    End Function

    ''Added by Vijayalakshmi.R.S-UB92 Edi Lines
    <WebMethod(EnableSession:=True)>
    Public Function GetEDILines(ByVal clmHdrID As String) As System.Collections.Generic.IList(Of EdiLines)
        Dim conEdiLines As New OracleConnection
        conEdiLines.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdEdiLines As New OracleCommand
        Dim daEdiLines As New OracleDataAdapter
        Dim dsEdiLines As New DataSet()
        Dim EdiLines As New EdiLines

        Dim query As String = String.Empty
        Dim EdiLinesList As New System.Collections.Generic.List(Of EdiLines)

        Try
            conEdiLines.Open()

            query = " SELECT " &
                                    "   uei.svc_line " &
                                    " , NVL2(uei.dos, TO_CHAR(TO_DATE(uei.dos ,'RRRRMMDD'),'MM-DD-RRRR'), NULL) dos " &
                                    " , uei.line_chg_amt " &
                                    " , uei.repriced_amt " &
                                    " , uei.svc_line_rev_cd     revCode" &
                                    " , backst_claim_pkg.get_rev_desc_for_cod(uei.svc_line_rev_cd)  description " &
                    " FROM " &
                                    " edi_histories             eh " &
                                    " JOIN edi_wrapper          ew      ON ( eh.edi_id = ew.edi_id ) " &
                                    " JOIN edi_wrapper          ew_dtl  ON ( ew.ctrl_num = ew_dtl.ctrl_num ) " &
                                    " JOIN ub92_edi_inbound     uei     ON ( ew_dtl.edi_id = uei.edi_id ) " &
                    " WHERE " &
                                    " eh.clm_hdr_id = " & clmHdrID & "" &
                    " ORDER BY " &
                                    " TO_NUMBER(uei.svc_line) "

            cmdEdiLines = New OracleCommand(query, conEdiLines)
            daEdiLines.SelectCommand = cmdEdiLines
            daEdiLines.Fill(dsEdiLines)
            For Each drGrpInsured As DataRow In dsEdiLines.Tables(0).Rows
                EdiLines = New EdiLines
                EdiLines.svc_line = drGrpInsured("svc_line").ToString
                EdiLines.dos = drGrpInsured("dos").ToString
                EdiLines.line_chg_amt = drGrpInsured("line_chg_amt").ToString
                EdiLines.repriced_amt = drGrpInsured("repriced_amt").ToString
                EdiLines.revCode = drGrpInsured("revCode").ToString
                EdiLines.description = drGrpInsured("description").ToString

                EdiLines.ErrMsg = "SUCCESS"
                EdiLinesList.Add(EdiLines)
            Next
        Catch ex As Exception
            EdiLines = New EdiLines
            EdiLines.ErrMsg = ex.Message.ToString
            EdiLinesList.Add(EdiLines)
        Finally
            dsEdiLines.Clear()
            daEdiLines.Dispose()
            cmdEdiLines.Dispose()
            conEdiLines.Close()
        End Try
        Return EdiLinesList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetRevCodeGrid(ByVal filterExp As String) As System.Collections.Generic.IList(Of RevCodes)
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
        Dim ErrMsg As New OracleParameter
        Dim cmd As New OracleCommand
        Dim daRevCode As New OracleDataAdapter
        Dim dtRevCode As New DataTable()
        Dim RevCodesList As New System.Collections.Generic.List(Of RevCodes)
        Dim RevCodes As New RevCodes
        Dim query As String = String.Empty
        Dim table As String = String.Empty
        Try
            If filterExp <> "" Then
                filterExp = " AND " & filterExp
            End If

            query = " SELECT  " &
                           "     rc.rev_cod_id " &
                           "  ,  rc.rev_code        revCode" &
                           "  ,  rc.description  " &
                 " FROM  " &
                           "    revenue_codes rc  " &
                  " WHERE " &
                       " 1=1 " & filterExp.ToUpper() &
                  "  ORDER BY " &
                              " rc.rev_code "
            cmd = New OracleCommand(query, con)
            daRevCode.SelectCommand = cmd
            con.Open()
            daRevCode.Fill(dtRevCode)

            For Each drSugg As DataRow In dtRevCode.Rows
                RevCodes = New RevCodes
                RevCodes.revCode = drSugg("revCode").ToString
                RevCodes.description = drSugg("description").ToString
                RevCodes.rev_cod_id = drSugg("rev_cod_id").ToString
                RevCodes.ErrMsg = "SUCCESS"
                RevCodesList.Add(RevCodes)
            Next
        Catch ex As Exception
            RevCodes = New RevCodes
            RevCodes.ErrMsg = ex.Message.Replace("""", "'")
            RevCodesList.Add(RevCodes)
        Finally
            dtRevCode.Clear()
            daRevCode.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RevCodesList
    End Function

    Public Class RevCodes
        Private _description, _rev_cod_id, _revCode, _ErrMsg As String

        Public Property revCode() As String
            Get
                Return Me._revCode
            End Get
            Set(ByVal value As String)
                If (Me._revCode <> value) Then
                    Me._revCode = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If (Me._description <> value) Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property rev_cod_id() As String
            Get
                Return Me._rev_cod_id
            End Get
            Set(ByVal value As String)
                If (Me._rev_cod_id <> value) Then
                    Me._rev_cod_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class EdiLines
        Private _svc_line As String
        Private _dos As String
        Private _description As String
        Private _line_chg_amt As String
        Private _repriced_amt As String
        Private _revCode As String
        Private _errMsg As String

        Public Property svc_line() As String
            Get
                Return Me._svc_line
            End Get
            Set(ByVal value As String)
                If Me._svc_line <> value Then
                    Me._svc_line = value
                End If
            End Set
        End Property

        Public Property dos() As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property

        Public Property line_chg_amt() As String
            Get
                Return Me._line_chg_amt
            End Get
            Set(ByVal value As String)
                If Me._line_chg_amt <> value Then
                    Me._line_chg_amt = value
                End If
            End Set
        End Property

        Public Property repriced_amt() As String
            Get
                Return Me._repriced_amt
            End Get
            Set(ByVal value As String)
                If Me._repriced_amt <> value Then
                    Me._repriced_amt = value
                End If
            End Set
        End Property

        Public Property revCode() As String
            Get
                Return Me._revCode
            End Get
            Set(ByVal value As String)
                If Me._revCode <> value Then
                    Me._revCode = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class CopyPlan
        Private _GroupNum As String
        Private _Name As String
        Private _PlanNum As String
        Private _Description As String
        Private _EffDate As String
        Private _TermDate As String
        Private _Status As String
        Private _Code As String
        Private _NewEffDate As String
        Private _NewTermDate As String
        Private _plnID As String
        Private _grpID As String
        Private _RowCount As Integer
        Private _pln_fnd_typ_code As String
        Private _PlnClmInfoId As String
        Private _SecInsFlag As String
        Private _errMsg As String

        Public Property GroupNum() As String
            Get
                Return Me._GroupNum
            End Get
            Set(ByVal value As String)
                If Me._GroupNum <> value Then
                    Me._GroupNum = value
                End If
            End Set
        End Property
        Public Property Name() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property PlanNum() As String
            Get
                Return Me._PlanNum
            End Get
            Set(ByVal value As String)
                If Me._PlanNum <> value Then
                    Me._PlanNum = value
                End If
            End Set
        End Property
        Public Property Description() As String
            Get
                Return Me._Description
            End Get
            Set(ByVal value As String)
                If Me._Description <> value Then
                    Me._Description = value
                End If
            End Set
        End Property
        Public Property EffDate() As String
            Get
                Return Me._EffDate
            End Get
            Set(ByVal value As String)
                If Me._EffDate <> value Then
                    Me._EffDate = value
                End If
            End Set
        End Property
        Public Property TermDate() As String
            Get
                Return Me._TermDate
            End Get
            Set(ByVal value As String)
                If Me._TermDate <> value Then
                    Me._TermDate = value
                End If
            End Set
        End Property
        Public Property Status() As String
            Get
                Return Me._Status
            End Get
            Set(ByVal value As String)
                If Me._Status <> value Then
                    Me._Status = value
                End If
            End Set
        End Property
        Public Property Code() As String
            Get
                Return Me._Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property
        Public Property NewEffDate() As String
            Get
                Return Me._NewEffDate
            End Get
            Set(ByVal value As String)
                If Me._NewEffDate <> value Then
                    Me._NewEffDate = value
                End If
            End Set
        End Property
        Public Property NewTermDate() As String
            Get
                Return Me._NewTermDate
            End Get
            Set(ByVal value As String)
                If Me._NewTermDate <> value Then
                    Me._NewTermDate = value
                End If
            End Set
        End Property
        Public Property PlnID() As String
            Get
                Return Me._plnID
            End Get
            Set(ByVal value As String)
                If Me._plnID <> value Then
                    Me._plnID = value
                End If
            End Set
        End Property
        Public Property GrpID() As String
            Get
                Return Me._grpID
            End Get
            Set(ByVal value As String)
                If Me._grpID <> value Then
                    Me._grpID = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property pln_fnd_typ_code() As String
            Get
                Return Me._pln_fnd_typ_code
            End Get
            Set(ByVal value As String)
                If (Me._pln_fnd_typ_code <> value) Then
                    Me._pln_fnd_typ_code = value
                End If
            End Set
        End Property
        Public Property PlnClmInfoId() As String
            Get
                Return Me._PlnClmInfoId
            End Get
            Set(ByVal value As String)
                If (Me._PlnClmInfoId <> value) Then
                    Me._PlnClmInfoId = value
                End If
            End Set
        End Property
        Public Property SecInsFlag() As String
            Get
                Return Me._SecInsFlag
            End Get
            Set(ByVal value As String)
                If Me._SecInsFlag <> value Then
                    Me._SecInsFlag = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class ClaimDUP
        Private l_clmHdrID, l_insuredPtyID, l_provider, l_dosFrom, l_dosTo, l_amtCharged, l_amtPaid, l_repricedAmt, l_copay, l_deductable, l_conInsAmt, l_enteredPrcCode, l_enteredRevCode, l_enteredSurCode, l_enteredModCode, l_enteredPosCode, l_enteredTosCode, l_enteredTohCode, l_claimNum, l_units, l_completeFlag, l_RecevDate, l_providerPtyId, l_status, l_beneCode, l_inelCode, l_ptyID, l_fidSSN, l_accLevelCode, _errorMsg As String
        Public Property ClmHdrID() As String
            Get
                Return Me.l_clmHdrID
            End Get
            Set(ByVal value As String)
                If (Me.l_clmHdrID <> value) Then
                    Me.l_clmHdrID = value
                End If
            End Set
        End Property

        Public Property ProvName() As String
            Get
                Return Me.l_provider
            End Get
            Set(ByVal value As String)
                If (Me.l_provider <> value) Then
                    Me.l_provider = value
                End If
            End Set
        End Property
        Public Property InsuredPtyID() As String
            Get
                Return Me.l_insuredPtyID
            End Get
            Set(ByVal value As String)
                If (Me.l_insuredPtyID <> value) Then
                    Me.l_insuredPtyID = value
                End If
            End Set
        End Property

        Public Property DosFrom() As String
            Get
                Return Me.l_dosFrom
            End Get
            Set(ByVal value As String)
                If (Me.l_dosFrom <> value) Then
                    Me.l_dosFrom = value
                End If
            End Set
        End Property
        Public Property DosTo() As String
            Get
                Return Me.l_dosTo
            End Get
            Set(ByVal value As String)
                If (Me.l_dosTo <> value) Then
                    Me.l_dosTo = value
                End If
            End Set
        End Property
        Public Property AmtCharged() As String
            Get
                Return Me.l_amtCharged
            End Get
            Set(ByVal value As String)
                If (Me.l_amtCharged <> value) Then
                    Me.l_amtCharged = value
                End If
            End Set
        End Property
        Public Property AmtPaid() As String
            Get
                Return Me.l_amtPaid
            End Get
            Set(ByVal value As String)
                If (Me.l_amtPaid <> value) Then
                    Me.l_amtPaid = value
                End If
            End Set
        End Property
        Public Property RepricedAmt() As String
            Get
                Return Me.l_repricedAmt
            End Get
            Set(ByVal value As String)
                If (Me.l_repricedAmt <> value) Then
                    Me.l_repricedAmt = value
                End If
            End Set
        End Property
        Public Property Copay() As String
            Get
                Return Me.l_copay
            End Get
            Set(ByVal value As String)
                If (Me.l_copay <> value) Then
                    Me.l_copay = value
                End If
            End Set
        End Property
        Public Property CoInsAmt() As String
            Get
                Return Me.l_conInsAmt
            End Get
            Set(ByVal value As String)
                If (Me.l_conInsAmt <> value) Then
                    Me.l_conInsAmt = value
                End If
            End Set
        End Property
        Public Property Deductable() As String
            Get
                Return Me.l_deductable
            End Get
            Set(ByVal value As String)
                If (Me.l_deductable <> value) Then
                    Me.l_deductable = value
                End If
            End Set
        End Property
        Public Property EnteredPrcCode() As String
            Get
                Return Me.l_enteredPrcCode
            End Get
            Set(ByVal value As String)
                If (Me.l_enteredPrcCode <> value) Then
                    Me.l_enteredPrcCode = value
                End If
            End Set
        End Property
        Public Property EnteredModCode() As String
            Get
                Return Me.l_enteredModCode
            End Get
            Set(ByVal value As String)
                If (Me.l_enteredModCode <> value) Then
                    Me.l_enteredModCode = value
                End If
            End Set
        End Property
        Public Property EnteredRevCode() As String
            Get
                Return Me.l_enteredRevCode
            End Get
            Set(ByVal value As String)
                If (Me.l_enteredRevCode <> value) Then
                    Me.l_enteredRevCode = value
                End If
            End Set
        End Property
        Public Property EnteredTohCode() As String
            Get
                Return Me.l_enteredTohCode
            End Get
            Set(ByVal value As String)
                If (Me.l_enteredTohCode <> value) Then
                    Me.l_enteredTohCode = value
                End If
            End Set
        End Property
        Public Property EnteredSurCode() As String
            Get
                Return Me.l_enteredSurCode
            End Get
            Set(ByVal value As String)
                If (Me.l_enteredSurCode <> value) Then
                    Me.l_enteredSurCode = value
                End If
            End Set
        End Property

        Public Property EnteredPosCode() As String
            Get
                Return Me.l_enteredPosCode
            End Get
            Set(ByVal value As String)
                If (Me.l_enteredPosCode <> value) Then
                    Me.l_enteredPosCode = value
                End If
            End Set
        End Property

        Public Property EnteredTosCode() As String
            Get
                Return Me.l_enteredTosCode
            End Get
            Set(ByVal value As String)
                If (Me.l_enteredTosCode <> value) Then
                    Me.l_enteredTosCode = value
                End If
            End Set
        End Property
        Public Property ClaimNum() As String
            Get
                Return Me.l_claimNum
            End Get
            Set(ByVal value As String)
                If (Me.l_claimNum <> value) Then
                    Me.l_claimNum = value
                End If
            End Set
        End Property
        Public Property CompleteFlag() As String
            Get
                Return Me.l_completeFlag
            End Get
            Set(ByVal value As String)
                If (Me.l_completeFlag <> value) Then
                    Me.l_completeFlag = value
                End If
            End Set
        End Property
        Public Property ReceivedDate() As String
            Get
                Return Me.l_RecevDate
            End Get
            Set(ByVal value As String)
                If (Me.l_RecevDate <> value) Then
                    Me.l_RecevDate = value
                End If
            End Set
        End Property
        Public Property ProviderPtyId() As String
            Get
                Return Me.l_providerPtyId
            End Get
            Set(ByVal value As String)
                If (Me.l_providerPtyId <> value) Then
                    Me.l_providerPtyId = value
                End If
            End Set
        End Property
        Public Property Status() As String
            Get
                Return Me.l_status
            End Get
            Set(ByVal value As String)
                If (Me.l_status <> value) Then
                    Me.l_status = value
                End If
            End Set
        End Property
        Public Property Units() As String
            Get
                Return Me.l_units
            End Get
            Set(ByVal value As String)
                If (Me.l_units <> value) Then
                    Me.l_units = value
                End If
            End Set
        End Property
        Public Property BenefitCode() As String
            Get
                Return Me.l_beneCode
            End Get
            Set(ByVal value As String)
                If (Me.l_beneCode <> value) Then
                    Me.l_beneCode = value
                End If
            End Set
        End Property
        Public Property InelCode() As String
            Get
                Return Me.l_inelCode
            End Get
            Set(ByVal value As String)
                If (Me.l_inelCode <> value) Then
                    Me.l_inelCode = value
                End If
            End Set
        End Property
        Public Property PtyID() As String
            Get
                Return Me.l_ptyID
            End Get
            Set(ByVal value As String)
                If (Me.l_ptyID <> value) Then
                    Me.l_ptyID = value
                End If
            End Set
        End Property
        Public Property FidSSN() As String
            Get
                Return Me.l_fidSSN
            End Get
            Set(ByVal value As String)
                If (Me.l_fidSSN <> value) Then
                    Me.l_fidSSN = value
                End If
            End Set
        End Property
        Public Property AccLevelCode() As String
            Get
                Return Me.l_accLevelCode
            End Get
            Set(ByVal value As String)
                If (Me.l_accLevelCode <> value) Then
                    Me.l_accLevelCode = value
                End If
            End Set
        End Property

        Public Property ErrorMsg As String
            Get
                Return _errorMsg
            End Get
            Set(ByVal value As String)
                If Me._errorMsg <> value Then
                    Me._errorMsg = value
                End If
            End Set
        End Property

    End Class
    ''''Added Vijayalakshmi-End

    Public Class ClaimHdrs
        Private _ClmHdrId As String
        Private _orig_clm_hdr_id As String
        Private _InsPtyId As String
        Private _FrmTypId As String
        Private _PatientPtyId As String
        Private _GrpId As String
        Private _provider_pty_id As String
        Private _PatientSSN As String
        Private _PatientMemberId As String
        Private _PatientFirstName As String
        Private _PatientLastName As String
        Private _gender As String
        Private _marital_status As String
        Private _birth_date As String
        Private _ProviderLastName As String
        Private _DosFrom As String
        Private _DosTo As String
        Private _TotalCharge As String
        Private _ClaimRef As String
        Private _ProviderFirstName As String
        Private _StatusCode As String
        Private _ComFlag As String
        Private _PlnTypCode As String
        Private _ProviderSSN As String
        Private _ReceivedDate As String
        Private _RepricedDate As String
        Private _GrpNum As String
        Private _AccLvl As String
        Private _orig_claim_ref As String
        Private _adj_claim_ref As String
        Private _reprClmRef As String
        Private _reprClmCount As String
        Private _repr_claim_ref As String
        Private _flex_claim_ref As String
        Private _InsuredSSN As String
        Private _InsuredMemberId As String
        Private _InsuredLastName As String
        Private _InsuredFirstName As String
        Private _FrmTypCode As String
        Private _RefundClm As String
        Private _refundFor As String
        Private _SuspendClaim As String
        Private _ediRef As String
        Private _EdiSource As String
        Private _EdiNwFlag As String
        Private _PtyNum As String
        Private _color As String
        Private _Count As String
        Private _ProMethod As String
        Private _EOBRecCount As String
        Private _FlexRecCount As String
        Private _RowCount As Integer
        Private _errMsg As String
        Public Property ClmHdrId() As String
            Get
                Return Me._ClmHdrId
            End Get
            Set(ByVal value As String)
                If Me._ClmHdrId <> value Then
                    Me._ClmHdrId = value
                End If
            End Set
        End Property
        Public Property orig_clm_hdr_id() As String
            Get
                Return Me._orig_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._orig_clm_hdr_id <> value Then
                    Me._orig_clm_hdr_id = value
                End If
            End Set
        End Property
        Public Property InsPtyId() As String
            Get
                Return Me._InsPtyId
            End Get
            Set(ByVal value As String)
                If Me._InsPtyId <> value Then
                    Me._InsPtyId = value
                End If
            End Set
        End Property
        Public Property FrmTypId() As String
            Get
                Return Me._FrmTypId
            End Get
            Set(ByVal value As String)
                If Me._FrmTypId <> value Then
                    Me._FrmTypId = value
                End If
            End Set
        End Property
        Public Property PatientPtyId() As String
            Get
                Return Me._PatientPtyId
            End Get
            Set(ByVal value As String)
                If Me._PatientPtyId <> value Then
                    Me._PatientPtyId = value
                End If
            End Set
        End Property
        Public Property GrpId() As String
            Get
                Return Me._GrpId
            End Get
            Set(ByVal value As String)
                If Me._GrpId <> value Then
                    Me._GrpId = value
                End If
            End Set
        End Property
        Public Property provider_pty_id() As String
            Get
                Return Me._provider_pty_id
            End Get
            Set(ByVal value As String)
                If Me._provider_pty_id <> value Then
                    Me._provider_pty_id = value
                End If
            End Set
        End Property
        Public Property PatientSSN() As String
            Get
                Return Me._PatientSSN
            End Get
            Set(ByVal value As String)
                If Me._PatientSSN <> value Then
                    Me._PatientSSN = value
                End If
            End Set
        End Property
        Public Property PatientMemberId() As String
            Get
                Return Me._PatientMemberId
            End Get
            Set(ByVal value As String)
                If Me._PatientMemberId <> value Then
                    Me._PatientMemberId = value
                End If
            End Set
        End Property

        Public Property PatientFirstName() As String
            Get
                Return Me._PatientFirstName
            End Get
            Set(ByVal value As String)
                If Me._PatientFirstName <> value Then
                    Me._PatientFirstName = value
                End If
            End Set
        End Property
        Public Property PatientLastName() As String
            Get
                Return Me._PatientLastName
            End Get
            Set(ByVal value As String)
                If Me._PatientLastName <> value Then
                    Me._PatientLastName = value
                End If
            End Set
        End Property
        Public Property gender() As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property
        Public Property marital_status() As String
            Get
                Return Me._marital_status
            End Get
            Set(ByVal value As String)
                If Me._marital_status <> value Then
                    Me._marital_status = value
                End If
            End Set
        End Property
        Public Property birth_date() As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property
        Public Property ProviderLastName() As String
            Get
                Return Me._ProviderLastName
            End Get
            Set(ByVal value As String)
                If Me._ProviderLastName <> value Then
                    Me._ProviderLastName = value
                End If
            End Set
        End Property
        Public Property DosFrom() As String
            Get
                Return Me._DosFrom
            End Get
            Set(ByVal value As String)
                If Me._DosFrom <> value Then
                    Me._DosFrom = value
                End If
            End Set
        End Property
        Public Property DosTo() As String
            Get
                Return Me._DosTo
            End Get
            Set(ByVal value As String)
                If Me._DosTo <> value Then
                    Me._DosTo = value
                End If
            End Set
        End Property
        Public Property TotalCharge() As String
            Get
                Return Me._TotalCharge
            End Get
            Set(ByVal value As String)
                If Me._TotalCharge <> value Then
                    Me._TotalCharge = value
                End If
            End Set
        End Property
        Public Property ClaimRef() As String
            Get
                Return Me._ClaimRef
            End Get
            Set(ByVal value As String)
                If Me._ClaimRef <> value Then
                    Me._ClaimRef = value
                End If
            End Set
        End Property
        Public Property ProviderFirstName() As String
            Get
                Return Me._ProviderFirstName
            End Get
            Set(ByVal value As String)
                If Me._ProviderFirstName <> value Then
                    Me._ProviderFirstName = value
                End If
            End Set
        End Property
        Public Property StatusCode() As String
            Get
                Return Me._StatusCode
            End Get
            Set(ByVal value As String)
                If Me._StatusCode <> value Then
                    Me._StatusCode = value
                End If
            End Set
        End Property
        Public Property ComFlag() As String
            Get
                Return Me._ComFlag
            End Get
            Set(ByVal value As String)
                If Me._ComFlag <> value Then
                    Me._ComFlag = value
                End If
            End Set
        End Property
        Public Property PlnTypCode() As String
            Get
                Return Me._PlnTypCode
            End Get
            Set(ByVal value As String)
                If Me._PlnTypCode <> value Then
                    Me._PlnTypCode = value
                End If
            End Set
        End Property
        Public Property ProviderSSN() As String
            Get
                Return Me._ProviderSSN
            End Get
            Set(ByVal value As String)
                If Me._ProviderSSN <> value Then
                    Me._ProviderSSN = value
                End If
            End Set
        End Property
        Public Property ReceivedDate() As String
            Get
                Return Me._ReceivedDate
            End Get
            Set(ByVal value As String)
                If Me._ReceivedDate <> value Then
                    Me._ReceivedDate = value
                End If
            End Set
        End Property
        Public Property RepricedDate() As String
            Get
                Return Me._RepricedDate
            End Get
            Set(ByVal value As String)
                If Me._RepricedDate <> value Then
                    Me._RepricedDate = value
                End If
            End Set
        End Property
        Public Property GrpNum() As String
            Get
                Return Me._GrpNum
            End Get
            Set(ByVal value As String)
                If Me._GrpNum <> value Then
                    Me._GrpNum = value
                End If
            End Set
        End Property
        Public Property AccLvl() As String
            Get
                Return Me._AccLvl
            End Get
            Set(ByVal value As String)
                If Me._AccLvl <> value Then
                    Me._AccLvl = value
                End If
            End Set
        End Property
        Public Property orig_claim_ref() As String
            Get
                Return Me._orig_claim_ref
            End Get
            Set(ByVal value As String)
                If Me._orig_claim_ref <> value Then
                    Me._orig_claim_ref = value
                End If
            End Set
        End Property
        Public Property adj_claim_ref() As String
            Get
                Return Me._adj_claim_ref
            End Get
            Set(ByVal value As String)
                If Me._adj_claim_ref <> value Then
                    Me._adj_claim_ref = value
                End If
            End Set
        End Property
        Public Property reprClmRef() As String
            Get
                Return Me._reprClmRef
            End Get
            Set(ByVal value As String)
                If Me._reprClmRef <> value Then
                    Me._reprClmRef = value
                End If
            End Set
        End Property
        Public Property reprClmCount() As String
            Get
                Return Me._reprClmCount
            End Get
            Set(ByVal value As String)
                If Me._reprClmCount <> value Then
                    Me._reprClmCount = value
                End If
            End Set
        End Property
        Public Property repr_claim_ref() As String
            Get
                Return Me._repr_claim_ref
            End Get
            Set(ByVal value As String)
                If Me._repr_claim_ref <> value Then
                    Me._repr_claim_ref = value
                End If
            End Set
        End Property
        Public Property flex_claim_ref() As String
            Get
                Return Me._flex_claim_ref
            End Get
            Set(ByVal value As String)
                If Me._flex_claim_ref <> value Then
                    Me._flex_claim_ref = value
                End If
            End Set
        End Property
        Public Property InsuredSSN() As String
            Get
                Return Me._InsuredSSN
            End Get
            Set(ByVal value As String)
                If Me._InsuredSSN <> value Then
                    Me._InsuredSSN = value
                End If
            End Set
        End Property
        Public Property InsuredMemberId() As String
            Get
                Return Me._InsuredMemberId
            End Get
            Set(ByVal value As String)
                If Me._InsuredMemberId <> value Then
                    Me._InsuredMemberId = value
                End If
            End Set
        End Property

        Public Property InsuredLastName() As String
            Get
                Return Me._InsuredLastName
            End Get
            Set(ByVal value As String)
                If Me._InsuredLastName <> value Then
                    Me._InsuredLastName = value
                End If
            End Set
        End Property
        Public Property InsuredFirstName() As String
            Get
                Return Me._InsuredFirstName
            End Get
            Set(ByVal value As String)
                If Me._InsuredFirstName <> value Then
                    Me._InsuredFirstName = value
                End If
            End Set
        End Property
        Public Property FrmTypCode() As String
            Get
                Return Me._FrmTypCode
            End Get
            Set(ByVal value As String)
                If Me._FrmTypCode <> value Then
                    Me._FrmTypCode = value
                End If
            End Set
        End Property
        Public Property RefundClm() As String
            Get
                Return Me._RefundClm
            End Get
            Set(ByVal value As String)
                If Me._RefundClm <> value Then
                    Me._RefundClm = value
                End If
            End Set
        End Property
        Public Property refundFor() As String
            Get
                Return Me._refundFor
            End Get
            Set(ByVal value As String)
                If Me._refundFor <> value Then
                    Me._refundFor = value
                End If
            End Set
        End Property
        Public Property SuspendClaim() As String
            Get
                Return Me._SuspendClaim
            End Get
            Set(ByVal value As String)
                If Me._SuspendClaim <> value Then
                    Me._SuspendClaim = value
                End If
            End Set
        End Property
        Public Property ediRef() As String
            Get
                Return Me._ediRef
            End Get
            Set(ByVal value As String)
                If Me._ediRef <> value Then
                    Me._ediRef = value
                End If
            End Set
        End Property
        Public Property EdiSource() As String
            Get
                Return Me._EdiSource
            End Get
            Set(ByVal value As String)
                If Me._EdiSource <> value Then
                    Me._EdiSource = value
                End If
            End Set
        End Property
        Public Property EdiNwFlag() As String
            Get
                Return Me._EdiNwFlag
            End Get
            Set(ByVal value As String)
                If Me._EdiNwFlag <> value Then
                    Me._EdiNwFlag = value
                End If
            End Set
        End Property
        Public Property PtyNum() As String
            Get
                Return Me._PtyNum
            End Get
            Set(ByVal value As String)
                If Me._PtyNum <> value Then
                    Me._PtyNum = value
                End If
            End Set
        End Property
        Public Property color() As String
            Get
                Return Me._color
            End Get
            Set(ByVal value As String)
                If Me._color <> value Then
                    Me._color = value
                End If
            End Set
        End Property
        Public Property Count() As String
            Get
                Return Me._Count
            End Get
            Set(ByVal value As String)
                If Me._Count <> value Then
                    Me._Count = value
                End If
            End Set
        End Property
        Public Property ProMethod() As String
            Get
                Return Me._ProMethod
            End Get
            Set(ByVal value As String)
                If Me._ProMethod <> value Then
                    Me._ProMethod = value
                End If
            End Set
        End Property
        Public Property EOBRecCount() As String
            Get
                Return Me._EOBRecCount
            End Get
            Set(ByVal value As String)
                If Me._EOBRecCount <> value Then
                    Me._EOBRecCount = value
                End If
            End Set
        End Property
        Public Property FlexRecCount() As String
            Get
                Return Me._FlexRecCount
            End Get
            Set(ByVal value As String)
                If Me._FlexRecCount <> value Then
                    Me._FlexRecCount = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class claimDetails
        Private _ClmDetid As String
        Private _PlnClmInfoId As String
        Private _grpId As String
        Private _dosfrom As String
        Private _dosto As String
        Private _proccode As String
        Private _remark_code As String
        Private _amtCharged As String
        Private _totalAmtCharged As String
        Private _Payment As String
        Private _totalPayment As String
        Private _bencode As String
        Private _inecode As String
        Private _RepricedAmt As String
        Private _contractDiscount As String
        Private _ineligibleAmount As String
        Private _deductibleAmount As String
        Private _copayAmount As String
        Private _coInsuranceAmount As String
        Private _uAndcAmount As String
        Private _uAndcOverriddenBy As String
        Private _OtherCarrierPaidAmount As String
        Private _networkHoldAmount As String
        Private _plnId As String
        Private _InjIncId As String
        Private _errMsg As String
        Public Property ClmDetid() As String
            Get
                Return Me._ClmDetid
            End Get
            Set(ByVal value As String)
                If Me._ClmDetid <> value Then
                    Me._ClmDetid = value
                End If
            End Set
        End Property
        Public Property PlnClmInfoId() As String
            Get
                Return Me._PlnClmInfoId
            End Get
            Set(ByVal value As String)
                If Me._PlnClmInfoId <> value Then
                    Me._PlnClmInfoId = value
                End If
            End Set
        End Property
        Public Property grpId() As String
            Get
                Return Me._grpId
            End Get
            Set(ByVal value As String)
                If Me._grpId <> value Then
                    Me._grpId = value
                End If
            End Set
        End Property
        Public Property dosfrom() As String
            Get
                Return Me._dosfrom
            End Get
            Set(ByVal value As String)
                If Me._dosfrom <> value Then
                    Me._dosfrom = value
                End If
            End Set
        End Property
        Public Property dosto() As String
            Get
                Return Me._dosto
            End Get
            Set(ByVal value As String)
                If Me._dosto <> value Then
                    Me._dosto = value
                End If
            End Set
        End Property
        Public Property proccode() As String
            Get
                Return Me._proccode
            End Get
            Set(ByVal value As String)
                If Me._proccode <> value Then
                    Me._proccode = value
                End If
            End Set
        End Property
        Public Property remark_code() As String
            Get
                Return Me._remark_code
            End Get
            Set(ByVal value As String)
                If Me._remark_code <> value Then
                    Me._remark_code = value
                End If
            End Set
        End Property
        Public Property amtCharged() As String
            Get
                Return Me._amtCharged
            End Get
            Set(ByVal value As String)
                If Me._amtCharged <> value Then
                    Me._amtCharged = value
                End If
            End Set
        End Property
        Public Property totalAmtCharged() As String
            Get
                Return Me._totalAmtCharged
            End Get
            Set(ByVal value As String)
                If Me._totalAmtCharged <> value Then
                    Me._totalAmtCharged = value
                End If
            End Set
        End Property
        Public Property Payment() As String
            Get
                Return Me._Payment
            End Get
            Set(ByVal value As String)
                If Me._Payment <> value Then
                    Me._Payment = value
                End If
            End Set
        End Property
        Public Property totalPayment() As String
            Get
                Return Me._totalPayment
            End Get
            Set(ByVal value As String)
                If Me._totalPayment <> value Then
                    Me._totalPayment = value
                End If
            End Set
        End Property
        Public Property bencode() As String
            Get
                Return Me._bencode
            End Get
            Set(ByVal value As String)
                If Me._bencode <> value Then
                    Me._bencode = value
                End If
            End Set
        End Property
        Public Property inecode() As String
            Get
                Return Me._inecode
            End Get
            Set(ByVal value As String)
                If Me._inecode <> value Then
                    Me._inecode = value
                End If
            End Set
        End Property
        Public Property RepricedAmt() As String
            Get
                Return Me._RepricedAmt
            End Get
            Set(ByVal value As String)
                If Me._RepricedAmt <> value Then
                    Me._RepricedAmt = value
                End If
            End Set
        End Property
        Public Property contractDiscount() As String
            Get
                Return Me._contractDiscount
            End Get
            Set(ByVal value As String)
                If Me._contractDiscount <> value Then
                    Me._contractDiscount = value
                End If
            End Set
        End Property
        Public Property ineligibleAmount() As String
            Get
                Return Me._ineligibleAmount
            End Get
            Set(ByVal value As String)
                If Me._ineligibleAmount <> value Then
                    Me._ineligibleAmount = value
                End If
            End Set
        End Property
        Public Property deductibleAmount() As String
            Get
                Return Me._deductibleAmount
            End Get
            Set(ByVal value As String)
                If Me._deductibleAmount <> value Then
                    Me._deductibleAmount = value
                End If
            End Set
        End Property
        Public Property copayAmount() As String
            Get
                Return Me._copayAmount
            End Get
            Set(ByVal value As String)
                If Me._copayAmount <> value Then
                    Me._copayAmount = value
                End If
            End Set
        End Property
        Public Property coInsuranceAmount() As String
            Get
                Return Me._coInsuranceAmount
            End Get
            Set(ByVal value As String)
                If Me._coInsuranceAmount <> value Then
                    Me._coInsuranceAmount = value
                End If
            End Set
        End Property
        Public Property uAndcAmount() As String
            Get
                Return Me._uAndcAmount
            End Get
            Set(ByVal value As String)
                If Me._uAndcAmount <> value Then
                    Me._uAndcAmount = value
                End If
            End Set
        End Property
        Public Property uAndcOverriddenBy() As String
            Get
                Return Me._uAndcOverriddenBy
            End Get
            Set(ByVal value As String)
                If Me._uAndcOverriddenBy <> value Then
                    Me._uAndcOverriddenBy = value
                End If
            End Set
        End Property
        Public Property OtherCarrierPaidAmount() As String
            Get
                Return Me._OtherCarrierPaidAmount
            End Get
            Set(ByVal value As String)
                If Me._OtherCarrierPaidAmount <> value Then
                    Me._OtherCarrierPaidAmount = value
                End If
            End Set
        End Property
        Public Property networkHoldAmount() As String
            Get
                Return Me._networkHoldAmount
            End Get
            Set(ByVal value As String)
                If Me._networkHoldAmount <> value Then
                    Me._networkHoldAmount = value
                End If
            End Set
        End Property
        Public Property plnId() As String
            Get
                Return Me._plnId
            End Get
            Set(ByVal value As String)
                If Me._plnId <> value Then
                    Me._plnId = value
                End If
            End Set
        End Property
        Public Property InjIncId() As String
            Get
                Return Me._InjIncId
            End Get
            Set(ByVal value As String)
                If Me._InjIncId <> value Then
                    Me._InjIncId = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class CheckDetails
        Private _ChkRegId As String
        Private _BnkAccId As String
        Private _ChkNum As String
        Private _ChkDate As String
        Private _ChkAmt As String
        Private _DepAmt As String
        Private _status As String
        Private _VoidDate As String
        Private _VoidAmt As String
        Private _reconStatus As String
        Private _AccCode As String
        Private _AccDesc As String
        Private _ChkRegType As String
        Private _BatchId As String
        Private _Memo As String
        Private _BatchType As String
        Private _MemoCnt As String
        Private _PaymntBatchId As String
        Private _PaymtType As String
        Private _PaymtNum As String
        Private _EraTxnId As String
        Private _EraBatId As String
        Private _EraClrDate As String
        Private _errMsg As String
        Public Property ChkRegId() As String
            Get
                Return _ChkRegId
            End Get
            Set(ByVal value As String)
                If Me._ChkRegId <> value Then
                    Me._ChkRegId = value
                End If
            End Set
        End Property
        Public Property BnkAccId() As String
            Get
                Return _BnkAccId
            End Get
            Set(ByVal value As String)
                If Me._BnkAccId <> value Then
                    Me._BnkAccId = value
                End If
            End Set
        End Property
        Public Property ChkNum() As String
            Get
                Return _ChkNum
            End Get
            Set(ByVal value As String)
                If Me._ChkNum <> value Then
                    Me._ChkNum = value
                End If
            End Set
        End Property
        Public Property ChkDate() As String
            Get
                Return _ChkDate
            End Get
            Set(ByVal value As String)
                If Me._ChkDate <> value Then
                    Me._ChkDate = value
                End If
            End Set
        End Property
        Public Property ChkAmt() As String
            Get
                Return _ChkAmt
            End Get
            Set(ByVal value As String)
                If Me._ChkAmt <> value Then
                    Me._ChkAmt = value
                End If
            End Set
        End Property
        Public Property DepAmt() As String
            Get
                Return _DepAmt
            End Get
            Set(ByVal value As String)
                If Me._DepAmt <> value Then
                    Me._DepAmt = value
                End If
            End Set
        End Property

        Public Property status() As String
            Get
                Return _status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property VoidDate() As String
            Get
                Return _VoidDate
            End Get
            Set(ByVal value As String)
                If Me._VoidDate <> value Then
                    Me._VoidDate = value
                End If
            End Set
        End Property
        Public Property VoidAmt() As String
            Get
                Return _VoidAmt
            End Get
            Set(ByVal value As String)
                If Me._VoidAmt <> value Then
                    Me._VoidAmt = value
                End If
            End Set
        End Property

        Public Property reconStatus() As String
            Get
                Return _reconStatus
            End Get
            Set(ByVal value As String)
                If Me._reconStatus <> value Then
                    Me._reconStatus = value
                End If
            End Set
        End Property
        Public Property AccCode() As String
            Get
                Return _AccCode
            End Get
            Set(ByVal value As String)
                If Me._AccCode <> value Then
                    Me._AccCode = value
                End If
            End Set
        End Property
        Public Property AccDesc() As String
            Get
                Return _AccDesc
            End Get
            Set(ByVal value As String)
                If Me._AccDesc <> value Then
                    Me._AccDesc = value
                End If
            End Set
        End Property
        Public Property ChkRegType() As String
            Get
                Return _ChkRegType
            End Get
            Set(ByVal value As String)
                If Me._ChkRegType <> value Then
                    Me._ChkRegType = value
                End If
            End Set
        End Property
        Public Property BatchId() As String
            Get
                Return _BatchId
            End Get
            Set(ByVal value As String)
                If Me._BatchId <> value Then
                    Me._BatchId = value
                End If
            End Set
        End Property
        Public Property Memo() As String
            Get
                Return _Memo
            End Get
            Set(ByVal value As String)
                If Me._Memo <> value Then
                    Me._Memo = value
                End If
            End Set
        End Property
        Public Property BatchType() As String
            Get
                Return _BatchType
            End Get
            Set(ByVal value As String)
                If Me._BatchType <> value Then
                    Me._BatchType = value
                End If
            End Set
        End Property
        Public Property MemoCnt() As String
            Get
                Return _MemoCnt
            End Get
            Set(ByVal value As String)
                If Me._MemoCnt <> value Then
                    Me._MemoCnt = value
                End If
            End Set
        End Property

        Public Property PaymntBatchId() As String
            Get
                Return _PaymntBatchId
            End Get
            Set(ByVal value As String)
                If Me._PaymntBatchId <> value Then
                    Me._PaymntBatchId = value
                End If
            End Set
        End Property
        Public Property PaymtType() As String
            Get
                Return _PaymtType
            End Get
            Set(ByVal value As String)
                If Me._PaymtType <> value Then
                    Me._PaymtType = value
                End If
            End Set
        End Property
        Public Property PaymtNum() As String
            Get
                Return _PaymtNum
            End Get
            Set(ByVal value As String)
                If Me._PaymtNum <> value Then
                    Me._PaymtNum = value
                End If
            End Set
        End Property
        Public Property EraTxnId() As String
            Get
                Return _EraTxnId
            End Get
            Set(ByVal value As String)
                If Me._EraTxnId <> value Then
                    Me._EraTxnId = value
                End If
            End Set
        End Property
        Public Property EraBatId() As String
            Get
                Return _EraBatId
            End Get
            Set(ByVal value As String)
                If Me._EraBatId <> value Then
                    Me._EraBatId = value
                End If
            End Set
        End Property

        Public Property EraClrDate() As String
            Get
                Return _EraClrDate
            End Get
            Set(ByVal value As String)
                If Me._EraClrDate <> value Then
                    Me._EraClrDate = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class RefundReq
        Private _PayEveHistId As String
        Private _EventType As String
        Private _BatchDate As String
        Private _BatchStatus As String
        Private _RefBatId As String
        Private _PaymntBatchId As String
        Private _errMsg As String
        Public Property PayEveHistId() As String
            Get
                Return Me._PayEveHistId
            End Get
            Set(ByVal value As String)
                If Me._PayEveHistId <> value Then
                    Me._PayEveHistId = value
                End If
            End Set
        End Property
        Public Property EventType() As String
            Get
                Return Me._EventType
            End Get
            Set(ByVal value As String)
                If Me._EventType <> value Then
                    Me._EventType = value
                End If
            End Set
        End Property
        Public Property BatchDate() As String
            Get
                Return Me._BatchDate
            End Get
            Set(ByVal value As String)
                If Me._BatchDate <> value Then
                    Me._BatchDate = value
                End If
            End Set
        End Property
        Public Property BatchStatus() As String
            Get
                Return Me._BatchStatus
            End Get
            Set(ByVal value As String)
                If Me._BatchStatus <> value Then
                    Me._BatchStatus = value
                End If
            End Set
        End Property
        Public Property RefBatId() As String
            Get
                Return Me._RefBatId
            End Get
            Set(ByVal value As String)
                If Me._RefBatId <> value Then
                    Me._RefBatId = value
                End If
            End Set
        End Property
        Public Property PaymntBatchId() As String
            Get
                Return _PaymntBatchId
            End Get
            Set(ByVal value As String)
                If Me._PaymntBatchId <> value Then
                    Me._PaymntBatchId = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class RMI
        Private _comments As String
        Private _RMINo As String
        Private _recipient As String
        Private _status As String
        Private _ssn As String
        Private _rmiDate As String
        Private _requester As String
        Private _PrintedDate As String
        Private _RecComments As String
        Private _ReceivedDate As String
        Private _receiver As String
        Private _RouteDate As String
        Private _RoutedDate As String
        Private _DenielDate As String
        Private _DeniedDate As String
        Private _VoidDate As String
        Private _errMsg As String
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property
        Public Property RMINo() As String
            Get
                Return Me._RMINo
            End Get
            Set(ByVal value As String)
                If Me._RMINo <> value Then
                    Me._RMINo = value
                End If
            End Set
        End Property
        Public Property recipient() As String
            Get
                Return Me._recipient
            End Get
            Set(ByVal value As String)
                If Me._recipient <> value Then
                    Me._recipient = value
                End If
            End Set
        End Property
        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property ssn() As String
            Get
                Return Me._ssn
            End Get
            Set(ByVal value As String)
                If Me._ssn <> value Then
                    Me._ssn = value
                End If
            End Set
        End Property
        Public Property rmiDate() As String
            Get
                Return Me._rmiDate
            End Get
            Set(ByVal value As String)
                If Me._rmiDate <> value Then
                    Me._rmiDate = value
                End If
            End Set
        End Property
        Public Property requester() As String
            Get
                Return Me._requester
            End Get
            Set(ByVal value As String)
                If Me._requester <> value Then
                    Me._requester = value
                End If
            End Set
        End Property
        Public Property PrintedDate() As String
            Get
                Return Me._PrintedDate
            End Get
            Set(ByVal value As String)
                If Me._PrintedDate <> value Then
                    Me._PrintedDate = value
                End If
            End Set
        End Property
        Public Property RecComments() As String
            Get
                Return Me._RecComments
            End Get
            Set(ByVal value As String)
                If Me._RecComments <> value Then
                    Me._RecComments = value
                End If
            End Set
        End Property
        Public Property ReceivedDate() As String
            Get
                Return Me._ReceivedDate
            End Get
            Set(ByVal value As String)
                If Me._ReceivedDate <> value Then
                    Me._ReceivedDate = value
                End If
            End Set
        End Property
        Public Property receiver() As String
            Get
                Return Me._receiver
            End Get
            Set(ByVal value As String)
                If Me._receiver <> value Then
                    Me._receiver = value
                End If
            End Set
        End Property
        Public Property RouteDate() As String
            Get
                Return Me._RouteDate
            End Get
            Set(ByVal value As String)
                If Me._RouteDate <> value Then
                    Me._RouteDate = value
                End If
            End Set
        End Property
        Public Property RoutedDate() As String
            Get
                Return Me._RoutedDate
            End Get
            Set(ByVal value As String)
                If Me._RoutedDate <> value Then
                    Me._RoutedDate = value
                End If
            End Set
        End Property
        Public Property DenielDate() As String
            Get
                Return Me._DenielDate
            End Get
            Set(ByVal value As String)
                If Me._DenielDate <> value Then
                    Me._DenielDate = value
                End If
            End Set
        End Property
        Public Property DeniedDate() As String
            Get
                Return Me._DeniedDate
            End Get
            Set(ByVal value As String)
                If Me._DeniedDate <> value Then
                    Me._DeniedDate = value
                End If
            End Set
        End Property
        Public Property VoidDate() As String
            Get
                Return Me._VoidDate
            End Get
            Set(ByVal value As String)
                If Me._VoidDate <> value Then
                    Me._VoidDate = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class EOBComment
        Private _ClmEobId As String
        Private _Code As String
        Private _Comments As String
        Private _errMsg As String
        Public Property ClmEobId() As String
            Get
                Return Me._ClmEobId
            End Get
            Set(ByVal value As String)
                If Me._ClmEobId <> value Then
                    Me._ClmEobId = value
                End If
            End Set
        End Property
        Public Property Code() As String
            Get
                Return Me._Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property
        Public Property Comments() As String
            Get
                Return Me._Comments
            End Get
            Set(ByVal value As String)
                If Me._Comments <> value Then
                    Me._Comments = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class MBI
        Private _batch_date As String
        Private _requested_claim_amount As String
        Private _approved_claim_amount As String
        Private _denied_claim_amount As String
        Private _status As String
        Private _mbi_resp_code As String
        Private _resp_description As String
        Private _errMsg As String
        Public Property batch_date() As String
            Get
                Return Me._batch_date
            End Get
            Set(ByVal value As String)
                If Me._batch_date <> value Then
                    Me._batch_date = value
                End If
            End Set
        End Property
        Public Property requested_claim_amount() As String
            Get
                Return Me._requested_claim_amount
            End Get
            Set(ByVal value As String)
                If Me._requested_claim_amount <> value Then
                    Me._requested_claim_amount = value
                End If
            End Set
        End Property
        Public Property approved_claim_amount() As String
            Get
                Return Me._approved_claim_amount
            End Get
            Set(ByVal value As String)
                If Me._approved_claim_amount <> value Then
                    Me._approved_claim_amount = value
                End If
            End Set
        End Property
        Public Property denied_claim_amount() As String
            Get
                Return Me._denied_claim_amount
            End Get
            Set(ByVal value As String)
                If Me._denied_claim_amount <> value Then
                    Me._denied_claim_amount = value
                End If
            End Set
        End Property
        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property mbi_resp_code() As String
            Get
                Return Me._mbi_resp_code
            End Get
            Set(ByVal value As String)
                If Me._mbi_resp_code <> value Then
                    Me._mbi_resp_code = value
                End If
            End Set
        End Property
        Public Property resp_description() As String
            Get
                Return Me._resp_description
            End Get
            Set(ByVal value As String)
                If Me._resp_description <> value Then
                    Me._resp_description = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    'Public Class EOBRep
    '    Private _clmProcessed As String
    '    Private _constTrue As String
    '    Private _BatchId As String
    '    Private _errMsg As String
    '    Public Property clmProcessed() As String
    '        Get
    '            Return Me._clmProcessed
    '        End Get
    '        Set(ByVal value As String)
    '            If Me._clmProcessed <> value Then
    '                Me._clmProcessed = value
    '            End If
    '        End Set
    '    End Property
    '    Public Property constTrue() As String
    '        Get
    '            Return Me._constTrue
    '        End Get
    '        Set(ByVal value As String)
    '            If Me._constTrue <> value Then
    '                Me._constTrue = value
    '            End If
    '        End Set
    '    End Property
    '    Public Property BatchId() As String
    '        Get
    '            Return _BatchId
    '        End Get
    '        Set(ByVal value As String)
    '            If Me._BatchId <> value Then
    '                Me._BatchId = value
    '            End If
    '        End Set
    '    End Property
    '    Public Property ErrMsg As String
    '        Get
    '            Return _errMsg
    '        End Get
    '        Set(ByVal value As String)
    '            If Me._errMsg <> value Then
    '                Me._errMsg = value
    '            End If
    '        End Set
    '    End Property
    'End Class
    Public Class ClmHistory
        Private _ClmAge As String
        Private _display_action_date As String
        Private _action As String
        Private _in_out_box As String
        Private _username As String
        Private _comments As String
        Private _errMsg As String
        Public Property ClmAge() As String
            Get
                Return Me._ClmAge
            End Get
            Set(ByVal value As String)
                If Me._ClmAge <> value Then
                    Me._ClmAge = value
                End If
            End Set
        End Property
        Public Property display_action_date() As String
            Get
                Return Me._display_action_date
            End Get
            Set(ByVal value As String)
                If Me._display_action_date <> value Then
                    Me._display_action_date = value
                End If
            End Set
        End Property
        Public Property action() As String
            Get
                Return Me._action
            End Get
            Set(ByVal value As String)
                If Me._action <> value Then
                    Me._action = value
                End If
            End Set
        End Property
        Public Property in_out_box() As String
            Get
                Return Me._in_out_box
            End Get
            Set(ByVal value As String)
                If Me._in_out_box <> value Then
                    Me._in_out_box = value
                End If
            End Set
        End Property
        Public Property username() As String
            Get
                Return Me._username
            End Get
            Set(ByVal value As String)
                If Me._username <> value Then
                    Me._username = value
                End If
            End Set
        End Property
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class Network
        Private _netwrk As String
        Private _effective_date As String
        Private _termination_date As String
        Private _errMsg As String
        Public Property netwrk() As String
            Get
                Return Me._netwrk
            End Get
            Set(ByVal value As String)
                If Me._netwrk <> value Then
                    Me._netwrk = value
                End If
            End Set
        End Property
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class RMIHdrs
        Private _comments As String
        Private _RMINo As String
        Private _claimRef As String
        Private _recipient As String
        Private _status As String
        Private _ssn As String
        Private _PtyName As String
        Private _Address As String
        Private _rmiDate As String
        Private _requester As String
        Private _PrintedDate As String
        Private _RecComments As String
        Private _ReceivedDate As String
        Private _receiver As String
        Private _RouteDate As String
        Private _RoutedDate As String
        Private _VoidDate As String
        Private _DenialDate As String
        Private _DeniedDate As String
        Private _errMsg As String
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property
        Public Property RMINo() As String
            Get
                Return Me._RMINo
            End Get
            Set(ByVal value As String)
                If Me._RMINo <> value Then
                    Me._RMINo = value
                End If
            End Set
        End Property
        Public Property claimRef() As String
            Get
                Return Me._claimRef
            End Get
            Set(ByVal value As String)
                If Me._claimRef <> value Then
                    Me._claimRef = value
                End If
            End Set
        End Property
        Public Property recipient() As String
            Get
                Return Me._recipient
            End Get
            Set(ByVal value As String)
                If Me._recipient <> value Then
                    Me._recipient = value
                End If
            End Set
        End Property
        Public Property status() As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property
        Public Property ssn() As String
            Get
                Return Me._ssn
            End Get
            Set(ByVal value As String)
                If Me._ssn <> value Then
                    Me._ssn = value
                End If
            End Set
        End Property
        Public Property PtyName() As String
            Get
                Return Me._PtyName
            End Get
            Set(ByVal value As String)
                If Me._PtyName <> value Then
                    Me._PtyName = value
                End If
            End Set
        End Property
        Public Property Address() As String
            Get
                Return Me._Address
            End Get
            Set(ByVal value As String)
                If Me._Address <> value Then
                    Me._Address = value
                End If
            End Set
        End Property
        Public Property rmiDate() As String
            Get
                Return Me._rmiDate
            End Get
            Set(ByVal value As String)
                If Me._rmiDate <> value Then
                    Me._rmiDate = value
                End If
            End Set
        End Property
        Public Property requester() As String
            Get
                Return Me._requester
            End Get
            Set(ByVal value As String)
                If Me._requester <> value Then
                    Me._requester = value
                End If
            End Set
        End Property
        Public Property PrintedDate() As String
            Get
                Return Me._PrintedDate
            End Get
            Set(ByVal value As String)
                If Me._PrintedDate <> value Then
                    Me._PrintedDate = value
                End If
            End Set
        End Property
        Public Property RecComments() As String
            Get
                Return Me._RecComments
            End Get
            Set(ByVal value As String)
                If Me._RecComments <> value Then
                    Me._RecComments = value
                End If
            End Set
        End Property
        Public Property ReceivedDate() As String
            Get
                Return Me._ReceivedDate
            End Get
            Set(ByVal value As String)
                If Me._ReceivedDate <> value Then
                    Me._ReceivedDate = value
                End If
            End Set
        End Property
        Public Property receiver() As String
            Get
                Return Me._receiver
            End Get
            Set(ByVal value As String)
                If Me._receiver <> value Then
                    Me._receiver = value
                End If
            End Set
        End Property
        Public Property RouteDate() As String
            Get
                Return Me._RouteDate
            End Get
            Set(ByVal value As String)
                If Me._RouteDate <> value Then
                    Me._RouteDate = value
                End If
            End Set
        End Property
        Public Property RoutedDate() As String
            Get
                Return Me._RoutedDate
            End Get
            Set(ByVal value As String)
                If Me._RoutedDate <> value Then
                    Me._RoutedDate = value
                End If
            End Set
        End Property
        Public Property VoidDate() As String
            Get
                Return Me._VoidDate
            End Get
            Set(ByVal value As String)
                If Me._VoidDate <> value Then
                    Me._VoidDate = value
                End If
            End Set
        End Property
        Public Property DenialDate() As String
            Get
                Return Me._DenialDate
            End Get
            Set(ByVal value As String)
                If Me._DenialDate <> value Then
                    Me._DenialDate = value
                End If
            End Set
        End Property
        Public Property DeniedDate() As String
            Get
                Return Me._DeniedDate
            End Get
            Set(ByVal value As String)
                If Me._DeniedDate <> value Then
                    Me._DeniedDate = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class RMIDetails
        Private _rmi_sequence As String
        Private _rmi_code As String
        Private _examiner_comment As String
        Private _errMsg As String
        Public Property rmi_sequence() As String
            Get
                Return Me._rmi_sequence
            End Get
            Set(ByVal value As String)
                If Me._rmi_sequence <> value Then
                    Me._rmi_sequence = value
                End If
            End Set
        End Property
        Public Property rmi_code() As String
            Get
                Return Me._rmi_code
            End Get
            Set(ByVal value As String)
                If Me._rmi_code <> value Then
                    Me._rmi_code = value
                End If
            End Set
        End Property
        Public Property examiner_comment() As String
            Get
                Return Me._examiner_comment
            End Get
            Set(ByVal value As String)
                If Me._examiner_comment <> value Then
                    Me._examiner_comment = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class GrpInsured
        Private _grp_num As String
        Private _name As String
        Private _hire_date As String
        Private _termination_date As String
        Private _cobra_flag As String
        Private _event_code As String
        Private _description As String
        Private _grp_ins_id As String
        Private _errMsg As String
        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property hire_date() As String
            Get
                Return Me._hire_date
            End Get
            Set(ByVal value As String)
                If Me._hire_date <> value Then
                    Me._hire_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property cobra_flag() As String
            Get
                Return Me._cobra_flag
            End Get
            Set(ByVal value As String)
                If Me._cobra_flag <> value Then
                    Me._cobra_flag = value
                End If
            End Set
        End Property
        Public Property event_code() As String
            Get
                Return Me._event_code
            End Get
            Set(ByVal value As String)
                If Me._event_code <> value Then
                    Me._event_code = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property grp_ins_id() As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class PartipatingPlan
        Private _planparteffdate As String
        Private _planparttrmdate As String
        Private _billable_flag As String
        Private _pty_id As String
        Private _pln_prt_id As String
        Private _pln_id As String
        Private _grp_ins_id As String
        Private _pln_typ_code As String
        Private _pln_num As String
        Private _grand_fathered_plan_flag As String
        Private _effective_date As String
        Private _termination_date As String
        Private _description As String
        Private _secondary_insurance_flag As String
        Private _pln_fnd_typ_code As String
        Private _run_out_date As String

        Private _errMsg As String
        Public Property planparteffdate() As String
            Get
                Return Me._planparteffdate
            End Get
            Set(ByVal value As String)
                If Me._planparteffdate <> value Then
                    Me._planparteffdate = value
                End If
            End Set
        End Property
        Public Property planparttrmdate() As String
            Get
                Return Me._planparttrmdate
            End Get
            Set(ByVal value As String)
                If Me._planparttrmdate <> value Then
                    Me._planparttrmdate = value
                End If
            End Set
        End Property
        Public Property billable_flag() As String
            Get
                Return Me._billable_flag
            End Get
            Set(ByVal value As String)
                If Me._billable_flag <> value Then
                    Me._billable_flag = value
                End If
            End Set
        End Property
        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property pln_prt_id() As String
            Get
                Return Me._pln_prt_id
            End Get
            Set(ByVal value As String)
                If Me._pln_prt_id <> value Then
                    Me._pln_prt_id = value
                End If
            End Set
        End Property
        Public Property pln_id() As String
            Get
                Return Me._pln_id
            End Get
            Set(ByVal value As String)
                If Me._pln_id <> value Then
                    Me._pln_id = value
                End If
            End Set
        End Property
        Public Property grp_ins_id() As String
            Get
                Return Me._grp_ins_id
            End Get
            Set(ByVal value As String)
                If Me._grp_ins_id <> value Then
                    Me._grp_ins_id = value
                End If
            End Set
        End Property
        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property
        Public Property pln_num() As String
            Get
                Return Me._pln_num
            End Get
            Set(ByVal value As String)
                If Me._pln_num <> value Then
                    Me._pln_num = value
                End If
            End Set
        End Property
        Public Property grand_fathered_plan_flag() As String
            Get
                Return Me._grand_fathered_plan_flag
            End Get
            Set(ByVal value As String)
                If Me._grand_fathered_plan_flag <> value Then
                    Me._grand_fathered_plan_flag = value
                End If
            End Set
        End Property
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property secondary_insurance_flag() As String
            Get
                Return Me._secondary_insurance_flag
            End Get
            Set(ByVal value As String)
                If Me._secondary_insurance_flag <> value Then
                    Me._secondary_insurance_flag = value
                End If
            End Set
        End Property
        Public Property pln_fnd_typ_code() As String
            Get
                Return Me._pln_fnd_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_typ_code <> value Then
                    Me._pln_fnd_typ_code = value
                End If
            End Set
        End Property
        Public Property run_out_date() As String
            Get
                Return Me._run_out_date
            End Get
            Set(ByVal value As String)
                If Me._run_out_date <> value Then
                    Me._run_out_date = value
                End If
            End Set
        End Property
        'Public Property RowCount() As Integer
        '    Get
        '        Return Me._RowCount
        '    End Get
        '    Set(ByVal value As Integer)
        '        If (Me._RowCount <> value) Then
        '            Me._RowCount = value
        '        End If
        '    End Set
        'End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class ParticipatingNetworks
        Private _effective_date As String
        Private _termination_date As String
        Private _pty_num As String
        Private _errMsg As String
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class OhtCvg
        Private _effective_date As String
        Private _termination_date As String
        Private _other_coverage_type As String
        Private _pty_id As String
        Private _primary_flag As String
        Private _comments As String
        Private _poc_id As String
        Private _pln_typ_code As String
        Private _errMsg As String
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property other_coverage_type() As String
            Get
                Return Me._other_coverage_type
            End Get
            Set(ByVal value As String)
                If Me._other_coverage_type <> value Then
                    Me._other_coverage_type = value
                End If
            End Set
        End Property
        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property primary_flag() As String
            Get
                Return Me._primary_flag
            End Get
            Set(ByVal value As String)
                If Me._primary_flag <> value Then
                    Me._primary_flag = value
                End If
            End Set
        End Property
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If Me._comments <> value Then
                    Me._comments = value
                End If
            End Set
        End Property
        Public Property poc_id() As String
            Get
                Return Me._poc_id
            End Get
            Set(ByVal value As String)
                If Me._poc_id <> value Then
                    Me._poc_id = value
                End If
            End Set
        End Property
        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class ProvRefPhy
        Private _pty_id As String
        Private _add_id As String
        Private _fid_ssn As String
        Private _pty_name As String
        Private _address As String
        Private _effective_date As String
        Private _termination_date As String
        Private _RowCount As Integer
        Private _errMsg As String
        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property add_id() As String
            Get
                Return Me._add_id
            End Get
            Set(ByVal value As String)
                If Me._add_id <> value Then
                    Me._add_id = value
                End If
            End Set
        End Property
        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property pty_name() As String
            Get
                Return Me._pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property
        Public Property address() As String
            Get
                Return Me._address
            End Get
            Set(ByVal value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class PartySearch
        Private _pty_num As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _first_name As String
        Private _name As String
        Private _pty_id As String
        Private _birth_date As String
        Private _gender As String
        Private _marital_status As String
        Private _FullName As String
        Private _errMsg As String
        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property


        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property first_name() As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property

        Public Property birth_date() As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property

        Public Property gender() As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property

        Public Property marital_status() As String
            Get
                Return Me._marital_status
            End Get
            Set(ByVal value As String)
                If Me._marital_status <> value Then
                    Me._marital_status = value
                End If
            End Set
        End Property

        Public Property FullName() As String
            Get
                Return Me._FullName
            End Get
            Set(ByVal value As String)
                If Me._FullName <> value Then
                    Me._FullName = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class ComboBoxItem
        Private _text As String
        Private _value As String

        Public Property Text() As String
            Get
                Return _text
            End Get
            Set(ByVal value As String)
                _text = value
            End Set
        End Property
        Public Property Value() As String
            Get
                Return _value
            End Get
            Set(ByVal value As String)
                _value = value
            End Set
        End Property

    End Class
    Public Class ProviderPartyList
        Private _fid_ssn As String
        Private _pty_id As String
        Private _pty_name As String
        Private _address As String
        Private _effective_date As String
        Private _termination_date As String
        Private _address_type As String
        Private _Suffix As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property pty_name() As String
            Get
                Return Me._pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property
        Public Property address() As String
            Get
                Return Me._address
            End Get
            Set(ByVal value As String)
                If Me._address <> value Then
                    Me._address = value
                End If
            End Set
        End Property
        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property address_type() As String
            Get
                Return Me._address_type
            End Get
            Set(ByVal value As String)
                If Me._address_type <> value Then
                    Me._address_type = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class PlanProviderNetwork
        Private _grp_num As String
        Private _pln_typ_code As String
        Private _pln_fnd_id As String
        Private _grp_id As String
        Private _pty_id As String
        Private _effective_date As String
        Private _termination_date As String
        Private _pln_fnd_typ_code As String
        Private _pty_num As String
        Private _grpname As String
        Private _ptyname As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property grp_num() As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property
        Public Property grp_id() As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property
        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property pln_typ_code() As String
            Get
                Return Me._pln_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_typ_code <> value Then
                    Me._pln_typ_code = value
                End If
            End Set
        End Property
        Public Property pln_fnd_id() As String
            Get
                Return Me._pln_fnd_id
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_id <> value Then
                    Me._pln_fnd_id = value
                End If
            End Set
        End Property
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If Me._termination_date <> value Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property pln_fnd_typ_code() As String
            Get
                Return Me._pln_fnd_typ_code
            End Get
            Set(ByVal value As String)
                If Me._pln_fnd_typ_code <> value Then
                    Me._pln_fnd_typ_code = value
                End If
            End Set
        End Property
        Public Property pty_num() As String
            Get
                Return Me._pty_num
            End Get
            Set(ByVal value As String)
                If Me._pty_num <> value Then
                    Me._pty_num = value
                End If
            End Set
        End Property
        Public Property grpname() As String
            Get
                Return Me._grpname
            End Get
            Set(ByVal value As String)
                If Me._grpname <> value Then
                    Me._grpname = value
                End If
            End Set
        End Property
        Public Property ptyname() As String
            Get
                Return Me._ptyname
            End Get
            Set(ByVal value As String)
                If Me._ptyname <> value Then
                    Me._ptyname = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class Provider
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _NPI As String
        Private _RowCount As Integer
        Private _PtyID As Integer
        Private _errMsg As String


        Public Property PtyID() As Integer
            Get
                Return Me._PtyID
            End Get
            Set(ByVal value As Integer)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property
        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property
        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property
        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property
        Public Property NPI() As String
            Get
                Return Me._NPI
            End Get
            Set(ByVal value As String)
                If Me._NPI <> value Then
                    Me._NPI = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class
    Public Class Accidents
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _member_id As String
        Private _PtyName As String
        Private _Suffix As String
        Private _acdt_date As String
        Private _acdt_code As String
        Private _ptyID As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property name() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property
        Public Property First_Name() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property
        Public Property PtyName() As String
            Get
                Return Me._PtyName
            End Get
            Set(ByVal value As String)
                If Me._PtyName <> value Then
                    Me._PtyName = value
                End If
            End Set
        End Property
        Public Property fid_ssn() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property acdt_date() As String
            Get
                Return Me._acdt_date
            End Get
            Set(ByVal value As String)
                If Me._acdt_date <> value Then
                    Me._acdt_date = value
                End If
            End Set
        End Property
        Public Property acdt_code() As String
            Get
                Return Me._acdt_code
            End Get
            Set(ByVal value As String)
                If Me._acdt_code <> value Then
                    Me._acdt_code = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property Pty_ID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class AccParty
        Private _LastName As String
        Private _FirstName As String
        Private _SSN As String
        Private _member_id As String
        Private _middle_initial As String
        Private _Suffix As String
        Private _birth_date As String
        Private _gender As String
        Private _pty_id As String

        Private _RowCount As Integer
        Private _errMsg As String

        Public Property name() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property
        Public Property fid_ssn() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property

        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property birth_date() As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property
        Public Property gender() As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property
        Public Property pty_id() As String
            Get
                Return Me._pty_id
            End Get
            Set(ByVal value As String)
                If Me._pty_id <> value Then
                    Me._pty_id = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class ProviderJournal
        Private _PTY_ID As Integer
        Private _errmsg As String
        Private _JN_OPERATION As String
        Private _FID_SSN As String
        Private _MIDDLE_INITIAL As String
        Private _NAME As String
        Private _FIRST_NAME As String
        Private _JN_DATETIME As String
        Private _JN_ORACLE_USER As String

        Public Property PTY_ID() As Integer
            Get
                Return Me._PTY_ID
            End Get
            Set(ByVal value As Integer)
                If Me._PTY_ID <> value Then
                    Me._PTY_ID = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errmsg
            End Get
            Set(ByVal value As String)
                If Me._errmsg <> value Then
                    Me._errmsg = value
                End If
            End Set
        End Property
        Public Property JN_OPERATION() As String
            Get
                Return Me._JN_OPERATION
            End Get
            Set(ByVal value As String)
                If Me._JN_OPERATION <> value Then
                    Me._JN_OPERATION = value
                End If
            End Set
        End Property
        Public Property JN_DATETIME() As String
            Get
                Return Me._JN_DATETIME
            End Get
            Set(ByVal value As String)
                If Me._JN_DATETIME <> value Then
                    Me._JN_DATETIME = value
                End If
            End Set
        End Property
        Public Property JN_ORACLE_USER() As String
            Get
                Return Me._JN_ORACLE_USER
            End Get
            Set(ByVal value As String)
                If Me._JN_ORACLE_USER <> value Then
                    Me._JN_ORACLE_USER = value
                End If
            End Set
        End Property
        Public Property FID_SSN() As String
            Get
                Return Me._FID_SSN
            End Get
            Set(ByVal value As String)
                If Me._FID_SSN <> value Then
                    Me._FID_SSN = value
                End If
            End Set
        End Property
        Public Property NAME() As String
            Get
                Return Me._NAME
            End Get
            Set(ByVal value As String)
                If Me._NAME <> value Then
                    Me._NAME = value
                End If
            End Set
        End Property
        Public Property MIDDLE_INITIAL() As String
            Get
                Return Me._MIDDLE_INITIAL
            End Get
            Set(ByVal value As String)
                If Me._MIDDLE_INITIAL <> value Then
                    Me._MIDDLE_INITIAL = value
                End If
            End Set
        End Property
        Public Property FIRST_NAME() As String
            Get
                Return Me._FIRST_NAME
            End Get
            Set(ByVal value As String)
                If Me._FIRST_NAME <> value Then
                    Me._FIRST_NAME = value
                End If
            End Set
        End Property

    End Class
    Public Class AddressJournal
        Private _PTY_ID As Integer
        Private _ADDRESS_1 As String
        Private _ADDRESS_2 As String
        Private _CITY As String
        Private _STATE As String
        Private _ACTIVE_FLAG As String
        Private _EFFECTIVE_DATE As String
        Private _TERMINATION_DATE As String
        Private _errmsg As String
        Private _JN_DATETIME As String
        Private _JN_ORACLE_USER As String
        Private _JN_OPERATION As String
        Private _ADD_TYPE_CODE As String

        Public Property ADD_TYPE_CODE() As String
            Get
                Return Me._ADD_TYPE_CODE
            End Get
            Set(ByVal value As String)
                If Me._ADD_TYPE_CODE <> value Then
                    Me._ADD_TYPE_CODE = value
                End If
            End Set
        End Property
        Public Property PTY_ID() As Integer
            Get
                Return Me._PTY_ID
            End Get
            Set(ByVal value As Integer)
                If Me._PTY_ID <> value Then
                    Me._PTY_ID = value
                End If
            End Set
        End Property
        Public Property ADDRESS_1() As String
            Get
                Return Me._ADDRESS_1
            End Get
            Set(ByVal value As String)
                If Me._ADDRESS_1 <> value Then
                    Me._ADDRESS_1 = value
                End If
            End Set
        End Property
        Public Property ADDRESS_2() As String
            Get
                Return Me._ADDRESS_2
            End Get
            Set(ByVal value As String)
                If Me._ADDRESS_2 <> value Then
                    Me._ADDRESS_2 = value
                End If
            End Set
        End Property
        Public Property CITY() As String
            Get
                Return Me._CITY
            End Get
            Set(ByVal value As String)
                If Me._CITY <> value Then
                    Me._CITY = value
                End If
            End Set
        End Property
        Public Property STATE() As String
            Get
                Return Me._STATE
            End Get
            Set(ByVal value As String)
                If Me._STATE <> value Then
                    Me._STATE = value
                End If
            End Set
        End Property
        Public Property ACTIVE_FLAG() As String
            Get
                Return Me._ACTIVE_FLAG
            End Get
            Set(ByVal value As String)
                If Me._ACTIVE_FLAG <> value Then
                    Me._ACTIVE_FLAG = value
                End If
            End Set
        End Property
        Public Property EFFECTIVE_DATE() As String
            Get
                Return Me._EFFECTIVE_DATE
            End Get
            Set(ByVal value As String)
                If Me._EFFECTIVE_DATE <> value Then
                    Me._EFFECTIVE_DATE = value
                End If
            End Set
        End Property
        Public Property TERMINATION_DATE() As String
            Get
                Return Me._TERMINATION_DATE
            End Get
            Set(ByVal value As String)
                If Me._TERMINATION_DATE <> value Then
                    Me._TERMINATION_DATE = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errmsg
            End Get
            Set(ByVal value As String)
                If Me._errmsg <> value Then
                    Me._errmsg = value
                End If
            End Set
        End Property
        Public Property JN_OPERATION() As String
            Get
                Return Me._JN_OPERATION
            End Get
            Set(ByVal value As String)
                If Me._JN_OPERATION <> value Then
                    Me._JN_OPERATION = value
                End If
            End Set
        End Property
        Public Property JN_DATETIME() As String
            Get
                Return Me._JN_DATETIME
            End Get
            Set(ByVal value As String)
                If Me._JN_DATETIME <> value Then
                    Me._JN_DATETIME = value
                End If
            End Set
        End Property
        Public Property JN_ORACLE_USER() As String
            Get
                Return Me._JN_ORACLE_USER
            End Get
            Set(ByVal value As String)
                If Me._JN_ORACLE_USER <> value Then
                    Me._JN_ORACLE_USER = value
                End If
            End Set
        End Property
    End Class
    Public Class NetworkJournal
        Private _PTY_ID As Integer
        Private _PTY_ID_NETWORK As String
        Private _EFFECTIVE_DATE As String
        Private _TERMINATION_DATE As String
        Private _errmsg As String
        Private _JN_DATETIME As String
        Private _JN_ORACLE_USER As String
        Private _JN_OPERATION As String

        Public Property PTY_ID() As Integer
            Get
                Return Me._PTY_ID
            End Get
            Set(ByVal value As Integer)
                If Me._PTY_ID <> value Then
                    Me._PTY_ID = value
                End If
            End Set
        End Property
        Public Property PTY_ID_NETWORK() As String
            Get
                Return Me._PTY_ID_NETWORK
            End Get
            Set(ByVal value As String)
                If Me._PTY_ID_NETWORK <> value Then
                    Me._PTY_ID_NETWORK = value
                End If
            End Set
        End Property
        Public Property EFFECTIVE_DATE() As String
            Get
                Return Me._EFFECTIVE_DATE
            End Get
            Set(ByVal value As String)
                If Me._EFFECTIVE_DATE <> value Then
                    Me._EFFECTIVE_DATE = value
                End If
            End Set
        End Property
        Public Property TERMINATION_DATE() As String
            Get
                Return Me._TERMINATION_DATE
            End Get
            Set(ByVal value As String)
                If Me._TERMINATION_DATE <> value Then
                    Me._TERMINATION_DATE = value
                End If
            End Set
        End Property
        Public Property JN_DATETIME() As String
            Get
                Return Me._JN_DATETIME
            End Get
            Set(ByVal value As String)
                If Me._JN_DATETIME <> value Then
                    Me._JN_DATETIME = value
                End If
            End Set
        End Property
        Public Property JN_ORACLE_USER() As String
            Get
                Return Me._JN_ORACLE_USER
            End Get
            Set(ByVal value As String)
                If Me._JN_ORACLE_USER <> value Then
                    Me._JN_ORACLE_USER = value
                End If
            End Set
        End Property
        Public Property JN_OPERATION() As String
            Get
                Return Me._JN_OPERATION
            End Get
            Set(ByVal value As String)
                If Me._JN_OPERATION <> value Then
                    Me._JN_OPERATION = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errmsg
            End Get
            Set(ByVal value As String)
                If Me._errmsg <> value Then
                    Me._errmsg = value
                End If
            End Set
        End Property
    End Class
    Public Class Confinements
        Private _conf_id As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _pty_name As String
        Private _conf_code As String
        Private _admission_date As String
        Private _discharge_date As String
        Private _patient_pty_id As String
        Private _FullName As String
        Private _errMsg As String

        Public Property conf_id() As String
            Get
                Return Me._conf_id
            End Get
            Set(ByVal value As String)
                If Me._conf_id <> value Then
                    Me._conf_id = value
                End If
            End Set
        End Property

        Public Property patient_pty_id() As String
            Get
                Return Me._patient_pty_id
            End Get
            Set(ByVal value As String)
                If Me._patient_pty_id <> value Then
                    Me._patient_pty_id = value
                End If
            End Set
        End Property

        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property

        Public Property pty_name() As String
            Get
                Return Me._pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property

        Public Property conf_code() As String
            Get
                Return Me._conf_code
            End Get
            Set(ByVal value As String)
                If Me._conf_code <> value Then
                    Me._conf_code = value
                End If
            End Set
        End Property

        Public Property admission_date() As String
            Get
                Return Me._admission_date
            End Get
            Set(ByVal value As String)
                If Me._admission_date <> value Then
                    Me._admission_date = value
                End If
            End Set
        End Property

        Public Property discharge_date() As String
            Get
                Return Me._discharge_date
            End Get
            Set(ByVal value As String)
                If Me._discharge_date <> value Then
                    Me._discharge_date = value
                End If
            End Set
        End Property

        Public Property FullName() As String
            Get
                Return Me._FullName
            End Get
            Set(ByVal value As String)
                If Me._FullName <> value Then
                    Me._FullName = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class Precert
        Private _pre_cert_id As String
        Private _pre_cert_code As String
        Private _sch_auth_date As String
        Private _sch_surgery_date As String
        Private _description As String
        Private _fid_ssn As String
        Private _member_id As String
        Private _patient_pty_id As String
        Private _facility_pty_id As String
        Private _ref_provider_pty_id As String
        Private _sso_provider_pty_id As String
        Private _provider_pty_id As String
        Private _pre_rea_id As String
        Private _pre_con_typ_id As String
        Private _ine_id As String
        Private _rev_cod_id As String
        Private _ben_id As String
        Private _pre_acu_id As String
        Private _pre_adm_id As String
        Private _ptyName As String
        Private _errMsg As String

        Public Property ptyName() As String
            Get
                Return Me._ptyName
            End Get
            Set(ByVal value As String)
                If Me._ptyName <> value Then
                    Me._ptyName = value
                End If
            End Set
        End Property
        Public Property pre_adm_id() As String
            Get
                Return Me._pre_adm_id
            End Get
            Set(ByVal value As String)
                If Me._pre_adm_id <> value Then
                    Me._pre_adm_id = value
                End If
            End Set
        End Property
        Public Property pre_acu_id() As String
            Get
                Return Me._pre_acu_id
            End Get
            Set(ByVal value As String)
                If Me._pre_acu_id <> value Then
                    Me._pre_acu_id = value
                End If
            End Set
        End Property
        Public Property ben_id() As String
            Get
                Return Me._ben_id
            End Get
            Set(ByVal value As String)
                If Me._ben_id <> value Then
                    Me._ben_id = value
                End If
            End Set
        End Property
        Public Property rev_cod_id() As String
            Get
                Return Me._rev_cod_id
            End Get
            Set(ByVal value As String)
                If Me._rev_cod_id <> value Then
                    Me._rev_cod_id = value
                End If
            End Set
        End Property
        Public Property ine_id() As String
            Get
                Return Me._ine_id
            End Get
            Set(ByVal value As String)
                If Me._ine_id <> value Then
                    Me._ine_id = value
                End If
            End Set
        End Property
        Public Property pre_con_typ_id() As String
            Get
                Return Me._pre_con_typ_id
            End Get
            Set(ByVal value As String)
                If Me._pre_con_typ_id <> value Then
                    Me._pre_con_typ_id = value
                End If
            End Set
        End Property
        Public Property pre_rea_id() As String
            Get
                Return Me._pre_rea_id
            End Get
            Set(ByVal value As String)
                If Me._pre_rea_id <> value Then
                    Me._pre_rea_id = value
                End If
            End Set
        End Property
        Public Property provider_pty_id() As String
            Get
                Return Me._provider_pty_id
            End Get
            Set(ByVal value As String)
                If Me._provider_pty_id <> value Then
                    Me._provider_pty_id = value
                End If
            End Set
        End Property
        Public Property sso_provider_pty_id() As String
            Get
                Return Me._sso_provider_pty_id
            End Get
            Set(ByVal value As String)
                If Me._sso_provider_pty_id <> value Then
                    Me._sso_provider_pty_id = value
                End If
            End Set
        End Property
        Public Property ref_provider_pty_id() As String
            Get
                Return Me._ref_provider_pty_id
            End Get
            Set(ByVal value As String)
                If Me._ref_provider_pty_id <> value Then
                    Me._ref_provider_pty_id = value
                End If
            End Set
        End Property
        Public Property facility_pty_id() As String
            Get
                Return Me._facility_pty_id
            End Get
            Set(ByVal value As String)
                If Me._facility_pty_id <> value Then
                    Me._facility_pty_id = value
                End If
            End Set
        End Property
        Public Property pre_cert_id() As String
            Get
                Return Me._pre_cert_id
            End Get
            Set(ByVal value As String)
                If Me._pre_cert_id <> value Then
                    Me._pre_cert_id = value
                End If
            End Set
        End Property
        Public Property patient_pty_id() As String
            Get
                Return Me._patient_pty_id
            End Get
            Set(ByVal value As String)
                If Me._patient_pty_id <> value Then
                    Me._patient_pty_id = value
                End If
            End Set
        End Property
        Public Property fid_ssn() As String
            Get
                Return Me._fid_ssn
            End Get
            Set(ByVal value As String)
                If Me._fid_ssn <> value Then
                    Me._fid_ssn = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property pre_cert_code() As String
            Get
                Return Me._pre_cert_code
            End Get
            Set(ByVal value As String)
                If Me._pre_cert_code <> value Then
                    Me._pre_cert_code = value
                End If
            End Set
        End Property
        Public Property sch_auth_date() As String
            Get
                Return Me._sch_auth_date
            End Get
            Set(ByVal value As String)
                If Me._sch_auth_date <> value Then
                    Me._sch_auth_date = value
                End If
            End Set
        End Property
        Public Property sch_surgery_date() As String
            Get
                Return Me._sch_surgery_date
            End Get
            Set(ByVal value As String)
                If Me._sch_surgery_date <> value Then
                    Me._sch_surgery_date = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class Party
        Private _LastName As String
        Private _FirstName As String
        Private _middle_initial As String
        Private _SSN As String
        Private _Member_Id As String
        Private _NPI As String
        Private _DOB As String
        Private _Suffix As String
        Private _MI As String
        Private _marital_status As String
        Private _gender As String
        Private _pty_name As String
        Private _pty_info As String
        Private _RowCount As Integer
        Private _PtyID As Integer
        Private _errMsg As String


        Public Property PtyID() As Integer
            Get
                Return Me._PtyID
            End Get
            Set(ByVal value As Integer)
                If Me._PtyID <> value Then
                    Me._PtyID = value
                End If
            End Set
        End Property
        Public Property pty_name() As String
            Get
                Return Me._pty_name
            End Get
            Set(ByVal value As String)
                If Me._pty_name <> value Then
                    Me._pty_name = value
                End If
            End Set
        End Property
        Public Property pty_info() As String
            Get
                Return Me._pty_info
            End Get
            Set(ByVal value As String)
                If Me._pty_info <> value Then
                    Me._pty_info = value
                End If
            End Set
        End Property
        Public Property DOB() As String
            Get
                Return Me._DOB
            End Get
            Set(ByVal value As String)
                If Me._DOB <> value Then
                    Me._DOB = value
                End If
            End Set
        End Property
        Public Property gender() As String
            Get
                Return Me._gender
            End Get
            Set(ByVal value As String)
                If Me._gender <> value Then
                    Me._gender = value
                End If
            End Set
        End Property
        Public Property marital_status() As String
            Get
                Return Me._marital_status
            End Get
            Set(ByVal value As String)
                If Me._marital_status <> value Then
                    Me._marital_status = value
                End If
            End Set
        End Property
        Public Property LastName() As String
            Get
                Return Me._LastName
            End Get
            Set(ByVal value As String)
                If Me._LastName <> value Then
                    Me._LastName = value
                End If
            End Set
        End Property
        Public Property middle_initial() As String
            Get
                Return Me._middle_initial
            End Get
            Set(ByVal value As String)
                If Me._middle_initial <> value Then
                    Me._middle_initial = value
                End If
            End Set
        End Property
        Public Property FirstName() As String
            Get
                Return Me._FirstName
            End Get
            Set(ByVal value As String)
                If Me._FirstName <> value Then
                    Me._FirstName = value
                End If
            End Set
        End Property
        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property
        Public Property Member_Id() As String
            Get
                Return Me._Member_Id
            End Get
            Set(ByVal value As String)
                If Me._Member_Id <> value Then
                    Me._Member_Id = value
                End If
            End Set
        End Property
        Public Property NPI() As String
            Get
                Return Me._NPI
            End Get
            Set(ByVal value As String)
                If Me._NPI <> value Then
                    Me._NPI = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property Suffix() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If (Me._Suffix <> value) Then
                    Me._Suffix = value
                End If
            End Set
        End Property
        Public Property MI() As String
            Get
                Return Me._MI
            End Get
            Set(ByVal value As String)
                If (Me._MI <> value) Then
                    Me._MI = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class
    Public Class Patient
        Private _PtyName As String
        Private _SSN As String
        Private _member_id As String
        Private _birth_date As String
        Private _ptyID As String
        Private _name As String
        Private _firstname As String
        Private _stu_id As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property PtyName() As String
            Get
                Return Me._PtyName
            End Get
            Set(ByVal value As String)
                If Me._PtyName <> value Then
                    Me._PtyName = value
                End If
            End Set
        End Property
        Public Property member_id() As String
            Get
                Return Me._member_id
            End Get
            Set(ByVal value As String)
                If Me._member_id <> value Then
                    Me._member_id = value
                End If
            End Set
        End Property
        Public Property SSN() As String
            Get
                Return Me._SSN
            End Get
            Set(ByVal value As String)
                If Me._SSN <> value Then
                    Me._SSN = value
                End If
            End Set
        End Property
        Public Property birth_date() As String
            Get
                Return Me._birth_date
            End Get
            Set(ByVal value As String)
                If Me._birth_date <> value Then
                    Me._birth_date = value
                End If
            End Set
        End Property
        Public Property PtyID() As String
            Get
                Return Me._ptyID
            End Get
            Set(ByVal value As String)
                If Me._ptyID <> value Then
                    Me._ptyID = value
                End If
            End Set
        End Property
        Public Property name() As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property
        Public Property firstname() As String
            Get
                Return Me._firstname
            End Get
            Set(ByVal value As String)
                If Me._firstname <> value Then
                    Me._firstname = value
                End If
            End Set
        End Property

        Public Property stu_id() As String
            Get
                Return Me._stu_id
            End Get
            Set(ByVal value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class UnAdjustedClaims
        Private _ClmHdrId As String
        Private _FrmTypId As String
        Private _PatientPtyId As String
        Private _PatientSSN As String
        Private _PatientMemberId As String
        Private _PatientLastName As String
        Private _ProviderLastName As String
        Private _ClaimRef As String
        Private _ProviderFirstName As String
        Private _ProviderSSN As String
        Private _ReceivedDate As String
        Private _errMsg As String
        Public Property ClmHdrId() As String
            Get
                Return Me._ClmHdrId
            End Get
            Set(ByVal value As String)
                If Me._ClmHdrId <> value Then
                    Me._ClmHdrId = value
                End If
            End Set
        End Property
        Public Property FrmTypId() As String
            Get
                Return Me._FrmTypId
            End Get
            Set(ByVal value As String)
                If Me._FrmTypId <> value Then
                    Me._FrmTypId = value
                End If
            End Set
        End Property
        Public Property ReceivedDate() As String
            Get
                Return Me._ReceivedDate
            End Get
            Set(ByVal value As String)
                If Me._ReceivedDate <> value Then
                    Me._ReceivedDate = value
                End If
            End Set
        End Property
        Public Property PatientPtyId() As String
            Get
                Return Me._PatientPtyId
            End Get
            Set(ByVal value As String)
                If Me._PatientPtyId <> value Then
                    Me._PatientPtyId = value
                End If
            End Set
        End Property
        Public Property PatientMemberId() As String
            Get
                Return Me._PatientMemberId
            End Get
            Set(ByVal value As String)
                If Me._PatientMemberId <> value Then
                    Me._PatientMemberId = value
                End If
            End Set
        End Property
        Public Property PatientSSN() As String
            Get
                Return Me._PatientSSN
            End Get
            Set(ByVal value As String)
                If Me._PatientSSN <> value Then
                    Me._PatientSSN = value
                End If
            End Set
        End Property
        Public Property PatientLastName() As String
            Get
                Return Me._PatientLastName
            End Get
            Set(ByVal value As String)
                If Me._PatientLastName <> value Then
                    Me._PatientLastName = value
                End If
            End Set
        End Property
        Public Property ProviderLastName() As String
            Get
                Return Me._ProviderLastName
            End Get
            Set(ByVal value As String)
                If Me._ProviderLastName <> value Then
                    Me._ProviderLastName = value
                End If
            End Set
        End Property
        Public Property ClaimRef() As String
            Get
                Return Me._ClaimRef
            End Get
            Set(ByVal value As String)
                If Me._ClaimRef <> value Then
                    Me._ClaimRef = value
                End If
            End Set
        End Property
        Public Property ProviderFirstName() As String
            Get
                Return Me._ProviderFirstName
            End Get
            Set(ByVal value As String)
                If Me._ProviderFirstName <> value Then
                    Me._ProviderFirstName = value
                End If
            End Set
        End Property
        Public Property ProviderSSN() As String
            Get
                Return Me._ProviderSSN
            End Get
            Set(ByVal value As String)
                If Me._ProviderSSN <> value Then
                    Me._ProviderSSN = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class ValidateZip
        Private _zip_start As String
        Private _zip_end As String
        Private _geo_zip_code As String
        Private _description As String
        Private _rvs_id As String
        Private _errMsg As String
        Public Property zip_start() As String
            Get
                Return Me._zip_start
            End Get
            Set(ByVal value As String)
                If Me._zip_start <> value Then
                    Me._zip_start = value
                End If
            End Set
        End Property
        Public Property zip_end() As String
            Get
                Return Me._zip_end
            End Get
            Set(ByVal value As String)
                If Me._zip_end <> value Then
                    Me._zip_end = value
                End If
            End Set
        End Property
        Public Property geo_zip_code() As String
            Get
                Return Me._geo_zip_code
            End Get
            Set(ByVal value As String)
                If Me._geo_zip_code <> value Then
                    Me._geo_zip_code = value
                End If
            End Set
        End Property
        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property
        Public Property rvs_id() As String
            Get
                Return Me._rvs_id
            End Get
            Set(ByVal value As String)
                If Me._rvs_id <> value Then
                    Me._rvs_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class IRSPayee
        Private _first_payee_name As String
        Private _second_payee_name As String
        Private _RowCount As Integer
        Private _PtyID As Integer
        Private _errMsg As String
        Private _irs_year As Integer
        Private _IRS_PAYEE_ID As Integer
        Private _payee_tin As String


        Public Property first_payee_name() As String
            Get
                Return Me._first_payee_name
            End Get
            Set(ByVal value As String)
                If Me._first_payee_name <> value Then
                    Me._first_payee_name = value
                End If
            End Set
        End Property
        Public Property second_payee_name() As String
            Get
                Return Me._second_payee_name
            End Get
            Set(ByVal value As String)
                If Me._second_payee_name <> value Then
                    Me._second_payee_name = value
                End If
            End Set
        End Property
        Public Property payee_tin() As String
            Get
                Return Me._payee_tin
            End Get
            Set(ByVal value As String)
                If Me._payee_tin <> value Then
                    Me._payee_tin = value
                End If
            End Set
        End Property
        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property irs_year() As Integer
            Get
                Return Me._irs_year
            End Get
            Set(ByVal value As Integer)
                If (Me._irs_year <> value) Then
                    Me._irs_year = value
                End If
            End Set
        End Property
        Public Property IRS_PAYEE_ID() As Integer
            Get
                Return Me._IRS_PAYEE_ID
            End Get
            Set(ByVal value As Integer)
                If Me._IRS_PAYEE_ID <> value Then
                    Me._IRS_PAYEE_ID = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    Public Class AssignedProvider
        Private _Name As String
        Private _FIRST_NAME As String
        Private _FID_SSN As String
        Private _RowCount As Integer
        Private _PTY_ID As Integer
        Private _errMsg As String

        Public Property PTY_ID() As Integer
            Get
                Return Me._PTY_ID
            End Get
            Set(ByVal value As Integer)
                If Me._PTY_ID <> value Then
                    Me._PTY_ID = value
                End If
            End Set
        End Property
        Public Property FID_SSN() As String
            Get
                Return Me._FID_SSN
            End Get
            Set(ByVal value As String)
                If Me._FID_SSN <> value Then
                    Me._FID_SSN = value
                End If
            End Set
        End Property
        Public Property NAME() As String
            Get
                Return Me._Name
            End Get
            Set(ByVal value As String)
                If Me._Name <> value Then
                    Me._Name = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
        Public Property FIRST_NAME() As String
            Get
                Return Me._FIRST_NAME
            End Get
            Set(ByVal value As String)
                If Me._FIRST_NAME <> value Then
                    Me._FIRST_NAME = value
                End If
            End Set
        End Property
    End Class
    Public Class ClaimHdrsDetails

        Private _frm_typ_code As String
        Private _frm_typ_id As Integer
        Private _frmDesc As String
        Private _org_usr_id As Integer
        Private _claim_color As String
        Private _errMsg As String


        Public Property frm_typ_code() As String
            Get
                Return Me._frm_typ_code
            End Get
            Set(ByVal value As String)
                If Me._frm_typ_code <> value Then
                    Me._frm_typ_code = value
                End If
            End Set
        End Property
        Public Property frm_typ_id() As Integer
            Get
                Return Me._frm_typ_id
            End Get
            Set(ByVal value As Integer)
                If Me._frm_typ_id <> value Then
                    Me._frm_typ_id = value
                End If
            End Set
        End Property
        Public Property frmDesc() As String
            Get
                Return Me._frmDesc
            End Get
            Set(ByVal value As String)
                If Me._frmDesc <> value Then
                    Me._frmDesc = value
                End If
            End Set
        End Property
        Public Property org_usr_id() As Integer
            Get
                Return Me._org_usr_id
            End Get
            Set(ByVal value As Integer)
                If Me._org_usr_id <> value Then
                    Me._org_usr_id = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

        Public Property claim_color() As String
            Get
                Return Me._claim_color
            End Get
            Set(ByVal value As String)
                If Me._claim_color <> value Then
                    Me._claim_color = value
                End If
            End Set
        End Property
    End Class
    Public Class ClaimRef
        Private _claim_ref As String
        Private _patientName As String
        Private _clm_hdr_id As String
        Private _frm_typ_code As String
        Private _RowCount As Integer
        Private _errMsg As String

        Public Property claim_ref() As String
            Get
                Return Me._claim_ref
            End Get
            Set(ByVal value As String)
                If Me._claim_ref <> value Then
                    Me._claim_ref = value
                End If
            End Set
        End Property

        Public Property patientName() As String
            Get
                Return Me._patientName
            End Get
            Set(ByVal value As String)
                If Me._patientName <> value Then
                    Me._patientName = value
                End If
            End Set
        End Property

        Public Property clm_hdr_id() As String
            Get
                Return Me._clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._clm_hdr_id <> value Then
                    Me._clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property frm_typ_code() As String
            Get
                Return Me._frm_typ_code
            End Get
            Set(ByVal value As String)
                If Me._frm_typ_code <> value Then
                    Me._frm_typ_code = value
                End If
            End Set
        End Property

        Public Property RowCount() As Integer
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As Integer)
                If (Me._RowCount <> value) Then
                    Me._RowCount = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me._errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg = value Then
                    Me._errMsg = value
                End If
            End Set
        End Property
    End Class

    ''Added by Madan on 11-16-2018 for clicking the accumulator image button 
    <WebMethod(EnableSession:=True)>
    Public Function GetAccumInfo(ByVal patient_pty_id As String)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            Dim query As String = " SELECT " &
                                            "  pp.first_name           PatientFirstName " &
                                            " , pp.name                 PatientLastName " &
                                            " , pp.fid_ssn                        PatientSSN " &
                                            " , pp.member_id            PatientMemberId" &
                                            " , pp.gender " &
                                            " , pp.marital_status " &
                                            " , TO_CHAR( pp.birth_date,'MM-dd-yyyy') birth_date " &
                            " FROM" &
                                            " parties                  pp       " &
                            " WHERE " &
                                            " pty_id= " & patient_pty_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("PatientFirstName").ToString + "|" + dr("PatientLastName").ToString + "|" + dr("PatientSSN").ToString + "|" + dr("gender").ToString +
                  "|" + dr("marital_status").ToString + "|" + dr("birth_date").ToString + "|" + dr("PatientMemberId").ToString
                dr.Close()
            Else
                result = "ERROR|NO_RECORD"
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' Added By Kavitha N on 02-07-2019  for Report Calling from ucClaimsEntry (imgRefView_OnClientClick())
    '''Added by Anusha on 04-May-2020 for Report Calling from ucClaimsEntry,ucClaimQuery
    <WebMethod(EnableSession:=True)>
    Public Function RunClaimsEntryReport(ByVal paramlist As String, ByVal trdxReportName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", trdxReportName, paramlist, "pdf")
        Return OutFileName
    End Function
    <WebMethod(EnableSession:=True)>
    Public Function RunInjuryReferralReport(ByVal paramlist As String, ByVal trdxReportName As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim ReportFileName, ErrMsg As OracleParameter
        Dim l_str As String()
        Dim IriId As Integer
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        l_str = paramlist.Split("+")
        IriId = l_str(1).Split("=")(1)
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        con.Open()
        cmd = New OracleCommand("ads_pkg.export_inj_ref_rpt", con)
        cmd.CommandType = Data.CommandType.StoredProcedure
        cmd.Parameters.Add("P_IRI_ID", OracleType.VarChar, 10).Value = IriId
        ReportFileName = New OracleParameter("P_OUT_FILE_NAME", OracleType.Char, 400)
        ReportFileName.Direction = Data.ParameterDirection.Output
        cmd.Parameters.Add(ReportFileName)
        ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 500)
        ErrMsg.Direction = Data.ParameterDirection.Output
        cmd.Parameters.Add(ErrMsg)
        cmd.ExecuteNonQuery()
        If ReportFileName.Value.ToString = "" Then
            OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", trdxReportName, paramlist, "pdf")
        Else
            OutFileName = ErrMsg.Value.ToString.Trim + "|" + ReportFileName.Value.ToString
        End If
        Return OutFileName
    End Function

    '' Added by Sangeetha K on 03-Sep-2019 - For updating Injury incident ID in Claim details
    <WebMethod(EnableSession:=True)>
    Public Function UpdClmDetinjID(ByVal InjuryID As String, ByVal clmDetID As String) As String
        Dim con As OracleConnection
        Dim cmd As New OracleCommand
        Dim l_Connstr As New ConnString
        con = New OracleConnection(l_Connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim result = "SUCCESS"
        Dim ErrMsg As OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()

            Dim Query As String = " BEGIN " &
                                        " UPDATE " &
                                                " claim_details " &
                                        " SET " &
                                                " inj_inc_id = :P_INJ_INC_ID " &
                                        " WHERE " &
                                                " clm_det_id= :P_CLM_DET_ID ; " &
                                        " :P_MESSAGE :='SUCCESS'; " &
                                " EXCEPTION " &
                                    " WHEN OTHERS THEN " &
                                    " :P_MESSAGE := 'ERROR IN UPDATING CLAIM DETAILS WITH INJURY ID - '|| SQLERRM ; " &
                                    " ROLLBACK; " &
                                " END; "

            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = InjuryID
            cmd.Parameters.Add("P_CLM_DET_ID", OracleType.Number, 10).Value = clmDetID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            result = ErrMsg.Value.ToString
        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    ' Added by ArunPrasad on 03-05-2020
    <WebMethod(EnableSession:=True)>
    Public Function GetDiagnosis(ByVal ClmHdrId As String, ByVal FrmTypCode As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of Diagnosis)
        Dim conDiag As New OracleConnection
        conDiag.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmdDiag As New OracleCommand
        Dim daDiag As New OracleDataAdapter
        Dim dsDiag As New DataSet()
        Dim diag As New Diagnosis
        Dim query As String = String.Empty
        Dim l_orderby As String
        Dim DiagList As New System.Collections.Generic.List(Of Diagnosis)


        If FrmTypCode = "HCFA" Or FrmTypCode = "SUPER" Or FrmTypCode = "MEDVIV" Then
            l_orderby = "dxCodeSeq"
        ElseIf FrmTypCode = "UB92" Then
            l_orderby = "dxTypId"
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, l_orderby, sortExpression)

        Try

            conDiag.Open()
            query = " SELECT * FROM ( " &
                                    " SELECT " &
                                            " q.* " &
                                             " , ROW_NUMBER() OVER (  " & sortExpression & " ) rows_count " &
                                    " FROM ( " &
                                            " SELECT " &
                                                    " cdd.entered_dx_code       enteredDxCode   " &
                                                    " , cdd.dx_code_sequence    dxCodeSeq       " &
                                                    " , dt.description          description     " &
                                                    " , dt.dx_typ_id            dxTypId         " &
                                                    " , dc.description          diagDescription " &
                                            " FROM " &
                                                    " claim_diagnosis_details       cdd                                          " &
                                                    " LEFT JOIN diagnosis_types     dt      ON ( dt.dx_typ_id = cdd.dx_typ_id )  " &
                                                    " LEFT JOIN diagnosis_codes     dc      ON ( dc.dx_id = cdd.dx_id )          " &
                                            " WHERE " &
                                                    " cdd.clm_hdr_id = " & ClmHdrId &
                                            " ORDER BY " &
                                                    l_orderby &
                                    " ) q  WHERE  1 = 1 " &
                                " ) "

            cmdDiag = New OracleCommand(query, conDiag)
            daDiag.SelectCommand = cmdDiag
            daDiag.Fill(dsDiag)

            For Each drDiag As DataRow In dsDiag.Tables(0).Rows
                diag = New Diagnosis
                diag.dxCodeSeq = drDiag("dxCodeSeq").ToString
                diag.description = drDiag("description").ToString
                diag.enteredDxCode = drDiag("enteredDxCode").ToString
                diag.diagDescription = drDiag("diagDescription").ToString
                diag.rows_count = drDiag("rows_count")
                diag.ErrMsg = "SUCCESS"
                DiagList.Add(diag)
            Next

        Catch ex As Exception
            diag = New Diagnosis
            diag.ErrMsg = ex.Message.ToString
            DiagList.Add(diag)
        Finally
            dsDiag.Clear()
            daDiag.Dispose()
            cmdDiag.Dispose()
            conDiag.Close()
        End Try
        Return DiagList

    End Function
    Public Class Diagnosis

        Private _dxCodeSeq As String
        Private _description As String
        Private _enteredDxCode As String
        Private _diagDescription As String
        Private _rows_count As Integer
        Private _errMsg As String

        Public Property dxCodeSeq() As String
            Get
                Return Me._dxCodeSeq
            End Get
            Set(ByVal value As String)
                If Me._dxCodeSeq <> value Then
                    Me._dxCodeSeq = value
                End If
            End Set
        End Property

        Public Property description() As String
            Get
                Return Me._description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property diagDescription() As String
            Get
                Return Me._diagDescription
            End Get
            Set(ByVal value As String)
                If Me._diagDescription <> value Then
                    Me._diagDescription = value
                End If
            End Set
        End Property

        Public Property enteredDxCode() As String
            Get
                Return Me._enteredDxCode
            End Get
            Set(ByVal value As String)
                If Me._enteredDxCode <> value Then
                    Me._enteredDxCode = value
                End If
            End Set
        End Property

        Public Property rows_count() As Integer
            Get
                Return Me._rows_count
            End Get
            Set(ByVal value As Integer)
                If (Me._rows_count <> value) Then
                    Me._rows_count = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
                End If
            End Set
        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetACHAgreements(ByVal irsPayID As String, ByVal bnkAccID As String, ByVal sortExpression As String, ByVal filterExpressionlist As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ACHAgreements)
        Dim ACHAgrCon As New OracleConnection
        ACHAgrCon.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim ACHAgrListCmd As New OracleCommand
        Dim daACHAgr As New OracleDataAdapter
        Dim dsACHAgr As New DataSet()
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim ACHAgrList As New System.Collections.Generic.List(Of ACHAgreements)
        Dim ACHAgreements As New ACHAgreements
        Dim ACHAgrQuery As String = String.Empty

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "ach_agr_id DESC", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionlist
            If expression.FieldName = "effective_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "termination_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            filterExp = wsBackStage.GetFilterExpression(expression)

            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp.ToUpper
            End If
        Next

        Try
            ACHAgrCon.Open()
            ACHAgrQuery = " SELECT                                                                              " &
                          "         q.*                                                                         " &
                          "                  , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum                " &
                          "                  , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count                   " &
                          "           FROM(                                                                     " &
                          "              SELECT                                                                 " &
                          "                  ach_agr_id                                                         " &
                          "                  , bank_name                                                        " &
                          "                  , account_type                                                     " &
                          "                  , routing_number                                                   " &
                          "                  , account_number                                                   " &
                          "                  , tax_id                                                           " &
                          "                  , effective_date       effective_date                              " &
                          "                  , termination_date     termination_date	                        " &
                          "                  , bank_street_address                                              " &
                          "                  , bank_city                                                        " &
                          "                  , bank_state                                                       " &
                          "                  , bank_zip                                                         " &
                          "                  , bank_phone_num                                                   " &
                          "                  , bank_contact_person                                              " &
                          "                  , contact_person       contact                                     " &
                          "                  , contact_email                                                    " &
                          "                  , contact_phone_num                                                " &
                          "                  , comments	                                                        " &
                          "               FROM                                                                  " &
                          "                   ach_agreements                                                    " &
                          "              WHERE                                                                  " &
                          "                 :P_IRS_PAYEE_ID IS NOT NULL AND irs_payee_id = :P_IRS_PAYEE_ID      " &
                          "                 OR :P_BNK_ACC_ID  IS NOT NULL AND bnk_acc_id = :P_BNK_ACC_ID        " &
                          "          ) q  WHERE  1 = 1 " & l_filterExpression.ToUpper


            ACHAgrListCmd = New OracleCommand(ACHAgrQuery, ACHAgrCon)
            ACHAgrListCmd.CommandType = Data.CommandType.Text
            ACHAgrListCmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(bnkAccID = "", DBNull.Value, bnkAccID)
            ACHAgrListCmd.Parameters.Add("P_IRS_PAYEE_ID", OracleType.Number, 10).Value = IIf(irsPayID = "", DBNull.Value, irsPayID)
            daACHAgr.SelectCommand = ACHAgrListCmd
            daACHAgr.Fill(dsACHAgr)

            For Each drACHAgr As DataRow In dsACHAgr.Tables(0).Rows

                ACHAgreements = New ACHAgreements
                ACHAgreements.ach_agr_id = drACHAgr("ach_agr_id").ToString
                ACHAgreements.bank_name = drACHAgr("bank_name").ToString
                ACHAgreements.account_type = drACHAgr("account_type").ToString
                ACHAgreements.routing_number = drACHAgr("routing_number").ToString
                ACHAgreements.account_number = drACHAgr("account_number").ToString
                ACHAgreements.tax_id = drACHAgr("tax_id").ToString
                ACHAgreements.effective_date = Format(drACHAgr("effective_date"), "MM-dd-yyyy")
                If drACHAgr("termination_date").ToString <> "" Then
                    ACHAgreements.termination_date = Format(drACHAgr("termination_date"), "MM-dd-yyyy")
                Else
                    ACHAgreements.termination_date = ""
                End If
                ACHAgreements.bank_street_address = drACHAgr("bank_street_address").ToString
                ACHAgreements.bank_city = drACHAgr("bank_city").ToString
                ACHAgreements.bank_state = drACHAgr("bank_state").ToString
                ACHAgreements.bank_zip = drACHAgr("bank_zip").ToString
                ACHAgreements.bank_phone_num = drACHAgr("bank_phone_num").ToString
                ACHAgreements.bank_contact_person = drACHAgr("bank_contact_person").ToString
                ACHAgreements.contact = drACHAgr("contact").ToString
                ACHAgreements.contact_email = drACHAgr("contact_email").ToString
                ACHAgreements.contact_phone_num = drACHAgr("contact_phone_num").ToString
                ACHAgreements.comments = drACHAgr("comments").ToString
                ACHAgreements.ErrMsg = "SUCCESS"
                ACHAgrList.Add(ACHAgreements)
            Next
        Catch ex As Exception
            ACHAgreements = New ACHAgreements
            ACHAgreements.ErrMsg = ex.Message.ToString.Replace("""", "'")
            ACHAgrList.Add(ACHAgreements)
        Finally
            dsACHAgr.Clear()
            daACHAgr.Dispose()
            ACHAgrListCmd.Dispose()
            ACHAgrCon.Close()
        End Try
        Return ACHAgrList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function InsertUpdDelACHAgreement(ByVal mode As String, ByVal achAgrid As String, ByVal irsPayeeID As String, ByVal bnkAccId As String, ByVal bankName As String, ByVal accType As String, ByVal routingNumber As String, ByVal accNumber As String, ByVal taxID As String, ByVal effectiveDate As String, ByVal terminationDate As String, ByVal bankAddress As String, ByVal bankCity As String, ByVal bankState As String, ByVal bankZip As String, ByVal phoneNum As String, ByVal contact As String, ByVal contactName As String, ByVal email As String, ByVal provNum As String, ByVal comments As String) As String
        Dim ErrMsg, ach_agr_id As New OracleParameter
        Dim con As New OracleConnection(New ConnString().GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim retVal As String = "0"
        Dim returnValue As String = "0"
        Dim Query As String = ""
        Try
            If mode = "DELETE" Then
                con.Open()
                If achAgrid <> "" Then
                    Query = " SELECT COUNT (*) FROM attachments WHERE ach_agr_id = :P_ACH_AGR_ID  "
                    cmd = New OracleCommand(Query, con)
                    cmd.Parameters.Add("P_ACH_AGR_ID", OracleType.Number, 10).Value = achAgrid
                    retVal = cmd.ExecuteScalar

                    Query = " SELECT COUNT(*) FROM era_transactions WHERE cli_ach_agr_id = :P_ACH_AGR_ID OR prov_ach_agr_id = :P_ACH_AGR_ID  "
                    cmd = New OracleCommand(Query, con)
                    cmd.Parameters.Add("P_ACH_AGR_ID", OracleType.Number, 10).Value = achAgrid
                    returnValue = cmd.ExecuteScalar
                End If
            End If
        Catch ex As Exception
            retVal = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        If Not (retVal <> "0" Or returnValue <> "0") Then
            Try
                con.Open()
                cmd = New OracleCommand("EFT_PKG.MNG_ACH_AGREEMENTS", con)
                cmd.CommandType = Data.CommandType.StoredProcedure
                cmd.Parameters.Add("P_IRS_PAYEE_ID", OracleType.Number, 10).Value = IIf(irsPayeeID = "", DBNull.Value, irsPayeeID)
                cmd.Parameters.Add("P_BNK_ACC_ID", OracleType.Number, 10).Value = IIf(bnkAccId = "", DBNull.Value, bnkAccId)
                cmd.Parameters.Add("P_BANK_NAME", OracleType.VarChar, 40).Value = bankName.ToUpper
                cmd.Parameters.Add("P_ACCOUNT_TYPE", OracleType.VarChar, 10).Value = accType
                cmd.Parameters.Add("P_ROUTING_NUMBER", OracleType.VarChar, 20).Value = routingNumber
                cmd.Parameters.Add("P_ACCOUNT_NUMBER", OracleType.VarChar, 20).Value = accNumber.ToUpper
                cmd.Parameters.Add("P_TAX_ID", OracleType.VarChar, 12).Value = taxID.ToUpper
                cmd.Parameters.Add("P_BANK_STREET_ADDRESS", OracleType.VarChar, 60).Value = IIf(bankAddress = "", DBNull.Value, bankAddress.ToUpper)
                cmd.Parameters.Add("P_BANK_CITY", OracleType.VarChar, 30).Value = IIf(bankCity = "", DBNull.Value, bankCity.ToUpper)
                cmd.Parameters.Add("P_BANK_STATE", OracleType.VarChar, 2).Value = IIf(bankState = "", DBNull.Value, bankState.ToUpper)
                cmd.Parameters.Add("P_BANK_ZIP", OracleType.VarChar, 10).Value = IIf(bankZip = "", DBNull.Value, bankZip.ToUpper)
                cmd.Parameters.Add("P_BANK_PHONE_NUM", OracleType.VarChar, 60).Value = IIf(phoneNum = "", DBNull.Value, phoneNum)
                cmd.Parameters.Add("P_BANK_CONTACT_PERSON", OracleType.VarChar, 40).Value = IIf(contact = "", DBNull.Value, contact.ToUpper)
                cmd.Parameters.Add("P_CONTACT_PERSON", OracleType.VarChar, 40).Value = IIf(contactName = "", DBNull.Value, contactName.ToUpper)
                cmd.Parameters.Add("P_CONTACT_EMAIL", OracleType.VarChar, 60).Value = IIf(email = "", DBNull.Value, email.ToUpper)
                cmd.Parameters.Add("P_CONTACT_PHONE_NUM", OracleType.VarChar, 60).Value = IIf(provNum = "", DBNull.Value, provNum)
                cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 4000).Value = IIf(comments = "", DBNull.Value, comments)
                cmd.Parameters.Add("P_MODE", OracleType.VarChar).Value = mode
                If effectiveDate = Nothing Then
                    cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = effectiveDate
                End If
                If terminationDate = Nothing Then
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
                Else
                    cmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = terminationDate
                End If
                ach_agr_id = New OracleParameter("P_ACH_AGR_ID", OracleType.Number, 10)
                ach_agr_id.Direction = ParameterDirection.InputOutput
                ach_agr_id.Value = IIf(achAgrid <> "", achAgrid, DBNull.Value)
                cmd.Parameters.Add(ach_agr_id)
                ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 4000)
                ErrMsg.Direction = Data.ParameterDirection.Output
                cmd.Parameters.Add(ErrMsg)
                cmd.ExecuteNonQuery()
                If ErrMsg.Value.ToString.Trim = "SUCCESS" Then
                    retVal = "SUCCESS"
                Else
                    retVal = ErrMsg.Value
                End If
            Catch ex As Exception
                retVal = ex.Message.ToString.Replace("""", "'")
            Finally
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return retVal + "|" + returnValue
    End Function

    Public Class ACHAgreements
        Private _ach_agr_id As String
        Private _bank_name As String
        Private _account_type As String
        Private _routing_number As String
        Private _account_number As String
        Private _tax_id As String
        Private _effective_date As String
        Private _termination_date As String
        Private _bank_street_address As String
        Private _bank_city As String
        Private _bank_zip As String
        Private _bank_state As String
        Private _bank_phone_num As String
        Private _bank_contact_person As String
        Private _contact As String
        Private _contact_email As String
        Private _contact_phone_num As String
        Private _comments As String
        Private _ErrMsg As String
        Public Property ach_agr_id() As String
            Get
                Return Me._ach_agr_id
            End Get
            Set(ByVal value As String)
                If Me._ach_agr_id <> value Then
                    Me._ach_agr_id = value
                End If
            End Set
        End Property
        Public Property bank_name() As String
            Get
                Return Me._bank_name
            End Get
            Set(ByVal value As String)
                If Me._bank_name <> value Then
                    Me._bank_name = value
                End If
            End Set
        End Property
        Public Property account_type() As String
            Get
                Return Me._account_type
            End Get
            Set(ByVal value As String)
                If Me._account_type <> value Then
                    Me._account_type = value
                End If
            End Set
        End Property
        Public Property routing_number() As String
            Get
                Return Me._routing_number
            End Get
            Set(ByVal value As String)
                If Me._routing_number <> value Then
                    Me._routing_number = value
                End If
            End Set
        End Property
        Public Property account_number() As String
            Get
                Return Me._account_number
            End Get
            Set(ByVal value As String)
                If Me._account_number <> value Then
                    Me._account_number = value
                End If
            End Set
        End Property
        Public Property tax_id() As String
            Get
                Return Me._tax_id
            End Get
            Set(ByVal value As String)
                If Me._tax_id <> value Then
                    Me._tax_id = value
                End If
            End Set
        End Property
        Public Property effective_date() As String
            Get
                Return Me._effective_date
            End Get
            Set(ByVal value As String)
                If (Me._effective_date <> value) Then
                    Me._effective_date = value
                End If
            End Set
        End Property
        Public Property termination_date() As String
            Get
                Return Me._termination_date
            End Get
            Set(ByVal value As String)
                If (Me._termination_date <> value) Then
                    Me._termination_date = value
                End If
            End Set
        End Property
        Public Property bank_street_address() As String
            Get
                Return Me._bank_street_address
            End Get
            Set(ByVal value As String)
                If (Me._bank_street_address <> value) Then
                    Me._bank_street_address = value
                End If
            End Set
        End Property
        Public Property bank_city() As String
            Get
                Return Me._bank_city
            End Get
            Set(ByVal value As String)
                If (Me._bank_city <> value) Then
                    Me._bank_city = value
                End If
            End Set
        End Property
        Public Property bank_zip() As String
            Get
                Return Me._bank_zip
            End Get
            Set(ByVal value As String)
                If (Me._bank_zip <> value) Then
                    Me._bank_zip = value
                End If
            End Set
        End Property
        Public Property bank_state() As String
            Get
                Return Me._bank_state
            End Get
            Set(ByVal value As String)
                If (Me._bank_state <> value) Then
                    Me._bank_state = value
                End If
            End Set
        End Property
        Public Property bank_phone_num() As String
            Get
                Return Me._bank_phone_num
            End Get
            Set(ByVal value As String)
                If (Me._bank_phone_num <> value) Then
                    Me._bank_phone_num = value
                End If
            End Set
        End Property
        Public Property bank_contact_person() As String
            Get
                Return Me._bank_contact_person
            End Get
            Set(ByVal value As String)
                If (Me._bank_contact_person <> value) Then
                    Me._bank_contact_person = value
                End If
            End Set
        End Property
        Public Property contact() As String
            Get
                Return Me._contact
            End Get
            Set(ByVal value As String)
                If (Me._contact <> value) Then
                    Me._contact = value
                End If
            End Set
        End Property
        Public Property contact_email() As String
            Get
                Return Me._contact_email
            End Get
            Set(ByVal value As String)
                If (Me._contact_email <> value) Then
                    Me._contact_email = value
                End If
            End Set
        End Property
        Public Property contact_phone_num() As String
            Get
                Return Me._contact_phone_num
            End Get
            Set(ByVal value As String)
                If (Me._contact_phone_num <> value) Then
                    Me._contact_phone_num = value
                End If
            End Set
        End Property
        Public Property comments() As String
            Get
                Return Me._comments
            End Get
            Set(ByVal value As String)
                If (Me._comments <> value) Then
                    Me._comments = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
            Get
                Return _ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
End Class