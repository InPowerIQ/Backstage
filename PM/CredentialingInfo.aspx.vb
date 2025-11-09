'=========================================================
'' Purpose : To Setup Onboard Group Info
''
''   Who                    When                What  
'' ----------            -----------           -------
''  Nandhini R           01-Oct-2018           Initial
'' , Deepika , Kavitha
''
''  Nandhini R           22-Oct-2018           Completed Insert,Update,Delete in rgPayer,rgNetwork and tested the whole page functionalities
'' , Deepika , Kavitha
''
''  Nandhini R           24-Oct-2018           Hidden the future dates in all datepicker columns in rgPayer
''
''  Nandhini R           25-Oct-2018           Changed the TabIndex for all grids
''
''  Nandhini R           26-Oct-2018           Hidden the future dates in all datepicker columns in rgProvider,rgNetwork and rgTrainer
''
''  Nandhini R           30-Oct-2018           Removed MinDate for Effective and Term date in rgNetwork
''
''  Nandhini R           31-Oct-2018           Added Usercontrol ucOnboardVWGrpAttach for Attachments
''
''  Nandhini R           05-Nov-2018           Removed hfFacilityId,hfPmResId,hfAthTraId hidden fields and added hfTaskTxnId
''
''  Nandhini R           08-Nov-2018           Fixed br tag issue while editing
''
''  Nandhini R           08-Nov-2018           Client side Conversion.
'', Vijaya Vaishnavi J M
''
''  Kiruthiga S          30-Nov-2018           To Change the Colour Of the Attachment Icon and changed the grid button width
''
''  Anuranjana A         27-Nov-2018           Added notes icon for Atheletic Trainer and Network.
''
''  Anuranjana A         06-Dec-2018           Added BindEmptyGrid function GetGroupSuccess.
''
''  Anuranjana A         10-Dec-2018           Added hfHcId in rgNetwork_OnCommand and imgAddNetworkGrid_OnClientClick.
''
'' Kavitha  N            11-Dec-2018          Added med_licence_number,med_licence_exp_dt,dea_number,dea_exp_dt,csr_licence_number,
''                                            csr_licence_exp_dt for Provider  

''  Anuranjana A         14-Dec-2018           Highlighted the latest inserted and updated record in facility, Provider and Trainer.
'', Vijaya Vaishnavi J M
''
''  Anuranjana A         02-Jan-2019           Added group level notes column and made tab changes.
''
''  Anuranjana A         14-Jan-2019           Added Licence Number and Expiry Date in Trainer.
''
''  Anuranjana A         18-Jan-2019           Added Grouplevel HoldClaims.
''  Vijaya Vaishnavi J M 25-Jan-2019           Added .rgFilterBox style for FilterTexbox to enter uppercase, Changed FilterFunction as Contains for Group Num and name.
''
''  Anuranjana A         28-Jan-2019           Added Network details(rgTrainerNetwork) for Trainers.
''
''  Anuranjana A         05-Feb-2019           Made changes in GetNetwork function for notes count.
''
''  Anuranjana A,          13-Feb-2019         Made changes for display_flag in Group, facility, Providers, Trainers.
''  Karthika R                                 Added CAQH Info for Trainer Credentialing, Removed Insert, Update Mode for TrainerSave, ProviderSave, FacilitySave, PayerSave, NetworkSave.  
''  Anuranjana A,          07-Mar-2019         Removed unwanted codes in rgTrainer_OnCommand function
''  Anuranjana A           22-Mar-2019         Changed the header text Softcare Detail Report to Softcare TIN Extension in rgTrainer. 
''  Kiruthiga S            29-Apr-2019         Added find provider/trainer Button 
''  Vijaya Vaishnavi J M
''  Vijaya Vaishnavi J M   08-May-2019        Added CurrectFilterFunction = "Contains" for all columns in rgFindProvider grid.
''  Anuranjana A           10-Jul-2019        Added Term date column for Trainers and changed the header text Term Added to Term Date in rgProviders.
''  Sathish Kumar S R     21-Oct-2019        Display flag changes in Provider and Trainer
''  ,Karthika K K         
''  Anuranjana A          25-Oct-2019        Added a if conition in imgAddNetworkGrid_OnClientClick and imgAddTrainerNetworkGrid_OnClientClick.
'' Azhagu Subramaniyan K R 04-Nov-2019       Added notes column for trainer.
''
''  Poorna K              06-Apr-2020        Changed the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                           To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''=============================================================================================================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Collections.Generic
Imports System.Data.OracleClient

