'=====================================================================================
'' Purpose : Verification of Insurance (VOI) Queue

''   Who                    When                    What  
'' ----------              -----------             -------
'' Balkis                 10-May-2016             Initial
''
'' Balkis                 27-Jun-2016             Show alert if ads_elig_def_prov is not assigned for the group.
''
'' Balkis                 15-Jul-2016             Modified based on source "NO_INS_MAPPING" and "EDI_PENDING".
''
'' Balkis                 20-Jul-2016             Change edi_271_in_det_id into orig_edi_271_in_det_id in GetVOIWindow and BindEDIRejReasons functions.
''
'' Balkis                 22-Jul-2016             To fix the issue while clicking ID card front and back attachment in ucInsuranceInfo.ascx.
''
'' Balkis                 27-Jul-2016             Remove replace from sRequest variable in getEDIRealtimeResponse webmethod.
''
'' Balkis                 28-Jul-2016             Modified to include NPI type and HC NPI option.
''                                                Show alert if eligibility payer id is missing.
''
'' Balkis                 02-Aug-2016             Changed the datafield for request month into "request_for_date" from "creation_date".
''                                                Add request_for_date as one of the parameter in getEDIRealtimeResponse pagemethod.
''                                                Show additional information in edi rejected reasons window.
''                                                Show edi rejected reasons in VOI History window based on edi_voi_work_que_id in histories.
''
'' Santhi                 16-Aug-2016             Changed the EDI Reject Reason Query, add parameter for BindEDIRejReasons WebService
''
'' Santhi                 18-Aug-2016             Added columns (Additional Info Type, Additional Info For, Additional Info Value) for showing Additional Information
''
'' Santhi                 19-Aug-2016             Added JOIN Condition in BindAddlInfo function
''
'' Balkis                 02-Sep-2016             Modified query in BindEDIRejReasons function.
''
'' Balkis                 06-Sep-2016             Add Get Records & Clear Filter Button to get the records based on filter condition. 
''                                                Add EnableLinqExpressions="false" property to rgVOIQueue to prevent error while filtering.
''                                                Add Home and locar carrier. Show carrier info in VOI Window. 
''                                                While save, update benefit phone number based on the selected carrier.
''
'' Balkis                 16-Sep-2016             Show EDIOutBatchID and filename in exception.
''
'' Balkis                 20-Sep-2016             Show "EDI Report link" when the source is EDI_REJECTED.
''                                                If the carrier is BCBS, show the payer list in combobox and based on selection, EDI Real Time Request will be send.
''                                                Change "EDI Rejections/Additional Info" link button into imagebutton.
''
'' Balkis                 23-Sep-2016             Add thread.sleep and check whether EDI 271 response file exists in getEDIRealtimeResponse pagemethod.
''
'' Balkis                 26-Sep-2016             Modified getEDIRealtimeResponse web method.
''
'' Balkis                 26-Sep-2016             Clear rcbEDIReqTo values, hfPMInsCarID and hfGrpID in rwVOI_OnClientClose.
''
'' KKSri                  26-Sep-2016             Added Flush command before closing the response file
''
'' Balkis                 30-Sep-2016             Added validations before sending EDI Realtime Request.
''
'' Poorna K               12-Oct-2017             Client side conversion.
''
'' Poorna K               20-Dec-2017             Rebind the grid to the current page and select the next record after VOI save.
''
'' Poorna K               09-Jan-2018             Rebind the grid to the current page and select the next record after ImgRealTimeReq save.
'' 
'' Gayathri D             16-Apr-2018             Added a condition for not showing the 'SELFPAY - UNBILLABLE' students in VOI Queue Grid.
''
''Sri Sruthi Lakshmi V    13-Nov-2018             Changed Report path calling from New Server.
''
'' Miranda,Mohana         07-Apr-2020             Changed to Char datatype for the output oracle parameter for cloud migration
''
'' Nivetha P              08-Feb-2024             Removed imgbtnInsurance column in rgVOIQueue and added imgbtnInsurance in rwVOI.
'=========================================================================================================================================================

Imports System.Data.OracleClient
Imports Telerik.Web.UI
Imports System.Web.Services
Imports System.Data
Imports System.IO
Imports System.Web
Imports System.Xml
Imports System.Collections.Generic
Imports System.ServiceModel.Security
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms
Imports System.Threading
Imports ReportsWS


