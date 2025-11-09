'=============================================================================
''   Who                        When                What  
'' ----------               -----------           -------
''  Nandhini R              30-Oct-2018           Initial
''
''  Nandhini R              05-Nov-2018           Modification in GetGrpAttach
''
''  Vijaya Vaishnavi J M    07-Nov-2018           Added functions and query for Athletic Trainer, Facility, Provider, Payer and Network for usercontrols
''  , Anuranjana A       
'' 
''  Vijaya Vaishnavi J M    27-Nov-2018           Added attribute as name in GetProvider function
''  Vijaya Vaishnavi J M    30-Nov-2018           Removed display_flag ='Y' in GetProvider, GetHealthCenter, GetTrainer function. Added NVL for NPI and Specialty
''                                                in GetProviderInfo and GetTrainerInfo function
''  Anuranjana A            30-Nov-2018           Added GetCredNotes and SaveCredNotes function for Credentialing Notes, added context of hc_cred_info_id in GetProvider and GetTrainer
''                                                and context of hc_id in GetProviderInfo and GetTrainerInfo      
''  Vijaya Vaishnavi J M    06-Dec-2018           Added hc_name, dba_name and Changed hc_cred_info table as LEFT JOIN in GetProviderInfo, GetTrainerInfo 
''
''  Kavitha  N              11-Dec-2018           Added med_licence_number,med_licence_exp_dt,dea_number,dea_exp_dt, csr_licence_number,csr_licence_exp_dt 
''                                                in GetProviderInfo and SaveProviderInfo.
''  Anuranjana A            02-Jan-2019           Modified GetCredNotes for 'For column'.
''
''  Anuranjana A            14-Jan-2019           Added Expiry date, Licence Number in GetTrainerInfo
''
''  Anuranjana A            22-Jan-2019           Added GetHoldClaims for Grouplevel and Facility level. 
''
'' Anuranjana A ,           25-Jan-2019           Added ath_tra_cred_info_id in GetNetwork and GetNetworkCarrier function and removed hfContextId in SaveCredNotes Function .
'' M.Ushanandhini                                 Added RunOnboardCredNotesReport function for ucOnboardCredNotes - Group Level credential notes report 
''                                                Query changes in GetCredNotes for showing Txn level notes also and Added Paging for GetCredNotes.
''
'' Anuranjana A             06-Feb-2019           Made Query changes in GetNetwork for prov_notes_cnt and ath_notes_cnt.
''
'' Anuranjana A             13-Feb-2019           Made display flag query changes in GetHealthCenter, GetProvider, GetTrainer.
'' Vijaya Vaishnavi J M                           Changed GetGrpAttach to GetCredentialGrpAttach and added GetTxnDetailGrpAttach for txn detail level group attachment.
'' Karthika R                                     Added CAQHInfo for Trainer Credentialing in GetTrainerInfo and SaveAthTrainfo. 
'' Anuranjana A             10-Jul-2019           Added term_date column in the function GetTrainerInfo and SaveAthTrainInfo.
'' Azhagu Subramaniyan K R  22-Aug-2019           Added (Trainer Type) description column in GetTrainer function.
'' Karthika K K             23-Oct-2019           Removed display_flag in GetCredNotes() function.
'' Anuranjana A             24-Oct-2019           Added display_flag in GetTrainerInfo and GetProviderInfo.
'' Azhagu Subramaniyan K R  04-Nov-2019           Added notes column for trainer.
'' KKSri                    25-Mar-2020           Change datatype from 'varchar' to char for oracleparameters with OUTPUT
'' Vijaya Vaishnavi J M     08-Apr-2020           Changed ErrMsg into ErrorMsg in SavePayerInfo, SaveNetworkInfo, SaveCredNotes functions
'' Vijaya Vaishnavi J M     15-May-2020           Added wf_cred_note_id DESC in GetCredNotes() function - sortExpression.
'' ================================================================================================
Imports System.Web
Imports System.Web.Services
Imports System.Data
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI
Imports System.Collections.Generic
Imports System.Data.OracleClient
Imports ReportsWS