Partial Class PM_CredentialingInfo
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        If Request("Context") = "View" Then
            rgFacility.MasterTableView.Columns.FindByUniqueName("EditFacility").Visible = False
            rgFacility.MasterTableView.Columns.FindByUniqueName("DeleteFacility").Visible = False
            rgPayer.MasterTableView.Columns.FindByUniqueName("EditPayer").Visible = False
            rgPayer.MasterTableView.Columns.FindByUniqueName("DeletePayer").Visible = False
            rgProvider.MasterTableView.Columns.FindByUniqueName("EditProvider").Visible = False
            rgProvider.MasterTableView.Columns.FindByUniqueName("DeleteProvider").Visible = False
            rgNetwork.MasterTableView.Columns.FindByUniqueName("EditNetwork").Visible = False
            rgNetwork.MasterTableView.Columns.FindByUniqueName("DeleteNetwork").Visible = False
            rgTrainer.MasterTableView.Columns.FindByUniqueName("EditTrainer").Visible = False
            rgTrainer.MasterTableView.Columns.FindByUniqueName("DeleteTrainer").Visible = False
            Dim rgucNotes As RadGrid = TryCast(TryCast(ucOnboardCredNotes.FindControl("rwucNotes"), RadWindow).Controls(0).FindControl("rgucNotes"), RadGrid)
            TryCast(ucOnboardCredNotes.FindControl("hfViewContext"), HiddenField).Value = Request("Context")
            hfView.Value = Request("Context")
            rgucNotes.MasterTableView.Columns.FindByUniqueName("Edit").Visible = False
            rgucNotes.MasterTableView.Columns.FindByUniqueName("Delete").Visible = False
            TryCast(TryCast(ucOnboardCredNotes.FindControl("rwucNotes"), RadWindow).Controls(0).FindControl("tblNotes"), HtmlTable).Visible = False
            rgTrainerNetwork.MasterTableView.Columns.FindByUniqueName("EditTrainerNetwork").Visible = False
            rgTrainerNetwork.MasterTableView.Columns.FindByUniqueName("DeleteTrainerNetwork").Visible = False
        End If

        Dim rcbGrp As RadComboBox = TryCast(ucGroupForGrid.FindControl("rcbGroup"), RadComboBox)
        rcbGrp.Focus()
        rcbGrp.OnClientSelectedIndexChanged = "rcbGrp_SelectedIndexChanged"
        rcbGrp.OnClientDropDownClosed = "rcbGrp_OnClientDropDownClosed"
        Dim rwAthTraInfo As RadWindow = TryCast(ucOnboardAthTraInfo.FindControl("rwAthTraInfo"), RadWindow)
        rwAthTraInfo.OnClientClose = "rwAthTraInfo_OnClientClose"
        Dim rwFacilityInfo As RadWindow = TryCast(ucOnboardFacilityInfo.FindControl("rwFacilityInfo"), RadWindow)
        rwFacilityInfo.OnClientClose = "rwFacilityInfo_OnClientClose"
        Dim rwProviderInfo As RadWindow = TryCast(ucOnboardProviderInfo.FindControl("rwProviderInfo"), RadWindow)
        rwProviderInfo.OnClientClose = "rwProviderInfo_OnClientClose"
        Dim rwCredNotes As RadWindow = TryCast(ucOnboardCredNotes.FindControl("rwucNotes"), RadWindow)
        rwCredNotes.OnClientClose = "rwCredNotes_OnClientClose"
    End Sub

    '' Group

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Group)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGroup As New OracleDataAdapter
        Dim dsGroup As New DataSet
        Dim l_Group As New Group
        Dim GroupList As New System.Collections.Generic.List(Of Group)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Group = New Group
            l_Group.ErrMsg = "Session Expired"
            GroupList.Add(l_Group)
            Return GroupList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " name ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        Try
            con.Open()
            query = " SELECT * FROM ( " &
                                " SELECT " &
                                            " q.* " &
                                            " , Count(*) OVER()                                 GrpCnt " &
                                            " , ROW_NUMBER() OVER ( " & sortExpression & " )    rnum " &
                                            " , MAX(ROWNUM) OVER(PARTITION BY 1)                rows_count " &
                                " FROM ( " &
                                        " SELECT " &
                                                " g.grp_id " &
                                                " , g.grp_num " &
                                                " , g.name " &
                                                " ,  ( SELECT " &
                                                "       COUNT(*) " &
                                                "     FROM " &
                                                "       wf_process_txns		    wpt " &
                                                "       JOIN wf_task_txns		wtt	    ON ( wpt.wf_proc_txn_id = wtt.wf_proc_txn_id ) " &
                                                "       JOIN wf_task_txn_dtls	wttd	ON ( wtt.wf_task_txn_id = wttd.wf_task_txn_id ) " &
                                                "       JOIN attachments		att	    ON ( wttd.wf_task_txn_dtl_id = att.wf_task_txn_dtl_id ) " &
                                                "     WHERE " &
                                                "       wpt.grp_id = g.grp_id " &
                                                " ) att_cnt " &
                                                " , wf_pkg.get_wf_cred_not_cnt(NULL, NULL, g.grp_id, NULL)                               Notes_count " &
                                                " ,  ( SELECT  " &
                                                            " COUNT(*)  " &
                                                     " FROM  " &
                                                            " edi_car_clm_holds		    ecch                                                       	 " &
                                                    " WHERE  " &
                                                            " ecch.grp_id = g.grp_id  " &
                                                            " AND ecch.PM_INS_CAR_ID is null " &
                                                            " AND ecch.hold_flag = 'Y' " &
                                                    " ) claimholdcnt " &
                                        " FROM " &
                                                " groups g	 " &
                                        " WHERE " &
                                                " 		 EXISTS (  " &
                                                "               SELECT  1 " &
                                                "               FROM " &
                                                " 				    health_centers        hc" &
                                                " 				    JOIN hc_cred_info 	hci	ON ( hci.hc_id = hc.hc_id ) " &
                                                " 				WHERE " &
                                                " 					hc.grp_id = g.grp_id " &
                                                " 					AND ( hc.display_flag = 'Y' OR hc.athletic_billing_center_flag = 'Y') " &
                                                " 			  ) " &
                                  " ) q " &
                                  " WHERE " &
                                  "     1 = 1 " & l_filterExpression.ToUpper &
                             " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            daGroup.SelectCommand = cmd
            daGroup.Fill(dsGroup)

            For Each dr As DataRow In dsGroup.Tables(0).Rows
                l_Group = New Group
                l_Group.grp_id = dr("grp_id").ToString
                l_Group.grp_num = dr("grp_num").ToString
                l_Group.name = dr("name").ToString
                l_Group.RowCount = dr("GrpCnt").ToString
                l_Group.att_cnt = dr("att_cnt").ToString
                l_Group.Notes_count = dr("Notes_count").ToString
                l_Group.claimholdcnt = dr("claimholdcnt").ToString
                l_Group.ErrMsg = "SUCCESS"
                GroupList.Add(l_Group)
            Next
        Catch ex As Exception
            l_Group = New Group
            l_Group.ErrMsg = ex.Message.Replace("""", "'")
            GroupList.Add(l_Group)
        Finally
            dsGroup.Clear()
            daGroup.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return GroupList
    End Function

    Public Class Group
        Private _grp_id As String
        Private _grp_num As String
        Private _name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Private _att_cnt As String
        Private _Notes_count As String
        Private _claimholdcnt As String

        Public Property att_cnt As String
            Get
                Return Me._att_cnt
            End Get
            Set(ByVal value As String)
                If Me._att_cnt <> value Then
                    Me._att_cnt = value
                End If
            End Set
        End Property

        Public Property grp_id As String
            Get
                Return Me._grp_id
            End Get
            Set(ByVal value As String)
                If Me._grp_id <> value Then
                    Me._grp_id = value
                End If
            End Set
        End Property

        Public Property grp_num As String
            Get
                Return Me._grp_num
            End Get
            Set(ByVal value As String)
                If Me._grp_num <> value Then
                    Me._grp_num = value
                End If
            End Set
        End Property

        Public Property name As String
            Get
                Return Me._name
            End Get
            Set(ByVal value As String)
                If Me._name <> value Then
                    Me._name = value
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

        Public Property Notes_count As String
            Get
                Return Me._Notes_count
            End Get
            Set(ByVal value As String)
                If Me._Notes_count <> value Then
                    Me._Notes_count = value
                End If
            End Set
        End Property

        Public Property claimholdcnt As String
            Get
                Return Me._claimholdcnt
            End Get
            Set(ByVal value As String)
                If Me._claimholdcnt <> value Then
                    Me._claimholdcnt = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGrpRebind(ByVal GrpID As String) As System.Collections.Generic.IList(Of GroupRebind)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGrpRebind As New OracleDataAdapter
        Dim dsGrpRebind As New DataSet
        Dim l_GrpRebind As New GroupRebind
        Dim GroupRebindList As New System.Collections.Generic.List(Of GroupRebind)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_GrpRebind = New GroupRebind
            l_GrpRebind.ErrMsg = "Session Expired"
            GroupRebindList.Add(l_GrpRebind)
            Return GroupRebindList
        End If

        Try
            con.Open()
            query = " SELECT NVL2(grp_id, 1, 0)     grp_cnt " &
                " FROM  ( " &
                            " SELECT " &
                                        " g.grp_id " &
                                " FROM " &
                                        " groups g	 " &
                                " WHERE " &
                                        " 		EXISTS	( SELECT 1 " &
                                        "                 FROM " &
                                        " 				  hc_cred_info 	        hci  " &
                                        " 				  JOIN health_centers	hc	ON ( hci.hc_id = hc.hc_id ) " &
                                        " 				  WHERE " &
                                        " 					hc.grp_id = g.grp_id " &
                                        " 			  ) " &
                                        " 		OR " &
                                        " 		EXISTS	( SELECT 1 " &
                                        "                 FROM  " &
                                        " 				    prov_cred_info 	    pci  " &
                                        " 				    JOIN pm_resources	pr	ON ( pci.pm_res_id = pr.pm_res_id ) " &
                                        " 			  	  WHERE " &
                                        " 					pr.grp_id = g.grp_id " &
                                        " 			  ) " &
                                        " 		OR " &
                                        " 		EXISTS	( SELECT 1 " &
                                        "                 FROM  " &
                                        " 				    ath_trainer_cred_info 	atci  " &
                                        " 				    JOIN athletic_trainers	at	ON ( atci.ath_trainer_id = at.ath_trainer_id ) " &
                                        " 				  WHERE " &
                                        " 					at.grp_id = g.grp_id " &
                                        " 		      ) " &
                         " ) " &
                    " WHERE " &
                            " grp_id = " & GrpID


            cmd = New OracleCommand(query, con)
            daGrpRebind.SelectCommand = cmd
            daGrpRebind.Fill(dsGrpRebind)

            For Each dr As DataRow In dsGrpRebind.Tables(0).Rows
                l_GrpRebind = New GroupRebind
                l_GrpRebind.grp_cnt = dr("grp_cnt").ToString
                l_GrpRebind.ErrMsg = "SUCCESS"
                GroupRebindList.Add(l_GrpRebind)
            Next
        Catch ex As Exception
            l_GrpRebind = New GroupRebind
            l_GrpRebind.ErrMsg = ex.Message.Replace("""", "'")
            GroupRebindList.Add(l_GrpRebind)
        Finally
            dsGrpRebind.Clear()
            daGrpRebind.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return GroupRebindList
    End Function

    Public Class GroupRebind
        Private _grp_cnt As String
        Private _ErrMsg As String

        Public Property grp_cnt As String
            Get
                Return Me._grp_cnt
            End Get
            Set(ByVal value As String)
                If Me._grp_cnt <> value Then
                    Me._grp_cnt = value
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

    '' Facility

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFacility(ByVal GrpID As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Facility)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFacility As New OracleDataAdapter
        Dim dsFacility As New DataSet
        Dim l_Facility As New Facility
        Dim FacilityList As New System.Collections.Generic.List(Of Facility)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        sortExpression = If(sortExpression = String.Empty, " hc_name, dba_name, tin, npi, county, practice_location, remit_address, GrpRecordID, enrollhub_username, enrollhub_password", sortExpression)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Facility = New Facility
            l_Facility.ErrMsg = "Session Expired"
            FacilityList.Add(l_Facility)
            Return FacilityList
        End If

        For Each expression As GridFilterExpression In filterExpressionList
            If expression.FieldName = "tin" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(tin)"
                End If
            End If

            If expression.FieldName = "npi" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(npi)"
                End If
            End If

            If expression.FieldName = "county" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(county)"
                End If
            End If

            If expression.FieldName = "practice_location" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(practice_location)"
                End If
            End If

            If expression.FieldName = "notes" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(remit_address)"
                End If
            End If

            If expression.FieldName = "GrpRecordID" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(bcbs_tx_grp_record_id)"
                End If
            End If

            If expression.FieldName = "enrollhub_username" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(enrollhub_username)"
                End If
            End If

            If expression.FieldName = "enrollhub_password" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(enrollhub_password)"
                End If
            End If

            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp
                Else
                    l_filterExpression = " AND " + filterExp
                End If
            End If
        Next

        Try
            con.Open()
            query = " SELECT " &
                    " hci.hc_cred_info_id " &
                    " , hci.dba_name  " &
                    " , hci.enrollhub_username " &
                    " , hci.enrollhub_password  " &
                    " , hci.tin " &
                    " , hci.npi " &
                    " , hci.county " &
                    " , REPLACE(hci.practice_location,CHR(10),'</br>')   practice_location " &
                    " , REPLACE(hci.remit_address,CHR(10),'</br>')       remit_address " &
                    " , hci.hc_id " &
                    " , hc.hc_name " &
                    " , hci.bcbs_tx_grp_record_id                        GrpRecordID " &
                    " , hc.counseling_center_flag " &
                    " , hc.athletic_billing_center_flag " &
                    " , ( " &
                    " SELECT " &
                             " COUNT(*) " &
                    " FROM " &
                             "edi_car_clm_holds ecch " &
                    " WHERE " &
                           "ecch.grp_id = hc.grp_id " &
                           "AND ecch.hold_flag = 'Y' " &
                           "AND ecch.pm_ins_car_id IS NULL " &
                           "AND ( " &
                                    " (ecch.APPLICATION_NAME = 'ATHLETIC' AND hc.athletic_billing_center_flag = 'Y') " &
                                    " OR " &
                                    " (ecch.APPLICATION_NAME = 'COUNSEL' AND hc.COUNSELING_CENTER_FLAG = 'Y') " &
                                    " OR " &
                                    " (ecch.APPLICATION_NAME = 'HEALTH' AND hc.COUNSELING_CENTER_FLAG = 'N' AND hc.athletic_billing_center_flag = 'N')		" &
                                    " OR " &
                                    " (ecch.APPLICATION_NAME = 'ALL')		" &
                               " ) " &
                    " ) cnt " &
                " FROM  " &
                    " 	hc_cred_info	    hci " &
                    " 	JOIN health_centers	hc	ON ( hci.hc_id = hc.hc_id ) " &
                " WHERE " &
                    "  hc.grp_id = " & GrpID &
                    "  AND (hc.display_flag = 'Y' OR hc.athletic_billing_center_flag = 'Y')" &
                        l_filterExpression.ToUpper &
                 " ORDER BY " &
                    sortExpression

            cmd = New OracleCommand(query, con)
            daFacility.SelectCommand = cmd
            daFacility.Fill(dsFacility)

            For Each dr As DataRow In dsFacility.Tables(0).Rows
                l_Facility = New Facility
                l_Facility.hc_name = dr("hc_name").ToString
                l_Facility.hc_cred_info_id = dr("hc_cred_info_id").ToString
                l_Facility.dba_name = dr("dba_name").ToString
                l_Facility.tin = dr("tin").ToString
                l_Facility.npi = dr("npi").ToString
                l_Facility.county = dr("county").ToString
                l_Facility.practice_location = dr("practice_location").ToString
                l_Facility.remit_address = dr("remit_address").ToString
                l_Facility.enrollhub_username = dr("enrollhub_username").ToString
                l_Facility.enrollhub_password = dr("enrollhub_password").ToString
                l_Facility.GrpRecordID = dr("GrpRecordID").ToString
                l_Facility.hc_id = dr("hc_id").ToString
                l_Facility.counseling_center_flag = dr("counseling_center_flag").ToString
                l_Facility.athletic_billing_center_flag = dr("athletic_billing_center_flag").ToString
                l_Facility.cnt = dr("cnt").ToString
                l_Facility.ErrMsg = "SUCCESS"
                FacilityList.Add(l_Facility)
            Next
        Catch ex As Exception
            l_Facility = New Facility
            l_Facility.ErrMsg = ex.Message.Replace("""", "'")
            FacilityList.Add(l_Facility)
        Finally
            dsFacility.Clear()
            daFacility.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return FacilityList
    End Function

    Public Class Facility
        Private _hc_name As String
        Private _hc_cred_info_id As String
        Private _dba_name As String
        Private _tin As String
        Private _npi As String
        Private _county As String
        Private _practice_location As String
        Private _remit_address As String
        Private _enrollhub_username As String
        Private _enrollhub_password As String
        Private _GrpRecordID As String
        Private _hc_id As String
        Private _counseling_center_flag As String
        Private _athletic_billing_center_flag As String
        Private _cnt As String
        Private _ErrMsg As String

        Public Property hc_name As String
            Get
                Return Me._hc_name
            End Get
            Set(ByVal value As String)
                If Me._hc_name <> value Then
                    Me._hc_name = value
                End If
            End Set
        End Property

        Public Property hc_cred_info_id As String
            Get
                Return Me._hc_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._hc_cred_info_id <> value Then
                    Me._hc_cred_info_id = value
                End If
            End Set
        End Property

        Public Property dba_name As String
            Get
                Return Me._dba_name
            End Get
            Set(ByVal value As String)
                If Me._dba_name <> value Then
                    Me._dba_name = value
                End If
            End Set
        End Property

        Public Property tin As String
            Get
                Return Me._tin
            End Get
            Set(ByVal value As String)
                If Me._tin <> value Then
                    Me._tin = value
                End If
            End Set
        End Property

        Public Property npi As String
            Get
                Return Me._npi
            End Get
            Set(ByVal value As String)
                If Me._npi <> value Then
                    Me._npi = value
                End If
            End Set
        End Property

        Public Property county As String
            Get
                Return Me._county
            End Get
            Set(ByVal value As String)
                If Me._county <> value Then
                    Me._county = value
                End If
            End Set
        End Property

        Public Property practice_location As String
            Get
                Return Me._practice_location
            End Get
            Set(ByVal value As String)
                If Me._practice_location <> value Then
                    Me._practice_location = value
                End If
            End Set
        End Property

        Public Property remit_address As String
            Get
                Return Me._remit_address
            End Get
            Set(ByVal value As String)
                If Me._remit_address <> value Then
                    Me._remit_address = value
                End If
            End Set
        End Property

        Public Property enrollhub_username As String
            Get
                Return Me._enrollhub_username
            End Get
            Set(ByVal value As String)
                If Me._enrollhub_username <> value Then
                    Me._enrollhub_username = value
                End If
            End Set
        End Property

        Public Property enrollhub_password As String
            Get
                Return Me._enrollhub_password
            End Get
            Set(ByVal value As String)
                If Me._enrollhub_password <> value Then
                    Me._enrollhub_password = value
                End If
            End Set
        End Property

        Public Property GrpRecordID As String
            Get
                Return Me._GrpRecordID
            End Get
            Set(ByVal value As String)
                If Me._GrpRecordID <> value Then
                    Me._GrpRecordID = value
                End If
            End Set
        End Property

        Public Property hc_id As String
            Get
                Return Me._hc_id
            End Get
            Set(ByVal value As String)
                If Me._hc_id <> value Then
                    Me._hc_id = value
                End If
            End Set
        End Property

        Public Property counseling_center_flag As String
            Get
                Return Me._counseling_center_flag
            End Get
            Set(ByVal value As String)
                If Me._counseling_center_flag <> value Then
                    Me._counseling_center_flag = value
                End If
            End Set
        End Property

        Public Property athletic_billing_center_flag As String
            Get
                Return Me._athletic_billing_center_flag
            End Get
            Set(ByVal value As String)
                If Me._athletic_billing_center_flag <> value Then
                    Me._athletic_billing_center_flag = value
                End If
            End Set
        End Property

        Public Property cnt As String
            Get
                Return Me._cnt
            End Get
            Set(ByVal value As String)
                If Me._cnt <> value Then
                    Me._cnt = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function FacilitySave(ByVal hc_cred_info_id As String, ByVal mode As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String = ""
        Dim P_FacilityId, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                        " l_err_point	NUMBER := 0 ;" &
                         "       l_err_code  NUMBER ;    " &
                    " BEGIN " &
                        " IF :P_MODE = 'DELETE' THEN " &
                            " l_err_point := 1 ; " &
                               " DELETE FROM hc_cred_info WHERE hc_cred_info_id = :P_HC_CRED_INFO_ID ; " &
                        " END IF ; " &
                        " :P_MESSAGE := 'SUCCESS' ; " &
                    " EXCEPTION " &
                        " WHEN OTHERS THEN " &
                            " l_err_code := SQLCODE ; " &
                            " IF l_err_code = -2292 Then " &
                                " :P_MESSAGE := 'Facility cannot be deleted since it is used.';  " &
                                " RETURN ; " &
                            " END IF;  " &
                        " :P_MESSAGE := 'ERROR ' || l_err_point ||  ' IN MANAGE HC_CRED_INFO - ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                    " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_HC_CRED_INFO_ID", OracleType.Number, 10).Value = hc_cred_info_id
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + P_FacilityId.Value.ToString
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPayer(ByVal FacilityId As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Payer)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daPayer As New OracleDataAdapter
        Dim dsPayer As New DataSet
        Dim l_Payer As New Payer
        Dim PayerList As New System.Collections.Generic.List(Of Payer)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        sortExpression = If(sortExpression = String.Empty, " RemitAppDate, RemitAuthDate, ClaimsAppDate, ClaimsAuthDate, EftAppDate, EftAuthDate, DeniedDate, wf_carr_name", sortExpression)

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Payer = New Payer
            l_Payer.ErrMsg = "Session Expired"
            PayerList.Add(l_Payer)
            Return PayerList
        End If



        For Each expression As GridFilterExpression In filterExpressionList
            If expression.ColumnUniqueName = "RemitAppDate" Or expression.ColumnUniqueName = "RemitAuthDate" Or
                expression.ColumnUniqueName = "ClaimsAppDate" Or expression.ColumnUniqueName = "ClaimsAuthDate" Or
                expression.ColumnUniqueName = "EftAppDate" Or expression.ColumnUniqueName = "EftAuthDate" Or
                expression.ColumnUniqueName = "DeniedDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If

            If expression.FieldName = "RemitAppDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "remittance_applied_date"
                End If
            End If

            If expression.FieldName = "RemitAuthDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "remittance_authorized_date"
                End If
            End If

            If expression.FieldName = "ClaimsAppDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "claims_applied_date"
                End If
            End If

            If expression.FieldName = "ClaimsAuthDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "claims_authorized_date"
                End If
            End If
            If expression.FieldName = "EftAppDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "eft_applied_date"
                End If
            End If

            If expression.FieldName = "EftAuthDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "eft_authorized_date"
                End If
            End If

            If expression.FieldName = "DeniedDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "denied_date"
                End If
            End If

            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        Try
            con.Open()
            query = " SELECT " &
                    " hpci.hc_payer_cred_info_id " &
                    " , TO_CHAR(hpci.remittance_applied_date, 'MM-dd-yyyy')        RemitAppDate " &
                    " , hpci.remittance_applied_date " &
                    " , TO_CHAR(hpci.remittance_authorized_date, 'MM-dd-yyyy')     RemitAuthDate " &
                    " , hpci.remittance_authorized_date " &
                    " , TO_CHAR(hpci.claims_applied_date, 'MM-dd-yyyy')            ClaimsAppDate " &
                    " , hpci.claims_applied_date " &
                    " , TO_CHAR(hpci.claims_authorized_date, 'MM-dd-yyyy')         ClaimsAuthDate " &
                    " , hpci.claims_authorized_date " &
                    " , TO_CHAR(hpci.eft_applied_date, 'MM-dd-yyyy')               EftAppDate " &
                    " , hpci.eft_applied_date " &
                    " , TO_CHAR(hpci.eft_authorized_date, 'MM-dd-yyyy')            EftAuthDate " &
                    " , hpci.eft_authorized_date " &
                    " , TO_CHAR(hpci.denied_date, 'MM-dd-yyyy')                    DeniedDate " &
                    " , hpci.denied_date " &
                    " , wfc.wf_carr_id " &
                    " , wfc.wf_carr_code " &
                    " , wfc.wf_carr_name " &
                " FROM " &
                    " hc_cred_info                      hci " &
                    " JOIN hc_payer_cred_info	        hpci    ON  ( hpci.hc_cred_info_id = hci.hc_cred_info_id ) " &
                    " JOIN wf_carriers	                wfc	    ON  ( hpci.wf_carr_id = wfc.wf_carr_id ) " &
                " WHERE " &
                    " hpci.hc_cred_info_id = " & FacilityId &
                     l_filterExpression.ToUpper &
                " ORDER BY " &
                    sortExpression

            cmd = New OracleCommand(query, con)
            daPayer.SelectCommand = cmd
            daPayer.Fill(dsPayer)

            For Each dr As DataRow In dsPayer.Tables(0).Rows
                l_Payer = New Payer
                l_Payer.hc_payer_cred_info_id = dr("hc_payer_cred_info_id").ToString
                l_Payer.RemitAppDate = dr("RemitAppDate").ToString
                l_Payer.RemitAuthDate = dr("RemitAuthDate").ToString
                l_Payer.ClaimsAppDate = dr("ClaimsAppDate").ToString
                l_Payer.ClaimsAuthDate = dr("ClaimsAuthDate").ToString
                l_Payer.EftAppDate = dr("EftAppDate").ToString
                l_Payer.EftAuthDate = dr("EftAuthDate").ToString
                l_Payer.DeniedDate = dr("DeniedDate").ToString
                l_Payer.wf_carr_id = dr("wf_carr_id").ToString
                l_Payer.wf_carr_code = dr("wf_carr_code").ToString
                l_Payer.wf_carr_name = dr("wf_carr_name").ToString
                l_Payer.ErrMsg = "SUCCESS"
                PayerList.Add(l_Payer)
            Next
        Catch ex As Exception
            l_Payer = New Payer
            l_Payer.ErrMsg = ex.Message.Replace("""", "'")
            PayerList.Add(l_Payer)
        Finally
            dsPayer.Clear()
            daPayer.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return PayerList
    End Function

    Public Class Payer
        Private _hc_payer_cred_info_id As String
        Private _RemitAppDate As String
        Private _RemitAuthDate As String
        Private _ClaimsAppDate As String
        Private _ClaimsAuthDate As String
        Private _EftAppDate As String
        Private _EftAuthDate As String
        Private _DeniedDate As String
        Private _wf_carr_id As String
        Private _wf_carr_code As String
        Private _wf_carr_name As String
        Private _ErrMsg As String

        Public Property hc_payer_cred_info_id As String
            Get
                Return Me._hc_payer_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._hc_payer_cred_info_id <> value Then
                    Me._hc_payer_cred_info_id = value
                End If
            End Set
        End Property

        Public Property RemitAppDate As String
            Get
                Return Me._RemitAppDate
            End Get
            Set(ByVal value As String)
                If Me._RemitAppDate <> value Then
                    Me._RemitAppDate = value
                End If
            End Set
        End Property

        Public Property RemitAuthDate As String
            Get
                Return Me._RemitAuthDate
            End Get
            Set(ByVal value As String)
                If Me._RemitAuthDate <> value Then
                    Me._RemitAuthDate = value
                End If
            End Set
        End Property

        Public Property ClaimsAppDate As String
            Get
                Return Me._ClaimsAppDate
            End Get
            Set(ByVal value As String)
                If Me._ClaimsAppDate <> value Then
                    Me._ClaimsAppDate = value
                End If
            End Set
        End Property

        Public Property ClaimsAuthDate As String
            Get
                Return Me._ClaimsAuthDate
            End Get
            Set(ByVal value As String)
                If Me._ClaimsAuthDate <> value Then
                    Me._ClaimsAuthDate = value
                End If
            End Set
        End Property

        Public Property EftAppDate As String
            Get
                Return Me._EftAppDate
            End Get
            Set(ByVal value As String)
                If Me._EftAppDate <> value Then
                    Me._EftAppDate = value
                End If
            End Set
        End Property

        Public Property EftAuthDate As String
            Get
                Return Me._EftAuthDate
            End Get
            Set(ByVal value As String)
                If Me._EftAuthDate <> value Then
                    Me._EftAuthDate = value
                End If
            End Set
        End Property

        Public Property DeniedDate As String
            Get
                Return Me._DeniedDate
            End Get
            Set(ByVal value As String)
                If Me._DeniedDate <> value Then
                    Me._DeniedDate = value
                End If
            End Set
        End Property

        Public Property wf_carr_id As String
            Get
                Return Me._wf_carr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_id <> value Then
                    Me._wf_carr_id = value
                End If
            End Set
        End Property

        Public Property wf_carr_code As String
            Get
                Return Me._wf_carr_code
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_code <> value Then
                    Me._wf_carr_code = value
                End If
            End Set
        End Property

        Public Property wf_carr_name As String
            Get
                Return Me._wf_carr_name
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_name <> value Then
                    Me._wf_carr_name = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function PayerSave(ByVal hc_payer_cred_info_id As String, ByVal mode As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String = ""
        Dim P_PayerId, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                    " l_err_point	NUMBER := 0 ;" &
                " BEGIN " &
                    " IF :P_MODE = 'DELETE' THEN " &
                        " l_err_point := 1 ; " &
                        " DELETE FROM hc_payer_cred_info WHERE hc_payer_cred_info_id = :P_HC_PAYER_CRED_INFO_ID ; " &
                    " END IF ; " &
               " :P_MESSAGE := 'SUCCESS' ; " &
                " Exception " &
                    " WHEN OTHERS THEN " &
                        " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE HC_PAYER_CRED_INFO - ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_HC_PAYER_CRED_INFO_ID", OracleType.Number, 10).Value = hc_payer_cred_info_id
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + P_PayerId.Value.ToString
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
    Public Shared Function GetProvider(ByVal hf_cred_info_id As String, ByVal hc_id As String, ByVal display_flag As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Provider)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_provider As New Provider
        Dim ProviderList As New System.Collections.Generic.List(Of Provider)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim l_where As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_provider = New Provider
            l_provider.ErrMsg = "Session Expired"
            ProviderList.Add(l_provider)
            Return ProviderList
        End If

        sortExpression = " ORDER BY " + If(sortExpression = String.Empty, " last_name, first_name, pm_res_name, title, specialty, npi, caqh_id, caqh_username, caqh_password, caqh_reattestation_date, status, next_reattestation_date, added_date, term_date, taxonomy, cred_start_date, bcbs_tx_ind_prov_id, med_licence_number, med_licence_exp_dt, dea_number, dea_exp_dt, csr_licence_number, csr_licence_exp_dt", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList

            If expression.FieldName = "title" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(title)"
                End If
            End If

            If expression.FieldName = "pm_res_name" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(pm_res_name)"
                End If
            End If

            If expression.FieldName = "npi" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(npi)"
                End If
            End If

            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " And " + filterExp
                Else
                    l_filterExpression = " And " + filterExp
                End If
            End If
        Next

        If display_flag = "N" Then
            l_where = " AND pr.display_flag = 'Y'"
        End If

        Try
            con.Open()

            query = " SELECT " &
                    "       q.* " &
                    "       , ROW_NUMBER() OVER ( " & sortExpression & " )  " &
                    " FROM (        " &
                            " SELECT " &
                                    " pci.prov_cred_info_id " &
                                    " , pci.last_name " &
                                    " , pci.first_name " &
                                    " , pci.title " &
                                    " , pci.specialty " &
                                    " , pci.npi " &
                                    " , pci.caqh_id " &
                                    " , pci.caqh_username " &
                                    " , pci.caqh_password " &
                                    " , TO_CHAR(pci.caqh_reattestation_date, 'MM-dd-yyyy')      caqh_reattestation_date " &
                                    " , pci.status " &
                                    " , TO_CHAR(pci.next_reattestation_date ,'MM-dd-yyyy' )     next_reattestation_date " &
                                    " , REPLACE(pci.notes,CHR(10),'</br>')                      notes " &
                                    " , TO_CHAR(pci.added_date, 'MM-dd-yyyy')                   added_date             " &
                                    " , TO_CHAR(pci.term_date,'MM-dd-yyyy' )                    term_date " &
                                    " , pci.taxonomy " &
                                    " , pci.pm_res_id " &
                                    " , pci.bcbs_tx_ind_prov_id " &
                                    " , TO_CHAR(pci.cred_start_date, 'MM-dd-yyyy' )             cred_start_date " &
                                    " , pm_pkg.get_resource_name(pci.pm_res_id)                 pm_res_name " &
                                    " , pci.med_licence_number                                  med_licence_number " &
                                    " , TO_CHAR(pci.med_licence_exp_dt , 'MM-dd-yyyy' )         med_licence_exp_dt " &
                                    " , pci.dea_number                                          dea_number" &
                                    " , TO_CHAR(pci.dea_exp_dt , 'MM-dd-yyyy' )                 dea_exp_dt" &
                                    " , pci.csr_licence_number                                  csr_licence_number  " &
                                    " , TO_CHAR(pci.csr_licence_exp_dt , 'MM-dd-yyyy' )         csr_licence_exp_dt" &
                                    " , pr.display_flag " &
                                " FROM " &
                                    " prov_cred_info     pci " &
                                    " JOIN pm_resources  pr     ON  ( pci.pm_res_id = pr.pm_res_id ) " &
                                " WHERE  " &
                                    " pci.hc_cred_info_id = " & hf_cred_info_id &
                                    l_where &
                                    " AND EXISTS ( SELECT 1 FROM pm_prov_facility_lookup WHERE pm_res_id = pci.pm_res_id AND hc_id = " & hc_id & " )" &
                            " ) q " &
                    " WHERE " &
                           " 1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_provider = New Provider
                l_provider.prov_cred_info_id = dr("prov_cred_info_id").ToString
                l_provider.last_name = dr("last_name").ToString
                l_provider.first_name = dr("first_name").ToString
                l_provider.title = dr("title").ToString
                l_provider.specialty = dr("specialty").ToString
                l_provider.npi = dr("npi").ToString
                l_provider.caqh_id = dr("caqh_id").ToString
                l_provider.caqh_username = dr("caqh_username").ToString
                l_provider.caqh_password = dr("caqh_password").ToString
                l_provider.caqh_reattestation_date = dr("caqh_reattestation_date").ToString
                l_provider.status = dr("status").ToString
                l_provider.next_reattestation_date = dr("next_reattestation_date").ToString
                l_provider.notes = dr("notes").ToString
                l_provider.added_date = dr("added_date").ToString
                l_provider.term_date = dr("term_date").ToString
                l_provider.taxonomy = dr("taxonomy").ToString
                l_provider.pm_res_id = dr("pm_res_id").ToString
                l_provider.bcbs_tx_ind_prov_id = dr("bcbs_tx_ind_prov_id").ToString
                l_provider.cred_start_date = dr("cred_start_date").ToString
                l_provider.pm_res_name = dr("pm_res_name").ToString
                l_provider.med_licence_number = dr("med_licence_number").ToString
                l_provider.med_licence_exp_dt = dr("med_licence_exp_dt").ToString
                l_provider.dea_number = dr("dea_number").ToString
                l_provider.dea_exp_dt = dr("dea_exp_dt").ToString
                l_provider.csr_licence_number = dr("csr_licence_number").ToString
                l_provider.csr_licence_exp_dt = dr("csr_licence_exp_dt").ToString
                l_provider.display_flag = dr("display_flag").ToString
                l_provider.ErrMsg = "SUCCESS"
                ProviderList.Add(l_provider)
            Next
        Catch ex As Exception
            l_provider = New Provider
            l_provider.ErrMsg = ex.Message.Replace("""", "'")
            ProviderList.Add(l_provider)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return ProviderList
    End Function

    Public Class Provider
        Private _prov_cred_info_id As String
        Private _last_name As String
        Private _first_name As String
        Private __title As String
        Private _specialty As String
        Private _npi As String
        Private _caqh_id As String
        Private _caqh_username As String
        Private _caqh_password As String
        Private _caqh_reattestation_date As String
        Private _status As String
        Private _next_reattestation_date As String
        Private _notes As String
        Private _added_date As String
        Private _term_date As String
        Private _taxonomy As String
        Private _pm_res_id As String
        Private _bcbs_tx_ind_prov_id As String
        Private _cred_start_date As String
        Private _pm_res_name As String
        Private _med_licence_number As String
        Private _med_licence_exp_dt As String
        Private _dea_number As String
        Private _dea_exp_dt As String
        Private _csr_licence_number As String
        Private _csr_licence_exp_dt As String
        Private _display_flag As String
        Private _ErrMsg As String

        Public Property prov_cred_info_id As String
            Get
                Return Me._prov_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._prov_cred_info_id <> value Then
                    Me._prov_cred_info_id = value
                End If
            End Set
        End Property

        Public Property last_name As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property title As String
            Get
                Return Me.__title
            End Get
            Set(ByVal value As String)
                If Me.__title <> value Then
                    Me.__title = value
                End If
            End Set
        End Property

        Public Property specialty As String
            Get
                Return Me._specialty
            End Get
            Set(ByVal value As String)
                If Me._specialty <> value Then
                    Me._specialty = value
                End If
            End Set
        End Property

        Public Property npi As String
            Get
                Return Me._npi
            End Get
            Set(ByVal value As String)
                If Me._npi <> value Then
                    Me._npi = value
                End If
            End Set
        End Property

        Public Property caqh_id As String
            Get
                Return Me._caqh_id
            End Get
            Set(ByVal value As String)
                If Me._caqh_id <> value Then
                    Me._caqh_id = value
                End If
            End Set
        End Property

        Public Property caqh_username As String
            Get
                Return Me._caqh_username
            End Get
            Set(ByVal value As String)
                If Me._caqh_username <> value Then
                    Me._caqh_username = value
                End If
            End Set
        End Property

        Public Property caqh_password As String
            Get
                Return Me._caqh_password
            End Get
            Set(ByVal value As String)
                If Me._caqh_password <> value Then
                    Me._caqh_password = value
                End If
            End Set
        End Property

        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property caqh_reattestation_date As String
            Get
                Return Me._caqh_reattestation_date
            End Get
            Set(ByVal value As String)
                If Me._caqh_reattestation_date <> value Then
                    Me._caqh_reattestation_date = value
                End If
            End Set
        End Property

        Public Property next_reattestation_date As String
            Get
                Return Me._next_reattestation_date
            End Get
            Set(ByVal value As String)
                If Me._next_reattestation_date <> value Then
                    Me._next_reattestation_date = value
                End If
            End Set
        End Property

        Public Property notes As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property added_date As String
            Get
                Return Me._added_date
            End Get
            Set(ByVal value As String)
                If Me._added_date <> value Then
                    Me._added_date = value
                End If
            End Set
        End Property

        Public Property term_date As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property

        Public Property taxonomy As String
            Get
                Return Me._taxonomy
            End Get
            Set(ByVal value As String)
                If Me._taxonomy <> value Then
                    Me._taxonomy = value
                End If
            End Set
        End Property

        Public Property pm_res_id As String
            Get
                Return Me._pm_res_id
            End Get
            Set(ByVal value As String)
                If Me._pm_res_id <> value Then
                    Me._pm_res_id = value
                End If
            End Set
        End Property

        Public Property bcbs_tx_ind_prov_id As String
            Get
                Return Me._bcbs_tx_ind_prov_id
            End Get
            Set(ByVal value As String)
                If Me._bcbs_tx_ind_prov_id <> value Then
                    Me._bcbs_tx_ind_prov_id = value
                End If
            End Set
        End Property

        Public Property cred_start_date As String
            Get
                Return Me._cred_start_date
            End Get
            Set(ByVal value As String)
                If Me._cred_start_date <> value Then
                    Me._cred_start_date = value
                End If
            End Set
        End Property

        Public Property pm_res_name As String
            Get
                Return Me._pm_res_name
            End Get
            Set(ByVal value As String)
                If Me._pm_res_name <> value Then
                    Me._pm_res_name = value
                End If
            End Set
        End Property

        Public Property med_licence_number As String
            Get
                Return Me._med_licence_number
            End Get
            Set(ByVal value As String)
                If Me._med_licence_number <> value Then
                    Me._med_licence_number = value
                End If
            End Set
        End Property

        Public Property med_licence_exp_dt As String
            Get
                Return Me._med_licence_exp_dt
            End Get
            Set(ByVal value As String)
                If Me._med_licence_exp_dt <> value Then
                    Me._med_licence_exp_dt = value
                End If
            End Set
        End Property

        Public Property dea_number As String
            Get
                Return Me._dea_number
            End Get
            Set(ByVal value As String)
                If Me._dea_number <> value Then
                    Me._dea_number = value
                End If
            End Set
        End Property


        Public Property dea_exp_dt As String
            Get
                Return Me._dea_exp_dt
            End Get
            Set(ByVal value As String)
                If Me._dea_exp_dt <> value Then
                    Me._dea_exp_dt = value
                End If
            End Set
        End Property

        Public Property csr_licence_number As String
            Get
                Return Me._csr_licence_number
            End Get
            Set(ByVal value As String)
                If Me._csr_licence_number <> value Then
                    Me._csr_licence_number = value
                End If
            End Set
        End Property

        Public Property csr_licence_exp_dt As String
            Get
                Return Me._csr_licence_exp_dt
            End Get
            Set(ByVal value As String)
                If Me._csr_licence_exp_dt <> value Then
                    Me._csr_licence_exp_dt = value
                End If
            End Set
        End Property

        Public Property display_flag As String
            Get
                Return Me._display_flag
            End Get
            Set(ByVal value As String)
                If Me._display_flag <> value Then
                    Me._display_flag = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function ProviderSave(ByVal prov_cred_info_id As String, ByVal mode As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String = ""
        Dim P_ProviderId, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                " l_err_point	NUMBER := 0 ; " &
                  "       l_err_code  NUMBER ;    " &
            " BEGIN " &
                " IF :P_MODE = 'DELETE' THEN " &
                    " l_err_point := 1 ; " &
                    " DELETE FROM prov_cred_info WHERE prov_cred_info_id = :P_PROV_CRED_INFO_ID ; " &
                " END IF ; " &
                " :P_MESSAGE := 'SUCCESS' ; " &
            " EXCEPTION " &
                " WHEN OTHERS THEN " &
                "           l_err_code := SQLCODE ; " &
                "           IF l_err_code = -2292 THEN " &
                "               :P_MESSAGE := 'Provider cannot be deleted since it is used.';  " &
                "               RETURN ; " &
                "           END IF;  " &
                    " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE PROV_CRED_INFO - ' || SQLERRM ; " &
                    " ROLLBACK ; " &
            " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_PROV_CRED_INFO_ID", OracleType.Number, 10).Value = prov_cred_info_id
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + P_ProviderId.Value.ToString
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

    '' Network

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetNetwork(ByVal ProviderId As String, ByVal TrainerId As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Network)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_Network As New Network
        Dim NetworkList As New System.Collections.Generic.List(Of Network)
        Dim l_connstr As New ConnString
        Dim query As String = String.Empty
        Dim l_filterExpression As String = ""
        Dim filterExp As String
        Dim l_where As String = ""


        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Network = New Network
            l_Network.ErrMsg = "Session Expired"
            NetworkList.Add(l_Network)
            Return NetworkList
        End If

        sortExpression = If(sortExpression = String.Empty, " wf_carr_name, network_status, effective_date, term_date", sortExpression)

        If ProviderId <> "" Then
            l_where = " pcci.prov_cred_info_id = " & ProviderId
        Else
            l_where = " pcci.ath_tra_cred_info_id  = " & TrainerId
        End If


        For Each expression As GridFilterExpression In filterExpressionList
            If expression.ColumnUniqueName = "effective_date" Or expression.ColumnUniqueName = "term_date" Then
                If expression.FieldValue <> "" Then
                    expression.FieldValue = Format(Convert.ToDateTime(expression.FieldValue), "dd-MMM-yyyy")
                End If
            End If
            If expression.FieldName = "network_status" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(network_status)"
                End If
            End If

            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExp
                Else
                    l_filterExpression = " AND " + filterExp
                End If
            End If
        Next

        Try
            con.Open()

            query = "SELECT " &
                        " pcci.prov_cred_info_id" &
                        " , pcci.prov_carr_cred_info_id " &
                        " , pcci.network_status " &
                        " , TO_CHAR(pcci.effective_date, 'MM-dd-yyyy')                                              effective_date" &
                        " , pcci.effective_date                                                                     EffDate" &
                        " , TO_CHAR(pcci.term_date, 'MM-dd-yyyy')                                                   term_date" &
                        " , pcci.term_date                                                                          TermDate" &
                        " , wfc.wf_carr_id " &
                        " , wfc.wf_carr_name " &
                        " , wfc.wf_carr_code " &
                        " , wf_pkg.get_wf_cred_not_cnt(pcci.prov_cred_info_id, pcci.prov_carr_cred_info_id, NULL, NULL)                               prov_notes_cnt " &
                         " , wf_pkg.get_wf_cred_not_cnt(NULL, pcci.prov_carr_cred_info_id, NULL, pcci.ath_tra_cred_info_id)                           ath_notes_cnt " &
                        " , pcci.ath_tra_cred_info_id " &
                " FROM  " &
                         " prov_carr_cred_info    pcci     " &
                         " JOIN wf_carriers 	  wfc     ON  (pcci.wf_carr_id = wfc.wf_carr_id)	 " &
                " WHERE " &
                            l_where &
                            l_filterExpression.ToUpper &
                " ORDER BY " &
                           sortExpression

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_Network = New Network
                l_Network.prov_cred_info_id = dr("prov_cred_info_id").ToString
                l_Network.prov_carr_cred_info_id = dr("prov_carr_cred_info_id").ToString
                l_Network.network_status = dr("network_status").ToString
                l_Network.effective_date = dr("effective_date").ToString
                l_Network.EffDate = dr("EffDate").ToString
                l_Network.term_date = dr("term_date").ToString
                l_Network.TermDate = dr("TermDate").ToString
                l_Network.wf_carr_id = dr("wf_carr_id").ToString
                l_Network.wf_carr_name = dr("wf_carr_name").ToString
                l_Network.wf_carr_code = dr("wf_carr_code").ToString
                l_Network.prov_notes_cnt = dr("prov_notes_cnt").ToString
                l_Network.ath_notes_cnt = dr("ath_notes_cnt").ToString
                l_Network.ErrMsg = "SUCCESS"
                NetworkList.Add(l_Network)
            Next
        Catch ex As Exception
            l_Network = New Network
            l_Network.ErrMsg = ex.Message.Replace("""", "'")
            NetworkList.Add(l_Network)
        Finally
            da.Dispose()
            ds.Clear()
            cmd.Dispose()
            con.Close()
        End Try
        Return NetworkList
    End Function

    Public Class Network
        Private _prov_cred_info_id As String
        Private _prov_carr_cred_info_id As String
        Private _network_status As String
        Private _effective_date As String
        Private _EffDate As String
        Private _term_date As String
        Private _TermDate As String
        Private _wf_carr_id As String
        Private _wf_carr_name As String
        Private _wf_carr_code As String
        Private _prov_notes_cnt As String
        Private _ath_notes_cnt As String
        Private _ErrMsg As String

        Public Property prov_cred_info_id() As String
            Get
                Return Me._prov_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._prov_cred_info_id <> value Then
                    Me._prov_cred_info_id = value
                End If
            End Set
        End Property

        Public Property prov_carr_cred_info_id() As String
            Get
                Return Me._prov_carr_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._prov_carr_cred_info_id <> value Then
                    Me._prov_carr_cred_info_id = value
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

        Public Property network_status() As String
            Get
                Return Me._network_status
            End Get
            Set(ByVal value As String)
                If Me._network_status <> value Then
                    Me._network_status = value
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

        Public Property term_date() As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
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

        Public Property wf_carr_id() As String
            Get
                Return Me._wf_carr_id
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_id <> value Then
                    Me._wf_carr_id = value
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

        Public Property wf_carr_code() As String
            Get
                Return Me._wf_carr_code
            End Get
            Set(ByVal value As String)
                If Me._wf_carr_code <> value Then
                    Me._wf_carr_code = value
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function NetworkSave(ByVal prov_carr_cred_info_id As String, ByVal mode As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String = ""
        Dim P_NetworkId, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                    " l_err_point	NUMBER := 0 ; " &
                " BEGIN " &
                     " IF :P_MODE = 'DELETE' THEN " &
                          " l_err_point := 1 ; " &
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
            cmd.Parameters.Add("P_PROV_CARR_CRED_INFO_ID", OracleType.Number, 10).Value = prov_carr_cred_info_id
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + P_NetworkId.Value.ToString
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

    '' Trainer

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetTrainer(ByVal hc_cred_info_id As String, ByVal display_flag As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Trainer)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daTrainer As New OracleDataAdapter
        Dim dsTrainer As New DataSet
        Dim l_Trainer As New Trainer
        Dim TrainerList As New System.Collections.Generic.List(Of Trainer)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String
        Dim l_where As String = ""

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Trainer = New Trainer
            l_Trainer.ErrMsg = "Session Expired"
            TrainerList.Add(l_Trainer)
            Return TrainerList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " last_name, first_name, title, specialty, npi, softcare_detail_report, added_date, licence_number, expiry_date, caqh_id, caqh_username, caqh_password, status, caqh_reattestation_date, next_reattestation_date, term_date", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList

            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression
                Else
                    l_filterExpression = " And " + filterExp
                End If
            End If

        Next

        If display_flag = "N" Then
            l_where = " AND at.display_flag = 'Y' "
        End If

        Try
            con.Open()
            query = " SELECT                                                " &
                    "       q.*                                             " &
                    "       , ROW_NUMBER() OVER ( " & sortExpression & " )  " &
                    " FROM (        " &
                    "   SELECT " &
                    "       atci.ath_tra_cred_info_id " &
                    "       , atci.last_name " &
                    "       , atci.first_name " &
                    "       , atci.title " &
                    "       , atci.specialty " &
                    "       , atci.npi " &
                    "       , atci.softcare_detail_report " &
                    "       , TO_CHAR(atci.added_date, 'MM-dd-yyyy')    added_date " &
                    "       , at.first_name || ' ' || at.last_name      ath_train_name " &
                    "       , at.ath_trainer_id " &
                    "       , atci.licence_number" &
                    "       , TO_CHAR(atci.expiry_date,'MM-dd-yyyy')    expiry_date " &
                    "       , atci.caqh_id " &
                    "       , atci.caqh_username " &
                    "       , atci.caqh_password " &
                    "       , atci.status " &
                    "       , TO_CHAR(atci.caqh_reattestation_date,'MM-dd-yyyy')    caqh_reattestation_date " &
                    "       , TO_CHAR(atci.next_reattestation_date,'MM-dd-yyyy')    next_reattestation_date " &
                     "       , TO_CHAR(atci.term_date, 'MM-dd-yyyy')    term_date " &
                    "       , at.display_flag " &
                    "       , atci.notes " &
                    "   FROM " &
                    "       ath_trainer_cred_info  atci " &
                    "       JOIN athletic_trainers  at ON (atci.ath_trainer_id = at.ath_trainer_id) " &
                    "       JOIN hc_cred_info       hci ON (hci.hc_cred_info_id = atci.hc_cred_info_id) " &
                    "       JOIN health_centers     hc  ON (hc.hc_id = hci.hc_id) " &
                    "   WHERE " &
                    "       atci.hc_cred_info_id= " & hc_cred_info_id &
                    "       AND hc.athletic_billing_center_flag = 'Y' " &
                    "       AND at.certified_trainer_flag = 'Y' " & l_where &
                    "       ) q " &
                    " WHERE " &
                    "   1 = 1 " & l_filterExpression.ToUpper

            cmd = New OracleCommand(query, con)
            daTrainer.SelectCommand = cmd
            daTrainer.Fill(dsTrainer)

            For Each dr As DataRow In dsTrainer.Tables(0).Rows
                l_Trainer = New Trainer
                l_Trainer.ath_tra_cred_info_id = dr("ath_tra_cred_info_id").ToString
                l_Trainer.last_name = dr("last_name").ToString
                l_Trainer.first_name = dr("first_name").ToString
                l_Trainer.title = dr("title").ToString
                l_Trainer.specialty = dr("specialty").ToString
                l_Trainer.npi = dr("npi").ToString
                l_Trainer.softcare_detail_report = dr("softcare_detail_report").ToString
                l_Trainer.added_date = dr("added_date").ToString
                l_Trainer.ath_train_name = dr("ath_train_name").ToString
                l_Trainer.ath_trainer_id = dr("ath_trainer_id").ToString
                l_Trainer.expiry_date = dr("expiry_date").ToString
                l_Trainer.licence_number = dr("licence_number").ToString
                l_Trainer.caqh_id = dr("caqh_id").ToString
                l_Trainer.caqh_username = dr("caqh_username").ToString
                l_Trainer.caqh_password = dr("caqh_password").ToString
                l_Trainer.status = dr("status").ToString
                l_Trainer.caqh_reattestation_date = dr("caqh_reattestation_date").ToString
                l_Trainer.next_reattestation_date = dr("next_reattestation_date").ToString
                l_Trainer.term_date = dr("term_date").ToString
                l_Trainer.display_flag = dr("display_flag").ToString
                l_Trainer.notes = dr("notes").ToString
                l_Trainer.ErrMsg = "SUCCESS"
                TrainerList.Add(l_Trainer)
            Next
        Catch ex As Exception
            l_Trainer = New Trainer
            l_Trainer.ErrMsg = ex.Message.Replace("""", "'")
            TrainerList.Add(l_Trainer)
        Finally
            dsTrainer.Clear()
            daTrainer.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return TrainerList
    End Function

    Public Class Trainer
        Private _ath_tra_cred_info_id As String
        Private _last_name As String
        Private _first_name As String
        Private _title As String
        Private _specialty As String
        Private _npi As String
        Private _softcare_detail_report As String
        Private _added_date As String
        Private _ath_train_name As String
        Private _ath_trainer_id As String
        Private _licence_number As String
        Private _expiry_date As String
        Private _ErrMsg As String
        Private _caqh_id As String
        Private _caqh_username As String
        Private _caqh_password As String
        Private _status As String
        Private _caqh_reattestation_date As String
        Private _next_reattestation_date As String
        Private _term_date As String
        Private _display_flag As String
        Private _notes As String

        Public Property ath_tra_cred_info_id As String
            Get
                Return Me._ath_tra_cred_info_id
            End Get
            Set(ByVal value As String)
                If Me._ath_tra_cred_info_id <> value Then
                    Me._ath_tra_cred_info_id = value
                End If
            End Set
        End Property

        Public Property last_name As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
                End If
            End Set
        End Property

        Public Property first_name As String
            Get
                Return Me._first_name
            End Get
            Set(ByVal value As String)
                If Me._first_name <> value Then
                    Me._first_name = value
                End If
            End Set
        End Property

        Public Property title As String
            Get
                Return Me._title
            End Get
            Set(ByVal value As String)
                If Me._title <> value Then
                    Me._title = value
                End If
            End Set
        End Property

        Public Property specialty As String
            Get
                Return Me._specialty
            End Get
            Set(ByVal value As String)
                If Me._specialty <> value Then
                    Me._specialty = value
                End If
            End Set
        End Property

        Public Property npi As String
            Get
                Return Me._npi
            End Get
            Set(ByVal value As String)
                If Me._npi <> value Then
                    Me._npi = value
                End If
            End Set
        End Property

        Public Property softcare_detail_report As String
            Get
                Return Me._softcare_detail_report
            End Get
            Set(ByVal value As String)
                If Me._softcare_detail_report <> value Then
                    Me._softcare_detail_report = value
                End If
            End Set
        End Property

        Public Property added_date As String
            Get
                Return Me._added_date
            End Get
            Set(ByVal value As String)
                If Me._added_date <> value Then
                    Me._added_date = value
                End If
            End Set
        End Property

        Public Property ath_train_name As String
            Get
                Return Me._ath_train_name
            End Get
            Set(ByVal value As String)
                If Me._ath_train_name <> value Then
                    Me._ath_train_name = value
                End If
            End Set
        End Property

        Public Property ath_trainer_id As String
            Get
                Return Me._ath_trainer_id
            End Get
            Set(ByVal value As String)
                If Me._ath_trainer_id <> value Then
                    Me._ath_trainer_id = value
                End If
            End Set
        End Property

        Public Property expiry_date As String
            Get
                Return Me._expiry_date
            End Get
            Set(ByVal value As String)
                If Me._expiry_date <> value Then
                    Me._expiry_date = value
                End If
            End Set
        End Property

        Public Property licence_number As String
            Get
                Return Me._licence_number
            End Get
            Set(ByVal value As String)
                If Me._licence_number <> value Then
                    Me._licence_number = value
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

        Public Property caqh_id As String
            Get
                Return Me._caqh_id
            End Get
            Set(ByVal value As String)
                If Me._caqh_id <> value Then
                    Me._caqh_id = value
                End If
            End Set
        End Property

        Public Property caqh_username As String
            Get
                Return Me._caqh_username
            End Get
            Set(ByVal value As String)
                If Me._caqh_username <> value Then
                    Me._caqh_username = value
                End If
            End Set
        End Property

        Public Property caqh_password As String
            Get
                Return Me._caqh_password
            End Get
            Set(ByVal value As String)
                If Me._caqh_password <> value Then
                    Me._caqh_password = value
                End If
            End Set
        End Property

        Public Property status As String
            Get
                Return Me._status
            End Get
            Set(ByVal value As String)
                If Me._status <> value Then
                    Me._status = value
                End If
            End Set
        End Property

        Public Property caqh_reattestation_date As String
            Get
                Return Me._caqh_reattestation_date
            End Get
            Set(ByVal value As String)
                If Me._caqh_reattestation_date <> value Then
                    Me._caqh_reattestation_date = value
                End If
            End Set
        End Property

        Public Property next_reattestation_date As String
            Get
                Return Me._next_reattestation_date
            End Get
            Set(ByVal value As String)
                If Me._next_reattestation_date <> value Then
                    Me._next_reattestation_date = value
                End If
            End Set
        End Property

        Public Property notes As String
            Get
                Return Me._notes
            End Get
            Set(ByVal value As String)
                If Me._notes <> value Then
                    Me._notes = value
                End If
            End Set
        End Property

        Public Property term_date As String
            Get
                Return Me._term_date
            End Get
            Set(ByVal value As String)
                If Me._term_date <> value Then
                    Me._term_date = value
                End If
            End Set
        End Property
        Public Property display_flag As String
            Get
                Return Me._display_flag
            End Get
            Set(ByVal value As String)
                If Me._display_flag <> value Then
                    Me._display_flag = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function TrainerSave(ByVal ath_tra_cred_info_id As String, ByVal mode As String) As String
        Dim l_sqlconstr As New ConnString
        Dim con As New OracleConnection(l_sqlconstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result = "SUCCESS"
        Dim query As String = ""
        Dim P_TrainerId, ErrMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            query = " DECLARE " &
                    " l_err_point	NUMBER := 0 ; " &
                " BEGIN " &
                       " IF :P_MODE = 'DELETE' THEN " &
                           " l_err_point := 1 ; " &
                                   " DELETE FROM ath_trainer_cred_info WHERE ath_tra_cred_info_id = :P_ATH_TRA_CRED_INFO_ID ; " &
                       " END IF ; " &
                       " :P_MESSAGE := 'SUCCESS' ; " &
                " EXCEPTION " &
                    " WHEN OTHERS THEN " &
                       " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE ATH_TRA_CRED_INFO - ' || SQLERRM ; " &
                       " ROLLBACK ; " &
                " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_ATH_TRA_CRED_INFO_ID", OracleType.Number, 10).Value = ath_tra_cred_info_id
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode
            cmd.Parameters.Add(P_TrainerId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value.ToString
            Else
                If mode <> "DELETE" Then
                    result = result + "|" + P_TrainerId.Value.ToString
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

    Protected Sub rgGroup_PreRender(sender As Object, e As System.EventArgs) Handles rgGroup.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgGroup.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddGroup"), LinkButton).Text = "Group"
            TryCast(cmdItem.FindControl("lnkAddGroup"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddGroup"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("imgAddGroup"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgFacility_PreRender(sender As Object, e As System.EventArgs) Handles rgFacility.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgFacility.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddFacility"), LinkButton).Text = "Facility Credential"
            TryCast(cmdItem.FindControl("lnkAddFacility"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddFacility"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("imgAddFacility"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgPayer_PreRender(sender As Object, e As System.EventArgs) Handles rgPayer.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgPayer.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddPayer"), LinkButton).Text = "Payer Credential"
            TryCast(cmdItem.FindControl("lnkAddPayer"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddPayer"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("imgAddPayerGrid"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgProvider_PreRender(sender As Object, e As System.EventArgs) Handles rgProvider.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgProvider.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddProvider"), LinkButton).Text = "Provider Credential"
            TryCast(cmdItem.FindControl("lnkAddProvider"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddProvider"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("imgAddProvider"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgNetwork_PreRender(sender As Object, e As System.EventArgs) Handles rgNetwork.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgNetwork.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddNetworkGrid"), LinkButton).Text = "Network Credential"
            TryCast(cmdItem.FindControl("lnkAddNetworkGrid"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddNetworkGrid"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("imgAddNetworkGrid"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgTrainer_PreRender(sender As Object, e As System.EventArgs) Handles rgTrainer.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgTrainer.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddTrainer"), LinkButton).Text = "Trainer Credential"
            TryCast(cmdItem.FindControl("lnkAddTrainer"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddTrainer"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("imgAddTrainer"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub rgTrainerNetwork_PreRender(sender As Object, e As System.EventArgs) Handles rgTrainerNetwork.PreRender
        If Request("Context") = "View" Then
            Dim cmdItem As GridCommandItem = rgTrainerNetwork.MasterTableView.GetItems(GridItemType.CommandItem)(0)
            TryCast(cmdItem.FindControl("lnkAddTrainerNetworkGrid"), LinkButton).Text = "Trainer Network Credential"
            TryCast(cmdItem.FindControl("lnkAddTrainerNetworkGrid"), LinkButton).OnClientClick = ""
            TryCast(cmdItem.FindControl("lnkAddTrainerNetworkGrid"), LinkButton).Enabled = False
            TryCast(cmdItem.FindControl("imgAddTrainerNetworkGrid"), ImageButton).Style.Add("display", "none")
        End If
    End Sub

    Protected Sub Page_Unload(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetFindProvider(ByVal PageIndex As Int32, ByVal PageSize As Int32, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of FindProvider)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daFindProvider As New OracleDataAdapter
        Dim dsFindProvider As New DataSet
        Dim l_FindProvider As New FindProvider
        Dim FindProviderList As New System.Collections.Generic.List(Of FindProvider)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim fromRecNo, toRecNo As Integer
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_FindProvider = New FindProvider
            l_FindProvider.ErrMsg = "Session Expired"
            FindProviderList.Add(l_FindProvider)
            Return FindProviderList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, "1,2,3", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        fromRecNo = (PageIndex * PageSize) + 1
        toRecNo = fromRecNo + PageSize - 1

        Try
            con.Open()
            query = " SELECT  * FROM " &
                        "  ( " &
                           " SELECT " &
                                    " q.* " &
                                    "  , Count(*) OVER() FindProviderCnt " &
                                    "  , ROW_NUMBER() OVER ( " & sortExpression & " ) rnum  " &
                                    "  , MAX(ROWNUM) OVER(PARTITION BY 1) rows_count  " &
                           " FROM (  " &
                                    " WITH hc_list AS " &
                                    "(" &
                                        " SELECT " &
                                                " g.grp_num " &
                                                " , g.grp_id " &
                                                " , g.name                              grp_name " &
                                                " , hc.hc_name " &
                                                " , hc.display_flag " &
                                                " , hc.athletic_billing_center_flag " &
                                                " , hc.hc_id " &
                                                " , hci.dba_name" &
                                                " , hci.tin " &
                                                " , hci.hc_cred_info_id " &
                                        " FROM " &
                                            " groups              g " &
                                            " JOIN health_centers hc    ON ( g.grp_id = hc.grp_id AND (hc.display_flag = 'Y' OR hc.athletic_billing_center_flag = 'Y' ) ) " &
                                            " JOIN hc_cred_info   hci   ON ( hc.hc_id = hci.hc_id ) " &
                                    " ) " &
                                  " , prov_list AS " &
                                    " ( " &
                                        " SELECT " &
                                            " pci.last_name             last_name " &
                                            " , pci.first_name          first_name " &
                                            " , pci.npi                 npi " &
                                            " , hc.dba_name             facility_name " &
                                            " , hc.tin                  " &
                                            " , 'PROVIDER'              type " &
                                            " , hc.grp_name " &
                                            " , hc.grp_num " &
                                        " FROM " &
                                            " hc_list                       hc " &
                                            " JOIN pm_resources             pr      ON ( hc.grp_id = pr.grp_id AND pr.display_flag = 'Y' ) " &
                                            " JOIN pm_prov_facility_lookup  ppfl    ON ( pr.pm_res_id = ppfl.pm_Res_id AND hc.hc_id = ppfl.hc_id ) " &
                                            " JOIN prov_cred_info           pci     ON ( hc.hc_cred_info_id = pci.hc_cred_info_id AND pr.pm_res_id = pci.pm_res_id ) " &
                                    " ) " &
                                " , trainer_list AS " &
                                    " ( " &
                                        " SELECT " &
                                            " atci.last_name            last_name " &
                                            " , atci.first_name         first_name " &
                                            " , atci.npi                npi " &
                                            " , hc.dba_name             facility_name " &
                                            " , hc.tin                  " &
                                            " , 'TRAINER'               type " &
                                            " , hc.grp_name " &
                                            " , hc.grp_num " &
                                        " FROM " &
                                            " hc_list                            hc " &
                                            " JOIN athletic_trainers             aat    ON ( hc.grp_id = aat.grp_id AND aat.display_flag = 'Y' AND aat.certified_trainer_flag = 'Y' ) " &
                                            " JOIN ath_trainer_cred_info         atci   ON ( hc.hc_cred_info_id = atci.hc_cred_info_id AND aat.ath_trainer_id =atci.ath_trainer_id ) " &
                                        " WHERE " &
                                             " hc.athletic_billing_center_flag = 'Y' " &
                                       " ) " &
                            " SELECT * FROM prov_list " &
                            " UNION ALL " &
                            " SELECT * FROM trainer_list " &
                            " ORDER BY 1,2,3 " &
                       " ) q " &
                   "  WHERE " &
                    "           1 = 1  " &
                                l_filterExpression.ToUpper &
                    "  ) WHERE  rnum BETWEEN " & fromRecNo & " AND " & toRecNo
            cmd = New OracleCommand(query, con)
            daFindProvider.SelectCommand = cmd
            daFindProvider.Fill(dsFindProvider)

            For Each dr As DataRow In dsFindProvider.Tables(0).Rows
                l_FindProvider = New FindProvider
                l_FindProvider.type = dr("type").ToString
                l_FindProvider.last_name = dr("last_name").ToString
                l_FindProvider.first_name = dr("first_name").ToString
                l_FindProvider.npi = dr("npi").ToString
                l_FindProvider.facility_name = dr("facility_name").ToString
                l_FindProvider.tin = dr("tin").ToString
                l_FindProvider.grp_num = dr("grp_num").ToString
                l_FindProvider.grp_name = dr("grp_name").ToString
                l_FindProvider.RowCount = dr("FindProviderCnt").ToString()
                l_FindProvider.ErrMsg = "SUCCESS"
                FindProviderList.Add(l_FindProvider)
            Next
        Catch ex As Exception
            l_FindProvider = New FindProvider
            l_FindProvider.ErrMsg = ex.Message.Replace("""", "'")
            FindProviderList.Add(l_FindProvider)
        Finally
            dsFindProvider.Clear()
            daFindProvider.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return FindProviderList
    End Function
    Public Class FindProvider
        Private _type As String
        Private _last_name As String
        Private _first_name As String
        Private _npi As String
        Private _facility_name As String
        Private _tin As String
        Private _grp_num As String
        Private _grp_name As String
        Private _RowCount As String
        Private _ErrMsg As String
        Public Property type() As String
            Get
                Return Me._type
            End Get
            Set(ByVal value As String)
                If Me._type <> value Then
                    Me._type = value
                End If
            End Set
        End Property
        Public Property last_name() As String
            Get
                Return Me._last_name
            End Get
            Set(ByVal value As String)
                If Me._last_name <> value Then
                    Me._last_name = value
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
        Public Property npi() As String
            Get
                Return Me._npi
            End Get
            Set(ByVal value As String)
                If Me._npi <> value Then
                    Me._npi = value
                End If
            End Set
        End Property
        Public Property facility_name() As String
            Get
                Return Me._facility_name
            End Get
            Set(ByVal value As String)
                If Me._facility_name <> value Then
                    Me._facility_name = value
                End If
            End Set
        End Property
        Public Property tin() As String
            Get
                Return Me._tin
            End Get
            Set(ByVal value As String)
                If Me._tin <> value Then
                    Me._tin = value
                End If
            End Set
        End Property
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
        Public Property grp_name() As String
            Get
                Return Me._grp_name
            End Get
            Set(ByVal value As String)
                If Me._grp_name <> value Then
                    Me._grp_name = value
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
                Return Me._ErrMsg
            End Get
            Set(ByVal value As String)
                If Me._ErrMsg <> value Then
                    Me._ErrMsg = value
                End If
            End Set
        End Property
    End Class

End Class