Partial Class PM_VOIQueueNew
    Inherits System.Web.UI.Page
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim l_connstr As New ConnString
    Dim wsBackStage As New wsBackStage

    Protected Sub Page_Load(sender As Object, e As System.EventArgs) Handles Me.Load
        If Session("username") Is Nothing Then
            ScriptManager.RegisterStartupScript(Page, Me.GetType(), "Redirect Script", "RedirectToWelcomeScreen();", True)
            Exit Sub
        End If
        con.ConnectionString = l_connstr.GetConnString(Session("UserName"), Session("login_pwd"), Session("login_db"), "")
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPMSystem.asmx"))
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetUsers(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData()
        Dim itemData As RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)
        Dim query As String

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If

        If context("username") <> "" Then
            query = " SELECT " &
                        " ou.username username " &
                        " , ou.org_usr_id " &
                    " FROM " &
                        " organization_users ou " &
                    " WHERE " &
                        " ou.username IN ( 'ECS', '" & context("username").ToString() & "' ) " &
                        " OR EXISTS ( " &
                                    " SELECT " &
                                        " 1 " &
                                    " FROM " &
                                        " group_amd_billing_info gabi " &
                                    " WHERE " &
                                        " ou.org_usr_id = gabi.acc_mgr_org_usr_id  " &
                                " ) " &
                        " OR EXISTS ( " &
                                    " SELECT " &
                                        " 1 " &
                                    " FROM " &
                                        " amd_routing_rules  arr " &
                                    " WHERE " &
                                        " arr.org_usr_id = ou.org_usr_id " &
                                        " AND arr.voi_user_flag = 'Y'  " &
                                " ) " &
                    " ORDER BY " &
                        " ou.username "
        End If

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
                itemData.Text = dtRow("username").ToString()
                itemData.Value = dtRow("org_usr_id").ToString()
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

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetVOIQueue(ByVal OrgUserID As String, ByVal pageIndex As Int32, ByVal pageSize As Int32, ByVal sortExp As String, ByVal filterExpList As List(Of GridFilterExpression)) As System.Collections.Generic.IList(Of VOIQueue)
        Dim con As New OracleConnection
        Dim l_connstr As New ConnString
        con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim l_VOIQueue As New VOIQueue
        Dim query, filterExpressionVal As String
        Dim l_sortExpression As String
        Dim VOIQueueList As New System.Collections.Generic.List(Of VOIQueue)
        Dim fromRecNo, toRecNo As Integer
        Dim l_filterExpression As String = ""

        If HttpContext.Current.Session("username") Is Nothing Then
            l_VOIQueue = New VOIQueue
            l_VOIQueue.ErrMsg = "Session Expired"
            VOIQueueList.Add(l_VOIQueue)
            Return VOIQueueList
        End If

        l_sortExpression = " ORDER BY " & If(sortExp = String.Empty, "ReqForDate,request_date,grp_num,student_name", sortExp) & ",edi_voi_work_que_id"

        fromRecNo = (pageIndex * pageSize) + 1
        toRecNo = fromRecNo + pageSize - 1

        For Each expression As GridFilterExpression In filterExpList
            expression.FieldValue = expression.FieldValue.Trim
            filterExpressionVal = wsBackStage.GetFilterExpression(expression)
            If filterExpressionVal <> "" Then
                If l_filterExpression <> "" Then
                    l_filterExpression = l_filterExpression + " AND " + filterExpressionVal
                Else
                    If filterExpressionVal <> "" Then
                        l_filterExpression = " AND " + filterExpressionVal
                    End If
                End If
            End If
        Next

        Try
            query = " SELECT * FROM ( " &
                            " SELECT " &
                                            " q.* " &
                                            " , Count(*) OVER() VOICount" &
                                                " , ROW_NUMBER() OVER ( " & l_sortExpression & " ) rnum " &
                                                " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                            " FROM ( " &
                                    " SELECT " &
                                        " * " &
                                        " FROM ( " &
                                            " SELECT " &
                                                " voi.source " &
                                                " , voi.status " &
                                                " , voi.grp_id " &
                                                " , voi.org_usr_id " &
                                                " , voi.edi_voi_work_que_id " &
                                                " , voi.stu_ins_info_id " &
                                                " , voi.stu_id " &
                                                " , g.grp_num " &
                                                " , g.name " &
                                                " , pty.name" &
                                                " || DECODE(pty.suffix, NULL, NULL, ' ' || trim(pty.suffix) ) " &
                                                " || NVL2 (pty.first_name, ', ' || pty.first_name, NULL) " &
                                                " || NVL2 (pty.middle_initial, ' ' || pty.middle_initial, NULL)	        student_name " &
                                                " , stu.student_id " &
                                                " , pic.vivature_payer_desc " &
                                                " , ou.username                                     owner " &
                                                " , TRIM(TO_CHAR(voi.request_for_date, 'MONTH')) || ' ' || TO_CHAR(voi.request_for_date, 'RRRR')    ReqForDate " &
                                                " , voi.request_date  " &
                                            " FROM " &
                                                " edi_voi_work_queue                    voi " &
                                                " JOIN organization_users               ou      ON (ou.org_usr_id = voi.org_usr_id) " &
                                                " JOIN groups                           g        ON (g.grp_id = voi.grp_id) " &
                                                " JOIN students                         stu     ON (stu.stu_id = voi.stu_id) " &
                                                " JOIN parties                          pty ON (pty.pty_id = stu.pty_id) " &
                                                " JOIN student_insurance_info           sii      ON (sii.stu_ins_info_id = voi.stu_ins_info_id) " &
                                                " LEFT JOIN pm_insurance_carriers       pic     ON (pic.pm_ins_car_id = sii.pm_ins_car_id) " &
                                            " WHERE " &
                                                " voi.status <> 'REPROCESS' " &
                                                " AND stu.ads_bill_pay_option = 'INSURANCE' " &
                                                " AND voi.complete_flag = 'N' " &
                                                " AND " &
                                                " ( " &
                                                    " ( " &
                                                        OrgUserID & " <> 0 " &
                                                        " AND " &
                                                        " ou.org_usr_id = " & OrgUserID &
                                                    " ) " &
                                                " OR " &
                                                    OrgUserID & " = 0 " &
                                                " ) " &
                                        " ) " &
                            " ) q WHERE  1 = 1 " & l_filterExpression.ToUpper &
                        " ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo

            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            For Each dr As DataRow In ds.Tables(0).Rows
                l_VOIQueue = New VOIQueue
                l_VOIQueue.edi_voi_work_que_id = dr("edi_voi_work_que_id").ToString
                l_VOIQueue.stu_ins_info_id = dr("stu_ins_info_id").ToString
                l_VOIQueue.ReqForDate = dr("ReqForDate").ToString
                l_VOIQueue.owner = dr("owner").ToString
                l_VOIQueue.source = dr("source").ToString
                l_VOIQueue.name = dr("name").ToString
                l_VOIQueue.student_name = dr("student_name").ToString
                l_VOIQueue.vivature_payer_desc = dr("vivature_payer_desc").ToString
                l_VOIQueue.status = dr("status").ToString
                l_VOIQueue.stu_id = dr("stu_id").ToString
                l_VOIQueue.grp_id = dr("grp_id").ToString
                l_VOIQueue.ErrMsg = "SUCCESS"
                l_VOIQueue.RowCount = dr("VOICount").ToString
                VOIQueueList.Add(l_VOIQueue)
            Next

        Catch ex As Exception
            l_VOIQueue = New VOIQueue
            l_VOIQueue.ErrMsg = ex.Message.ToString.Replace("""", "'")
            VOIQueueList.Add(l_VOIQueue)
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return VOIQueueList
    End Function

    Public Class VOIQueue
        Private _edi_voi_work_que_id As String
        Private _stu_ins_info_id As String
        Private _ReqForDate As String
        Private _owner As String
        Private _source As String
        Private _name As String
        Private _student_name As String
        Private _vivature_payer_desc As String
        Private _status As String
        Private _stu_id As String
        Private _grp_id As String
        Private _errMsg As String
        Private _RowCount As String

        Public Property edi_voi_work_que_id() As String
            Get
                Return Me._edi_voi_work_que_id
            End Get
            Set(ByVal value As String)
                If Me._edi_voi_work_que_id <> value Then
                    Me._edi_voi_work_que_id = value
                End If
            End Set
        End Property

        Public Property stu_ins_info_id() As String
            Get
                Return Me._stu_ins_info_id
            End Get
            Set(ByVal value As String)
                If Me._stu_ins_info_id <> value Then
                    Me._stu_ins_info_id = value
                End If
            End Set
        End Property

        Public Property ReqForDate() As String
            Get
                Return Me._ReqForDate
            End Get
            Set(ByVal value As String)
                If Me._ReqForDate <> value Then
                    Me._ReqForDate = value
                End If
            End Set
        End Property

        Public Property owner() As String
            Get
                Return Me._owner
            End Get
            Set(ByVal value As String)
                If Me._owner <> value Then
                    Me._owner = value
                End If
            End Set
        End Property

        Public Property source() As String
            Get
                Return Me._source
            End Get
            Set(ByVal value As String)
                If Me._source <> value Then
                    Me._source = value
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

        Public Property student_name() As String
            Get
                Return Me._student_name
            End Get
            Set(ByVal value As String)
                If Me._student_name <> value Then
                    Me._student_name = value
                End If
            End Set
        End Property

        Public Property vivature_payer_desc() As String
            Get
                Return Me._vivature_payer_desc
            End Get
            Set(ByVal value As String)
                If Me._vivature_payer_desc <> value Then
                    Me._vivature_payer_desc = value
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

        Public Property ErrMsg() As String
            Get
                Return _errMsg
            End Get
            Set(ByVal value As String)
                If Me._errMsg <> value Then
                    Me._errMsg = value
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

    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetEDIReqTo(ByVal context As RadComboBoxContext) As RadComboBoxData
        Dim comboData As New RadComboBoxData
        Dim l_sqlconnstr As New ConnString
        Dim itemData As New RadComboBoxItemData
        Dim result As New Generic.List(Of RadComboBoxItemData)(context.NumberOfItems)
        Dim query As String
        Dim wherecond As String = ""

        If HttpContext.Current.Session("UserName") Is Nothing Then
            itemData = New RadComboBoxItemData()
            itemData.Text = "Session Expired"
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
            Return comboData
        End If


        query = " SELECT " &
                          " sequence " &
                          " , elig_payer_id " &
                          " , elig_payer_name           payerName " &
                          " , vivature_payer_desc       vivPayerName " &
                " FROM " &
                          " edi_voi_bcbs_hubs " &
                " UNION ALL " &
                " SELECT " &
                          " 1000  sequence " &
                          " , pic.elig_payer_id " &
                          " , pic.payer_name                            payerName " &
                          " , pic.vivature_payer_desc || ' - (Home)'    vivPayerName " &
                " FROM " &
                          " pm_insurance_carriers pic " &
                " WHERE " &
                          " pic.pm_ins_car_id = " & context("PM_INS_CAR_ID") &
                " UNION ALL " &
                " SELECT " &
                          " 2000  sequence " &
                          " , bill_pic.elig_payer_id " &
                          " , bill_pic.payer_name                               payerName " &
                          " , bill_pic.vivature_payer_desc || ' - (Local)'      vivPayerName " &
                " FROM " &
                          " ins_car_billing_lookup icbl  " &
                          " JOIN pm_insurance_carriers      bill_pic ON (icbl.billing_pm_ins_car_id = bill_pic.pm_ins_car_id) " &
                " WHERE " &
                            " icbl.pm_ins_car_id = " & context("PM_INS_CAR_ID") &
                            " AND icbl.grp_id = " & context("GRP_ID") &
                " ORDER BY " &
                            " sequence "


        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand(query, con)
        Dim daEDIReqTo As New OracleDataAdapter(cmd)
        Dim dtEDIReqTo As New DataTable()

        Try
            Dim items As New Generic.List(Of RadComboBoxItem)
            con.Open()
            daEDIReqTo.Fill(dtEDIReqTo)

            For Each dtRow As DataRow In dtEDIReqTo.Rows
                itemData = New RadComboBoxItemData()
                itemData.Value = dtRow("sequence").ToString()
                itemData.Text = dtRow("vivPayerName").ToString()
                itemData.Attributes("EligPayerID") = dtRow("elig_payer_id").ToString()
                itemData.Attributes("EligPayerName") = dtRow("payerName").ToString()
                result.Add(itemData)
            Next

            comboData.Items = result.ToArray()
        Catch ex As Exception
            itemData = New RadComboBoxItemData()
            itemData.Text = "Error"
            itemData.Attributes("ErrorMsg") = ex.Message.ToString.Replace("""", "'")
            itemData.Value = "0"
            result.Add(itemData)
            comboData.Items = result.ToArray()
        Finally
            daEDIReqTo.Dispose()
            dtEDIReqTo.Dispose()
            cmd.Dispose()
            con.Close()
        End Try
        Return comboData
    End Function

    Protected Sub lnkInsCardFrontImg_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        ViewAttachments(hfFrontInsCardAttID.Value)
    End Sub

    Protected Sub lnkInsCardBackImg_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        ViewAttachments(hfBackInsCardAttID.Value)
    End Sub

    Private Sub ViewAttachments(ByVal att_id As String)
        Dim _FileName As String
        Dim Report_file_name As New OracleParameter
        Try
            'Open Database Connecton
            con = New OracleConnection(l_connstr.GetSqlConnString(Session("username"), Session("login_pwd"), Session("login_db")))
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

        Catch ex As Exception
            RadAjaxManager.GetCurrent(Me.Page).Alert(ex.Message)
            _FileName = Server.MapPath("EmptyFile.txt")
        Finally
            cmd.Dispose()
            'Close database connections
            con.Close()
        End Try

        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
            _FileName = Report_file_name.Value
        Else
            _FileName = Server.MapPath("EmptyFile.txt")
        End If

        Response.Clear()
        Response.AddHeader("Content-disposition", "attachment; filename=" & _FileName)
        If UCase(Request.Browser.Browser) = "APPLEMAC-SAFARI" And UCase(Right(_FileName, 4)) = ".PDF" Then
            Response.ContentType = "application/pdf"
        Else
            Response.ContentType = "application/octet-stream"
        End If

        If File.Exists(Session("blob_dir") & Report_file_name.Value) Then
            Response.TransmitFile(Session("blob_dir") & Report_file_name.Value)
        End If
        Response.End()
    End Sub

    <WebMethod()>
    Public Shared Function getEDIRealtimeResponse(ByVal grpID As String, ByVal hcID As String, ByVal stuInsInfoID As String, ByVal pmInsCarID As String, ByVal VOIWorkQueID As String, ByVal reqType As String, ByVal respMemo As String, ByVal compFlag As String, ByVal subFirstName As String, ByVal subLastName As String, ByVal subGender As String, ByVal subDOB As String, ByVal patFirstName As String, ByVal patLastName As String, ByVal patMI As String, ByVal patSuffix As String, ByVal patGender As String, ByVal patDOB As String, ByVal policyNum As String, ByVal subPatRel As String, ByVal NPIType As String, ByVal NPI As String, ByVal NPIName As String, ByVal reqForDate As String, ByVal BCBSEligPayerID As String, ByVal BCBSEligPayerName As String) As String
        Dim fileName As String = ""

        Dim myService As New EligXmlRTProd.ServiceClient
        Dim myResponse As EligXmlRTProd.COREEnvelopeRealTimeResponse
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim l_msg, l_result, l_innerXML, l_EDI270OutBatID, l_EDI270OutDetID, l_edi_voi_work_que_id, l_followup_edi_flag, l_status As New OracleParameter
        Dim result As String = "SUCCESS|"

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "ERROR|Session Expired"
            Return result
        End If

        Try
            Dim sQuery As String = " DECLARE " &
                                                        " l_edi_270_out_bat_id number ; " &
                                                        " l_message VARCHAR2 (4000) ;" &
                                                        " l_edi_270_out_det_id number ; " &
                                                        " l_msg           VARCHAR2 (4000) ; " &
                                                        " BEGIN " &
                                                        " INSERT INTO edi_270_out_batches (request_type) VALUES ('REAL_TIME') RETURNING edi_270_out_bat_id INTO l_edi_270_out_bat_id; " &
                                                        " INSERT INTO edi_270_out_details  " &
                                                        "       (edi_270_out_bat_id " &
                                                        "       , grp_id " &
                                                        "       ,hc_id " &
                                                        "       ,stu_ins_info_id " &
                                                        "       ,pm_ins_car_id " &
                                                        "       ,bcbs_elig_payer_id " &
                                                        "       ,bcbs_elig_payer_name) " &
                                                        " VALUES " &
                                                        "       (l_edi_270_out_bat_id " &
                                                        "       , :P_GRP_ID " &
                                                        "       , :P_HC_ID " &
                                                        "       , :P_STU_INS_INFO_ID " &
                                                        "       , :P_PM_INS_CAR_ID " &
                                                        "       , :P_BCBS_ELIG_PAYER_ID " &
                                                        "       , :P_BCBS_ELIG_PAYER_NAME) " &
                                                        " RETURNING edi_270_out_det_id INTO :P_EDI_270_OUT_DET_ID;  " &
                                                        " edi_voi_pkg.edi_create_270_xml( " &
                                                        "       P_EDI_270_OUT_BAT_ID	=> l_edi_270_out_bat_id " &
                                                        "       , P_RESULT		=> l_message " &
                                                        "       , P_INNER_XML		=> :P_INNER_XML " &
                                                        "       , P_SUB_LAST_NAME	=> :P_SUB_LAST_NAME " &
                                                        "       , P_SUB_FIRST_NAME => :P_SUB_FIRST_NAME " &
                                                        "       , P_SUB_DOB => :P_SUB_DOB" &
                                                        "       , P_SUB_GENDER => :P_SUB_GENDER " &
                                                        "       , P_PAT_LAST_NAME => :P_PAT_LAST_NAME " &
                                                        "       , P_PAT_FIRST_NAME => :P_PAT_FIRST_NAME " &
                                                        "       , P_PAT_MIDDLE_NAME => :P_PAT_MIDDLE_INITIAL " &
                                                        "       , P_PAT_DOB => :P_PAT_DOB " &
                                                        "       , P_PAT_GENDER => :P_PAT_GENDER " &
                                                        "       , P_RELATIONSHIP => :P_SUB_PAT_RELATION " &
                                                        "       , P_POLICY_NUM => :P_POLICY_NUMBER " &
                                                        "       , P_PROV_TYPE => :P_PROV_TYPE " &
                                                        "       , P_PROV_NPI => :P_PROV_NPI " &
                                                        "       , P_PROV_NAME => :P_PROV_NAME " &
                                                        "       , P_REQUEST_FOR_DATE => :P_REQUEST_FOR_DATE " &
                                                        " ) ; " &
                                                        "   IF l_message <> 'SUCCESS' THEN " &
                                                        "       :P_MESSAGE := l_message ; " &
                                                        "       ROLLBACK ; " &
                                                        "       return ; " &
                                                        "   END IF ; " &
                                                        " :P_EDI_270_OUT_BAT_ID := l_edi_270_out_bat_id ;" &
                                                        " :P_MESSAGE := 'SUCCESS' ; " &
                                                        " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                        "       :P_MESSAGE := SQLERRM ; " &
                                                        "       ROLLBACK ; " &
                                                        " END ; "
            con.Open()
            cmd = New OracleCommand(sQuery, con)
            cmd.Parameters.Add("P_GRP_ID", OracleType.Number, 10).Value = grpID
            cmd.Parameters.Add("P_HC_ID", OracleType.Number, 10).Value = hcID
            cmd.Parameters.Add("P_STU_INS_INFO_ID", OracleType.Number, 10).Value = stuInsInfoID
            cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = pmInsCarID
            cmd.Parameters.Add("P_SUB_FIRST_NAME", OracleType.VarChar, 40).Value = subFirstName
            cmd.Parameters.Add("P_SUB_LAST_NAME", OracleType.VarChar, 40).Value = subLastName
            cmd.Parameters.Add("P_SUB_GENDER", OracleType.VarChar, 6).Value = subGender
            If subDOB = "" Then
                cmd.Parameters.Add("P_SUB_DOB", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_SUB_DOB", OracleType.DateTime).Value = subDOB
            End If
            cmd.Parameters.Add("P_PAT_FIRST_NAME", OracleType.VarChar, 40).Value = patFirstName
            cmd.Parameters.Add("P_PAT_LAST_NAME", OracleType.VarChar, 40).Value = patLastName
            cmd.Parameters.Add("P_PAT_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = patMI
            cmd.Parameters.Add("P_PAT_GENDER", OracleType.VarChar, 6).Value = patGender
            If patDOB = "" Then
                cmd.Parameters.Add("P_PAT_DOB", OracleType.DateTime).Value = DBNull.Value
            Else
                cmd.Parameters.Add("P_PAT_DOB", OracleType.DateTime).Value = patDOB
            End If
            cmd.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = policyNum
            cmd.Parameters.Add("P_SUB_PAT_RELATION", OracleType.VarChar, 10).Value = subPatRel
            cmd.Parameters.Add("P_PROV_TYPE", OracleType.VarChar, 12).Value = NPIType
            cmd.Parameters.Add("P_PROV_NPI", OracleType.VarChar, 12).Value = NPI
            cmd.Parameters.Add("P_PROV_NAME", OracleType.VarChar, 40).Value = NPIName
            cmd.Parameters.Add("P_REQUEST_FOR_DATE", OracleType.DateTime).Value = reqForDate
            cmd.Parameters.Add("P_BCBS_ELIG_PAYER_ID", OracleType.Number, 10).Value = IIf(BCBSEligPayerID = "", DBNull.Value, BCBSEligPayerID)
            cmd.Parameters.Add("P_BCBS_ELIG_PAYER_NAME", OracleType.VarChar, 125).Value = BCBSEligPayerName

            l_EDI270OutBatID = New OracleParameter("P_EDI_270_OUT_BAT_ID", OracleType.Char, 20)
            l_EDI270OutBatID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_EDI270OutBatID)

            l_EDI270OutDetID = New OracleParameter("P_EDI_270_OUT_DET_ID", OracleType.Char, 20)
            l_EDI270OutDetID.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_EDI270OutDetID)

            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            l_msg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_msg)

            l_innerXML = New OracleParameter("P_INNER_XML", OracleType.Clob)
            l_innerXML.Direction = ParameterDirection.Output
            cmd.Parameters.Add(l_innerXML)
            cmd.ExecuteNonQuery()

            l_EDI270OutBatID.Value = l_EDI270OutBatID.Value.ToString().Trim()
            l_EDI270OutDetID.Value = l_EDI270OutDetID.Value.ToString().Trim()
            l_msg.Value = l_msg.Value.ToString().Trim()

            If l_msg.Value = "SUCCESS" Then

                Try
                    Dim prePayload As String = TryCast(l_innerXML.Value, OracleLob).Value()
                    Dim sRequest As String = prePayload
                    sRequest = "<![CDATA[" + sRequest + "]]>"
                    myService.ClientCredentials.ServiceCertificate.Authentication.CertificateValidationMode = X509CertificateValidationMode.None
                    myService.ClientCredentials.UserName.UserName = "orchestrate"
                    myService.ClientCredentials.UserName.Password = "blue!Pot25"

                    Dim senderID As String = "15G015G00"  ' l_sender_id --Assigned by Softcare   (used in real-time wrapper request)
                    Dim ReceiverID As String = "SOFTCARE" ' Hardcode
                    Dim payloadType As String = "XML_270" ' Hardcode
                    Dim processingMode As String = "RealTimeMode" ' HardCode
                    Dim payloadID As String = l_EDI270OutBatID.Value '"23" 
                    Dim timeStamp As String = DateTime.Now.Year & "-" & Format(DateTime.Now, "MM") & "-" & Format(DateTime.Now, "dd") & "T" & Format(DateTime.Now.Hour, "HH") & ":" & Format(DateTime.Now, "mm") & ":" & Format(DateTime.Now, "ss") & "Z" ' "2016-06-07T05:20:34Z" ' TimeStamp
                    Dim coreRuleVersion As String = "2.2.0" ' HardCode
                    Dim payload As String = sRequest

                    myResponse = myService.COREEnvelopeRealTimeRequest(payloadType, processingMode, payloadID, timeStamp, senderID, ReceiverID, coreRuleVersion, payload)

                    Dim fp As StreamWriter
                    Dim timeFormat As String = DateTime.Now.Month & DateTime.Now.Day & DateTime.Now.Year & DateTime.Now.Hour & DateTime.Now.Minute & DateTime.Now.Second
                    'fileName = "271_RESPONSE_" & l_EDI270OutBatID.Value & "_" & timeFormat & ".xml"
                    fileName = "271_RESPONSE_" & l_EDI270OutBatID.Value & ".xml"

                    ' fp = File.CreateText(HttpContext.Current.Session("blob_dir") & fileName)
                    File.WriteAllText(HttpContext.Current.Session("blob_dir") & fileName, myResponse.Payload.ToString)

                    myService.Close()
                    'fp.WriteLine(myResponse.Payload.ToString)
                    'fp.Flush()
                    'fp.Close()

                    If File.Exists(HttpContext.Current.Session("blob_dir") & fileName) Then

                        Try
                            cmd = New OracleCommand("EDI_VOI_PKG.EDI_271_WRAPPER", con)
                            cmd.CommandType = CommandType.StoredProcedure
                            cmd.Parameters.Add("P_EDI_270_OUT_BAT_ID", OracleType.Number, 10).Value = l_EDI270OutBatID.Value
                            cmd.Parameters.Add("P_EDI_270_OUT_DET_ID", OracleType.Number, 10).Value = l_EDI270OutDetID.Value
                            cmd.Parameters.Add("P_FILE_NAME", OracleType.VarChar, 35).Value = fileName

                            l_edi_voi_work_que_id = New OracleParameter("P_EDI_VOI_WORK_QUE_ID", OracleType.Number, 10)
                            l_edi_voi_work_que_id.Direction = ParameterDirection.InputOutput
                            l_edi_voi_work_que_id.Value = IIf(VOIWorkQueID = "", DBNull.Value, VOIWorkQueID)
                            cmd.Parameters.Add(l_edi_voi_work_que_id)

                            l_followup_edi_flag = New OracleParameter("P_FOLLOWUP_EDI_FLAG", OracleType.Char, 2)
                            l_followup_edi_flag.Direction = ParameterDirection.Output
                            cmd.Parameters.Add(l_followup_edi_flag)

                            l_status = New OracleParameter("P_STATUS", OracleType.Char, 40)
                            l_status.Direction = ParameterDirection.Output
                            cmd.Parameters.Add(l_status)

                            l_msg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                            l_msg.Direction = ParameterDirection.Output
                            cmd.Parameters.Add(l_msg)
                            cmd.ExecuteNonQuery()

                            l_followup_edi_flag.Value = l_followup_edi_flag.Value.ToString().Trim()
                            l_status.Value = l_status.Value.ToString().Trim()
                            l_msg.Value = l_msg.Value.ToString().Trim()

                            If l_msg.Value <> "SUCCESS" Then
                                result = "ERROR|" + l_msg.Value.ToString.Replace("""", "'") + " BatchOutID: " + l_EDI270OutBatID.Value + " FileName: " + fileName
                            Else
                                result = result + l_edi_voi_work_que_id.Value.ToString + "|" + l_followup_edi_flag.Value.ToString + "|" + l_status.Value.ToString
                            End If
                        Catch ex As Exception
                            result = ex.Message.ToString.Replace("""", "'")
                            cmd.Dispose()
                            con.Close()
                            Return result
                        Finally
                            cmd.Dispose()
                            con.Close()
                        End Try

                    Else
                        'Thread.Sleep(2000)
                        result = "ERROR|EDI 271 Response file does not exists."
                    End If

                Catch ex As Exception
                    result = ex.Message.ToString.Replace("""", "'")
                    cmd.Dispose()
                    con.Close()
                    Return result
                Finally
                    cmd.Dispose()
                    con.Close()
                End Try
            Else
                result = "ERROR|" + l_msg.Value.ToString.Replace("""", "'")
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod()>
    Public Shared Function BindEDIRejReasons(ByVal EDIWorkQueID As String, ByVal EDI270OutDetID As String) As System.Collections.Generic.IList(Of EDIRejReasons)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEDIRejRea As New OracleDataAdapter
        Dim dsEDIRejRea As New Data.DataSet
        Dim EDIRejReasonsList As New System.Collections.Generic.List(Of EDIRejReasons)
        Dim EDIRejReasons As New EDIRejReasons
        Dim query As String

        If HttpContext.Current.Session("username") Is Nothing Then
            EDIRejReasons = New EDIRejReasons
            EDIRejReasons.ErrMsg = "ERROR|Session Expired"
            EDIRejReasonsList.Add(EDIRejReasons)
            Return EDIRejReasonsList
        End If

        Try
            con.Open()
            query = " SELECT " &
                            " Err.reject_from " &
                            " , Err.reject_reason_code " &
                            " , Err.reject_reason_desc " &
                            " , Err.followup_action_code " &
                            " , Err.followup_action_desc " &
                    " FROM " &
                         " edi_271_reject_reasons Err " &
                         " LEFT JOIN edi_voi_work_queue eque   ON (eque.orig_edi_271_in_det_id = err.edi_271_in_det_id) " &
                    " WHERE " &
                                  " ( " &
                                        " ( " &
                                                " :P_EDI_VOI_WORK_QUE_ID IS NOT NULL " &
                                        " AND " &
                                                " EXISTS " &
                                                " ( " &
                                                        "SELECT 1 " &
                                                        " FROM " &
                                                            " edi_voi_work_queue e_que " &
                                                        " WHERE " &
                                                            " NVL(e_que.edi_271_in_det_id, e_que.orig_edi_271_in_det_id) = Err.edi_271_in_det_id " &
                                                            " AND e_que.edi_voi_work_que_id = :P_EDI_VOI_WORK_QUE_ID " &
                                                " ) " &
                                        " ) " &
                                    " OR " &
                                        " ( " &
                                                " :P_EDI_270_OUT_DET_ID IS NOT NULL " &
                                        " AND " &
                                                " EXISTS " &
                                                " ( " &
                                                        " SELECT  " &
                                                                " 1 " &
                                                        " FROM " &
                                                                " edi_271_in_details  e_dtl " &
                                                        " WHERE " &
                                                                " e_dtl.edi_271_in_det_id = Err.edi_271_in_det_id " &
                                                                " AND e_dtl.edi_270_out_det_id = :P_EDI_270_OUT_DET_ID " &
                                                " ) " &
                                        " ) " &
                                " ) " &
                    " ORDER BY " &
                        " err.reject_reason_code "

            cmd = New OracleCommand(query, con)
            If EDIWorkQueID <> "" Then
                cmd.Parameters.Add("P_EDI_VOI_WORK_QUE_ID", OracleType.Number, 10).Value = EDIWorkQueID
            Else
                cmd.Parameters.Add("P_EDI_VOI_WORK_QUE_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            If EDI270OutDetID <> "" Then
                cmd.Parameters.Add("P_EDI_270_OUT_DET_ID", OracleType.Number, 10).Value = EDI270OutDetID
            Else
                cmd.Parameters.Add("P_EDI_270_OUT_DET_ID", OracleType.Number, 10).Value = DBNull.Value
            End If
            daEDIRejRea.SelectCommand = cmd
            daEDIRejRea.Fill(dsEDIRejRea)

            For Each drEDIRejRea As DataRow In dsEDIRejRea.Tables(0).Rows
                EDIRejReasons = New EDIRejReasons
                EDIRejReasons.rejectFrom = drEDIRejRea("reject_from").ToString
                EDIRejReasons.rejectReasonCode = drEDIRejRea("reject_reason_code").ToString
                EDIRejReasons.rejectReasonDesc = drEDIRejRea("reject_reason_desc").ToString
                EDIRejReasons.followupActionCode = drEDIRejRea("followup_action_code").ToString
                EDIRejReasons.followupActionDesc = drEDIRejRea("followup_action_desc").ToString
                EDIRejReasons.ErrMsg = "SUCCESS"
                EDIRejReasonsList.Add(EDIRejReasons)
            Next
        Catch ex As Exception
            EDIRejReasons.ErrMsg = "ERROR|" & ex.Message.ToString.Replace("""", "'")
            EDIRejReasonsList.Add(EDIRejReasons)
        Finally
            dsEDIRejRea.Clear()
            daEDIRejRea.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return EDIRejReasonsList
    End Function

    Public Class EDIRejReasons
        Private reject_from As String
        Private reject_reason_code As String
        Private reject_reason_desc As String
        Private followup_action_code As String
        Private followup_action_desc As String
        Private err_Msg As String

        Public Property rejectFrom() As String
            Get
                Return Me.reject_from
            End Get
            Set(ByVal value As String)
                If Me.reject_from <> value Then
                    Me.reject_from = value
                End If
            End Set
        End Property

        Public Property rejectReasonCode() As String
            Get
                Return Me.reject_reason_code
            End Get
            Set(ByVal value As String)
                If Me.reject_reason_code <> value Then
                    Me.reject_reason_code = value
                End If
            End Set
        End Property

        Public Property rejectReasonDesc() As String
            Get
                Return Me.reject_reason_desc
            End Get
            Set(ByVal value As String)
                If Me.reject_reason_desc <> value Then
                    Me.reject_reason_desc = value
                End If
            End Set
        End Property

        Public Property followupActionCode() As String
            Get
                Return Me.followup_action_code
            End Get
            Set(ByVal value As String)
                If Me.followup_action_code <> value Then
                    Me.followup_action_code = value
                End If
            End Set
        End Property

        Public Property followupActionDesc() As String
            Get
                Return Me.followup_action_desc
            End Get
            Set(ByVal value As String)
                If Me.followup_action_desc <> value Then
                    Me.followup_action_desc = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me.err_Msg
            End Get
            Set(ByVal value As String)
                If Me.err_Msg <> value Then
                    Me.err_Msg = value
                End If
            End Set
        End Property
    End Class

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetVOIWindow(ByVal WorkQueID As String) As Hashtable
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim query As String = ""
        Dim da As New OracleDataAdapter
        Dim ds As New DataSet
        Dim res As New Hashtable

        If HttpContext.Current.Session("username") Is Nothing Then
            res.Add("OutPut", "Session Expired")
            Return res
        End If

        Try
            con.Open()
            query = " SELECT " &
                            " grp.name " &
                            " , grp.grp_num " &
                            " , hc.hc_npi " &
                            " , hc.hc_name " &
                            " , grp.tax_id " &
                            " , pic.vivature_payer_desc " &
                            " , pic.benefit_phone " &
                            " , ewque.request_type " &
                            " , ewque.source " &
                            " , ewque.status " &
                            " , ewque.response_memo " &
                            " , ewque.grp_id " &
                            " , ewque.stu_id " &
                            " , ewque.request_date                       request_date " &
                            " , ewque.sub_first_name " &
                            " , ewque.sub_last_name " &
                            " , pty.middle_initial sub_middle_initial " &
                            " , pty.suffix sub_suffix " &
                            " , ewque.sub_dob                            sub_dob " &
                            " , ewque.sub_gender " &
                            " , ewque.pat_first_name " &
                            " , ewque.pat_last_name " &
                            " , ewque.pat_middle_initial " &
                            " , ewque.pat_suffix " &
                            " , ewque.pat_dob                            pat_dob " &
                            " , ewque.pat_gender " &
                            " , ewque.sub_pat_relationship " &
                            " , ewque.policy_number " &
                            " , ewque.update_memo " &
                            " , pm.name || NVL2 (pm.first_name, ', ' || pm.first_name, NULL) || NVL2 (pm.middle_initial, ' ' || pm.middle_initial, NULL)	provider_name " &
                            " , pm.npi								prov_npi " &
                            " , (SELECT pcns.status FROM provider_carrier_nw_status pcns WHERE pcns.pm_res_id = pm.pm_res_id AND pcns.pm_ins_car_id = pic.pm_ins_car_id) provider_network " &
                            " , NVL2(pic.address_1,pic.address_1,NULL) || NVL2(pic.address_2,', '|| pic.address_2,NULL ) || NVL2(pic.city, ', '||pic.city, NULL) || NVL2(pic.addr_state,', '||pic.addr_state,NULL) || NVL2(pic.zip, ', '||pic.zip, NULL)  carrier_address" &
                            " , (SELECT att.att_id FROM attachments att JOIN attachment_types atype ON (atype.att_typ_id = att.att_typ_id ) WHERE att.stu_ins_info_id = ewque.stu_ins_info_id AND atype.att_typ_code = 'INS_FRONT') ID_FRONT " &
                            " , (SELECT att.att_id FROM attachments att JOIN attachment_types atype ON (atype.att_typ_id = att.att_typ_id ) WHERE att.stu_ins_info_id = ewque.stu_ins_info_id AND atype.att_typ_code = 'INS_BACK') ID_BACK " &
                            " , hc.hc_id " &
                            " , pic.pm_ins_car_id " &
                            " , pic.elig_payer_id " &
                            " , ewque.request_for_date " &
                            " , bill_pic.vivature_payer_desc    local_car_name " &
                            " , bill_pic.elig_payer_id          local_elig_payer_id " &
                            " , bill_pic.benefit_phone          local_ben_phone " &
                            " , icbl.billing_pm_ins_car_id " &
                            " , pic.bcbs_mapping_flag " &
                            " , pic.payer_type " &
                    " FROM " &
                            " edi_voi_work_queue ewque " &
                            " JOIN groups			grp	ON (grp.grp_id = ewque.grp_id) " &
                            " JOIN health_centers		hc	ON (hc.grp_id = grp.grp_id AND hc.athletic_billing_center_flag = 'Y' ) " &
                            " JOIN pm_resources		pm	ON (pm.grp_id = grp.grp_id AND pm.resource_type = 'P' AND pm.ads_elig_def_prov_flag = 'Y' AND pm.npi IS NOT NULL) " &
                            " JOIN students			stu	ON (stu.stu_id = ewque.stu_id) " &
                            " JOIN parties			pty	ON (pty.pty_id = stu.pty_id) " &
                            " JOIN student_insurance_info	sii	ON (sii.stu_ins_info_id = ewque.stu_ins_info_id) " &
                            " LEFT JOIN pm_insurance_carriers	pic	ON (pic.pm_ins_car_id = sii.pm_ins_car_id) " &
                            " LEFT JOIN ins_car_billing_lookup icbl ON (icbl.pm_ins_car_id = pic.pm_ins_car_id and icbl.grp_id = grp.grp_id) " &
                            " LEFT JOIN pm_insurance_carriers bill_pic ON (icbl.billing_pm_ins_car_id = bill_pic.pm_ins_car_id ) " &
                    " WHERE " &
                            " edi_voi_work_que_id = " & WorkQueID
            cmd = New OracleCommand(query, con)
            da.SelectCommand = cmd
            da.Fill(ds)

            If ds.Tables(0).Rows.Count > 0 Then

                res.Add("GrpName", ds.Tables(0).Rows(0)("name").ToString)
                res.Add("GrpNum", ds.Tables(0).Rows(0)("grp_num").ToString)
                res.Add("HCNPI", ds.Tables(0).Rows(0)("hc_npi").ToString)
                res.Add("HCName", ds.Tables(0).Rows(0)("hc_name").ToString)
                res.Add("GrptaxID", ds.Tables(0).Rows(0)("tax_id").ToString)
                res.Add("CarrierName", ds.Tables(0).Rows(0)("vivature_payer_desc").ToString)
                res.Add("BenPhone", ds.Tables(0).Rows(0)("benefit_phone").ToString)
                res.Add("ReqType", ds.Tables(0).Rows(0)("request_type").ToString)
                res.Add("Source", ds.Tables(0).Rows(0)("source").ToString)
                res.Add("Status", ds.Tables(0).Rows(0)("status").ToString)
                res.Add("RespMemo", ds.Tables(0).Rows(0)("response_memo").ToString)
                res.Add("GrpID", ds.Tables(0).Rows(0)("grp_id").ToString)
                res.Add("StuID", ds.Tables(0).Rows(0)("stu_id").ToString)

                If ds.Tables(0).Rows(0)("request_date").ToString = "" Then
                    res.Add("ReqDate", "")
                Else
                    res.Add("ReqDate", Format(Convert.ToDateTime(ds.Tables(0).Rows(0)("request_date").ToString), "MM-dd-yyyy"))
                End If

                res.Add("SubFirstName", ds.Tables(0).Rows(0)("sub_first_name").ToString)
                res.Add("SubLastName", ds.Tables(0).Rows(0)("sub_last_name").ToString)
                res.Add("IDFront", ds.Tables(0).Rows(0)("ID_FRONT").ToString)
                res.Add("IDBack", ds.Tables(0).Rows(0)("ID_BACK").ToString)

                If ds.Tables(0).Rows(0)("sub_dob").ToString = "" Then
                    res.Add("SubDOB", "")
                Else
                    res.Add("SubDOB", Format(Convert.ToDateTime(ds.Tables(0).Rows(0)("sub_dob").ToString), "MM-dd-yyyy"))
                End If

                res.Add("SubGender", ds.Tables(0).Rows(0)("sub_gender").ToString)
                res.Add("PatFirstName", ds.Tables(0).Rows(0)("pat_first_name").ToString)
                res.Add("PatLastName", ds.Tables(0).Rows(0)("pat_last_name").ToString)
                res.Add("PatMI", ds.Tables(0).Rows(0)("pat_middle_initial").ToString)
                res.Add("PatSuffix", ds.Tables(0).Rows(0)("pat_suffix").ToString)

                If ds.Tables(0).Rows(0)("pat_dob").ToString = "" Then
                    res.Add("PatDOB", "")
                Else
                    res.Add("PatDOB", Format(Convert.ToDateTime(ds.Tables(0).Rows(0)("pat_dob").ToString), "MM-dd-yyyy"))
                End If

                res.Add("PatGender", ds.Tables(0).Rows(0)("pat_gender").ToString)
                res.Add("SubPatRel", ds.Tables(0).Rows(0)("sub_pat_relationship").ToString)
                res.Add("PolicyNum", ds.Tables(0).Rows(0)("policy_number").ToString)
                res.Add("UpdMemo", ds.Tables(0).Rows(0)("update_memo").ToString)
                res.Add("ProvName", ds.Tables(0).Rows(0)("provider_name").ToString)
                res.Add("ProvNPI", ds.Tables(0).Rows(0)("prov_npi").ToString)
                res.Add("CarAddress", ds.Tables(0).Rows(0)("carrier_address").ToString)
                res.Add("HCID", ds.Tables(0).Rows(0)("hc_id").ToString)
                res.Add("PMInsCarID", ds.Tables(0).Rows(0)("pm_ins_car_id").ToString)
                res.Add("ProvNet", ds.Tables(0).Rows(0)("provider_network").ToString)
                res.Add("EligPayerID", ds.Tables(0).Rows(0)("elig_payer_id").ToString)

                If ds.Tables(0).Rows(0)("request_for_date").ToString = "" Then
                    res.Add("ReqForDate", "")
                Else
                    res.Add("ReqForDate", Format(Convert.ToDateTime(ds.Tables(0).Rows(0)("request_for_date").ToString), "MM-dd-yyyy"))
                End If
                res.Add("LocalCarName", ds.Tables(0).Rows(0)("local_car_name").ToString)
                res.Add("LocalEligPayerID", ds.Tables(0).Rows(0)("local_elig_payer_id").ToString)
                res.Add("BillingPMInsCarID", ds.Tables(0).Rows(0)("billing_pm_ins_car_id").ToString)
                res.Add("LocalBenPhone", ds.Tables(0).Rows(0)("local_ben_phone").ToString)
                res.Add("BCBSMappingFlag", ds.Tables(0).Rows(0)("bcbs_mapping_flag").ToString)
                res.Add("PayerType", ds.Tables(0).Rows(0)("payer_type").ToString)
                res.Add("OutPut", "SUCCESS")
            Else
                res.Add("OutPut", "Default eligibility provider or NPI missing. Please contact administrator.")
            End If

        Catch ex As Exception
            res.Add("OutPut", ex.Message.ToString.Replace("""", "'"))
        Finally
            ds.Clear()
            da.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return res
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function EDIUpdVOIQueue(ByVal EDIUPDWorkQueID As String, ByVal requestType As String, ByVal EDIRejReason As String, ByVal status As String, ByVal respMemo As String, ByVal completeFlag As String, ByVal subFirstName As String, ByVal subLastName As String, ByVal subGender As String, ByVal subDOB As String, ByVal patFirstName As String, ByVal patLastName As String, ByVal PatMI As String, ByVal patSuffix As String, ByVal patGender As String, ByVal patDOB As String, ByVal policyNum As String, ByVal subPatRel As String, ByVal benefitPh As String, ByVal PMInsCarID As String) As String
        Dim l_connStr As New ConnString
        Dim con As New OracleConnection(l_connStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim result As String = "SUCCESS"
        Dim errorMsg As New OracleParameter

        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("EDI_VOI_PKG.EDI_UPD_VOI_QUEUE", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_EDI_VOI_WORK_QUE_ID", OracleType.Number, 10).Value = EDIUPDWorkQueID
            cmd.Parameters.Add("P_REQUEST_TYPE", OracleType.VarChar, 20).Value = requestType
            cmd.Parameters.Add("P_STATUS", OracleType.VarChar, 20).Value = status
            cmd.Parameters.Add("P_RESPONSE_MEMO", OracleType.VarChar, 255).Value = respMemo
            cmd.Parameters.Add("P_COMPLETE_FLAG", OracleType.VarChar, 1).Value = completeFlag
            cmd.Parameters.Add("P_SUB_FIRST_NAME", OracleType.VarChar, 40).Value = subFirstName
            cmd.Parameters.Add("P_SUB_LAST_NAME", OracleType.VarChar, 40).Value = subLastName
            cmd.Parameters.Add("P_SUB_DOB", OracleType.DateTime).Value = IIf(subDOB = "", DBNull.Value, subDOB)
            cmd.Parameters.Add("P_SUB_GENDER", OracleType.VarChar, 6).Value = subGender
            cmd.Parameters.Add("P_PAT_FIRST_NAME", OracleType.VarChar, 40).Value = patFirstName
            cmd.Parameters.Add("P_PAT_LAST_NAME", OracleType.VarChar, 40).Value = patLastName
            cmd.Parameters.Add("P_PAT_MIDDLE_INITIAL", OracleType.VarChar, 10).Value = PatMI
            cmd.Parameters.Add("P_PAT_SUFFIX", OracleType.VarChar, 4).Value = patSuffix
            cmd.Parameters.Add("P_PAT_GENDER", OracleType.VarChar, 6).Value = patGender
            cmd.Parameters.Add("P_PAT_DOB", OracleType.DateTime).Value = IIf(patDOB = "", DBNull.Value, patDOB)
            cmd.Parameters.Add("P_POLICY_NUMBER", OracleType.VarChar, 30).Value = policyNum
            cmd.Parameters.Add("P_SUB_PAT_RELATION", OracleType.VarChar, 10).Value = subPatRel

            errorMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errorMsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errorMsg)

            cmd.ExecuteNonQuery()

            errorMsg.Value = errorMsg.Value.ToString().Trim()

            If errorMsg.Value.ToString <> "SUCCESS" Then
                result = errorMsg.Value.ToString.Replace("""", "'")
            Else
                If benefitPh <> "" Then
                    Try
                        Dim errMsg As New OracleParameter
                        Dim query As String = " BEGIN " &
                                                    " UPDATE " &
                                                            " pm_insurance_carriers " &
                                                    " SET " &
                                                            " benefit_phone = :P_BENEFIT_PHONE " &
                                                    " WHERE " &
                                                            " pm_ins_car_id = :P_PM_INS_CAR_ID ; " &
                                                    " :P_MESSAGE := 'SUCCESS' ; " &
                                               " EXCEPTION " &
                                                        " WHEN OTHERS THEN " &
                                                                    " :P_MESSAGE := SQLERRM ; " &
                                                                    " ROLLBACK ; " &
                                               " END ; "
                        cmd = New OracleCommand(query, con)
                        cmd.Parameters.Add("P_BENEFIT_PHONE", OracleType.VarChar, 80).Value = benefitPh
                        cmd.Parameters.Add("P_PM_INS_CAR_ID", OracleType.Number, 10).Value = PMInsCarID
                        errMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
                        errMsg.Direction = ParameterDirection.Output
                        cmd.Parameters.Add(errMsg)
                        cmd.ExecuteNonQuery()

                        errMsg.Value = errMsg.Value.ToString().Trim()

                        If errMsg.Value <> "SUCCESS" Then
                            result = errMsg.Value.ToString.Replace("""", "'")
                        End If

                    Catch ex As Exception
                        result = ex.Message.ToString.Replace("""", "'")
                    End Try
                End If
            End If

        Catch ex As Exception
            result = ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", String.Format("<script type = 'text/javascript'> $find('{0}').close(); </script>", rwInsurance.ClientID), False)
        End If
    End Sub

    <WebMethod(EnableSession:=True)>
    Public Shared Function DistributeTo(ByVal OrgUsrID As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS|"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("EDI_VOI_PKG.EDI_DISTRIBUTE_VOI", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_ORG_USR_ID", OracleType.Number, 10).Value = OrgUsrID
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function AssignForwardTo(ByVal EDIWorkQueID As String, ByVal OrgUsrID As String, ByVal mode As String) As String
        Dim l_sqlconnstr As New ConnString
        Dim con As New OracleConnection(l_sqlconnstr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim ErrMsg As OracleParameter
        Dim result = "SUCCESS|"
        If HttpContext.Current.Session("username") Is Nothing Then
            result = "Session Expired"
            result = "ERROR|" + result
            Return result
        End If

        Try
            con.Open()
            cmd = New OracleCommand("EDI_VOI_PKG.EDI_ASGN_VOI_QUEUE", con)
            cmd.CommandType = CommandType.StoredProcedure
            cmd.Parameters.Add("P_DEST_ORG_USR_ID", OracleType.Number, 10).Value = IIf(OrgUsrID <> "", OrgUsrID, DBNull.Value)
            cmd.Parameters.Add("P_EDI_VOI_WORK_QUE_ID", OracleType.Number, 10).Value = EDIWorkQueID
            cmd.Parameters.Add("P_MODE", OracleType.VarChar, 20).Value = mode
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = ParameterDirection.Output
            cmd.Parameters.Add(ErrMsg)

            cmd.ExecuteNonQuery()

            ErrMsg.Value = ErrMsg.Value.ToString().Trim()

            If ErrMsg.Value.ToString <> "SUCCESS" Then
                result = "ERROR|" + ErrMsg.Value.ToString
            End If

        Catch ex As Exception
            result = "ERROR|" + ex.Message.ToString.Replace("""", "'")
        Finally
            cmd.Dispose()
            con.Close()
        End Try

        Return result
    End Function

    <WebMethod(EnableSession:=True)>
    Public Shared Function GetVOIHistory(ByVal InsInfoID As String, ByVal pageIndex As String) As System.Collections.Generic.IList(Of VOIHistory)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daVOIHistory As New OracleDataAdapter
        Dim dsVOIHistory As New Data.DataSet
        Dim VOIHistoryList As New System.Collections.Generic.List(Of VOIHistory)
        Dim VOIHistory As New VOIHistory
        Dim l_sortExpressions As String = ""
        Dim Query As String
        Dim fromRecNo, toRecNo As Integer
        Dim drVOIHistory As Data.DataRow

        If HttpContext.Current.Session("username") Is Nothing Then
            VOIHistory = New VOIHistory
            VOIHistory.ErrMsg = "ERROR|Session Expired"
            VOIHistoryList.Add(VOIHistory)
            Return VOIHistoryList
        End If

        fromRecNo = (pageIndex * 10) + 1
        toRecNo = fromRecNo + 9

        Try
            con.Open()
            l_sortExpressions = " ORDER BY request_date DESC, response_date DESC "
            Query = String.Format("SELECT * FROM ( " &
                                                        "SELECT " &
                                                                        " q.* " &
                                                                            " , ROW_NUMBER() OVER ( " & l_sortExpressions & " ) rnum " &
                                                                            " , MAX(ROWNUM) OVER ( PARTITION BY 1 ) rows_count " &
                                                         " FROM ( " &
                                    "SELECT" &
                                        " sih.request_date " &
                                        " , sih.request_type " &
                                        " , sih.status" &
                                        " , sih.response_date " &
                                        " , sih.memo " &
                                        " , sih.complete_flag " &
                                        " , sih.created_by " &
                                        " , sih.request_for_date " &
                                        " , sih.edi_voi_work_que_id " &
                                        " , sih.edi_270_out_det_id " &
                                        " , sih.bcbs_elig_payer_id " &
                                  "FROM " &
                                        " sii_elig_histories sih " &
                                  " WHERE " &
                                        " sih.stu_ins_info_id = {0}  " &
                                        " )  q  " &
                                      "  ) WHERE rnum BETWEEN " & fromRecNo & " AND " & toRecNo, InsInfoID)

            cmd = New OracleCommand(Query, con)
            daVOIHistory.SelectCommand = cmd
            daVOIHistory.Fill(dsVOIHistory)

            For Each drVOIHistory In dsVOIHistory.Tables(0).Rows
                VOIHistory = New VOIHistory
                VOIHistory.requestDate = Format(Convert.ToDateTime(drVOIHistory("request_date")), "MM-dd-yyyy")
                VOIHistory.requestType = drVOIHistory("request_type").ToString
                VOIHistory.status = drVOIHistory("status").ToString
                If drVOIHistory("response_date").ToString <> "" Then
                    VOIHistory.responseDate = Format(Convert.ToDateTime(drVOIHistory("response_date")), "MM-dd-yyyy")
                Else
                    VOIHistory.responseDate = drVOIHistory("response_date").ToString
                End If
                VOIHistory.memo = drVOIHistory("memo").ToString
                VOIHistory.completeFlag = (drVOIHistory("complete_flag") = "Y")
                VOIHistory.RowCount = drVOIHistory("rows_count").ToString
                VOIHistory.userName = drVOIHistory("created_by").ToString
                VOIHistory.requestForDate = Format(Convert.ToDateTime(drVOIHistory("request_for_date")), "MM-dd-yyyy")
                VOIHistory.EDIVOIWorkQueID = drVOIHistory("edi_voi_work_que_id").ToString
                VOIHistory.EDI270OutDetID = drVOIHistory("edi_270_out_det_id").ToString
                VOIHistory.BCBSEligPayerID = drVOIHistory("bcbs_elig_payer_id").ToString
                VOIHistory.ErrMsg = "SUCCESS"
                VOIHistoryList.Add(VOIHistory)
            Next
        Catch ex As Exception
            VOIHistory = New VOIHistory
            VOIHistory.ErrMsg = "ERROR|" & ex.Message.ToString.Replace("""", "'")
            VOIHistoryList.Add(VOIHistory)
        Finally
            dsVOIHistory.Clear()
            daVOIHistory.Dispose()
            cmd.Dispose()
            con.Close()
        End Try

        Return VOIHistoryList
    End Function

    Public Class VOIHistory
        Private request_date As String
        Private request_type As String
        Private _status As String
        Private response_date As String
        Private _memo As String
        Private Row_Count As Integer
        Private err_Msg As String
        Private complete_flag As Boolean
        Private user_name As String
        Private request_for_date As String
        Private edi_voi_work_que_id As String
        Private edi_270_out_det_id As String
        Private BCBS_Elig_Payer_ID As String

        Public Property requestDate() As String
            Get
                Return Me.request_date
            End Get
            Set(ByVal value As String)
                If Me.request_date <> value Then
                    Me.request_date = value
                End If
            End Set
        End Property

        Public Property requestType() As String
            Get
                Return Me.request_type
            End Get
            Set(ByVal value As String)
                If Me.request_type <> value Then
                    Me.request_type = value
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

        Public Property responseDate() As String
            Get
                Return Me.response_date
            End Get
            Set(ByVal value As String)
                If Me.response_date <> value Then
                    Me.response_date = value
                End If
            End Set
        End Property

        Public Property memo() As String
            Get
                Return Me._memo
            End Get
            Set(ByVal value As String)
                If Me._memo <> value Then
                    Me._memo = value
                End If
            End Set
        End Property

        Public Property completeFlag() As Boolean
            Get
                Return Me.complete_flag
            End Get
            Set(ByVal value As Boolean)
                If Me.complete_flag <> value Then
                    Me.complete_flag = value
                End If
            End Set
        End Property

        Public Property userName() As String
            Get
                Return Me.user_name
            End Get
            Set(ByVal value As String)
                If Me.user_name <> value Then
                    Me.user_name = value
                End If
            End Set
        End Property

        Public Property RowCount() As String
            Get
                Return Me.Row_Count
            End Get
            Set(ByVal value As String)
                If Me.Row_Count <> value Then
                    Me.Row_Count = value
                End If
            End Set
        End Property

        Public Property ErrMsg() As String
            Get
                Return Me.err_Msg
            End Get
            Set(ByVal value As String)
                If Me.err_Msg <> value Then
                    Me.err_Msg = value
                End If
            End Set
        End Property

        Public Property requestForDate() As String
            Get
                Return Me.request_for_date
            End Get
            Set(ByVal value As String)
                If Me.request_for_date <> value Then
                    Me.request_for_date = value
                End If
            End Set
        End Property

        Public Property EDIVOIWorkQueID() As String
            Get
                Return Me.edi_voi_work_que_id
            End Get
            Set(ByVal value As String)
                If Me.edi_voi_work_que_id <> value Then
                    Me.edi_voi_work_que_id = value
                End If
            End Set
        End Property

        Public Property EDI270OutDetID() As String
            Get
                Return Me.edi_270_out_det_id
            End Get
            Set(ByVal value As String)
                If Me.edi_270_out_det_id <> value Then
                    Me.edi_270_out_det_id = value
                End If
            End Set
        End Property

        Public Property BCBSEligPayerID() As String
            Get
                Return Me.BCBS_Elig_Payer_ID
            End Get
            Set(ByVal value As String)
                If Me.BCBS_Elig_Payer_ID <> value Then
                    Me.BCBS_Elig_Payer_ID = value
                End If
            End Set
        End Property
    End Class
    ''Added by Sruthi V on 13-Nov-2018 - Begin
    <WebMethod(EnableSession:=True)>
    Public Shared Function RunVOIQueueReport(ByVal ParamList As String) As String
        Dim OutFileName As String = ""
        Dim ReportsWSObj As New ReportsWS.wsTelerikReport
        OutFileName = ReportsWSObj.RunTelerikReport(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_db"), HttpContext.Current.Session("login_pwd"), "BS", "EDI_271", ParamList, "PDF")
        Return OutFileName
    End Function
    ''Added by Sruthi V on 13-Nov-2018 - End

    Protected Sub rbFile_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbFile.Click
        wsBackStage.ShowBlobDirFile(hfParam.Value)
    End Sub

    Protected Sub Page_Unload(sender As Object, e As System.EventArgs) Handles Me.Unload
        OracleConnection.ClearAllPools()
    End Sub
End Class
