'=====================================================================================
'' Purpose : Setup the PerCerts .

''   Who                    When                What  
'' ----------            -----------           -------
''  Saravanan Thangaraj   01-Jul-2015           Initial
''
''  Vijayalakshmi         27-May-2016           Revisit
''
'' Dhamu                  17-Nov-2016           Added ItemRequestTimeout for get Party details combobox
''
'' Santhi                 26-Dec-2016           Added Search Icon for Hospital, Provider, Ref Physician, SSO Provider for Performance Enhancement.
''
'' Santhi                 30-Dec-2016           Changed rcbPatientSSN(RadCombobox) into rtbPatientSSN(RadTextbox)
''
'' M.Ushanandhini         28-Feb-2017           Change the page to client side for Performance Enhancement 
''
'' Santhi                 10-Jul-2017           Added GetClaimCount function for allowing edit Patient through Search button.
''
'' Sahimeenal K           03-Jan-2020           Implemented the Member id
''
'' Sahimeenal K           31-Mar-2020           To change the datatype of oracleParameter VarChar to Char
'=====================================================================================

Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Data
Imports System.Web.Services
Imports System.Collections.Generic

Partial Class Claims_PreCerts
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        TryCast(ucPartySearch.FindControl("hfShowAllParty"), HiddenField).Value = "Y"
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindPrecerts(ByVal pre_cert_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim dr As OracleDataReader

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " &
                                         " pc.pre_cert_id " &
                                         " , pc.description " &
                                         " , pc.pre_cert_code " &
                                         " , TO_CHAR(pc.pre_cert_date, 'MM-DD-YYYY')	pre_cert_date " &
                                         " , pc.no_auth_flag " &
                                         " , pc.late_auth_flag " &
                                         " , pc.same_day_admission_flag " &
                                         " , pc.contact_date " &
                                         " , pc.contacted_by " &
                                         " , pc.sch_auth_date " &
                                         " , pc.sch_surgery_date " &
                                         " , pc.review_date " &
                                         " , pc.reviewed_by	 " &
                                         " , pc.sso_required_flag " &
                                         " , pc.symptom_start_date " &
                                         " , pc.rc_team " &
                                         " , pc.hhc_days " &
                                         " , pc.initial_requested_days	 " &
                                         " , pc.total_requested_days	 " &
                                         " , pc.total_granted_days " &
                                         " , pc.estimated_cost " &
                                         " , pc.discharge_info				 " &
                                         " , pc.provider_pty_id " &
                                         " , ( SELECT prov_pty.fid_ssn FROM parties prov_pty WHERE prov_pty.pty_id = pc.provider_pty_id )	provider_fid_ssn " &
                                         " , pty_pkg.get_pty_name(pc.provider_pty_id)							provider_name " &
                                         " , pc.ben_id " &
                                         " , bc.ben_code " &
                                         " , bc.description	ben_desc " &
                                         " , pc.rev_cod_id " &
                                         " , rc.rev_code " &
                                         " , rc.description	rev_desc " &
                                         " , pc.pre_adm_id " &
                                         " , pat.pre_adm_code " &
                                         " , pat.description	pre_adm_desc " &
                                         " , pc.pre_acu_id " &
                                         " , pac.pre_acu_code " &
                                         " , pac.description	pre_acu_desc " &
                                         " , pc.ine_id " &
                                         " , ic.ine_code " &
                                         " , ic.ine_comment " &
                                         " , pc.facility_pty_id " &
                                                " , ( SELECT fac_pty.fid_ssn FROM parties fac_pty WHERE fac_pty.pty_id = pc.facility_pty_id )	facility_fid_ssn " &
                                                " , pty_pkg.get_pty_name(pc.facility_pty_id)							facility_name " &
                                         " , pc.pre_rea_id " &
                                         " , prc.pre_rea_code " &
                                         " , prc.description	pre_rea_desc " &
                                         " , pc.sso_provider_pty_id " &
                                                ", ( SELECT sso_pty.fid_ssn FROM parties sso_pty WHERE sso_pty.pty_id = pc.sso_provider_pty_id )	sso_provider_fid_ssn " &
                                                " , pty_pkg.get_pty_name(pc.sso_provider_pty_id)							sso_provider_name " &
                                         " , pc.pre_con_typ_id " &
                                         " , pcct.pre_con_typ_code " &
                                         " , pcct.description	pre_con_typ_desc " &
                                         " , pc.ref_provider_pty_id " &
                                                " , ( SELECT ref_pty.fid_ssn FROM parties ref_pty WHERE ref_pty.pty_id = pc.ref_provider_pty_id )	ref_provider_fid_ssn " &
                                                " , pty_pkg.get_pty_name(pc.ref_provider_pty_id)							ref_provider_name " &
                                         " , pc.patient_pty_id " &
                                                " , ( SELECT pay_pty.fid_ssn FROM parties pay_pty WHERE pay_pty.pty_id = pc.patient_pty_id )	patient_fid_ssn " &
                                                " , ( SELECT pay_pty.member_id FROM parties pay_pty WHERE pay_pty.pty_id = pc.patient_pty_id )	patient_member_id " &
                                                    " , pty_pkg.get_pty_name(pc.patient_pty_id)							patient_name " &
                                                        " FROM " &
                                                                 " pre_certs     pc " &
                                                                 " LEFT JOIN benefit_codes			bc	ON ( pc.ben_id = bc.ben_id ) " &
                                                                 " LEFT JOIN revenue_codes			rc	ON ( pc.rev_cod_id = rc.rev_cod_id ) " &
                                                                 " LEFT JOIN pre_admission_types		pat	ON ( pc.pre_adm_id = pat.pre_adm_id ) " &
                                                                 " LEFT JOIN pre_acute_codes		pac	ON ( pc.pre_acu_id = pac.pre_acu_id ) " &
                                                                 " LEFT JOIN ineligible_codes		ic	ON ( pc.ine_id = ic.ine_id ) " &
                                                                 " LEFT JOIN pre_reason_codes		prc	ON ( pc.pre_rea_id = prc.pre_rea_id ) " &
                                                                 " LEFT JOIN pre_cert_contact_types	pcct	ON ( pc.pre_con_typ_id = pcct.pre_con_typ_id ) " &
                                                        " WHERE " &
                                                                " pc.pre_cert_id = " & pre_cert_id



            con.Open()
            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + "|" + dr("pre_cert_code").ToString + "|" + dr("description").ToString + "|" + dr("pre_cert_date").ToString + "|" +
                         dr("contact_date").ToString + "|" + dr("contacted_by").ToString + "|" + dr("sch_auth_date").ToString + "|" + dr("sch_surgery_date").ToString + "|" +
                         dr("review_date").ToString + "|" + dr("reviewed_by").ToString + "|" + dr("sso_required_flag").ToString + "|" + dr("symptom_start_date").ToString + "|" +
                         dr("rc_team").ToString + "|" + dr("hhc_days").ToString + "|" + dr("initial_requested_days").ToString + "|" + dr("total_requested_days").ToString + "|" +
                         dr("total_granted_days").ToString + "|" + dr("estimated_cost").ToString + "|" + dr("discharge_info").ToString + "|" + dr("no_auth_flag").ToString + "|" +
                         dr("late_auth_flag").ToString + "|" + dr("same_day_admission_flag").ToString + "|" + dr("ben_code").ToString + "|" + dr("ben_desc").ToString + "|" +
                         dr("pre_adm_code").ToString + "|" + dr("pre_adm_desc").ToString + "|" + dr("pre_acu_code").ToString + "|" + dr("pre_acu_desc").ToString + "|" +
                         dr("pre_con_typ_code").ToString + "|" + dr("pre_con_typ_desc").ToString + "|" + dr("pre_rea_code").ToString + "|" + dr("pre_rea_desc").ToString + "|" +
                         dr("ine_code").ToString + "|" + dr("ine_comment").ToString + "|" + dr("ine_id").ToString + "|" + dr("pre_rea_id").ToString + "|" + dr("pre_adm_id").ToString + "|" +
                         dr("pre_acu_id").ToString + "|" + dr("pre_con_typ_id").ToString + "|" + dr("rev_desc").ToString + "|" + dr("rev_code").ToString + "|" +
                         dr("rev_cod_id").ToString + "|" + dr("patient_fid_ssn").ToString + "|" + dr("provider_fid_ssn").ToString + "|" + dr("facility_fid_ssn").ToString + "|" +
                         dr("ref_provider_fid_ssn").ToString + "|" + dr("sso_provider_fid_ssn").ToString + "|" + dr("patient_name").ToString + "|" + dr("facility_name").ToString + "|" +
                         dr("ref_provider_name").ToString + "|" + dr("sso_provider_name").ToString + "|" + dr("provider_name").ToString + "|" + dr("ben_id").ToString + "|" +
                         dr("patient_pty_id").ToString + "|" + dr("provider_pty_id").ToString + "|" + dr("ref_provider_pty_id").ToString + "|" + dr("sso_provider_pty_id").ToString + "|" +
                         dr("facility_pty_id").ToString + "|" + dr("patient_member_id").ToString


                dr.Close()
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindDiagnosis(ByVal pre_cert_id As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of DiagDetl)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim dadiagdtl As New OracleDataAdapter
        Dim dsdiagdtl As New DataSet()
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim l_PrecertDiagDtl As New DiagDetl
        Dim PercertDiagList As New System.Collections.Generic.List(Of DiagDetl)
        Dim result As String = "SUCCESS"


        If HttpContext.Current.Session("username") Is Nothing Then
            l_PrecertDiagDtl = New DiagDetl
            l_PrecertDiagDtl.ErrMsg = "Session Expired"
            PercertDiagList.Add(l_PrecertDiagDtl)
            Return PercertDiagList
        End If

        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY pre_dx_id" & ""
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                    " SELECT" & _
                                            " pcd.pre_dx_id " & _
                                            " , pcd.dx_id " & _
                                            " , dc.icd_type " & _
                                            " , dc.dx_code " & _
                                            " , dc.description " & _
                                    " FROM " & _
                                            "  pre_cert_diagnosis   pcd " & _
                                            " LEFT JOIN diagnosis_codes	dc	ON ( pcd.dx_id = dc.dx_id ) " & _
                                    " WHERE " & _
                                           " pcd.pre_cert_id  = " & pre_cert_id & _
                                            l_sortExpression & _
                    " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper



            con.Open()
            cmd = New OracleCommand(query, con)
            dadiagdtl.SelectCommand = cmd
            dadiagdtl.Fill(dsdiagdtl)

            For Each drdiagdtl As DataRow In dsdiagdtl.Tables(0).Rows
                l_PrecertDiagDtl = New DiagDetl
                l_PrecertDiagDtl.pre_dx_id = drdiagdtl("pre_dx_id").ToString
                l_PrecertDiagDtl.dx_id = drdiagdtl("dx_id").ToString
                l_PrecertDiagDtl.icd_type = drdiagdtl("icd_type").ToString
                l_PrecertDiagDtl.dx_code = drdiagdtl("dx_code").ToString
                l_PrecertDiagDtl.description = drdiagdtl("description").ToString
                l_PrecertDiagDtl.ErrMsg = "SUCCESS"
                PercertDiagList.Add(l_PrecertDiagDtl)
            Next

        Catch ex As Exception
            l_PrecertDiagDtl = New DiagDetl
            l_PrecertDiagDtl.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PercertDiagList.Add(l_PrecertDiagDtl)
        Finally
            dsdiagdtl.Clear()
            dadiagdtl.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PercertDiagList

    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetNextPrevPrecert(ByVal Mode As String, ByVal Patient_Pty_Id As String, ByVal PreCert_Id As String, ByVal Sort_Order As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim ErrMsg As New OracleParameter
        Dim PreCertID As New OracleParameter
        Dim SortOrder As New OracleParameter
        Dim result As String = "SUCCESS"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()

            l_query = " DECLARE " & _
                            " l_pre_cert_id     NUMBER := NULL ;  " & _
                            " l_sort_order      NUMBER := NULL ; " & _
                            " l_max_sort_order  NUMBER := NULL ; " & _
                        " BEGIN " & _
                            " IF :P_MODE = 'SELECT' THEN " & _
                                " SELECT   " & _
                                    " pre_cert_id   " & _
                                    " , sort_order   " & _
                                    " , max_sort_order " & _
                                " INTO   " & _
                                    " l_pre_cert_id   " & _
                                    " , l_sort_order   " & _
                                    " , l_max_sort_order  " & _
                                " FROM  " & _
                                    " ( " & _
                                        " SELECT " & _
                                            " pre_cert_id   " & _
                                            " , sort_order   " & _
                                            " , MAX(sort_order) OVER()  max_sort_order " & _
                                        " FROM   " & _
                                            " (    " & _
                                                " SELECT   " & _
                                                    " pre_cert_id   " & _
                                                    " , ROW_NUMBER() OVER (ORDER BY pre_cert_id)  sort_order   " & _
                                                " FROM   " & _
                                                    " pre_certs   " & _
                                                " WHERE   " & _
                                                    " patient_pty_id = :P_PATIENT_PTY_ID   " & _
                                            " )   " & _
                                    " ) " & _
                                " WHERE  " & _
                                    " pre_cert_id = :P_PRE_CERT_ID ; " & _
                            " ELSE " & _
                                " IF :P_MODE = 'NEXT' THEN " & _
                                    " :P_SORT_ORDER := :P_SORT_ORDER + 1 ; " & _
                                " ELSE " & _
                                    " :P_SORT_ORDER := :P_SORT_ORDER - 1 ; " & _
                                " END IF ; " & _
                                " SELECT   " & _
                                    " pre_cert_id   " & _
                                    " , sort_order   " & _
                                    " , max_sort_order " & _
                                " INTO   " & _
                                    " l_pre_cert_id   " & _
                                    " , l_sort_order   " & _
                                    " , l_max_sort_order  " & _
                                " FROM  " & _
                                    " ( " & _
                                        " SELECT " & _
                                            " pre_cert_id   " & _
                                            " , sort_order   " & _
                                            " , MAX(sort_order) OVER()  max_sort_order " & _
                                        " FROM   " & _
                                            " (    " & _
                                                " SELECT   " & _
                                                    " pre_cert_id   " & _
                                                    " , ROW_NUMBER() OVER (ORDER BY pre_cert_id)  sort_order   " & _
                                                " FROM   " & _
                                                    " pre_certs   " & _
                                                " WHERE   " & _
                                                    " patient_pty_id = :P_PATIENT_PTY_ID   " & _
                                            " )   " & _
                                    " ) " & _
                                " WHERE  " & _
                                    " sort_order = :P_SORT_ORDER ; " & _
                            " END IF ; " & _
                            " :P_PRE_CERT_ID := l_pre_cert_id ; " & _
                            " :P_SORT_ORDER  := l_sort_order ; " & _
                            " IF l_sort_order = 1 AND l_sort_order = l_max_sort_order THEN " & _
                                " :P_MESSAGE := 'SINGLE_RECORD' ; " & _
                            " ELSIF l_sort_order = l_max_sort_order THEN " & _
                                " :P_MESSAGE := 'LAST_RECORD' ; " & _
                            " ELSIF l_sort_order = 1 THEN " & _
                                " :P_MESSAGE := 'FIRST_RECORD' ; " & _
                            " ELSE " & _
                                " :P_MESSAGE := 'SUCCESS' ; " & _
                            " END IF ;" & _
                        " EXCEPTION " & _
                            " WHEN NO_DATA_FOUND THEN " & _
                                " :P_MESSAGE := 'NO_RECORD_FOUND' ; " & _
                            " WHEN OTHERS THEN " & _
                                " :P_MESSAGE := 'ERROR - ' || SQLERRM ; " &
                        " END ; "

            cmd = New OracleCommand(l_query, con)
            cmd.CommandType = Data.CommandType.Text
            PreCertID = New OracleParameter("P_PRE_CERT_ID", OracleType.Number, 10)
            PreCertID.Direction = ParameterDirection.InputOutput

            If PreCert_Id = "" Then
                PreCertID.Value = DBNull.Value
            Else
                PreCertID.Value = PreCert_Id
            End If
            cmd.Parameters.Add(PreCertID)
            SortOrder = New OracleParameter("P_SORT_ORDER", OracleType.Number, 10)
            SortOrder.Direction = ParameterDirection.InputOutput

            If Sort_Order = "" Then
                SortOrder.Value = DBNull.Value
            Else
                SortOrder.Value = Sort_Order
            End If
            cmd.Parameters.Add(SortOrder)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number, 10).Value = IIf(Patient_Pty_Id = "", DBNull.Value, Patient_Pty_Id)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "ERROR" Then
                result = "ERROR|" + ErrMsg.Value.ToString.Replace("""", "'")
            ElseIf ErrMsg.Value = "LAST_RECORD" Or ErrMsg.Value = "FIRST_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + PreCertID.Value.ToString + "|" + SortOrder.Value.ToString
            ElseIf ErrMsg.Value = "SINGLE_RECORD" Then
                result = ErrMsg.Value.ToString + "|" + PreCertID.Value.ToString
            Else
                result = "SUCCESS|" + PreCertID.Value.ToString + "|" + SortOrder.Value.ToString
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString().Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function BindProcCodes(ByVal pre_cert_id As Int32, ByVal sortExpression As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of ProcCodeDetl)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim daProcCodeDtl As New OracleDataAdapter
        Dim dsProcCodeDtl As New DataSet()
        Dim query As String = String.Empty
        Dim l_sortExpression As String
        Dim filterExpressionVal As String
        Dim l_filterExpression As String = ""
        Dim l_PrecertProcCodeDtl As New ProcCodeDetl
        Dim PercertProcCodeList As New System.Collections.Generic.List(Of ProcCodeDetl)
        Dim result As String = "SUCCESS"

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PrecertProcCodeDtl = New ProcCodeDetl
            l_PrecertProcCodeDtl.ErrMsg = "Session Expired"
            PercertProcCodeList.Add(l_PrecertProcCodeDtl)
            Return PercertProcCodeList
        End If
        If sortExpression <> "" Then
            l_sortExpression = " ORDER BY " & sortExpression & ""
        Else
            l_sortExpression = " ORDER BY pre_prc_id" & ""
        End If

        For Each expression As GridFilterExpression In filterExpList
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then

                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal.ToUpper
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

            query = " SELECT " & _
                                    " q.* " & _
                    " FROM ( " & _
                                 " SELECT " & _
                                             " pcpc.pre_prc_id " & _
                                             " , pcpc.prc_id " & _
                                             " , pc.prc_code " & _
                                             " , pc.description " & _
                                    " FROM " & _
                                            " pre_cert_proc_codes pcpc " & _
                                            " JOIN procedure_codes	pc	ON ( pcpc.prc_id = pc.prc_id ) " & _
                                    " WHERE " & _
                                            " pcpc.pre_cert_id = " & pre_cert_id & _
                                            l_sortExpression & _
                     " ) q WHERE 1 = 1 " & l_filterExpression.ToUpper

            con.Open()
            cmd = New OracleCommand(query, con)
            daProcCodeDtl.SelectCommand = cmd
            daProcCodeDtl.Fill(dsProcCodeDtl)

            For Each drdiagdtl As DataRow In dsProcCodeDtl.Tables(0).Rows
                l_PrecertProcCodeDtl = New ProcCodeDetl
                l_PrecertProcCodeDtl.pre_prc_id = drdiagdtl("pre_prc_id").ToString
                l_PrecertProcCodeDtl.prc_id = drdiagdtl("prc_id").ToString
                l_PrecertProcCodeDtl.prc_code = drdiagdtl("prc_code").ToString
                l_PrecertProcCodeDtl.description = drdiagdtl("description").ToString
                l_PrecertProcCodeDtl.ErrMsg = "SUCCESS"
                PercertProcCodeList.Add(l_PrecertProcCodeDtl)
            Next

        Catch ex As Exception
            l_PrecertProcCodeDtl = New ProcCodeDetl
            l_PrecertProcCodeDtl.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PercertProcCodeList.Add(l_PrecertProcCodeDtl)
        Finally
            dsProcCodeDtl.Clear()
            daProcCodeDtl.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return PercertProcCodeList

    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageDiagnosis(ByVal pre_cert_id As String, ByVal pre_dx_id As String, ByVal dx_id As String, ByVal Mode As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        Dim l_predxid As New OracleParameter
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_pre_cert_dx", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            l_predxid = New OracleParameter("P_PRE_DX_ID", OracleType.Number, 10)
            l_predxid.Direction = Data.ParameterDirection.InputOutput
            If pre_dx_id <> "" Then
                l_predxid.Value = pre_dx_id
            Else
                l_predxid.Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_DX_ID", OracleType.Number, 10).Value = IIf(dx_id = "", DBNull.Value, dx_id)
            cmd.Parameters.Add("P_PRE_CERT_ID", OracleType.Number, 10).Value = IIf(pre_cert_id = "", DBNull.Value, pre_cert_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode


            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_predxid)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_predxid.Value = ""
                End If
                result = "SUCCESS|" + l_predxid.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManageProcedureCodes(ByVal pre_prc_id As String, ByVal prc_id As String, ByVal pre_cert_id As String, ByVal Mode As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        Dim l_preprcid As New OracleParameter
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_pre_cert_proc", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            l_preprcid = New OracleParameter("P_PRE_PRC_ID", OracleType.Number, 10)
            l_preprcid.Direction = Data.ParameterDirection.InputOutput
            If pre_prc_id <> "" Then
                l_preprcid.Value = pre_prc_id
            Else
                l_preprcid.Value = DBNull.Value
            End If

            cmd.Parameters.Add("P_PRC_ID", OracleType.Number, 10).Value = IIf(prc_id = "", DBNull.Value, prc_id)
            cmd.Parameters.Add("P_PRE_CERT_ID", OracleType.Number, 10).Value = IIf(pre_cert_id = "", DBNull.Value, pre_cert_id)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_preprcid)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_preprcid.Value = ""
                End If
                result = "SUCCESS|" + l_preprcid.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function
    '' To Change the Oracle Parameter datatype VarChar to Char On 03-31-2020 By Sahimeenal K
    <WebMethod(EnableSession:=True)> _
    Public Shared Function ManagePrecerts(ByVal pre_cert_id As String, ByVal Mode As String, ByVal pre_description As String, ByVal pre_date As String, ByVal contact_date As String,
                                          ByVal contact_by As String, ByVal schd_auth_date As String, ByVal surg_date As String, ByVal review_date As String,
                                          ByVal reviewed_by As String, ByVal sso_req As String, ByVal symptom_start_date As String, ByVal rc_team As String,
                                          ByVal hhc_days As String, ByVal initial_req_days As String, ByVal total_req_days As String, ByVal total_granted_days As String,
                                          ByVal estimated_cost As String, ByVal discharge_info As String, ByVal auth_flag As String, ByVal late_auth_flag As String,
                                          ByVal sameday_auth_flag As String, ByVal bene_id As String, ByVal req_for_id As String, ByVal reason_code_id As String,
                                          ByVal contact_id As String, ByVal admision_id As String, ByVal acute_id As String, ByVal denial_code_id As String,
                                          ByVal pat_pty_id As String, ByVal ref_phy_pty_id As String, ByVal sso_prov_pty_id As String, ByVal hospital_pty_id As String, ByVal prov_pty_id As String) As String
        Dim l_query As String = String.Empty
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_ConnStr As New ConnString
        Dim result As String = ""
        Dim l_precertid As New OracleParameter
        Dim ErrMsg As New OracleParameter
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If
        Try
            con.ConnectionString = (l_ConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
            con.Open()
            cmd = New OracleCommand("backst_claim_pkg.mng_pre_certs", con)
            cmd.CommandType = Data.CommandType.StoredProcedure
            l_precertid = New OracleParameter("P_PRE_CERT_ID", OracleType.Number, 10)
            l_precertid.Direction = Data.ParameterDirection.InputOutput
            If Mode = "INSERT" Then
                l_precertid.Value = DBNull.Value
            Else
                l_precertid.Value = pre_cert_id
            End If

            cmd.Parameters.Add("P_DESCRIPTION", OracleType.VarChar, 255).Value = IIf(pre_description <> "", pre_description, DBNull.Value)
            cmd.Parameters.Add("P_PRE_CERT_DATE", OracleType.DateTime).Value = IIf(pre_date <> "", pre_date, DBNull.Value)
            cmd.Parameters.Add("P_NO_AUTH_FLAG", OracleType.VarChar, 1).Value = auth_flag
            cmd.Parameters.Add("P_LATE_AUTH_FLAG", OracleType.VarChar, 1).Value = late_auth_flag
            cmd.Parameters.Add("P_SAME_DAY_ADMISSION_FLAG", OracleType.VarChar, 1).Value = sameday_auth_flag

            cmd.Parameters.Add("P_CONTACT_DATE", OracleType.DateTime).Value = IIf(contact_date <> "", contact_date, DBNull.Value)
            cmd.Parameters.Add("P_CONTACTED_BY", OracleType.VarChar, 60).Value = IIf(contact_by <> "", contact_by, DBNull.Value)
            cmd.Parameters.Add("P_SCH_AUTH_DATE", OracleType.DateTime).Value = IIf(schd_auth_date <> "", schd_auth_date, DBNull.Value)
            cmd.Parameters.Add("P_SCH_SURGERY_DATE", OracleType.DateTime).Value = IIf(surg_date <> "", surg_date, DBNull.Value)
            cmd.Parameters.Add("P_REVIEW_DATE", OracleType.DateTime).Value = IIf(review_date <> "", review_date, DBNull.Value)
            cmd.Parameters.Add("P_REVIEWED_BY", OracleType.VarChar, 30).Value = IIf(reviewed_by <> "", reviewed_by, DBNull.Value)

            cmd.Parameters.Add("P_FACILITY_PTY_ID", OracleType.Number, 10).Value = IIf(hospital_pty_id <> "", hospital_pty_id, DBNull.Value)
            cmd.Parameters.Add("P_SSO_REQUIRED_FLAG", OracleType.VarChar, 1).Value = sso_req

            cmd.Parameters.Add("P_PATIENT_PTY_ID", OracleType.Number, 10).Value = IIf(pat_pty_id <> "", pat_pty_id, DBNull.Value)

            cmd.Parameters.Add("P_SYMPTOM_START_DATE", OracleType.DateTime).Value = IIf(symptom_start_date <> "", symptom_start_date, DBNull.Value)
            cmd.Parameters.Add("P_RC_TEAM", OracleType.VarChar, 240).Value = IIf(rc_team <> "", rc_team, DBNull.Value)
            cmd.Parameters.Add("P_HHC_DAYS", OracleType.Number, 3).Value = IIf(hhc_days <> "", hhc_days, DBNull.Value)
            cmd.Parameters.Add("P_PROVIDER_PTY_ID", OracleType.Number, 10).Value = IIf(prov_pty_id <> "", prov_pty_id, DBNull.Value)
            cmd.Parameters.Add("P_INITIAL_REQUESTED_DAYS", OracleType.Number, 3).Value = IIf(initial_req_days <> "", initial_req_days, DBNull.Value)
            cmd.Parameters.Add("P_REF_PROVIDER_PTY_ID", OracleType.Number, 10).Value = IIf(ref_phy_pty_id <> "", ref_phy_pty_id, DBNull.Value)
            cmd.Parameters.Add("P_TOTAL_REQUESTED_DAYS", OracleType.Number, 3).Value = IIf(total_req_days <> "", total_req_days, DBNull.Value)
            cmd.Parameters.Add("P_SSO_PROVIDER_PTY_ID", OracleType.Number, 10).Value = IIf(sso_prov_pty_id <> "", sso_prov_pty_id, DBNull.Value)
            cmd.Parameters.Add("P_TOTAL_GRANTED_DAYS", OracleType.Number, 3).Value = IIf(total_granted_days <> "", total_granted_days, DBNull.Value)
            cmd.Parameters.Add("P_ESTIMATED_COST", OracleType.Number, 15).Value = IIf(estimated_cost <> "", estimated_cost, DBNull.Value)
            cmd.Parameters.Add("P_DISCHARGE_INFO", OracleType.VarChar, 60).Value = IIf(discharge_info <> "", discharge_info, DBNull.Value)

            cmd.Parameters.Add("P_INE_ID", OracleType.Number, 10).Value = IIf(denial_code_id <> "", denial_code_id, DBNull.Value)
            cmd.Parameters.Add("P_PRE_ACU_ID", OracleType.Number, 10).Value = IIf(acute_id <> "", acute_id, DBNull.Value)
            cmd.Parameters.Add("P_PRE_ADM_ID", OracleType.Number, 10).Value = IIf(admision_id <> "", admision_id, DBNull.Value)
            cmd.Parameters.Add("P_PRE_CON_TYP_ID", OracleType.Number, 10).Value = IIf(contact_id <> "", contact_id, DBNull.Value)
            cmd.Parameters.Add("P_PRE_REA_ID", OracleType.Number, 10).Value = IIf(reason_code_id <> "", reason_code_id, DBNull.Value)
            cmd.Parameters.Add("P_REV_COD_ID", OracleType.Number, 10).Value = IIf(req_for_id <> "", req_for_id, DBNull.Value)
            cmd.Parameters.Add("P_BEN_ID", OracleType.Number, 10).Value = IIf(bene_id <> "", bene_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(l_precertid)
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value = "SUCCESS" Then
                If Mode = "DELETE" Then
                    l_precertid.Value = ""
                End If
                result = "SUCCESS|" + l_precertid.Value.ToString
            Else
                result = "ERROR|" + ErrMsg.Value
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetSSN(ByVal sortExpression As String, ByVal filterExpression As String) As System.Collections.Generic.IList(Of SSNList)
        Dim l_OracleConnStr As New ConnString
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daSSN As New OracleDataAdapter
        Dim dsSSN As New DataSet()
        Dim SSNList As New System.Collections.Generic.List(Of SSNList)
        Dim l_SSN As New SSNList
        Dim query As String = String.Empty

        If HttpContext.Current.Session("username") Is Nothing Then
            l_SSN = New SSNList
            l_SSN.ErrMsg = "Session Expired"
            SSNList.Add(l_SSN)
            Return SSNList
        End If
        con.ConnectionString = l_OracleConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "pav.name, pav.first_name", sortExpression)

        If filterExpression <> "" Then
            filterExpression = " WHERE 1 = 1 " & filterExpression & " AND pt.pty_typ_code = 'PRO' "
        Else
            filterExpression = ""
        End If

        If filterExpression <> "" Then
            Try
                query = " SELECT " & _
                                "   pav.pty_id " & _
                                " , pav.pty_name " & _
                                " , pav.fid_ssn " & _
                                " , pav.address " & _
                                " , pav.effective_date " & _
                                " , pav.termination_date " & _
                                " , pav.address_type " & _
                                " , SUBSTR(pty_pkg.get_pty_name(pav.pty_id), 1, 30)	ptyName " & _
                    " FROM  " & _
                                " party_address_view    pav " & _
                                " JOIN party_usages     pu ON (pav.pty_id = pu.pty_id ) " & _
                                " JOIN party_types      pt ON (pu.pty_typ_id = pt.pty_typ_id )" & _
                                filterExpression.ToUpper & _
                                sortExpression

                cmd = New OracleCommand(query, con)
                daSSN.SelectCommand = cmd
                daSSN.Fill(dsSSN)

                For Each drSSN As DataRow In dsSSN.Tables(0).Rows
                    l_SSN = New SSNList
                    l_SSN.pty_id = drSSN("pty_id").ToString
                    l_SSN.fid_ssn = drSSN("fid_ssn").ToString
                    l_SSN.pty_name = drSSN("pty_name").ToString
                    l_SSN.address = drSSN("address").ToString
                    If drSSN("effective_date").ToString <> "" Then
                        l_SSN.effective_date = Format(drSSN("effective_date"), "MM-dd-yyyy").ToUpper
                    End If
                    If drSSN("termination_date").ToString <> "" Then
                        l_SSN.termination_date = Format(drSSN("termination_date"), "MM-dd-yyyy").ToUpper
                    End If
                    l_SSN.address_type = drSSN("address_type").ToString
                    l_SSN.ErrMsg = "SUCCESS"
                    SSNList.Add(l_SSN)
                Next
            Catch ex As Exception
                l_SSN = New SSNList
                l_SSN.ErrMsg = ex.Message.Replace("""", "'").ToString()
                SSNList.Add(l_SSN)
            Finally
                dsSSN.Clear()
                daSSN.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return SSNList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetClaimCount(ByVal pre_cert_id As String) As String
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        Dim cmd As New OracleCommand
        Dim query As String = String.Empty
        Dim result As String = "SUCCESS"
        Dim Count As Integer

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            query = " SELECT COUNT(*) FROM claim_hdrs WHERE pre_cert_id = " & pre_cert_id
            con.Open()
            cmd = New OracleCommand(query, con)
            Count = cmd.ExecuteScalar()
            result = "SUCCESS|" + Count.ToString()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class

Public Class ProcCodeDetl
    Private _pre_prc_id As Int32
    Private _prc_id As Int32
    Private _prc_code As String
    Private _description As String
    Private _ErrMsg As String

    Public Property pre_prc_id() As Int32
        Get
            Return Me._pre_prc_id
        End Get

        Set(ByVal value As Int32)
            If Me._pre_prc_id <> value Then
                Me._pre_prc_id = value
            End If

        End Set
    End Property

    Public Property prc_id() As String
        Get
            Return Me._prc_id
        End Get

        Set(ByVal value As String)
            If Me._prc_id <> value Then
                Me._prc_id = value
            End If

        End Set
    End Property

    Public Property prc_code() As String
        Get
            Return Me._prc_code
        End Get

        Set(ByVal value As String)
            If Me._prc_code <> value Then
                Me._prc_code = value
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

    Public Property ErrMsg() As String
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

Public Class DiagDetl
    Private _pre_dx_id As Int32
    Private _dx_id As Int32
    Private _dx_code As String
    Private _icd_type As String
    Private _description As String
    Private _ErrMsg As String
    Public Property pre_dx_id() As Int32
        Get
            Return Me._pre_dx_id
        End Get

        Set(ByVal value As Int32)
            If Me._pre_dx_id <> value Then
                Me._pre_dx_id = value
            End If

        End Set
    End Property

    Public Property dx_id() As Int32
        Get
            Return Me._dx_id
        End Get

        Set(ByVal value As Int32)
            If Me._dx_id <> value Then
                Me._dx_id = value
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


    Public Property icd_type() As String
        Get
            Return Me._icd_type
        End Get

        Set(ByVal value As String)
            If Me._icd_type <> value Then
                Me._icd_type = value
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
    Public Property ErrMsg() As String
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

Public Class SSNList
    Private _pty_id As Int32
    Private _fid_ssn As String
    Private _pty_name As String
    Private _address As String
    Private _effective_date As String
    Private _termination_date As String
    Private _address_type As String
    Private _errMsg As String

    Public Property pty_id As Int32
        Get
            Return _pty_id
        End Get
        Set(ByVal value As Int32)
            If Me._pty_id <> value Then
                Me._pty_id = value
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


