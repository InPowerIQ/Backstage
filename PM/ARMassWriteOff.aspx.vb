'=====================================================================================
'' Purpose : AR Queue

''   Who                    When                    What  
'' ----------              -----------             -------
'' Jeyashree                31-Dec-2015             Initial
''
'' Jeyashree                04-Jan-2016             Changed Attachment window title                 
''
'' Jeyashree                06-Jan-2016             Set ajax while closing txn window
''                                                  Included receipt document number and receipt date in posting details query
''
'' Jeyashree                08-Jan-2016             Included Allocation description in posting details query
''                                                  Taken allocation code from subquery
''
'' Jeyashree                12-Jan-2016             Added HCFA in Preview and save option
''
'' Jeyashree                18-Jan-2016             Added left join in getting posted claim details
''                                                  Query tuned for ARQueue
''
'' Jeyashree                20-Jan-2016             Added Ajax for hfTxnID
''
'' Jeyashree                26-Jan-2016             Added ajax for closing attachment and queue changed query
''
'' Jeyashree                12-Feb-2016             Taken ar amount from pm_ar_queue_claims, added pre auth info function
''
'' Jeyashree                12-Feb-2016             Showed total claim count
''
'' Jeyashree                26-Feb-2016             Changed query and alignments
''
'' Jeyashree                29-Feb-2016             Changed query
'' 
'' Jeyashree                03-Mar-2016             Changed claim# column in Edi histories
''
'' Kavikumar                08-Mar-2016             Changed getReceiptDetails Query for Receipt History
''
'' Jeyashree                23-Mar-2016             Changes done for Report and Billing
''
'' Jeyashree                25-Mar-2016             Changed docuement num with check number
''
'' Anandhi                 06-May-2016             To change FilterCondition in Page PreRender event
''
'' Jeyashree               10-May-2016             To fix filter problem  
''
'' Jeyashree               11-May-2016             To add related AR  
''
'' Jeyashree               13-Jun-2016             To add IVR for AR Claims 
''
'' Sridevi                  19-aug-2016             fixed Ajax issue
'' Sridevi                  25-Aug-2016             Fix insurance Mismatch error in Prod
''
'' Saranya. A               19-Aug-2016             State Appeal changes
'' Vijaya Vaishnavi.J.M     13-Sep-2016             Add StyleSheet
''
'' k.k.premkumar            20-Oct-2016             ARMassWriteOff CONTROL
''
'' K.K.premKumar            03-Nov-2016             Change Screen to writeoff based on claim
''
'' Sridevi K R              08-Nov-2016             Changed AR Writeoff Routine to put IN instead of Grid loop
''
'' K.K.PremKumar            10-Nov-2016             Changed pm_ar_queuc_clm_id added
''
'' Sridevi K R              01-02-2017              Changed for ClientAttachments
''
'' Poorna K                 03-31-2020              Change the datatype of oracle parameter from 'varchar' into 'char' and double the Char size.
''                                                  To fix the issue - Cut off varchar output oracle parameter in odac 12.2.
''-------------------------------------------------------------------------------------------

Imports Telerik.Web.UI
Imports System.Data
Imports System.Data.OracleClient
Imports System.Web
Imports System.Web.Services
Imports System.Web.Services.Protocols
Imports Telerik.Web.UI.GridExcelBuilder
Imports System.Collections.Generic
Imports System.IO
Imports Telerik.ReportViewer
Imports Telerik.Reporting
Imports Telerik.ReportViewer.WebForms