' To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line.
<System.Web.Script.Services.ScriptService()>
<WebService(Namespace:="http://tempuri.org/")> _
<WebServiceBinding(ConformsTo:=WsiProfiles.BasicProfile1_1)> _
<Global.Microsoft.VisualBasic.CompilerServices.DesignerGenerated()> _
Public Class wsOnboarding
    Inherits System.Web.Services.WebService

    <WebMethod(EnableSession:=True)>
    Public Function GetCredentialGrpAttach(ByVal GrpId As String, ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GroupAttachments)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_GrpAttach As New GroupAttachments
        Dim query As String = String.Empty
        Dim l_GrpAttachList As New System.Collections.Generic.List(Of GroupAttachments)
        Dim l_whereStr As String = ""
        Dim l_filterExpression As String = ""
        Dim l_contextId As String = ""
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_sortExp As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GrpAttach = New GroupAttachments
            l_GrpAttach.ErrMsg = "Session Expired"
            l_GrpAttachList.Add(l_GrpAttach)
            Return l_GrpAttachList
        End If

        For Each expression As GridFilterExpression In filterExpressionList
            If expression.FieldName = "creation_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
                End If
            End If
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "1,2,3,4,5,6", sortExpression)
        Try
            con.Open()
            query = "SELECT  * FROM " &
                         " ( " &
                            " SELECT " &
                                        " q.* " &
                                        " , Count(*) OVER() AttachedDocCnt " &
                                        " , ROW_NUMBER() OVER ( " & sortExpression & " )    rnum " &
                                        " , MAX(ROWNUM) OVER(PARTITION BY 1)                rows_count " &
                            " FROM ( " &
                                       " WITH group_lists AS " & _
                                     " ( " & _
                                            " SELECT " & _
                                                    " g.grp_id " & _
                                            " FROM " & _
                                                    " groups	g " & _
                                            " WHERE " & _
                                                    " g.grp_id = " & GrpId & _
                                    " ) " & _
                                    " , hc_lists AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " hc.hc_id " & _
                                                    " , hc.hc_name " & _
                                                    " , hc.athletic_billing_center_flag " & _
                                            " FROM " & _
                                                    " group_lists			g " & _
                                                    " JOIN health_centers	hc	ON	( g.grp_id = hc.grp_id AND ( hc.display_flag = 'Y' OR hc.athletic_billing_center_flag = 'Y' ) ) " & _
                                                    " JOIN hc_cred_info		hci	ON	( hc.hc_id = hci.hc_id ) " & _
                                        " ) " & _
                                    " , provider_lists AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " pr.pm_res_id " & _
                                                    " , pm_pkg.get_resource_name(pr.pm_res_id) pm_res_name " &
                                            " FROM " & _
                                                    " group_lists		g " & _
                                                    " JOIN pm_resources	pr	ON	( g.grp_id = pr.grp_id AND pr.display_flag = 'Y' ) " & _
                                        " ) " & _
                                    " , credentialing_providers AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " hc.hc_id " & _
                                                    " , hc.hc_name " & _
                                                    " , ppfl.pm_res_id " & _
                                                    " , p.pm_res_name   pm_res_name " &
                                            " FROM " & _
                                                    " hc_lists			            hc " & _
                                                    " JOIN pm_prov_facility_lookup 	ppfl	ON	( hc.hc_id = ppfl.hc_id ) " & _
                                                    " JOIN provider_lists		    p	    ON	( ppfl.pm_res_id = p.pm_res_id ) " & _
                                        " ) " & _
                                    " , trainer_lists AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " t.ath_trainer_id " & _
                                                    " , t.first_name || ' ' || t.last_name		ath_tra_name " &
                                            " FROM " & _
                                                    " group_lists		        g " & _
                                                    " JOIN athletic_trainers    t	ON	( g.grp_id = t.grp_id AND t.display_flag = 'Y' AND t.certified_trainer_flag = 'Y' ) " & _
                                        " ) " & _
                                    " , credentialing_trainers AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " hc.hc_id " & _
                                                    " , hc.hc_name " & _
                                                    " , t.ath_trainer_id " & _
                                                    " , t.ath_tra_name      ath_tra_name " &
                                            " FROM " & _
                                                    " trainer_lists	t	 " & _
                                                    " JOIN hc_lists	hc	ON	( hc.athletic_billing_center_flag = 'Y' ) " & _
                                        " ) " & _
                                    " , process_lists AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " wp.entity_type " & _
                                                    " , wpt.wf_proc_txn_id " & _
                                                    " , 1 entity_order     " & _
                                                    " , NULL    hc_name     " & _
                                                    " , NULL    pm_res_name     " & _
                                                    " , NULL    ath_tra_name     " & _
                                            " FROM " & _
                                                    " group_lists		    g " & _
                                                    " JOIN wf_process_txns	wpt	ON	( g.grp_id = wpt.grp_id ) " & _
                                                    " JOIN wf_processes	    wp  ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'SCHOOL' ) " & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                                    " wp.entity_type " & _
                                                    " , wpt.wf_proc_txn_id " & _
                                                    " , 2 entity_order     " & _
                                                    " , hc.hc_name      hc_name     " & _
                                                    " , NULL            pm_res_name     " & _
                                                    " , NULL            ath_tra_name     " & _
                                            " FROM " & _
                                                    " hc_lists		        hc " & _
                                                    " JOIN wf_process_txns	wpt ON	( hc.hc_id = wpt.hc_id ) " & _
                                                    " JOIN wf_processes	    wp  ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'FACILITY' ) " & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                                    " wp.entity_type " & _
                                                    " , wpt.wf_proc_txn_id " & _
                                                    " , 2  entity_order     " & _
                                                    " , NULL                hc_name     " & _
                                                    " , p.pm_res_name       pm_res_name     " & _
                                                    " , NULL                ath_tra_name     " & _
                                            " FROM " & _
                                                    " provider_lists		p " & _
                                                    " JOIN wf_process_txns	wpt	ON	( p.pm_res_id = wpt.pm_res_id ) " & _
                                                    " JOIN wf_processes	    wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'PROVIDER' ) " & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                                    " wp.entity_type " & _
                                                    " , wpt.wf_proc_txn_id " & _
                                                    " , 3  entity_order     " & _
                                                    " , cp.hc_name          hc_name     " & _
                                                    " , cp.pm_res_name      pm_res_name     " & _
                                                    " , NULL                ath_tra_name     " & _
                                            " FROM " & _
                                                    " credentialing_providers	cp " & _
                                                    " JOIN wf_process_txns	    wpt	ON	( cp.pm_res_id = wpt.pm_res_id AND cp.hc_id = wpt.hc_id ) " & _
                                                    " JOIN wf_processes	        wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'PROV_FACILITY' ) " & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                                    " wp.entity_type " & _
                                                    " , wpt.wf_proc_txn_id " & _
                                                    " , 2  entity_order     " & _
                                                    " , NULL                hc_name     " & _
                                                    " , NULL                pm_res_name     " & _
                                                    " , t.ath_tra_name      ath_tra_name     " & _
                                            " FROM " & _
                                                    " trainer_lists		t " & _
                                                    " JOIN wf_process_txns	wpt	ON	( t.ath_trainer_id = wpt.ath_trainer_id ) " & _
                                                    " JOIN wf_processes	wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'TRAINER' ) " & _
                                            " UNION ALL " & _
                                            " SELECT " & _
                                                    " wp.entity_type " & _
                                                    " , wpt.wf_proc_txn_id " & _
                                                    " , 3  entity_order     " & _
                                                    " , ct.hc_name          hc_name     " & _
                                                    " , NULL                pm_res_name     " & _
                                                    " , ct.ath_tra_name     ath_tra_name     " & _
                                            " FROM " & _
                                                    " credentialing_trainers	ct " & _
                                                    " JOIN wf_process_txns	    wpt	ON	( ct.ath_trainer_id = wpt.ath_trainer_id AND ct.hc_id = wpt.hc_id ) " & _
                                                    " JOIN wf_processes	        wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'TRAINER_FACILITY' ) " & _
                                        " ) " & _
                                    " , att_lists AS " & _
                                        " ( " & _
                                            " SELECT " & _
                                                    " pl.entity_order " & _
                                                    " , pl.entity_type " & _
                                                    " , wf_pkg.get_wf_proc_txn_desc(wtt.wf_task_txn_id)                      for_desc    " & _
                                                    " , at.att_typ_code " & _
                                                    " , att.description " & _
                                                    " , TO_CHAR(att.creation_date, 'MM-dd-yyyy') creation_date " & _
                                                    " , att.att_id " & _
                                                    " , wtt.wf_task_txn_id " & _
                                                    " , pl.hc_name " & _
                                                    " , pl.pm_res_name " & _
                                                    " , pl.ath_tra_name " & _
                                                    " , wfc.wf_carr_name " & _
                                            " FROM " & _
                                                    " process_lists		        pl " & _
                                                    " JOIN wf_task_txns	        wtt	    ON	( pl.wf_proc_txn_id = wtt.wf_proc_txn_id ) " & _
                                                    " JOIN wf_tasks	            wft	    ON  ( wft.wf_task_id = wtt.wf_task_id ) " & _
                                                    " JOIN wf_task_txn_dtls     wttd	ON	( wtt.wf_task_txn_id = wttd.wf_task_txn_id )   " & _
                                                    " JOIN attachments          att	    ON	( wttd.wf_task_txn_dtl_id = att.wf_task_txn_dtl_id )   " & _
                                                    " JOIN attachment_types     at	    ON	( att.att_typ_id = at.att_typ_id )  " & _
                                                    " LEFT JOIN wf_carriers	    wfc	    ON  ( wfc.wf_carr_id = wft.wf_carr_id ) " & _
                                        " ) " & _
                                    " SELECT " & _
                                            " * " & _
                                    " FROM " & _
                                            " att_lists " & _
                                    " ORDER BY " & _
                                            " 1, 2, 3, 4, 5, 6 " & _
                                 " ) q " &
                           " WHERE " &
                                " 1 =1 " &
                                  l_filterExpression.ToUpper &
                         " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GrpAttach = New GroupAttachments
                l_GrpAttach.att_id = dr("att_id").ToString
                l_GrpAttach.att_typ_code = dr("att_typ_code").ToString
                l_GrpAttach.description = dr("description").ToString
                l_GrpAttach.creation_date = dr("creation_date").ToString
                l_GrpAttach.entity_type = dr("entity_type").ToString
                l_GrpAttach.for_desc = dr("for_desc").ToString
                l_GrpAttach.RowCount = dr("AttachedDocCnt").ToString
                l_GrpAttach.hc_name = dr("hc_name").ToString
                l_GrpAttach.pm_res_name = dr("pm_res_name").ToString
                l_GrpAttach.ath_tra_name = dr("ath_tra_name").ToString
                l_GrpAttach.wf_carr_name = dr("wf_carr_name").ToString
                l_GrpAttach.ErrMsg = "SUCCESS"
                l_GrpAttachList.Add(l_GrpAttach)
            Next

        Catch ex As Exception
            l_GrpAttach = New GroupAttachments
            l_GrpAttach.ErrMsg = ex.Message.Replace("""", "'")
            l_GrpAttachList.Add(l_GrpAttach)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return l_GrpAttachList
    End Function

    Public Class GroupAttachments
        Private _att_typ_code As String
        Private _att_id As String
        Private _description As String
        Private _creation_date As String
        Private _entity_type As String
        Private _for_desc As String
        Private _RowCount As String
        Private _hc_name As String
        Private _pm_res_name As String
        Private _ath_tra_name As String
        Private _wf_carr_name As String
        Private _ErrMsg As String

        Public Property att_typ_code As String
            Get
                Return _att_typ_code
            End Get
            Set(ByVal value As String)
                If Me._att_typ_code <> value Then
                    Me._att_typ_code = value
                End If
            End Set
        End Property

        Public Property att_id As String
            Get
                Return _att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property creation_date As String
            Get
                Return _creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property entity_type As String
            Get
                Return _entity_type
            End Get
            Set(ByVal value As String)
                If Me._entity_type <> value Then
                    Me._entity_type = value
                End If
            End Set
        End Property

        Public Property for_desc As String
            Get
                Return _for_desc
            End Get
            Set(ByVal value As String)
                If Me._for_desc <> value Then
                    Me._for_desc = value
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

        Public Property hc_name() As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
                End If
            End Set
        End Property

        Public Property pm_res_name() As String
            Get
                Return Me._pm_res_name
            End Get
            Set(ByVal value As String)
                If Me._pm_res_name <> value Then
                    Me._pm_res_name = value
                End If
            End Set
        End Property

        Public Property ath_tra_name() As String
            Get
                Return Me._ath_tra_name
            End Get
            Set(ByVal value As String)
                If Me._ath_tra_name <> value Then
                    Me._ath_tra_name = value
                End If
            End Set
        End Property

        Public Property wf_carr_name() As String
            Get
                Return Me._wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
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

    <WebMethod(EnableSession:=True)>
    Public Function ShowSaveCancel(ByVal UserName As String) As String
        Dim result As String = ""
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
        End If

        Try
            con.Open()
            query = " SELECT " & _
                            " COUNT(1) " & _
                    " FROM " & _
                            " dba_role_privs drp          " & _
                    " WHERE " & _
                            " granted_role = 'ECS_CRED_INFO_ADMIN' " & _
                            " AND grantee = '" & UserName & "'"

            cmd = New OracleCommand(query, con)
            result = cmd.ExecuteScalar()
            result = "SUCCESS|" + result
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    ''Athletic Trainer

    <WebMethod(EnableSession:=True)>
    Public Function GetTrainer(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        If context("hfatheleticBilFlag").ToString = "Y" Then

            query = " SELECT " & _
                            " at.ath_trainer_id  " & _
                            " , at.first_name  " & _
                            " , at.last_name   " & _
                            " , at.first_name || ' ' || at.last_name     ath_train_name  " & _
                            " , at.npi_number " & _
                            " , tt.description " & _
                    " FROM  " & _
                            " athletic_trainers         at  " & _
                            " JOIN trainer_types        tt      ON  (at.ath_train_typ_id = tt.ath_train_typ_id)" & _
                    " WHERE " & _
                            " grp_id = " & context("grp_id").ToString &
                            " AND NOT EXISTS (SELECT 1 FROM ath_trainer_cred_info    atci  WHERE atci.ath_trainer_id = at.ath_trainer_id AND atci.hc_cred_info_id = " & context("hc_cred_info_id").ToString & " ) " &
                            " AND (at.display_flag = 'Y' AND at.certified_trainer_flag = 'Y') " &
                    " ORDER BY " & _
                            " last_name, first_name "


            Dim con As New OracleConnection
            con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
            Dim cmd As New OracleCommand(query, con)
            Dim daUsers As New OracleDataAdapter(cmd)
            Dim dtUsers As New DataTable

            Try
                con.Open()
                daUsers.Fill(dtUsers)
                For Each drPayServices As DataRow In dtUsers.Rows
                    itemData = New RadComboBoxItemData
                    itemData.Value = drPayServices("ath_trainer_id").ToString
                    itemData.Text = drPayServices("ath_train_name").ToString
                    itemData.Attributes("first_name") = drPayServices("first_name").ToString
                    itemData.Attributes("last_name") = drPayServices("last_name").ToString
                    itemData.Attributes("npi_number") = drPayServices("npi_number").ToString
                    itemData.Attributes("description") = drPayServices("description").ToString
                    result.Add(itemData)
                Next
                combodata.Items = result.ToArray
            Catch ex As Exception
                itemData = New RadComboBoxItemData()
                itemData.Text = "Error"
                itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
                itemData.Value = "0"
                result.Add(itemData)
                combodata.Items = result.ToArray()
            Finally
                dtUsers.Dispose()
                daUsers.Dispose()
                cmd.Dispose()
                con.Close()
            End Try
        End If
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetTrainerInfo(ByVal ath_tra_id As String, ByVal hc_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim dr As OracleDataReader
        Dim result As String = "SUCCESS|"

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
        End If

        Try
            con.Open()
            query = " SELECT " &
                              " atci.ath_tra_cred_info_id " &
                             " , NVL(atci.last_name,att.last_name)      last_name " &
                             " , NVL(atci.first_name,att.first_name)    first_name " &
                             " , atci.title               " &
                             " , atci.specialty " &
                             " , NVL2(atci.ath_trainer_id, atci.npi, att.npi_number)                  npi " &
                             " , atci.softcare_detail_report " &
                             " , atci.added_date " &
                             " , att.ath_trainer_id " &
                             " , g.grp_num " &
                             " , g.name  " &
                             " , hci.hc_cred_info_id " &
                             " , hc.hc_name " &
                             " , NVL2(atci.ath_trainer_id,hci.dba_name,  hc.hc_name)   dba_name " &
                             " , atci.licence_number " &
                             " , atci.expiry_date" &
                             " , atci.caqh_Id" &
                             " , atci.caqh_username" &
                             " , atci.caqh_password" &
                             " , atci.status" &
                             " , atci.caqh_reattestation_date" &
                             " , atci.next_reattestation_date" &
                             " , atci.term_date " &
                             " , att.display_flag " &
                             " , atci.notes " &
                    " FROM " &
                            " athletic_trainers                 att " &
                            " JOIN groups 		                g       ON ( att.grp_id = g.grp_id ) " &
                            " JOIN health_centers 		        hc      ON ( g.grp_id = hc.grp_id ) " &
                            " LEFT JOIN hc_cred_info 		    hci     ON ( hc.hc_id = hci.hc_id ) " &
                            " LEFT JOIN ath_trainer_cred_info   atci    ON ( hci.hc_cred_info_id = atci.hc_cred_info_id AND att.ath_trainer_id = atci.ath_trainer_id ) " &
                    " WHERE " &
                         " att.ath_trainer_id = " & ath_tra_id &
                         " AND hc.hc_id = " & hc_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + dr("ath_tra_cred_info_id").ToString +
                            "|" + dr("last_name").ToString +
                            "|" + dr("first_name").ToString +
                            "|" + dr("title").ToString +
                            "|" + dr("specialty").ToString +
                            "|" + dr("npi").ToString +
                            "|" + dr("softcare_detail_report").ToString +
                            "|" + dr("added_date").ToString +
                            "|" + dr("ath_trainer_id").ToString +
                            "|" + dr("name").ToString +
                            "|" + dr("hc_cred_info_id").ToString +
                            "|" + dr("hc_name").ToString +
                            "|" + dr("dba_name").ToString +
                            "|" + dr("licence_number").ToString +
                            "|" + dr("expiry_date").ToString +
                            "|" + dr("caqh_Id").ToString +
                            "|" + dr("caqh_username").ToString +
                            "|" + dr("caqh_password").ToString +
                            "|" + dr("status").ToString +
                            "|" + dr("caqh_reattestation_date").ToString +
                            "|" + dr("next_reattestation_date").ToString +
                             "|" + dr("term_date").ToString +
                             "|" + dr("display_flag").ToString +
                             "|" + dr("notes").ToString

                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function SaveAthTrainfo(ByVal Mode As String, ByVal Ath_Tra_Cred_info_Id As String, ByVal Ath_Tra_Id As String,
                                          ByVal Lastname As String, ByVal Firstname As String, ByVal Title As String, ByVal Specality As String,
                                          ByVal Npi As String, ByVal DateAdded As String, ByVal SoftcareDtlReport As String, ByVal hc_cred_info_id As String, ByVal TrainerExpiryDate As String, ByVal TrainerLicence As String,
                                          ByVal AthCAQHId As String, ByVal AthCAQHUsername As String, ByVal AthCAQHPassword As String, ByVal AthStatus As String, ByVal AthCAQHReattesDate As String, ByVal AthNxtReattestation As String, ByVal TermDate As String, ByVal notes As String) As String

        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Ath_Tra_Class As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE                                                                       " &
                    " 	l_err_point	NUMBER := 0 ;                                                   " &
                    " BEGIN                                                                         " &
                    "    	IF :P_MODE = 'INSERT' THEN                                              " &
                    " 		l_err_point := 1 ;                                                      " &
                    " 			INSERT INTO                                                         " &
                    " 				ath_trainer_cred_info(                                          " &
                    " 			        	last_name                                               " &
                    " 			        	, first_name                                            " &
                    " 			        	, title                                                 " &
                    " 			        	, specialty                                             " &
                    " 			        	, npi                                                   " &
                    " 			        	, softcare_detail_report                                " &
                    " 			        	, added_date                                            " &
                    " 			        	, ath_trainer_id                                        " &
                    " 			        	, hc_cred_info_id                                       " &
                    "                       , expiry_date                                           " &
                    "                       , licence_number                                        " &
                    "                       , caqh_id                                               " &
                    "                       , caqh_username                                         " &
                    "                       , caqh_password                                         " &
                    "                       , status                                                " &
                    "                       , caqh_reattestation_date                               " &
                    "                       , next_reattestation_date                               " &
                    "                       , term_date                                             " &
                    "                       , notes                                                 " &
                    " 				)                                                               " &
                    " 				VALUES(                                                         " &
                    " 					      :P_LAST_NAME                                          " &
                    " 			        	, :P_FIRST_NAME                                         " &
                    " 			        	, :P_TITLE                                              " &
                    " 			        	, :P_SPECIALTY                                          " &
                    " 			        	, :P_NPI                                                " &
                    " 			        	, :P_SOFTCARE_DETAIL_REPORT                             " &
                    " 			        	, :P_ADDED_DATE                                         " &
                    " 			        	, :P_ATH_TRAINER_ID                                     " &
                    "                       , :P_HC_CRED_INFO_ID                                    " &
                    "                       , :P_EXPIRY_DATE                                        " &
                    "                       , :P_LICENCE_NUMBER                                     " &
                    "                       , :P_CAQH_ID                                            " &
                    "                       , :P_CAQH_USERNAME                                      " &
                    "                       , :P_CAQH_PASSWORD                                      " &
                    "                       , :P_STATUS                                             " &
                    "                       , :P_CAQH_REATTESTATION_DATE                            " &
                    "                       , :P_NEXT_REATTESTATION_DATE                            " &
                    "                       , :P_TERM_DATE                                          " &
                    "                       , :P_NOTES                                              " &
                    " 				)                                                               " &
                    " 				RETURNING                                                       " &
                    " 				    ath_tra_cred_info_id                                        " &
                    " 				INTO                                                            " &
                    " 				    :P_ATH_TRA_CRED_INFO_ID ;                                   " &
                    "    	ELSIF :P_MODE = 'UPDATE' THEN                                            " &
                    "    		l_err_point := 2 ;                                                  " &
                    "    	        	UPDATE                                                      " &
                    "    	            		ath_trainer_cred_info                                   " &
                    "    	        	SET                                                         " &
                    "    	            		last_name                   = :P_LAST_NAME          " &
                    "    	            		, first_name                = :P_FIRST_NAME         " &
                    "    	            		, title                     = :P_TITLE              " &
                    "    	            		, specialty                 = :P_SPECIALTY          " &
                    "    	            		, npi                       = :P_NPI                    " &
                    "    	            		, softcare_detail_report    = :P_SOFTCARE_DETAIL_REPORT " &
                    "    	            		, added_date                = :P_ADDED_DATE             " &
                    "                           , expiry_date               = :P_EXPIRY_DATE            " &
                    "                           , licence_number            = :P_LICENCE_NUMBER         " &
                    "                           , caqh_id                   = :P_CAQH_ID                " &
                    "                           , caqh_username             = :P_CAQH_USERNAME          " &
                    "                           , caqh_password             = :P_CAQH_PASSWORD          " &
                    "                           , status                    = :P_STATUS                 " &
                    "                           , caqh_reattestation_date   = :P_CAQH_REATTESTATION_DATE" &
                    "                           , next_reattestation_date   = :P_NEXT_REATTESTATION_DATE" &
                    "                           , term_date                 = :P_TERM_DATE              " &
                    "                           , notes                     = :P_NOTES                  " &
                    " 		   	        WHERE                                                           " &
                    " 		       		        ath_tra_cred_info_id = :P_ATH_TRA_CRED_INFO_ID ;        " &
                    "    	END IF ;                                                                    " &
                    "    	:P_MESSAGE := 'SUCCESS' ;                                                    " &
                    " EXCEPTION                                                                         " &
                    " 	WHEN OTHERS THEN                                                                " &
                    "    	:P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE ATH_TRA_CRED_INFO - ' || SQLERRM ; " &
                    "    	ROLLBACK ;                                                                  " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Ath_Tra_Class = New OracleParameter("P_ATH_TRA_CRED_INFO_ID", OracleType.Number, 10)
            l_Ath_Tra_Class.Direction = ParameterDirection.InputOutput
            If Ath_Tra_Cred_info_Id = "" Then
                l_Ath_Tra_Class.Value = DBNull.Value
            Else
                l_Ath_Tra_Class.Value = Ath_Tra_Cred_info_Id
            End If
            cmd.Parameters.Add(l_Ath_Tra_Class)

            cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = IIf(Lastname <> "", Lastname, DBNull.Value)
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = IIf(Firstname <> "", Firstname, DBNull.Value)
            cmd.Parameters.Add("P_TITLE", OracleType.VarChar, 10).Value = IIf(Title <> "", Title, DBNull.Value)
            cmd.Parameters.Add("P_SPECIALTY", OracleType.VarChar, 40).Value = IIf(Specality <> "", Specality, DBNull.Value)
            cmd.Parameters.Add("P_NPI", OracleType.VarChar, 10).Value = IIf(Npi <> "", Npi, DBNull.Value)
            cmd.Parameters.Add("P_SOFTCARE_DETAIL_REPORT", OracleType.VarChar, 100).Value = IIf(SoftcareDtlReport <> "", SoftcareDtlReport, DBNull.Value)
            cmd.Parameters.Add("P_ADDED_DATE", OracleType.DateTime).Value = IIf(DateAdded <> "", DateAdded, DBNull.Value)
            cmd.Parameters.Add("P_ATH_TRAINER_ID", OracleType.Number, 10).Value = Ath_Tra_Id
            cmd.Parameters.Add("P_HC_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(hc_cred_info_id <> "", hc_cred_info_id, DBNull.Value)
            cmd.Parameters.Add("P_EXPIRY_DATE", OracleType.DateTime).Value = IIf(TrainerExpiryDate <> "", TrainerExpiryDate, DBNull.Value)
            cmd.Parameters.Add("P_LICENCE_NUMBER", OracleType.VarChar, 25).Value = IIf(TrainerLicence <> "", TrainerLicence, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_ID", OracleType.VarChar, 40).Value = IIf(AthCAQHId <> "", AthCAQHId, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_USERNAME", OracleType.VarChar, 40).Value = IIf(AthCAQHUsername <> "", AthCAQHUsername, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_PASSWORD", OracleType.VarChar, 40).Value = IIf(AthCAQHPassword <> "", AthCAQHPassword, DBNull.Value)
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 40).Value = IIf(AthStatus <> "", AthStatus, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_REATTESTATION_DATE", OracleType.DateTime).Value = IIf(AthCAQHReattesDate <> "", AthCAQHReattesDate, DBNull.Value)
            cmd.Parameters.Add("P_NEXT_REATTESTATION_DATE", OracleType.DateTime).Value = IIf(AthNxtReattestation <> "", AthNxtReattestation, DBNull.Value)
            cmd.Parameters.Add("P_TERM_DATE", OracleType.DateTime).Value = IIf(TermDate <> "", TermDate, DBNull.Value)
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = IIf(notes <> "", notes, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000) ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_Ath_Tra_Class.Value.ToString + "|" + Ath_Tra_Id
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    '' Facility

    <WebMethod(EnableSession:=True)>
    Public Function GetHeathCenter(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        query = " SELECT " &
                        " hc.hc_name " &
                        " , hc.hc_id " &
                        " , hc.amd_facility_code " &
                        " , hc.display_flag " &
                " FROM " &
                        " health_centers hc " &
                " WHERE " &
                        " hc.grp_id = " & context("grp_id").ToString &
                        " AND NOT EXISTS (SELECT 1 FROM hc_cred_info    hcci  WHERE hcci.hc_id = hc.hc_id) " & _
                        " AND (hc.display_flag = 'Y' OR athletic_billing_center_flag = 'Y')" & _
                " ORDER BY " &
                        " hc.hc_name "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable

        Try
            con.Open()
            da.Fill(dt)
            For Each dr As DataRow In dt.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = dr("hc_id").ToString
                itemData.Text = dr("amd_facility_code").ToString
                itemData.Attributes("amd_facility_code") = dr("amd_facility_code").ToString
                itemData.Attributes("hc_name") = dr("hc_name").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetFacilityInfo(ByVal hc_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim dr As OracleDataReader
        Dim result As String = "SUCCESS|"

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
        End If

        Try
            con.Open()
            query = " SELECT  " & _
                        " hci.hc_cred_info_id  " & _
                        " , NVL(hci.dba_name,hc.hc_name)   dba_name " & _
                        " , hci.enrollhub_username  " & _
                        " , hci.enrollhub_password   " & _
                        " , hci.tin  " & _
                        " , hci.npi  " & _
                        " , hci.county   " & _
                        " , hci.practice_location  " & _
                        " , hci.remit_address  " & _
                        " , hc.hc_id " & _
                        " , hci.bcbs_tx_grp_record_id  " & _
                    " FROM   " & _
                        " health_centers            hc   " & _
                        " LEFT JOIN hc_cred_info	hci ON( hci.hc_id = hc.hc_id)  " & _
                    " WHERE " & _
                         " hc.hc_id = " & hc_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + dr("hc_cred_info_id").ToString +
                            "|" + dr("dba_name").ToString +
                            "|" + dr("enrollhub_username").ToString +
                            "|" + dr("enrollhub_password").ToString +
                            "|" + dr("npi").ToString +
                            "|" + dr("tin").ToString +
                            "|" + dr("county").ToString +
                            "|" + dr("practice_location").ToString +
                            "|" + dr("remit_address").ToString +
                            "|" + dr("hc_id").ToString +
                            "|" + dr("bcbs_tx_grp_record_id").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Function SaveFacilityInfo(ByVal Mode As String, ByVal Hc_Cred_Info_Id As String, ByVal Hc_Id As String,
                                                ByVal Dba_name As String, ByVal Enroll_Username As String, ByVal Enroll_Password As String, ByVal Group_NPI As String,
                                                ByVal TIN As String, ByVal Txn_Group_Needed As String, ByVal County As String, ByVal Prac_location As String, ByVal Remit_Address As String) As String

        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_Hc_Cred_Info_Id As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                    "       l_err_point	NUMBER := 0 ;" &
                    " BEGIN " &
                    "       IF :P_MODE = 'INSERT' THEN " &
                    "       l_err_point := 1 ; " &
                    "           INSERT INTO " &
                    "                   hc_cred_info( " &
                    "                       dba_name " &
                    "                       , enrollhub_username " &
                    "                       , enrollhub_password " &
                    "                       , tin " &
                    "                       , npi " &
                    "                       , county " &
                    "                       , practice_location " &
                    "                       , remit_address " &
                    "                       , hc_id " &
                    "                       , bcbs_tx_grp_record_id " &
                    "                   ) " &
                    "           VALUES( " &
                    "                       :P_DBA_NAME " &
                    "                       , :P_ENROLLHUB_USERNAME " &
                    "                       , :P_ENROLLHUB_PASSWORD " &
                    "                       , :P_TIN " &
                    "                       , :P_NPI " &
                    "                       , :P_COUNTY " &
                    "                       , :P_PRACTICE_LOCATION " &
                    "                       , :P_REMIT_ADDRESS " &
                    "                       , :P_HC_ID " &
                    "                       , :P_BCBS_TX_GRP_RECORD_ID " &
                    "                   ) " &
                    "           RETURNING " &
                    "                   hc_cred_info_id " &
                    "           INTO " &
                    "                   :P_HC_CRED_INFO_ID ; " &
                    "       ELSIF :P_MODE = 'UPDATE' THEN " &
                    "           l_err_point := 2 ; " &
                    "           UPDATE " &
                    "               hc_cred_info " &
                    "           SET " &
                    "                   dba_name                = :P_DBA_NAME " &
                    "                   , enrollhub_username    = :P_ENROLLHUB_USERNAME " &
                    "                   , enrollhub_password    = :P_ENROLLHUB_PASSWORD " &
                    "                   , tin                   = :P_TIN " &
                    "                   , npi                   = :P_NPI " &
                    "                   , county                = :P_COUNTY " &
                    "                   , practice_location     = :P_PRACTICE_LOCATION " &
                    "                   , remit_address         = :P_REMIT_ADDRESS " &
                    "                   , bcbs_tx_grp_record_id = :P_BCBS_TX_GRP_RECORD_ID " &
                    "           WHERE " &
                    "                   hc_cred_info_id = :P_HC_CRED_INFO_ID ; " &
                    "       END IF ; " &
                    "       :P_MESSAGE := 'SUCCESS' ; " &
                    "   EXCEPTION " &
                    "       WHEN OTHERS THEN " &
                    "       :P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE HC_CRED_INFO - ' || SQLERRM ; " &
                    "       ROLLBACK ; " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            l_Hc_Cred_Info_Id = New OracleParameter("P_HC_CRED_INFO_ID", OracleType.Number, 10)
            l_Hc_Cred_Info_Id.Direction = ParameterDirection.InputOutput
            If Hc_Cred_Info_Id = "" Then
                l_Hc_Cred_Info_Id.Value = DBNull.Value
            Else
                l_Hc_Cred_Info_Id.Value = Hc_Cred_Info_Id
            End If
            cmd.Parameters.Add(l_Hc_Cred_Info_Id)

            cmd.Parameters.Add("P_DBA_NAME", OracleType.VarChar, 200).Value = IIf(Dba_name <> "", Dba_name, DBNull.Value)
            cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = IIf(Hc_Id <> "", Hc_Id, DBNull.Value)
            cmd.Parameters.Add("P_ENROLLHUB_USERNAME", OracleType.VarChar, 40).Value = IIf(Enroll_Username <> "", Enroll_Username, DBNull.Value)
            cmd.Parameters.Add("P_ENROLLHUB_PASSWORD", OracleType.VarChar, 40).Value = IIf(Enroll_Password <> "", Enroll_Password, DBNull.Value)
            cmd.Parameters.Add("P_TIN", OracleType.VarChar, 10).Value = IIf(TIN <> "", TIN, DBNull.Value)
            cmd.Parameters.Add("P_NPI", OracleType.VarChar, 10).Value = IIf(Group_NPI <> "", Group_NPI, DBNull.Value)
            cmd.Parameters.Add("P_COUNTY", OracleType.VarChar, 60).Value = IIf(County <> "", County, DBNull.Value)
            cmd.Parameters.Add("P_PRACTICE_LOCATION", OracleType.VarChar, 4000).Value = IIf(Prac_location <> "", Prac_location, DBNull.Value)
            cmd.Parameters.Add("P_REMIT_ADDRESS", OracleType.VarChar, 4000).Value = IIf(Remit_Address <> "", Remit_Address, DBNull.Value)
            cmd.Parameters.Add("P_BCBS_TX_GRP_RECORD_ID", OracleType.VarChar, 20).Value = IIf(Txn_Group_Needed <> "", Txn_Group_Needed, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = Mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)    ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_Hc_Cred_Info_Id.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    '' Payer

    <WebMethod(EnableSession:=True)> _
    Public Function GetCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        query = " SELECT " & _
                    " wfc.wf_carr_id " & _
                    " , wfc.wf_carr_code " & _
                    " , wfc.wf_carr_name " & _
                " FROM " & _
                    " wf_carriers wfc" & _
                " WHERE " & _
                    " NOT EXISTS ( " & _
                    " SELECT 1 " & _
                    " FROM    hc_payer_cred_info hcpci " & _
                    " WHERE   hcpci.wf_carr_id = wfc.wf_carr_id " & _
                    "           AND hcpci.hc_cred_info_id = " & context("hc_cred_info_id") & " ) " & _
                " ORDER BY " & _
                    " wfc.wf_carr_code "

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("wf_carr_code").ToString()
                itemData.Value = dtRow("wf_carr_id").ToString()
                itemData.Attributes("wf_carr_name") = dtRow("wf_carr_name").ToString()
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
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetPayer(ByVal hc_id As String) As System.Collections.Generic.IList(Of GetPayerClass)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_GetPayer As New GetPayerClass
        Dim GetPayerList As New System.Collections.Generic.List(Of GetPayerClass)

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetPayer = New GetPayerClass
            l_GetPayer.ErrMsg = "Session Expired"
            GetPayerList.Add(l_GetPayer)
            Return GetPayerList
        End If

        Try
            query = " SELECT " & _
                             " hcpci.hc_payer_cred_info_id " & _
                             " , TO_CHAR(hcpci.remittance_applied_date,'MM-dd-yyyy') remittance_applied_date" & _
                             " , TO_CHAR(hcpci.remittance_authorized_date,'MM-dd-yyyy') remittance_authorized_date" & _
                             " , TO_CHAR(hcpci.claims_applied_date,'MM-dd-yyyy') claims_applied_date" & _
                             " , TO_CHAR(hcpci.claims_authorized_date,'MM-dd-yyyy') claims_authorized_date" & _
                             " , TO_CHAR(hcpci.eft_applied_date,'MM-dd-yyyy') eft_applied_date" & _
                             " , TO_CHAR(hcpci.eft_authorized_date,'MM-dd-yyyy') eft_authorized_date" & _
                             " , TO_CHAR(hcpci.denied_date,'MM-dd-yyyy') denied_date" & _
                             " , wfc.wf_carr_name " & _
                             " , wfc.wf_carr_code " & _
                             " , wfc.wf_carr_id " & _
                    " FROM " & _
                            " hc_payer_cred_info	hcpci " & _
                            " JOIN wf_carriers wfc ON (wfc.wf_carr_id = hcpci.wf_carr_id) " & _
                    " WHERE " & _
                            " hcpci.hc_cred_info_id = " & hc_id &
                    " ORDER BY " & _
                            " wfc.wf_carr_name "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetPayer = New GetPayerClass
                l_GetPayer.hc_payer_cred_info_id = dr("hc_payer_cred_info_id").ToString
                l_GetPayer.remittance_applied_date = dr("remittance_applied_date").ToString
                l_GetPayer.remittance_authorized_date = dr("remittance_authorized_date").ToString
                l_GetPayer.claims_applied_date = dr("claims_applied_date").ToString
                l_GetPayer.claims_authorized_date = dr("claims_authorized_date").ToString
                l_GetPayer.eft_applied_date = dr("eft_applied_date").ToString
                l_GetPayer.eft_authorized_date = dr("eft_authorized_date").ToString
                l_GetPayer.denied_date = dr("denied_date").ToString
                l_GetPayer.wf_carr_name = dr("wf_carr_name").ToString
                l_GetPayer.wf_carr_code = dr("wf_carr_code").ToString
                l_GetPayer.wf_carr_id = dr("wf_carr_id").ToString
                l_GetPayer.ErrMsg = "SUCCESS"
                GetPayerList.Add(l_GetPayer)
            Next
        Catch ex As Exception
            l_GetPayer = New GetPayerClass
            l_GetPayer.ErrMsg = ex.Message.Replace("""", "'")
            GetPayerList.Add(l_GetPayer)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetPayerList
    End Function

    Public Class GetPayerClass
        Private _hc_payer_cred_info_id As String
        Private _remittance_applied_date As String
        Private _remittance_authorized_date As String
        Private _claims_applied_date As String
        Private _claims_authorized_date As String
        Private _eft_applied_date As String
        Private _eft_authorized_date As String
        Private _denied_date As String
        Private _wf_carr_name As String
        Private _wf_carr_code As String
        Private _wf_carr_id As String
        Private _ErrMsg As String

        Public Property hc_payer_cred_info_id As String
            Get
                Return _hc_payer_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._hc_payer_cred_info_id <> value Then
                    Me._hc_payer_cred_info_id = value
                End If
            End Set
        End Property

        Public Property remittance_applied_date As String
            Get
                Return _remittance_applied_date
            End Get
            Set(ByVal value As String)
                If Me._remittance_applied_date <> value Then
                    Me._remittance_applied_date = value
                End If
            End Set
        End Property

        Public Property remittance_authorized_date As String
            Get
                Return _remittance_authorized_date
            End Get
            Set(ByVal value As String)
                If Me._remittance_authorized_date <> value Then
                    Me._remittance_authorized_date = value
                End If
            End Set
        End Property

        Public Property claims_applied_date As String
            Get
                Return _claims_applied_date
            End Get
            Set(ByVal value As String)
                If Me._claims_applied_date <> value Then
                    Me._claims_applied_date = value
                End If
            End Set
        End Property

        Public Property claims_authorized_date As String
            Get
                Return _claims_authorized_date
            End Get
            Set(ByVal value As String)
                If Me._claims_authorized_date <> value Then
                    Me._claims_authorized_date = value
                End If
            End Set
        End Property

        Public Property eft_applied_date As String
            Get
                Return _eft_applied_date
            End Get
            Set(ByVal value As String)
                If Me._eft_applied_date <> value Then
                    Me._eft_applied_date = value
                End If
            End Set
        End Property

        Public Property eft_authorized_date As String
            Get
                Return _eft_authorized_date
            End Get
            Set(ByVal value As String)
                If Me._eft_authorized_date <> value Then
                    Me._eft_authorized_date = value
                End If
            End Set
        End Property

        Public Property denied_date As String
            Get
                Return _denied_date
            End Get
            Set(ByVal value As String)
                If Me._denied_date <> value Then
                    Me._denied_date = value
                End If
            End Set
        End Property

        Public Property wf_carr_name As String
            Get
                Return _wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
                End If
            End Set
        End Property

        Public Property wf_carr_code As String
            Get
                Return _wf_carr_code
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_code <> value Then
                    Me._wf_carr_code = value
                End If
            End Set
        End Property

        Public Property wf_carr_id As String
            Get
                Return _wf_carr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_id <> value Then
                    Me._wf_carr_id = value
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

    <WebMethod(EnableSession:=True)> _
    Public Function SavePayerInfo(ByVal Mode As String, ByVal payerCredInfoId As String, ByVal Hc_Cred_Info_Id As String, ByVal wf_carr_id As String,
                                                ByVal RemmAppdate As String, ByVal RemAuthDate As String, ByVal ClaimsAppliedDate As String, ByVal ClaimsAuthDate As String,
                                                ByVal EFTApplDate As String, ByVal EFTAuthDate As String, ByVal DeniedDate As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg, l_PayerInfo As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                        " l_err_point	NUMBER := 0 ;" &
                    " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " &
                        " l_err_point := 1 ; " &
                        " INSERT INTO " &
                                        " hc_payer_cred_info ( " &
                                        "   remittance_applied_date " &
                                        " , remittance_authorized_date " &
                                        " , claims_applied_date " &
                                        " , claims_authorized_date " &
                                        " , eft_applied_date " &
                                        " , eft_authorized_date " &
                                        " , denied_date " &
                                        " , hc_cred_info_id " &
                                        " , wf_carr_id " &
                                    " ) " &
                        " VALUES(  " &
                                            " :P_REMITTANCE_APPLIED_DATE " &
                                            " , :P_REMITTANCE_AUTHORIZED_DATE " &
                                            " , :P_CLAIMS_APPLIED_DATE " &
                                            " , :P_CLAIMS_AUTHORIZED_DATE " &
                                            " , :P_EFT_APPLIED_DATE " &
                                            " , :P_EFT_AUTHORIZED_DATE " &
                                            " , :P_DENIED_DATE " &
                                            " , :P_HC_CRED_INFO_ID " &
                                            " , :P_WF_CARR_ID " &
                                    " ) " &
                        " RETURNING " &
                            " hc_payer_cred_info_id " &
                        " INTO " &
                            " :P_HC_PAYER_CRED_INFO_ID ; " &
                " ELSIF :P_MODE = 'UPDATE' THEN " &
                    " l_err_point := 2 ; " &
                    " UPDATE " &
                        " hc_payer_cred_info " &
                    " SET " &
                            " remittance_applied_date         = :P_REMITTANCE_APPLIED_DATE " &
                            " , remittance_authorized_date    = :P_REMITTANCE_AUTHORIZED_DATE " &
                            " , claims_applied_date           = :P_CLAIMS_APPLIED_DATE " &
                            " , claims_authorized_date        = :P_CLAIMS_AUTHORIZED_DATE " &
                            " , eft_applied_date              = :P_EFT_APPLIED_DATE " &
                            " , eft_authorized_date           = :P_EFT_AUTHORIZED_DATE " &
                            " , denied_date                   = :P_DENIED_DATE " &
                    " WHERE " &
                            " hc_payer_cred_info_id = :P_HC_PAYER_CRED_INFO_ID ; " &
            " ELSIF :P_MODE = 'DELETE' THEN " &
            " l_err_point := 3 ; " &
                            " DELETE FROM hc_payer_cred_info WHERE hc_payer_cred_info_id = :P_HC_PAYER_CRED_INFO_ID ; " &
            " END IF ; " &
            " :P_MESSAGE := 'SUCCESS' ; " &
            " Exception " &
                " WHEN OTHERS THEN " &
                    " :P_MESSAGE := 'ERROR' || l_err_point || ' IN MANAGE HC_PAYER_CRED_INFO - ' || SQLERRM ; " &
                    " ROLLBACK ; " &
            " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            l_PayerInfo = New OracleParameter("P_HC_PAYER_CRED_INFO_ID", OracleType.Number, 10)
            l_PayerInfo.Direction = ParameterDirection.InputOutput
            If payerCredInfoId = "" Then
                l_PayerInfo.Value = DBNull.Value
            Else
                l_PayerInfo.Value = payerCredInfoId
            End If
            cmd.Parameters.Add(l_PayerInfo)
            cmd.Parameters.Add("P_HC_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(Hc_Cred_Info_Id <> "", Hc_Cred_Info_Id, DBNull.Value)
            cmd.Parameters.Add("P_WF_CARR_ID", OracleType.Number, 10).Value = IIf(wf_carr_id <> "", wf_carr_id, DBNull.Value)
            cmd.Parameters.Add("P_REMITTANCE_APPLIED_DATE", OracleType.DateTime).Value = IIf(RemmAppdate <> "", RemmAppdate, DBNull.Value)
            cmd.Parameters.Add("P_REMITTANCE_AUTHORIZED_DATE", OracleType.DateTime).Value = IIf(RemAuthDate <> "", RemAuthDate, DBNull.Value)
            cmd.Parameters.Add("P_CLAIMS_APPLIED_DATE", OracleType.DateTime).Value = IIf(ClaimsAppliedDate <> "", ClaimsAppliedDate, DBNull.Value)
            cmd.Parameters.Add("P_CLAIMS_AUTHORIZED_DATE", OracleType.DateTime).Value = IIf(ClaimsAuthDate <> "", ClaimsAuthDate, DBNull.Value)
            cmd.Parameters.Add("P_EFT_APPLIED_DATE", OracleType.DateTime).Value = IIf(EFTApplDate <> "", EFTApplDate, DBNull.Value)
            cmd.Parameters.Add("P_EFT_AUTHORIZED_DATE", OracleType.DateTime).Value = IIf(EFTAuthDate <> "", EFTAuthDate, DBNull.Value)
            cmd.Parameters.Add("P_DENIED_DATE", OracleType.DateTime).Value = IIf(DeniedDate <> "", DeniedDate, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = Mode
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)  ' kksri modified on 3/25/2020
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrorMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrorMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_PayerInfo.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    '' Provider

    <WebMethod(EnableSession:=True)>
    Public Function GetProvider(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim l_constr As New ConnString
        Dim combodata As New RadComboBoxData()

        If HttpContext.Current.Session("username") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray
            Return combodata
        End If

        query = " SELECT DISTINCT " &
                    " pmr.pm_res_id " &
                    " , pmr.first_name " &
                    " , pmr.name   " &
                    " , pmr.middle_initial " &
                    " , pmr.title " &
                    " , pmr.specialty " &
                    " , pmr.npi " &
                    " , TRIM(pmr.first_name  || NVL2(pmr.middle_initial, ' ' || pmr.middle_initial, '') || ' ' || pmr.name)         pm_res_name   " &
                " FROM   " &
                    " pm_resources                         pmr " &
                    " JOIN pm_prov_facility_lookup         ppfl    ON ( ppfl.pm_res_id = pmr.pm_res_id ) " &
                    " JOIN health_centers                  hc      ON ( hc.hc_id = ppfl.hc_id ) " &
                    " JOIN hc_cred_info                    hci     ON ( hci.hc_id = hc.hc_id ) " &
                " WHERE   " &
                    " pmr.grp_id = " & context("grp_id").ToString &
                    " AND hci.hc_cred_info_id = " & context("hc_cred_info_id").ToString &
                    " AND pmr.resource_type = 'P'   " &
                    " AND pmr.display_flag  = 'Y' " &
                    " AND NOT EXISTS(SELECT 1 FROM prov_cred_info pci WHERE pci.pm_res_id = pmr.pm_res_id AND pci.hc_cred_info_id = " & context("hc_cred_info_id").ToString & " ) " &
                " ORDER BY   " &
                    " pmr.name  " &
                    " , pmr.first_name  "

        Dim con As New OracleConnection
        con.ConnectionString = l_constr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim da As New OracleDataAdapter(cmd)
        Dim dt As New DataTable

        Try
            con.Open()
            da.Fill(dt)
            For Each dr As DataRow In dt.Rows
                itemData = New RadComboBoxItemData
                itemData.Value = dr("pm_res_id").ToString
                itemData.Text = dr("pm_res_name").ToString
                itemData.Attributes("first_name") = dr("first_name").ToString
                itemData.Attributes("title") = dr("title").ToString
                itemData.Attributes("specialty") = dr("specialty").ToString
                itemData.Attributes("npi") = dr("npi").ToString
                itemData.Attributes("name") = dr("name").ToString
                result.Add(itemData)
            Next
            combodata.Items = result.ToArray
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            combodata.Items = result.ToArray()
        Finally
            dt.Dispose()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return combodata
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetProviderInfo(ByVal pm_res_id As String, ByVal hc_id As String) As String
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim dr As OracleDataReader
        Dim result As String = "SUCCESS|"

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
        End If

        Try
            con.Open()
            query = " SELECT " &
                        " pci.prov_cred_info_id " &
                        " , NVL(pci.last_name,pmr.name)                     last_name " &
                        " , NVL(pci.first_name,pmr.first_name)              first_name " &
                        " , NVL(pci.title,pmr.title)                        title " &
                        " , NVL2(pci.pm_res_id, pci.specialty, pmr.specialty)               specialty " &
                        " , NVL2(pci.pm_res_id, pci.npi, pmr.npi)                            npi " &
                        " , pci.caqh_id " &
                        " , pci.caqh_username " &
                        " , pci.caqh_password " &
                        " , TO_CHAR(pci.caqh_reattestation_date,'MM-dd-yyyy')   caqh_reattestation_date " &
                        " , TO_CHAR(pci.next_reattestation_date,'MM-dd-yyyy')   next_reattestation_date" &
                        " , pci.status " &
                        " , TO_CHAR(pci.added_date,'MM-dd-yyyy')                added_date" &
                        " , TO_CHAR(pci.term_date,'MM-dd-yyyy')                 term_date " &
                        " , pci.notes " &
                        " , TO_CHAR(pci.cred_start_date,'MM-dd-yyyy')           cred_start_date" &
                        " , pci.taxonomy " &
                        " , pci.bcbs_tx_ind_prov_id " &
                        " , pmr.pm_res_id " &
                        " , g.name        " &
                        " , g.grp_num     " &
                        " , hci.hc_cred_info_id     " &
                        " , hc.hc_name     " &
                        " , NVL2(pci.pm_res_id,hci.dba_name,  hc.hc_name)   dba_name     " &
                        " , pci.med_licence_number                                  med_licence_number " &
                        " , TO_CHAR(pci.med_licence_exp_dt , 'MM-dd-yyyy' )         med_licence_exp_dt " &
                        " , pci.dea_number                                          dea_number" &
                        " , TO_CHAR(pci.dea_exp_dt , 'MM-dd-yyyy' )                 dea_exp_dt" &
                        " , pci.csr_licence_number                                  csr_licence_number  " &
                        " , TO_CHAR(pci.csr_licence_exp_dt , 'MM-dd-yyyy' )          csr_licence_exp_dt" &
                        " , pmr.display_flag " &
                    " FROM " &
                        " pm_resources                      pmr " &
                        " JOIN groups 		                g    ON ( g.grp_id = pmr.grp_id ) " &
                        " JOIN health_centers 		        hc   ON ( g.grp_id = hc.grp_id ) " &
                        " LEFT JOIN hc_cred_info 		    hci  ON ( hc.hc_id = hci.hc_id ) " &
                        " LEFT JOIN PROV_CRED_INFO          pci  ON ( hci.hc_cred_info_id = pci.hc_cred_info_id AND pci.pm_res_id = pmr.pm_res_id ) " &
                    " WHERE " &
                         " pmr.pm_res_id = " & pm_res_id &
                         " AND hc.hc_id = " & hc_id

            cmd = New OracleCommand(query, con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result = result + dr("prov_cred_info_id").ToString +
                            "|" + dr("last_name").ToString +
                            "|" + dr("first_name").ToString +
                            "|" + dr("title").ToString +
                            "|" + dr("npi").ToString +
                            "|" + dr("specialty").ToString +
                            "|" + dr("caqh_id").ToString +
                            "|" + dr("caqh_username").ToString +
                            "|" + dr("caqh_password").ToString +
                            "|" + dr("caqh_reattestation_date").ToString +
                            "|" + dr("next_reattestation_date").ToString +
                            "|" + dr("status").ToString +
                            "|" + dr("added_date").ToString +
                            "|" + dr("term_date").ToString +
                            "|" + dr("notes").ToString +
                            "|" + dr("cred_start_date").ToString +
                            "|" + dr("taxonomy").ToString +
                            "|" + dr("bcbs_tx_ind_prov_id").ToString +
                            "|" + dr("pm_res_id").ToString +
                            "|" + dr("name").ToString +
                            "|" + dr("hc_cred_info_id").ToString +
                            "|" + dr("hc_name").ToString +
                            "|" + dr("dba_name").ToString +
                            "|" + dr("med_licence_number").ToString +
                            "|" + dr("med_licence_exp_dt").ToString +
                            "|" + dr("dea_number").ToString +
                            "|" + dr("dea_exp_dt").ToString +
                            "|" + dr("csr_licence_number").ToString +
                            "|" + dr("csr_licence_exp_dt").ToString +
                            "|" + dr("display_flag").ToString
                dr.Close()
            End If
            dr.Dispose()
        Catch ex As Exception
            result = "ERROR|" + ex.Message.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function SaveProviderInfo(ByVal mode As String, ByVal prov_cred_info_id As String, ByVal pm_res_id As String, ByVal last_name As String,
                                            ByVal first_name As String, ByVal title As String, ByVal npi As String, ByVal specialty As String, ByVal taxonomy As String,
                                            ByVal cred_start_date As String, ByVal added_date As String, ByVal term_date As String, ByVal caqh_id As String,
                                            ByVal caqh_username As String, ByVal caqh_password As String, ByVal status As String, ByVal caqh_reattestation_date As String,
                                            ByVal next_reattestation_date As String, ByVal notes As String, ByVal rtbProvTxnGrpRecord As String,
                                            ByVal hc_Cred_Info_Id As String, ByVal med_licence_number As String, ByVal med_licence_exp_dt As String, ByVal dea_number As String,
                                            ByVal dea_exp_dt As String, ByVal csr_licence_number As String, ByVal csr_licence_exp_dt As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg, l_ProviderInfo As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                    " l_err_point	NUMBER := 0 ; " &
                      "       l_err_code  NUMBER ;    " &
                " BEGIN " &
                    " IF :P_MODE = 'INSERT' THEN " &
                        " l_err_point := 1 ; " &
                        " INSERT INTO " &
                            " prov_cred_info( " &
                                " last_name " &
                                " , first_name " &
                                " , title " &
                                " , specialty " &
                                " , npi " &
                                " , caqh_id " &
                                " , caqh_username " &
                                " , caqh_password " &
                                " , caqh_reattestation_date " &
                                " , next_reattestation_date " &
                                " , status " &
                                " , added_date " &
                                " , term_date " &
                                " , notes " &
                                " , pm_res_id " &
                                " , cred_start_date " &
                                " , taxonomy " &
                                " , bcbs_tx_ind_prov_id " &
                                " , hc_cred_info_id " &
                                " , med_licence_number  " &
                                " , med_licence_exp_dt  " &
                                " , dea_number          " &
                                " , dea_exp_dt          " &
                                " , csr_licence_number  " &
                                " , csr_licence_exp_dt  " &
                        " ) " &
                        " VALUES( " &
                            " :P_LAST_NAME " &
                            " , :P_FIRST_NAME " &
                            " , :P_TITLE " &
                            " , :P_SPECIALTY " &
                            " , :P_NPI " &
                            " , :P_CAQH_ID " &
                            " , :P_CAQH_USERNAME " &
                            " , :P_CAQH_PASSWORD " &
                            " , :P_CAQH_REATTESTATION_DATE " &
                            " , :P_NEXT_REATTESTATION_DATE " &
                            " , :P_STATUS " &
                            " , :P_ADDED_DATE " &
                            " , :P_TERM_DATE " &
                            " , :P_NOTES " &
                            " , :P_PM_RES_ID " &
                            " , :P_CRED_START_DATE " &
                            " , :P_TAXONOMY " &
                            " , :P_BCBS_TX_IND_PROV_ID " &
                            " , :P_HC_CRED_INFO_ID " &
                            " , :P_MED_LICENCE_NUMBER " &
                            " , :P_MED_LICENCE_EXP_DT " &
                            " , :P_DEA_NUMBER " &
                            " , :P_DEA_EXP_DT " &
                            " , :P_CSR_LICENCE_NUMBER " &
                            " , :P_CSR_LICENCE_EXP_DT " &
                            " )  " &
                        " RETURNING " &
                            " prov_cred_info_id " &
                        " INTO " &
                            " :P_PROV_CRED_INFO_ID ; " &
                    " ELSIF :P_MODE = 'UPDATE' THEN " &
                        " l_err_point := 2 ; " &
                        " UPDATE " &
                            " prov_cred_info " &
                        " SET " &
                            " last_name                   	    = :P_LAST_NAME " &
                            " , first_name             	 	    = :P_FIRST_NAME " &
                            " , title                        	= :P_TITLE " &
                            " , specialty                		= :P_SPECIALTY " &
                            " , npi                         	= :P_NPI " &
                            " , caqh_id                      	= :P_CAQH_ID " &
                            " , caqh_username                	= :P_CAQH_USERNAME " &
                            " , caqh_password                	= :P_CAQH_PASSWORD " &
                            " , caqh_reattestation_date      	= :P_CAQH_REATTESTATION_DATE " &
                            " , next_reattestation_date      	= :P_NEXT_REATTESTATION_DATE " &
                            " , status                     		= :P_STATUS " &
                            " , added_date                   	= :P_ADDED_DATE " &
                            " , term_date                    	= :P_TERM_DATE " &
                            " , notes		                    = :P_NOTES " &
                            " , cred_start_date	      	        = :P_CRED_START_DATE " &
                            " , taxonomy			            = :P_TAXONOMY " &
                            " , bcbs_tx_ind_prov_id             =  :P_BCBS_TX_IND_PROV_ID" &
                            " , med_licence_number              = :P_MED_LICENCE_NUMBER " &
                            " , med_licence_exp_dt              = :P_MED_LICENCE_EXP_DT " &
                            " , dea_number                      = :P_DEA_NUMBER " &
                            " , dea_exp_dt                      = :P_DEA_EXP_DT " &
                            " , csr_licence_number              = :P_CSR_LICENCE_NUMBER  " &
                            " , csr_licence_exp_dt              = :P_CSR_LICENCE_EXP_DT " &
                        " WHERE " &
                            " prov_cred_info_id = :P_PROV_CRED_INFO_ID ; " &
                    " ELSIF :P_MODE = 'DELETE' THEN " &
                        " l_err_point := 3 ; " &
                        " DELETE FROM prov_cred_info WHERE prov_cred_info_id = :P_PROV_CRED_INFO_ID ; " &
                    " END IF ; " &
                    " :P_MESSAGE := 'SUCCESS' ; " &
                " EXCEPTION " &
                    " WHEN OTHERS THEN " &
                    "           l_err_code := SQLCODE ; " &
                    "           IF l_err_code = -2292 THEN " &
                    "               :P_MESSAGE := 'Provider cannot be deleted since it is used.';  " &
                    "           END IF;  " &
                        " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE PROV_CRED_INFO - ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text


            l_ProviderInfo = New OracleParameter("P_PROV_CRED_INFO_ID", OracleType.Number, 10)
            l_ProviderInfo.Direction = ParameterDirection.InputOutput
            If prov_cred_info_id = "" Then
                l_ProviderInfo.Value = DBNull.Value
            Else
                l_ProviderInfo.Value = prov_cred_info_id
            End If

            cmd.Parameters.Add(l_ProviderInfo)
            cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = IIf(last_name <> "", last_name, DBNull.Value)
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = IIf(first_name <> "", first_name, DBNull.Value)
            cmd.Parameters.Add("P_TITLE", OracleType.VarChar, 10).Value = IIf(title <> "", title, DBNull.Value)
            cmd.Parameters.Add("P_SPECIALTY", OracleType.VarChar, 100).Value = IIf(specialty <> "", specialty, DBNull.Value)
            cmd.Parameters.Add("P_NPI", OracleType.VarChar, 10).Value = IIf(npi <> "", npi, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_ID", OracleType.VarChar, 40).Value = IIf(caqh_id <> "", caqh_id, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_USERNAME", OracleType.VarChar, 40).Value = IIf(caqh_username <> "", caqh_username, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_PASSWORD", OracleType.VarChar, 40).Value = IIf(caqh_password <> "", caqh_password, DBNull.Value)
            cmd.Parameters.Add("P_CAQH_REATTESTATION_DATE", OracleType.DateTime).Value = IIf(caqh_reattestation_date <> "", caqh_reattestation_date, DBNull.Value)
            cmd.Parameters.Add("P_NEXT_REATTESTATION_DATE", OracleType.DateTime).Value = IIf(next_reattestation_date <> "", next_reattestation_date, DBNull.Value)
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 40).Value = IIf(status <> "", status, DBNull.Value)
            cmd.Parameters.Add("P_ADDED_DATE", OracleType.DateTime).Value = IIf(added_date <> "", added_date, DBNull.Value)
            cmd.Parameters.Add("P_TERM_DATE", OracleType.DateTime).Value = IIf(term_date <> "", term_date, DBNull.Value)
            cmd.Parameters.Add("P_NOTES", OracleType.VarChar, 4000).Value = IIf(notes <> "", notes, DBNull.Value)
            cmd.Parameters.Add("P_CRED_START_DATE", OracleType.DateTime).Value = IIf(cred_start_date <> "", cred_start_date, DBNull.Value)
            cmd.Parameters.Add("P_TAXONOMY", OracleType.VarChar, 40).Value = IIf(taxonomy <> "", taxonomy, DBNull.Value)
            cmd.Parameters.Add("P_BCBS_TX_IND_PROV_ID", OracleType.VarChar, 20).Value = IIf(rtbProvTxnGrpRecord <> "", rtbProvTxnGrpRecord, DBNull.Value)
            cmd.Parameters.Add("P_PM_RES_ID", OracleType.Number, 10).Value = IIf(pm_res_id <> "", pm_res_id, DBNull.Value)
            cmd.Parameters.Add("P_HC_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(hc_Cred_Info_Id <> "", hc_Cred_Info_Id, DBNull.Value)
            cmd.Parameters.Add("P_MED_LICENCE_NUMBER", OracleType.VarChar, 25).Value = IIf(med_licence_number <> "", med_licence_number, DBNull.Value)
            cmd.Parameters.Add("P_MED_LICENCE_EXP_DT", OracleType.DateTime).Value = IIf(med_licence_exp_dt <> "", med_licence_exp_dt, DBNull.Value)
            cmd.Parameters.Add("P_DEA_NUMBER", OracleType.VarChar, 25).Value = IIf(dea_number <> "", dea_number, DBNull.Value)
            cmd.Parameters.Add("P_DEA_EXP_DT", OracleType.DateTime).Value = IIf(dea_exp_dt <> "", dea_exp_dt, DBNull.Value)
            cmd.Parameters.Add("P_CSR_LICENCE_NUMBER", OracleType.VarChar, 25).Value = IIf(csr_licence_number <> "", csr_licence_number, DBNull.Value)
            cmd.Parameters.Add("P_CSR_LICENCE_EXP_DT", OracleType.DateTime).Value = IIf(csr_licence_exp_dt <> "", csr_licence_exp_dt, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)        ' kksri modified on 3/25/2020
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + l_ProviderInfo.Value.ToString
                End If
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    'Network
    <WebMethod(EnableSession:=True)> _
    Public Function GetNetworkCarrier(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String
        Dim con As New OracleConnection
        Dim l_connStr As New ConnString
        Dim l_where As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("prov_ath_context").ToString = "PROVIDER" Then
            l_where = "AND pcci.prov_cred_info_id = " & context("pm_res_cred_info_id").ToString
        Else
            l_where = "AND pcci.ath_tra_cred_info_id = " & context("ath_tra_cred_info_id").ToString
        End If

        query = " SELECT " & _
                    " wfc.wf_carr_id " & _
                    " , wfc.wf_carr_code " & _
                    " , wfc.wf_carr_name " & _
                " FROM " & _
                    " wf_carriers wfc" & _
                " WHERE " & _
                    " NOT EXISTS ( " & _
                    " SELECT 1 " & _
                    " FROM    prov_carr_cred_info pcci " & _
                    " WHERE   pcci.wf_carr_id = wfc.wf_carr_id " & _
                               l_where & _
                    " ) " & _
                " ORDER BY " & _
                    " wfc.wf_carr_code "

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand(query, con)
        Dim daGroup As New OracleDataAdapter(cmd)
        Dim dtGroup As New DataTable()

        Try
            con.Open()
            daGroup.Fill(dtGroup)
            For Each dtRow As DataRow In dtGroup.Rows
                itemData = New RadComboBoxItemData()
                itemData.Text = dtRow("wf_carr_code").ToString()
                itemData.Value = dtRow("wf_carr_id").ToString()
                itemData.Attributes("wf_carr_name") = dtRow("wf_carr_name").ToString()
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
            dtGroup.Dispose()
            daGroup.Dispose()
            con.Close()
            cmd.Dispose()
        End Try
        Return comboData
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetNetwork(ByVal pm_res_cred_info_id As String, ByVal ath_tra_cred_info_id As String) As System.Collections.Generic.IList(Of GetNetworkClass)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_GetNetwork As New GetNetworkClass
        Dim GetNetworkList As New System.Collections.Generic.List(Of GetNetworkClass)
        Dim l_Where As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetNetwork = New GetNetworkClass
            l_GetNetwork.ErrMsg = "Session Expired"
            GetNetworkList.Add(l_GetNetwork)
            Return GetNetworkList
        End If

        If pm_res_cred_info_id <> "" Then
            l_Where = " pcci.prov_cred_info_id = " & pm_res_cred_info_id
        Else
            l_Where = " pcci.ath_tra_cred_info_id = " & ath_tra_cred_info_id
        End If

        Try
            query = " SELECT " & _
                             "   pcci.prov_carr_cred_info_id " & _
                             " , TO_CHAR(pcci.effective_date,'MM-dd-yyyy') effective_date " & _
                             " , TO_CHAR(pcci.term_date,'MM-dd-yyyy') term_date " & _
                             " , pcci.network_status " & _
                             " , wfc.wf_carr_name " & _
                             " , wfc.wf_carr_code " & _
                             " , wfc.wf_carr_id " & _
                            "  , wf_pkg.get_wf_cred_not_cnt(pcci.prov_cred_info_id, pcci.prov_carr_cred_info_id, NULL, NULL)                               prov_notes_cnt " &
                            "  , wf_pkg.get_wf_cred_not_cnt(NULL, pcci.prov_carr_cred_info_id, NULL, pcci.ath_tra_cred_info_id)                           ath_notes_cnt " &
                    " FROM " & _
                            " prov_carr_cred_info    pcci " & _
                            " JOIN wf_carriers wfc ON (wfc.wf_carr_id = pcci.wf_carr_id) " & _
                    " WHERE " & _
                            l_Where & _
                    " ORDER BY " & _
                            " wfc.wf_carr_name  "

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetNetwork = New GetNetworkClass
                l_GetNetwork.prov_carr_cred_info_id = dr("prov_carr_cred_info_id").ToString
                l_GetNetwork.effective_date = dr("effective_date").ToString
                l_GetNetwork.term_date = dr("term_date").ToString
                l_GetNetwork.network_status = dr("network_status").ToString
                l_GetNetwork.wf_carr_name = dr("wf_carr_name").ToString
                l_GetNetwork.wf_carr_code = dr("wf_carr_code").ToString
                l_GetNetwork.wf_carr_id = dr("wf_carr_id").ToString
                l_GetNetwork.prov_notes_cnt = dr("prov_notes_cnt").ToString
                l_GetNetwork.ath_notes_cnt = dr("ath_notes_cnt").ToString
                l_GetNetwork.ErrMsg = "SUCCESS"
                GetNetworkList.Add(l_GetNetwork)
            Next
        Catch ex As Exception
            l_GetNetwork = New GetNetworkClass
            l_GetNetwork.ErrMsg = ex.Message.Replace("""", "'")
            GetNetworkList.Add(l_GetNetwork)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetNetworkList
    End Function

    Public Class GetNetworkClass
        Private _prov_carr_cred_info_id As String
        Private _effective_date As String
        Private _term_date As String
        Private _network_status As String
        Private _wf_carr_name As String
        Private _wf_carr_code As String
        Private _wf_carr_id As String
        Private _prov_notes_cnt As String
        Private _ath_notes_cnt As String
        Private _ErrMsg As String

        Public Property prov_carr_cred_info_id As String
            Get
                Return _prov_carr_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._prov_carr_cred_info_id <> value Then
                    Me._prov_carr_cred_info_id = value
                End If
            End Set
        End Property

        Public Property effective_date As String
            Get
                Return _effective_date
            End Get
            Set(ByVal value As String)
                If Me._effective_date <> value Then
                    Me._effective_date = value
                End If
            End Set
        End Property

        Public Property term_date As String
            Get
                Return _term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property network_status As String
            Get
                Return _network_status
            End Get
            Set(ByVal value As String)
                If Me._network_status <> value Then
                    Me._network_status = value
                End If
            End Set
        End Property

        Public Property wf_carr_name As String
            Get
                Return _wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
                End If
            End Set
        End Property

        Public Property wf_carr_code As String
            Get
                Return _wf_carr_code
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_code <> value Then
                    Me._wf_carr_code = value
                End If
            End Set
        End Property

        Public Property wf_carr_id As String
            Get
                Return _wf_carr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_id <> value Then
                    Me._wf_carr_id = value
                End If
            End Set
        End Property

        Public Property prov_notes_cnt() As String
            Get
                Return Me._prov_notes_cnt
            End Get
            Set(ByVal value As String)
                If Me._prov_notes_cnt <> value Then
                    Me._prov_notes_cnt = value
                End If
            End Set
        End Property

        Public Property ath_notes_cnt() As String
            Get
                Return Me._ath_notes_cnt
            End Get
            Set(ByVal value As String)
                If Me._ath_notes_cnt <> value Then
                    Me._ath_notes_cnt = value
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

    <WebMethod(EnableSession:=True)> _
    Public Function SaveNetworkInfo(ByVal Mode As String, ByVal networkCredId As String, ByVal pm_res_cred_info_id As String, ByVal wf_carr_id As String,
                                                ByVal network_status As String, ByVal effDate As String, ByVal termdate As String, ByVal ath_tra_cred_info_id As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg, l_NetworkInfo As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                       " l_err_point	NUMBER := 0 ; " &
                   " BEGIN " &
                        " IF :P_MODE = 'INSERT' THEN " &
                         " l_err_point := 1 ; " &
                           " INSERT INTO " &
                           " prov_carr_cred_info( " &
                            " network_status " &
                            " , effective_date " &
                            " , term_date " &
                            " , prov_cred_info_id " &
                            " , wf_carr_id " &
                            " , ath_tra_cred_info_id " &
                           " ) " &
                           " VALUES(  " &
                                " :P_NETWORK_STATUS " &
                            " , :P_EFFECTIVE_DATE " &
                            " , :P_TERM_DATE " &
                            " , :P_PROV_CRED_INFO_ID " &
                            " , :P_WF_CARR_ID  " &
                            " , :P_ATH_TRA_CRED_INFO_ID " &
                           " ) " &
                           " RETURNING " &
                              "  prov_carr_cred_info_id " &
                           " INTO " &
                               " :P_PROV_CARR_CRED_INFO_ID ;  " &
                        " ELSIF :P_MODE = 'UPDATE' THEN " &
                            " l_err_point := 2 ; " &
                                 " UPDATE " &
                                       " prov_carr_cred_info " &
                                   " SET  " &
                                      "  network_status      = :P_NETWORK_STATUS " &
                                       " , effective_date    = :P_EFFECTIVE_DATE " &
                                       " , term_date         = :P_TERM_DATE " &
                         " WHERE " &
                                 " prov_carr_cred_info_id = :P_PROV_CARR_CRED_INFO_ID ; " &
                        " ELSIF :P_MODE = 'DELETE' THEN " &
                             " l_err_point := 3 ; " &
                                   " DELETE FROM prov_carr_cred_info WHERE prov_carr_cred_info_id = :P_PROV_CARR_CRED_INFO_ID ; " &
                           " END IF ; " &
                           " :P_MESSAGE := 'SUCCESS' ; " &
                       " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                           " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE PROV_CARR_CRED_INFO - ' || SQLERRM ; " &
                           " ROLLBACK ; " &
                       " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            l_NetworkInfo = New OracleParameter("P_PROV_CARR_CRED_INFO_ID", OracleType.Number, 10)
            l_NetworkInfo.Direction = ParameterDirection.InputOutput
            If networkCredId = "" Then
                l_NetworkInfo.Value = DBNull.Value
            Else
                l_NetworkInfo.Value = networkCredId
            End If
            cmd.Parameters.Add(l_NetworkInfo)
            cmd.Parameters.Add("P_PROV_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(pm_res_cred_info_id <> "", pm_res_cred_info_id, DBNull.Value)
            cmd.Parameters.Add("P_WF_CARR_ID", OracleType.Number, 10).Value = IIf(wf_carr_id <> "", wf_carr_id, DBNull.Value)
            cmd.Parameters.Add("P_NETWORK_STATUS", OracleType.VarChar, 40).Value = IIf(network_status <> "", network_status, DBNull.Value)
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(effDate <> "", effDate, DBNull.Value)
            cmd.Parameters.Add("P_TERM_DATE", OracleType.DateTime).Value = IIf(termdate <> "", termdate, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = Mode
            cmd.Parameters.Add("P_ATH_TRA_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(ath_tra_cred_info_id <> "", ath_tra_cred_info_id, DBNull.Value)
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)       ' kksri modified on 3/25/2020
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020


            If ErrorMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrorMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_NetworkInfo.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetCredNotes(ByVal Context As String, ByVal ContextId As String, ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of GetCredNotesClass)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_GetCredNotes As New GetCredNotesClass
        Dim GetCredNotesList As New System.Collections.Generic.List(Of GetCredNotesClass)
        Dim l_Where As String = ""
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetCredNotes = New GetCredNotesClass
            l_GetCredNotes.ErrMsg = "Session Expired"
            GetCredNotesList.Add(l_GetCredNotes)
            Return GetCredNotesList
        End If
        If Context = "GROUP" Then
            l_Where = "g.grp_id = " & ContextId + " AND ( hc.display_flag= 'Y' OR hc.athletic_billing_center_flag = 'Y') "
            sortExpression = " ORDER BY " + If(sortExpression = String.Empty, " facility, provider, trainer, note_date DESC ", sortExpression)
        Else
            l_Where = " pcci.prov_carr_cred_info_id = " & ContextId
            sortExpression = " ORDER BY " + If(sortExpression = String.Empty, " note_date DESC, wf_cred_note_id DESC , wf_cred_note ", sortExpression)
        End If

        For Each expression As GridFilterExpression In filterExpressionList

            If expression.ColumnUniqueName = "creation_date" Or expression.ColumnUniqueName = "note_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression
                Else
                    l_filterExpression = " AND " + filterExp
                End If
            End If
        Next

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        Try
            query = " SELECT * FROM ( " &
                    " SELECT " &
                            " q.* " &
                            " , ROW_NUMBER() OVER ( " & sortExpression & " )    rnum " &
                            " , MAX(ROWNUM) OVER(PARTITION BY 1)                rows_count " &
                    " FROM " &
                            " ( " &
                                    " WITH provider_networks AS " &
                                    " ( " &
                                            " SELECT " &
                                                        " g.grp_num " &
                                                        " , hci.dba_name                                           facility " &
                                                        " , pci.first_name || ' ' || pci.last_name || ' ' || pci.title     provider " &
                                                        " , NULL                                                   trainer " &
                                                        " , wc.wf_carr_name " &
                                                        " , hc.hc_id " &
                                                        " , pci.pm_res_id " &
                                                        " , pcci.wf_carr_id " &
                                                        " , pcci.prov_carr_cred_info_id " &
                                                        " , g.grp_id " &
                                                        " , NULL                                                   ath_trainer_id " &
                                                        " , NULL                                                   ath_tra_cred_info_id " &
                                                        " , ' Facility : ' || hc.hc_name || chr(10) || ' Provider : ' || pm_pkg.get_resource_name(pci.pm_res_id) || chr(10) " &
                                                        "   || ' Network : ' || wc.wf_carr_name || chr(10)                                        for_notes " &
                                            " FROM " &
                                                        " groups                        g " &
                                                        " JOIN health_centers           hc   ON  ( g.grp_id = hc.grp_id ) " &
                                                        " JOIN pm_prov_facility_lookup  ppfl ON  ( ppfl.hc_id = hc.hc_id ) " &
                                                        " JOIN hc_cred_info             hci  ON  ( hc.hc_id = hci.hc_id )  " &
                                                        " JOIN prov_cred_info           pci  ON  ( hci.hc_cred_info_id = pci.hc_cred_info_id AND ppfl.pm_res_id = pci.pm_res_id )  " &
                                                        " JOIN prov_carr_cred_info      pcci ON  ( pci.prov_cred_info_id = pcci.prov_cred_info_id )  " &
                                                        " JOIN wf_carriers              wc   ON  ( pcci.wf_carr_id = wc.wf_carr_id )  " &
                                            " WHERE " &
                                                        l_Where &
                                            " UNION ALL " &
                                            " SELECT " &
                                                        " g.grp_num " &
                                                        " , hci.dba_name                                        facility " &
                                                        " , NULL                                                provider " &
                                                        " , atci.first_name || ' ' || atci.last_name || ' ' || atci.title trainer " &
                                                        " , wc.wf_carr_name " &
                                                        " , hc.hc_id " &
                                                        " , NULL                                                   pm_res_id " &
                                                        " , wc.wf_carr_id " &
                                                        " , pcci.prov_carr_cred_info_id " &
                                                        " , g.grp_id " &
                                                        " , atci.ath_trainer_id " &
                                                        " , atci.ath_tra_cred_info_id " &
                                                        " , ' Facility : ' || hc.hc_name || chr(10) ||' Athletic Trainer : ' || at.first_name  || ' '  || at.last_name || chr(10) " &
                                                        "   || ' Network : ' || wc.wf_carr_name || chr(10)                                        for_notes " &
                                            " FROM " &
                                                        " groups                        g " &
                                                        " JOIN health_centers           hc      ON  ( g.grp_id = hc.grp_id ) " &
                                                        " JOIN hc_cred_info             hci     ON  ( hc.hc_id = hci.hc_id )  " &
                                                        " JOIN ath_trainer_cred_info    atci    ON  ( hci.hc_cred_info_id = atci.hc_cred_info_id )  " &
                                                        " JOIN athletic_trainers        at      ON  ( atci.ath_trainer_id = at.ath_trainer_id AND at.certified_trainer_flag = 'Y') " &
                                                        " JOIN prov_carr_cred_info      pcci    ON  ( atci.ath_tra_cred_info_id = pcci.ath_tra_cred_info_id )  " &
                                                        " JOIN wf_carriers              wc      ON  (  pcci.wf_carr_id = wc.wf_carr_id )  " &
                                            " WHERE " &
                                                        l_Where &
                                    " ) " &
                                    " SELECT " &
                                            " pn.grp_num " &
                                            " , pn.facility " &
                                            " , pn.provider " &
                                            " , pn.trainer " &
                                            " , pn.wf_carr_name " &
                                            " , wcn.wf_cred_note_date                               note_date " &
                                            " , wcn.created_by                                      note_entered_by " &
                                            " , wcn.wf_cred_note                                    wf_cred_note " &
                                            " , pn.grp_id " &
                                            " , pn.hc_id " &
                                            " , pn.pm_res_id " &
                                            " , pn.wf_carr_id " &
                                            " , wcn.wf_cred_note_id " &
                                            " , NULL                                                wf_task_txn_dtl_id          " &
                                            " , wcn.creation_date   creation_date " &
                                            " , REPLACE(pn.for_notes,  CHR(10),'</br>')             for_notes " &
                                            " , pn.prov_carr_cred_info_id " &
                                    " FROM " &
                                            " provider_networks         pn " &
                                            " JOIN wf_cred_notes        wcn     ON     ( pn.prov_carr_cred_info_id = wcn.prov_carr_cred_info_id )  " &
                                    " UNION ALL " &
                                    " SELECT " &
                                            " pn.grp_num " &
                                            " , pn.facility " &
                                            " , pn.provider " &
                                            " , pn.trainer " &
                                            " , pn.wf_carr_name " &
                                            " , wttd.resolved_date                              note_date " &
                                            " , wttd.created_by                                 note_entered_by " &
                                            " , wttd.notes                                      wf_cred_note " &
                                            " , pn.grp_id " &
                                            " , pn.hc_id " &
                                            " , pn.pm_res_id " &
                                            " , pn.wf_carr_id " &
                                            " , NULL                                            wf_cred_note_id " &
                                            " , wttd.wf_task_txn_dtl_id " &
                                            " , wttd.creation_date                              creation_date " &
                                            " , REPLACE(pn.for_notes,  CHR(10),'</br>')         for_notes " &
                                            " , pn.prov_carr_cred_info_id " &
                                    " FROM " &
                                            " provider_networks         pn " &
                                            " JOIN wf_process_txns      wpt     ON         ( pn.grp_id = wpt.grp_id AND pn.hc_id = wpt.hc_id AND ( pn.pm_res_id = wpt.pm_Res_id OR pn.ath_trainer_id = wpt.ath_trainer_id )  ) " &
                                            " JOIN wf_task_txns         wtt     ON         ( wpt.wf_proc_txn_id = wtt.wf_proc_txn_id ) " &
                                            " JOIN wf_tasks             wt      ON         ( wtt.wf_task_id = wt.wf_task_id AND pn.wf_carr_id = wt.wf_carr_id ) " &
                                            " JOIN wf_carriers          wc      ON         ( wt.wf_carr_id = wc.wf_carr_id ) " &
                                            " JOIN wf_task_txn_dtls     wttd    ON         ( wtt.wf_task_txn_id = wttd.wf_task_txn_id ) " &
                                            " JOIN organization_users   ou      ON         ( wttd.resolved_org_usr_id = ou.org_usr_id ) " &
                                    " ORDER BY " &
                                            " facility, provider, trainer, note_date DESC " &
                            " ) q " &
                            " ) " &
                    " WHERE " &
                                " 1 = 1" &
                                l_filterExpression.ToUpper &
                                "AND rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetCredNotes = New GetCredNotesClass
                l_GetCredNotes.wf_cred_note_id = dr("wf_cred_note_id").ToString
                l_GetCredNotes.note_date = Format(Convert.ToDateTime(dr("note_date").ToString), "MM-dd-yyyy")
                l_GetCredNotes.prov_carr_cred_info_id = dr("prov_carr_cred_info_id").ToString
                l_GetCredNotes.wf_cred_note = dr("wf_cred_note").ToString
                l_GetCredNotes.note_entered_by = dr("note_entered_by").ToString
                l_GetCredNotes.creation_date = Format(Convert.ToDateTime(dr("creation_date").ToString), "MM-dd-yyyy")
                l_GetCredNotes.for_notes = dr("for_notes").ToString
                If dr("wf_task_txn_dtl_id").ToString <> "" Then
                    l_GetCredNotes.wf_task_txn_dtl_id = dr("wf_task_txn_dtl_id").ToString
                Else
                    l_GetCredNotes.wf_task_txn_dtl_id = ""

                End If
                l_GetCredNotes.trainer = dr("trainer").ToString
                l_GetCredNotes.provider = dr("provider").ToString
                l_GetCredNotes.facility = dr("facility").ToString
                l_GetCredNotes.wf_carr_name = dr("wf_carr_name").ToString
                l_GetCredNotes.rows_count = dr("rows_count").ToString
                l_GetCredNotes.ErrMsg = "SUCCESS"
                GetCredNotesList.Add(l_GetCredNotes)
            Next
        Catch ex As Exception
            l_GetCredNotes = New GetCredNotesClass
            l_GetCredNotes.ErrMsg = ex.Message.Replace("""", "'")
            GetCredNotesList.Add(l_GetCredNotes)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetCredNotesList
    End Function

    Public Class GetCredNotesClass
        Private _wf_cred_note_id As String
        Private _note_date As String
        Private _prov_carr_cred_info_id As String
        Private _wf_cred_note As String
        Private _note_entered_by As String
        Private _creation_date As String
        Private _for_notes As String
        Private _wf_task_txn_dtl_id As String
        Private _facility As String
        Private _provider As String
        Private _trainer As String
        Private _wf_carr_name As String
        Private _rows_count As String
        Private _ErrMsg As String

        Public Property wf_cred_note_id As String
            Get
                Return _wf_cred_note_id
            End Get
            Set(ByVal value As String)
                If Me._wf_cred_note_id <> value Then
                    Me._wf_cred_note_id = value
                End If
            End Set
        End Property

        Public Property note_date As String
            Get
                Return _note_date
            End Get
            Set(ByVal value As String)
                If Me._note_date <> value Then
                    Me._note_date = value
                End If
            End Set
        End Property

        Public Property prov_carr_cred_info_id As String
            Get
                Return _prov_carr_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._prov_carr_cred_info_id <> value Then
                    Me._prov_carr_cred_info_id = value
                End If
            End Set
        End Property

        Public Property wf_cred_note As String
            Get
                Return _wf_cred_note
            End Get
            Set(ByVal value As String)
                If Me._wf_cred_note <> value Then
                    Me._wf_cred_note = value
                End If
            End Set
        End Property

        Public Property note_entered_by As String
            Get
                Return _note_entered_by
            End Get
            Set(ByVal value As String)
                If Me._note_entered_by <> value Then
                    Me._note_entered_by = value
                End If
            End Set
        End Property

        Public Property creation_date As String
            Get
                Return _creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property for_notes As String
            Get
                Return _for_notes
            End Get
            Set(ByVal value As String)
                If Me._for_notes <> value Then
                    Me._for_notes = value
                End If
            End Set
        End Property

        Public Property wf_task_txn_dtl_id As String
            Get
                Return _wf_task_txn_dtl_id
            End Get
            Set(ByVal value As String)
                If Me._wf_task_txn_dtl_id <> value Then
                    Me._wf_task_txn_dtl_id = value
                End If
            End Set
        End Property

        Public Property facility As String
            Get
                Return _facility
            End Get
            Set(ByVal value As String)
                If Me._facility <> value Then
                    Me._facility = value
                End If
            End Set
        End Property

        Public Property provider As String
            Get
                Return _provider
            End Get
            Set(ByVal value As String)
                If Me._provider <> value Then
                    Me._provider = value
                End If
            End Set
        End Property

        Public Property trainer As String
            Get
                Return _trainer
            End Get
            Set(ByVal value As String)
                If Me._trainer <> value Then
                    Me._trainer = value
                End If
            End Set
        End Property

        Public Property wf_carr_name As String
            Get
                Return _wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
                End If
            End Set
        End Property

        Public Property rows_count As String
            Get
                Return _rows_count
            End Get
            Set(ByVal value As String)
                If Me._rows_count <> value Then
                    Me._rows_count = value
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

    <WebMethod(EnableSession:=True)> _
    Public Function SaveCredNotes(ByVal Mode As String, ByVal wfCredNoteId As String, ByVal ProvCarrId As String,
                                                ByVal wf_cred_note_date As String, ByVal wf_cred_note As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrorMsg, l_wfCredNoteId As New OracleParameter
        Dim result = "SUCCESS"
        Dim query As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                    "       l_err_point	NUMBER := 0 ;" &
                    " BEGIN " &
                    "       IF :P_MODE = 'INSERT' THEN " &
                    "       l_err_point := 1 ; " &
                    "           INSERT INTO " &
                    "                   wf_cred_notes( " &
                    "                       wf_cred_note_date  " &
                    "                       , prov_carr_cred_info_id " &
                    "                       , wf_cred_note " &
                    "                   ) " &
                    "           VALUES( " &
                    "                       :P_WF_CRED_NOTE_DATE " &
                    "                       , :P_PROV_CARR_CRED_INFO_ID " &
                    "                       , :P_WF_CRED_NOTE " &
                    "                   ) " &
                    "           RETURNING " &
                    "                   wf_cred_note_id " &
                    "           INTO " &
                    "                   :P_WF_CRED_NOTE_ID ; " &
                    "       ELSIF :P_MODE = 'UPDATE' THEN " &
                    "           l_err_point := 2 ; " &
                    "           UPDATE " &
                    "               wf_cred_notes" &
                    "           SET " &
                    "                   wf_cred_note_date  = :P_WF_CRED_NOTE_DATE " &
                    "                   , wf_cred_note = :P_WF_CRED_NOTE " &
                    "           WHERE " &
                    "                   wf_cred_note_id =  :P_WF_CRED_NOTE_ID ; " &
                    "        ELSIF :P_MODE = 'DELETE' THEN " &
                    " 	l_err_point := 3 ; " &
                    " 		DELETE FROM wf_cred_notes WHERE wf_cred_note_id = :P_WF_CRED_NOTE_ID ; " &
                    "        END IF ; " &
                    "   :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                    "       WHEN OTHERS THEN " &
                    " 	:P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE WF_CRED_NOTES - ' || SQLERRM ; " &
                    " ROLLBACK ; " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text

            l_wfCredNoteId = New OracleParameter("P_WF_CRED_NOTE_ID", OracleType.Number, 10)
            l_wfCredNoteId.Direction = ParameterDirection.InputOutput
            If wfCredNoteId = "" Then
                l_wfCredNoteId.Value = DBNull.Value
            Else
                l_wfCredNoteId.Value = wfCredNoteId
            End If
            cmd.Parameters.Add(l_wfCredNoteId)
            cmd.Parameters.Add("P_WF_CRED_NOTE_DATE", OracleType.DateTime).Value = IIf(wf_cred_note_date <> "", wf_cred_note_date, DBNull.Value)
            cmd.Parameters.Add("P_PROV_CARR_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(ProvCarrId <> "", ProvCarrId, DBNull.Value)
            cmd.Parameters.Add("P_WF_CRED_NOTE", OracleType.VarChar, 4000).Value = IIf(wf_cred_note <> "", wf_cred_note, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = Mode
            ErrorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)      ' kksri modified on 3/25/2020
            ErrorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrorMsg)
            cmd.ExecuteNonQuery()
            ErrorMsg.Value = ErrorMsg.Value.ToString().Trim()   ' kksri added on 3/25/2020

            If ErrorMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrorMsg.Value.ToString
            Else
                If Mode <> "DELETE" Then
                    result = result + "|" + l_wfCredNoteId.Value.ToString
                End If
            End If
        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetHoldClaims(ByVal GrpId As String, ByVal HcId As String, ByVal showAllFlag As String, ByVal sortExpression As String) As System.Collections.Generic.IList(Of GetHoldClaimsClass)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_GetHoldClaims As New GetHoldClaimsClass
        Dim GetHoldClaimsList As New System.Collections.Generic.List(Of GetHoldClaimsClass)
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim l_showAllFlag As String = ""
        Dim l_hcId As String = ""
        Dim l_joinHc As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        sortExpression = If(sortExpression = String.Empty, "ecch.application_name, l_last_update_date NULLS FIRST, memo, l_creation_date, created_by, last_updated_by", sortExpression)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GetHoldClaims = New GetHoldClaimsClass
            l_GetHoldClaims.Err_Msg = "Session Expired"
            GetHoldClaimsList.Add(l_GetHoldClaims)
            Return GetHoldClaimsList
        End If

        If showAllFlag = "N" Then
            l_showAllFlag = " AND ecch.hold_flag = 'Y' "
        End If

        If HcId <> "" Then
            l_hcId = " AND ( " &
                            " (ecch.APPLICATION_NAME = 'ATHLETIC' AND hc.athletic_billing_center_flag = 'Y') " &
                            " OR " &
                            " (ecch.APPLICATION_NAME = 'COUNSEL' AND hc.COUNSELING_CENTER_FLAG = 'Y') " &
                            " OR " &
                            " (ecch.APPLICATION_NAME = 'HEALTH' AND hc.COUNSELING_CENTER_FLAG = 'N' AND hc.athletic_billing_center_flag = 'N')		" &
                            " OR " &
                            " (ecch.APPLICATION_NAME = 'ALL')		" &
                        " ) "
            l_joinHc = " JOIN health_centers	hc	ON ( hc.hc_id = " & HcId & " ) "
        End If

        Try
            query = "  SELECT " & _
                              " g.grp_id " & _
                              " , g.name " & _
                              " , 'ALL CARRIERS' vivature_payer_desc  " & _
                              " , ecch.memo " & _
                              " , ecch.application_name " & _
                              " , TO_CHAR(ecch.creation_date,'MM-dd-yyyy')  l_creation_date " & _
                              " , ecch.created_by " & _
                              " , DECODE(ecch.hold_flag , 'N', TO_CHAR(ecch.last_update_date,'MM-dd-yyyy'), NULL) l_last_update_date " & _
                              " , DECODE(ecch.hold_flag , 'N', ecch.last_updated_by, NULL) last_updated_by " & _
                     " FROM " & _
                              " edi_car_clm_holds	ecch " & _
                              " JOIN groups	        g   ON ( g.grp_id = ecch.grp_id ) " & _
                              l_joinHc &
                     " WHERE " & _
                              " g.grp_id = " & GrpId &
                              " AND ecch.PM_INS_CAR_ID is null  " &
                              l_showAllFlag &
                              l_hcId &
                     " ORDER BY " & _
                             sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)
            For Each dr As DataRow In ds.Tables(0).Rows
                l_GetHoldClaims = New GetHoldClaimsClass
                l_GetHoldClaims.vivature_payer_desc = dr("vivature_payer_desc").ToString
                l_GetHoldClaims.name = dr("name").ToString
                l_GetHoldClaims.memo = dr("memo").ToString
                l_GetHoldClaims.application_name = dr("application_name").ToString
                l_GetHoldClaims.l_creation_date = dr("l_creation_date").ToString
                l_GetHoldClaims.created_by = dr("created_by").ToString
                l_GetHoldClaims.l_last_update_date = dr("l_last_update_date").ToString
                l_GetHoldClaims.last_updated_by = dr("last_updated_by").ToString
                l_GetHoldClaims.Err_Msg = "SUCCESS"
                GetHoldClaimsList.Add(l_GetHoldClaims)
            Next
        Catch ex As Exception
            l_GetHoldClaims = New GetHoldClaimsClass
            l_GetHoldClaims.Err_Msg = ex.Message.Replace("""", "'")
            GetHoldClaimsList.Add(l_GetHoldClaims)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return GetHoldClaimsList
    End Function

    Public Class GetHoldClaimsClass
        Private _name As String
        Private _vivature_payer_desc As String
        Private _memo As String
        Private _application_name As String
        Private _l_creation_date As String
        Private _created_by As String
        Private _l_last_update_date As String
        Private _last_updated_by As String
        Private _Err_Msg As String

        Public Property name As String
            Get
                Return _name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
                End If
            End Set
        End Property

        Public Property vivature_payer_desc As String
            Get
                Return _vivature_payer_desc
            End Get
            Set(ByVal value As String)
                If Me._vivature_payer_desc <> value Then
                    Me._vivature_payer_desc = value
                End If
            End Set
        End Property

        Public Property memo As String
            Get
                Return _memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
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

        Public Property l_creation_date As String
            Get
                Return _l_creation_date
            End Get
            Set(ByVal value As String)
                If Me._l_creation_date <> value Then
                    Me._l_creation_date = value
                End If
            End Set
        End Property

        Public Property created_by As String
            Get
                Return _created_by
            End Get
            Set(ByVal value As String)
                If Me._created_by <> value Then
                    Me._created_by = value
                End If
            End Set
        End Property

        Public Property l_last_update_date As String
            Get
                Return _l_last_update_date
            End Get
            Set(ByVal value As String)
                If Me._l_last_update_date <> value Then
                    Me._l_last_update_date = value
                End If
            End Set
        End Property

        Public Property last_updated_by As String
            Get
                Return _last_updated_by
            End Get
            Set(ByVal value As String)
                If Me._last_updated_by <> value Then
                    Me._last_updated_by = value
                End If
            End Set
        End Property

        Public Property Err_Msg As String
            Get
                Return _Err_Msg
            End Get
            Set(ByVal value As String)
                If Me._Err_Msg <> value Then
                    Me._Err_Msg = value
                End If
            End Set
        End Property
    End Class

    ''Added on 25-Jan-2019 for ucOnboardCredNotes - Group Level credential notes report 
    <WebMethod(EnableSession:=True)>
    Public Function RunOnboardCredNotesReport(ByVal paramlist As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "OnboardCredNotes", paramlist, "xlsx")
        Return OutFileName
    End Function

    <WebMethod(EnableSession:=True)>
    Public Function GetTxnDetailGrpAttach(ByVal TaskTxnId As String, PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of TxnDetGroupAttachments)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_GrpAttach As New TxnDetGroupAttachments
        Dim query As String = String.Empty
        Dim l_GrpAttachList As New System.Collections.Generic.List(Of TxnDetGroupAttachments)
        Dim l_whereStr As String = ""
        Dim l_filterExpression As String = ""
        Dim l_contextId As String = ""
        Dim filterExp As String
        Dim fromRecNo, toRecNo As Integer
        Dim l_sortExp As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GrpAttach = New TxnDetGroupAttachments
            l_GrpAttach.ErrMsg = "Session Expired"
            l_GrpAttachList.Add(l_GrpAttach)
            Return l_GrpAttachList
        End If

        For Each expression As GridFilterExpression In filterExpressionList
            If expression.FieldName = "creation_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "MM-dd-yyyy")
                End If
            End If
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "1,2,3,4,5,6", sortExpression)
        Try
            con.Open()
            query = "SELECT  * FROM " &
                         " ( " &
                            " SELECT " &
                                        " q.* " &
                                        " , Count(*) OVER() AttachedDocCnt " &
                                        " , ROW_NUMBER() OVER ( " & sortExpression & " )    rnum " &
                                        " , MAX(ROWNUM) OVER(PARTITION BY 1)                rows_count " &
                            " FROM ( " &
                                       " WITH group_lists AS " & _
                                        " ( " & _
                                                " SELECT " & _
                                                      " wpt.grp_id " & _
                                                      " , wpt.hc_id " & _
                                                      " , wpt.pm_res_id " & _
                                                      " , wpt.ath_trainer_id " & _
                                                      " , wp.entity_type " & _
                                                " FROM " & _
                                                      " wf_task_txns            wtt   " & _
                                                      " JOIN wf_process_txns    wpt	ON	( wtt.wf_proc_txn_id = wpt.wf_proc_txn_id )  " & _
                                                      " JOIN wf_processes	    wp	ON	( wpt.wf_process_id = wp.wf_process_id )  " & _
                                                " WHERE " & _
                                                      " wtt.wf_task_txn_id = " & TaskTxnId & _
                                        " ) " & _
                                        " , hc_lists AS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                        " hc.hc_id " & _
                                                        " , hc.hc_name " & _
                                                        " , hc.athletic_billing_center_flag " & _
                                                " FROM " & _
                                                        " group_lists		    g " & _
                                                        " JOIN health_centers	hc	ON	( g.hc_id = hc.hc_id AND ( hc.display_flag = 'Y' OR hc.athletic_billing_center_flag = 'Y' ) ) " & _
                                            " ) " & _
                                        " , provider_lists AS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                        " pr.pm_res_id " & _
                                                        " , pm_pkg.get_resource_name(pr.pm_res_id) pm_res_name " &
                                                " FROM " & _
                                                        " group_lists		g " & _
                                                        " JOIN pm_resources	pr	ON	( g.pm_res_id = pr.pm_res_id AND pr.display_flag = 'Y' ) " & _
                                            " ) " & _
                                        " , credentialing_providers AS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                        " hc.hc_id " & _
                                                        " , hc.hc_name " & _
                                                        " , ppfl.pm_res_id " & _
                                                        " , p.pm_res_name   pm_res_name " &
                                                " FROM " & _
                                                        " hc_lists			            hc " & _
                                                        " JOIN pm_prov_facility_lookup 	ppfl	ON	( hc.hc_id = ppfl.hc_id ) " & _
                                                        " JOIN provider_lists		    p	ON	( ppfl.pm_res_id = p.pm_res_id ) " & _
                                            " ) " & _
                                        " , trainer_lists AS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                        " t.ath_trainer_id " & _
                                                         " , t.first_name || ' ' || t.last_name		ath_tra_name " &
                                                " FROM " & _
                                                        " group_lists		        g " & _
                                                        " JOIN athletic_trainers    t	ON	( g.ath_trainer_id = t.ath_trainer_id AND t.display_flag = 'Y' AND t.certified_trainer_flag = 'Y' ) " & _
                                            " ) " & _
                                        " , credentialing_trainers AS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                        " hc.hc_id " & _
                                                        " , hc.hc_name " & _
                                                        " , t.ath_trainer_id " & _
                                                        " , t.ath_tra_name      ath_tra_name " &
                                                " FROM " & _
                                                        " trainer_lists	t	 " & _
                                                        " JOIN hc_lists	hc	ON	( hc.athletic_billing_center_flag = 'Y' ) " & _
                                            " ) " & _
                                        " , process_lists AS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                        " wp.entity_type " & _
                                                        " , wpt.wf_proc_txn_id " & _
                                                        " , 1 entity_order     " & _
                                                        " , NULL    hc_name     " & _
                                                        " , NULL    pm_res_name     " & _
                                                        " , NULL    ath_tra_name     " & _
                                                " FROM " & _
                                                        " group_lists		    g " & _
                                                        " JOIN wf_process_txns	wpt	ON	( g.grp_id = wpt.grp_id ) " & _
                                                        " JOIN wf_processes	    wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'SCHOOL' ) " & _
                                                " UNION ALL " & _
                                                " SELECT " & _
                                                        " wp.entity_type " & _
                                                        " , wpt.wf_proc_txn_id " & _
                                                        " , 2 entity_order     " & _
                                                        " , hc.hc_name      hc_name     " & _
                                                        " , NULL            pm_res_name     " & _
                                                        " , NULL            ath_tra_name     " & _
                                                " FROM " & _
                                                        " hc_lists		        hc " & _
                                                        " JOIN wf_process_txns	wpt	ON	( hc.hc_id = wpt.hc_id ) " & _
                                                        " JOIN wf_processes	    wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'FACILITY' ) " & _
                                                " UNION ALL " & _
                                                " SELECT " & _
                                                        " wp.entity_type " & _
                                                        " , wpt.wf_proc_txn_id " & _
                                                        " , 2  entity_order     " & _
                                                        " , NULL                hc_name     " & _
                                                        " , p.pm_res_name       pm_res_name     " & _
                                                        " , NULL                ath_tra_name     " & _
                                                " FROM " & _
                                                        " provider_lists		p " & _
                                                        " JOIN wf_process_txns	wpt	ON	( p.pm_res_id = wpt.pm_res_id ) " & _
                                                        " JOIN wf_processes	    wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'PROVIDER' ) " & _
                                                " UNION ALL " & _
                                                " SELECT " & _
                                                        " wp.entity_type " & _
                                                        " , wpt.wf_proc_txn_id " & _
                                                        " , 3  entity_order     " & _
                                                        " , cp.hc_name          hc_name     " & _
                                                        " , cp.pm_res_name      pm_res_name     " & _
                                                        " , NULL                ath_tra_name     " & _
                                                " FROM " & _
                                                        " credentialing_providers	cp " & _
                                                        " JOIN wf_process_txns	    wpt	ON	( cp.pm_res_id = wpt.pm_res_id AND cp.hc_id = wpt.hc_id ) " & _
                                                        " JOIN wf_processes	        wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'PROV_FACILITY' ) " & _
                                                " UNION ALL " & _
                                                " SELECT " & _
                                                        " wp.entity_type " & _
                                                        " , wpt.wf_proc_txn_id " & _
                                                        " , 2  entity_order     " & _
                                                        " , NULL                hc_name     " & _
                                                        " , NULL                pm_res_name     " & _
                                                        " , t.ath_tra_name      ath_tra_name     " & _
                                                " FROM " & _
                                                        " trainer_lists		    t " & _
                                                        " JOIN wf_process_txns	wpt	ON	( t.ath_trainer_id = wpt.ath_trainer_id ) " & _
                                                        " JOIN wf_processes	    wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'TRAINER' ) " & _
                                                " UNION ALL " & _
                                                " SELECT " & _
                                                        " wp.entity_type " & _
                                                        " , wpt.wf_proc_txn_id " & _
                                                        " , 3  entity_order     " & _
                                                        " , ct.hc_name          hc_name     " & _
                                                        " , NULL                pm_res_name     " & _
                                                        " , ct.ath_tra_name     ath_tra_name     " & _
                                                " FROM " & _
                                                        " credentialing_trainers	ct " & _
                                                        " JOIN wf_process_txns	    wpt	ON	( ct.ath_trainer_id = wpt.ath_trainer_id AND ct.hc_id = wpt.hc_id ) " & _
                                                        " JOIN wf_processes	        wp	ON	( wpt.wf_process_id = wp.wf_process_id AND wp.entity_type = 'TRAINER_FACILITY' ) " & _
                                            " ) " & _
                                        " , att_lists AS " & _
                                            " ( " & _
                                                " SELECT " & _
                                                        " pl.entity_order " & _
                                                        " , pl.entity_type " & _
                                                        " , wf_pkg.get_wf_proc_txn_desc(wtt.wf_task_txn_id)                      for_desc    " & _
                                                        " , at.att_typ_code " & _
                                                        " , att.description " & _
                                                        " , TO_CHAR(att.creation_date, 'MM-dd-yyyy') creation_date " & _
                                                        " , att.att_id " & _
                                                        " , wtt.wf_task_txn_id " & _
                                                        " , pl.hc_name " & _
                                                        " , pl.pm_res_name " & _
                                                        " , pl.ath_tra_name " & _
                                                        " , wfc.wf_carr_name " & _
                                                " FROM " & _
                                                        " process_lists		        pl " & _
                                                        " JOIN wf_task_txns	        wtt	    ON	( pl.wf_proc_txn_id = wtt.wf_proc_txn_id ) " & _
                                                        " JOIN wf_tasks	            wft	    ON  ( wft.wf_task_id = wtt.wf_task_id ) " & _
                                                        " JOIN wf_task_txn_dtls     wttd	ON	( wtt.wf_task_txn_id = wttd.wf_task_txn_id )   " & _
                                                        " JOIN attachments          att	    ON	( wttd.wf_task_txn_dtl_id = att.wf_task_txn_dtl_id )   " & _
                                                        " JOIN attachment_types     at	    ON	( att.att_typ_id = at.att_typ_id )  " & _
                                                        " LEFT JOIN wf_carriers	    wfc	    ON  ( wfc.wf_carr_id = wft.wf_carr_id ) " & _
                                            " ) " & _
                                        " SELECT " & _
                                                " * " & _
                                        " FROM " & _
                                                " att_lists " & _
                                        " ORDER BY " & _
                                                " 1, 2, 3, 4, 5, 6 " & _
                                 " ) q " &
                           " WHERE " &
                                " 1 =1 " &
                                  l_filterExpression.ToUpper &
                         " ) WHERE rnum BETWEEN " & fromRecNo & " And " & toRecNo


            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_GrpAttach = New TxnDetGroupAttachments
                l_GrpAttach.att_id = dr("att_id").ToString
                l_GrpAttach.att_typ_code = dr("att_typ_code").ToString
                l_GrpAttach.description = dr("description").ToString
                l_GrpAttach.creation_date = dr("creation_date").ToString
                l_GrpAttach.entity_type = dr("entity_type").ToString
                l_GrpAttach.for_desc = dr("for_desc").ToString
                l_GrpAttach.RowCount = dr("AttachedDocCnt").ToString
                l_GrpAttach.hc_name = dr("hc_name").ToString
                l_GrpAttach.pm_res_name = dr("pm_res_name").ToString
                l_GrpAttach.ath_tra_name = dr("ath_tra_name").ToString
                l_GrpAttach.wf_carr_name = dr("wf_carr_name").ToString
                l_GrpAttach.ErrMsg = "SUCCESS"
                l_GrpAttachList.Add(l_GrpAttach)
            Next

        Catch ex As Exception
            l_GrpAttach = New TxnDetGroupAttachments
            l_GrpAttach.ErrMsg = ex.Message.Replace("""", "'")
            l_GrpAttachList.Add(l_GrpAttach)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return l_GrpAttachList
    End Function

    Public Class TxnDetGroupAttachments
        Private _att_typ_code As String
        Private _att_id As String
        Private _description As String
        Private _creation_date As String
        Private _entity_type As String
        Private _for_desc As String
        Private _RowCount As String
        Private _hc_name As String
        Private _pm_res_name As String
        Private _ath_tra_name As String
        Private _wf_carr_name As String
        Private _ErrMsg As String

        Public Property att_typ_code As String
            Get
                Return _att_typ_code
            End Get
            Set(ByVal value As String)
                If Me._att_typ_code <> value Then
                    Me._att_typ_code = value
                End If
            End Set
        End Property

        Public Property att_id As String
            Get
                Return _att_id
            End Get
            Set(ByVal value As String)
                If Me._att_id <> value Then
                    Me._att_id = value
                End If
            End Set
        End Property

        Public Property description As String
            Get
                Return _description
            End Get
            Set(ByVal value As String)
                If Me._description <> value Then
                    Me._description = value
                End If
            End Set
        End Property

        Public Property creation_date As String
            Get
                Return _creation_date
            End Get
            Set(ByVal value As String)
                If Me._creation_date <> value Then
                    Me._creation_date = value
                End If
            End Set
        End Property

        Public Property entity_type As String
            Get
                Return _entity_type
            End Get
            Set(ByVal value As String)
                If Me._entity_type <> value Then
                    Me._entity_type = value
                End If
            End Set
        End Property

        Public Property for_desc As String
            Get
                Return _for_desc
            End Get
            Set(ByVal value As String)
                If Me._for_desc <> value Then
                    Me._for_desc = value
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

        Public Property hc_name() As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
                End If
            End Set
        End Property

        Public Property pm_res_name() As String
            Get
                Return Me._pm_res_name
            End Get
            Set(ByVal value As String)
                If Me._pm_res_name <> value Then
                    Me._pm_res_name = value
                End If
            End Set
        End Property

        Public Property ath_tra_name() As String
            Get
                Return Me._ath_tra_name
            End Get
            Set(ByVal value As String)
                If Me._ath_tra_name <> value Then
                    Me._ath_tra_name = value
                End If
            End Set
        End Property

        Public Property wf_carr_name() As String
            Get
                Return Me._wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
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
End Class