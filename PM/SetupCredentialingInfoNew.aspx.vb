'=========================================================
'' Purpose : To Setup Onboard Group Info
''
''   Who                     When                   What  
'' ----------               -----------           -------
''  Nandhini R,             26-Oct-2018           Initial
''  Vijaya Vaishnavi J.M
''
'' Sridevi K R            07-Apr-2020           Changed Oracle Output Parameter datatype Varchar to Char - cloud migration
''========================================================

Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.Data.OracleClient
Imports System.Collections.Generic

Partial Class PM_SetupCredentialingInfoNew
    Inherits System.Web.UI.Page
    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load

        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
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
    End Sub

    '' Group

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetGroup(ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Group)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim daGroup As New OracleDataAdapter
        Dim dsGroup As New DataSet
        Dim l_Group As New Group
        Dim GroupList As New System.Collections.Generic.List(Of Group)
        Dim l_connstr As New ConnString
        Dim l_filterExpression As String = ""
        Dim query As String = String.Empty
        Dim filterExp As String

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Group = New Group
            l_Group.ErrMsg = "Session Expired"
            GroupList.Add(l_Group)
            Return GroupList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " grp_num, grp_name ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        Try
            con.Open()
            query = " SELECT " &
                            " g.grp_id " &
                            " , g.grp_num " &
                            " , g.name " &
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
                            " AND 1 = 1 " & l_filterExpression.ToUpper &
                     " ORDER BY " &
                            " g.grp_num " &
                            " , g.name "


            cmd = New OracleCommand(query, con)
            daGroup.SelectCommand = cmd
            daGroup.Fill(dsGroup)

            For Each dr As DataRow In dsGroup.Tables(0).Rows
                l_Group = New Group
                l_Group.grp_id = dr("grp_id").ToString
                l_Group.grp_num = dr("grp_num").ToString
                l_Group.name = dr("name").ToString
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
        Private _ErrMsg As String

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
                                     " ORDER BY " &
                                            " g.grp_num " &
                                            " , g.name " &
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

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Facility = New Facility
            l_Facility.ErrMsg = "Session Expired"
            FacilityList.Add(l_Facility)
            Return FacilityList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " hc_name ", sortExpression)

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
                    l_filterExpression = l_filterExpression + " And " + filterExp
                Else
                    l_filterExpression = " And " + filterExp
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
                    " FROM  " &
                        " 	hc_cred_info	hci " &
                        " 	JOIN health_centers	hc	ON ( hci.hc_id = hc.hc_id ) " &
                    " WHERE " &
                        " 	hc.grp_id = " & GrpID &
                        "   AND 1 = 1 " & l_filterExpression.ToUpper &
                     " ORDER BY " &
                        " hc.hc_name "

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
    Public Shared Function FacilitySave(ByVal hc_cred_info_id As String, ByVal hc_id As String, ByVal dba_name As String, ByVal tin As String, ByVal npi As String, ByVal county As String, ByVal practice_location As String, ByVal remit_address As String, ByVal bcbs_tx_grp_record_id As String, ByVal enrollhub_username As String, ByVal enrollhub_password As String, ByVal mode As String) As String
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
                            " IF :P_MODE = 'INSERT' THEN " &
                            " l_err_point := 1 ; " &
                            " INSERT INTO " &
                                            " hc_cred_info( " &
                                            "   dba_name " &
                                            " , enrollhub_username " &
                                            " , enrollhub_password " &
                                            " , tin " &
                                            " , npi " &
                                            " , county " &
                                            " , practice_location " &
                                            " , remit_address " &
                                            " , hc_id " &
                                            " , bcbs_tx_grp_record_id " &
                                         " ) " &
                            " VALUES( " &
                                                "   :P_DBA_NAME " &
                                                " , :P_ENROLLHUB_USERNAME " &
                                                " , :P_ENROLLHUB_PASSWORD " &
                                                " , :P_TIN " &
                                                " , :P_NPI " &
                                                " , :P_COUNTY " &
                                                " , :P_PRACTICE_LOCATION " &
                                                " , :P_REMIT_ADDRESS " &
                                                " , :P_HC_ID " &
                                                " , :P_BCBS_TX_GRP_RECORD_ID " &
                                        " ) " &
                            " RETURNING " &
                                " hc_cred_info_id " &
                            " INTO " &
                                " :P_HC_CRED_INFO_ID ; " &
                    " ELSIF :P_MODE = 'UPDATE' THEN " &
                        " l_err_point := 2 ; " &
                         " UPDATE " &
                                " hc_cred_info " &
                           " SET " &
                                   " dba_name                = :P_DBA_NAME " &
                                   " , enrollhub_username    = :P_ENROLLHUB_USERNAME " &
                                   " , enrollhub_password    = :P_ENROLLHUB_PASSWORD " &
                                   " , tin                   = :P_TIN " &
                                   " , npi                   = :P_NPI " &
                                   " , county                = :P_COUNTY " &
                                   " , practice_location     = :P_PRACTICE_LOCATION " &
                                   " , remit_address         = :P_REMIT_ADDRESS " &
                                   " , bcbs_tx_grp_record_id = :P_BCBS_TX_GRP_RECORD_ID " &
                            " WHERE " &
                                    " hc_cred_info_id = :P_HC_CRED_INFO_ID ; " &
                    " ELSIF :P_MODE = 'DELETE' THEN " &
                    " l_err_point := 3 ; " &
                                   " DELETE FROM hc_cred_info WHERE hc_cred_info_id = :P_HC_CRED_INFO_ID ; " &
                    " END IF ; " &
                    " :P_MESSAGE := 'SUCCESS' ; " &
                " EXCEPTION " &
                    " WHEN OTHERS THEN " &
                    "           l_err_code := SQLCODE ; " &
                    "           IF l_err_code = -2292 Then " &
                    "               :P_MESSAGE := 'Facility cannot be deleted since it is used.';  " &
                    "               RETURN ; " &
                    "           END IF;  " &
                       " :P_MESSAGE := 'ERROR ' || l_err_point ||  ' IN MANAGE HC_CRED_INFO - ' || SQLERRM ; " &
                       " ROLLBACK ; " &
                " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_DBA_NAME", OracleType.VarChar, 200).Value = IIf(dba_name <> "", dba_name, DBNull.Value)
            cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = IIf(hc_id <> "", hc_id, DBNull.Value)
            cmd.Parameters.Add("P_ENROLLHUB_USERNAME", OracleType.VarChar, 40).Value = IIf(enrollhub_username <> "", enrollhub_username, DBNull.Value)
            cmd.Parameters.Add("P_ENROLLHUB_PASSWORD", OracleType.VarChar, 40).Value = IIf(enrollhub_password <> "", enrollhub_password, DBNull.Value)
            cmd.Parameters.Add("P_TIN", OracleType.VarChar, 10).Value = IIf(tin <> "", tin, DBNull.Value)
            cmd.Parameters.Add("P_NPI", OracleType.VarChar, 10).Value = IIf(npi <> "", npi, DBNull.Value)
            cmd.Parameters.Add("P_COUNTY", OracleType.VarChar, 60).Value = IIf(county <> "", county, DBNull.Value)
            cmd.Parameters.Add("P_PRACTICE_LOCATION", OracleType.VarChar, 4000).Value = IIf(practice_location <> "", practice_location, DBNull.Value)
            cmd.Parameters.Add("P_REMIT_ADDRESS", OracleType.VarChar, 4000).Value = IIf(remit_address <> "", remit_address, DBNull.Value)
            cmd.Parameters.Add("P_BCBS_TX_GRP_RECORD_ID", OracleType.VarChar, 20).Value = IIf(bcbs_tx_grp_record_id <> "", bcbs_tx_grp_record_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode

            P_FacilityId = New OracleParameter("P_HC_CRED_INFO_ID", OracleType.Number, 10)
            P_FacilityId.Direction = ParameterDirection.InputOutput
            If hc_cred_info_id = "" Then
                P_FacilityId.Value = DBNull.Value
            Else
                P_FacilityId.Value = hc_cred_info_id
            End If

            cmd.Parameters.Add(P_FacilityId)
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetHeathCenter(ByVal context As RadComboBoxContext) As RadComboBoxData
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
                " FROM " &
                        " health_centers hc " &
                " WHERE " &
                        " hc.grp_id = " & context("grp_id").ToString &
                        " AND hc.display_flag = 'Y'" &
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

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Payer = New Payer
            l_Payer.ErrMsg = "Session Expired"
            PayerList.Add(l_Payer)
            Return PayerList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " wf_carr_name ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList

            If expression.FieldName = "RemitAppDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(remittance_applied_date)"
                End If
            End If

            If expression.FieldName = "RemitAuthDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(remittance_authorized_date)"
                End If
            End If

            If expression.FieldName = "ClaimsAppDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(claims_applied_date)"
                End If
            End If

            If expression.FieldName = "ClaimsAuthDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(claims_authorized_date)"
                End If
            End If
            If expression.FieldName = "EftAppDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(eft_applied_date)"
                End If
            End If

            If expression.FieldName = "EftAuthDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(eft_authorized_date)"
                End If
            End If

            If expression.FieldName = "DeniedDate" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(denied_date)"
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
                        " , hpci.remittance_applied_date                               RemittanceAppliedDate " &
                        " , TO_CHAR(hpci.remittance_authorized_date, 'MM-dd-yyyy')     RemitAuthDate " &
                        " , hpci.remittance_authorized_date                            RemittanceAuthorizedDate " &
                        " , TO_CHAR(hpci.claims_applied_date, 'MM-dd-yyyy')            ClaimsAppDate " &
                        " , hpci.claims_applied_date                                   ClaimsAppliedDate " &
                        " , TO_CHAR(hpci.claims_authorized_date, 'MM-dd-yyyy')         ClaimsAuthDate " &
                        " , hpci.claims_authorized_date                                ClaimsAuthorizedDate " &
                        " , TO_CHAR(hpci.eft_applied_date, 'MM-dd-yyyy')               EftAppDate " &
                        " , hpci.eft_applied_date                                      EftAppliedDate " &
                        " , TO_CHAR(hpci.eft_authorized_date, 'MM-dd-yyyy')            EftAuthDate " &
                        " , hpci.eft_authorized_date                                   EftAuthorizedDate " &
                        " , TO_CHAR(hpci.denied_date, 'MM-dd-yyyy')                    DeniedDate " &
                        " , hpci.denied_date                                           DenDate " &
                        " , wfc.wf_carr_id " &
                        " , wfc.wf_carr_code " &
                        " , wfc.wf_carr_name " &
                    " FROM " &
                        " hc_cred_info                      hci " &
                        " JOIN hc_payer_cred_info	        hpci    ON  ( hpci.hc_cred_info_id = hci.hc_cred_info_id ) " &
                        " JOIN wf_carriers	                wfc	    ON  ( hpci.wf_carr_id = wfc.wf_carr_id ) " &
                    " WHERE " &
                        " hpci.hc_cred_info_id = " & FacilityId &
                        " AND 1 = 1 " & l_filterExpression.ToUpper &
                    " ORDER BY " &
                        " wfc.wf_carr_name"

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
    Public Shared Function PayerSave(ByVal hc_payer_cred_info_id As String, ByVal hc_cred_info_id As String, ByVal wf_carr_id As String, ByVal RemitAppDate As String, ByVal RemitAuthDate As String, ByVal ClaimsAppDate As String, ByVal ClaimsAuthDate As String, ByVal EftAppDate As String, ByVal EftAuthDate As String, ByVal DeniedDate As String, ByVal mode As String) As String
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
                    " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE HC_PAYER_CRED_INFO - ' || SQLERRM ; " &
                    " ROLLBACK ; " &
            " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add("P_HC_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(hc_cred_info_id <> "", hc_cred_info_id, DBNull.Value)
            cmd.Parameters.Add("P_WF_CARR_ID", OracleType.Number, 10).Value = IIf(wf_carr_id <> "", wf_carr_id, DBNull.Value)
            cmd.Parameters.Add("P_REMITTANCE_APPLIED_DATE", OracleType.DateTime).Value = IIf(RemitAppDate <> "", RemitAppDate, DBNull.Value)
            cmd.Parameters.Add("P_REMITTANCE_AUTHORIZED_DATE", OracleType.DateTime).Value = IIf(RemitAuthDate <> "", RemitAuthDate, DBNull.Value)
            cmd.Parameters.Add("P_CLAIMS_APPLIED_DATE", OracleType.DateTime).Value = IIf(ClaimsAppDate <> "", ClaimsAppDate, DBNull.Value)
            cmd.Parameters.Add("P_CLAIMS_AUTHORIZED_DATE", OracleType.DateTime).Value = IIf(ClaimsAuthDate <> "", ClaimsAuthDate, DBNull.Value)
            cmd.Parameters.Add("P_EFT_APPLIED_DATE", OracleType.DateTime).Value = IIf(EftAppDate <> "", EftAppDate, DBNull.Value)
            cmd.Parameters.Add("P_EFT_AUTHORIZED_DATE", OracleType.DateTime).Value = IIf(EftAuthDate <> "", EftAuthDate, DBNull.Value)
            cmd.Parameters.Add("P_DENIED_DATE", OracleType.DateTime).Value = IIf(DeniedDate <> "", DeniedDate, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode

            P_PayerId = New OracleParameter("P_HC_PAYER_CRED_INFO_ID", OracleType.Number, 10)
            P_PayerId.Direction = ParameterDirection.InputOutput
            If hc_payer_cred_info_id = "" Then
                P_PayerId.Value = DBNull.Value
            Else
                P_PayerId.Value = hc_payer_cred_info_id
            End If

            cmd.Parameters.Add(P_PayerId)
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
    Public Shared Function GetProvider(ByVal hfGrpId As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Provider)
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

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_provider = New Provider
            l_provider.ErrMsg = "Session Expired"
            ProviderList.Add(l_provider)
            Return ProviderList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " last_name, first_name ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList

            If expression.FieldName = "title" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(title)"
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

        Try
            con.Open()

            query = " SELECT " &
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
                    " FROM " &
                            " prov_cred_info     pci " &
                            " JOIN pm_resources  pr     ON  ( pci.pm_res_id = pr.pm_res_id ) " &
                    " WHERE  " &
                            " pr.grp_id = " & hfGrpId &
                            " AND 1 = 1 " & l_filterExpression.ToUpper &
                     " ORDER BY " &
                             " pci.last_name " &
                             " , pci.first_name "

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
    Public Shared Function ProviderSave(ByVal prov_cred_info_id As String, ByVal pm_res_id As String, ByVal last_name As String, ByVal first_name As String, ByVal title As String, ByVal specialty As String, ByVal npi As String, ByVal caqh_id As String, ByVal caqh_username As String, ByVal caqh_password As String, ByVal caqh_reattestation_date As String, ByVal next_reattestation_date As String, ByVal status As String, ByVal added_date As String, ByVal term_date As String, ByVal notes As String, ByVal cred_start_date As String, ByVal taxonomy As String, ByVal bcbs_tx_ind_prov_id As String, ByVal mode As String) As String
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
                    "               RETURN ; " &
                    "           END IF;  " &
                        " :P_MESSAGE := 'ERROR ' || l_err_point || ' IN MANAGE PROV_CRED_INFO - ' || SQLERRM ; " &
                        " ROLLBACK ; " &
                " END ; "

            cmd = New OracleCommand(query, con)
            cmd.CommandType = Data.CommandType.Text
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
            cmd.Parameters.Add("P_BCBS_TX_IND_PROV_ID", OracleType.VarChar, 20).Value = IIf(bcbs_tx_ind_prov_id <> "", bcbs_tx_ind_prov_id, DBNull.Value)
            cmd.Parameters.Add("P_PM_RES_ID", OracleType.Number, 10).Value = IIf(pm_res_id <> "", pm_res_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode

            P_ProviderId = New OracleParameter("P_PROV_CRED_INFO_ID", OracleType.Number, 10)
            P_ProviderId.Direction = ParameterDirection.InputOutput
            If prov_cred_info_id = "" Then
                P_ProviderId.Value = DBNull.Value
            Else
                P_ProviderId.Value = prov_cred_info_id
            End If

            cmd.Parameters.Add(P_ProviderId)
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
    Public Shared Function GetNetwork(ByVal ProviderId As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Network)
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

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Network = New Network
            l_Network.ErrMsg = "Session Expired"
            NetworkList.Add(l_Network)
            Return NetworkList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " wf_carr_name ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            If expression.FieldName = "network_status" Then
                If expression.FieldValue <> "" Then
                    expression.FieldName = "UPPER(network_status)"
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

        Try
            con.Open()

            query = "SELECT " &
                            " pcci.prov_cred_info_id" &
                            " , pcci.prov_carr_cred_info_id " &
                            " , pcci.network_status " &
                            " , TO_CHAR(pcci.effective_date, 'MM-dd-yyyy')    effective_date" &
                            " , pcci.effective_date                           EffDate" &
                            " , TO_CHAR(pcci.term_date, 'MM-dd-yyyy')         term_date" &
                            " , pcci.term_date                                TermDate" &
                            ", wfc.wf_carr_id " &
                             " , wfc.wf_carr_name " &
                             " , wfc.wf_carr_code " &
                    " FROM  " &
                             " prov_carr_cred_info    pcci     " &
                             " JOIN wf_carriers 	  wfc     ON  (pcci.wf_carr_id = wfc.wf_carr_id)	 " &
                    " WHERE " &
                            "   pcci.prov_cred_info_id = " & ProviderId &
                            " AND 1 = 1 " & l_filterExpression.ToUpper &
                    " ORDER BY " &
                               " wfc.wf_carr_name "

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
    Public Shared Function NetworkSave(ByVal prov_carr_cred_info_id As String, ByVal prov_cred_info_id As String, ByVal wf_carr_id As String, ByVal network_status As String, ByVal effective_date As String, ByVal term_date As String, ByVal mode As String) As String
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
                         " IF :P_MODE = 'INSERT' THEN " &
                          " l_err_point := 1 ; " &
                            " INSERT INTO " &
                            " prov_carr_cred_info( " &
                             " network_status " &
                             " , effective_date " &
                             " , term_date " &
                             " , prov_cred_info_id " &
                             " , wf_carr_id " &
                            " ) " &
                            " VALUES(  " &
                                 " :P_NETWORK_STATUS " &
                             " , :P_EFFECTIVE_DATE " &
                             " , :P_TERM_DATE " &
                             " , :P_PROV_CRED_INFO_ID " &
                             " , :P_WF_CARR_ID  " &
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
            cmd.Parameters.Add("P_PROV_CRED_INFO_ID", OracleType.Number, 10).Value = IIf(prov_cred_info_id <> "", prov_cred_info_id, DBNull.Value)
            cmd.Parameters.Add("P_WF_CARR_ID", OracleType.Number, 10).Value = IIf(wf_carr_id <> "", wf_carr_id, DBNull.Value)
            cmd.Parameters.Add("P_NETWORK_STATUS", OracleType.VarChar, 40).Value = IIf(network_status <> "", network_status, DBNull.Value)
            cmd.Parameters.Add("P_EFFECTIVE_DATE", OracleType.DateTime).Value = IIf(effective_date <> "", effective_date, DBNull.Value)
            cmd.Parameters.Add("P_TERM_DATE", OracleType.DateTime).Value = IIf(term_date <> "", term_date, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode

            P_NetworkId = New OracleParameter("P_PROV_CARR_CRED_INFO_ID", OracleType.Number, 10)
            P_NetworkId.Direction = ParameterDirection.InputOutput
            If prov_carr_cred_info_id = "" Then
                P_NetworkId.Value = DBNull.Value
            Else
                P_NetworkId.Value = prov_carr_cred_info_id
            End If

            cmd.Parameters.Add(P_NetworkId)
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)
            cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                result = "ERROR| " + ErrMsg.Value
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
    Public Shared Function GetAthleticTrainer(ByVal context As RadComboBoxContext) As RadComboBoxData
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
                    " at.ath_trainer_id " &
                    " , at.first_name " &
                    " , at.last_name " &
                    " , at.first_name || ' ' || at.last_name     ath_train_name " &
                    " , at.npi_number " &
                " FROM " &
                    " athletic_trainers at " &
                " WHERE " &
                    " grp_id = " & context("grp_id").ToString &
                    " AND display_flag = 'Y' " &
                    " AND NOT EXISTS (SELECT 1 FROM ath_trainer_cred_info    atci  WHERE atci.ath_trainer_id = at.ath_trainer_id) " &
                " ORDER BY " &
                    " first_name, last_name "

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
                itemData.Value = dr("ath_trainer_id").ToString
                itemData.Text = dr("ath_train_name").ToString
                itemData.Attributes("last_name") = dr("last_name").ToString
                itemData.Attributes("first_name") = dr("first_name").ToString
                itemData.Attributes("npi_number") = dr("npi_number").ToString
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
    Public Shared Function GetTrainer(ByVal GrpID As String, ByVal sortExpression As String, ByVal filterExpressionList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of Trainer)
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

        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_Trainer = New Trainer
            l_Trainer.ErrMsg = "Session Expired"
            TrainerList.Add(l_Trainer)
            Return TrainerList
        End If

        sortExpression = " ORDER BY " & If(sortExpression = String.Empty, " last_name, first_name ", sortExpression)

        For Each expression As GridFilterExpression In filterExpressionList
            filterExp = wsBackStage.GetFilterExpression(expression)
            If filterExp <> "" Then
                l_filterExpression = l_filterExpression + " AND " + filterExp
            End If
        Next

        Try
            con.Open()
            query = " SELECT " &
                        "       atci.ath_tra_cred_info_id " &
                        "       , atci.last_name " &
                        "       , atci.first_name " &
                        "       , atci.title " &
                        "       , atci.specialty " &
                        "       , atci.npi " &
                        "       , atci.softcare_detail_report " &
                        "       , TO_CHAR(atci.added_date, 'MM-dd-yyyy')    added_date " &
                        "       , atci.added_date                           AddedDate  " &
                        "       , at.first_name || ' ' || at.last_name      ath_train_name " &
                        "       , at.ath_trainer_id " &
                        " FROM " &
                        "       ath_trainer_cred_info  atci " &
                        "       JOIN athletic_trainers  at ON (atci.ath_trainer_id = at.ath_trainer_id) " &
                        " WHERE " &
                        "       at.grp_id= " & GrpID &
                        " AND 1 = 1 " & l_filterExpression.ToUpper &
                        " ORDER BY " &
                        "       atci.last_name " &
                        "       , atci.first_name "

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
        Private _ErrMsg As String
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
    Public Shared Function TrainerSave(ByVal ath_tra_cred_info_id As String, ByVal ath_trainer_id As String, ByVal last_name As String, ByVal first_name As String, ByVal title As String, ByVal specialty As String, ByVal npi As String, ByVal softcare_detail_report As String, ByVal added_date As String, ByVal mode As String) As String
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
                           " IF :P_MODE = 'INSERT' THEN " &
                            " l_err_point := 1 ; " &
                                        " INSERT INTO " &
                                    " ath_trainer_cred_info( " &
                                            " last_name " &
                                            " , first_name " &
                                            " , title " &
                                            " , specialty " &
                                            " , npi " &
                                            " , softcare_detail_report " &
                                            " , added_date " &
                                            " , ath_trainer_id " &
                                    " ) " &
                                    " VALUES(  " &
                                        " :P_LAST_NAME " &
                                            " , :P_FIRST_NAME " &
                                            " , :P_TITLE " &
                                            " , :P_SPECIALTY " &
                                            " , :P_NPI " &
                                            " , :P_SOFTCARE_DETAIL_REPORT " &
                                            " , :P_ADDED_DATE " &
                                            " , :P_ATH_TRAINER_ID   " &
                                    " ) " &
                                    " RETURNING " &
                                        " ath_tra_cred_info_id " &
                                    " INTO " &
                                        " :P_ATH_TRA_CRED_INFO_ID ;  " &
                           " ELSIF :P_MODE = 'UPDATE' THEN " &
                               " l_err_point := 2 ; " &
                                       " UPDATE " &
                                               " ath_trainer_cred_info " &
                                       " SET  " &
                                               " last_name                   = :P_LAST_NAME " &
                                               " , first_name                = :P_FIRST_NAME " &
                                               " , title                     = :P_TITLE " &
                                               " , specialty                 = :P_SPECIALTY " &
                                               " , npi                       = :P_NPI " &
                                               " , softcare_detail_report    = :P_SOFTCARE_DETAIL_REPORT " &
                                               " , added_date                = :P_ADDED_DATE " &
                                   " WHERE " &
                                           " ath_tra_cred_info_id = :P_ATH_TRA_CRED_INFO_ID ; " &
                           " ELSIF :P_MODE = 'DELETE' THEN " &
                               " l_err_point := 3 ; " &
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
            cmd.Parameters.Add("P_LAST_NAME", OracleType.VarChar, 40).Value = last_name
            cmd.Parameters.Add("P_FIRST_NAME", OracleType.VarChar, 40).Value = first_name
            cmd.Parameters.Add("P_TITLE", OracleType.VarChar, 10).Value = IIf(title <> "", title, DBNull.Value)
            cmd.Parameters.Add("P_SPECIALTY", OracleType.VarChar, 40).Value = IIf(specialty <> "", specialty, DBNull.Value)
            cmd.Parameters.Add("P_NPI", OracleType.VarChar, 10).Value = IIf(npi <> "", npi, DBNull.Value)
            cmd.Parameters.Add("P_SOFTCARE_DETAIL_REPORT", OracleType.VarChar, 100).Value = IIf(softcare_detail_report <> "", softcare_detail_report, DBNull.Value)
            cmd.Parameters.Add("P_ADDED_DATE", OracleType.DateTime).Value = IIf(added_date <> "", added_date, DBNull.Value)
            cmd.Parameters.Add("P_ATH_TRAINER_ID", OracleType.Number, 10).Value = IIf(ath_trainer_id <> "", ath_trainer_id, DBNull.Value)
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 10).Value = mode

            P_TrainerId = New OracleParameter("P_ATH_TRA_CRED_INFO_ID", OracleType.Number, 10)
            P_TrainerId.Direction = ParameterDirection.InputOutput
            If ath_tra_cred_info_id = "" Then
                P_TrainerId.Value = DBNull.Value
            Else
                P_TrainerId.Value = ath_tra_cred_info_id
            End If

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

End Class