Partial Class PM_ARMassWriteOff
    Inherits System.Web.UI.Page
    Dim l_connStr As New ConnString
    Dim con As New OracleConnection
    Dim cmd As New OracleCommand
    Dim sdr As OracleDataReader
    Dim errmsg As OracleParameter
    Dim report As New wsBackStage
    Dim dtEdiInfo As New Data.DataTable
    Dim Report_file_name As New OracleParameter
    Dim Attachcon As New OracleConnection

    Protected Sub Page_Load(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.Load
        sdsARQueue.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsGroups.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))
        sdsUserFilter.ConnectionString = l_connStr.GetSqlConnString(Session("Username"), Session("login_pwd"), Session("login_db"))

        Telerik.Web.UI.RadScriptManager.GetCurrent(Me.Page).Services.Add(New ServiceReference("~/wsPreAuthQueue.asmx"))
        If Not Page.IsPostBack Then
            'sdsUserFilter.SelectParameters("P_USER_NAME").DefaultValue = Session("Username")
            rcbUsers.DataBind()
            rcbUsers.SelectedValue = Session("org_usr_id")
            sdsARQueue.SelectParameters("P_USER_ID").DefaultValue = Session("org_usr_id")
            sdsARQueue.SelectParameters("P_SHOW_FUTURE_FOLLOWUPS").DefaultValue = IIf(cbShowFollowUp.Checked, "Y", "N")
            rgARQueue.Rebind()
            'lblClaimCountDisp.Text = GetTotalClaimCount()

            TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rgClaimDetail"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rgClaimDetail"), RadGrid).Rebind()

            TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rwARHistory").Controls(0).FindControl("rgClmDetailHist"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rwARHistory").Controls(0).FindControl("rgClmDetailHist"), RadGrid).Rebind()

            'TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rwReceiptHistory").Controls(0).FindControl("rgReceiptDetail"), RadGrid).DataSource = String.Empty
            'TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rwReceiptHistory").Controls(0).FindControl("rgReceiptDetail"), RadGrid).Rebind()

            TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rwEdiClaimHistories").Controls(0).FindControl("rgEdiClaimHistories"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("rwEdiClaimHistories").Controls(0).FindControl("rgEdiClaimHistories"), RadGrid).Rebind()

            'TryCast(ucARQueue.FindControl("rwHcfa").Controls(0).FindControl("rgEdiClm"), RadGrid).DataSource = String.Empty
            'TryCast(ucARQueue.FindControl("rwHcfa").Controls(0).FindControl("rgEdiClm"), RadGrid).Rebind()


            TryCast(ucARQueue.FindControl("rwPostedClaimDetails").Controls(0).FindControl("rgPostedClaimDetails"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueue.FindControl("rwPostedClaimDetails").Controls(0).FindControl("rgPostedClaimDetails"), RadGrid).Rebind()

            TryCast(ucARQueue.FindControl("rwPreAuthInfo").Controls(0).FindControl("rgPreAuthInfo"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueue.FindControl("rwPreAuthInfo").Controls(0).FindControl("rgPreAuthInfo"), RadGrid).Rebind()

            TryCast(ucARQueue.FindControl("rwWebSiteAddress").Controls(0).FindControl("rgUrlWebsite"), RadGrid).DataSource = String.Empty
            TryCast(ucARQueue.FindControl("rwWebSiteAddress").Controls(0).FindControl("rgUrlWebsite"), RadGrid).Rebind()

        End If


        If rgARQueue.SelectedItems.Count <> 0 Then
            TryCast(ucInsuranceInfo.FindControl("hfClaimSource"), HiddenField).Value = rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("claimsource")
        End If

        If TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = "" Then
            rwInsurance.VisibleOnPageLoad = False
        End If

    End Sub

    Protected Sub rcbUsers_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbUsers.SelectedIndexChanged
        sdsARQueue.SelectParameters("P_USER_ID").DefaultValue = rcbUsers.SelectedValue
        rgARQueue.Rebind()
        'lblClaimCountDisp.Text = GetTotalClaimCount()
    End Sub

    Protected Sub rgARQueue_ItemDataBound(ByVal sender As Object, ByVal e As Telerik.Web.UI.GridItemEventArgs) Handles rgARQueue.ItemDataBound
        If TypeOf e.Item Is GridDataItem Then
            If Not e.Item.IsInEditMode Then
                Dim linkbtn As LinkButton = TryCast(e.Item.FindControl("lnkCategory"), LinkButton)

                linkbtn.ForeColor = System.Drawing.Color.Blue
                linkbtn.Style.Add("Text-Decoration", "underline")
                linkbtn.Attributes.Add("onclick", String.Format("javascript: return lnkCategory_OnClientClick('{0}');", e.Item.ItemIndex))

                Dim imgbtnInsurance As ImageButton = TryCast(e.Item.FindControl("imgbtnInsurance"), ImageButton)
                imgbtnInsurance.Attributes.Add("onclick", String.Format("javascript: return imgbtnInsurance_OnClientClick('{0}');", e.Item.ItemIndex))

                Dim imgAttment As ImageButton = TryCast(e.Item.FindControl("imgAttment"), ImageButton)
                imgAttment.Attributes.Add("onclick", String.Format("javascript: return imgAttment_OnClientClick('{0}');", e.Item.ItemIndex))

            End If

            Dim dataItem As GridDataItem = TryCast(e.Item, GridDataItem)

            If (Format(Convert.ToDateTime(e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("DOS")), "yyyy-MM-dd") > Format(Date.Today, "yyyy-MM-dd")) Then
                e.Item.BackColor = System.Drawing.Color.LightYellow
            End If

            Dim item As GridDataItem = DirectCast(e.Item, GridDataItem)

            If (e.Item.OwnerTableView.DataKeyValues(e.Item.ItemIndex)("att_count") <> "0") Then
                TryCast(item("imgAttmentColumn"), GridTableCell).Style.Add("background-color", "#FFB6C1")
            End If

        End If
    End Sub

    Protected Sub rgARQueue_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles rgARQueue.PreRender
        If hfSelARTxnID.Value = "" Then
            'If rgARQueue.MasterTableView.Items.Count > 0 And rgARQueue.SelectedIndexes.Count = 0 Then
            '    rgARQueue.SelectedIndexes.Add(0)
            '    rgARQueue.MasterTableView.Items(0).Selected = True
            'End If
        Else
            rgARQueue.MasterTableView.Items(hfSelARTxnID.Value).Selected = True
            hfSelARTxnID.Value = ""

        End If
    End Sub

    Protected Sub imgbtnInsurance_OnClick(ByVal sender As Object, ByVal e As System.EventArgs)
        Dim selDataItem As GridDataItem = TryCast(TryCast(sender, ImageButton).NamingContainer, GridDataItem)

        If rgARQueue.SelectedItems.Count = 1 Then
            If rgARQueue.SelectedItems(0).ItemIndex <> selDataItem.ItemIndex Then
                rgARQueue.MasterTableView.ClearSelectedItems()
                selDataItem.Selected = True
            End If
        Else
            rgARQueue.MasterTableView.ClearSelectedItems()
            selDataItem.Selected = True
        End If

        TryCast(ucInsuranceInfo.FindControl("hfStudentid"), HiddenField).Value = rgARQueue.MasterTableView.DataKeyValues(selDataItem.ItemIndex)("stu_id")
        TryCast(ucInsuranceInfo.FindControl("hfSelectedGrpID"), HiddenField).Value = rgARQueue.MasterTableView.DataKeyValues(selDataItem.ItemIndex)("grp_id")
        TryCast(ucInsuranceInfo.FindControl("hfAddInsurance"), HiddenField).Value = "Yes"
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).MasterTableView.IsItemInserted = False
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()


        rwInsurance.Title = String.Format("Insurance - {0} ({1})", rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("studentname"), rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("schoolname"))
        TryCast(ucInsuranceInfo.FindControl("rgInsurance"), RadGrid).Rebind()
        TryCast(ucInsuranceInfo.FindControl("rwImageDetails"), RadWindow).Title = String.Format("Insurance - {0} - {1} ", rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("studentname"), rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("schoolname"))
        rwInsurance.VisibleOnPageLoad = True
        rwInsurance.Visible = True

    End Sub

    Public Sub CloseAction(ByVal result As String)
        If result = "CLOSE" Then
            rwInsurance.VisibleOnPageLoad = False
            rwInsurance.Visible = False
            '' Sridevi commented on 08-25-2016
            ''rgARQueue.Rebind()
            ''ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", "<script type = 'text/javascript'> document.getElementById('rbExport').click(); </script>", False)
        End If
    End Sub

    Public Sub RefreshGrid(ByVal result As String)

        Dim ucBillingCodes As UserControl = TryCast(ucARQueue.FindControl("rwARQueueTxns").Controls(0).FindControl("ucBillingCodes"), UserControl)
        ScriptManager.RegisterStartupScript(Me, Me.GetType(), "Windowscript", String.Format("<script type = 'text/javascript'> $find('{0}_rwARQueueTxns').close(); </script>", ucARQueue.ClientID), False)
        If result = "BIllRefresh" Then
            ScriptManager.RegisterStartupScript(Me, Me.GetType(), "script", String.Format("<script type = 'text/javascript'> $find('{0}_rwBillingCodes').close(); </script>", ucBillingCodes.ClientID), False)
        End If
        rgARQueue.Rebind()
        'lblClaimCountDisp.Text = GetTotalClaimCount()
    End Sub

    'Protected Sub btnAttMnt_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles btnAttMnt.Click
    '    TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).Title = "Attachments for Application: " + rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("claimsource") + " / Student: " + rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("studentname") + " / School: " + rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("schoolname") + " / Category: " + rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("Category") + " / AR Ref# " + rgARQueue.MasterTableView.DataKeyValues(rgARQueue.SelectedItems(0).ItemIndex)("pm_ar_queue_txn_id").ToString
    '    TryCast(ucAttachment.FindControl("rwAttachment"), RadWindow).VisibleOnPageLoad = True
    '    rwInsurance.VisibleOnPageLoad = False
    '    rwInsurance.Visible = False
    'End Sub

    Protected Sub rbExport_Click(ByVal sender As Object, ByVal e As System.EventArgs) Handles rbExport.Click
        rgARQueue.Rebind()
        'lblClaimCountDisp.Text = GetTotalClaimCount()
    End Sub

    Protected Sub cbShowFollowUp_CheckedChanged(ByVal sender As Object, ByVal e As System.EventArgs) Handles cbShowFollowUp.CheckedChanged
        sdsARQueue.SelectParameters("P_SHOW_FUTURE_FOLLOWUPS").DefaultValue = IIf(cbShowFollowUp.Checked, "Y", "N")
        rgARQueue.Rebind()
        'lblClaimCountDisp.Text = GetTotalClaimCount()
    End Sub

    Protected Sub rcbGroup_SelectedIndexChanged(ByVal sender As Object, ByVal e As Telerik.Web.UI.RadComboBoxSelectedIndexChangedEventArgs) Handles rcbGroup.SelectedIndexChanged
        rgARQueue.Rebind()
        'lblClaimCountDisp.Text = GetTotalClaimCount()
    End Sub

    Protected Sub imgRefresh_Click(ByVal sender As Object, ByVal e As System.Web.UI.ImageClickEventArgs) Handles imgRefresh.Click
        rgARQueue.Rebind()
        'lblClaimCountDisp.Text = GetTotalClaimCount()
    End Sub

    '' Jeyashree Added allocation description on 08-Jan-2016
    <WebMethod(EnableSession:=True)> _
    Public Shared Function getPostedClmDetails(ByVal l_amdClmDetID As String) As Generic.List(Of PostedClaimLineDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of PostedClaimLineDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New PostedClaimLineDetails
        Try
            query = "    SELECT " & _
                                                              " arcd.amd_rec_clm_det_id " & _
                                                              " , arcd.allocation_code " & _
                                                              " , TO_CHAR(arcd.allocation_date, 'MM-DD-YYYY') allocation_date " & _
                                                              " , cac.description   alloc_description" & _
                                                              " , arcd.allocation_type " & _
                                                              " , arcd.amount " & _
                                                              " , arcd.txn_type " & _
                                                              " , arcd.orig_amd_rec_clm_det_id " & _
                                                              " , arcd.memo " & _
                                                              " , arcd.ar_flag " & _
                                                              " , NVL(pr.document_num, arcd.check_number) document_num" & _
                                                              " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate " & _
                                             " FROM " & _
                                                              " amd_claim_details acd " & _
                                                              " JOIN amd_receipt_claim_details arcd ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                                              " JOIN claim_allocation_codes    cac ON  ( cac.allocation_code = arcd.allocation_code ) " & _
                                                              " LEFT JOIN pm_receipts pr ON ( pr.pm_rec_id = arcd.pm_rec_id ) " & _
                                                              " LEFT JOIN pm_receipt_batches  prb     ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                                             " WHERE " & _
                                                             " acd.amd_clm_det_id = " & l_amdClmDetID & _
                                                             " AND arcd.allocation_Type IN ('PAYMENT','WRITEOFF') " & _
                                             " ORDER BY " & _
                                                             "allocation_date, allocation_type, txn_type "
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New PostedClaimLineDetails
                l_claim.amd_rec_clm_det_id = drclmList("amd_rec_clm_det_id").ToString
                l_claim.allocation_code = drclmList("allocation_code").ToString
                l_claim.allocation_date = drclmList("allocation_date").ToString
                l_claim.allocation_type = drclmList("allocation_type").ToString
                l_claim.alloc_description = drclmList("alloc_description").ToString
                l_claim.document_num = drclmList("document_num").ToString
                l_claim.ReceiptDate = drclmList("ReceiptDate").ToString
                l_claim.amount = String.Format("{0:n2}", drclmList("amount"))
                l_claim.txn_type = drclmList("txn_type").ToString
                l_claim.memo = drclmList("memo").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New PostedClaimLineDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    Protected Sub rbClearFilter_Click(sender As Object, e As System.EventArgs) Handles rbClearFilter.Click
        For Each column As GridColumn In rgARQueue.MasterTableView.Columns
            column.CurrentFilterFunction = GridKnownFunction.NoFilter
            column.CurrentFilterValue = String.Empty
        Next
        rgARQueue.MasterTableView.FilterExpression = Nothing
        rgARQueue.Rebind()
    End Sub

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetCarrierWebsite(ByVal stu_ins_info_id As String) As System.Collections.Generic.IList(Of CarrierWebsite)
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
            Query = " SELECT " & _
                         " coa.url_name URL  " & _
                         " , coa.user_id UserID  " & _
                         " , coa.Password  " & _
                    " FROM " & _
                        " carrier_online_access_url coa " & _
                    " WHERE  " & _
                         " coa.ins_car_id = (select ins_car_id from student_insurance_info where stu_ins_info_id =" & stu_ins_info_id & " )  " & _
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

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getEdiClam(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of EdiClaimDtls)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEdiClam As New OracleDataAdapter
        Dim dsEdiClam As New Data.DataSet
        Dim EdiClam As New System.Collections.Generic.List(Of EdiClaimDtls)
        Dim EdiClamDet As New EdiClaimDtls
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        '    Dim drCarrierUrl As Data.DataRow
        Try
            con.Open()
            Query = " SELECT " & _
                      " ebhdr.edi_clm_hdr_id " & _
                      " , ebhdr.edi_clm_bat_id  " & _
                      " , ebcb.date_submitted " & _
                      " ,  ebhdr.amd_clm_hdr_id ClaimNo " & _
                 " FROM  " & _
                      " edi_billing_claim_hdrs 		ebhdr " & _
                      " JOIN edi_billing_claim_batches  ebcb	ON ( ebcb.edi_clm_bat_id = ebhdr.edi_clm_bat_id ) " & _
                 " WHERE  " & _
                      " ebhdr.amd_clm_hdr_id = " & amd_clm_hdr_id & " " & _
                 " ORDER BY " & _
                      " ebcb.date_submitted DESC "

            cmd = New OracleCommand(Query, con)
            daEdiClam.SelectCommand = cmd
            daEdiClam.Fill(dsEdiClam)

            For Each drClaimBat As DataRow In dsEdiClam.Tables(0).Rows
                EdiClamDet = New EdiClaimDtls
                EdiClamDet.edi_clm_hdr_id = drClaimBat("edi_clm_hdr_id").ToString
                EdiClamDet.edi_clm_bat_id = drClaimBat("edi_clm_bat_id").ToString
                EdiClamDet.date_submitted = drClaimBat("date_submitted").ToString
                EdiClamDet.ClaimNo = drClaimBat("ClaimNo").ToString
                EdiClamDet.ErrMsg = "SUCCESS"
                EdiClam.Add(EdiClamDet)
            Next
        Catch ex As Exception
            EdiClamDet = New EdiClaimDtls
            EdiClamDet.ErrMsg = " Problem in retrieving EDI Claim Details. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            EdiClam.Add(EdiClamDet)
        Finally
            dsEdiClam.Clear()
            dsEdiClam.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return EdiClam

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getPreAuthDetails(ByVal l_stu_info_ID As String) As Generic.List(Of PreAuthDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim PreAuthList As New System.Collections.Generic.List(Of PreAuthDetails)
        Dim daPreAuthList As New OracleDataAdapter
        Dim dsPreAuthList As New DataSet
        Dim l_Pre_Auth As New PreAuthDetails
        Try
            query = " SELECT " & _
                          " apa.ads_pre_auth_id " & _
                          " , clm.amd_clm_hdr_id " & _
                          " , apa.stu_ins_info_id    " & _
                          " , apa.authorization_number	                    Auth_Num " & _
                          " , apa.visit_count			                    Vis_count " & _
                          " , TO_CHAR(apa.effective_date, 'MM-DD-YYYY')		eff_date " & _
                          " , apa.Comments " & _
                          " , TO_CHAR(apa.termination_date, 'MM-DD-YYYY')	term_date " & _
                          " , TO_CHAR(ii.injury_date,'MM-DD-YYYY')          injury_date" & _
                          " , ii.inj_inc_id  " & _
                          " , apa.reference_number 		                    ref_num " & _
                          " , ( SELECT LISTAGG(apadc.dx_code, ', ') WITHIN GROUP (ORDER BY ads_pre_auth_id) FROM ads_pre_auth_dx_codes apadc WHERE apadc.ads_pre_auth_id = apa.ads_pre_auth_id ) DXCode " & _
                         " , ( SELECT LISTAGG(apacc.cpt_code, ', ') WITHIN GROUP (ORDER BY ads_pre_auth_id) FROM ads_pre_auth_cpt_codes apacc WHERE apacc.ads_pre_auth_id = apa.ads_pre_auth_id ) CPT " & _
                         " , clm.clm_payer_ctrl_num                         PCN " & _
                         " , pm_inv_pkg.get_carrier_name(sii.ins_car_id, sii.pm_ins_car_id, stu.grp_id)      pricarriername" & _
                    " FROM " & _
                          " ads_pre_auths                   apa " & _
                          " JOIN student_insurance_info     sii     ON  (sii.stu_ins_info_id = apa.stu_ins_info_id) " & _
                          " JOIN students                   stu     ON  (sii.stu_id = stu.stu_id) " & _
                          " JOIN injury_incidents           ii      ON  ( ii.ads_pre_auth_id = apa.ads_pre_auth_id )  " & _
                          " LEFT JOIN  ( " & _
                                  " SELECT  " & _
                                        "  th.inj_inc_id  " & _
                                        " , ach.amd_clm_hdr_id    " & _
                                        " , ach.clm_payer_ctrl_num   " & _
                                  " FROM " & _
                                        " treatment_hdrs     th     " & _
                                        " JOIN treatment_details  td    ON    ( td.treat_hdr_id = th.treat_hdr_id ) " & _
                                        " JOIN amd_treatment_details    atd   ON    ( atd.treat_dtl_id =  td.treat_dtl_id ) " & _
                                        " JOIN amd_treatment_hdrs ath   ON    ( ath.amd_trmt_hdr_id = atd.amd_trmt_hdr_id ) " & _
                                        " JOIN amd_claim_hdrs      ach   ON    ( ach.amd_trmt_hdr_id = ath.amd_trmt_hdr_id ) " & _
                                " GROUP BY " & _
                                        " th.inj_inc_id " & _
                                        " , ach.amd_clm_hdr_id   " & _
                                        " , ach.clm_payer_ctrl_num   " & _
                                " ) clm ON  ( clm.inj_inc_id = ii.inj_inc_id ) " & _
                    " WHERE " & _
                          " ii.stu_id = " & l_stu_info_ID & _
                    " ORDER BY " & _
                          " ii.injury_date "

            con.Open()
            cmd = New OracleCommand(query, con)
            daPreAuthList.SelectCommand = cmd
            daPreAuthList.Fill(dsPreAuthList)
            For Each drPreAuthList As DataRow In dsPreAuthList.Tables(0).Rows
                l_Pre_Auth = New PreAuthDetails
                l_Pre_Auth.amd_clm_hdr_id = drPreAuthList("amd_clm_hdr_id").ToString
                l_Pre_Auth.stu_ins_info_id = drPreAuthList("stu_ins_info_id").ToString
                l_Pre_Auth.Auth_Num = drPreAuthList("Auth_Num").ToString
                l_Pre_Auth.Vis_count = drPreAuthList("Vis_count").ToString
                l_Pre_Auth.eff_date = drPreAuthList("eff_date").ToString
                l_Pre_Auth.term_date = drPreAuthList("term_date").ToString
                l_Pre_Auth.Comments = drPreAuthList("Comments").ToString
                l_Pre_Auth.injury_date = drPreAuthList("injury_date").ToString
                l_Pre_Auth.inj_inc_id = drPreAuthList("inj_inc_id").ToString
                l_Pre_Auth.ref_num = drPreAuthList("ref_num").ToString
                l_Pre_Auth.CPT = drPreAuthList("CPT").ToString
                l_Pre_Auth.DXCode = drPreAuthList("DXCode").ToString
                l_Pre_Auth.PCN = drPreAuthList("PCN").ToString
                l_Pre_Auth.pricarriername = drPreAuthList("pricarriername").ToString
                l_Pre_Auth.ErrMsg = "SUCCESS"
                PreAuthList.Add(l_Pre_Auth)
            Next
        Catch ex As Exception
            l_Pre_Auth = New PreAuthDetails
            l_Pre_Auth.ErrMsg = ex.Message.ToString.Replace("""", "'")
            PreAuthList.Add(l_Pre_Auth)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return PreAuthList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetEDIClaimHistories(ByVal clmHdrID As String) As Generic.IList(Of EDIClaimHistories)
        Dim l_ConnStr As New ConnString
        Dim conError As New OracleConnection(l_ConnStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim daError As New OracleDataAdapter
        Dim cmdError As New OracleCommand
        Dim dsError As New Data.DataSet
        Dim errorList As New Generic.List(Of EDIClaimHistories)()
        Dim l_error As EDIClaimHistories
        '  filterExpression = If(filterExpression <> "", " AND " & filterExpression, "")
        Try
            conError.Open()

            '' Changed by Jeyashree on 03-Mar-2016
            Dim query As String = String.Format(" SELECT " & _
                                                     " ebch.edi_clm_hdr_id " & _
                                                     " , TO_CHAR(ebch.status_datetime, 'MM-dd-yyyy') StatusDate " & _
                                                     " , ebch.source " & _
                                                     " , ebch.doc_type " & _
                                                     " , ebch.status " & _
                                                     " , ebch.message " & _
                                                     " , (SELECT ebhdr.edi_clm_bat_id FROM edi_billing_claim_hdrs ebhdr WHERE ebhdr.edi_clm_hdr_id = ebch.edi_clm_hdr_id ) EDIClmBatID  " & _
                                                     " , ebch.ch_claim_status  " & _
                                                     " , ebch.payer_claim_ctrl_no " & _
                                                     " , ebch.clm_pat_acct_num " & _
                                                " FROM " & _
                                                     " edi_billing_claim_histories ebch" & _
                                                " WHERE " & _
                                                     " ebch.amd_clm_hdr_id = {0} " & _
                                                " ORDER BY " & _
                                                     " ebch.status_datetime desc ", clmHdrID)

            cmdError = New OracleCommand(query, conError)
            daError.SelectCommand = cmdError
            daError.Fill(dsError)

            For Each row As DataRow In dsError.Tables(0).Rows
                l_error = New EDIClaimHistories
                l_error.EdiClmHdrID = row("edi_clm_hdr_id").ToString
                l_error.StatusDate = row("StatusDate").ToString
                l_error.Source = row("source").ToString
                l_error.DocType = row("doc_type").ToString
                l_error.Status = row("status").ToString
                l_error.ClaimStatus = row("ch_claim_status").ToString
                l_error.Message = row("message").ToString
                l_error.EDIClmBatID = row("EDIClmBatID").ToString
                l_error.PayerClmID = row("payer_claim_ctrl_no").ToString
                l_error.ClaimPatAcctNum = row("clm_pat_acct_num").ToString          '' Changed by Jeyashree on 03-Mar-2016
                l_error.ErrorMsg = "SUCCESS"
                errorList.Add(l_error)
            Next

        Catch ex As Exception
            l_error = New EDIClaimHistories
            l_error.ErrorMsg = ex.Message.Replace("""", "'")
            errorList.Add(l_error)
        Finally
            dsError.Dispose()
            daError.Dispose()
            cmdError.Dispose()
            conError.Close()
        End Try

        Return errorList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getClmDetailsHistory(ByVal pm_ar_queue_txn_id As String, ByVal amd_clm_hdr_id As String) As Generic.List(Of ClaimDetailsHistory)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of ClaimDetailsHistory)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New ClaimDetailsHistory
        Try
            query = " SELECT   " & _
                                  " paqt.pm_ar_queue_txn_id        " & _
                                  " , paqt.source_pm_ar_queue_txn_id        " & _
                                  " , TO_CHAR(paqc.resolved_on, 'MM-DD-YYYY HH:MI AM')                                          last_update_date  " & _
                                  " , (SELECT ou.username FROM  organization_users  ou WHERE ou.org_usr_id = paqt.org_usr_id )  user_name " & _
                                  " , pac.description                                                                           category " & _
                                  " , ar.description                                                                            response   " & _
                                  " , pu.username                                                                               PortalUser   " & _
                                  " , paqc.notes  " & _
                                  " , (SELECT count(a.att_id) FROM attachments a where a.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id)  att_count" & _
                                  " , (SELECT org_usr.username FROM organization_users org_usr WHERE org_usr.org_usr_id = paqc.resolved_org_usr_id )    resolver" & _
                                  " , paqc.system_closed_flag  sys_closed " & _
                                  " , paqc.this_claim_notes   this_claim_notes " & _
                            " FROM        " & _
                                  " pm_ar_queue_txns                    paqt  " & _
                                  " JOIN pm_ar_queue_claims             paqc    ON  (paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id AND paqc.amd_clm_hdr_id=" & amd_clm_hdr_id & "  )" & _
                                  " JOIN pm_ar_categories               pac     ON  (pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                                  " LEFT JOIN ar_responses              ar      ON  (ar.ar_resp_id = paqt.ar_resp_id)" & _
                                  " LEFT JOIN portal_users              pu      ON  (pu.port_user_id = paqt.port_user_id)" & _
                            " WHERE        " & _
                                  " EXISTS (SELECT " & _
                                              "  1 " & _
                                        " FROM " & _
                                                     " pm_ar_queue_claims paqc " & _
                                              " WHERE " & _
                                                 " paqc.pm_ar_queue_txn_id = paqt.pm_ar_queue_txn_id " & _
                                                 " AND paqc.amd_clm_hdr_id = " & amd_clm_hdr_id & " )       " & _
                            " AND paqt.pm_ar_queue_txn_id <> " & pm_ar_queue_txn_id & "  " & _
                            " ORDER BY  paqc.resolved_on desc "

            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New ClaimDetailsHistory
                l_claim.pm_ar_queue_txn_id = drclmList("pm_ar_queue_txn_id").ToString
                l_claim.last_updated_date = drclmList("last_update_date").ToString
                l_claim.user_name = drclmList("user_name").ToString
                l_claim.category = drclmList("category").ToString
                l_claim.response = drclmList("response").ToString
                l_claim.notes = drclmList("notes").ToString
                l_claim.att_count = drclmList("att_count").ToString
                l_claim.resolver = drclmList("resolver").ToString
                l_claim.sys_closed = (drclmList("sys_closed").ToString = "Y")
                l_claim.PortalUser = drclmList("PortalUser").ToString
                l_claim.ThisClaimNotes = drclmList("this_claim_notes").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New ClaimDetailsHistory
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStudentInfo(ByVal stu_id As String, ByVal stu_ins_info_id As String, ByVal pm_ar_queue_txn_id As String) As Generic.List(Of StudentInfo)
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim Validateds As New Data.DataSet
        Dim StudentInfoList As New System.Collections.Generic.List(Of StudentInfo)
        Dim daInfoList As New OracleDataAdapter
        Dim dsInfoLis As New Data.DataSet
        Dim l_StudentInfo As New StudentInfo
        Try
            Dim counter As Integer = 0
            Dim Query As String

            Query = " WITH ar_att AS (  " & _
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
                    "                 , sii.group_number                                                                GRPNUM                   " & _
                    "                 , sii.policy_number                                                               policyNum                              " & _
                    "                 , sii.primary_insured_name||', '|| sii.primary_insured_first_name                 SubscriberName                 " & _
                    "                 , ( SELECT COUNT(*) FROM ar_att WHERE pm_ar_queue_txn_id = " & pm_ar_queue_txn_id & "  )                                      AR_Out_att_count " & _
                    "                 , ( SELECT MAX(att_id) FROM ar_att WHERE stu_ins_info_id = " & stu_ins_info_id & " AND att_typ_code = 'INS_FRONT' )           ins_front_att_id " & _
                    "                 , ( SELECT MAX(att_id) FROM ar_att WHERE stu_ins_info_id = " & stu_ins_info_id & " AND att_typ_code = 'INS_BACK' )            ins_back_att_id                " & _
                    "                 , ROUND(TRUNC(SYSDATE) - paqt.followup_date)                                                                                  ar_age " & _
                    "                 , TO_CHAR(paqt.followup_date, 'MM-dd-yyyy')                                                                                   Followup_date  " & _
                    "                 , pac.description                                                                 Category " & _
                    "                 , TO_CHAR(pty.birth_date, 'MM-DD-YYYY')                                           student_dob                    " & _
                    " FROM                 " & _
                    "                 students s " & _
                    "                 JOIN parties                          pty         ON      ( pty.pty_id = s.pty_id )                 " & _
                    "                 JOIN student_insurance_info           sii         ON      ( sii.stu_id = s.stu_id )                  " & _
                    "                 JOIN pm_ar_queue_txns                 paqt        ON      ( paqt.stu_ins_info_id = sii.stu_ins_info_id) " & _
                    "                 JOIN pm_ar_categories                 pac         ON      ( pac.pm_ar_cat_id = paqt.pm_ar_cat_id) " & _
                    "                 LEFT JOIN pm_insurance_carriers       pic         ON      ( sii.pm_ins_car_id = pic.pm_ins_car_id )                 " & _
                    "                 LEFT JOIN insurance_carriers          ic          ON      ( sii.ins_car_id = ic.ins_car_id )   " & _
                    " WHERE                  " & _
                    "                 s.stu_id =" & stu_id & _
                    "                 and sii.stu_ins_info_id = " & stu_ins_info_id & _
                    "                 and paqt.pm_ar_queue_txn_id = " & pm_ar_queue_txn_id


            con.Open()
            cmd = New OracleCommand(Query, con)
            daInfoList.SelectCommand = cmd
            daInfoList.Fill(dsInfoLis)

            For Each drStuInfo As DataRow In dsInfoLis.Tables(0).Rows
                l_StudentInfo = New StudentInfo
                l_StudentInfo.policyNum = drStuInfo("policyNum").ToString
                l_StudentInfo.SubscriberName = drStuInfo("SubscriberName").ToString
                l_StudentInfo.GRPNUM = drStuInfo("GRPNUM").ToString
                l_StudentInfo.ins_front_att_id = drStuInfo("ins_front_att_id").ToString
                l_StudentInfo.ins_back_att_id = drStuInfo("ins_back_att_id").ToString
                l_StudentInfo.AR_Out_att_count = drStuInfo("AR_Out_att_count").ToString
                l_StudentInfo.ar_age = drStuInfo("ar_age").ToString
                l_StudentInfo.Followup_date = drStuInfo("Followup_date").ToString
                l_StudentInfo.Category = drStuInfo("Category").ToString
                l_StudentInfo.student_dob = drStuInfo("student_dob").ToString
                l_StudentInfo.ErrMsg = "SUCCESS"
                StudentInfoList.Add(l_StudentInfo)
            Next

        Catch ex As Exception
            l_StudentInfo = New StudentInfo
            l_StudentInfo.ErrMsg = ex.Message.ToString.Replace("""", "'")
            StudentInfoList.Add(l_StudentInfo)
            If CBool(con.State) Then
                dsInfoLis.Dispose()
                cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                dsInfoLis.Dispose()
                cmd.Dispose()
                con.Close()
            End If
        End Try
        Return StudentInfoList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function saveAssignToMe(ByVal MainARTxnID As String, ByVal ClaimXml As String) As String
        Dim l_conStr As New ConnString
        Dim con As New OracleConnection
        con.ConnectionString = l_conStr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim Cmd As New OracleCommand
        Dim ErrMsg As New OracleParameter
        Dim retMsg As String = "SUCCESS"

        Try
            con.Open()
            Cmd = New OracleCommand("pm_ar_pkg.append_ar_claims", con)
            Cmd.CommandType = Data.CommandType.StoredProcedure
            Cmd.Parameters.Add("P_PM_AR_Q_TXN_ID", OracleType.Number).Value = MainARTxnID
            Cmd.Parameters.Add("P_CLM_HDRS", OracleType.VarChar, 4000).Value = ClaimXml
            ErrMsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            ErrMsg.Direction = Data.ParameterDirection.Output
            Cmd.Parameters.Add(ErrMsg)
            Cmd.ExecuteNonQuery()
            ErrMsg.Value = ErrMsg.Value.ToString().Trim()
            If ErrMsg.Value <> "SUCCESS" Then
                retMsg = ErrMsg.Value
            Else
                retMsg = "SUCCESS"
            End If

        Catch ex As Exception
            retMsg = "Problem in assigning claims. Please contact Administrator."
            If CBool(con.State) Then
                Cmd.Dispose()
                con.Close()
            End If

        Finally
            If CBool(con.State) Then
                Cmd.Dispose()
                con.Close()
            End If
        End Try

        Return retMsg

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetVwClmDetails(ByVal pm_ar_queue_txn_id As String) As Generic.List(Of VwClaimDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of VwClaimDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New VwClaimDetails
        Try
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
                                                          " , ach.amd_trmt_hdr_id                                   amd_trmt_hdr_id " & _
                                                          " , ach.ext_clm_hdr_id                                    ext_clm_hdr_id " & _
                                                          " , ach.appt_id                                           appt_id " & _
                                                          " , ach.coun_visit_id                                     coun_visit_id " & _
                                                          " , ach.pm_visit_id                                       pm_visit_id " & _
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
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New VwClaimDetails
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
                l_claim.PayerCtrlNumber = drclmList("payer_ctrl_num").ToString
                l_claim.ThisClaimNotes = drclmList("this_claim_notes").ToString
                l_claim.hc_tin = drclmList("hc_tin").ToString
                l_claim.hc_npi = drclmList("hc_npi").ToString
                l_claim.ClaimSource = drclmList("ClaimSource").ToString
                l_claim.amd_trmt_hdr_id = drclmList("amd_trmt_hdr_id").ToString
                l_claim.ext_clm_hdr_id = drclmList("ext_clm_hdr_id").ToString
                l_claim.appt_id = drclmList("appt_id").ToString
                l_claim.coun_visit_id = drclmList("coun_visit_id").ToString
                l_claim.pm_visit_id = drclmList("pm_visit_id").ToString
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New VwClaimDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    Protected Sub Page_PreRender(ByVal sender As Object, ByVal e As System.EventArgs) Handles Me.PreRender
        If rgARQueue.MasterTableView.GetColumn("application_name").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("application_name").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("Category").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("Category").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        'If rgARQueue.MasterTableView.GetColumn("AR_Age").CurrentFilterValue = "" Then
        '    rgARQueue.MasterTableView.GetColumn("AR_Age").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        'End If

        If rgARQueue.MasterTableView.GetColumn("ar_amount").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("ar_amount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        'If rgARQueue.MasterTableView.GetColumn("ClaimCount").CurrentFilterValue = "" Then
        '    rgARQueue.MasterTableView.GetColumn("ClaimCount").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        'End If

        If rgARQueue.MasterTableView.GetColumn("studentname").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("studentname").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("pricarriername").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("pricarriername").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("schoolname").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("schoolname").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("DOS").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("DOS").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgARQueue.MasterTableView.GetColumn("Owner").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("Owner").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        End If

        If rgARQueue.MasterTableView.GetColumn("pm_ar_queue_txn_id").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("pm_ar_queue_txn_id").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        If rgARQueue.MasterTableView.GetColumn("ClaimNo").CurrentFilterValue = "" Then
            rgARQueue.MasterTableView.GetColumn("ClaimNo").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.EqualTo
        End If

        'If rgARQueue.MasterTableView.GetColumn("usercompleteFlag").CurrentFilterValue = "" Then
        '    rgARQueue.MasterTableView.GetColumn("usercompleteFlag").CurrentFilterFunction = Telerik.Web.UI.GridKnownFunction.StartsWith
        'End If
    End Sub

    Protected Function GetTotalClaimCount() As String
        Dim ClaimsCount As String = ""
        Try
            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            Dim cmdtxt As String = " SELECT " & _
                                    "       SUM (paqt.open_claims ) " & _
                                    " FROM " & _
                                    "       pm_ar_queue_txns              paqt " & _
                                    " WHERE " & _
                                    "       paqt.ar_resp_id IS NULL AND paqt.system_closed_flag = 'N' " & _
                                    "       AND ( paqt.org_usr_id =" & rcbUsers.SelectedValue & " or 0 = " & rcbUsers.SelectedValue & " ) " & _
                                    "       AND (paqt.grp_id = " & rcbGroup.SelectedValue & " or 0 = " & rcbGroup.SelectedValue & ") " & _
                                    "       AND  " & _
                                    "       ( " & _
                                    "             ( '" & IIf(cbShowFollowUp.Checked, "Y", "N") & "'  = 'N' AND paqt.followup_date <= TRUNC(SYSDATE)) " & _
                                    "             OR " & _
                                    "             '" & IIf(cbShowFollowUp.Checked, "Y", "N") & "' = 'Y'  " & _
                                    "       ) "

            cmd = con.CreateCommand
            cmd.CommandText = cmdtxt
            ClaimsCount = cmd.ExecuteScalar.ToString

        Catch ex As Exception
            lblError.Text = "Problem in loading total claim count. Please contact Administrator."
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        If ClaimsCount = "" Then
            ClaimsCount = "0"
        End If
        Return ClaimsCount
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getReceiptDetails(ByVal amd_clm_hdr_id As String) As System.Collections.Generic.IList(Of EdiClaimRecDtls)
        Dim l_sqlConnStr As New ConnString
        Dim con As New OracleConnection(l_sqlConnStr.GetSqlConnString(HttpContext.Current.Session("userName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db")))
        Dim cmd As New OracleCommand
        Dim daEdiClamRec As New OracleDataAdapter
        Dim dsEdiClamRec As New Data.DataSet
        Dim EdiClamRec As New System.Collections.Generic.List(Of EdiClaimRecDtls)
        Dim EdiClamRecDet As New EdiClaimRecDtls
        Dim l_connstr As New ConnString
        Dim l_sortExpressions As String = ""
        Dim Query As String
        '    Dim drCarrierUrl As Data.DataRow
        Try
            con.Open()
            Query = " SELECT " & _
                         " pr.pm_rec_id " & _
                         " , pr.document_num " & _
                         " , pr.amount " & _
                         " , pr.era_flag " & _
                         " , ee.edi_era_id " & _
                         " , ( SELECT count(*) FROM attachments a WHERE a.pm_rec_id = pr.pm_rec_id)         att_cnt " & _
                         " , TO_CHAR(prb.pm_rec_bch_date, 'MM-DD-YYYY')    ReceiptDate" & _
                    " FROM " & _
                         " pm_receipts		        pr " & _
                         " JOIN pm_receipt_batches  prb         ON  (prb.pm_rec_bch_id = pr.pm_rec_bch_id) " & _
                         " LEFT JOIN edi_eras       ee          ON  (ee.pm_rec_id = pr.pm_rec_id)" & _
                    " WHERE " & _
                         " EXISTS ( " & _
                                    " SELECT " & _
                                                "  1 " & _
                                    " FROM " & _
                                                   " amd_claim_details		        acd " & _
                                                   " JOIN amd_receipt_claim_details	arcd	ON ( arcd.amd_clm_det_id = acd.amd_clm_det_id ) " & _
                                    " WHERE " & _
                                                   " acd.amd_clm_hdr_id = " & amd_clm_hdr_id & " " & _
                                                   " AND arcd.pm_rec_id = pr.pm_rec_id " & _
                                    " ) "

            cmd = New OracleCommand(Query, con)
            daEdiClamRec.SelectCommand = cmd
            daEdiClamRec.Fill(dsEdiClamRec)

            For Each drClaimBat As DataRow In dsEdiClamRec.Tables(0).Rows
                EdiClamRecDet = New EdiClaimRecDtls
                EdiClamRecDet.pm_rec_id = drClaimBat("pm_rec_id").ToString
                EdiClamRecDet.document_num = drClaimBat("document_num").ToString
                EdiClamRecDet.amount = String.Format("{0:n2}", drClaimBat("amount"))
                EdiClamRecDet.era_flag = drClaimBat("era_flag").ToString
                EdiClamRecDet.att_cnt = drClaimBat("att_cnt").ToString
                EdiClamRecDet.edi_era_id = drClaimBat("edi_era_id").ToString
                EdiClamRecDet.ReceiptDate = drClaimBat("ReceiptDate").ToString
                EdiClamRecDet.ErrMsg = "SUCCESS"
                EdiClamRec.Add(EdiClamRecDet)
            Next
        Catch ex As Exception
            EdiClamRecDet = New EdiClaimRecDtls
            EdiClamRecDet.ErrMsg = " Problem in retrieving EDI Claim Receipt Details. Please Contact Administrator. " & ex.Message.ToString.Replace("""", "'")
            EdiClamRec.Add(EdiClamRecDet)
        Finally
            dsEdiClamRec.Clear()
            dsEdiClamRec.Dispose()
            cmd.Dispose()
            con.Close()

        End Try
        Return EdiClamRec

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getClmLineDetails(ByVal l_amdClmHdrID As String) As Generic.List(Of ClaimLineDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of ClaimLineDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New ClaimLineDetails
        Try
            query = " SELECT " & _
                                                     "  acd.amd_clm_det_id                                   claimdetno " & _
                                                     " , ach.dos                                             dos " & _
                                                     " , (acd.amount_charged * acd.units)                    amtCharge " & _
                                                     " , acd.entered_prc_code                                procCode " & _
                                                     " , NVL2(acd.entered_mod_code,acd.entered_mod_code,NULL) || NVL2(acd.entered_mod_code_2, ', ' || acd.entered_mod_code_2, NULL) || NVL2(acd.entered_mod_code_3, ', ' || acd.entered_mod_code_3, NULL) || NVL2(acd.entered_mod_code_4, ', ' || acd.entered_mod_code_4, NULL) Modifier " & _
                                                                                                          " , acd.dx_sequence " & _
                                                     " , RTRIM( " & _
                                                      " CASE WHEN INSTR(REPLACE(REPLACE(REPLACE(acd.dx_sequence, '10', 'TEN'), '11', 'ELEVEN'), '12', 'TWELVE'), '1') > 0 THEN " & _
                                                      " 	acdc.dx_code || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(REPLACE(acd.dx_sequence, '12', 'TWELVE'), '2') > 0 THEN " & _
                                                      " 	acdc.dx_code_2 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '3') > 0 THEN " & _
                                                      " 	acdc.dx_code_3 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '4') > 0 THEN " & _
                                                      " 	acdc.dx_code_4 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '5') > 0 THEN " & _
                                                      " 	acdc.dx_code_5 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '6') > 0 THEN " & _
                                                      " 	acdc.dx_code_6 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '7') > 0 THEN " & _
                                                      " 	acdc.dx_code_7 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '8') > 0 THEN " & _
                                                      " 	acdc.dx_code_8 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '9') > 0 THEN " & _
                                                      " 	acdc.dx_code_9 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '10') > 0 THEN " & _
                                                      " 	acdc.dx_code_10 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '11') > 0 THEN " & _
                                                      " 	acdc.dx_code_11 || ', ' " & _
                                                      " END || " & _
                                                      " CASE WHEN INSTR(acd.dx_sequence, '12') > 0 THEN " & _
                                                      " 	acdc.dx_code_12 " & _
                                                      " END " & _
                                                     " , ', ')	DX_Code	 " & _
                                                     " , ( SELECT pc.description from procedure_codes pc where pc.prc_code = TO_CHAR(acd.entered_prc_code)) cpt_desc " & _
                                                     " , ( SELECT NVL(SUM(arcd_p.amount), 0) FROM amd_receipt_claim_details arcd_p WHERE arcd_p.amd_clm_det_id = acd.amd_clm_det_id AND arcd_p.allocation_type='PAYMENT')  paid_amt " & _
                                                     " , ( SELECT NVL(SUM(arcd_a.amount), 0) FROM amd_receipt_claim_details arcd_a WHERE arcd_a.amd_clm_det_id = acd.amd_clm_det_id AND arcd_a.allocation_type='WRITEOFF')  adj_amt " & _
                                                     " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) clmDetOpenAmt " & _
                                                     " , acd.posting_status " & _
                                                     " , acd.amd_clm_hdr_id " & _
                                                     " , pm_inv_pkg.get_clm_det_open_amt(acd.amd_clm_det_id) + ( " & _
                                                     " SELECT " & _
                                                                " NVL(SUM(arcd_ar.amount),0) " & _
                                                      " FROM " & _
                                                               " amd_receipt_claim_details	    arcd_ar " & _
                                                      " WHERE " & _
                                                               " arcd_ar.amd_clm_det_id = acd.amd_clm_det_id " & _
                                                               " AND arcd_ar.allocation_type in ('PAYMENT', 'WRITEOFF') " & _
                                                               " AND arcd_ar.ar_flag = 'Y' " & _
                                                               " AND NOT EXISTS ( SELECT 1 FROM amd_claim_ar_writeoffs acaw WHERE acaw.amd_rec_clm_det_id = arcd_ar.amd_rec_clm_det_id ) " & _
                                                      " ) AR_amt" & _
                                           " FROM " & _
                                                    " amd_claim_hdrs ach " & _
                                                    " JOIN amd_claim_details acd ON (acd.amd_clm_hdr_id=ach.amd_clm_hdr_id) " & _
                                                    " LEFT JOIN amd_claim_dx_codes acdc ON ( acdc.amd_clm_hdr_id = acd.amd_clm_hdr_id ) " & _
                                       " WHERE " & _
                                                    " acd.amd_clm_hdr_id = " & l_amdClmHdrID & _
                                                    " AND acd.bill_method = 'I' " & _
                                         " ORDER BY " & _
                                                     " amtCharge desc"
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New ClaimLineDetails
                l_claim.claimdetno = drclmList("claimdetno").ToString
                l_claim.dos = drclmList("dos").ToString
                l_claim.procCode = drclmList("procCode").ToString
                l_claim.DX_Code = drclmList("DX_Code").ToString
                l_claim.cpt_desc = drclmList("cpt_desc").ToString
                l_claim.amd_clm_hdr_id = drclmList("amd_clm_hdr_id").ToString
                l_claim.Modifier = drclmList("Modifier").ToString
                l_claim.paid_amt = String.Format("{0:n2}", drclmList("paid_amt"))
                l_claim.adj_amt = String.Format("{0:n2}", drclmList("adj_amt"))
                l_claim.clmDetOpenAmt = String.Format("{0:n2}", drclmList("clmDetOpenAmt"))
                l_claim.amtCharge = String.Format("{0:n2}", drclmList("amtCharge"))
                l_claim.AR_amt = String.Format("{0:n2}", drclmList("AR_amt"))
                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New ClaimLineDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function getIVRClmDetails(ByVal pm_ar_queue_txn_id As String) As Generic.List(Of IVRClaimDetails)
        Dim con As New OracleConnection
        Dim cmd As New OracleCommand
        Dim l_connStr As New ConnString

        con.ConnectionString = l_connStr.GetSqlConnString(HttpContext.Current.Session("username"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim query As String = ""
        Dim clmList As New System.Collections.Generic.List(Of IVRClaimDetails)
        Dim daclmList As New OracleDataAdapter
        Dim dsClmList As New DataSet
        Dim l_claim As New IVRClaimDetails
        Try
            query = " SELECT " & _
                                                          " ach.amd_clm_hdr_id                                      claimNo " & _
                                                          " , acr.billed  amtCharge " & _
                                                          " , first_name||' '||name 	                            provName " & _
                                                          " , TO_CHAR(ach.dos, 'MM-dd-yyyy')                        DateOfService " & _
                                                          " , aqc.pm_ar_queue_txn_id" & _
                                                          " , ach.clm_payer_ctrl_num                                payer_ctrl_num" & _
                                                          " , hc.hc_npi " & _
                                                          " , hc.hc_tin " & _
                                                          " , row_number() OVER (ORDER BY ach.dos)                  seq_num" & _
                                                     " FROM " & _
                                                            " pm_ar_queue_claims aqc " & _
                                                            " JOIN amd_claim_hdrs ach ON (ach.amd_clm_hdr_id = aqc.amd_clm_hdr_id) " & _
                                                            " JOIN amd_claim_recons acr ON ( acr.amd_clm_hdr_id = ach.amd_clm_hdr_id ) " & _
                                                            " JOIN health_centers hc ON ( hc.hc_id = ach.hc_id ) " & _
                                                            " JOIN pm_resources pr ON (pr.pm_res_id = ach.orig_pm_res_id) " & _
                                                   " WHERE " & _
                                                            " aqc.pm_ar_queue_txn_id =" & pm_ar_queue_txn_id & _
                                                            " AND aqc.resolved_org_usr_id IS NULL " & _
                                                   " ORDER BY " & _
                                                            " ach.dos "
            con.Open()
            cmd = New OracleCommand(query, con)
            daclmList.SelectCommand = cmd
            daclmList.Fill(dsClmList)
            For Each drclmList As DataRow In dsClmList.Tables(0).Rows
                l_claim = New IVRClaimDetails
                l_claim.claimNo = drclmList("claimNo").ToString
                l_claim.amtCharge = String.Format("{0:n2}", drclmList("amtCharge"))
                l_claim.DateOfService = drclmList("DateOfService").ToString
                l_claim.provName = drclmList("provName").ToString
                l_claim.pm_ar_queue_txn_id = drclmList("pm_ar_queue_txn_id").ToString
                l_claim.PayerCtrlNumber = drclmList("payer_ctrl_num").ToString
                l_claim.hc_tin = drclmList("hc_tin").ToString
                l_claim.hc_npi = drclmList("hc_npi").ToString
                l_claim.seq_num = drclmList("seq_num").ToString

                l_claim.ErrMsg = "SUCCESS"
                clmList.Add(l_claim)
            Next
        Catch ex As Exception
            l_claim = New IVRClaimDetails
            l_claim.ErrMsg = ex.Message.ToString.Replace("""", "'")
            clmList.Add(l_claim)
        Finally
            con.Close()
            cmd.Dispose()
        End Try
        Return clmList
    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetAddress(ByVal RecCode As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmdCalculate As New OracleCommand
        Dim result(2) As String
        Dim dr As OracleDataReader


        Try
            Dim Query As String = " SELECT " & _
                                           " recipient_name  " & _
                                           " ,address1  " & _
                                           " ,address2  " & _
                                           " ,city  " & _
                                           " ,state  " & _
                                           " ,zip  " & _
                                  " FROM " & _
                                          " ar_complaint_addresses " & _
                                  " WHERE " & _
                                          " state_code = '" & RecCode & "'"


            Con.Open()
            cmdCalculate = New OracleCommand(Query, Con)
            dr = cmdCalculate.ExecuteReader


            If dr.HasRows Then
                dr.Read()
                result(1) = result(1) + "|" + dr("recipient_name").ToString + "|" + dr("address1").ToString + "|" + dr("address2").ToString + "|" + dr("city").ToString + "|" + dr("state").ToString + "|" + dr("zip").ToString
                dr.Close()
            End If
            dr.Dispose()
            result(0) = "SUCCESS"
        Catch ex As Exception
            result(0) = ex.Message.Replace("""", "'")
        Finally
            cmdCalculate.Dispose()
            Con.Close()
        End Try
        Return result

    End Function

    <WebMethod(EnableSession:=True)> _
    Public Shared Function GetStateCode(ByVal TxnID As String) As Array
        Dim Con As New OracleConnection
        Dim l_connstr As New ConnString
        Con.ConnectionString = l_connstr.GetSqlConnString(HttpContext.Current.Session("UserName"), HttpContext.Current.Session("login_pwd"), HttpContext.Current.Session("login_db"))
        Dim cmd As New OracleCommand
        Dim result(2) As String
        Dim dr As OracleDataReader


        Try
            Dim Query As String = " SELECT " & _
                                           " MIN(addr.state)            state " & _
                                  " FROM " & _
                                          " addresses 			addr        " & _
                                          " JOIN address_types		addr_typ	ON ( addr_typ.add_type_id = addr.add_type_id and addr_typ.add_type_code = 'MAILTO' )" & _
                                          " JOIN reporting_locations	rl		ON ( rl.rep_loc_id = addr.rep_loc_id )" & _
                                          " JOIN pm_ar_queue_txns		paqt		ON ( paqt.grp_id = rl.grp_id )" & _
                                  " WHERE " & _
                                          " paqt.pm_ar_queue_txn_id = " & TxnID

            Con.Open()
            cmd = New OracleCommand(Query, Con)
            dr = cmd.ExecuteReader

            If dr.HasRows Then
                dr.Read()
                result(1) = dr("state").ToString
                dr.Close()
            End If
            dr.Dispose()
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
    Public Shared Function GetInBoundAttachment(ByVal P_TXN_ID As String) As System.Collections.Generic.IList(Of InBoundAttachment)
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
    Public Shared Function GetAttCount(ByVal TxnID As String) As Array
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
    Public Shared Function GetOutBoundAttCnt(ByVal P_TXN_ID As String) As String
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

    Protected Sub rbMassWriftOFf_Click(sender As Object, e As System.EventArgs) Handles rbMassWriftOFf.Click

        Dim retMsg As String = ""
        Dim l_Orguserid As String = ""
        Dim Queueclmid As String = ""

        For Each Item As GridDataItem In rgARQueue.SelectedItems
            If Queueclmid = "" Then
                Queueclmid = Item.GetDataKeyValue("pm_ar_queue_clm_id")
            Else
                Queueclmid = Queueclmid & "," & Item.GetDataKeyValue("pm_ar_queue_clm_id")
            End If
        Next

        Try
            Dim SQuery As String = " BEGIN " & _
                                        " FOR rec IN ( " & _
                                            "  SELECT " & _
                                                " pac.amd_clm_hdr_id " & _
                                                " , pac.pm_ar_queue_clm_id " & _
                                            " FROM " & _
                                                " pm_ar_queue_claims    pac    " & _
                                            " WHERE " & _
                                                " pac.pm_ar_queue_clm_id IN ( " & Queueclmid & " ) " & _
                                        "  ) " & _
                                        " LOOP  " & _
                                            " mng_clm_ar_writeoff ( rec.amd_clm_hdr_id, rec.pm_ar_queue_clm_id, :P_REASON, :P_NOTES ) ; " & _
                                            " COMMIT ; " & _
                                        " END LOOP ; " & _
                                        " :P_MESSAGE := 'SUCCESS' ; " & _
                                    " EXCEPTION " & _
                                        " WHEN OTHERS THEN " & _
                                            " :P_MESSAGE := 'Error in Mass WriteOff - ' || SQLERRM ; " & _
                                            " ROLLBACK ;" & _
                                    " END ; "
            con.ConnectionString = l_connStr.GetSqlConnString(Session("UserName"), Session("login_pwd"), Session("login_db"))
            con.Open()
            cmd = New OracleCommand(SQuery, con)
            cmd.CommandType = Data.CommandType.Text
            cmd.Parameters.Add(New OracleParameter("P_REASON", OracleType.VarChar, 60)).Value = rcbReason.SelectedValue
            cmd.Parameters.Add(New OracleParameter("P_NOTES", OracleType.VarChar, 4000)).Value = rtbNotes.Text

            errmsg = New OracleParameter("P_MESSAGE", OracleType.Char, 2000)
            errmsg.Direction = Data.ParameterDirection.Output
            cmd.Parameters.Add(errmsg)
            cmd.ExecuteNonQuery()
            errmsg.Value = errmsg.Value.ToString().Trim()
            If errmsg.Value.ToString <> "SUCCESS" Then
                ramARQueue.Alert(errmsg.Value.ToString)
            Else
                ramARQueue.Alert("Mass Writeoff done successfully.")
                rcbReason.ClearSelection()
                rtbNotes.Text = ""
            End If

        Catch ex As Exception
            ramARQueue.Alert(ex.Message.ToString.Replace("""", "'"))
        Finally
            cmd.Dispose()
            con.Close()
        End Try
        rgARQueue.Rebind()
    End Sub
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


Public Class IVRClaimDetails
    Private _claimNo As String
    Private _amtCharge As String
    Private _ErrMsg, _pm_ar_queue_txn_id As String
    Private _DateOfService, _provName, _Payer_ctrl_num, _hc_npi, _hc_tin, _seq_num As String

    Public Property seq_num As String
        Get
            Return Me._seq_num
        End Get
        Set(ByVal value As String)
            If Me._seq_num <> value Then
                Me._seq_num = value
            End If
        End Set
    End Property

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

    Public Property DateOfService As String
        Get
            Return Me._DateOfService
        End Get
        Set(ByVal value As String)
            If Me._DateOfService <> value Then
                Me._DateOfService = value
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
'' Jeyashree Added allocation description on 08-Jan-2016
Public Class EdiClaimRecDtls
    Private _pm_rec_id, _document_num, _amount, _era_flag, _att_cnt, _edi_era_id, _ReceiptDate, _ErrMsg As String

    Public Property ReceiptDate() As String
        Get
            Return Me._ReceiptDate
        End Get
        Set(ByVal value As String)
            If Me._ReceiptDate <> value Then
                Me._ReceiptDate = value
            End If
        End Set
    End Property

    Public Property pm_rec_id() As String
        Get
            Return Me._pm_rec_id
        End Get
        Set(ByVal value As String)
            If Me._pm_rec_id <> value Then
                Me._pm_rec_id = value
            End If
        End Set
    End Property

    Public Property document_num() As String
        Get
            Return Me._document_num
        End Get
        Set(ByVal value As String)
            If Me._document_num <> value Then
                Me._document_num = value
            End If
        End Set
    End Property

    Public Property amount() As String
        Get
            Return Me._amount
        End Get
        Set(ByVal value As String)
            If Me._amount <> value Then
                Me._amount = value
            End If
        End Set
    End Property

    Public Property era_flag() As String
        Get
            Return Me._era_flag
        End Get
        Set(ByVal value As String)
            If Me._era_flag <> value Then
                Me._era_flag = value
            End If
        End Set
    End Property

    Public Property att_cnt() As String
        Get
            Return Me._att_cnt
        End Get
        Set(ByVal value As String)
            If Me._att_cnt <> value Then
                Me._att_cnt = value
            End If
        End Set
    End Property

    Public Property edi_era_id() As String
        Get
            Return Me._edi_era_id
        End Get
        Set(ByVal value As String)
            If Me._edi_era_id <> value Then
                Me._edi_era_id = value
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

Public Class ClaimDetailsHistory
    Private _pm_ar_queue_txn_id As String
    Private _last_updated_date As String
    Private _user_name As String
    Private _category As String
    Private _response As String
    Private l_portalUser As String
    Private _notes, _ErrMsg, _att_count, _resolver, _this_claim_notes As String
    Private _sysclosed As Boolean

    Public Property sys_closed As Boolean
        Get
            Return Me._sysclosed
        End Get
        Set(ByVal value As Boolean)
            If Me._sysclosed <> value Then
                Me._sysclosed = value
            End If
        End Set
    End Property


    Public Property resolver As String
        Get
            Return Me._resolver
        End Get
        Set(ByVal value As String)
            If Me._resolver <> value Then
                Me._resolver = value
            End If
        End Set
    End Property

    Public Property PortalUser As String
        Get
            Return Me.l_portalUser
        End Get
        Set(ByVal value As String)
            If Me.l_portalUser <> value Then
                Me.l_portalUser = value
            End If
        End Set
    End Property

    Public Property att_count As String
        Get
            Return Me._att_count
        End Get
        Set(ByVal value As String)
            If Me._att_count <> value Then
                Me._att_count = value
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

    Public Property last_updated_date As String
        Get
            Return _last_updated_date
        End Get
        Set(ByVal value As String)
            If Me._last_updated_date <> value Then
                Me._last_updated_date = value
            End If
        End Set
    End Property

    Public Property user_name As String
        Get
            Return Me._user_name
        End Get
        Set(ByVal value As String)
            If Me._user_name <> value Then
                Me._user_name = value
            End If
        End Set
    End Property

    Public Property category As String
        Get
            Return Me._category
        End Get
        Set(ByVal value As String)
            If Me._category <> value Then
                Me._category = value
            End If
        End Set
    End Property

    Public Property response As String
        Get
            Return Me._response
        End Get
        Set(ByVal value As String)
            If Me._response <> value Then
                Me._response = value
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

Public Class PostedClaimLineDetails
    Private _allocation_code As String
    Private _allocation_date As String
    Private _allocation_type, _alloc_description As String
    Private _amount, _show_writeoff_link, _amd_rec_clm_det_id, _document_num, _ReceiptDate As String
    Private _txn_type As String
    Private _memo, _ErrMsg As String

    Public Property alloc_description() As String
        Get
            Return Me._alloc_description
        End Get
        Set(ByVal value As String)
            If Me._alloc_description <> value Then
                Me._alloc_description = value
            End If
        End Set
    End Property

    Public Property ReceiptDate() As String
        Get
            Return Me._ReceiptDate
        End Get
        Set(ByVal value As String)
            If Me._ReceiptDate <> value Then
                Me._ReceiptDate = value
            End If
        End Set
    End Property

    Public Property document_num() As String
        Get
            Return Me._document_num
        End Get
        Set(ByVal value As String)
            If Me._document_num <> value Then
                Me._document_num = value
            End If
        End Set
    End Property

    Public Property amd_rec_clm_det_id As String
        Get
            Return Me._amd_rec_clm_det_id
        End Get
        Set(ByVal value As String)
            If Me._amd_rec_clm_det_id <> value Then
                Me._amd_rec_clm_det_id = value
            End If
        End Set
    End Property

    Public Property allocation_code As String
        Get
            Return Me._allocation_code
        End Get
        Set(ByVal value As String)
            If Me._allocation_code <> value Then
                Me._allocation_code = value
            End If
        End Set
    End Property

    Public Property allocation_date As String
        Get
            Return _allocation_date
        End Get
        Set(ByVal value As String)
            If Me._allocation_date <> value Then
                Me._allocation_date = value
            End If
        End Set
    End Property

    Public Property allocation_type As String
        Get
            Return Me._allocation_type
        End Get
        Set(ByVal value As String)
            If Me._allocation_type <> value Then
                Me._allocation_type = value
            End If
        End Set
    End Property

    Public Property amount As String
        Get
            Return Me._amount
        End Get
        Set(ByVal value As String)
            If Me._amount <> value Then
                Me._amount = value
            End If
        End Set
    End Property

    Public Property txn_type As String
        Get
            Return Me._txn_type
        End Get
        Set(ByVal value As String)
            If Me._txn_type <> value Then
                Me._txn_type = value
            End If
        End Set
    End Property

    Public Property memo As String
        Get
            Return Me._memo
        End Get
        Set(ByVal value As String)
            If Me._memo <> value Then
                Me._memo = value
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

Public Class EdiClaimDtls
    Private _edi_clm_hdr_id, _edi_clm_bat_id, _date_submitted, _ClaimNo, _ErrMsg As String

    Public Property edi_clm_hdr_id() As String
        Get
            Return Me._edi_clm_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._edi_clm_hdr_id <> value Then
                Me._edi_clm_hdr_id = value
            End If
        End Set
    End Property

    Public Property edi_clm_bat_id() As String
        Get
            Return Me._edi_clm_bat_id
        End Get
        Set(ByVal value As String)
            If Me._edi_clm_bat_id <> value Then
                Me._edi_clm_bat_id = value
            End If
        End Set
    End Property

    Public Property date_submitted() As String
        Get
            Return Me._date_submitted
        End Get
        Set(ByVal value As String)
            If Me._date_submitted <> value Then
                Me._date_submitted = value
            End If
        End Set
    End Property

    Public Property ClaimNo() As String
        Get
            Return Me._ClaimNo
        End Get
        Set(ByVal value As String)
            If Me._ClaimNo <> value Then
                Me._ClaimNo = value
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

Public Class PreAuthDetails
    Private _ads_pre_auth_id As String
    Private _amd_clm_hdr_id As String
    Private _Auth_Num As String
    Private _Vis_count, _Comments, _stu_ins_info_id, _eff_date, _term_date As String
    Private _injury_date As String
    Private _inj_inc_id, _ref_num, _CPT, _DXCode, _PCN, _pricarriername, _ErrMsg As String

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

    Public Property pricarriername() As String
        Get
            Return Me._pricarriername
        End Get
        Set(ByVal value As String)
            If Me._pricarriername <> value Then
                Me._pricarriername = value
            End If
        End Set
    End Property

    Public Property PCN() As String
        Get
            Return Me._PCN
        End Get
        Set(ByVal value As String)
            If Me._PCN <> value Then
                Me._PCN = value
            End If
        End Set
    End Property

    Public Property ads_pre_auth_id() As String
        Get
            Return Me._ads_pre_auth_id
        End Get
        Set(ByVal value As String)
            If Me._ads_pre_auth_id <> value Then
                Me._ads_pre_auth_id = value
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

    Public Property Auth_Num() As String
        Get
            Return Me._Auth_Num
        End Get
        Set(ByVal value As String)
            If Me._Auth_Num <> value Then
                Me._Auth_Num = value
            End If
        End Set
    End Property

    Public Property Vis_count As String
        Get
            Return Me._Vis_count
        End Get
        Set(ByVal value As String)
            If Me._Vis_count <> value Then
                Me._Vis_count = value
            End If
        End Set
    End Property

    Public Property Comments As String
        Get
            Return Me._Comments
        End Get
        Set(ByVal value As String)
            If Me._Comments <> value Then
                Me._Comments = value
            End If
        End Set
    End Property

    Public Property eff_date As String
        Get
            Return Me._eff_date
        End Get
        Set(ByVal value As String)
            If Me._eff_date <> value Then
                Me._eff_date = value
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

    Public Property injury_date As String
        Get
            Return Me._injury_date
        End Get
        Set(ByVal value As String)
            If Me._injury_date <> value Then
                Me._injury_date = value
            End If
        End Set
    End Property

    Public Property inj_inc_id As String
        Get
            Return Me._inj_inc_id
        End Get
        Set(ByVal value As String)
            If Me._inj_inc_id <> value Then
                Me._inj_inc_id = value
            End If
        End Set
    End Property

    Public Property ref_num As String
        Get
            Return Me._ref_num
        End Get
        Set(ByVal value As String)
            If Me._ref_num <> value Then
                Me._ref_num = value
            End If
        End Set
    End Property

    Public Property CPT As String
        Get
            Return Me._CPT
        End Get
        Set(ByVal value As String)
            If Me._CPT <> value Then
                Me._CPT = value
            End If
        End Set
    End Property

    Public Property DXCode As String
        Get
            Return Me._DXCode
        End Get
        Set(ByVal value As String)
            If Me._DXCode <> value Then
                Me._DXCode = value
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

'' Changed by Jeyashree on 03-Mar-2016
Public Class EDIClaimHistories
    Private l_statusDate, l_source, l_docType, l_status, l_message, _errorMsg, l_Claimstatus, l_payerClmID, l_ediClmHdrID, l_ediClmBatID, l_clm_pat_acct_num As String

    Public Property ClaimPatAcctNum() As String
        Get
            Return Me.l_clm_pat_acct_num
        End Get
        Set(ByVal value As String)
            If (Me.l_clm_pat_acct_num <> value) Then
                Me.l_clm_pat_acct_num = value
            End If
        End Set
    End Property

    Public Property StatusDate() As String
        Get
            Return Me.l_statusDate
        End Get
        Set(ByVal value As String)
            If (Me.l_statusDate <> value) Then
                Me.l_statusDate = value
            End If
        End Set
    End Property

    Public Property Source() As String
        Get
            Return Me.l_source
        End Get
        Set(ByVal value As String)
            If (Me.l_source <> value) Then
                Me.l_source = value
            End If
        End Set
    End Property

    Public Property DocType() As String
        Get
            Return Me.l_docType
        End Get
        Set(ByVal value As String)
            If (Me.l_docType <> value) Then
                Me.l_docType = value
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

    Public Property Message() As String
        Get
            Return Me.l_message
        End Get
        Set(ByVal value As String)
            If (Me.l_message <> value) Then
                Me.l_message = value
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

    Public Property ClaimStatus() As String
        Get
            Return Me.l_Claimstatus
        End Get
        Set(ByVal value As String)
            If (Me.l_Claimstatus <> value) Then
                Me.l_Claimstatus = value
            End If
        End Set
    End Property

    Public Property PayerClmID() As String
        Get
            Return Me.l_payerClmID
        End Get
        Set(ByVal value As String)
            If (Me.l_payerClmID <> value) Then
                Me.l_payerClmID = value
            End If
        End Set
    End Property

    Public Property EdiClmHdrID As String
        Get
            Return l_ediClmHdrID
        End Get
        Set(ByVal value As String)
            If Me.l_ediClmHdrID <> value Then
                Me.l_ediClmHdrID = value
            End If
        End Set
    End Property

    Public Property EDIClmBatID As String
        Get
            Return l_ediClmBatID
        End Get
        Set(ByVal value As String)
            If Me.l_ediClmBatID <> value Then
                Me.l_ediClmBatID = value
            End If
        End Set
    End Property
End Class

Public Class ClaimLineDetails
    Private _claimdetno As String
    Private _dos As String
    Private _procCode As String
    Private _paid_amt As String
    Private _adj_amt As String
    Private _clmDetOpenAmt, _cpt_desc As String
    Private _amtCharge, _Modifier, _DX_Code As String
    Private _ErrMsg, _amd_clm_hdr_id, _AR_amt As String

    Public Property cpt_desc As String
        Get
            Return Me._cpt_desc
        End Get
        Set(ByVal value As String)
            If Me._cpt_desc <> value Then
                Me._cpt_desc = value
            End If
        End Set
    End Property

    Public Property DX_Code As String
        Get
            Return Me._DX_Code
        End Get
        Set(ByVal value As String)
            If Me._DX_Code <> value Then
                Me._DX_Code = value
            End If
        End Set
    End Property

    Public Property Modifier As String
        Get
            Return Me._Modifier
        End Get
        Set(ByVal value As String)
            If Me._Modifier <> value Then
                Me._Modifier = value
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

    Public Property claimdetno As String
        Get
            Return Me._claimdetno
        End Get
        Set(ByVal value As String)
            If Me._claimdetno <> value Then
                Me._claimdetno = value
            End If
        End Set
    End Property

    Public Property dos As String
        Get
            Return _dos
        End Get
        Set(ByVal value As String)
            If Me._dos <> value Then
                Me._dos = value
            End If
        End Set
    End Property

    Public Property procCode As String
        Get
            Return Me._procCode
        End Get
        Set(ByVal value As String)
            If Me._procCode <> value Then
                Me._procCode = value
            End If
        End Set
    End Property

    Public Property paid_amt As String
        Get
            Return Me._paid_amt
        End Get
        Set(ByVal value As String)
            If Me._paid_amt <> value Then
                Me._paid_amt = value
            End If
        End Set
    End Property

    Public Property adj_amt As String
        Get
            Return Me._adj_amt
        End Get
        Set(ByVal value As String)
            If Me._adj_amt <> value Then
                Me._adj_amt = value
            End If
        End Set
    End Property

    Public Property clmDetOpenAmt As String
        Get
            Return Me._clmDetOpenAmt
        End Get
        Set(ByVal value As String)
            If Me._clmDetOpenAmt <> value Then
                Me._clmDetOpenAmt = value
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

Public Class VwClaimDetails
    Private _claimNo As String
    Private _amtCharge As String
    Private _clm_open_amt As String
    Private _ErrMsg, _pm_ar_queue_txn_id As String
    Private _dos, _provName, _AR_amt, _minDOS, _maxDOS, _EdiClmCnt, _Payer_ctrl_num, _this_claim_notes, _Last_billed_date, _hc_npi, _hc_tin As String
    Private _ClaimSource, _amd_trmt_hdr_id, _ext_clm_hdr_id, _appt_id, _coun_visit_id, _pm_visit_id As String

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

    Public Property ext_clm_hdr_id As String
        Get
            Return Me._ext_clm_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._ext_clm_hdr_id <> value Then
                Me._ext_clm_hdr_id = value
            End If
        End Set
    End Property


    Public Property amd_trmt_hdr_id As String
        Get
            Return Me._amd_trmt_hdr_id
        End Get
        Set(ByVal value As String)
            If Me._amd_trmt_hdr_id <> value Then
                Me._amd_trmt_hdr_id = value
            End If
        End Set
    End Property

    Public Property appt_id As String
        Get
            Return Me._appt_id
        End Get
        Set(ByVal value As String)
            If Me._appt_id <> value Then
                Me._appt_id = value
            End If
        End Set
    End Property

    Public Property coun_visit_id As String
        Get
            Return Me._coun_visit_id
        End Get
        Set(ByVal value As String)
            If Me._coun_visit_id <> value Then
                Me._coun_visit_id = value
            End If
        End Set
    End Property


    Public Property pm_visit_id As String
        Get
            Return Me._pm_visit_id
        End Get
        Set(ByVal value As String)
            If Me._pm_visit_id <> value Then
                Me._pm_visit_id = value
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

Public Class StudentInfo
    Private _ErrMsg, _GRPNUM As String
    Private _policyNum, _student_dob, _SubscriberName, _ins_front_att_id, _ins_back_att_id, _AR_Out_att_count, _ar_age, _Followup_date, _Category As String

    Public Property student_dob As String
        Get
            Return Me._student_dob
        End Get
        Set(ByVal value As String)
            If Me._student_dob <> value Then
                Me._student_dob = value
            End If
        End Set
    End Property

    Public Property Category As String
        Get
            Return Me._Category
        End Get
        Set(ByVal value As String)
            If Me._Category <> value Then
                Me._Category = value
            End If
        End Set
    End Property

    Public Property Followup_date As String
        Get
            Return Me._Followup_date
        End Get
        Set(ByVal value As String)
            If Me._Followup_date <> value Then
                Me._Followup_date = value
            End If
        End Set
    End Property

    Public Property ar_age As String
        Get
            Return Me._ar_age
        End Get
        Set(ByVal value As String)
            If Me._ar_age <> value Then
                Me._ar_age = value
            End If
        End Set
    End Property

    Public Property AR_Out_att_count As String
        Get
            Return Me._AR_Out_att_count
        End Get
        Set(ByVal value As String)
            If Me._AR_Out_att_count <> value Then
                Me._AR_Out_att_count = value
            End If
        End Set
    End Property

    Public Property GRPNUM As String
        Get
            Return Me._GRPNUM
        End Get
        Set(ByVal value As String)
            If Me._GRPNUM <> value Then
                Me._GRPNUM = value
            End If
        End Set
    End Property

    Public Property policyNum As String
        Get
            Return Me._policyNum
        End Get
        Set(ByVal value As String)
            If Me._policyNum <> value Then
                Me._policyNum = value
            End If
        End Set
    End Property

    Public Property SubscriberName As String
        Get
            Return Me._SubscriberName
        End Get
        Set(ByVal value As String)
            If Me._SubscriberName <> value Then
                Me._SubscriberName = value
            End If
        End Set
    End Property

    Public Property ins_front_att_id As String
        Get
            Return Me._ins_front_att_id
        End Get
        Set(ByVal value As String)
            If Me._ins_front_att_id <> value Then
                Me._ins_front_att_id = value
            End If
        End Set
    End Property

    Public Property ins_back_att_id As String
        Get
            Return Me._ins_back_att_id
        End Get
        Set(ByVal value As String)
            If Me._ins_back_att_id <> value Then
                Me._ins_back_att_id = value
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