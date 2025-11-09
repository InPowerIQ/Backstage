'=====================================================================================
'' Purpose : To get PM/Immu Admin Code

''   Who                    When                What  
'' ----------            -----------           -------
'' Balkis               25-Sep-2017            ARQueue webmethods
''
'' Nandhinidevi         03-Jan-2018            Remove Blob_dir path from ExportAttachmentSave .
''
'' Nandhinidevi         04-Jan-2018            Fixed the Issue in saving for Invalid Insuarance Status
''
'' Nandhinidevi         05-Jan-2018            Fixed the Issue in Result/Response Combobox .
''
'' Nandhinidevi         08-Jan-2018            Using Backstage_pkg for SavePCN xml .  
''
'' Nandhinidevi         23-May-2018            Replace &nbsp as Empty in ClaimNotes.
''
'' Nandhinidevi         25-May-2018            Replace &nbsp as Empty      
''
'' Nandhinidevi         28-May-2018            Revert the aca_clean_string(pkg) Changes.
''
'' Kavitha              12-Jun-2018            Changes made for AOB in saveARQueue
''
'' Nandhinidevi         14-Jun-2018            Added Render Provider Name and NPI in claim level
''
'' Deepika G            02-Aug-2018            Added nutrition_flag in GetResponse Query
''
'' M.Ushanandhini       01-Feb-2019            Added PreAuth No in getClmDetails function
''
'' Vijaya Vaishnavi J M 17-Dec-2019            Added SELECT statement inside SavePCN function for claim notes empty
''
'' Vijaya Vaishnavi J M 18-Dec-2019            Modified SELECT statement inside SavePCN function for claim notes empty
''
'' Vijaya Vaishnavi J M 19-Dec-2019            Removed SELECT statement inside SavePCN function
''
'' Azhagu Subramaniyan  27-Aug-2020            Change the datatype of oracleparameter from 'varchar' into 'char'
'' , Divyaeswari R                             To fix the issue - Cut off varchar output oracle parameter in odac 12.2.  
''                                             Function Name - AssignARTxns, CreateARProcess, SavePCN, saveARQueue 
''                                             and ExportAttachmentSave.
''
'' Karthika R           14-Dec-2020            Added new parameter P_RPT_TYPE in saveARQueue function for calling HCFAClaimPaper report
'=====================================================================================

Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports System.Data
Imports System.Data.OracleClient
Imports System.Collections.Generic
Imports Telerik.Web.UI
Imports System.IO

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()> _
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsARQueue
    Inherits System.Web.Services.WebService

    <WebMethod()> _
    Public Function HelloWorld() As String
        Return "Hello World"
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function getInfo(ByVal stu_id As String, ByVal stu_ins_info_id As String, ByVal pm_ar_queue_txn_id As String) As Hashtable
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim Validateda As New OracleDataAdapter
        Dim Validateds As New Data.DataSet
        Dim ValidateHashTable As New Hashtable

        If HttpContext.Current.Session("username") Is Nothing Then
            ValidateHashTable.Add("OutPut", "Session Expired")
            Return ValidateHashTable
        End If

        Try
            con.Open()
            query = " WITH ar_att AS (  " & _
                       "                 SELECT " & _
                       "                                 att.pm_ar_queue_txn_id " & _
                       "                                 , att.stu_ins_info_id " & _
                       "                                 , att.att_id " & _
                       "                                 , att_typ.att_typ_code " & _
                       "                 FROM " & _
                       "                                 attachments att " & _
                       "                                 JOIN attachment_types att_typ ON ( att_typ.att_typ_id = att.att_typ_id ) " & _
                       "                 WHERE " & _
                       "                                 att.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "" & _
                       "                                 OR att.stu_ins_info_id = " & stu_ins_info_id & _
                       " ) " & _
                       " SELECT                   " & _
                       "                 s.stu_id                  " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.benefit_phone, pic.benefit_phone )           benefit_phone                  " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.status_phone, pic.status_phone )             status_phone               " & _
                       "                 , (SELECT name FROM groups WHERE grp_id = s.grp_id )                              GNAME                   " & _
                       "                 , sii.group_number                                                                GRPNUM                   " & _
                       "                 , TO_CHAR(pty.birth_date, 'MM-DD-YYYY')                                           student_dob                    " & _
                       "                 , sii.policy_number                                                               policyNum                              " & _
                       "                 , sii.primary_ssn_id                                                              pssn                   " & _
                       "                 , sii.primary_insured_name||', '|| sii.primary_insured_first_name                 SubscriberName                 " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.med_rec_fax, pic.med_rec_fax )               med_rec_fax                  " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.address_1, pic.address_1 )                   Address1                  " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.address_2, pic.address_2 )                   Address2                  " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.city     , pic.city )                        city                  " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.state    , pic.addr_state )                  state                  " & _
                       "                 , DECODE(pic.pm_ins_car_id, NULL, ic.zip      , pic.zip )                         zip                 " & _
                       "                 , ( SELECT COUNT(*) FROM ar_att WHERE pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & " AND att_typ_code = 'OUTBOUNDAR' )       AR_Out_att_count " & _
                       "                 , ( SELECT MAX(att_id) FROM ar_att WHERE stu_ins_info_id = " & stu_ins_info_id & " AND att_typ_code = 'INS_FRONT' )           ins_front_att_id " & _
                       "                 , ( SELECT MAX(att_id) FROM ar_att WHERE stu_ins_info_id = " & stu_ins_info_id & " AND att_typ_code = 'INS_BACK' )            ins_back_att_id                " & _
                       "                 , ( " & _
                       "                                 SELECT " & _
                       "                                                 COUNT(*) " & _
                       "                                 FROM " & _
                       "                                                 pm_ar_queue_claims paqc " & _
                       "                                                 JOIN edi_billing_claim_hdrs ebhdr ON (ebhdr.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
                       "                                 WHERE " & _
                       "                                                 paqc.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "" & _
                       "                                                 AND paqc.resolved_org_usr_id IS NULL " & _
                       "                 )              HCFACount                   " & _
                       "                 , s.grp_id               " & _
                       "                 , pic.bcbs_mapping_flag   " & _
                       " FROM                 " & _
                       "                 students s " & _
                       "                 JOIN parties                          pty         ON      ( pty.pty_id = s.pty_id )                 " & _
                       "                 JOIN student_insurance_info           sii         ON      ( sii.stu_id = s.stu_id )                  " & _
                       "                 LEFT JOIN pm_insurance_carriers       pic         ON      ( sii.pm_ins_car_id = pic.pm_ins_car_id )                 " & _
                       "                 LEFT JOIN insurance_carriers          ic          ON      ( sii.ins_car_id = ic.ins_car_id )   " & _
                       " WHERE                  " & _
                       "                 s.stu_id =" & stu_id & _
                       "                 and sii.stu_ins_info_id = " & stu_ins_info_id
            cmd = New OracleCommand(query, con)
            Validateda.SelectCommand = cmd
            Validateda.Fill(Validateds)

            If Validateds.Tables(0).Rows.Count > 0 Then
                ValidateHashTable.Add("benefit_phone", Validateds.Tables(0).Rows(0)("benefit_phone").ToString)
                ValidateHashTable.Add("policyNum", Validateds.Tables(0).Rows(0)("policyNum").ToString)
                ValidateHashTable.Add("status_phone", Validateds.Tables(0).Rows(0)("status_phone").ToString)
                ValidateHashTable.Add("student_dob", Validateds.Tables(0).Rows(0)("student_dob").ToString)
                ValidateHashTable.Add("SubscriberName", Validateds.Tables(0).Rows(0)("SubscriberName").ToString)
                ValidateHashTable.Add("GRPNUM", Validateds.Tables(0).Rows(0)("GRPNUM").ToString)
                ValidateHashTable.Add("med_rec_fax", Validateds.Tables(0).Rows(0)("med_rec_fax").ToString)
                ValidateHashTable.Add("Address1", Validateds.Tables(0).Rows(0)("Address1").ToString)
                ValidateHashTable.Add("Address2", Validateds.Tables(0).Rows(0)("Address2").ToString)
                ValidateHashTable.Add("city", Validateds.Tables(0).Rows(0)("city").ToString)
                ValidateHashTable.Add("state", Validateds.Tables(0).Rows(0)("state").ToString)
                ValidateHashTable.Add("zip", Validateds.Tables(0).Rows(0)("zip").ToString)
                ValidateHashTable.Add("AR_Out_att_count", Validateds.Tables(0).Rows(0)("AR_Out_att_count").ToString)
                ValidateHashTable.Add("ins_front_att_id", Validateds.Tables(0).Rows(0)("ins_front_att_id").ToString)
                ValidateHashTable.Add("ins_back_att_id", Validateds.Tables(0).Rows(0)("ins_back_att_id").ToString)
                ValidateHashTable.Add("bcbs_mapping_flag", Validateds.Tables(0).Rows(0)("bcbs_mapping_flag").ToString)
                ValidateHashTable.Add("HCFACount", Validateds.Tables(0).Rows(0)("HCFACount").ToString)
                ValidateHashTable.Add("grp_id", Validateds.Tables(0).Rows(0)("grp_id").ToString)
                ValidateHashTable.Add("OutPut", "SUCCESS")
            Else
                ValidateHashTable.Add("OutPut", "NORECORDS")
            End If

        Catch ex As Exception
            ValidateHashTable.Add("OutPut", ex.Message.ToString.Replace("""", "'"))
        Finally
            Validateds.Clear()
            Validateda.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return ValidateHashTable
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function getProvider(ByVal TxnID As String) As String
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim dr As OracleDataReader
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            query = " SELECT " & _
                            " 	pr.npi provider_npi  " & _
                            " 	, pr.first_name || ' ' || NVL2( pr.middle_initial, ' ' || pr.middle_initial, '' ) || pr.name provider_name	 " & _
                            " FROM " & _
                            " 	pm_ar_queue_claims	paqc " & _
                            " 	JOIN amd_claim_hdrs	ach	ON	( ach.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
                            " 	JOIN pm_resources	pr	ON ( pr.pm_res_id = ach.orig_pm_res_id )  " & _
                            " WHERE " & _
                            " 	paqc.pm_ar_queue_txn_id = " & TxnID & " " & _
                            " AND  " & _
                            " ( " & _
                            " SELECT " & _
                            " 	COUNT(DISTINCT ach.orig_pm_res_id	) " & _
                            " FROM " & _
                            " 	pm_ar_queue_claims	paqc " & _
                            " 	JOIN amd_claim_hdrs	ach	ON	( ach.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
                            " 	JOIN pm_resources	pr	ON ( pr.pm_res_id = ach.orig_pm_res_id )  " & _
                            " WHERE " & _
                            " 	paqc.pm_ar_queue_txn_id = " & TxnID & " " & _
                            " ) = 1 "



            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "Requesting Physician: " + dr("provider_name").ToString + Environment.NewLine + Environment.NewLine + "NPI: " + dr("provider_npi").ToString
                dr.Close()
            End If
            dr.Dispose()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        Finally
            If CBool(con.State) Then
                cmd.Dispose()
                con.Close()
            End If
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function getClmDetails(ByVal pm_ar_queue_txn_id As String) As Generic.List(Of ClaimDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of ClaimDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New ClaimDetails

        If HttpContext.Current.Session("username") Is Nothing Then
            l_claim = New ClaimDetails
            l_claim.ErrMsg = "Session Expired"
            clmList.Add(l_claim)
            Return clmList
        End If

        Try
            con.Open()
            query = " SELECT " & _
                                                            " ach.amd_clm_hdr_id                                    claimNo " & _
                                                            " , acr.billed  amtCharge " & _
                                                            " , pm_inv_pkg.get_clm_open_amt( ach.amd_clm_hdr_id )	clm_open_amt " & _
                                                            " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	    provName " & _
                                                            " , TO_CHAR(ach.dos, 'MM-dd-yyyy')                      DateOfService " & _
                                                            " , aqc.pm_ar_queue_txn_id" & _
                                                            " , aqc.ar_amount                                       AR_amt" & _
                                                          " , min(ach.dos) OVER ()                                  MinDOS " & _
                                                          " , max(ach.dos) OVER ()                                  MaxDOS " & _
                                                          " , ( SELECT COUNT(*) FROM edi_billing_claim_hdrs ebhdr WHERE ebhdr.amd_clm_hdr_id = ach.amd_clm_hdr_id )  EdiClmCnt " & _
                                                          " , aqc.this_claim_notes                                  this_claim_notes" & _
                                                          " , ach.clm_payer_ctrl_num                                payer_ctrl_num" & _
                                                          " , TO_CHAR(ach.edi_last_sent_date, 'MM-dd-yyyy')         Last_billed_date " & _
                                                          " , hc.hc_npi " & _
                                                          " , hc.hc_tin " & _
                                                          " , ach.Claim_source                                       ClaimSource " & _
                                                          " , ( SELECT ebch.rend_prov_npi  " & _
                                                          "     FROM  edi_billing_claim_hdrs ebch  " & _
                                                          "     WHERE ebch.edi_clm_hdr_id = (SELECT MAX(edi_clm_hdr_id) FROM edi_billing_claim_hdrs WHERE amd_clm_hdr_id = ach.amd_clm_hdr_id ))   renderProvNPI" & _
                                                          " , ( SELECT ebch.rend_prov_first_name || ' ' || ebch.rend_prov_middle_name || ' ' || ebch.rend_prov_last_name " & _
                                                          "     FROM edi_billing_claim_hdrs ebch" & _
                                                          "     WHERE ebch.edi_clm_hdr_id = (SELECT MAX(edi_clm_hdr_id) FROM edi_billing_claim_hdrs WHERE amd_clm_hdr_id = ach.amd_clm_hdr_id)) rendProvName " & _
                                                          " , edi_pkg.edi_get_pre_auth(NULL, ach.amd_clm_hdr_id)                     preAuthNo " & _
                                                   " FROM " & _
                                                            " pm_ar_queue_claims aqc " & _
                                                            " JOIN amd_claim_hdrs ach ON (ach.amd_clm_hdr_id = aqc.amd_clm_hdr_id) " & _
                                                            " JOIN amd_claim_recons acr ON ( acr.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
                                                            " JOIN health_centers hc ON ( hc.hc_id = ach.hc_id ) " & _
                                                   " WHERE " & _
                                                            " aqc.pm_ar_queue_txn_id =" & pm_ar_queue_txn_id & _
                                                            " AND aqc.resolved_org_usr_id IS NULL " & _
                                                   " ORDER BY " & _
                                                            " ach.dos "

            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New ClaimDetails
                l_claim.claimNo = drclmList("claimNo").ToString
                l_claim.amtCharge = String.Format("{0:n2}", drclmList("amtCharge"))
                l_claim.clm_open_amt = String.Format("{0:n2}", drclmList("clm_open_amt"))
                l_claim.dos = drclmList("DateOfService").ToString
                l_claim.Last_billed_date = drclmList("Last_billed_date").ToString
                l_claim.provName = drclmList("provName").ToString
                l_claim.EdiClmCnt = drclmList("EdiClmCnt").ToString
                l_claim.pm_ar_queue_txn_id = drclmList("pm_ar_queue_txn_id").ToString
                l_claim.AR_amt = String.Format("{0:n2}", drclmList("AR_amt"))
                l_claim.MinDOS = Format(drclmList("MinDOS"), "dd-MMM-yy")
                l_claim.MaxDOS = Format(drclmList("MaxDOS"), "dd-MMM-yy")
                If Not drclmList("payer_ctrl_num") Is DBNull.Value Then
                    l_claim.PayerCtrlNumber = drclmList("payer_ctrl_num").ToString
                Else
                    l_claim.PayerCtrlNumber = " "
                End If
                If Not drclmList("this_claim_notes") Is DBNull.Value Then
                    l_claim.ThisClaimNotes = drclmList("this_claim_notes").ToString
                Else
                    l_claim.ThisClaimNotes = " "
                End If
                l_claim.hc_tin = drclmList("hc_tin").ToString
                l_claim.hc_npi = drclmList("hc_npi").ToString
                l_claim.ClaimSource = drclmList("ClaimSource").ToString
                l_claim.amd_clm_hdr_id = drclmList("claimNo").ToString
                l_claim.rendProvName = drclmList("rendProvName").ToString
                l_claim.renderProvNPI = drclmList("renderProvNPI").ToString
                l_claim.preAuthNo = drclmList("preAuthNo").ToString

                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New ClaimDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetRelatedAR(ByVal STU_ID As String, ByVal PM_AR_Q_TXN_ID As String) As Generic.List(Of RelatedAR)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim RelatedAR As New RelatedAR
        Dim query As String = String.Empty
        Dim RelatedARList As New System.Collections.Generic.List(Of RelatedAR)
        Dim l_filterExpression As String = ""
        If HttpContext.Current.Session("username") Is Nothing Then
            RelatedAR = New RelatedAR
            RelatedAR.ErrMsg = "Session Expired"
            RelatedARList.Add(RelatedAR)
            Return RelatedARList
        End If


        Try
            con.Open()

            query = " SELECT " &
                             " ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                                   AR_Age" &
                             " , paqt.ar_balance                                                                            AR_Balance" &
                             " , paqt.open_claims                                                                           ClaimCount" &
                             " , pty.name || ' ' || pty.suffix || ', ' || pty.first_name || ' ' || pty.middle_initial       studentname" &
                             " , sii.stu_id     " &
                             " , g.name                                                                                      schoolname " &
                             " , NVL(pic.vivature_payer_desc, ic.carrier_name) 					                             pricarriername " &
                             " , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy')                                                   Followup_date  " &
                             " , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', DECODE(paqt.nutrition_flag, 'N', 'ATHLETIC', 'NUTRITION'), paqt.application_name )     application_name" &
                             " , pac.description                                                                             Category" &
                             " , pac.Category_code                                                                           Category_code" &
                             " , paqt.stu_ins_info_id " &
                             " , ou.username                                                                                 Owner " &
                             " , stu.grp_id" &
                             " , paqt.org_usr_id " &
                             " , paqt.pm_ar_cat_id " &
                             " , paqt.application_name                                                                       claimsource" &
                             " , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id ) att_count" &
                             " , paqt.UTAB_completed_flag                                                                    usercompleteFlag " &
                             " , pac.sys_defined_flag " &
                             " , paqt.pm_ar_queue_txn_id " &
                             " , DECODE(sii.recognized_by_carrier, 'I', 'Invalid', 'Y', 'Yes','N', 'No') recognized_by_carrier " &
            " From " &
                             " pm_ar_queue_txns   paqt" &
                             " JOIN student_insurance_info           sii         ON      ( sii.stu_ins_info_id = paqt.stu_ins_info_id )  " &
                             " JOIN students                         stu         ON      ( stu.stu_id = sii.stu_id) " &
                             " JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " &
                             " JOIN groups                           g           ON      ( stu.grp_id = g.grp_id ) " &
                             " JOIN organization_users               ou          ON      ( paqt.org_usr_id = ou.org_usr_id ) " &
                             " JOIN parties                          pty         ON      ( stu.pty_id = pty.pty_id ) " &
                             " LEFT JOIN insurance_carriers	         ic 		 ON	     ( sii.ins_car_id = ic.ins_car_id ) " &
                             " LEFT JOIN pm_insurance_carriers	     pic 	     ON	     ( sii.pm_ins_car_id = pic.pm_ins_car_id ) " &
            " WHERE " &
                             " paqt.ar_resp_id Is NULL" &
                             " AND paqt.system_closed_flag = 'N' " &
                             " AND stu.stu_id =" & STU_ID &
                             " AND paqt.pm_ar_queue_txn_id NOT IN " & PM_AR_Q_TXN_ID &
            " ORDER BY" &
                             " 1 DESC, 2 DESC, 3 DESC, 4"

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                RelatedAR = New RelatedAR
                RelatedAR.application_name = dr("application_name").ToString
                RelatedAR.Category = dr("Category").ToString
                RelatedAR.AR_Age = dr("AR_Age").ToString
                RelatedAR.AR_Balance = dr("AR_Balance").ToString
                RelatedAR.ClaimCount = dr("ClaimCount").ToString
                RelatedAR.pricarriername = dr("pricarriername").ToString
                RelatedAR.Followup_date = dr("Followup_date").ToString
                RelatedAR.Owner = dr("Owner").ToString
                RelatedAR.UTAB_completed_flag = dr("usercompleteFlag").ToString
                RelatedAR.sys_defined_flag = dr("sys_defined_flag").ToString
                RelatedAR.pm_ar_queue_txn_id = dr("pm_ar_queue_txn_id").ToString
                RelatedAR.Recognized_By_Carrier = dr("Recognized_By_Carrier").ToString
                RelatedAR.stu_id = dr("stu_id").ToString
                RelatedAR.stu_ins_info_id = dr("stu_ins_info_id").ToString
                RelatedAR.studentname = dr("studentname").ToString
                RelatedAR.schoolname = dr("schoolname").ToString
                RelatedAR.ErrMsg = "SUCCESS"
                RelatedARList.Add(RelatedAR)
            Next
        Catch ex As Exception
            RelatedAR = New RelatedAR
            RelatedAR.ErrMsg = ex.Message.Replace("""", "'")
            RelatedARList.Add(RelatedAR)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return RelatedARList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetSeparateClaims(ByVal Txn_id As String, ByVal sortExp As String, ByVal filterexpressionList As List(Of GridFilterExpression)) As Generic.IList(Of SeparateClaims)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim SeparateClaims As New SeparateClaims
        Dim query As String = String.Empty
        Dim SeparateClaimsList As New System.Collections.Generic.List(Of SeparateClaims)
        Dim SortExpressions As String = ""
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim sortexpression As String

        If HttpContext.Current.Session("username") Is Nothing Then
            SeparateClaims = New SeparateClaims
            SeparateClaims.ErrMsg = "Session Expired"
            SeparateClaimsList.Add(SeparateClaims)
            Return SeparateClaimsList
        End If

        For Each expression As GridFilterExpression In filterexpressionList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
            End If
        Next


        sortexpression = " ORDER BY q.DOS desc "

        Try
            con.Open()
            query = " SELECT " & _
                                          " q.* " & _
                                          " , ROW_NUMBER() OVER (  " & sortexpression & " ) rnum " & _
                                          " , MAX(ROWNUM)   OVER ( PARTITION BY 1 ) rows_count " & _
                                   " FROM ( " & _
                       " SELECT  " & _
                                                             " ach.amd_clm_hdr_id                                     claimNo  " & _
                                                             " , acr.billed                                           amtCharge  " & _
                                                             " , pm_inv_pkg.get_clm_open_amt( ach.amd_clm_hdr_id )	clm_open_amt  " & _
                                                             " , pm_pkg.get_resource_name( ach.orig_pm_res_id )	    provName  " & _
                                                             " , TO_CHAR(ach.dos, 'MM-dd-yyyy')                       DOS " & _
                                                             " , aqc.pm_ar_queue_txn_id 			" & _
                                                             " , aqc.ar_amount                                        AR_amt  " & _
                                                    " FROM " & _
                                                             " pm_ar_queue_claims aqc   " & _
                                                             " JOIN amd_claim_hdrs ach ON (ach.amd_clm_hdr_id = aqc.amd_clm_hdr_id) " & _
                                                             " JOIN amd_claim_recons acr ON ( acr.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
                                                    " WHERE " & _
                                                             " aqc.pm_ar_queue_txn_id =" & Txn_id & " and aqc.resolved_org_usr_id IS NULL" & l_filterExpression.ToUpper & _
                                                   " ) q "
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                SeparateClaims = New SeparateClaims
                SeparateClaims.claimNo = dr("claimNo").ToString()
                SeparateClaims.DOS = dr("DOS").ToString()
                SeparateClaims.amtCharge = String.Format("{0:n2}", dr("amtCharge"))
                SeparateClaims.clm_open_amt = String.Format("{0:n2}", dr("clm_open_amt"))
                SeparateClaims.AR_amt = String.Format("{0:n2}", dr("AR_amt"))
                SeparateClaims.provName = dr("provName").ToString()
                SeparateClaims.ErrMsg = "SUCCESS"
                SeparateClaimsList.Add(SeparateClaims)
            Next
        Catch ex As Exception
            SeparateClaims = New SeparateClaims
            SeparateClaims.ErrMsg = ex.Message.Replace("""", "'")
            SeparateClaimsList.Add(SeparateClaims)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return SeparateClaimsList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetActions(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim matchStr As String = ""
        Dim pm_ar_queue_txn_id As String
        Dim l_sqlConnStr As New ConnString

        If context.ContainsKey("pm_ar_queue_txn_id") Then
            pm_ar_queue_txn_id = context("pm_ar_queue_txn_id").ToString
        End If


        query = " SELECT " & _
                            " ara.ar_action_id " & _
                            ", ara.description " & _
                " FROM " & _
                            " ar_actions ara " & _
                            " JOIN pm_ar_queue_txns paqt ON (paqt.pm_ar_cat_id = ara.pm_ar_cat_id)" & _
                " WHERE " & _
                            " paqt.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & _
                            " AND ara.display_flag = 'Y' " & _
                " ORDER BY " & _
                            " ara.description "
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAction As New OracleDataAdapter(cmd)
        Dim dtAction As New DataTable()

        Try
            con.Open()
            daAction.Fill(dtAction)
            For Each dtRow As DataRow In dtAction.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("description").ToString
                itemData.Value = dtRow("ar_action_id").ToString
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
        Finally
            dtAction.Dispose()
            daAction.Dispose()
        End Try

        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetResponse(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim pm_ar_queue_txn_id As String = ""
        Dim claimsource As String = ""
        Dim l_sqlConnStr As New ConnString

        If context.ContainsKey("pm_ar_queue_txn_id") Then
            pm_ar_queue_txn_id = context("pm_ar_queue_txn_id").ToString
        End If

        If context.ContainsKey("claimsource") Then
            claimsource = context("claimsource").ToString
        End If

        query = " SELECT " &
                          " arr.ar_resp_id " &
                           ", arr.description " &
                           " , arr.ar_resp_code " &
                           ", arr.need_outbound_action " &
                           ", arr.allowed_to_edit_days " &
                           ", arr.next_action_in_days " &
                           ", arr.recipient " &
                           ", pac.sys_defined_flag     sys_defined_flag " &
                           ", pac.Category_code        NextARCategory " &
                           ", pac.description          NextARDescription " &
                " FROM " &
                            " ar_responses arr " &
                            "JOIN pm_ar_queue_txns     paqt ON (paqt.pm_ar_cat_id = arr.pm_ar_cat_id)" &
                            "JOIN pm_ar_categories     pac  ON (pac.pm_ar_cat_id = arr.next_pm_ar_cat_id)" &
                " WHERE" &
                            "	paqt.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id &
                            " AND arr.display_flag = 'Y'" &
                            " AND " &
                                " ( " &
                                        " ( '" & claimsource & "'= 'ADS' AND paqt.nutrition_flag = 'N' AND arr.athletic_flag = 'Y') " &
                                    " OR " &
                                        "('" & claimsource & "' = 'PM' AND arr.health_flag = 'Y') " &
                                    " OR " &
                                        "( '" & claimsource & "'= 'COUNSEL' AND arr.counsel_flag = 'Y') " &
                                    " OR " &
                                        "( '" & claimsource & "'= 'ADS' AND paqt.nutrition_flag = 'Y' AND arr.nutrition_flag = 'Y')" &
                            " ) " &
                " ORDER BY " &
                            " arr.description"
        Dim con As New OracleConnection
        con.ConnectionString = l_sqlConnStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daAction As New OracleDataAdapter(cmd)
        Dim dtAction As New DataTable()

        Try
            con.Open()
            daAction.Fill(dtAction)
            For Each dtRow As DataRow In dtAction.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("description").ToString
                itemData.Value = dtRow("ar_resp_id").ToString
                itemData.Attributes.Add("need_outbound_action", dtRow("need_outbound_action").ToString())
                itemData.Attributes.Add("allowed_to_edit_days", dtRow("allowed_to_edit_days").ToString())
                itemData.Attributes.Add("next_action_in_days", dtRow("next_action_in_days").ToString())
                itemData.Attributes.Add("recipient", dtRow("recipient").ToString())
                itemData.Attributes.Add("sys_defined_flag", dtRow("sys_defined_flag").ToString())
                itemData.Attributes.Add("NextARCategory", dtRow("NextARCategory").ToString())
                itemData.Attributes.Add("NextARDescription", dtRow("NextARDescription").ToString())
                itemData.Attributes.Add("ar_resp_code", dtRow("ar_resp_code").ToString())
                result.Add(itemData)
            Next
            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray
        Finally
            dtAction.Dispose()
            daAction.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function getOutBoundARCount(ByVal TxnID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()

            Query = " SELECT " & _
                      " count(*) " & _
                 " FROM  " & _
                      " attachments 		att " & _
                 " WHERE  " & _
                      " att.att_typ_id = (SELECT atype.att_typ_id FROM attachment_types atype WHERE atype.att_typ_code ='OUTBOUNDAR')" & _
                      " AND att.pm_ar_queue_txn_id = " & TxnID

            cmd = con.CreateCommand
            cmd.CommandText = Query
            result = result + cmd.ExecuteScalar().ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetEDIClmBatID(ByVal AMDClmHdrID As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()

            Query = " SELECT " & _
                           " ebhdr.edi_clm_hdr_id ||'|'|| ebhdr.edi_clm_bat_id EdiClmBatId " & _
                      " FROM  " & _
                           " edi_billing_claim_hdrs 		ebhdr " & _
                      " WHERE  " & _
                           " ebhdr.amd_clm_hdr_id =" & AMDClmHdrID

            cmd = con.CreateCommand
            cmd.CommandText = Query
            result = result + cmd.ExecuteScalar().ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function AssignARTxns(ByVal pm_ar_queue_txn_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String
        Dim result As String = "SUCCESS|"
        Dim errmsg As New OracleParameter

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand("pm_ar_pkg.change_ar_user", con)
            cmd.CommandType = Data.CommandType.StoredProcedure

            cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = pm_ar_queue_txn_id
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.VarChar, 10).Value = HttpContext.Current.Session("org_usr_id")

            errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errmsg)

            cmd.ExecuteNonQuery()

            errmsg.Value = errmsg.Value.ToString().Trim()
            If errmsg.Value <> "SUCCESS" Then
                result = "ERROR|" + errmsg.Value.ToString.Replace("""", " '")
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", " '")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetRecptAttID(ByVal pm_rec_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String
        Dim result As String = "SUCCESS|"

        Try
            con.Open()
            cmd = New OracleCommand("SELECT att.att_id FROM attachments att WHERE att.pm_rec_id = " & pm_rec_id, con)
            result = result + cmd.ExecuteScalar().ToString

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetWindowDetailsAftrAssign(ByVal pm_ar_queue_txn_id As String) As Hashtable
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String
        Dim winDtlsda As New OracleDataAdapter
        Dim winDtlsds As New Data.DataSet
        Dim winDtlsHashTable As New Hashtable
        Dim errmsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            winDtlsHashTable.Add("OutPut", "Session Expired")
            Return winDtlsHashTable
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(" SELECT " &
                                              " paqt.pm_ar_queue_txn_id  " &
                                              " , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy') 	                                Followup_date " &
                                              " , DECODE(paqt.application_name, 'PM', 'HEALTH','ADS', DECODE(paqt.nutrition_flag, 'N', 'ATHLETIC', 'NUTRITION'), paqt.application_name )           application_name " &
                                              " , pac.description                                                                 Category " &
                                              " , (Select username from organization_users ou where ou.org_usr_id = paqt.org_usr_id)   Owner " &
                                              " , ROUND(SYSDATE - paqt.followup_date)                                             AR_Age " &
                                        " FROM  " &
                                              " pm_ar_queue_txns  paqt " &
                                              " JOIN pm_ar_categories pac ON (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " &
                                        " WHERE " &
                                              " paqt.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & " ", con)
            winDtlsda.SelectCommand = cmd
            winDtlsda.Fill(winDtlsds)

            If winDtlsds.Tables(0).Rows.Count > 0 Then
                winDtlsHashTable.Add("pm_ar_queue_txn_id", winDtlsds.Tables(0).Rows(0)("pm_ar_queue_txn_id").ToString)
                winDtlsHashTable.Add("Followup_date", winDtlsds.Tables(0).Rows(0)("Followup_date").ToString)
                winDtlsHashTable.Add("application_name", winDtlsds.Tables(0).Rows(0)("application_name").ToString)
                winDtlsHashTable.Add("Category", winDtlsds.Tables(0).Rows(0)("Category").ToString)
                winDtlsHashTable.Add("Owner", winDtlsds.Tables(0).Rows(0)("Owner").ToString)
                winDtlsHashTable.Add("AR_Age", winDtlsds.Tables(0).Rows(0)("AR_Age").ToString)
                winDtlsHashTable.Add("OutPut", "SUCCESS")
            Else
                winDtlsHashTable.Add("OutPut", "NORECORDS")
            End If

        Catch ex As Exception
            winDtlsHashTable.Add("OutPut", ex.Message.ToString.Replace("""", "'"))
        Finally
            winDtlsds.Clear()
            winDtlsda.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return winDtlsHashTable
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function getDocuments(ByVal pm_ar_queue_txn_id As String, ByVal l_recipient As String, ByVal docNeeded As String, ByVal hcfa As String, ByVal aob As String) As Generic.List(Of getDocumentsDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim docList As New System.Collections.Generic.List(Of getDocumentsDetails)
        Dim daDocList As New OracleDataAdapter
        Dim dsDocList As New DataSet
        Dim l_Document As New getDocumentsDetails

        Try
            query = " SELECT " & _
                                " 	NULL	edi_clm_hdr_id " & _
                                " 	, NULL  edi_clm_bat_id " & _
                                "   , NULL 	date_submitted " & _
                                "   , NULL	ClaimNo " & _
                                " 	, '" & docNeeded & "'	doc_name " & _
                                " 	, 'MEDRECORD'  Doc_type " & _
                                "   , NULL  att_id " & _
                                "   , NULL  file_name " & _
                                "   , NULL  Description " & _
                    " FROM " & _
                        "   DUAL " & _
                    " UNION ALL" & _
                    " SELECT  " & _
                        " 	ebhdr.edi_clm_hdr_id	edi_clm_hdr_id " & _
                        " 	, ebhdr.edi_clm_bat_id	edi_clm_bat_id  " & _
                        "   , ebcb.date_submitted 	date_submitted " & _
                        "   ,  ebhdr.amd_clm_hdr_id ClaimNo " & _
                        " 	,  'HCFA - Claim# '||ebhdr.amd_clm_hdr_id || '/ Patient Acc# '|| ebhdr.edi_clm_hdr_id ||'/ Submitted Date: '|| ebcb.date_submitted  doc_name " & _
                        " 	, 'HCFA' Doc_type " & _
                        "   , NULL  att_id " & _
                        "   , NULL  file_name " & _
                        "   , NULL  Description " & _
                    " FROM   " & _
                        "  edi_billing_claim_hdrs ebhdr " & _
                        "   JOIN edi_billing_claim_batches   ebcb  ON ( ebcb.edi_clm_bat_id = ebhdr.edi_clm_bat_id ) " & _
                    " WHERE " & _
                        " ebhdr.edi_clm_hdr_id IN ( " & _
                                " SELECT " & _
                                            " max(ebhdr.edi_clm_hdr_id ) " & _
                               " FROM " & _
                                            "  pm_ar_queue_claims paqc " & _
                                            " JOIN edi_billing_claim_hdrs ebhdr ON (ebhdr.amd_clm_hdr_id = paqc.amd_clm_hdr_id ) " & _
                               " WHERE " & _
                                            " paqc.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "" & _
                                            "  AND paqc.resolved_org_usr_id IS NULL " & _
                                            "  AND '" & hcfa & "' = 'HCFA'  " & _
                                " GROUP BY " & _
                                    " ebhdr.amd_clm_hdr_id) " & _
                    " UNION ALL " & _
                    " SELECT " & _
                                " NULL  edi_clm_hdr_id" & _
                                " , NULL  edi_clm_bat_id" & _
                                " , NULL    date_submitted" & _
                                " , NULL    ClaimNo" & _
                                " , 'Attachment - '||att.Description   doc_name " & _
                                " , 'ATTACHMENT'  Doc_type " & _
                                " , att.att_id      att_id" & _
                                " , att.file_name   file_name" & _
                                " , att.Description   Description" & _
                    " FROM " & _
                        " attachments att " & _
                        " JOIN attachment_types   att_typ     ON    ( att_typ.att_typ_id = att.att_typ_id ) " & _
                    " WHERE " & _
                        " att_typ.att_typ_code = 'OUTBOUNDAR'" & _
                        " AND att.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "" & _
                    " UNION ALL " & _
                    " SELECT " & _
                                " NULL  edi_clm_hdr_id" & _
                                " , NULL  edi_clm_bat_id" & _
                                " , NULL    date_submitted" & _
                                " , NULL    ClaimNo" & _
                                " , 'Referral Request'   doc_name " & _
                                " , 'REFERRAL'  Doc_type " & _
                                " , NULL        att_id" & _
                                " , NULL        file_name" & _
                                " , NULL        Description" & _
                    " FROM " & _
                        " DUAL " & _
                    " WHERE " & _
                        " 'PCP' = '" & l_recipient & "'" & _
                 " UNION ALL " & _
                 " SELECT " & _
                                " NULL  edi_clm_hdr_id" & _
                                " , NULL  edi_clm_bat_id" & _
                                " , NULL    date_submitted" & _
                                " , NULL    ClaimNo" & _
                                " , 'Attachment - '||att.Description   doc_name " & _
                                " , 'AOB'  Doc_type " & _
                                " , att.att_id      att_id" & _
                                " , att.file_name   file_name" & _
                                " , att.Description   Description" & _
                    " FROM " & _
                        " pm_ar_queue_txns              paqt " &
                        " JOIN student_insurance_info   sii         ON  ( sii.stu_ins_info_id = paqt.stu_ins_info_id )  " & _
                        " JOIN students                 s           ON  ( s.stu_id = sii.stu_id )                       " &
                        " JOIN attachments              att         ON  ( att.pty_id = s.pty_id )                       " & _
                        " JOIN attachment_types         att_typ     ON  ( att_typ.att_typ_id = att.att_typ_id )         " & _
                    " WHERE " & _
                        " att_typ.att_typ_code = 'ADS_AOB'" & _
                        " AND paqt.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "" & _
                        " AND '" & aob & "' = 'AOB' "


            con.Open()
            cmd = New OracleCommand(query, con)
            daDocList.SelectCommand = cmd
            daDocList.Fill(dsDocList)
            For Each drDocList As DataRow In dsDocList.Tables(0).Rows
                l_Document = New getDocumentsDetails
                l_Document.edi_clm_bat_id = drDocList("edi_clm_bat_id").ToString
                l_Document.edi_clm_hdr_id = drDocList("edi_clm_hdr_id").ToString
                l_Document.Doc_type = drDocList("Doc_type").ToString
                l_Document.doc_name = drDocList("doc_name").ToString
                If drDocList("date_submitted") Is DBNull.Value Then
                    l_Document.date_submitted = drDocList("date_submitted").ToString
                Else
                    l_Document.date_submitted = Format(Convert.ToDateTime(drDocList("date_submitted")), "MM-dd-yyyy")
                End If
                l_Document.doc_name = drDocList("doc_name").ToString
                l_Document.att_id = drDocList("att_id").ToString
                l_Document.ErrMsg = "SUCCESS"
                docList.Add(l_Document)
            Next
        Catch ex As Exception
            l_Document = New getDocumentsDetails
            l_Document.ErrMsg = ex.Message.ToString.Replace("""", "'")
            docList.Add(l_Document)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return docList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetAttachmentType(ByVal stu_id As String) As String
        Dim fileName As String = "AR_CoverSheet.pdf"
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Query As String
        Dim result As String = "SUCCESS"
        Dim retVal As String

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db")))
            con.Open()

            Query = "SELECT att_id FROM attachments a " & _
                                           " JOIN attachment_types at ON ( a.att_typ_id = at.att_typ_id " & _
                                           " AND at.att_typ_code = 'LGSMALL') WHERE a.grp_id = (SELECT s.grp_id FROM students s WHERE s.stu_id = " & stu_id & _
                                           ")"
            cmd = con.CreateCommand
            cmd.CommandText = Query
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


    <WebMethod(EnableSession:=True)> _
    Public Function CreateARProcess(ByVal clmhdr As String, ByVal txn_id As String, ByVal sepClmNotes As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim result As String = "SUCCESS|"
        Dim ErrMsg, NewTxnId As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            con.Open()
            cmd = New OracleCommand("pm_ar_pkg.create_sep_ar_txn", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            cmd.Parameters.Add("P_CLM_HDR_ID", OracleType.VarChar, 4000).Value = clmhdr
            cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number, 10).Value = txn_id
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = sepClmNotes
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = Session("org_usr_id")

            NewTxnId = New OracleParameter("P_NEW_AR_Q_TXN_ID", OracleType.Char, 2000)
            NewTxnId.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(NewTxnId)

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            result = result + NewTxnId.Value.ToString().Trim()

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function SavePCN(ByVal updatenotes As String, ByVal txn_Id As String, ByVal savePCNxml As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS"


        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If
        Try
            con.Open()
            Dim trans As OracleTransaction = con.BeginTransaction()
            cmd = con.CreateCommand()
            cmd.Transaction = trans
            cmd.CommandText = "declare xx clob; begin dbms_lob.createtemporary(xx, false, 0); :tempblob := xx; end;"
            cmd.CommandType = CommandType.Text
            cmd.Parameters.Add(New OracleParameter("tempblob", OracleType.Clob)).Direction = ParameterDirection.Output
            cmd.ExecuteNonQuery()
            Dim templob As OracleLob = DirectCast(cmd.Parameters(0).Value, OracleLob)
            Dim encoding As New UnicodeEncoding()
            Dim tempbuf As Byte() = encoding.GetBytes(savePCNxml)
            templob.BeginBatch(OracleLobOpenMode.ReadWrite)
            templob.Write(tempbuf, 0, tempbuf.Length)
            templob.EndBatch()
            trans.Commit()
            cmd.Dispose()
            Dim Query As String = " DECLARE " &
                                             " l_err_point		        NUMBER := 0 ; " &
                                    " BEGIN " &
                                             " FOR rec IN ( " &
                                             " SELECT " &
                                                       " TRIM(EXTRACTVALUE(VALUE(X), '/clm_rec/hdr_id')) hdr_id " &
                                                       " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/clm_rec/ctrl_num')))               ctrl_num " &
                                                       " , backstage_pkg.reset_db_str_xml(TRIM(EXTRACTVALUE(VALUE(X),'/clm_rec/clm_notes')))               clm_notes " &
                                              " FROM " &
                                                       " TABLE(XMLSEQUENCE(XMLTYPE(:P_CLM_XML).EXTRACT('/clm_rec_info/clm_rec'))) X " &
                                             " ) LOOP " &
                                             " l_err_point := 1 ; " &
                                             " UPDATE " &
                                                        " amd_claim_hdrs " &
                                              " SET " &
                                                        " clm_payer_ctrl_num = rec.ctrl_num " &
                                              " WHERE " &
                                                        " amd_clm_hdr_id = rec.hdr_id " &
                                                        " AND ( " &
                                                        " (NVL(clm_payer_ctrl_num,'~') <> rec.ctrl_num) " &
                                                         " OR " &
                                                        " clm_payer_ctrl_num IS NOT NULL " &
                                                        " ); " &
                                              " l_err_point := 2 ; " &
                                              " IF :P_UPDATE_NOTES = 'Y' THEN " &
                                              " l_err_point := 3 ; " &
                                              " UPDATE " &
                                                        " pm_ar_queue_claims " &
                                              " SET " &
                                                        " this_claim_notes = rec.clm_notes " &
                                               " WHERE " &
                                                        " amd_clm_hdr_id = rec.hdr_id " &
                                                        " AND pm_ar_queue_txn_id = :P_PM_AR_QUEUE_TXN_ID " &
                                                        " AND resolved_org_usr_id IS NULL; " &
                                             " END IF; " &
                                             " END LOOP; " &
                                             " :P_MESSAGE := 'SUCCESS' ; " &
                                             " EXCEPTION " &
                                             " WHEN OTHERS THEN " &
                                                " :P_MESSAGE := 'Error in ' || l_err_point || ' Updating Claim details  ' ||  SQLERRM; " &
                                                " ROLLBACK; " &
                                            " END; "


            cmd = New OracleCommand(Query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_CLM_XML", OracleType.Clob).Value = templob
            cmd.Parameters.Add("P_PM_AR_QUEUE_TXN_ID", OracleType.Number).Value = txn_Id
            cmd.Parameters.Add("P_UPDATE_NOTES", OracleType.VarChar, 1).Value = updatenotes
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If Not ErrMsg.Value.ToString.Contains("SUCCESS") Then
                result = "ERROR|" + ErrMsg.Value.ToString
            Else
                result = ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR" + "|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function saveARQueue(ByVal pm_ar_Q_txn_id As String, ByVal ar_resp_id As String, ByVal ar_action_id As String, ByVal fax_number As String, ByVal benefitPh As String, ByVal statusPh As String, ByVal notes As String, ByVal carrierName As String, ByVal Address1 As String, ByVal Address2 As String, ByVal city As String, ByVal state As String, ByVal zip As String, ByVal Followup_date As String, ByVal faxAttention As String, ByVal attention As String, ByVal outBoundType As String, ByVal DocumentNeeded As String, ByVal recipient As String, ByVal l_saveHCFA As String, ByVal l_hcfa_type As String, ByVal p_Edited_q_clm_xml As String, ByVal correctedflag As String, ByVal correctedNotesValue As String, ByVal Att_Id As String, ByVal fileDesc As String, ByVal reportFileName As String, ByVal outBoundAction As String, ByVal userEnteredValue As String, ByVal reasonValue As String, ByVal saveAOB As String, ByVal defaultToTrdx As String) As String
        Dim l_conStr As New ConnString
        Dim sCon As New OracleConnection
        sCon.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim sCmd As New OracleCommand
        Dim retMsg As String = "SUCCESS"

        Try
            If sCon.State = ConnectionState.Closed Then
                sCon.Open()
            End If
            Dim ErrMsg As New OracleParameter
            sCmd = New OracleCommand("pm_ar_pkg.upd_pm_ar_q_txn", sCon)
            sCmd.CommandType = Data.CommandType.StoredProcedure

            sCmd.Parameters.Add("P_PM_AR_Q_TXN_ID", OracleType.Number, 10).Value = pm_ar_Q_txn_id
            sCmd.Parameters.Add("P_AR_RESP_ID", OracleType.Number, 10).Value = ar_resp_id
            sCmd.Parameters.Add("P_AR_ACTION_ID", OracleType.Number, 10).Value = ar_action_id
            sCmd.Parameters.Add("P_FAX_NUMBER", OracleType.VarChar, 20).Value = fax_number
            sCmd.Parameters.Add("P_BENEFIT_PHONE", OracleType.VarChar, 20).Value = benefitPh
            sCmd.Parameters.Add("P_STATUS_PHONE", OracleType.VarChar, 20).Value = statusPh
            sCmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = notes
            sCmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = HttpContext.Current.Session("org_usr_id")
            sCmd.Parameters.Add("P_OUTBOUND_TYPE", OracleType.VarChar, 20).Value = outBoundType
            sCmd.Parameters.Add("P_DOCUMENTS", OracleType.VarChar, 500).Value = DocumentNeeded
            sCmd.Parameters.Add("P_RECIPIENT", OracleType.VarChar, 20).Value = recipient
            sCmd.Parameters.Add("P_REASON", OracleType.VarChar, 60).Value = reasonValue
            sCmd.Parameters.Add("P_RPT_TYPE", OracleType.VarChar, 10).Value = IIf(defaultToTrdx = "Y", "TRDX", "RDF")

            If outBoundType = "" Or outBoundType = Nothing Then
                sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 100).Value = ""
            ElseIf outBoundType = "FAX" Then
                sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 100).Value = faxAttention
            ElseIf outBoundType = "MAIL" Then
                sCmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 100).Value = attention
            End If

            sCmd.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 100).Value = carrierName
            sCmd.Parameters.Add("P_ADDRESS_1", OracleType.VarChar, 100).Value = Address1
            sCmd.Parameters.Add("P_ADDRESS_2", OracleType.VarChar, 100).Value = Address2
            sCmd.Parameters.Add("P_CITY", OracleType.VarChar, 100).Value = city
            sCmd.Parameters.Add("P_STATE", OracleType.VarChar, 100).Value = state
            sCmd.Parameters.Add("P_ZIP", OracleType.VarChar, 100).Value = zip

            sCmd.Parameters.Add("P_FOLLOWUP_DATE", OracleType.DateTime).Value = Followup_date
            sCmd.Parameters.Add("P_CORRECTED_FLAG", OracleType.VarChar, 1).Value = correctedflag
            sCmd.Parameters.Add("P_CORRECTED_NOTE", OracleType.VarChar, 4000).Value = correctedNotesValue
            sCmd.Parameters.Add("P_ATT_ID", OracleType.VarChar, 225).Value = Att_Id

            If outBoundAction = "Y" Then
                sCmd.Parameters.Add("P_ATTACH_FILE_NAME", OracleType.VarChar, 100).Value = reportFileName
                sCmd.Parameters.Add("P_FILE_DESC", OracleType.VarChar, 20).Value = fileDesc
                sCmd.Parameters.Add("P_ADD_HCFA_FORM", OracleType.VarChar, 10).Value = l_saveHCFA
                sCmd.Parameters.Add("P_HCFA_TYPE", OracleType.VarChar, 10).Value = l_hcfa_type
                sCmd.Parameters.Add("P_USER_ENTERED_VALUES", OracleType.VarChar, 4000).Value = userEnteredValue
            Else
                sCmd.Parameters.Add("P_ATTACH_FILE_NAME", OracleType.VarChar, 100).Value = ""
                sCmd.Parameters.Add("P_FILE_DESC", OracleType.VarChar, 20).Value = ""
                sCmd.Parameters.Add("P_ADD_HCFA_FORM", OracleType.VarChar, 10).Value = "N"
                sCmd.Parameters.Add("P_HCFA_TYPE", OracleType.VarChar, 10).Value = l_hcfa_type
                sCmd.Parameters.Add("P_USER_ENTERED_VALUES", OracleType.VarChar, 4000).Value = ""

            End If
            sCmd.Parameters.Add("P_AOB_FLAG", OracleType.VarChar, 1).Value = saveAOB
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            sCmd.Parameters.Add(ErrMsg)
            sCmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "TXN_ALREADY_CLOSED" Then
                retMsg = "closed"
            ElseIf ErrMsg.Value <> "SUCCESS" Then
                retMsg = " Problem in updating AR Records. Please contact Administrator. " & ErrMsg.Value.ToString.Replace("""", "'")
            End If
        Catch ex As Exception
            retMsg = ex.Message.ToString.Replace("""", "'")
        Finally
            sCmd.Dispose()
            sCon.Dispose()
            sCon.Close()
        End Try

        Return retMsg

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetOutBoundAttCnt(ByVal P_TXN_ID As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String

        Try

            query = " SELECT " & _
                            " COUNT(*)      att_count" & _
                    " FROM " & _
                            " attachments               att        " & _
                            " JOIN attachment_types     att_typ    ON ( att_typ.att_typ_id = att.att_typ_id ) " & _
                    " WHERE " & _
                            " att.pm_ar_queue_txn_id = " & P_TXN_ID & _
                            " AND att_typ.att_typ_code = 'OUTBOUNDAR' "

            con.Open()
            cmd = con.CreateCommand
            cmd.CommandText = query
            result = cmd.ExecuteScalar.ToString()

        Catch ex As Exception
            result = ex.Message.ToString
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetAttCount(ByVal TxnID As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result(2) As String

        Try
            Dim Query As String = " SELECT COUNT(*) FROM ( " & _
                                        " SELECT DISTINCT  " & _
                                                        " att.att_id  " & _
                                                        " , att.description  " & _
                                                        " , TO_CHAR(att.creation_date, 'MM-dd-yyyy') creation_date   " & _
                                                        " , att.creation_date  " & _
                                                        " , paqc.amd_clm_hdr_id                  " & _
                                        " FROM  " & _
                                                        " pm_ar_queue_claims                    paqc        " & _
                                                        " JOIN amd_claim_details                               acd         ON ( acd.amd_clm_hdr_id = paqc.amd_clm_hdr_id )  " & _
                                                        " JOIN amd_receipt_claim_details              arcd       ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id )  " & _
                                                        " JOIN attachments                                            att          ON ( att.pm_rec_id = arcd.pm_rec_id )   " & _
                                        " WHERE  " & _
                                                        " paqc.pm_ar_queue_txn_id = " & TxnID & _
                                                        " AND paqc.resolved_org_usr_id IS NULL  " & _
                                        " UNION ALL  " & _
                                        " SELECT   " & _
                                                        " att.att_id    " & _
                                                        " , att.description    " & _
                                                        " , TO_CHAR(att.creation_date, 'MM-dd-yyyy')                        creation_date   " & _
                                                        " , att.creation_date   " & _
                                                        " , pac.amd_clm_hdr_id    " & _
                                        " FROM   " & _
                                                        " attachments                       att   " & _
                                                        " JOIN attachment_types           att_typ    ON ( att_typ.att_typ_id = att.att_typ_id )   " & _
                                                        " JOIN pm_ar_queue_claims         pac        ON ( pac.pm_ar_queue_txn_id = att.pm_ar_queue_txn_id )   " & _
                                        " WHERE   " & _
                                                        " pac.pm_ar_queue_txn_id = " & TxnID & _
                                                        " AND resolved_org_usr_id IS NULL   " & _
                                                        " AND att_typ.att_typ_code = 'INBOUNDAR'  " & _
                                    " ) "

            Con.Open()
            cmd = New OracleCommand(Query, Con)
            result(1) = cmd.ExecuteScalar.ToString
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            Con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function GetInBoundAttachment(ByVal P_TXN_ID As String) As System.Collections.Generic.IList(Of InBoundAttachment)
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet()
        Dim InBoundAttachment As New InBoundAttachment
        Dim query As String = String.Empty
        Dim InBoundAttachmentList As New System.Collections.Generic.List(Of InBoundAttachment)
        Try
            query = " SELECT DISTINCT  " & _
                                    " att.att_id  " & _
                                    " , att.description  " & _
                                    " , TO_CHAR(att.creation_date, 'MM-dd-yyyy') creation_date   " & _
                                    " , att.creation_date  " & _
                                    " , paqc.amd_clm_hdr_id                  " & _
                    " FROM  " & _
                                    " pm_ar_queue_claims                    paqc        " & _
                                    " JOIN amd_claim_details                               acd         ON ( acd.amd_clm_hdr_id = paqc.amd_clm_hdr_id )  " & _
                                    " JOIN amd_receipt_claim_details              arcd       ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id )  " & _
                                    " JOIN attachments                                            att          ON ( att.pm_rec_id = arcd.pm_rec_id )   " & _
                    " WHERE  " & _
                                    " paqc.pm_ar_queue_txn_id = " & P_TXN_ID & _
                                    " AND paqc.resolved_org_usr_id IS NULL  " & _
                    " UNION ALL  " & _
                    " SELECT   " & _
                                    " att.att_id    " & _
                                    " , att.description    " & _
                                    " , TO_CHAR(att.creation_date, 'MM-dd-yyyy')                        creation_date   " & _
                                    " , att.creation_date   " & _
                                    " , pac.amd_clm_hdr_id    " & _
                    " FROM   " & _
                                    " attachments                       att   " & _
                                    " JOIN attachment_types           att_typ    ON ( att_typ.att_typ_id = att.att_typ_id )   " & _
                                    " JOIN pm_ar_queue_claims         pac        ON ( pac.pm_ar_queue_txn_id = att.pm_ar_queue_txn_id )   " & _
                    " WHERE   " & _
                                    " pac.pm_ar_queue_txn_id = " & P_TXN_ID & _
                                    " AND resolved_org_usr_id IS NULL   " & _
                                    " AND att_typ.att_typ_code = 'INBOUNDAR'  " & _
                    " ORDER BY 4 DESC"



            cmd = New OracleCommand(query, Con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each drDetinationDetails As DataRow In ds.Tables(0).Rows
                InBoundAttachment = New InBoundAttachment
                InBoundAttachment.att_id = drDetinationDetails("att_id").ToString
                InBoundAttachment.description = drDetinationDetails("description").ToString
                If drDetinationDetails("creation_date") Is DBNull.Value Then
                    InBoundAttachment.creation_date = ""
                Else
                    InBoundAttachment.creation_date = Format(Convert.ToDateTime(drDetinationDetails("creation_date")), "MM-dd-yyyy")
                End If
                InBoundAttachment.creation_date = drDetinationDetails("creation_date").ToString
                InBoundAttachment.amd_clm_hdr_id = drDetinationDetails("amd_clm_hdr_id").ToString
                InBoundAttachment.ErrMsg = "SUCCESS"
                InBoundAttachmentList.Add(InBoundAttachment)
            Next
        Catch ex As Exception
            InBoundAttachment = New InBoundAttachment
            InBoundAttachment.ErrMsg = ex.Message.ToString
            InBoundAttachmentList.Add(InBoundAttachment)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            Con.Close()
        End Try
        Return InBoundAttachmentList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function ExportAttachmentSave(ByVal att_id As String) As String
        Dim l_connstr As New ConnString
        Dim con As New OracleConnection(l_connstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_fileName As String = ""
        Dim Report_file_name As OracleParameter
        Try
            'Open Database Connecton
            con.Open()
            'Call Oracle Store Procedure to retrieve attachments
            cmd = New OracleCommand("att_pkg.export_attachment", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            'Set the INPUT and OUTPUT Parameters
            cmd.Parameters.Add("P_ATT_ID", OracleType.Number, 10).Value = att_id
            Report_file_name = New OracleParameter("P_EXP_FILE_NAME", OracleType.Char, 400)
            Report_file_name.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(Report_file_name)

            cmd.ExecuteNonQuery()
            'l_fileName = Session("blob_dir") & Report_file_name.Value
            l_fileName = Report_file_name.Value.ToString().Trim()
        Catch ex As Exception

            l_fileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        Return l_fileName
    End Function

    Public Class ClaimDetails
        Private _claimNo As String
        Private _amtCharge As String
        Private _clm_open_amt As String
        Private _ErrMsg, _pm_ar_queue_txn_id As String
        Private _dos, _provName, _AR_amt, _minDOS, _maxDOS, _EdiClmCnt, _Payer_ctrl_num, _this_claim_notes, _Last_billed_date, _hc_npi, _hc_tin, _rendProvName, _renderProvNPI As String
        Private _ClaimSource As String
        Private _amd_clm_hdr_id As String
        Private _preAuthNo As String

        Public Property hc_tin As String
            Get
                Return Me._hc_tin
            End Get
            Set(ByVal value As String)
                If Me._hc_tin <> value Then
                    Me._hc_tin = value
                End If
            End Set
        End Property

        Public Property hc_npi As String
            Get
                Return Me._hc_npi
            End Get
            Set(ByVal value As String)
                If Me._hc_npi <> value Then
                    Me._hc_npi = value
                End If
            End Set
        End Property

        Public Property Last_billed_date As String
            Get
                Return Me._Last_billed_date
            End Get
            Set(ByVal value As String)
                If Me._Last_billed_date <> value Then
                    Me._Last_billed_date = value
                End If
            End Set
        End Property

        Public Property EdiClmCnt As String
            Get
                Return Me._EdiClmCnt
            End Get
            Set(ByVal value As String)
                If Me._EdiClmCnt <> value Then
                    Me._EdiClmCnt = value
                End If
            End Set
        End Property

        Public Property AR_amt As String
            Get
                Return Me._AR_amt
            End Get
            Set(ByVal value As String)
                If Me._AR_amt <> value Then
                    Me._AR_amt = value
                End If
            End Set
        End Property

        Public Property provName As String
            Get
                Return Me._provName
            End Get
            Set(ByVal value As String)
                If Me._provName <> value Then
                    Me._provName = value
                End If
            End Set
        End Property

        Public Property pm_ar_queue_txn_id As String
            Get
                Return Me._pm_ar_queue_txn_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ar_queue_txn_id <> value Then
                    Me._pm_ar_queue_txn_id = value
                End If
            End Set
        End Property

        Public Property dos As String
            Get
                Return Me._dos
            End Get
            Set(ByVal value As String)
                If Me._dos <> value Then
                    Me._dos = value
                End If
            End Set
        End Property

        Public Property claimNo As String
            Get
                Return Me._claimNo
            End Get
            Set(ByVal value As String)
                If Me._claimNo <> value Then
                    Me._claimNo = value
                End If
            End Set
        End Property

        Public Property amtCharge As String
            Get
                Return _amtCharge
            End Get
            Set(ByVal value As String)
                If Me._amtCharge <> value Then
                    Me._amtCharge = value
                End If
            End Set
        End Property

        Public Property clm_open_amt As String
            Get
                Return Me._clm_open_amt
            End Get
            Set(ByVal value As String)
                If Me._clm_open_amt <> value Then
                    Me._clm_open_amt = value
                End If
            End Set
        End Property

        Public Property MinDOS As String
            Get
                Return Me._minDOS
            End Get
            Set(ByVal value As String)
                If Me._minDOS <> value Then
                    Me._minDOS = value
                End If
            End Set
        End Property

        Public Property MaxDOS As String
            Get
                Return Me._maxDOS
            End Get
            Set(ByVal value As String)
                If Me._maxDOS <> value Then
                    Me._maxDOS = value
                End If
            End Set
        End Property

        Public Property PayerCtrlNumber As String
            Get
                Return Me._Payer_ctrl_num
            End Get
            Set(ByVal value As String)
                If Me._Payer_ctrl_num <> value Then
                    Me._Payer_ctrl_num = value
                End If
            End Set
        End Property

        Public Property ThisClaimNotes As String
            Get
                Return Me._this_claim_notes
            End Get
            Set(ByVal value As String)
                If Me._this_claim_notes <> value Then
                    Me._this_claim_notes = value
                End If
            End Set
        End Property

        Public Property ClaimSource As String
            Get
                Return Me._ClaimSource
            End Get
            Set(ByVal value As String)
                If Me._ClaimSource <> value Then
                    Me._ClaimSource = value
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

        Public Property amd_clm_hdr_id As String
            Get
                Return Me._amd_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._amd_clm_hdr_id <> value Then
                    Me._amd_clm_hdr_id = value
                End If
            End Set
        End Property
        Public Property rendProvName As String
            Get
                Return Me._rendProvName
            End Get
            Set(ByVal value As String)
                If Me._rendProvName <> value Then
                    Me._rendProvName = value
                End If
            End Set
        End Property

        Public Property renderProvNPI As String
            Get
                Return Me._renderProvNPI
            End Get
            Set(ByVal value As String)
                If Me._renderProvNPI <> value Then
                    Me._renderProvNPI = value
                End If
            End Set
        End Property

        Public Property preAuthNo As String
            Get
                Return Me._preAuthNo
            End Get
            Set(ByVal value As String)
                If Me._preAuthNo <> value Then
                    Me._preAuthNo = value
                End If
            End Set
        End Property
    End Class

    Public Class RelatedAR
        Private _AR_Age As Int64
        Private _AR_Balance As String
        Private _application_name As String
        Private _Category As String
        Private _ClaimCount As String
        Private _pricarriername As String
        Private _Followup_date As String
        Private _Owner As String
        Private _UTAB_completed_flag As String
        Private _sys_defined_flag As String
        Private _pm_ar_queue_txn_id As String
        Private _Recognized_By_Carrier As String
        Private _ErrMsg As String
        Private _stu_id As String
        Private _stu_ins_info_id As String
        Private _studentname As String
        Private _schoolname As String
        Public Property schoolname As String
            Get
                Return Me._schoolname
            End Get
            Set(ByVal value As String)
                If Me._schoolname <> value Then
                    Me._schoolname = value
                End If
            End Set
        End Property
        Public Property studentname As String
            Get
                Return Me._studentname
            End Get
            Set(ByVal value As String)
                If Me._studentname <> value Then
                    Me._studentname = value
                End If
            End Set
        End Property
        Public Property stu_ins_info_id As String
            Get
                Return Me._stu_ins_info_id
            End Get
            Set(ByVal value As String)
                If Me._stu_ins_info_id <> value Then
                    Me._stu_ins_info_id = value
                End If
            End Set
        End Property
        Public Property stu_id As String
            Get
                Return Me._stu_id
            End Get
            Set(ByVal value As String)
                If Me._stu_id <> value Then
                    Me._stu_id = value
                End If
            End Set
        End Property
        Public Property Recognized_By_Carrier() As String
            Get
                Return Me._Recognized_By_Carrier
            End Get
            Set(ByVal value As String)
                If Me._Recognized_By_Carrier <> value Then
                    Me._Recognized_By_Carrier = value
                End If
            End Set
        End Property

        Public Property pm_ar_queue_txn_id() As String
            Get
                Return Me._pm_ar_queue_txn_id
            End Get
            Set(ByVal value As String)
                If Me._pm_ar_queue_txn_id <> value Then
                    Me._pm_ar_queue_txn_id = value
                End If
            End Set
        End Property
        Public Property UTAB_completed_flag As String
            Get
                Return _UTAB_completed_flag
            End Get
            Set(ByVal value As String)
                If Me._UTAB_completed_flag <> value Then
                    Me._UTAB_completed_flag = value
                End If
            End Set
        End Property

        Public Property sys_defined_flag As String
            Get
                Return _sys_defined_flag
            End Get
            Set(ByVal value As String)
                If Me._sys_defined_flag <> value Then
                    Me._sys_defined_flag = value
                End If
            End Set
        End Property

        Public Property Owner As String
            Get
                Return _Owner
            End Get
            Set(ByVal value As String)
                If Me._Owner <> value Then
                    Me._Owner = value
                End If
            End Set
        End Property
        Public Property Followup_date As String
            Get
                Return _Followup_date
            End Get
            Set(ByVal value As String)
                If Me._Followup_date <> value Then
                    Me._Followup_date = value
                End If
            End Set
        End Property
        Public Property pricarriername As String
            Get
                Return _pricarriername
            End Get
            Set(ByVal value As String)
                If Me._pricarriername <> value Then
                    Me._pricarriername = value
                End If
            End Set
        End Property
        Public Property application_name As String
            Get
                Return _application_name
            End Get
            Set(ByVal value As String)
                If Me._application_name <> value Then
                    Me._application_name = value
                End If
            End Set
        End Property

        Public Property Category As String
            Get
                Return _Category
            End Get
            Set(ByVal value As String)
                If Me._Category <> value Then
                    Me._Category = value
                End If
            End Set
        End Property
        Public Property AR_Age As Int64
            Get
                Return _AR_Age
            End Get
            Set(ByVal value As Int64)
                If Me._AR_Age <> value Then
                    Me._AR_Age = value
                End If
            End Set
        End Property

        Public Property AR_Balance As String
            Get
                Return _AR_Balance
            End Get
            Set(ByVal value As String)
                If Me._AR_Balance <> value Then
                    Me._AR_Balance = value
                End If
            End Set
        End Property

        Public Property ClaimCount As String
            Get
                Return _ClaimCount
            End Get
            Set(ByVal value As String)
                If Me._ClaimCount <> value Then
                    Me._ClaimCount = value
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

    Public Class SeparateClaims
        Private _claimNo As String
        Private _DOS As String
        Private _amtCharge As String
        Private _clm_open_amt As String
        Private _AR_amt As String
        Private _provName As String
        Private _ErrMsg As String

        Public Property claimNo As String
            Get
                Return Me._claimNo
            End Get
            Set(ByVal value As String)
                If Me._claimNo <> value Then
                    Me._claimNo = value
                End If
            End Set
        End Property

        Public Property DOS As String
            Get
                Return Me._DOS
            End Get
            Set(ByVal value As String)
                If Me._DOS <> value Then
                    Me._DOS = value
                End If
            End Set
        End Property

        Public Property amtCharge As String
            Get
                Return Me._amtCharge
            End Get
            Set(ByVal value As String)
                If Me._amtCharge <> value Then
                    Me._amtCharge = value
                End If
            End Set
        End Property

        Public Property clm_open_amt As String
            Get
                Return Me._clm_open_amt
            End Get
            Set(ByVal value As String)
                If Me._clm_open_amt <> value Then
                    Me._clm_open_amt = value
                End If
            End Set
        End Property

        Public Property AR_amt As String
            Get
                Return Me._AR_amt
            End Get
            Set(ByVal value As String)
                If Me._AR_amt <> value Then
                    Me._AR_amt = value
                End If
            End Set
        End Property

        Public Property provName As String
            Get
                Return Me._provName
            End Get
            Set(ByVal value As String)
                If Me._provName <> value Then
                    Me._provName = value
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

    Public Class getDocumentsDetails
        Private _edi_clm_hdr_id As String
        Private _edi_clm_bat_id As String
        Private _date_submitted As String
        Private _ClaimNo As String
        Private _doc_name As String
        Private _att_id As String
        Private _Doc_type, _ErrMsg As String

        Public Property edi_clm_hdr_id As String
            Get
                Return Me._edi_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._edi_clm_hdr_id <> value Then
                    Me._edi_clm_hdr_id = value
                End If
            End Set
        End Property

        Public Property edi_clm_bat_id As String
            Get
                Return Me._edi_clm_bat_id
            End Get
            Set(ByVal value As String)
                If Me._edi_clm_bat_id <> value Then
                    Me._edi_clm_bat_id = value
                End If
            End Set
        End Property

        Public Property date_submitted As String
            Get
                Return Me._date_submitted
            End Get
            Set(ByVal value As String)
                If Me._date_submitted <> value Then
                    Me._date_submitted = value
                End If
            End Set
        End Property

        Public Property att_id As String
            Get
                Return Me._att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property ClaimNo As String
            Get
                Return Me._ClaimNo
            End Get
            Set(ByVal value As String)
                If Me._ClaimNo <> value Then
                    Me._ClaimNo = value
                End If
            End Set
        End Property

        Public Property doc_name As String
            Get
                Return Me._doc_name
            End Get
            Set(ByVal value As String)
                If Me._doc_name <> value Then
                    Me._doc_name = value
                End If
            End Set
        End Property

        Public Property Doc_type As String
            Get
                Return _Doc_type
            End Get
            Set(ByVal value As String)
                If Me._Doc_type <> value Then
                    Me._Doc_type = value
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

    Public Class InBoundAttachment
        Private _att_id As Int32
        Private _description As String
        Private _creation_date As String
        Private _amd_clm_hdr_id As Int32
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
        Public Property amd_clm_hdr_id() As String
            Get
                Return Me._amd_clm_hdr_id
            End Get
            Set(ByVal value As String)
                If Me._amd_clm_hdr_id <> value Then
                    Me._amd_clm_hdr_id = value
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
End Class