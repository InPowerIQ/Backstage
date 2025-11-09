'=====================================================================================
'' Purpose : Injury Pre Auth Queue Response

''   Who                    When                    What  
'' ----------              -----------             -------
'' Jeyashree               17-Sep-2015             Initial
''
'' Balkis                  17-Sep-2015             Modified getInfo,SavePreAuthResp function
''
'' Jeyashree               18-Sep-2015             Modified getInfo,SavePreAuthResp function
''
'' Balkis                  21-Sep-15               Added GetPreviousPreAuthInfo function.
''
'' Jeyashree               23-Sep-2015             Modified getInfo, added CheckAccMgrUser function
''
'' Jeyashree               24-Sep-2015             Modified getInfo to get provider npi and provider name
''
'' Jeyashree               28-Sep-2015             Added GetCarrierWebsite for carrier website
''
'' KKSri                   02-Oct-2015             For ICD10 display
''
'' Jeyashree               15-Oct-2015             Added Caller in reponse history
'' 
'' Jeyashree               13-Nov-2015             Delete flag = 'N' records alone taken for InsuranceDetails.
'' 
'' Jeyashree               26-Feb-2016             Chagned query to get hc_npi and hc_tin
''
'' Kavikumar               17-Mar-2016             Added ComboBox Query(DX Codes,CPT Codes,Modifiers) and Maped Codes for Grid
''
'' Saranya R               10-Oct-2016             Modified SavePreAuthResp function (Checked DBNull condition for P_STU_INS_INFO_ID Parameter)
''
'' Poorna K                28-May-2018             Modified sortExpression condition in GetResponseType().
''
'' Rajaganapathy           26-Dec-2018             Added GetInjuryInfo function(Report Calling).
'' ,K.Jusmitha                                     Modified Queries for PreAuth Changes.
''                                                 Added New functions for ManagePreAuthorization page. 
''
''Saranya R               11-Feb-2019              Query Changed in getInfo, MngStuCarInfoDtls, MngViewPreAuthInfo(Dx Codes are populated from Injury Details) 
''
''Saranya R               12-Feb-2019              Query Changed in getInfo, MngStuCarInfoDtls, MngViewPreAuthInfo(To consider only billable CPT codes)
''
'' P.RajaGanapathy        18-Feb-2019              Added Fax, Mail and Attachments option.
''
'' P.RajaGanapathy        09-Apr-2019              Change in getInfo Query,Made changes For Attestation Providers.
''
'' Madhumitha M           17-Jul-2019              Added 5 Parameters(P_CONTACT_NAME,P_START_DATE_AUTH,P_PENDING_AUTH_NUMBER,P_REQ_VISIT_COUNT,P_SHOW_COVERSHEET_FLAG) for PreAuth Coversheet in SavePreAuthResp.                                             
''                                                 Added GetCoverSheetCount webmethod.
''                                                 Modified GetInjuryInfo function to RunCoverSheetReport function(Report Calling).
''
'' Madhumitha M           12-Sep-2019              Added ExportPreauthAttachment,GetPreauthAttachmentType Method for getting Group Logo in Coversheet.
''                                                 Added P_GRP_IMAGE Parameter for getting Group Logo in Coversheet.
''
'' Poorna K               10-Dec-2019              Added additional parameter(P_FILE_NAME_XML) to save attachments for each response in SavePreAuthResp.
''
'' KKSri                  25-Mar-2020              Change datatype from 'varchar' to char for oracleparameters with OUTPUT
''
'==================================================================================================================================================================================================================


Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports System.IO
Imports ReportsWS


' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")>
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)>
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()>
Public Class wsPreAuthQueue
    Inherits System.Web.Services.WebService

    <WebMethod(EnableSession:=True)>
    Public Function getInfo(ByVal adspreautquetxnid As String, ByVal stuid As String) As System.Collections.Generic.List(Of PreAuthList)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Validateda As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet
        Dim list As New System.Collections.Generic.List(Of PreAuthList)()

        Try
            Dim counter As Integer = 0
            Dim l_querystr As String
            l_querystr = " SELECT " &
                                  " ( SELECT " &
                                             " COUNT(*) " &
                                      " FROM " &
                                             " injury_incidents      inj_inc " &
                                             " JOIN students	     stu 	        ON (inj_inc.stu_id = stu.stu_id) " &
                                             " JOIN groups	         grp	        ON (stu.grp_id = grp.grp_id) " &
                                             " JOIN pm_resources     pr	            ON (pr.grp_id = grp.grp_id)" &
                                     " WHERE " &
                                             " pr.pre_auth_att_prov_flag = 'Y' " &
                                             " AND inj_inc.inj_inc_id = apaqt.inj_inc_id " &
                                             " )	                                         prov_count " &
                                " , ( SELECT " &
                                             " COUNT(*) " &
                                      " FROM " &
                                             " attachments           att " &
                                             " JOIN attachment_types at  ON ( at.att_typ_id = att.att_typ_id AND at.att_typ_code = 'ADS_AOB' ) " &
                                             " JOIN students         s   ON  ( s.pty_id = att.pty_id )  " &
                                     " WHERE " &
                                             " s.stu_id = " & stuid &
                                             ") AOB_count " &
                                 " ,ii.stu_id " &
                                 " , (SELECT hc.hc_npi FROM health_centers hc WHERE hc.grp_id = gabi.grp_id AND hc.athletic_billing_center_flag = 'Y' )  GNPI" &
                                 " , (SELECT name FROM groups WHERE grp_id = gabi.grp_id )      GNAME" &
                                 " , sii.group_number                                           GRPNUM" &
                                 " , (SELECT hc.hc_tin FROM health_centers hc WHERE hc.grp_id = gabi.grp_id AND hc.athletic_billing_center_flag = 'Y' )  GRPTIN " &
                                 " , ads_pre_auth_pkg.get_cue_prov_name(ii.billing_pm_res_id, gabi.grp_id, gabi.bill_through_amd_flag,sii.ins_car_id, sii.pm_ins_car_id)         provider_name_npi " &
                                 " , (SELECT TRIM(name)  " &
                                        " || DECODE(suffix, NULL, NULL, ' ' || trim(suffix) )   " &
                                        " || DECODE(first_name, null, '', ', ')   " &
                                        " || TRIM(first_name )  " &
                                        " || DECODE(middle_initial, NULL, NULL, ' ' || trim(middle_initial))	 " &
                                    " FROM parties WHERE pty_id = stu.pty_id)                                            student_name   " &
                                 " , TO_CHAR((SELECT birth_date FROM parties WHERE pty_id = stu.pty_id), 'MM-DD-YYYY')   student_dob " &
                                 " , NVL(pic.vivature_payer_desc, ic.carrier_name)                                       carrier_name " &
                                 " , sii.policy_number                                                                   policyNum	 " &
                                 " , stu.student_id                                                                      studentID " &
                                 " , sii.primary_ssn_id	                                                                 pssn" &
                                 " , sii.primary_insured_name||', '|| sii.primary_insured_first_name                     SubscriberName" &
                                 " , DECODE(pic.pm_ins_car_id, NULL, ic.med_rec_fax, pic.med_rec_fax )                   med_rec_fax    " &
                                 " , DECODE(pic.pm_ins_car_id, NULL, ic.address_1,   pic.address_1 )                     Address1       " &
                                 " , DECODE(pic.pm_ins_car_id, NULL, ic.address_2,   pic.address_2 )                     Address2       " &
                                 " , DECODE(pic.pm_ins_car_id, NULL, ic.city     ,   pic.city )                          city           " &
                                 " , DECODE(pic.pm_ins_car_id, NULL, ic.state    ,   pic.addr_state )                    state          " &
                                 " , DECODE(pic.pm_ins_car_id, NULL, ic.zip      ,   pic.zip )                           zip            " &
                                 " , COALESCE " &
                                         " ( " &
                                          " DECODE(gabi.bill_through_amd_flag, 'Y'   " &
                                           " , (SELECT pre_auth_phone FROM insurance_carriers WHERE ins_car_id = sii.ins_car_id)   " &
                                           " , (SELECT pre_auth_phone FROM pm_insurance_carriers WHERE pm_ins_car_id = sii.pm_ins_car_id)   " &
                                          " ) " &
                                          " , sii.pre_auth_phone  " &
                                          " , DECODE(gabi.bill_through_amd_flag, 'Y'   " &
                                           " , (SELECT benefit_phone FROM insurance_carriers WHERE ins_car_id = sii.ins_car_id)   " &
                                           " , (SELECT benefit_phone FROM pm_insurance_carriers WHERE pm_ins_car_id = sii.pm_ins_car_id)   " &
                                           " ) " &
                                          " , sii.carrier_phone " &
                                         " )                                                                        pre_auth_phone " &
                                 " , TO_CHAR(ii.injury_date, 'MM-DD-YYYY')	                                        injury_date " &
                                 " , TO_CHAR(apaqt.outbound_req_date, 'MM-DD-YYYY')	                                outbound_req_date " &
                                 " , (SELECT  " &
                                        " LISTAGG(ecs_pkg.get_icd_code(inj_dtl_id, GREATEST(ecs_pkg.icd10_eff_date, ii.injury_date)), ', ') WITHIN GROUP (ORDER BY inj_dtl_id)  " &
                                    " FROM  " &
                                        " injury_details " &
                                        " WHERE " &
                                             " inj_inc_id = apaqt.inj_inc_id  " &
                                " )                                dx_codes " &
                                " , ( " &
                                        " SELECT  " &
                                            " LISTAGG(cpt_code, ', ') WITHIN GROUP (ORDER BY cpt_code)   " &
                                        " FROM  " &
                                        " ( " &
                                            " SELECT " &
                                                " DISTINCT cpt_code " &
                                            " FROM " &
                                                " doctor_orders do  " &
                                                " JOIN doctor_order_details dod ON (dod.doc_order_id = do.doc_order_id) " &
                                                " JOIN treatments t ON (t.trmt_mod_id = dod.trmt_mod_id AND t.billable_flag = 'Y') " &
                                            " WHERE " &
                                                " do.inj_inc_id = apaqt.inj_inc_id " &
                                        " ) " &
                                    " )  cpt_codes  " &
                        " FROM " &
                             " ads_pre_auth_queue_txns          apaqt " &
                             " JOIN injury_incidents			ii      On  (ii.inj_inc_id = apaqt.inj_inc_id ) " &
                             " JOIN students				    stu	    On  (stu.stu_id = ii.stu_id) " &
                             " JOIN group_amd_billing_info	    gabi    On  (gabi.grp_id = stu.grp_id) " &
                             " JOIN student_insurance_info      sii     On  (sii.stu_ins_info_id = apaqt.stu_ins_info_id )  " &
                             " LEFT JOIN insurance_carriers	    ic	    On	(ic.ins_car_id = sii.ins_car_id  ) " &
                             " LEFT JOIN pm_insurance_carriers  pic 	On	( pic.pm_ins_car_id = sii.pm_ins_car_id And gabi.bill_through_amd_flag = 'N' ) " &
                        " WHERE " &
                            " apaqt.ads_pre_aut_que_txn_id = " & adspreautquetxnid

            Dim command As New OracleCommand(l_querystr, con)
            con.Open()
            Validateda = New OracleDataAdapter(command)
            Validateda.Fill(Validateds)

            For Each Validatedr As DataRow In Validateds.Tables(0).Rows
                Dim PreAuthDetails As New PreAuthList()

                PreAuthDetails._carrier_name = Validatedr.Item("carrier_name").ToString
                PreAuthDetails._GNAME = Validatedr.Item("GNAME").ToString
                PreAuthDetails._pre_auth_phone = Validatedr.Item("pre_auth_phone").ToString
                PreAuthDetails._policyNum = Validatedr.Item("policyNum").ToString
                PreAuthDetails._GNPI = Validatedr.Item("GNPI").ToString
                PreAuthDetails._provider_name_npi = Validatedr.Item("provider_name_npi").ToString
                PreAuthDetails._student_name = Validatedr.Item("student_name").ToString
                PreAuthDetails._student_dob = Validatedr.Item("student_dob").ToString
                PreAuthDetails._studentID = Validatedr.Item("studentID").ToString
                PreAuthDetails._injury_date = Validatedr.Item("injury_date").ToString
                PreAuthDetails._outbound_req_date = Validatedr.Item("outbound_req_date").ToString
                PreAuthDetails._dx_codes = Validatedr.Item("dx_codes").ToString
                PreAuthDetails._cpt_codes = Validatedr.Item("cpt_codes").ToString
                PreAuthDetails._SubscriberName = Validatedr.Item("SubscriberName").ToString
                PreAuthDetails._pssn = Validatedr.Item("pssn").ToString
                PreAuthDetails._GRPNUM = Validatedr.Item("GRPNUM").ToString
                PreAuthDetails._GRPTIN = Validatedr.Item("GRPTIN").ToString

                PreAuthDetails._med_rec_fax = Validatedr.Item("med_rec_fax").ToString
                PreAuthDetails._Address1 = Validatedr.Item("Address1").ToString
                PreAuthDetails._Address2 = Validatedr.Item("Address2").ToString
                PreAuthDetails._city = Validatedr.Item("city").ToString
                PreAuthDetails._state = Validatedr.Item("state").ToString
                PreAuthDetails._zip = Validatedr.Item("zip").ToString
                PreAuthDetails._prov_count = Validatedr.Item("prov_count").ToString
                PreAuthDetails._aob_count = Validatedr.Item("AOB_count").ToString
                list.Add(PreAuthDetails)
            Next

        Catch ex As Exception
            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally

            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return list
    End Function
    Public Class PreAuthList
        Private pre_auth_phone, carrier_name, provider_name_npi, policyNum, GNPI, GRPTIN, GNAME, GRPNUM, SubscriberName, adspreauthid, pssn, provider_npi, provider_name,
            student_name, student_dob, studentID, injury_date, dx_codes, cpt_codes, authorizationNumber, referralNumber, referenceNumber, visitCount, dx_code, cpt_code,
            med_rec_fax, Address1, Address2, city, state, zip, outbound_req_date, prov_count, aob_count As String
        Public Property _authorizationNumber() As String
            Get
                Return Me.authorizationNumber
            End Get

            Set(ByVal value As String)
                If (Me.authorizationNumber <> value) Then
                    Me.authorizationNumber = value
                End If
            End Set

        End Property
        Public Property _referralNumber() As String
            Get
                Return Me.referralNumber
            End Get

            Set(ByVal value As String)
                If (Me.referralNumber <> value) Then
                    Me.referralNumber = value
                End If
            End Set

        End Property
        Public Property _referenceNumber() As String
            Get
                Return Me.referenceNumber
            End Get

            Set(ByVal value As String)
                If (Me.referenceNumber <> value) Then
                    Me.referenceNumber = value
                End If
            End Set

        End Property
        Public Property _visitCount() As String
            Get
                Return Me.visitCount
            End Get

            Set(ByVal value As String)
                If (Me.visitCount <> value) Then
                    Me.visitCount = value
                End If
            End Set

        End Property
        Public Property _dx_code() As String
            Get
                Return Me.dx_code
            End Get

            Set(ByVal value As String)
                If (Me.dx_code <> value) Then
                    Me.dx_code = value
                End If
            End Set

        End Property
        Public Property _cpt_code() As String
            Get
                Return Me.cpt_code
            End Get

            Set(ByVal value As String)
                If (Me.cpt_code <> value) Then
                    Me.cpt_code = value
                End If
            End Set

        End Property
        Public Property _adspreauthid() As String
            Get
                Return Me.adspreauthid
            End Get

            Set(ByVal value As String)
                If (Me.adspreauthid <> value) Then
                    Me.adspreauthid = value
                End If
            End Set

        End Property
        Public Property _provider_name_npi() As String
            Get
                Return Me.provider_name_npi
            End Get

            Set(ByVal value As String)
                If (Me.provider_name_npi <> value) Then
                    Me.provider_name_npi = value
                End If
            End Set

        End Property

        Public Property _GRPTIN() As String
            Get
                Return Me.GRPTIN
            End Get

            Set(ByVal value As String)
                If (Me.GRPTIN <> value) Then
                    Me.GRPTIN = value
                End If
            End Set

        End Property

        Public Property _GRPNUM() As String
            Get
                Return Me.GRPNUM
            End Get

            Set(ByVal value As String)
                If (Me.GRPNUM <> value) Then
                    Me.GRPNUM = value
                End If
            End Set

        End Property

        Public Property _pre_auth_phone() As String
            Get
                Return Me.pre_auth_phone
            End Get

            Set(ByVal value As String)
                If (Me.pre_auth_phone <> value) Then
                    Me.pre_auth_phone = value
                End If

            End Set

        End Property

        Public Property _carrier_name() As String
            Get
                Return Me.carrier_name
            End Get

            Set(ByVal value As String)
                If (Me.carrier_name <> value) Then
                    Me.carrier_name = value
                End If

            End Set

        End Property

        Public Property _policyNum() As String
            Get
                Return Me.policyNum
            End Get

            Set(ByVal value As String)
                If (Me.policyNum <> value) Then
                    Me.policyNum = value
                End If

            End Set

        End Property

        Public Property _GNPI() As String
            Get
                Return Me.GNPI
            End Get

            Set(ByVal value As String)
                If (Me.GNPI <> value) Then
                    Me.GNPI = value
                End If

            End Set

        End Property

        Public Property _GNAME() As String
            Get
                Return Me.GNAME
            End Get

            Set(ByVal value As String)
                If (Me.GNAME <> value) Then
                    Me.GNAME = value
                End If

            End Set

        End Property

        Public Property _provider_npi() As String
            Get
                Return Me.provider_npi
            End Get

            Set(ByVal value As String)
                If (Me.provider_npi <> value) Then
                    Me.provider_npi = value
                End If

            End Set

        End Property

        Public Property _provider_name() As String
            Get
                Return Me.provider_name
            End Get

            Set(ByVal value As String)
                If (Me.provider_name <> value) Then
                    Me.provider_name = value
                End If

            End Set

        End Property

        Public Property _student_name() As String
            Get
                Return Me.student_name
            End Get

            Set(ByVal value As String)
                If (Me.student_name <> value) Then
                    Me.student_name = value
                End If

            End Set

        End Property

        Public Property _student_dob() As String
            Get
                Return Me.student_dob
            End Get

            Set(ByVal value As String)
                If (Me.student_dob <> value) Then
                    Me.student_dob = value
                End If

            End Set

        End Property

        Public Property _studentID() As String
            Get
                Return Me.studentID
            End Get

            Set(ByVal value As String)
                If (Me.studentID <> value) Then
                    Me.studentID = value
                End If

            End Set

        End Property
        Public Property _outbound_req_date() As String
            Get
                Return Me.outbound_req_date
            End Get

            Set(ByVal value As String)
                If (Me.outbound_req_date <> value) Then
                    Me.outbound_req_date = value
                End If

            End Set

        End Property
        Public Property _injury_date() As String
            Get
                Return Me.injury_date
            End Get

            Set(ByVal value As String)
                If (Me.injury_date <> value) Then
                    Me.injury_date = value
                End If

            End Set

        End Property

        Public Property _dx_codes() As String
            Get
                Return Me.dx_codes
            End Get

            Set(ByVal value As String)
                If (Me.dx_codes <> value) Then
                    Me.dx_codes = value
                End If

            End Set

        End Property

        Public Property _cpt_codes() As String
            Get
                Return Me.cpt_codes
            End Get

            Set(ByVal value As String)
                If (Me.cpt_codes <> value) Then
                    Me.cpt_codes = value
                End If

            End Set

        End Property

        Public Property _SubscriberName() As String
            Get
                Return Me.SubscriberName
            End Get

            Set(ByVal value As String)
                If (Me.SubscriberName <> value) Then
                    Me.SubscriberName = value
                End If

            End Set

        End Property

        Public Property _pssn() As String
            Get
                Return Me.pssn
            End Get

            Set(ByVal value As String)
                If (Me.pssn <> value) Then
                    Me.pssn = value
                End If

            End Set

        End Property

        Public Property _med_rec_fax() As String
            Get
                Return Me.med_rec_fax
            End Get

            Set(ByVal value As String)
                If (Me.med_rec_fax <> value) Then
                    Me.med_rec_fax = value
                End If

            End Set

        End Property
        Public Property _Address1() As String
            Get
                Return Me.Address1
            End Get

            Set(ByVal value As String)
                If (Me.Address1 <> value) Then
                    Me.Address1 = value
                End If

            End Set

        End Property
        Public Property _Address2() As String
            Get
                Return Me.Address2
            End Get

            Set(ByVal value As String)
                If (Me.Address2 <> value) Then
                    Me.Address2 = value
                End If

            End Set

        End Property
        Public Property _city() As String
            Get
                Return Me.city
            End Get

            Set(ByVal value As String)
                If (Me.city <> value) Then
                    Me.city = value
                End If

            End Set

        End Property
        Public Property _state() As String
            Get
                Return Me.state
            End Get

            Set(ByVal value As String)
                If (Me.state <> value) Then
                    Me.state = value
                End If

            End Set

        End Property
        Public Property _zip() As String
            Get
                Return Me.zip
            End Get

            Set(ByVal value As String)
                If (Me.zip <> value) Then
                    Me.zip = value
                End If

            End Set

        End Property

        Public Property _prov_count() As String
            Get
                Return Me.prov_count
            End Get

            Set(ByVal value As String)
                If (Me.prov_count <> value) Then
                    Me.prov_count = value
                End If

            End Set

        End Property

        Public Property _aob_count() As String
            Get
                Return Me.aob_count
            End Get

            Set(ByVal value As String)
                If (Me.aob_count <> value) Then
                    Me.aob_count = value
                End If

            End Set

        End Property
    End Class
    '' Checked DBNull condition for P_STU_INS_INFO_ID Parameter.   -- Added By Saranya R on 10-Oct-2016
    <WebMethod(EnableSession:=True)>
    Public Function SavePreAuthResp(ByVal mode As String, ByVal EntrySource As String, ByVal InsInfoId As String, ByVal InjIncID As String, ByVal AdsPreAutQueTxnID As String,
                           ByVal rtbPreAuthPh As String, ByVal rtbAuthNum As String, ByVal rtbReferenceNum As String, ByVal rtbVisitCount As String,
                           ByVal rdpEffDate As String, ByVal rdpTermDate As String, ByVal rtbAuthComments As String, ByVal dxCodes As String, ByVal CPTCodes As String,
                           ByVal PayerFlag As String, ByVal InjuryFlag As String, ByVal resStatus As String, ByVal FollowUpDate As String, ByVal rescomments As String,
                           ByVal PreAuthId As String, ByVal StuID As String, ByVal PolicyNum As String, ByVal PolicyOverWriteFlag As String, ByVal CarrierName As String,
                           ByVal Address1 As String, ByVal Address2 As String, ByVal City As String, ByVal State As String, ByVal Zip As String, ByVal OutboundType As String,
                           ByVal AttentionTo As String, ByVal OutboundStatus As String, ByVal FaxNumber As String, ByVal PreAuthOutBchId As String, ByVal AobFlag As String,
                           ByVal PMResId As String, ByVal ContactName As String, ByVal StartDateofAuth As String, ByVal PendAuthNum As String, ByVal RequestedVisitCount As String,
                                    ByVal ShowCoverSheetFlag As String, ByVal GrpLogoFilename As String, ByVal attachmentXML As String) As String

        Dim l_conStr As New ConnString
        Dim sCon As New OracleConnection
        sCon.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim sCmd As New OracleCommand
        Dim retMsg As String = "SUCCESS"

        Try
            sCon.Open()
            Dim ErrMsg, l_PreAuthId, responseid As New OracleParameter
            sCmd = New OracleCommand("ads_pre_auth_pkg.mng_inj_pre_auth_txn", sCon)
            sCmd.CommandType = Data.CommandType.StoredProcedure

            sCmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            If InsInfoId = "" Then
                sCmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                sCmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = InsInfoId
            End If

            If InjIncID = "" Then
                sCmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                sCmd.Parameters.Add("P_INJ_INC_ID", OracleType.Number, 10).Value = InjIncID
            End If

            If AdsPreAutQueTxnID = "" Then
                sCmd.Parameters.Add("P_ADS_PRE_AUT_QUE_TXN_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                sCmd.Parameters.Add("P_ADS_PRE_AUT_QUE_TXN_ID", OracleType.Number, 10).Value = AdsPreAutQueTxnID
            End If

            sCmd.Parameters.Add("P_AUTH_ENTRY_SOURCE", OracleType.VarChar, 20).Value = EntrySource
            sCmd.Parameters.Add("P_INS_AUTH_PHONE_NUM", OracleType.VarChar, 12).Value = rtbPreAuthPh.ToString()
            sCmd.Parameters.Add("P_AUTHORIZATION_NUMBER", OracleType.VarChar, 20).Value = rtbAuthNum.ToString()
            sCmd.Parameters.Add("P_REFERENCE_NUMBER", OracleType.VarChar, 20).Value = rtbReferenceNum.ToString()

            If rtbVisitCount = "" Then
                sCmd.Parameters.Add("P_VISIT_COUNT", OracleType.Number, 10).Value = DBNull.Value
            Else

                sCmd.Parameters.Add("P_VISIT_COUNT", OracleType.Number, 10).Value = rtbVisitCount
            End If

            If rdpEffDate <> "" Then
                sCmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = rdpEffDate
            Else
                sCmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            If rdpTermDate <> "" Then
                sCmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = rdpTermDate
            Else
                sCmd.Parameters.Add("P_TERMINATION_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            sCmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 4000).Value = rtbAuthComments
            sCmd.Parameters.Add("P_POLICY_OVERWRITE_FLAG", OracleType.VarChar, 1).Value = PolicyOverWriteFlag
            sCmd.Parameters.Add("P_DX_CODES", OracleType.VarChar, 4000).Value = dxCodes.ToString
            sCmd.Parameters.Add("P_CPT_CODES", OracleType.VarChar, 4000).Value = CPTCodes.ToString
            sCmd.Parameters.Add("P_PRE_AUTH_NOT_REQ_FLAG", OracleType.VarChar, 1).Value = PayerFlag
            sCmd.Parameters.Add("P_PRE_AUTH_NOT_REQ_FOR_INJURY", OracleType.VarChar, 1).Value = InjuryFlag
            sCmd.Parameters.Add("P_RES_TYP_ID", OracleType.Number, 10).Value = IIf(resStatus <> "", resStatus, DBNull.Value)

            If FollowUpDate <> "" Then
                sCmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = FollowUpDate
            Else
                sCmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = DBNull.Value
            End If

            sCmd.Parameters.Add("P_RESP_COMMENTS", OracleType.VarChar, 4000).Value = rescomments

            If rtbAuthNum.ToString() <> "" Then
                sCmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = "APPROVED"
            Else
                sCmd.Parameters.Add("P_STATUS", OracleType.VarChar, 10).Value = "NEW"
            End If

            sCmd.Parameters.Add("P_STU_ID", OracleType.Number, 10).Value = IIf(StuID <> "", StuID, DBNull.Value)
            sCmd.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = PolicyNum

            sCmd.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 130).Value = CarrierName
            sCmd.Parameters.Add("P_ADDRESS1", OracleType.VarChar, 60).Value = Address1
            sCmd.Parameters.Add("P_ADDRESS2", OracleType.VarChar, 60).Value = Address2
            sCmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = City
            sCmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = State
            sCmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = Zip
            sCmd.Parameters.Add("P_OUTBOUND_TYPE", OracleType.VarChar, 10).Value = OutboundType
            sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 60).Value = AttentionTo
            sCmd.Parameters.Add("P_OUTBOUND_STATUS", OracleType.VarChar, 20).Value = OutboundStatus
            sCmd.Parameters.Add("P_FAX_NUMBER", OracleType.VarChar, 20).Value = FaxNumber
            sCmd.Parameters.Add("P_PRE_AUTH_OUT_BCH_ID", OracleType.VarChar, 20).Value = PreAuthOutBchId
            sCmd.Parameters.Add("P_AOB_FLAG", OracleType.VarChar, 1).Value = AobFlag
            If PMResId = "" Then
                sCmd.Parameters.Add("P_PM_RES_ID", OracleType.Number, 10).Value = DBNull.Value
            Else
                sCmd.Parameters.Add("P_PM_RES_ID", OracleType.Number, 10).Value = PMResId
            End If
            If ContactName <> "" Then
                sCmd.Parameters.Add("P_CONTACT_NAME", OracleType.VarChar, 80).Value = ContactName
            Else
                sCmd.Parameters.Add("P_CONTACT_NAME", OracleType.VarChar, 80).Value = DBNull.Value
            End If

            If StartDateofAuth <> "" Then
                sCmd.Parameters.Add("P_START_DATE_AUTH", OracleType.DateTime).Value = StartDateofAuth
            Else
                sCmd.Parameters.Add("P_START_DATE_AUTH", OracleType.DateTime).Value = DBNull.Value
            End If
            If PendAuthNum <> "" Then
                sCmd.Parameters.Add("P_PENDING_AUTH_NUMBER", OracleType.VarChar, 20).Value = PendAuthNum
            Else
                sCmd.Parameters.Add("P_PENDING_AUTH_NUMBER", OracleType.VarChar, 20).Value = DBNull.Value
            End If
            If RequestedVisitCount <> "" Then
                sCmd.Parameters.Add("P_REQ_VISIT_COUNT", OracleType.Number, 10).Value = RequestedVisitCount
            Else
                sCmd.Parameters.Add("P_REQ_VISIT_COUNT", OracleType.Number, 10).Value = DBNull.Value
            End If
            If ShowCoverSheetFlag <> "" Then
                sCmd.Parameters.Add("P_SHOW_COVERSHEET_FLAG", OracleType.VarChar, 1).Value = ShowCoverSheetFlag
            Else
                sCmd.Parameters.Add("P_SHOW_COVERSHEET_FLAG", OracleType.VarChar, 1).Value = DBNull.Value
            End If
            If GrpLogoFilename <> "" Then
                sCmd.Parameters.Add("P_GRP_IMAGE", OracleType.Clob).Value = GrpLogoFilename
            Else
                sCmd.Parameters.Add("P_GRP_IMAGE", OracleType.Clob).Value = DBNull.Value
            End If
            sCmd.Parameters.Add("P_FILE_NAME_XML", OracleType.Clob).Value = IIf(attachmentXML <> "", attachmentXML, DBNull.Value)
            l_PreAuthId = New OracleParameter("P_ADS_PRE_AUTH_ID", OracleType.Number, 10)
            l_PreAuthId.Direction = ParameterDirection.InputOutput
            If PreAuthId <> "" Then
                l_PreAuthId.Value = PreAuthId
            Else
                l_PreAuthId.Value = DBNull.Value
            End If

            sCmd.Parameters.Add(l_PreAuthId)

            responseid = New OracleParameter("P_ADS_PRE_AUTH_CALL_RESP_ID", OracleType.Number, 10)
            responseid.Direction = ParameterDirection.InputOutput
            responseid.Value = DBNull.Value
            sCmd.Parameters.Add(responseid)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            sCmd.Parameters.Add(ErrMsg)
            sCmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                retMsg = " Problem In updating Pre Auth Records. Please contact Administrator " & ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            retMsg = " Problem In updating Payer Pre Auth Records. Please contact Administrator " & ex.Message.ToString.Replace("""", "'")
        Finally
            sCmd.Dispose()
            sCon.Dispose()
            sCon.Close()
        End Try

        Return retMsg
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetResponseType(ByVal AdsPreAuthQueTxnID As String, ByVal sortExpressions As String) As System.Collections.Generic.IList(Of ResponseType)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daResType As New OracleDataAdapter
        Dim dsResType As New Data.DataSet
        Dim ResponseType As New System.Collections.Generic.List(Of ResponseType)
        Dim RespoType As New ResponseType
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Dim drResType As Data.DataRow
        Try
            con.Open()
            l_sortExpressions = " ORDER BY " & If(sortExpressions = String.Empty, "ads_pre_auth_call_resp_id DESC", sortExpressions)
            Query = String.Format("SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                    "SELECT" &
                                        "  cr.ads_pre_auth_call_resp_id " &
                                        " ,cr.created_by Caller " &
                                        " ,cr.res_typ_id " &
                                        " ,cr.followup_date " &
                                        " ,cr.comments " &
                                        " ,cr.reference_number " &
                                        " ,rt.description " &
                                        " ,cr.last_update_date          Called_Date " &
                                        " , ( " &
                                              " SELECT " &
                                                       "  pr.first_name|| NVL2(pr.middle_initial, ' ' || pr.middle_initial, pr.middle_initial)  || ' ' || pr.name || ' ' || pr.title " &
                                             " FROM " &
                                                    "  pm_resources  pr " &
                                            " WHERE " &
                                                    "  pr.pm_res_id = cr.pm_res_id " &
                                            " )                         prov_name  " &
                                  "FROM " &
                                        " ads_pre_auth_call_response cr " &
                                        " JOIN response_types rt ON (rt.res_typ_id = cr.res_typ_id) " &
                                  " WHERE " &
                                        " cr.ads_pre_aut_que_txn_id  = {0}  " &
                                        " )  q  " &
                                      "  ) ", AdsPreAuthQueTxnID)

            cmd = New OracleCommand(Query, con)
            daResType.SelectCommand = cmd
            daResType.Fill(dsResType)

            For Each drResType In dsResType.Tables(0).Rows
                RespoType = New ResponseType
                RespoType.ads_pre_auth_call_resp_id = drResType("ads_pre_auth_call_resp_id").ToString
                RespoType.res_typ_id = drResType("res_typ_id").ToString
                If drResType("followup_date").ToString <> "" Then
                    RespoType.followup_date = Format(Convert.ToDateTime(drResType("followup_date")), "MM-dd-yyyy")
                Else
                    RespoType.followup_date = drResType("followup_date").ToString
                End If
                RespoType.Called_Date = Format(Convert.ToDateTime(drResType("Called_Date")), "MM-dd-yyyy")
                RespoType.comments = drResType("comments").ToString
                RespoType.description = drResType("description").ToString
                RespoType.RowCount = drResType("rows_count").ToString
                RespoType.Caller = drResType("Caller").ToString
                RespoType.reference_number = drResType("reference_number").ToString
                RespoType.prov_name = drResType("prov_name").ToString
                RespoType.ErrMsg = "SUCCESS"
                ResponseType.Add(RespoType)
            Next
        Catch ex As Exception
            RespoType = New ResponseType
            RespoType.ErrMsg = " Problem in retrieving Response Type. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            ResponseType.Add(RespoType)
        Finally
            dsResType.Clear()
            daResType.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return ResponseType

    End Function
    Public Class ResponseType
        Private _ads_pre_auth_call_resp_id As String
        Private _res_typ_id As String
        Private _followup_date As String
        Private _comments As String
        Private _description As String
        Private _RowCount As Integer
        Private _errMsg As String
        Private _Called_Date As String
        Private _reference_number As String
        Private _prov_name As String
        Private _Caller As String
        Public Property reference_number() As String
            Get
                Return Me._reference_number
            End Get
            Set(ByVal value As String)
                If Me._reference_number <> value Then
                    Me._reference_number = value
                End If
            End Set
        End Property
        Public Property prov_name() As String
            Get
                Return Me._prov_name
            End Get
            Set(ByVal value As String)
                If Me._prov_name <> value Then
                    Me._prov_name = value
                End If
            End Set
        End Property

        Public Property Caller() As String
            Get
                Return Me._Caller
            End Get
            Set(ByVal value As String)
                If Me._Caller <> value Then
                    Me._Caller = value
                End If
            End Set
        End Property
        Public Property ads_pre_auth_call_resp_id() As String
            Get
                Return Me._ads_pre_auth_call_resp_id
            End Get
            Set(ByVal value As String)
                If Me._ads_pre_auth_call_resp_id <> value Then
                    Me._ads_pre_auth_call_resp_id = value
                End If
            End Set
        End Property
        Public Property res_typ_id() As String
            Get
                Return Me._res_typ_id
            End Get
            Set(ByVal value As String)
                If Me._res_typ_id <> value Then
                    Me._res_typ_id = value
                End If
            End Set
        End Property
        Public Property followup_date() As String
            Get
                Return Me._followup_date
            End Get
            Set(ByVal value As String)
                If Me._followup_date <> value Then
                    Me._followup_date = value
                End If
            End Set
        End Property
        Public Property Called_Date() As String
            Get
                Return Me._Called_Date
            End Get
            Set(ByVal value As String)
                If Me._Called_Date <> value Then
                    Me._Called_Date = value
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
        Public Property RowCount() As String
            Get
                Return Me._RowCount
            End Get
            Set(ByVal value As String)
                If Me._RowCount <> value Then
                    Me._RowCount = value
                End If
            End Set
        End Property
        Public Property ErrMsg() As String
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

    <WebMethod(EnableSession:=True)>
    Public Function GetAttachmentID(ByVal StuInsInfoId As String) As String
        Dim l_att_id As String = ""
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim dr As OracleDataReader
        Dim wherecond As String
        wherecond = " att_typ_code IN ('INS_FRONT','INS_BACK') "

        If StuInsInfoId <> "" Then
            Try
                cmd = New OracleCommand(String.Format(" SELECT * FROM " &
                                                  " ( " &
                                                      " SELECT " &
                                                          " att_id " &
                                                          " , atype.att_typ_code  " &
                                                      " FROM  " &
                                                          " attachments		att  " &
                                                          " JOIN attachment_types 	atype ON ( atype.att_typ_id = att.att_typ_id )  " &
                                                      " WHERE  " &
                                                          " stu_ins_info_id = {0} " &
                                                          " AND atype.att_typ_code IN ('INS_FRONT', 'INS_BACK') " &
                                                  " ) " &
                                                  " PIVOT ( " &
                                                      " MAX(att_id) " &
                                                  " FOR " &
                                                      " att_typ_code IN ('INS_FRONT'AS INS_FRONT, 'INS_BACK' AS INS_BACK) " &
                                                  " ) ", StuInsInfoId), con)
                con.Open()
                dr = cmd.ExecuteReader()
                If dr.HasRows Then
                    dr.Read()
                    l_att_id = String.Format("{0}|{1}", dr("INS_FRONT").ToString, dr("INS_BACK").ToString)
                    dr.Close()
                End If
                dr.Dispose()
            Catch ex As Exception

            Finally

                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return l_att_id
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function CheckAccMgrUser(ByVal userID As String) As System.Collections.Generic.List(Of CheckAccMgrList)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Validateda As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet
        Dim list As New System.Collections.Generic.List(Of CheckAccMgrList)()
        Dim CheckMgr As New CheckAccMgrList()
        If userID <> "0" Then
            Try
                Dim counter As Integer = 0
                Dim l_querystr As String
                l_querystr = " SELECT " &
                                                            " count(gabi.acc_mgr_org_usr_id)  " &
                                            " FROM " &
                                                            " group_amd_billing_info     gabi " &
                                            " WHERE " &
                                                            " gabi.acc_mgr_org_usr_id = '" & userID & "'"
                con.Open()
                cmd = con.CreateCommand
                cmd.CommandText = l_querystr
                If (cmd.ExecuteScalar.ToString) = 0 Then
                    CheckMgr._AlertMsg = "NOT_ACC_MGR"
                Else
                    CheckMgr._AlertMsg = "ACC_MGR"
                End If
                list.Add(CheckMgr)
            Catch ex As Exception
                If CBool(con.State) Then
                    Validateda.Dispose()
                    cmd.Dispose()
                    con.Close()
                End If

            Finally

                If CBool(con.State) Then
                    Validateda.Dispose()
                    cmd.Dispose()
                    con.Close()
                End If
            End Try
        Else
            CheckMgr._AlertMsg = "ALL"
            list.Add(CheckMgr)
        End If

        Return list
    End Function
    Public Class CheckAccMgrList
        Private AlertMsg As String

        Public Property _AlertMsg() As String
            Get
                Return Me.AlertMsg
            End Get

            Set(ByVal value As String)
                If (Me.AlertMsg <> value) Then
                    Me.AlertMsg = value
                End If
            End Set

        End Property

    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetCarrierWebsite(ByVal stu_ins_info_id As String) As System.Collections.Generic.IList(Of CarrierWebsite)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daCarrierUrl As New OracleDataAdapter
        Dim dsCarrierUrl As New Data.DataSet
        Dim CarrierWebsite As New System.Collections.Generic.List(Of CarrierWebsite)
        Dim CarrierWeb As New CarrierWebsite
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Dim drCarrierUrl As Data.DataRow
        Try
            con.Open()
            Query = " SELECT " &
                         " coa.url_name URL  " &
                         " , coa.user_id UserID  " &
                         " , coa.Password  " &
                    " FROM " &
                        " carrier_online_access_url coa " &
                    " WHERE  " &
                         " coa.ins_car_id = (select ins_car_id from student_insurance_info where stu_ins_info_id =" & stu_ins_info_id & " )  " &
                         " or coa.pm_ins_car_id = (select pm_ins_car_id from student_insurance_info where stu_ins_info_id  =" & stu_ins_info_id & " )  "

            cmd = New OracleCommand(Query, con)
            daCarrierUrl.SelectCommand = cmd
            daCarrierUrl.Fill(dsCarrierUrl)

            For Each drCarrierUrl In dsCarrierUrl.Tables(0).Rows
                CarrierWeb = New CarrierWebsite
                CarrierWeb.URL = drCarrierUrl("URL").ToString
                CarrierWeb.UserID = drCarrierUrl("UserID").ToString
                CarrierWeb.Password = drCarrierUrl("Password").ToString
                CarrierWeb.ErrMsg = "SUCCESS"
                CarrierWebsite.Add(CarrierWeb)
            Next
        Catch ex As Exception
            CarrierWeb = New CarrierWebsite
            CarrierWeb.ErrMsg = " Problem in retrieving Carrier Website. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            CarrierWebsite.Add(CarrierWeb)
        Finally
            dsCarrierUrl.Clear()
            dsCarrierUrl.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return CarrierWebsite

    End Function

    Public Class CarrierWebsite
        Private _URL As String
        Private _UserID As String
        Private _Password, _ErrMsg As String

        Public Property URL() As String
            Get
                Return Me._URL
            End Get
            Set(ByVal value As String)
                If Me._URL <> value Then
                    Me._URL = value
                End If
            End Set
        End Property
        Public Property UserID() As String
            Get
                Return Me._UserID
            End Get
            Set(ByVal value As String)
                If Me._UserID <> value Then
                    Me._UserID = value
                End If
            End Set
        End Property
        Public Property Password() As String
            Get
                Return Me._Password
            End Get
            Set(ByVal value As String)
                If Me._Password <> value Then
                    Me._Password = value
                End If
            End Set
        End Property
        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    '' Kavikumar Added for ucBillingCodes.ascx  on 17-Mar-2016 - Begin
    <WebMethod(EnableSession:=True)>
    Public Function GetDiagnosis(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim query As String = ""
        Dim tableName As String = IIf(context("Combo") = "d", "diagnosis_codes", "pm_center_dx_codes")

        Dim matchstr As String = ""
        Dim l_constr As New ConnString
        If context("Combo") <> "" Then

            If context("Text") = "Select" Then
                matchstr = ""
            Else
                matchstr = context("Text").ToString.ToUpper.Replace("'", "''")
            End If


            If tableName = "diagnosis_codes" Then
                If matchstr <> "" Then
                    query = " SELECT dc.display_dx_code dx_code, dc.description FROM " & tableName & " dc WHERE ( UPPER (dc.display_dx_code) LIKE '%" & matchstr & "%' OR UPPER (dc.description) LIKE '%" & matchstr & "%')  ORDER BY dc.display_dx_code"
                End If


            ElseIf tableName = "pm_center_dx_codes" Then
                If matchstr = "" Then
                    query = " SELECT pcdc.dx_code, pcdc.hc_description FROM " & tableName & " pcdc WHERE pcdc.hc_id=" & context("hc_id") & " ORDER BY pcdc.dx_code"
                Else
                    query = " SELECT pcdc.dx_code, pcdc.hc_description FROM " & tableName & " pcdc WHERE pcdc.hc_id=" & context("hc_id") & " AND ( UPPER (pcdc.dx_code) LIKE '%" & matchstr & "%' OR UPPER (pcdc.hc_description) LIKE '%" & matchstr & "%') ORDER BY pcdc.dx_code"
                End If
            End If


            Dim con As New OracleConnection
            Dim cmd As New OracleCommand
            Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)

            If query <> "" Then
                con.ConnectionString = l_constr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                con.Open()
                cmd = New OracleCommand(query, con)
                Dim dataAdapter As New OracleDataAdapter(cmd)
                Dim dataTable As New DataTable()

                Try
                    dataAdapter.Fill(dataTable)
                    Dim itemsPerRequest As Integer = 15
                    Dim itemOffset As Integer = context.NumberOfItems
                    Dim endOffset As Integer = itemOffset + itemsPerRequest

                    If endOffset > dataTable.Rows.Count Then
                        endOffset = dataTable.Rows.Count
                    End If

                    If endOffset = dataTable.Rows.Count Then
                        comboData.EndOfItems = True
                    Else
                        comboData.EndOfItems = False
                    End If

                    Dim DataItem As Integer = itemOffset

                    While DataItem < endOffset
                        Dim rcbItemData As New RadComboBoxItemData()
                        If tableName = "diagnosis_codes" Then
                            rcbItemData.Text = dataTable.Rows(DataItem)("dx_code").ToString() + " - " + dataTable.Rows(DataItem)("description").ToString()
                            rcbItemData.Value = dataTable.Rows(DataItem)("dx_code").ToString()
                            rcbItemData.Attributes.Add("Dxdesc", dataTable.Rows(DataItem)("description").ToString())
                        ElseIf tableName = "pm_center_dx_codes" Then
                            rcbItemData.Text = dataTable.Rows(DataItem)("dx_code").ToString() + " - " + dataTable.Rows(DataItem)("hc_description").ToString()
                            rcbItemData.Value = dataTable.Rows(DataItem)("dx_code").ToString()
                            rcbItemData.Attributes.Add("Dxdesc", dataTable.Rows(DataItem)("hc_description").ToString())
                        End If

                        result.Add(rcbItemData)
                        DataItem = DataItem + 1
                    End While

                Catch ex As Exception

                Finally
                    dataTable.Dispose()
                    dataAdapter.Dispose()
                    cmd.Dispose()
                    con.Close()
                End Try

                comboData.Items = result.ToArray()
            End If
        Else

            If context.NumberOfItems = 0 Then
                Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
                Dim rcbItemICDData1 As New RadComboBoxItemData()
                Dim rcbItemICDData2 As New RadComboBoxItemData()
                Dim rcbItemICDData3 As New RadComboBoxItemData()
                Dim rcbItemICDData4 As New RadComboBoxItemData()
                Dim rcbItemICDData5 As New RadComboBoxItemData()
                Dim rcbItemICDData6 As New RadComboBoxItemData()
                Dim rcbItemICDData7 As New RadComboBoxItemData()
                Dim rcbItemICDData8 As New RadComboBoxItemData()
                Dim rcbItemICDData9 As New RadComboBoxItemData()
                Dim rcbItemICDData10 As New RadComboBoxItemData()
                Dim rcbItemICDData11 As New RadComboBoxItemData()
                Dim rcbItemICDData12 As New RadComboBoxItemData()
                Dim rcbItemICDData13 As New RadComboBoxItemData()
                Dim rcbItemICDData14 As New RadComboBoxItemData()
                Dim rcbItemICDData15 As New RadComboBoxItemData()
                Dim rcblineItem As New RadComboBoxItemData()
                Dim rcblinetext As New RadComboBoxItemData()

                rcbItemICDData1.Text = "V03.6 - Pertussis alone"
                rcbItemICDData1.Value = "V03.6"
                rcbItemICDData1.Attributes.Add("Dxdesc", "Pertussis alone")


                rcbItemICDData2.Text = "V03.7 - Tetanus toxoid alone"
                rcbItemICDData2.Value = "V03.7"
                rcbItemICDData2.Attributes.Add("Dxdesc", "Tetanus toxoid alone")

                rcbItemICDData3.Text = "V03.82 - Streptococcus pneumoniae (pneumococ)"
                rcbItemICDData3.Value = "V03.82"
                rcbItemICDData3.Attributes.Add("Dxdesc", "Streptococcus pneumoniae (pneumococ)")

                rcbItemICDData4.Text = "V03.89 - Other specified vaccination"
                rcbItemICDData4.Value = "V03.89"
                rcbItemICDData4.Attributes.Add("Dxdesc", "Other specified vaccination")

                rcbItemICDData5.Text = "V04.2 - Measles (Alone)"
                rcbItemICDData5.Value = "V04.2"
                rcbItemICDData5.Attributes.Add("Dxdesc", "Measles (Alone)")

                rcbItemICDData6.Text = "V04.3 - Rubella (Alone)"
                rcbItemICDData6.Value = "V04.3"
                rcbItemICDData6.Attributes.Add("Dxdesc", "Rubella (Alone)")

                rcbItemICDData7.Text = "V04.6 - Mumps (Alone)"
                rcbItemICDData7.Value = "V04.6"
                rcbItemICDData7.Attributes.Add("Dxdesc", "Mumps (Alone)")

                rcbItemICDData8.Text = "V04.81 - Influenza"
                rcbItemICDData8.Value = "V04.81"
                rcbItemICDData8.Attributes.Add("Dxdesc", "Influenza")

                rcbItemICDData9.Text = "V04.89 - Other viral disease"
                rcbItemICDData9.Value = "V04.89"
                rcbItemICDData9.Attributes.Add("Dxdesc", "Other viral disease")

                rcbItemICDData10.Text = "V05.3 - Viral Hepatitis"
                rcbItemICDData10.Value = "V05.3"
                rcbItemICDData10.Attributes.Add("Dxdesc", "Viral Hepatitis")

                rcbItemICDData11.Text = "V05.4 - Varicella"
                rcbItemICDData11.Value = "V05.4"
                rcbItemICDData11.Attributes.Add("Dxdesc", "Varicella")

                rcbItemICDData12.Text = "V06.1 - Diptheria-tetanus-pertussis combined (DTP)"
                rcbItemICDData12.Value = "V06.1"
                rcbItemICDData12.Attributes.Add("Dxdesc", "Diptheria-tetanus-pertussis combined (DTP)")

                rcbItemICDData13.Text = "V06.3 - Diptheria-tetanus-pertussis with poliom"
                rcbItemICDData13.Value = "V06.3"
                rcbItemICDData13.Attributes.Add("Dxdesc", "Diptheria-tetanus-pertussis with poliom")

                rcbItemICDData14.Text = "V06.4 - Measles-Mumps-Rubella (MMR)"
                rcbItemICDData14.Value = "V06.4"
                rcbItemICDData14.Attributes.Add("Dxdesc", "Measles-Mumps-Rubella (MMR)")

                rcbItemICDData15.Text = "V06.5 - Tetanus-diptheria (Td) (DT)"
                rcbItemICDData15.Value = "V06.5"
                rcbItemICDData15.Attributes.Add("Dxdesc", "Tetanus-diptheria (Td) (DT)")


                result.Add(rcbItemICDData1)
                result.Add(rcbItemICDData2)
                result.Add(rcbItemICDData3)
                result.Add(rcbItemICDData4)
                result.Add(rcbItemICDData5)
                result.Add(rcbItemICDData6)
                result.Add(rcbItemICDData7)
                result.Add(rcbItemICDData8)
                result.Add(rcbItemICDData9)
                result.Add(rcbItemICDData10)
                result.Add(rcbItemICDData11)
                result.Add(rcbItemICDData12)
                result.Add(rcbItemICDData13)
                result.Add(rcbItemICDData14)
                result.Add(rcbItemICDData15)

                comboData.Items = result.ToArray()
            End If
        End If
        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetProcedureCodes(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim query As String = ""
        Dim tableName As String = IIf(context("procCode") = "Yes", "procedure_codes", "pm_center_proc_codes")
        Dim l_connstr As New ConnString
        Dim matchstr As String = ""

        If context("Text") = "Select" Then
            matchstr = ""
        Else
            matchstr = context("Text").ToString.ToUpper.Replace("'", "''")
        End If


        If tableName = "procedure_codes" Then
            If matchstr <> "" Then
                query = " SELECT pc.prc_code, pc.description FROM " & tableName & " pc WHERE ( UPPER (pc.prc_code) LIKE '%" & matchstr & "%' OR UPPER ( pc.description ) LIKE  '%" & matchstr & "%') ORDER BY pc.prc_code"
            End If
        ElseIf tableName = "pm_center_proc_codes" Then

            If matchstr = "" Then
                query = " SELECT pcpc.prc_code, pcpc.hc_description, pcpc.charge_amount, pcpc.ama_flag, NVL(pcpc.self_pay_discount, 0) self_pay_discount FROM " & tableName & " pcpc WHERE pcpc.hc_id=" & context("hc_id") & " AND ( pcpc.ama_flag = 'Y' OR pcpc.ama_flag = 'N' AND pcpc.display_flag = 'Y' ) ORDER BY pcpc.prc_code"

            Else
                query = " SELECT pcpc.prc_code, pcpc.hc_description, pcpc.charge_amount, pcpc.ama_flag, NVL(pcpc.self_pay_discount, 0) self_pay_discount FROM " & tableName & " pcpc WHERE pcpc.hc_id=" & context("hc_id") & " AND ( pcpc.ama_flag = 'Y' OR pcpc.ama_flag = 'N' AND pcpc.display_flag = 'Y' ) AND ( UPPER (pcpc.prc_code) LIKE  '%" & matchstr & "%' OR UPPER (pcpc.hc_description) LIKE  '%" & matchstr & "%') ORDER BY pcpc.prc_code"
            End If

        End If

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        If query <> "" Then

            con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
            con.Open()

            cmd = New OracleCommand(query, con)
            Dim dataAdapter As New OracleDataAdapter(cmd)
            Dim dataTable As New DataTable()

            Try
                dataAdapter.Fill(dataTable)
                Dim itemsPerRequest As Integer = 15
                Dim itemOffset As Integer = context.NumberOfItems
                Dim endOffset As Integer = itemOffset + itemsPerRequest

                If endOffset > dataTable.Rows.Count Then
                    endOffset = dataTable.Rows.Count
                End If

                If endOffset = dataTable.Rows.Count Then
                    comboData.EndOfItems = True
                Else
                    comboData.EndOfItems = False
                End If

                Dim DataItem As Integer = itemOffset

                While DataItem < endOffset
                    Dim rcbItemData As New RadComboBoxItemData()
                    If tableName = "procedure_codes" Then
                        rcbItemData.Text = dataTable.Rows(DataItem)("prc_code").ToString() + " - " + dataTable.Rows(DataItem)("description").ToString()
                        rcbItemData.Value = dataTable.Rows(DataItem)("prc_code").ToString()
                        rcbItemData.Attributes.Add("charge_amount", "0")
                        rcbItemData.Attributes.Add("ama_flag", "")
                        rcbItemData.Attributes.Add("self_pay_discount", "0")
                    ElseIf tableName = "pm_center_proc_codes" Then
                        rcbItemData.Text = dataTable.Rows(DataItem)("prc_code").ToString() + " - " + dataTable.Rows(DataItem)("hc_description").ToString()
                        rcbItemData.Value = dataTable.Rows(DataItem)("prc_code").ToString()
                        rcbItemData.Attributes.Add("charge_amount", dataTable.Rows(DataItem)("charge_amount").ToString())
                        rcbItemData.Attributes.Add("ama_flag", dataTable.Rows(DataItem)("ama_flag").ToString())
                        rcbItemData.Attributes.Add("self_pay_discount", dataTable.Rows(DataItem)("self_pay_discount").ToString())
                    End If

                    result.Add(rcbItemData)
                    DataItem = DataItem + 1
                End While

            Catch ex As Exception

            Finally
                dataTable.Dispose()
                dataAdapter.Dispose()
                cmd.Dispose()
                con.Close()
            End Try

            comboData.Items = result.ToArray()
        End If

        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetBillingModifiers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim query As String = ""
        Dim l_conStr As New ConnString

        If context("Text") = "Select" Then
            context("Text") = ""
        End If

        query = " SELECT " &
                        " m.mod_code " &
                        " , m.description " &
                        " , m.mod_id  " &
                " FROM  " &
                        " modifiers m " &
                 " ORDER BY " &
                        " 1 "

        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        con.ConnectionString = l_conStr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
        con.Open()
        cmd = New OracleCommand(query, con)
        Dim dataAdapter As New OracleDataAdapter(cmd)
        Dim dataTable As New DataTable()



        Try
            dataAdapter.Fill(dataTable)
            Dim itemsPerRequest As Integer = 15
            Dim itemOffset As Integer = context.NumberOfItems
            Dim endOffset As Integer = itemOffset + itemsPerRequest

            Dim DataItem As Integer = itemOffset

            While DataItem < dataTable.Rows.Count
                Dim rcbItemData As New RadComboBoxItemData()
                rcbItemData.Text = dataTable.Rows(DataItem)("mod_code").ToString()
                rcbItemData.Value = dataTable.Rows(DataItem)("mod_code").ToString()
                result.Add(rcbItemData)
                DataItem = DataItem + 1
            End While

        Catch ex As Exception

        Finally
            dataTable.Dispose()
            dataAdapter.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        comboData.Items = result.ToArray()

        Return comboData

    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetMappedCodes(ByVal ICDValue As String, ByVal ICDType As String) As System.Collections.Generic.List(Of ICDList)
        Dim CodeList As New System.Collections.Generic.List(Of ICDList)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ICDList As ICDList
        Dim l_connstr As New ConnString

        If ICDValue <> "" Then
            Dim daICDList As New OracleDataAdapter
            Dim dsICDList As New DataSet()
            Dim drdatalys As OracleDataReader
            Dim disp_code As String = ""
            Try
                con.ConnectionString = l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db"))
                con.Open()
                Dim DatalysRecord As String = " SELECT " &
                                                     " dii.dx_code " &
                                              " FROM " &
                                                     " diagnosis_codes dii " &
                                             " WHERE " &
                                                     " dii.display_dx_code = '" & UCase(Trim(ICDValue)) & "'"

                cmd = con.CreateCommand
                cmd.CommandText = DatalysRecord
                drdatalys = cmd.ExecuteReader()
                If drdatalys.HasRows Then
                    drdatalys.Read()
                    disp_code = drdatalys("dx_code").ToString()
                    drdatalys.Close()
                End If
                drdatalys.Dispose()
            Catch ex As Exception
                ICDList = New ICDList
                ICDList.ErrMsg = "Problem in loading ICD codes. Please contact Administrator"
                CodeList.Add(ICDList)
            Finally
                cmd.Dispose()
                con.Close()
            End Try

            Try
                Dim query As String = "SELECT  " &
                                                " vic.icd_crosswalk_list code" &
                                                " , REPLACE(vic.icd_crosswalk_desc, CHR(10), '|')  Codedescription" &
                                                " , REPLACE(vic.icd_crosswalk_desc, CHR(10), '<br>') description" &
                                        " FROM " &
                                                " vw_icd_crosswalk vic" &
                                       " WHERE " &
                                                " vic.source_dx_code = '" & disp_code & "'" &
                                                " AND vic.icd_type = '" & ICDType & "'"

                con.Open()
                cmd = New OracleCommand(query, con)
                daICDList.SelectCommand = cmd
                daICDList.Fill(dsICDList)

                For Each drICDList As DataRow In dsICDList.Tables(0).Rows
                    ICDList = New ICDList
                    ICDList.Code = drICDList("code").ToString
                    ICDList.codedesc = drICDList("description").ToString
                    ICDList.Codedescription = drICDList("Codedescription").ToString
                    ICDList.ErrMsg = "SUCCESS"
                    CodeList.Add(ICDList)
                Next

            Catch ex As Exception
                ICDList = New ICDList
                ICDList.ErrMsg = "Problem in loading ICD codes. Please contact Administrator"
                CodeList.Add(ICDList)
            Finally
                daICDList.Dispose()
                dsICDList.Dispose()
                cmd.Dispose()
                con.Close()
            End Try

        End If
        Return CodeList
    End Function

    Public Class ICDList
        Private _Code As String
        Private _codedesc As String
        Private _errMsg As String
        Private _Codedescription As String

        Public Property Code As String
            Get
                Return _Code
            End Get
            Set(ByVal value As String)
                If Me._Code <> value Then
                    Me._Code = value
                End If
            End Set
        End Property

        Public Property codedesc As String
            Get
                Return _codedesc
            End Get
            Set(ByVal value As String)
                If Me._codedesc <> value Then
                    Me._codedesc = value
                End If
            End Set
        End Property

        Public Property Codedescription As String
            Get
                Return _Codedescription
            End Get
            Set(ByVal value As String)
                If Me._Codedescription <> value Then
                    Me._Codedescription = value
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

    '' Kavikumar Added for ucBillingCodes.ascx  on 17-Mar-2016 - End


    ''Added by Rajaganapathy P - Start
    <WebMethod(EnableSession:=True)>
    Public Function RunCoverSheetReport(ByVal paramlist As String, ByVal reportName As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", reportName, paramlist, "PDF")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function SelectPreAuth(ByVal stuId As String, ByVal policyNumber As String, ByVal insCarId As String, ByVal showAll As String) As System.Collections.Generic.List(Of SelectPreAuthList)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Validateda As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet
        Dim whereCond As String = ""
        Dim list As New System.Collections.Generic.List(Of SelectPreAuthList)()

        If showAll = "N" Then
            whereCond = " AND TRIM(sii.policy_number) = TRIM(apa.policy_number) " &
                        " AND TRIM(apa.policy_number) = '" & policyNumber & "' "
        End If

        Try
            Dim counter As Integer = 0
            Dim l_querystr As String

            l_querystr = " SELECT " &
                                    " apa.policy_number " &
                                    " , sii.insurance_carrier" &
                                    " , NVL(pic.vivature_payer_desc, ic.carrier_name)   carrier_name " &
                                    " , TO_CHAR(sii.effective_date, 'MM-DD-YYYY')	    insurance_eff_date" &
                                    " , TO_CHAR(sii.expiration_date, 'MM-DD-YYYY')	    insurance_expiration_date" &
                                    " , TO_CHAR(apa.effective_date, 'MM-DD-YYYY')	    effective_date" &
                                    " , TO_CHAR(apa.termination_date, 'MM-DD-YYYY')	    termination_date" &
                                    " , (SELECT LISTAGG(dx_code, ', ') WITHIN GROUP (ORDER BY ads_pre_auth_dx_id) FROM ads_pre_auth_dx_codes WHERE ads_pre_auth_id = apa.ads_pre_auth_id) dx_code" &
                                    " , (SELECT LISTAGG(cpt_code, ', ') WITHIN GROUP (ORDER BY ads_pre_auth_cpt_id) FROM ads_pre_auth_cpt_codes WHERE ads_pre_auth_id = apa.ads_pre_auth_id) cpt_code" &
                                    " , apa.authorization_number                        authorizationNumber  " &
                                    " , apa.ads_pre_auth_id                             adspreauthid" &
                                    " , apa.visit_count " &
                                " FROM" &
                                    " ads_pre_auths	                    apa" &
                                    " JOIN student_insurance_info       sii	    ON	( sii.stu_id = apa.stu_id  )" &
                                    " JOIN students                     s       ON  ( s.stu_id = sii.stu_id ) " &
                                    " JOIN group_amd_billing_info       gabi    ON  ( gabi.grp_id = s.grp_id ) " &
                                    " LEFT JOIN insurance_carriers      ic	    ON	( ic.ins_car_id = sii.ins_car_id ) " &
                                    " LEFT JOIN pm_insurance_carriers   pic 	ON	( pic.pm_ins_car_id = sii.pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' ) " &
                                " WHERE" &
                                    " apa.stu_id = " & stuId & whereCond

            Dim command As New OracleCommand(l_querystr, con)
            con.Open()
            Validateda = New OracleDataAdapter(command)
            Validateda.Fill(Validateds)

            For Each Validatedr As DataRow In Validateds.Tables(0).Rows
                Dim SelectPreAuthDetails As New SelectPreAuthList()

                SelectPreAuthDetails._ads_pre_auth_id = Validatedr.Item("adspreauthid").ToString
                SelectPreAuthDetails._visit_count = Validatedr.Item("visit_count").ToString
                SelectPreAuthDetails._authorizationNumber = Validatedr.Item("authorizationNumber").ToString
                SelectPreAuthDetails._policy_number = Validatedr.Item("policy_number").ToString
                SelectPreAuthDetails._carrier_name = Validatedr.Item("carrier_name").ToString
                SelectPreAuthDetails._insurance_carrier = Validatedr.Item("insurance_carrier").ToString
                SelectPreAuthDetails._insurance_eff_date = Validatedr.Item("insurance_eff_date").ToString
                SelectPreAuthDetails._insurance_expiration_date = Validatedr.Item("insurance_expiration_date").ToString
                SelectPreAuthDetails._effective_date = Validatedr.Item("effective_date").ToString
                SelectPreAuthDetails._termination_date = Validatedr.Item("termination_date").ToString
                SelectPreAuthDetails._dx_code = Validatedr.Item("dx_code").ToString
                SelectPreAuthDetails._cpt_code = Validatedr.Item("cpt_code").ToString
                SelectPreAuthDetails._ErrMsg = "SUCCESS"
                list.Add(SelectPreAuthDetails)
            Next

        Catch ex As Exception
            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally

            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return list
    End Function
    Public Class SelectPreAuthList
        Private authorizationNumber, adspreauthid, policy_number, visit_count, insurance_carrier, carrier_name, dx_code, cpt_code, insurance_eff_date, insurance_expiration_date, effective_date, termination_date, ErrMsg As String
        Public Property _ads_pre_auth_id() As String
            Get
                Return Me.adspreauthid
            End Get

            Set(ByVal value As String)
                If (Me.adspreauthid <> value) Then
                    Me.adspreauthid = value
                End If
            End Set
        End Property
        Public Property _authorizationNumber() As String
            Get
                Return Me.authorizationNumber
            End Get

            Set(ByVal value As String)
                If (Me.authorizationNumber <> value) Then
                    Me.authorizationNumber = value
                End If
            End Set

        End Property
        Public Property _dx_code() As String
            Get
                Return Me.dx_code
            End Get

            Set(ByVal value As String)
                If (Me.dx_code <> value) Then
                    Me.dx_code = value
                End If

            End Set

        End Property
        Public Property _visit_count() As String
            Get
                Return Me.visit_count
            End Get

            Set(ByVal value As String)
                If (Me.visit_count <> value) Then
                    Me.visit_count = value
                End If

            End Set

        End Property

        Public Property _cpt_code() As String
            Get
                Return Me.cpt_code
            End Get

            Set(ByVal value As String)
                If (Me.cpt_code <> value) Then
                    Me.cpt_code = value
                End If

            End Set

        End Property
        Public Property _policy_number() As String
            Get
                Return Me.policy_number
            End Get

            Set(ByVal value As String)
                If (Me.policy_number <> value) Then
                    Me.policy_number = value
                End If
            End Set

        End Property
        Public Property _carrier_name() As String
            Get
                Return Me.carrier_name
            End Get

            Set(ByVal value As String)
                If (Me.carrier_name <> value) Then
                    Me.carrier_name = value
                End If
            End Set

        End Property

        Public Property _insurance_carrier() As String
            Get
                Return Me.insurance_carrier
            End Get

            Set(ByVal value As String)
                If (Me.insurance_carrier <> value) Then
                    Me.insurance_carrier = value
                End If

            End Set

        End Property

        Public Property _insurance_eff_date() As String
            Get
                Return Me.insurance_eff_date
            End Get

            Set(ByVal value As String)
                If (Me.insurance_eff_date <> value) Then
                    Me.insurance_eff_date = value
                End If

            End Set

        End Property

        Public Property _insurance_expiration_date() As String
            Get
                Return Me.insurance_expiration_date
            End Get

            Set(ByVal value As String)
                If (Me.insurance_expiration_date <> value) Then
                    Me.insurance_expiration_date = value
                End If

            End Set

        End Property

        Public Property _termination_date() As String
            Get
                Return Me.termination_date
            End Get

            Set(ByVal value As String)
                If (Me.termination_date <> value) Then
                    Me.termination_date = value
                End If

            End Set

        End Property

        Public Property _effective_date() As String
            Get
                Return Me.effective_date
            End Get

            Set(ByVal value As String)
                If (Me.effective_date <> value) Then
                    Me.effective_date = value
                End If

            End Set

        End Property

        Public Property _ErrMsg() As String
            Get
                Return Me.ErrMsg
            End Get

            Set(ByVal value As String)
                If (Me.ErrMsg <> value) Then
                    Me.ErrMsg = value
                End If

            End Set

        End Property
    End Class
    ''Added by Rajaganapathy P - End

    ''Added by K.Jusmitha - Start
    <WebMethod(EnableSession:=True)>
    Public Function MngStuCarInfoDtls(ByVal injuryid As String, ByVal priinsid As String) As System.Collections.Generic.List(Of MngStuCarInfoDtlsList)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Validateda As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet
        Dim list As New System.Collections.Generic.List(Of MngStuCarInfoDtlsList)()

        Try
            Dim counter As Integer = 0
            Dim l_querystr As String
            l_querystr = " SELECT " &
                         " ii.stu_id " &
                         " , (SELECT hc.hc_npi FROM health_centers hc WHERE hc.grp_id = gabi.grp_id AND hc.athletic_billing_center_flag = 'Y' )  GNPI" &
                         " , (SELECT name FROM groups WHERE grp_id = gabi.grp_id )      GNAME" &
                         " , sii.group_number                                           GRPNUM" &
                         " , (SELECT hc.hc_tin FROM health_centers hc WHERE hc.grp_id = gabi.grp_id AND hc.athletic_billing_center_flag = 'Y' )  GRPTIN " &
                         " , ads_pre_auth_pkg.get_cue_prov_name(ii.billing_pm_res_id, gabi.grp_id, gabi.bill_through_amd_flag,sii.ins_car_id, sii.pm_ins_car_id)         provider_name_npi " &
                         " , (SELECT TRIM(name)  " &
                                " || DECODE(suffix, NULL, NULL, ' ' || trim(suffix) )   " &
                                " || DECODE(first_name, null, '', ', ')   " &
                                " || TRIM(first_name )  " &
                                " || DECODE(middle_initial, NULL, NULL, ' ' || trim(middle_initial))	 " &
                            " FROM parties WHERE pty_id = stu.pty_id)                                       student_name   " &
                         " , TO_CHAR((SELECT birth_date FROM parties WHERE pty_id = stu.pty_id), 'MM-DD-YYYY')   student_dob " &
                         " , NVL(pic.vivature_payer_desc, ic.carrier_name)	                                                    carrier_name " &
                         " , sii.policy_number                                                              policyNum	 " &
                         " , stu.student_id                                                                 studentID " &
                         " , sii.primary_ssn_id	                                                            pssn" &
                         " , sii.primary_insured_name||', '|| sii.primary_insured_first_name                SubscriberName" &
                         " , COALESCE " &
                                 " ( " &
                                  " DECODE(gabi.bill_through_amd_flag, 'Y'   " &
                                   " , (SELECT pre_auth_phone FROM insurance_carriers WHERE ins_car_id = sii.ins_car_id)   " &
                                   " , (SELECT pre_auth_phone FROM pm_insurance_carriers WHERE pm_ins_car_id = sii.pm_ins_car_id)   " &
                                  " ) " &
                                  " , sii.pre_auth_phone  " &
                                  " , DECODE(gabi.bill_through_amd_flag, 'Y'   " &
                                   " , (SELECT benefit_phone FROM insurance_carriers WHERE ins_car_id = sii.ins_car_id)   " &
                                   " , (SELECT benefit_phone FROM pm_insurance_carriers WHERE pm_ins_car_id = sii.pm_ins_car_id)   " &
                                   " ) " &
                                  " , sii.carrier_phone " &
                                 " )                                                                        pre_auth_phone " &
                         " , TO_CHAR(ii.injury_date, 'MM-DD-YYYY')	                                        injury_date " &
                         " , (SELECT  " &
                                " LISTAGG(ecs_pkg.get_icd_code(inj_dtl_id, GREATEST(ecs_pkg.icd10_eff_date, ii.injury_date)), ', ') WITHIN GROUP (ORDER BY inj_dtl_id)  " &
                            " FROM  " &
                                " injury_details " &
                            " WHERE " &
                                    " inj_inc_id =  " & injuryid &
                         " )  	                                                                             dx_codes " &
                        " , ( " &
                            " SELECT  " &
                                " LISTAGG(cpt_code, ', ') WITHIN GROUP (ORDER BY cpt_code)   " &
                            " FROM  " &
                            " ( " &
                                " SELECT " &
                                    " DISTINCT cpt_code " &
                                " FROM " &
                                    " doctor_orders do  " &
                                    " JOIN doctor_order_details dod ON (dod.doc_order_id = do.doc_order_id) " &
                                    " JOIN treatments t ON (t.trmt_mod_id = dod.trmt_mod_id AND t.billable_flag = 'Y') " &
                                " WHERE " &
                                    " do.inj_inc_id = " & injuryid &
                            " ) " &
                        " )  cpt_codes  " &
                        " FROM " &
                             " injury_incidents                 ii " &
                             " JOIN students				    stu	 ON ( stu.stu_id = ii.stu_id ) " &
                             " JOIN group_amd_billing_info	    gabi ON ( gabi.grp_id = stu.grp_id ) " &
                             " JOIN student_insurance_info      sii  ON ( sii.stu_id = stu.stu_id )  " &
                             " LEFT JOIN insurance_carriers	    ic	 ON	( ic.ins_car_id = sii.ins_car_id ) " &
                             " LEFT JOIN pm_insurance_carriers  pic  ON	( pic.pm_ins_car_id = sii.pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' ) " &
                        " WHERE " &
                             " ii.inj_inc_id = " & injuryid &
                             " AND sii.stu_ins_info_id = " & priinsid

            Dim command As New OracleCommand(l_querystr, con)
            con.Open()
            Validateda = New OracleDataAdapter(command)
            Validateda.Fill(Validateds)

            For Each Validatedr As DataRow In Validateds.Tables(0).Rows
                Dim PreAuthDetails As New MngStuCarInfoDtlsList()

                PreAuthDetails._carrier_name = Validatedr.Item("carrier_name").ToString
                PreAuthDetails._GNAME = Validatedr.Item("GNAME").ToString
                PreAuthDetails._pre_auth_phone = Validatedr.Item("pre_auth_phone").ToString
                PreAuthDetails._policyNum = Validatedr.Item("policyNum").ToString
                PreAuthDetails._GNPI = Validatedr.Item("GNPI").ToString
                PreAuthDetails._provider_name_npi = Validatedr.Item("provider_name_npi").ToString
                PreAuthDetails._student_name = Validatedr.Item("student_name").ToString
                PreAuthDetails._student_dob = Validatedr.Item("student_dob").ToString
                PreAuthDetails._studentID = Validatedr.Item("studentID").ToString
                PreAuthDetails._injury_date = Validatedr.Item("injury_date").ToString
                PreAuthDetails._dx_codes = Validatedr.Item("dx_codes").ToString
                PreAuthDetails._cpt_codes = Validatedr.Item("cpt_codes").ToString
                PreAuthDetails._SubscriberName = Validatedr.Item("SubscriberName").ToString
                PreAuthDetails._pssn = Validatedr.Item("pssn").ToString
                PreAuthDetails._GRPNUM = Validatedr.Item("GRPNUM").ToString
                PreAuthDetails._GRPTIN = Validatedr.Item("GRPTIN").ToString
                list.Add(PreAuthDetails)
            Next

        Catch ex As Exception
            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally

            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return list
    End Function
    Public Class MngStuCarInfoDtlsList
        Private pre_auth_phone, carrier_name, provider_name_npi, policyNum, GNPI, GRPTIN, GNAME, GRPNUM, SubscriberName, pssn, provider_npi, provider_name, student_name, student_dob, studentID, injury_date, dx_codes, cpt_codes As String

        Public Property _provider_name_npi() As String
            Get
                Return Me.provider_name_npi
            End Get

            Set(ByVal value As String)
                If (Me.provider_name_npi <> value) Then
                    Me.provider_name_npi = value
                End If
            End Set

        End Property

        Public Property _GRPTIN() As String
            Get
                Return Me.GRPTIN
            End Get

            Set(ByVal value As String)
                If (Me.GRPTIN <> value) Then
                    Me.GRPTIN = value
                End If
            End Set

        End Property

        Public Property _GRPNUM() As String
            Get
                Return Me.GRPNUM
            End Get

            Set(ByVal value As String)
                If (Me.GRPNUM <> value) Then
                    Me.GRPNUM = value
                End If
            End Set

        End Property

        Public Property _pre_auth_phone() As String
            Get
                Return Me.pre_auth_phone
            End Get

            Set(ByVal value As String)
                If (Me.pre_auth_phone <> value) Then
                    Me.pre_auth_phone = value
                End If

            End Set

        End Property

        Public Property _carrier_name() As String
            Get
                Return Me.carrier_name
            End Get

            Set(ByVal value As String)
                If (Me.carrier_name <> value) Then
                    Me.carrier_name = value
                End If

            End Set

        End Property

        Public Property _policyNum() As String
            Get
                Return Me.policyNum
            End Get

            Set(ByVal value As String)
                If (Me.policyNum <> value) Then
                    Me.policyNum = value
                End If

            End Set

        End Property

        Public Property _GNPI() As String
            Get
                Return Me.GNPI
            End Get

            Set(ByVal value As String)
                If (Me.GNPI <> value) Then
                    Me.GNPI = value
                End If

            End Set

        End Property

        Public Property _GNAME() As String
            Get
                Return Me.GNAME
            End Get

            Set(ByVal value As String)
                If (Me.GNAME <> value) Then
                    Me.GNAME = value
                End If

            End Set

        End Property

        Public Property _provider_npi() As String
            Get
                Return Me.provider_npi
            End Get

            Set(ByVal value As String)
                If (Me.provider_npi <> value) Then
                    Me.provider_npi = value
                End If

            End Set

        End Property

        Public Property _provider_name() As String
            Get
                Return Me.provider_name
            End Get

            Set(ByVal value As String)
                If (Me.provider_name <> value) Then
                    Me.provider_name = value
                End If

            End Set

        End Property

        Public Property _student_name() As String
            Get
                Return Me.student_name
            End Get

            Set(ByVal value As String)
                If (Me.student_name <> value) Then
                    Me.student_name = value
                End If

            End Set

        End Property

        Public Property _student_dob() As String
            Get
                Return Me.student_dob
            End Get

            Set(ByVal value As String)
                If (Me.student_dob <> value) Then
                    Me.student_dob = value
                End If

            End Set

        End Property

        Public Property _studentID() As String
            Get
                Return Me.studentID
            End Get

            Set(ByVal value As String)
                If (Me.studentID <> value) Then
                    Me.studentID = value
                End If

            End Set

        End Property

        Public Property _injury_date() As String
            Get
                Return Me.injury_date
            End Get

            Set(ByVal value As String)
                If (Me.injury_date <> value) Then
                    Me.injury_date = value
                End If

            End Set

        End Property

        Public Property _dx_codes() As String
            Get
                Return Me.dx_codes
            End Get

            Set(ByVal value As String)
                If (Me.dx_codes <> value) Then
                    Me.dx_codes = value
                End If

            End Set

        End Property

        Public Property _cpt_codes() As String
            Get
                Return Me.cpt_codes
            End Get

            Set(ByVal value As String)
                If (Me.cpt_codes <> value) Then
                    Me.cpt_codes = value
                End If

            End Set

        End Property

        Public Property _SubscriberName() As String
            Get
                Return Me.SubscriberName
            End Get

            Set(ByVal value As String)
                If (Me.SubscriberName <> value) Then
                    Me.SubscriberName = value
                End If

            End Set

        End Property

        Public Property _pssn() As String
            Get
                Return Me.pssn
            End Get

            Set(ByVal value As String)
                If (Me.pssn <> value) Then
                    Me.pssn = value
                End If

            End Set

        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function MngViewPreAuthInfo(ByVal AdsPreAutQueTxnID As String) As System.Collections.Generic.List(Of MngViewPreAuthInfoList)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Validateda As New OracleDataAdapter
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet
        Dim list As New System.Collections.Generic.List(Of MngViewPreAuthInfoList)()

        Try
            Dim counter As Integer = 0
            Dim l_querystr As String
            l_querystr = " SELECT " &
                                  " ii.stu_id " &
                                  " , (SELECT hc.hc_npi FROM health_centers hc WHERE hc.grp_id = gabi.grp_id AND hc.athletic_billing_center_flag = 'Y' )  GNPI  " &
                                  " , (SELECT name FROM groups WHERE grp_id = gabi.grp_id )      GNAME " &
                                  " , sii.group_number                                           GRPNUM  " &
                                  " , (SELECT hc.hc_tin FROM health_centers hc WHERE hc.grp_id = gabi.grp_id AND hc.athletic_billing_center_flag = 'Y' )  GRPTIN " &
                                  " , ads_pre_auth_pkg.get_cue_prov_name(ii.billing_pm_res_id, gabi.grp_id, gabi.bill_through_amd_flag,sii.ins_car_id, sii.pm_ins_car_id)         provider_name_npi   " &
                                  " , (SELECT TRIM(name) " &
                                         " || DECODE(suffix, NULL, NULL, ' ' || trim(suffix) ) " &
                                         " || DECODE(first_name, null, '', ', ') " &
                                         " || TRIM(first_name ) " &
                                         " || DECODE(middle_initial, NULL, NULL, ' ' || trim(middle_initial))	" &
                                     " From parties Where pty_id = stu.pty_id)                                            student_name " &
                                  " , TO_CHAR((SELECT birth_date FROM parties WHERE pty_id = stu.pty_id), 'MM-DD-YYYY')   student_dob " &
                                  " , NVL(pic.vivature_payer_desc, ic.carrier_name)                                       carrier_name " &
                                  " , sii.policy_number                                                                   policyNum " &
                                  " , stu.student_id                                                                      studentID " &
                                  " , sii.primary_ssn_id	                                                                 pssn " &
                                  " , sii.primary_insured_name||', '|| sii.primary_insured_first_name                     SubscriberName " &
                                  " , COALESCE   " &
                                    " (   " &
                                       " DECODE(gabi.bill_through_amd_flag, 'Y' " &
                                            " , (SELECT pre_auth_phone FROM insurance_carriers WHERE ins_car_id = sii.ins_car_id)" &
                                            " , (SELECT pre_auth_phone FROM pm_insurance_carriers WHERE pm_ins_car_id = sii.pm_ins_car_id)" &
                                       " )" &
                                       " , sii.pre_auth_phone " &
                                       " , DECODE(gabi.bill_through_amd_flag, 'Y'" &
                                           " , (SELECT benefit_phone FROM insurance_carriers WHERE ins_car_id = sii.ins_car_id)" &
                                           " , (SELECT benefit_phone FROM pm_insurance_carriers WHERE pm_ins_car_id = sii.pm_ins_car_id)" &
                                       " )" &
                                       " , sii.carrier_phone " &
                                    " )                                                                                 pre_auth_phone " &
                                   " , TO_CHAR(ii.injury_date, 'MM-DD-YYYY')	                                        injury_date " &
                                  " ,    (SELECT  " &
                                            " LISTAGG(ecs_pkg.get_icd_code(inj_dtl_id, GREATEST(ecs_pkg.icd10_eff_date, ii.injury_date)), ', ') WITHIN GROUP (ORDER BY inj_dtl_id)  " &
                                        " FROM  " &
                                            " injury_details " &
                                        " WHERE " &
                                               " inj_inc_id = ( SELECT inj_inc_id FROM ads_pre_auth_queue_txns WHERE  ads_pre_aut_que_txn_id = " & AdsPreAutQueTxnID & " )  " &
                                    ")                                               dx_codes " &
                                    " , ( " &
                                            " SELECT  " &
                                                " LISTAGG(cpt_code, ', ') WITHIN GROUP (ORDER BY cpt_code)   " &
                                            " FROM  " &
                                            " ( " &
                                                " SELECT " &
                                                    " DISTINCT cpt_code " &
                                                " FROM " &
                                                    " doctor_orders do  " &
                                                    " JOIN doctor_order_details dod ON (dod.doc_order_id = do.doc_order_id) " &
                                                    " JOIN treatments t ON (t.trmt_mod_id = dod.trmt_mod_id AND t.billable_flag = 'Y') " &
                                                " WHERE " &
                                                    " do.inj_inc_id = apaqt.inj_inc_id " &
                                            " ) " &
                                        " )  cpt_codes  " &
                                   " , apa.authorization_number                                                         authorizationNumber " &
                                   " , apa.visit_count                                                                  visitCount " &
                                   " , TO_CHAR(apa.effective_date, 'MM-DD-YYYY')	                                    effective_date " &
                                   " , TO_CHAR(apa.termination_date, 'MM-DD-YYYY')                                      termination_date " &
                                   " , (SELECT LISTAGG(dx_code, ',') WITHIN GROUP (ORDER BY ads_pre_auth_dx_id) FROM ads_pre_auth_dx_codes WHERE ads_pre_auth_id = apaqt.ads_pre_auth_id)	 	dx_code " &
                                   " , (SELECT LISTAGG(cpt_code, ',') WITHIN GROUP (ORDER BY ads_pre_auth_cpt_id) FROM ads_pre_auth_cpt_codes WHERE ads_pre_auth_id = apaqt.ads_pre_auth_id) 	cpt_code " &
                                   " , apa.comments                                                                     comments " &
                         " FROM " &
                                " ads_pre_auth_queue_txns          apaqt " &
                                " JOIN injury_incidents			   ii   ON ( ii.inj_inc_id = apaqt.inj_inc_id ) " &
                                " JOIN students				       stu	ON ( stu.stu_id = ii.stu_id )" &
                                " JOIN group_amd_billing_info	   gabi ON ( gabi.grp_id = stu.grp_id) " &
                                " JOIN student_insurance_info      sii  ON ( sii.stu_ins_info_id = apaqt.stu_ins_info_id ) " &
                                " JOIN ads_pre_auths	           apa	ON ( apa.ads_pre_auth_id = apaqt.ads_pre_auth_id ) " &
                                " LEFT JOIN insurance_carriers	   ic	ON ( ic.ins_car_id = sii.ins_car_id ) " &
                                " LEFT JOIN pm_insurance_carriers  pic 	ON ( pic.pm_ins_car_id = sii.pm_ins_car_id AND gabi.bill_through_amd_flag = 'N' ) " &
                        " WHERE " &
                                " apaqt.ads_pre_aut_que_txn_id = " & AdsPreAutQueTxnID

            Dim command As New OracleCommand(l_querystr, con)
            con.Open()
            Validateda = New OracleDataAdapter(command)
            Validateda.Fill(Validateds)

            For Each Validatedr As DataRow In Validateds.Tables(0).Rows
                Dim PreAuthDetails As New MngViewPreAuthInfoList()
                PreAuthDetails._carrier_name = Validatedr.Item("carrier_name").ToString
                PreAuthDetails._GNAME = Validatedr.Item("GNAME").ToString
                PreAuthDetails._pre_auth_phone = Validatedr.Item("pre_auth_phone").ToString
                PreAuthDetails._policyNum = Validatedr.Item("policyNum").ToString
                PreAuthDetails._GNPI = Validatedr.Item("GNPI").ToString
                PreAuthDetails._provider_name_npi = Validatedr.Item("provider_name_npi").ToString
                PreAuthDetails._student_name = Validatedr.Item("student_name").ToString
                PreAuthDetails._student_dob = Validatedr.Item("student_dob").ToString
                PreAuthDetails._studentID = Validatedr.Item("studentID").ToString
                PreAuthDetails._injury_date = Validatedr.Item("injury_date").ToString
                PreAuthDetails._dx_codes = Validatedr.Item("dx_codes").ToString
                PreAuthDetails._cpt_codes = Validatedr.Item("cpt_codes").ToString
                PreAuthDetails._SubscriberName = Validatedr.Item("SubscriberName").ToString
                PreAuthDetails._pssn = Validatedr.Item("pssn").ToString
                PreAuthDetails._GRPNUM = Validatedr.Item("GRPNUM").ToString
                PreAuthDetails._GRPTIN = Validatedr.Item("GRPTIN").ToString
                PreAuthDetails._authorizationNumber = Validatedr.Item("authorizationNumber").ToString
                PreAuthDetails._visitCount = Validatedr.Item("visitCount").ToString
                PreAuthDetails._effective_date = Validatedr.Item("effective_date").ToString
                PreAuthDetails._termination_date = Validatedr.Item("termination_date").ToString
                PreAuthDetails._dx_code = Validatedr.Item("dx_code").ToString
                PreAuthDetails._cpt_code = Validatedr.Item("cpt_code").ToString
                PreAuthDetails._comments = Validatedr.Item("comments").ToString
                list.Add(PreAuthDetails)
            Next

        Catch ex As Exception
            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally

            If CBool(con.State) Then
                Validateda.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return list
    End Function
    Public Class MngViewPreAuthInfoList
        Private pre_auth_phone, carrier_name, provider_name_npi, policyNum, GNPI, GRPTIN, GNAME, GRPNUM, SubscriberName, pssn, provider_npi, provider_name, student_name, student_dob, studentID, injury_date, dx_codes, cpt_codes, authorizationNumber, visitCount, effective_date, termination_date, dx_code, cpt_code, comments As String

        Public Property _provider_name_npi() As String
            Get
                Return Me.provider_name_npi
            End Get

            Set(ByVal value As String)
                If (Me.provider_name_npi <> value) Then
                    Me.provider_name_npi = value
                End If
            End Set

        End Property

        Public Property _GRPTIN() As String
            Get
                Return Me.GRPTIN
            End Get

            Set(ByVal value As String)
                If (Me.GRPTIN <> value) Then
                    Me.GRPTIN = value
                End If
            End Set

        End Property

        Public Property _GRPNUM() As String
            Get
                Return Me.GRPNUM
            End Get

            Set(ByVal value As String)
                If (Me.GRPNUM <> value) Then
                    Me.GRPNUM = value
                End If
            End Set

        End Property

        Public Property _pre_auth_phone() As String
            Get
                Return Me.pre_auth_phone
            End Get

            Set(ByVal value As String)
                If (Me.pre_auth_phone <> value) Then
                    Me.pre_auth_phone = value
                End If

            End Set

        End Property

        Public Property _carrier_name() As String
            Get
                Return Me.carrier_name
            End Get

            Set(ByVal value As String)
                If (Me.carrier_name <> value) Then
                    Me.carrier_name = value
                End If

            End Set

        End Property

        Public Property _policyNum() As String
            Get
                Return Me.policyNum
            End Get

            Set(ByVal value As String)
                If (Me.policyNum <> value) Then
                    Me.policyNum = value
                End If

            End Set

        End Property

        Public Property _GNPI() As String
            Get
                Return Me.GNPI
            End Get

            Set(ByVal value As String)
                If (Me.GNPI <> value) Then
                    Me.GNPI = value
                End If

            End Set

        End Property

        Public Property _GNAME() As String
            Get
                Return Me.GNAME
            End Get

            Set(ByVal value As String)
                If (Me.GNAME <> value) Then
                    Me.GNAME = value
                End If

            End Set

        End Property

        Public Property _provider_npi() As String
            Get
                Return Me.provider_npi
            End Get

            Set(ByVal value As String)
                If (Me.provider_npi <> value) Then
                    Me.provider_npi = value
                End If

            End Set

        End Property

        Public Property _provider_name() As String
            Get
                Return Me.provider_name
            End Get

            Set(ByVal value As String)
                If (Me.provider_name <> value) Then
                    Me.provider_name = value
                End If

            End Set

        End Property

        Public Property _student_name() As String
            Get
                Return Me.student_name
            End Get

            Set(ByVal value As String)
                If (Me.student_name <> value) Then
                    Me.student_name = value
                End If

            End Set

        End Property

        Public Property _student_dob() As String
            Get
                Return Me.student_dob
            End Get

            Set(ByVal value As String)
                If (Me.student_dob <> value) Then
                    Me.student_dob = value
                End If

            End Set

        End Property

        Public Property _studentID() As String
            Get
                Return Me.studentID
            End Get

            Set(ByVal value As String)
                If (Me.studentID <> value) Then
                    Me.studentID = value
                End If

            End Set

        End Property

        Public Property _injury_date() As String
            Get
                Return Me.injury_date
            End Get

            Set(ByVal value As String)
                If (Me.injury_date <> value) Then
                    Me.injury_date = value
                End If

            End Set

        End Property

        Public Property _dx_codes() As String
            Get
                Return Me.dx_codes
            End Get

            Set(ByVal value As String)
                If (Me.dx_codes <> value) Then
                    Me.dx_codes = value
                End If

            End Set

        End Property

        Public Property _cpt_codes() As String
            Get
                Return Me.cpt_codes
            End Get

            Set(ByVal value As String)
                If (Me.cpt_codes <> value) Then
                    Me.cpt_codes = value
                End If

            End Set

        End Property

        Public Property _SubscriberName() As String
            Get
                Return Me.SubscriberName
            End Get

            Set(ByVal value As String)
                If (Me.SubscriberName <> value) Then
                    Me.SubscriberName = value
                End If

            End Set

        End Property

        Public Property _pssn() As String
            Get
                Return Me.pssn
            End Get

            Set(ByVal value As String)
                If (Me.pssn <> value) Then
                    Me.pssn = value
                End If

            End Set

        End Property

        Public Property _authorizationNumber() As String
            Get
                Return Me.authorizationNumber
            End Get

            Set(ByVal value As String)
                If (Me.authorizationNumber <> value) Then
                    Me.authorizationNumber = value
                End If
            End Set

        End Property

        Public Property _visitCount() As String
            Get
                Return Me.visitCount
            End Get

            Set(ByVal value As String)
                If (Me.visitCount <> value) Then
                    Me.visitCount = value
                End If
            End Set

        End Property

        Public Property _effective_date() As String
            Get
                Return Me.effective_date
            End Get

            Set(ByVal value As String)
                If (Me.effective_date <> value) Then
                    Me.effective_date = value
                End If
            End Set

        End Property

        Public Property _termination_date() As String
            Get
                Return Me.termination_date
            End Get

            Set(ByVal value As String)
                If (Me.termination_date <> value) Then
                    Me.termination_date = value
                End If
            End Set

        End Property

        Public Property _dx_code() As String
            Get
                Return Me.dx_code
            End Get

            Set(ByVal value As String)
                If (Me.dx_code <> value) Then
                    Me.dx_code = value
                End If

            End Set

        End Property

        Public Property _cpt_code() As String
            Get
                Return Me.cpt_code
            End Get

            Set(ByVal value As String)
                If (Me.cpt_code <> value) Then
                    Me.cpt_code = value
                End If

            End Set

        End Property

        Public Property _comments() As String
            Get
                Return Me.comments
            End Get

            Set(ByVal value As String)
                If (Me.comments <> value) Then
                    Me.comments = value
                End If

            End Set

        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Function GetCarrierName(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"

        EnterKeyCond = String.Format(" AND NVL(pic.vivature_payer_desc, ic.carrier_name) like '{0}' ", matchStr)

        If context("matchStr").ToString <> "" Then

            query = " SELECT " &
                             " stu_ins_info_id " &
                             " , NVL(pic.vivature_payer_desc, ic.carrier_name)  PriCarrierName    " &
                             " , NVL(pic.address_1, ic.address_1)		        car_address_1    " &
                             " , NVL(pic.address_2, ic.address_2)		        car_address_2    " &
                             " , NVL(pic.city, ic.city)		        	        car_city    " &
                             " , NVL(pic.addr_state, ic.state)		            car_state   " &
                             " , NVL(pic.zip, ic.zip)		            	    car_zip    " &
                    " FROM " &
                            " student_insurance_info            sii     " &
                            " LEFT JOIN insurance_carriers	    ic  ON	( ic.ins_car_id = sii.ins_car_id )   " &
                            " LEFT JOIN pm_insurance_carriers   pic ON	( pic.pm_ins_car_id = sii.pm_ins_car_id )  " &
                    " WHERE " &
                          " sii.stu_id = " & context("StuID") &
                          " AND sii.insurance_category = 'PRIMARY' " &
                          " AND sii.delete_flag = 'N' " &
                            EnterKeyCond

            Dim con As New OracleConnection
            con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daCarrier As New OracleDataAdapter(cmd)
            Dim dtCarrier As New DataTable()
            Try
                con.Open()
                daCarrier.Fill(dtCarrier)
                For Each dtRow As DataRow In dtCarrier.Rows
                    itemData = New RadComboBoxItemData()
                    itemData.Text = dtRow("PriCarrierName").ToString()
                    itemData.Value = dtRow("stu_ins_info_id").ToString()
                    itemData.Attributes("car_address_1") = dtRow("car_address_1").ToString()
                    itemData.Attributes("car_address_2") = dtRow("car_address_2").ToString()
                    itemData.Attributes("car_city") = dtRow("car_city").ToString()
                    itemData.Attributes("car_state") = dtRow("car_state").ToString()
                    itemData.Attributes("car_zip") = dtRow("car_zip").ToString()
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
                dtCarrier.Dispose()
                daCarrier.Dispose()
                con.Close()
                cmd.Dispose()
            End Try
        End If
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetInjuryList(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim EnterKeyCond As String = ""
        Dim query As String
        Dim matchStr As String = ""
        Dim l_sqlConnStr As New ConnString
        Dim whereCond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        matchStr = context("matchStr").ToString.ToUpper & "%"
        If context("AdsPreAuthID") = "NULL" Then
            ''While Insert
            query = " SELECT " &
                    " ii.inj_inc_id " &
                    " , TO_CHAR(ii.injury_date,'MM-DD-YYYY') 	injury_date  " &
                    " , ba.description body_area " &
                    " , bp.description body_part " &
                " FROM " &
                    " injury_incidents              ii " &
                    " JOIN body_areas              	ba   	ON (ba.body_area_id = ii.body_area_id)   " &
                    " JOIN body_parts               bp   	ON (bp.body_part_id = ii.body_part_id) " &
                    " JOIN students                 stu  	ON (stu.stu_id = ii.stu_id) " &
                    " JOIN group_amd_billing_info	gabi 	ON (gabi.grp_id = stu.grp_id) " &
                " WHERE " &
                    " gabi.pre_auth_start_date <= ii.injury_date " &
                    " AND  ii.stu_id = " & context("StuID") & "" &
                    " AND ((" & context("InjIncID") & " IS NULL) OR  (" & context("InjIncID") & " IS NOT NULL AND ii.inj_inc_id = " & context("InjIncID") & ")) " &
                " ORDER BY " &
                    " ii.inj_inc_id "

        Else
            ''While Edit
            query = " SELECT " &
                    " ii.inj_inc_id " &
                    " , TO_CHAR(ii.injury_date,'MM-DD-YYYY') 	injury_date  " &
                    " , ba.description body_area " &
                    " , bp.description body_part " &
                    " , aq.ads_pre_aut_que_txn_id 		        txn_id " &
                    " , aq.renew_flag " &
                " FROM " &
                    " ads_pre_auth_queue_txns       aq    " &
                    " JOIN injury_incidents         ii	    ON (aq.inj_inc_id = ii.inj_inc_id) " &
                    " JOIN body_areas               ba   	ON (ba.body_area_id = ii.body_area_id) " &
                    " JOIN body_parts               bp   	ON (bp.body_part_id = ii.body_part_id) " &
                    " JOIN students                 stu  	ON (stu.stu_id = ii.stu_id) " &
                    " JOIN group_amd_billing_info	gabi 	ON (gabi.grp_id = stu.grp_id) " &
                " WHERE " &
                    " gabi.pre_auth_start_date <= ii.injury_date " &
                    " AND ((" & context("StuID") & " IS NULL)     OR  (" & context("StuID") & " IS NOT NULL AND ii.stu_id = " & context("StuID") & ")) " &
                    " AND ((" & context("InjIncID") & " IS NULL)  OR  (" & context("InjIncID") & " IS NOT NULL AND ii.inj_inc_id = " & context("InjIncID") & ")) " &
                    " AND aq.ads_pre_auth_id = " & context("AdsPreAuthID") &
                " ORDER BY " &
                    " ii.inj_inc_id " &
                    " , aq.ads_pre_aut_que_txn_id "
        End If

        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daCarrier As New OracleDataAdapter(cmd)
        Dim dtCarrier As New DataTable()
        Try
            con.Open()
            daCarrier.Fill(dtCarrier)
            For Each dtRow As DataRow In dtCarrier.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("inj_inc_id").ToString()
                itemData.Attributes("inj_inc_id") = dtRow("inj_inc_id").ToString()
                itemData.Attributes("injury_date") = dtRow("injury_date").ToString()
                itemData.Attributes("body_area") = dtRow("body_area").ToString()
                itemData.Attributes("body_part") = dtRow("body_part").ToString()
                If context("AdsPreAuthID") <> "NULL" Then
                    itemData.Value = dtRow("txn_id").ToString()
                    itemData.Attributes("txn_id") = dtRow("txn_id").ToString()
                    itemData.Attributes("renew_flag") = dtRow("renew_flag").ToString()
                Else
                    itemData.Value = dtRow("inj_inc_id").ToString()
                    itemData.Attributes("txn_id") = ""
                    itemData.Attributes("renew_flag") = ""
                End If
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
            dtCarrier.Dispose()
            daCarrier.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    ''Added by K.Jusmitha - End

    ''Added by C.S. Priyanka- Start
    <WebMethod(EnableSession:=True)>
    Public Function GetInjDet(ByVal injury_id As String) As Generic.List(Of InjuryDetails)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim InjDetList As New System.Collections.Generic.List(Of InjuryDetails)
        Dim daInjDet As New OracleDataAdapter
        Dim dsInjDet As New DataSet
        Dim l_inj_det As New InjuryDetails
        Try
            query = " SELECT " &
                              "   vaii.sport " &
                              " , vaii.body_area " &
                              " , vaii.body_part " &
                              " , vaii.injury_side " &
                              " , vaii.play_status " &
                              " , vaid.injury " &
                              " , vaid.site " &
                              " , vaid.severity " &
                              " , vaii.injury_date " &
                        " FROM " &
                              " vw_athletic_injury_incidents vaii " &
                              " JOIN vw_athletic_injury_details vaid ON(vaid.inj_inc_id=vaii.inj_inc_id) " &
                        " WHERE " &
                            " vaii.inj_inc_id= " & injury_id

            con.Open()
            cmd = New OracleCommand(query, con)
            daInjDet.SelectCommand = cmd
            daInjDet.Fill(dsInjDet)
            For Each drInjDet As DataRow In dsInjDet.Tables(0).Rows
                l_inj_det = New InjuryDetails
                l_inj_det.Sport = drInjDet("sport").ToString
                l_inj_det.BodyArea = drInjDet("body_area").ToString
                l_inj_det.BodyPart = drInjDet("body_part").ToString
                l_inj_det.InjurySide = drInjDet("injury_side").ToString
                l_inj_det.PlayStatus = drInjDet("play_status").ToString
                l_inj_det.Injury = drInjDet("injury").ToString
                l_inj_det.Site = drInjDet("site").ToString
                l_inj_det.Severity = drInjDet("severity").ToString
                l_inj_det.InjuryDate = Format(drInjDet("injury_date"), "MM-dd-yyyy").ToString
                l_inj_det.ErrMsg = "SUCCESS"
                InjDetList.Add(l_inj_det)
            Next
        Catch ex As Exception
            l_inj_det = New InjuryDetails
            l_inj_det.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InjDetList.Add(l_inj_det)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return InjDetList
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetTrmtDet(ByVal injury_id As String) As Generic.List(Of TreatmentDetails)
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim query As String
        Dim InjTrmtList As New System.Collections.Generic.List(Of TreatmentDetails)
        Dim daTrmtDet As New OracleDataAdapter
        Dim dsTrmtDet As New DataSet
        Dim l_trmt_det As New TreatmentDetails
        Try
            query = " SELECT " &
                            "   TO_CHAR(th.treatment_date,'MM-dd-yyyy') treatment_date " &
                            " , t.treatment " &
                            " , t.treatment_type " &
                            " , td.procedure_code " &
                            " , td.units " &
                        " FROM " &
                            " treatment_hdrs th " &
                            " JOIN treatment_details td ON(td.treat_hdr_id=th.treat_hdr_id) " &
                            " JOIN treatments t ON(t.trmt_mod_id=td.trmt_mod_id) " &
                        " WHERE " &
                            " th.inj_inc_id= " & injury_id &
                        " ORDER BY " &
                            " th.treatment_date "

            con.Open()
            cmd = New OracleCommand(query, con)
            daTrmtDet.SelectCommand = cmd
            daTrmtDet.Fill(dsTrmtDet)
            For Each drTrmtDet As DataRow In dsTrmtDet.Tables(0).Rows
                l_trmt_det = New TreatmentDetails
                l_trmt_det.TrmtDate = drTrmtDet("treatment_date").ToString
                l_trmt_det.Treatment = drTrmtDet("treatment").ToString
                l_trmt_det.TrmtType = drTrmtDet("treatment_type").ToString
                l_trmt_det.ProcCode = drTrmtDet("procedure_code").ToString
                l_trmt_det.Units = drTrmtDet("units").ToString
                l_trmt_det.ErrMsg = "SUCCESS"
                InjTrmtList.Add(l_trmt_det)
            Next
        Catch ex As Exception
            l_trmt_det = New TreatmentDetails
            l_trmt_det.ErrMsg = ex.Message.ToString.Replace("""", "'")
            InjTrmtList.Add(l_trmt_det)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return InjTrmtList
    End Function
    Public Class InjuryDetails
        Private _Sport As String
        Private _BodyArea As String
        Private _BodyPart As String
        Private _InjurySide As String
        Private _PlayStatus As String
        Private _Injury As String
        Private _Site As String
        Private _Severity As String
        Private _InjuryDate As String
        Private _ErrMsg As String

        Public Property Sport As String
            Get
                Return Me._Sport
            End Get
            Set(ByVal value As String)
                If Me._Sport <> value Then
                    Me._Sport = value
                End If
            End Set
        End Property

        Public Property BodyArea As String
            Get
                Return _BodyArea
            End Get
            Set(ByVal value As String)
                If Me._BodyArea <> value Then
                    Me._BodyArea = value
                End If
            End Set
        End Property

        Public Property BodyPart As String
            Get
                Return Me._BodyPart
            End Get
            Set(ByVal value As String)
                If Me._BodyPart <> value Then
                    Me._BodyPart = value
                End If
            End Set
        End Property

        Public Property InjurySide As String
            Get
                Return Me._InjurySide
            End Get
            Set(ByVal value As String)
                If Me._InjurySide <> value Then
                    Me._InjurySide = value
                End If
            End Set
        End Property

        Public Property PlayStatus As String
            Get
                Return Me._PlayStatus
            End Get
            Set(ByVal value As String)
                If Me._PlayStatus <> value Then
                    Me._PlayStatus = value
                End If
            End Set
        End Property

        Public Property Injury As String
            Get
                Return Me._Injury
            End Get
            Set(ByVal value As String)
                If Me._Injury <> value Then
                    Me._Injury = value
                End If
            End Set
        End Property

        Public Property Site As String
            Get
                Return Me._Site
            End Get
            Set(ByVal value As String)
                If Me._Site <> value Then
                    Me._Site = value
                End If
            End Set
        End Property

        Public Property Severity As String
            Get
                Return Me._Severity
            End Get
            Set(ByVal value As String)
                If Me._Severity <> value Then
                    Me._Severity = value
                End If
            End Set
        End Property

        Public Property InjuryDate As String
            Get
                Return Me._InjuryDate
            End Get
            Set(ByVal value As String)
                If Me._InjuryDate <> value Then
                    Me._InjuryDate = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class
    Public Class TreatmentDetails
        Private _TrmtDate As String
        Private _Treatment As String
        Private _TrmtType As String
        Private _ProcCode As String
        Private _Units As String
        Private _Sets As String
        Private _ErrMsg As String

        Public Property TrmtDate As String
            Get
                Return Me._TrmtDate
            End Get
            Set(ByVal value As String)
                If Me._TrmtDate <> value Then
                    Me._TrmtDate = value
                End If
            End Set
        End Property

        Public Property Treatment As String
            Get
                Return _Treatment
            End Get
            Set(ByVal value As String)
                If Me._Treatment <> value Then
                    Me._Treatment = value
                End If
            End Set
        End Property

        Public Property TrmtType As String
            Get
                Return Me._TrmtType
            End Get
            Set(ByVal value As String)
                If Me._TrmtType <> value Then
                    Me._TrmtType = value
                End If
            End Set
        End Property

        Public Property ProcCode As String
            Get
                Return Me._ProcCode
            End Get
            Set(ByVal value As String)
                If Me._ProcCode <> value Then
                    Me._ProcCode = value
                End If
            End Set
        End Property

        Public Property Units As String
            Get
                Return Me._Units
            End Get
            Set(ByVal value As String)
                If Me._Units <> value Then
                    Me._Units = value
                End If
            End Set
        End Property

        Public Property Sets As String
            Get
                Return Me._Sets
            End Get
            Set(ByVal value As String)
                If Me._Sets <> value Then
                    Me._Sets = value
                End If
            End Set
        End Property

        Public Property ErrMsg As String
            Get
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

    ''Added by C.S. Priyanka- End

    <WebMethod(EnableSession:=True)>
    Public Function GetProvidersList(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim grp_id As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("grp_id").ToString <> "" Then
            grp_id = context("grp_id").ToString
        End If

        query = " SELECT " &
                             " pr.pm_res_id " &
                             " ,pr.first_name|| NVL2(pr.middle_initial, ' ' || pr.middle_initial, pr.middle_initial)  || ' ' || pr.name || ' ' || pr.title		prov_name " &
                      " FROM " &
                             " pm_resources    pr " &
                             " Join groups 	grp 	ON (grp.grp_id = pr.grp_id) " &
                     " WHERE " &
                             " pr.pre_auth_att_prov_flag = 'Y' " &
                             " And grp.grp_id =" & grp_id &
                  " ORDER BY " &
                             "prov_name"

        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daUsers As New OracleDataAdapter(cmd)
        Dim dtUsers As New DataTable()

        Try
            con.Open()
            daUsers.Fill(dtUsers)
            For Each dtRow As DataRow In dtUsers.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("prov_name").ToString
                itemData.Value = dtRow("pm_res_id").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            itemData.Attributes("ErrMsg") = ex.Message.ToString.Replace("""", "'")
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            dtUsers.Dispose()
            daUsers.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return comboData
    End Function

    ''Added by M.Madhumitha Start
    <WebMethod(EnableSession:=True)>
    Public Function GetCoverSheetCount(ByVal grp_id As String) As String
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim ErrMsg, showCoverSheetFlag As OracleParameter
        Dim query As String
        Dim result As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            Return "ERROR|Session Expired"
        End If

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Try

            query = " DECLARE" &
                        " l_edi_address_count            Number ;" &
                        " l_show_coversheet_flag         VARCHAR2(1) ;" &
                    " BEGIN" &
                            " SELECT" &
                                      " count(*)" &
                            " INTO" &
                                      " l_edi_address_count " &
                            " FROM " &
                                    " groups                  grp" &
                                    " JOIN health_centers     hc     ON ( hc.grp_id = grp.grp_id )" &
                                    " JOIN edi_837_addresses  ea   	 ON ( hc.hc_id = ea.hc_id ) " &
                            " WHERE" &
                                    " grp.grp_id = :P_GRP_ID" &
                                    " AND  hc.athletic_billing_center_flag ='Y' " &
                                    " AND ea.address_type = 'PRACTICE' ; " &
                                " IF l_edi_address_count > 0 THEN" &
                                        " l_show_coversheet_flag := 'Y' ; " &
                                " ELSE" &
                                        " l_show_coversheet_flag := 'N' ; " &
                                " END IF;" &
                            " :P_SHOW_COVERSHEET_FLAG := l_show_coversheet_flag ; " &
                            " :P_MESSAGE := 'SUCCESS' ; " &
                     " EXCEPTION " &
                                 " WHEN OTHERS THEN" &
                                 " :P_MESSAGE := SQLERRM ;" &
                     " END ;"


            con.Open()
            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grp_id

            showCoverSheetFlag = New OracleParameter("P_SHOW_COVERSHEET_FLAG", OracleType.Char, 2)   ' kksri modified on 3/25/2020 - 1 to 2
            showCoverSheetFlag.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(showCoverSheetFlag)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            showCoverSheetFlag.Value = showCoverSheetFlag.Value.ToString().Trim()   ' kksri added on 3/25/2020
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = "SUCCESS|" + showCoverSheetFlag.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    ''Added by M.Madhumitha Start
    <WebMethod(EnableSession:=True)>
    Public Function GetPreauthAttachmentType(ByVal stu_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String
        Dim result As String = "SUCCESS"
        Dim retVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()

            query = " SELECT " &
                         " att_id " &
                    " FROM " &
                         " attachments           att " &
                         " JOIN attachment_types at  ON ( at.att_typ_id = att.att_typ_id AND at.att_typ_code = 'LGSMALL' ) " &
                    " WHERE " &
                        " att.grp_id = (SELECT s.grp_id FROM students s WHERE s.stu_id = " & stu_id & " ) "

            cmd = con.CreateCommand
            cmd.CommandText = query
            retVal = cmd.ExecuteScalar()
            result = result + "|" + retVal

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function ExportPreauthAttachment(ByVal att_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_fileName As String = ""
        Dim Report_file_name As OracleParameter
        Try
            con.Open()
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400) ' kksri modified on 3/25/2020 - 200 to 400
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)

            cmd.ExecuteNonQuery()
            Report_file_name.Value = Report_file_name.Value.ToString().Trim()   ' kksri added on 3/25/2020
            l_fileName = Report_file_name.Value

        Catch ex As Exception

            l_fileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return l_fileName
    End Function
    ''Added by M.Madhumitha End
End Class
