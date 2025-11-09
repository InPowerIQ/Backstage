'================================================================================================================================
' Purpose : To Resend Fax or Mail in PreAuth

'  Who              When                What
' --------          -------             -------

' Bilal. J          14-Feb-2019          Initial
'
' Pavithra D        11-Dec-2019          Attachment changes based on latest response type
''
'' Sridevi K R      07-Apr-2020           Changed Oracle Output Parameter datatype Varchar to Char - cloud migration
'======================================================================================================
Imports Telerik.Web.UI
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Data
Partial Class PM_PreAuthResendFaxOrMail
    Inherits System.Web.UI.Page

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsBackStage.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
    End Sub
    Protected Sub Page_PreRender(sender As Object, e As System.EventArgs) Handles Me.PreRender
        Dim rgAttach As RadGrid = TryCast(ucClientAttachments.FindControl("rwAttachment"), RadWindow).Controls(0).FindControl("rgAttachment")
        Dim CmdItem As GridCommandItem = DirectCast(rgAttach.MasterTableView.GetItems(GridItemType.CommandItem)(0), GridCommandItem)
        CmdItem.FindControl("AddNewRecordButton").Visible = False
        CmdItem.FindControl("InitInsertButton").Visible = False
    End Sub
    <WebMethod(EnableSession:=True)>
    Public Shared Function GetPreAuth(ByVal PreAuthTxnId As String) As System.Collections.Generic.IList(Of PreAuth)
        Dim l_OracleConnstr As New ConnString
        Dim con As New OracleConnection
        Dim Cmd As New OracleCommand
        Dim daPreAuth As New OracleDataAdapter
        Dim dsPreAuth As New DataSet()
        Dim query As String
        Dim PreAuthlist As New System.Collections.Generic.List(Of PreAuth)
        Dim l_PreAuth As New PreAuth

        con.ConnectionString = l_OracleConnstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))

        If HttpContext.Current.Session("username") Is Nothing Then
            l_PreAuth = New PreAuth
            l_PreAuth.ErrMsg = "Session Expired"
            PreAuthlist.Add(l_PreAuth)
            Return PreAuthlist
        End If


        Try
            query = " SELECT " &
                                     " ads_pre_aut_que_txn_id                                                                                                    " &
                                     " , DECODE(apaqt.renew_flag, 'N', 'NEW', 'RENEW')                                      record_status                        " &
                                     " , pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)         carriername                          " &
                                     " , apaqt.outbound_type                                                                outbound_type                        " &
                                     " , apaqt.address1                                                                     address1                             " &
                                     " , apaqt.address2                                                                     address2                             " &
                                     " , apaqt.city                                                                         city                                 " &
                                     " , apaqt.state                                                                        state                                " &
                                     " , apaqt.zip                                                                          zip                                  " &
                                     " , apaqt.fax_number                                                                   fax_number                           " &
                                     " , apaqt.attention_to                                                                 attention_to                         " &
                                     " , apaqt.inj_inc_id                                                                   inj_inc_id                           " &
                                     " , TO_CHAR(apaqt.outbound_req_date, 'MM-dd-yyyy')                                     outbound_req_date                    " &
                                     " , apaqt.outbound_status                                                              outbound_status                      " &
                                      " , pm_pkg.get_student_name(stu.stu_id)				                                studentname                          " &
                                     " , sii.stu_id                                                                                                              " &
                                     " , TO_CHAR(apaqt.pre_auth_followup_date, 'MM-dd-yyyy')				                followup_date                        " &
                                     " , g.name		                                                                        school_name                          " &
                                     " ,(SELECT                                                                                                                  " &
                                     "         MAX(ads_pre_auth_call_resp_id)                                                                                    " &
                                     "  FROM                                                                                                                     " &
                                     "      ads_pre_auth_call_response                                                                                           " &
                                     " WHERE" &
                                     "      ads_pre_aut_que_txn_id = " & PreAuthTxnId &
                                     " AND res_typ_id = (SELECT res_typ_id FROM response_types WHERE res_typ_code= 'MED_REC'))	ads_pre_auth_call_resp_id        " &
                                     " , (SELECT comments FROM ads_pre_auth_call_response WHERE  ads_pre_auth_call_resp_id = (SELECT                             " &
                                     "          MAX(ads_pre_auth_call_resp_id)                                                                                                                   " &
                                     " FROM  " &
                                     "     ads_pre_auth_call_response                                                                                            " &
                                     " WHERE " &
                                     "      ads_pre_aut_que_txn_id = " & PreAuthTxnId &
                                     "      AND res_typ_id = (SELECT res_typ_id FROM response_types WHERE res_typ_code= 'MED_REC')))	res_description          " &
                                  " FROM " &
                                     "  ads_pre_auth_queue_txns		apaqt " &
                                     "JOIN student_insurance_info	sii	    ON ( sii.stu_ins_info_id = apaqt.stu_ins_info_id )" &
                                     "JOIN students			        stu	    ON ( stu.stu_id = sii.stu_id )" &
                                     "JOIN groups			        g	    ON ( g.grp_id = stu.grp_id )" &
                                  " WHERE " &
                                     "  apaqt.ads_pre_aut_que_txn_id =  " & PreAuthTxnId

            Cmd = New OracleCommand(query, con)
            daPreAuth.SelectCommand = Cmd
            daPreAuth.Fill(dsPreAuth)

            For Each drPreAuth As DataRow In dsPreAuth.Tables(0).Rows
                l_PreAuth = New PreAuth
                l_PreAuth.ads_pre_aut_que_txn_id = drPreAuth("ads_pre_aut_que_txn_id").ToString
                l_PreAuth.record_status = drPreAuth("record_status").ToString
                l_PreAuth.carriername = drPreAuth("carriername").ToString
                If drPreAuth("outbound_req_date").ToString <> "" Then
                    l_PreAuth.outbound_req_date = Format(Convert.ToDateTime(drPreAuth("outbound_req_date")), "MM-dd-yyyy")
                Else
                    l_PreAuth.outbound_req_date = drPreAuth("outbound_req_date").ToString
                End If
                l_PreAuth.outbound_type = drPreAuth("outbound_type").ToString
                l_PreAuth.address1 = drPreAuth("address1").ToString
                l_PreAuth.address2 = drPreAuth("address2").ToString
                l_PreAuth.city = drPreAuth("city").ToString
                l_PreAuth.state = drPreAuth("state").ToString
                l_PreAuth.zip = drPreAuth("zip").ToString
                l_PreAuth.fax_number = drPreAuth("fax_number").ToString
                l_PreAuth.attention_to = drPreAuth("attention_to").ToString
                l_PreAuth.inj_inc_id = drPreAuth("inj_inc_id").ToString
                l_PreAuth.outbound_status = drPreAuth("outbound_status").ToString
                l_PreAuth.res_description = drPreAuth("res_description").ToString
                l_PreAuth.ads_pre_auth_call_resp_id = drPreAuth("ads_pre_auth_call_resp_id").ToString
                l_PreAuth.studentname = drPreAuth("studentname").ToString
                If drPreAuth("followup_date").ToString <> "" Then
                    l_PreAuth.followup_date = Format(Convert.ToDateTime(drPreAuth("followup_date")), "MM-dd-yyyy")
                Else
                    l_PreAuth.followup_date = drPreAuth("followup_date").ToString
                End If
                l_PreAuth.school_name = drPreAuth("school_name").ToString

                l_PreAuth.ErrMsg = "SUCCESS"
                PreAuthlist.Add(l_PreAuth)
            Next
        Catch ex As Exception
            l_PreAuth = New PreAuth
            l_PreAuth.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PreAuthlist.Add(l_PreAuth)
        Finally
            dsPreAuth.Clear()
            daPreAuth.Dispose()
            Cmd.Dispose()
            con.Close()
        End Try
        Return PreAuthlist
    End Function

    Public Class PreAuth
        Private _ads_pre_aut_que_txn_id As String
        Private _record_status As String
        Private _carriername As String
        Private _outbound_req_date As String
        Private _outbound_type As String
        Private _outbound_status As String
        Private _res_description As String
        Private _ads_pre_auth_call_resp_id As String
        Private _address1 As String
        Private _address2 As String
        Private _city As String
        Private _state As String
        Private _zip As String
        Private _fax_number As String
        Private _attention_to As String
        Private _studentname As String
        Private _followup_date As String
        Private _school_name As String
        Private _inj_inc_id As String
        Private _ErrMsg As String
        Public Property ads_pre_aut_que_txn_id() As String
            Get
                Return Me._ads_pre_aut_que_txn_id
            End Get
            Set(ByVal value As String)
                If Me._ads_pre_aut_que_txn_id <> value Then
                    Me._ads_pre_aut_que_txn_id = value
                End If
            End Set
        End Property
        Public Property record_status() As String
            Get
                Return Me._record_status
            End Get
            Set(ByVal value As String)
                If Me._record_status <> value Then
                    Me._record_status = value
                End If
            End Set
        End Property
        Public Property inj_inc_id() As String
            Get
                Return Me._inj_inc_id
            End Get
            Set(ByVal value As String)
                If Me._inj_inc_id <> value Then
                    Me._inj_inc_id = value
                End If
            End Set
        End Property
        Public Property carriername() As String
            Get
                Return Me._carriername
            End Get
            Set(ByVal value As String)
                If Me._carriername <> value Then
                    Me._carriername = value
                End If
            End Set
        End Property
        Public Property outbound_req_date() As String
            Get
                Return Me._outbound_req_date
            End Get
            Set(value As String)
                If Me._outbound_req_date <> value Then
                    Me._outbound_req_date = value
                End If
            End Set
        End Property
        Public Property outbound_type() As String
            Get
                Return Me._outbound_type
            End Get
            Set(ByVal value As String)
                If Me._outbound_type <> value Then
                    Me._outbound_type = value
                End If
            End Set
        End Property
        Public Property outbound_status() As String
            Get
                Return Me._outbound_status
            End Get
            Set(ByVal value As String)
                If Me._outbound_status <> value Then
                    Me._outbound_status = value
                End If
            End Set
        End Property
        Public Property res_description() As String
            Get
                Return Me._res_description
            End Get
            Set(ByVal value As String)
                If Me._res_description <> value Then
                    Me._res_description = value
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
        Public Property address1() As String
            Get
                Return Me._address1
            End Get
            Set(ByVal value As String)
                If Me._address1 <> value Then
                    Me._address1 = value
                End If
            End Set
        End Property
        Public Property address2() As String
            Get
                Return Me._address2
            End Get
            Set(ByVal value As String)
                If Me._address2 <> value Then
                    Me._address2 = value
                End If
            End Set
        End Property
        Public Property city() As String
            Get
                Return Me._city
            End Get
            Set(ByVal value As String)
                If Me._city <> value Then
                    Me._city = value
                End If
            End Set
        End Property
        Public Property state() As String
            Get
                Return Me._state
            End Get
            Set(ByVal value As String)
                If Me._state <> value Then
                    Me._state = value
                End If
            End Set
        End Property
        Public Property zip() As String
            Get
                Return Me._zip
            End Get
            Set(ByVal value As String)
                If Me._zip <> value Then
                    Me._zip = value
                End If
            End Set
        End Property
        Public Property fax_number() As String
            Get
                Return Me._fax_number
            End Get
            Set(ByVal value As String)
                If Me._fax_number <> value Then
                    Me._fax_number = value
                End If
            End Set
        End Property
        Public Property attention_to() As String
            Get
                Return Me._attention_to
            End Get
            Set(ByVal value As String)
                If Me._attention_to <> value Then
                    Me._attention_to = value
                End If
            End Set
        End Property

        Public Property studentname() As String
            Get
                Return Me._studentname
            End Get
            Set(ByVal value As String)
                If Me._studentname <> value Then
                    Me._studentname = value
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

        Public Property school_name() As String
            Get
                Return Me._school_name
            End Get
            Set(ByVal value As String)
                If Me._school_name <> value Then
                    Me._school_name = value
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

    'Added by Bilal.J on 14-Feb-2019-End

    <WebMethod(EnableSession:=True)>
    Public Shared Function ResendPreAuth(ByVal AdsPreAuthQueTxnId As String, ByVal CarrierName As String, ByVal Address1 As String, ByVal Address2 As String, ByVal City As String, ByVal State As String, ByVal Zip As String, ByVal OutboundType As String,
                                          ByVal AttentionTo As String, ByVal FaxNumber As String, ByVal resdescription As String, ByVal AdsPreAuthCallRespId As String) As String
        Dim l_conStr As New ConnString
        Dim Con As New OracleConnection
        Con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Cmd As New OracleCommand
        Dim retMsg As String = "SUCCESS"

        Try
            Con.Open()
            Dim ErrMsg As New OracleParameter
            Cmd = New OracleCommand("ADS_PRE_AUTH_PKG.RESEND_PRE_AUTH_FAX", Con)
            Cmd.CommandType = Data.CommandType.StoredProcedure
            Cmd.Parameters.Add("P_ADS_PRE_AUT_QUE_TXN_ID", OracleType.Number, 10).Value = AdsPreAuthQueTxnId
            Cmd.Parameters.Add("P_CARRIER_NAME", OracleType.VarChar, 125).Value = CarrierName
            Cmd.Parameters.Add("P_OUTBOUND_TYPE", OracleType.VarChar, 10).Value = OutboundType
            Cmd.Parameters.Add("P_ADDRESS1", OracleType.VarChar, 60).Value = Address1
            Cmd.Parameters.Add("P_ADDRESS2", OracleType.VarChar, 60).Value = Address2
            Cmd.Parameters.Add("P_CITY", OracleType.VarChar, 30).Value = City
            Cmd.Parameters.Add("P_STATE", OracleType.VarChar, 2).Value = State
            Cmd.Parameters.Add("P_ZIP", OracleType.VarChar, 10).Value = Zip
            Cmd.Parameters.Add("P_FAX_NUMBER", OracleType.VarChar, 20).Value = FaxNumber
            Cmd.Parameters.Add("P_ATTENTION_TO", OracleType.VarChar, 60).Value = AttentionTo
            Cmd.Parameters.Add("P_COMMENTS", OracleType.VarChar, 4000).Value = resdescription
            Cmd.Parameters.Add("P_ADS_PRE_AUTH_CALL_RESP_ID", OracleType.Number, 10).Value = AdsPreAuthCallRespId

            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value <> "SUCCESS" Then
                retMsg = " Problem In Resend Records. Please contact Administrator " & ErrMsg.Value.ToString
            End If
        Catch ex As Exception
            retMsg = " Problem In Resend Records. Please contact Administrator " & ex.Message.ToString.Replace("""", "'")
        Finally
            Cmd.Dispose()
            Con.Dispose()
            Con.Close()
        End Try
        Return retMsg
    End Function
End Class
